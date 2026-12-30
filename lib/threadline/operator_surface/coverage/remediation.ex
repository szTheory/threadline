defmodule Threadline.OperatorSurface.Coverage.Remediation do
  @moduledoc false

  # What one Coverage row says and offers, built from its Verdict entry: the
  # cause of each finding on the table, or that nothing records it, the other
  # table to fix when the fix is not its own, and text to copy that runs as
  # written. It reads finding codes and details, never a finding's message.

  alias Threadline.Health.{Finding, FixCommand, FixSQL, TriggerFindings}

  @typedoc "Sentence parts; `{:code, value}` renders as code."
  @type text :: [String.t() | {:code, String.t()}]

  @type block :: %{
          kind: :sql | :migration | :command,
          value: String.t(),
          copy?: boolean(),
          follow_up: text(),
          step: pos_integer() | nil
        }

  @type pointer :: %{
          kind: :parent | :partition | :cover,
          schema: String.t(),
          table: String.t()
        }

  @type t :: %{
          causes: [text()],
          pointers: [pointer()],
          steps: [text()],
          blocks: [block()]
        }

  @known_codes [
    :capture_trigger_disabled,
    :duplicate_capture_trigger,
    :pk_drift,
    :legacy_trigger_no_pk_args,
    :shared_capture_function
  ]

  # Each of these is fixed by generating capture for the table again.
  @regenerating_reasons [
    :key_mismatch,
    :recorded_column_missing,
    :legacy_trigger_on_non_id_key,
    :no_primary_key,
    :override_on_table_with_primary_key
  ]

  # A migration that generates capture for a table with one of these stops.
  @blocking_reasons [
    :override_without_qualifying_index,
    :no_primary_key,
    :override_on_table_with_primary_key
  ]

  @run_sql "Run this on the database, then select Check again."
  @add_to_migration "Add this to a migration so every environment gets it, " <>
                      "apply it, then select Check again."
  @index_wait "Reads and writes to this table wait while this runs."
  @apply_migration "Apply the migration, then select Check again."
  @apply_and_restart "Apply the migration, restart your app, then select Check again."

  @doc false
  # A Covered table that Threadline could not check something about.
  @spec warned?(Threadline.Health.Verdict.entry()) :: boolean()
  def warned?(%{state: :covered, findings: findings}), do: findings != []
  def warned?(_entry), do: false

  @doc false
  @spec for_entry(String.t(), Threadline.Health.Verdict.entry()) :: t()
  def for_entry(schema, %{state: :not_covered} = entry), do: uncovered(schema, entry)

  def for_entry(schema, %{table: table, findings: findings} = entry) do
    {own, others} =
      Enum.split_with(findings, &match?(%Finding{schema: ^schema, table: ^table}, &1))

    own = Enum.sort_by(own, &{&1.severity != :error, rank(&1.code)})

    {command, no_command} = command(schema, table, own, entry.group)

    drops =
      other_drops(schema, table, entry.other_triggers, command, own) ++
        group_drops(entry.group, command)

    steps =
      Enum.uniq(Enum.flat_map(own, &precondition/1)) ++
        group_preconditions(entry.group, command) ++
        no_command ++ choice(command, own) ++ listed(entry, own)

    restart? = restart?(own ++ Enum.flat_map(entry.group, & &1.findings))

    %{
      causes: own |> Enum.map(&cause/1) |> Enum.uniq(),
      pointers: pointers(entry.inherited_from, own, others),
      steps: steps,
      blocks: blocks(schema, own, command, drops, restart?)
    }
  end

  # Nothing records a Not covered table under the name Threadline looks for. A
  # partition of an uncaptured parent gets its capture there.
  defp uncovered(schema, %{capture_via: nil, table: table} = entry) do
    context = if recording?(entry), do: :keep, else: :add

    # A `primary_key:` entry that no index could stand in for is put right
    # first: the command's migration would stop on it.
    {command, no_command} =
      case {entry.override_index, FixCommand.command([{schema, table}])} do
        {{:error, _reason}, _command} -> {nil, []}
        {_index, {:error, reason}} -> {nil, [no_command(reason, context)]}
        {_index, command} -> {command, []}
      end

    # Without a command nothing replaces what records now, so nothing is removed.
    drops = if command, do: uncovered_drops(schema, table, entry), else: []

    outcome =
      cond do
        is_nil(command) -> :kept
        drops == [] -> :replaced
        true -> :doubled
      end

    %{
      causes: uncovered_causes(entry, outcome),
      pointers: [],
      steps: uncovered_preconditions(entry) ++ no_command,
      blocks: uncovered_blocks(entry, command, index_statements(entry), drops)
    }
  end

  defp uncovered(_schema, entry) do
    %{
      causes: uncovered_causes(entry, :doubled),
      pointers: [pointer(:cover, entry.capture_via)],
      steps: [],
      blocks: []
    }
  end

  # What records beside or below the table and has to go once the command's own
  # trigger is there. A partition's trigger of that same name is not one: the
  # command takes it over, and PostgreSQL then refuses to drop it.
  defp uncovered_drops(schema, table, entry) do
    canonical = TriggerFindings.canonical_trigger_name(schema, table)

    removals(schema, table, entry.other_triggers, canonical) ++
      for below <- entry.captured_below,
          below.trigger != canonical,
          drop <- removals(below.schema, below.table, [below.trigger], canonical),
          do: drop
  end

  # `outcome` is what adding capture here would do to what already records:
  # nothing is offered (:kept), the command takes it over (:replaced), or it
  # records twice unless removed (:doubled).
  defp uncovered_cause(%{captured_below: [_ | _]}, :kept),
    do: ["Partitions below have their own capture."]

  defp uncovered_cause(%{captured_below: [_ | _]}, :replaced),
    do: ["Partitions below have their own capture. Adding it here replaces theirs."]

  defp uncovered_cause(%{captured_below: [_ | _]}, _outcome) do
    [
      "Partitions below have their own capture, " <>
        "so adding it here alone would record their changes twice."
    ]
  end

  defp uncovered_cause(%{other_triggers: [_ | _]}, :kept),
    do: ["A trigger with another name records changes here."]

  defp uncovered_cause(%{other_triggers: [_ | _]}, _outcome) do
    [
      "A trigger with another name records changes here, " <>
        "so adding capture alone would record them twice."
    ]
  end

  defp uncovered_cause(%{override_index: {:ok, columns, _statements}}, _outcome),
    do: ["No capture, and " | names_no_index(columns)]

  defp uncovered_cause(%{override_index: {:error, reason}}, _outcome),
    do: ["No capture, and " | unusable_key(reason)]

  defp uncovered_cause(%{identifiable?: false}, _outcome),
    do: ["No capture, and no primary key to identify rows."]

  defp uncovered_cause(_entry, _outcome), do: ["No capture, so changes aren't recorded."]

  # What records today is named first, then what is wrong with the entry.
  defp uncovered_causes(entry, outcome) do
    cause = uncovered_cause(entry, outcome)

    case entry.override_index do
      {:ok, columns, _statements} ->
        if recording?(entry), do: [cause, names_no_index(columns)], else: [cause]

      {:error, reason} ->
        if recording?(entry), do: [cause, unusable_key(reason)], else: [cause]

      nil ->
        [cause]
    end
  end

  defp recording?(entry), do: entry.other_triggers != [] or entry.captured_below != []

  defp index_statements(%{override_index: {:ok, _columns, statements}}), do: statements
  defp index_statements(_entry), do: []

  defp names_no_index(columns) do
    have = if length(columns) == 1, do: "has", else: "have"

    [{:code, "primary_key:"}, " names #{list(columns)}, which #{have} no unique index."]
  end

  defp unusable_key(:missing_column),
    do: [{:code, "primary_key:"}, " names a column the table doesn't have."]

  defp unusable_key({:partition_key, columns}),
    do: [{:code, "primary_key:"}, " leaves out #{list(columns)}, the partition key."]

  defp unusable_key(:partition_expression),
    do: [
      "this table is partitioned by an expression, so it can have no unique index for ",
      {:code, "primary_key:"},
      "."
    ]

  defp uncovered_preconditions(%{override_index: {:ok, _columns, _statements}}), do: []

  defp uncovered_preconditions(%{override_index: {:error, :partition_expression}}), do: []

  defp uncovered_preconditions(%{override_index: {:error, _reason}}), do: [[correct_entry()]]

  defp uncovered_preconditions(%{identifiable?: false}), do: [add_key()]
  defp uncovered_preconditions(%{override_unneeded?: true}), do: [remove_override()]
  defp uncovered_preconditions(_entry), do: []

  defp uncovered_blocks(_entry, nil, _index, _drops), do: []

  defp uncovered_blocks(entry, command, [], []) do
    follow_up = if entry.override_unneeded?, do: @apply_and_restart, else: @apply_migration

    [command_block(command, [follow_up], nil)]
  end

  defp uncovered_blocks(_entry, command, index, drops),
    do: numbered_blocks(command, index, drops)

  # Triggers under another name keep recording beside the one a command adds.
  # A duplicate finding with statements already removes them.
  defp other_drops(_schema, _table, _names, nil, _findings), do: []

  defp other_drops(schema, table, names, _command, findings) do
    canonical = TriggerFindings.canonical_trigger_name(schema, table)

    case duplicate(findings) do
      nil -> removals(schema, table, names, canonical)
      %{details: %{statements: _}} -> []
      %{details: %{extra: extra}} -> removals(schema, table, extra, canonical)
    end
  end

  defp duplicate(findings), do: Enum.find(findings, &(&1.code == :duplicate_capture_trigger))

  # The command generates capture for every table in the group, so each one's
  # other triggers are removed by the same migration.
  defp group_drops(_members, nil), do: []

  defp group_drops(members, _command) do
    Enum.flat_map(members, fn member ->
      kept = TriggerFindings.canonical_trigger_name(member.schema, member.table)

      removals(member.schema, member.table, member.other_triggers, kept)
    end)
  end

  defp group_preconditions(_members, nil), do: []

  defp group_preconditions(members, _command) do
    for member <- members, Enum.any?(member.findings, &blocks_migration?/1) do
      ["Fix #{member.schema}.#{member.table} too before you run this. Its row says how."]
    end
  end

  defp blocks_migration?(%{code: :pk_drift, details: %{reason: reason}}),
    do: reason in @blocking_reasons

  defp blocks_migration?(_finding), do: false

  defp restart?(findings),
    do:
      Enum.any?(
        findings,
        &match?(%{details: %{reason: :override_on_table_with_primary_key}}, &1)
      )

  # With no command to add a replacement, the operator picks what stays.
  defp choice(nil, findings) do
    case duplicate(findings) do
      %{details: details} when not is_map_key(details, :statements) ->
        [
          [
            "Keep one of #{both(details.triggers)} and remove the others in your own " <>
              "migration. Removing all of them stops recording."
          ]
        ]

      _finding ->
        []
    end
  end

  defp choice(_command, _findings), do: []

  defp both(names) do
    {last, rest} = List.pop_at(names, -1)

    "#{list(rest)} and #{last}"
  end

  # `names` removed in a migration that leaves the trigger `kept` recording.
  defp removals(schema, table, names, kept),
    do: Enum.map(names, &FixSQL.drop_beside(schema, table, &1, kept))

  # A table the host chose not to record still has to be fixed once it has
  # capture that does not work.
  defp listed(%{expected_gap?: true}, [_ | _]) do
    [
      [
        "Listed in ",
        {:code, "expected_uncovered_tables"},
        ", but its capture still needs a fix."
      ]
    ]
  end

  defp listed(_entry, _findings), do: []

  # SQL runs in this order: a trigger is turned on before others are dropped.
  defp rank(:capture_trigger_disabled), do: 0
  defp rank(:duplicate_capture_trigger), do: 1
  defp rank(_code), do: 2

  # A row with no fault of its own names the table that has one and offers
  # nothing, so twelve partitions do not show twelve copies of one fix.
  defp pointers(inherited_from, own, others) do
    cond do
      Enum.any?(own, &(&1.severity == :error)) ->
        []

      inherited_from ->
        [pointer(:parent, inherited_from)]

      true ->
        others
        |> Enum.map(&{&1.schema, &1.table})
        |> Enum.uniq()
        |> Enum.map(&pointer(:partition, &1))
    end
  end

  defp pointer(kind, {schema, table}), do: %{kind: kind, schema: schema, table: table}

  defp cause(%{code: :capture_trigger_disabled, details: %{enabled_state: "D"}}) do
    [
      "Capture is switched off, so changes aren't recorded. " <>
        "Changes made while it was off are not in history."
    ]
  end

  defp cause(%{code: :capture_trigger_disabled, details: %{enabled_state: "R"}}),
    do: ["Capture runs only during replication, so your app's changes aren't recorded."]

  defp cause(%{code: :duplicate_capture_trigger, details: %{inherited: _}}),
    do: ["This partition has its own capture on top of its parent's."]

  defp cause(%{code: :duplicate_capture_trigger, details: %{triggers: triggers}}),
    do: ["#{length(triggers)} capture triggers record every change more than once."]

  defp cause(%{code: :pk_drift, details: %{reason: :key_mismatch} = details}) do
    [
      "Capture records #{list(details.recorded_key)} as the key, " <>
        "but the table's key is #{list(details.expected_key)}."
    ]
  end

  defp cause(%{code: :pk_drift, details: %{reason: :recorded_column_missing} = details}) do
    [
      "Capture records key column #{list(details.missing_columns)}, " <>
        "which the table no longer has."
    ]
  end

  defp cause(%{code: :pk_drift, details: %{reason: :legacy_trigger_on_non_id_key} = details}) do
    [
      "An older trigger records ",
      {:code, "id"},
      ", but the table's key is #{list(details.expected_key)}."
    ]
  end

  defp cause(%{code: :pk_drift, details: %{reason: :no_primary_key}}),
    do: ["The table has no primary key, so a change can't be matched to its record."]

  defp cause(%{code: :pk_drift, details: %{reason: :override_without_qualifying_index} = details}),
    do: names_no_index(details.declared_key)

  defp cause(%{code: :pk_drift, details: %{reason: :override_on_table_with_primary_key}}),
    do: ["Config sets ", {:code, "primary_key:"}, " for a table that has a primary key."]

  defp cause(%{code: :shared_capture_function, schema: schema, table: table, details: details}) do
    others = List.delete(details.tables, "#{schema}.#{table}")

    ["Shares a capture function with #{list(others)}, so one can apply the other's field rules."]
  end

  defp cause(%{code: :legacy_trigger_no_pk_args}),
    do: ["An older release installed this trigger, so Threadline can't detect a key change."]

  defp cause(_finding), do: ["Threadline found a capture problem."]

  defp list(names), do: Enum.join(names, ", ")

  # What has to be true before the command below it can work.
  defp precondition(%{code: :pk_drift, details: %{reason: :no_primary_key}}), do: [add_key()]

  defp precondition(%{code: :pk_drift, details: %{reason: :override_on_table_with_primary_key}}),
    do: [remove_override()]

  defp precondition(%{
         code: :pk_drift,
         details: %{reason: :override_without_qualifying_index} = details
       })
       when not is_map_key(details, :statements) do
    case details do
      %{partition_key_missing: columns} ->
        [unusable_key({:partition_key, columns}) ++ [" ", correct_entry()]]

      %{partition_expression: true} ->
        [capitalized(unusable_key(:partition_expression))]

      _details ->
        [unusable_key(:missing_column) ++ [" ", correct_entry()]]
    end
  end

  defp precondition(_finding), do: []

  defp correct_entry, do: "Correct that entry, restart your app, then select Check again."

  defp capitalized(["this" <> rest | parts]), do: ["This" <> rest | parts]

  defp add_key do
    [
      "First add a primary key, or name a unique index as ",
      {:code, "primary_key:"},
      " in ",
      {:code, ":trigger_capture"},
      " and restart your app."
    ]
  end

  defp remove_override do
    [
      "First remove ",
      {:code, "primary_key:"},
      " from this table's ",
      {:code, ":trigger_capture"},
      " entry."
    ]
  end

  # The one command that covers every finding needing capture generated again,
  # or the sentence saying why none is shown. Generating capture for a partition
  # that already gets it from above would record its writes twice.
  defp command(schema, table, findings, members) do
    doubled = Enum.find(members, fn member -> Enum.any?(member.findings, &inherited?/1) end)

    cond do
      Enum.any?(findings, &inherited?/1) ->
        {nil, []}

      doubled ->
        {nil,
         [
           [
             "No command is shown yet: fix #{doubled.schema}.#{doubled.table} first. " <>
               "Its row says how."
           ]
         ]}

      true ->
        generate(command_tables(schema, table, findings, members), findings)
    end
  end

  defp inherited?(%{code: :duplicate_capture_trigger, details: details}),
    do: is_map_key(details, :inherited)

  defp inherited?(_finding), do: false

  defp generate(tables, findings) do
    case tables do
      [] ->
        {nil, []}

      tables ->
        context = if duplicate(findings), do: :duplicate, else: :regenerate

        case FixCommand.command(tables) do
          {:error, reason} -> {nil, [no_command(reason, context)]}
          command -> {command, []}
        end
    end
  end

  # A shared function is only fixed by regenerating every table that uses it.
  defp command_tables(schema, table, findings, []) do
    if Enum.any?(findings, &regenerates?/1), do: [{schema, table}], else: []
  end

  defp command_tables(schema, table, _findings, members) do
    [{schema, table} | Enum.map(members, &{&1.schema, &1.table})]
    |> Enum.sort_by(fn {s, t} -> "#{s}.#{t}" end)
  end

  defp regenerates?(%{code: :pk_drift, details: %{reason: reason}}),
    do: reason in @regenerating_reasons

  defp regenerates?(%{code: :legacy_trigger_no_pk_args}), do: true
  defp regenerates?(finding), do: missing_canonical?(finding)

  # Dropping the extra triggers would leave no capture at all.
  defp missing_canonical?(%{code: :duplicate_capture_trigger, details: details}),
    do: details.canonical not in details.triggers

  defp missing_canonical?(_finding), do: false

  # Why there is no command, and what to do. `context` is what the table has
  # now: nothing (:add), capture that would be lost (:keep), a fault to repair
  # (:regenerate) or several triggers (:duplicate).
  @keep "Keep the current capture: removing it stops recording."
  @unsafe "No command is shown because this name isn't safe to paste into a shell."
  @refused " refuses a table named like a Threadline table."

  defp no_command(:unsafe_name, :keep), do: ["#{@unsafe} #{@keep}"]
  defp no_command(:unsafe_name, :duplicate), do: [@unsafe]
  defp no_command(:unsafe_name, _context), do: ["#{@unsafe} Add capture with your own migration."]

  defp no_command(:threadline_name, context) do
    ["No command is shown: ", {:code, "mix threadline.gen.triggers"}, @refused] ++
      instead(context)
  end

  defp instead(:add),
    do: [
      " Rename it, or list it in ",
      {:code, "expected_uncovered_tables"},
      " and restart your app."
    ]

  defp instead(:keep), do: [" #{@keep}"]
  defp instead(:regenerate), do: [" Rename the table to regenerate its capture."]
  defp instead(:duplicate), do: []

  # At most one SQL block and one command. When dropping triggers needs capture
  # generated in the same migration, the two are numbered steps.
  defp blocks(schema, findings, command, drops, restart?) do
    numbered? =
      is_binary(command) and
        (drops != [] or Enum.any?(findings, &(missing_canonical?(&1) or index?(&1))))

    statements =
      statements(findings, drops, command, numbered? or Enum.any?(findings, &removes?/1))

    fix =
      if numbered? do
        # An index goes in before the trigger that needs it is created.
        index = Enum.flat_map(findings, &finding_index/1)

        numbered_blocks(command, index, statements -- index)
      else
        sql_blocks(statements, findings) ++ command_blocks(command, restart?)
      end

    fix ++ check_blocks(schema, findings)
  end

  # Step 1 writes a migration, and the code that follows goes before or after
  # what it wrote.
  defp numbered_blocks(command, before, rest) do
    code =
      Enum.reject(
        [{before, at_start(rest == [])}, {rest, at_end()}],
        fn {statements, _follow_up} -> statements == [] end
      )

    steps = if length(code) == 2, do: "steps 2 and 3", else: "step 2"
    add = "Add the code from #{steps} to the migration this writes."

    [command_block(command, [add], 1)] ++
      Enum.with_index(code, fn {statements, follow_up}, index ->
        migration_block(statements, follow_up, index + 2)
      end)
  end

  defp at_start(last?) do
    apply = if last?, do: ", apply it, then select Check again. ", else: ". "

    [
      "Add this at the start of ",
      {:code, "def up"},
      " in that migration" <> apply <> "Reads and writes to this table wait while it runs."
    ]
  end

  defp at_end do
    [
      "Add this at the end of ",
      {:code, "def up"},
      " in that migration, apply it, then select Check again."
    ]
  end

  # What goes into a migration has to run where the trigger to turn on does not
  # exist.
  defp statements(findings, drops, command, migration?) do
    off = left_off(findings, drops, command)

    findings
    |> Enum.reject(&(&1.code == :capture_trigger_disabled and &1.details.trigger in off))
    |> Enum.flat_map(&finding_statements(&1, migration?))
    |> Enum.concat(drops)
    |> Enum.uniq()
  end

  # The switched-off triggers that stay off: those about to be removed. Where no
  # command replaces several triggers, one of them is turned on, and only when
  # none of them records.
  defp left_off(findings, drops, command) do
    disabled =
      for %{code: :capture_trigger_disabled} = finding <- findings, do: finding.details.trigger

    case duplicate(findings) do
      nil ->
        removed_by(drops, findings)

      %{details: %{extra: extra} = details}
      when is_map_key(details, :statements) or is_binary(command) ->
        extra

      %{details: %{triggers: [_first | rest] = triggers}} ->
        if Enum.all?(triggers, &(&1 in disabled)), do: rest, else: disabled
    end
  end

  defp removed_by(drops, findings) do
    for %{code: :capture_trigger_disabled, details: %{trigger: trigger}} = finding <- findings,
        statement = FixSQL.drop(finding.schema, finding.table, trigger),
        Enum.any?(drops, &String.contains?(&1, statement)),
        do: trigger
  end

  # A finding whose own statements remove a trigger.
  defp removes?(%{code: :duplicate_capture_trigger, details: details}),
    do: is_map_key(details, :statements)

  defp removes?(_finding), do: false

  defp finding_statements(%{code: :capture_trigger_disabled, details: details} = finding, true) do
    [
      FixSQL.enable_if_present(
        finding.schema,
        finding.table,
        details.trigger,
        details.enabled_state
      )
    ]
  end

  defp finding_statements(%{details: details}, _migration?),
    do: Map.get(details, :statements, [])

  defp sql_blocks([], _findings), do: []

  # Extra triggers are removed in every environment, so through a migration.
  # Anything else is put right on this database.
  defp sql_blocks(statements, findings) do
    if Enum.any?(findings, &removes?/1),
      do: [migration_block(statements, sql_follow_up(findings), nil)],
      else: [block(:sql, statements, statements, sql_follow_up(findings), nil)]
  end

  defp migration_block(statements, follow_up, step),
    do: block(:migration, statements, Enum.map(statements, &FixSQL.execute/1), follow_up, step)

  defp block(kind, statements, lines, follow_up, step) do
    %{
      kind: kind,
      value: Enum.join(lines, "\n"),
      copy?: Enum.all?(statements, &FixSQL.pasteable?/1),
      follow_up: follow_up,
      step: step
    }
  end

  defp sql_follow_up(findings) do
    duplicate = Enum.find(findings, &removes?/1)
    index? = Enum.any?(findings, &index?/1)

    cond do
      duplicate ->
        [Enum.join(wait(index?) ++ [@add_to_migration] ++ keep_off(duplicate), " ")]

      index? ->
        [@index_wait <> " Run this, then select Check again."]

      true ->
        [@run_sql]
    end
  end

  defp index?(%{code: :pk_drift, details: details}), do: is_map_key(details, :statements)
  defp index?(_finding), do: false

  defp finding_index(finding),
    do: if(index?(finding), do: finding.details.statements, else: [])

  defp wait(true), do: [@index_wait]
  defp wait(false), do: []

  defp keep_off(%{details: %{inherited: _}}), do: ["Don't add capture to this partition again."]
  defp keep_off(_finding), do: []

  defp command_blocks(nil, _restart?), do: []

  defp command_blocks(command, restart?) do
    follow_up = if restart?, do: @apply_and_restart, else: @apply_migration

    [command_block(command, [follow_up], nil)]
  end

  defp command_block(command, follow_up, step),
    do: %{kind: :command, value: command, copy?: true, follow_up: follow_up, step: step}

  # A finding this module cannot turn into a fix sends the operator to the task
  # that prints it.
  defp check_blocks(schema, findings) do
    if Enum.all?(findings, &(&1.code in @known_codes)),
      do: [],
      else: [
        command_block(
          coverage_check(schema),
          ["Run this to see what to change, then select Check again."],
          nil
        )
      ]
  end

  defp coverage_check("public"), do: "mix threadline.health.coverage"

  defp coverage_check(schema) do
    if FixCommand.safe_name?(schema),
      do: "mix threadline.health.coverage --schema=#{schema}",
      else: "mix threadline.health.coverage --all-schemas"
  end
end
