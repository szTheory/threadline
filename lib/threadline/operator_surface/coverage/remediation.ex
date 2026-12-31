defmodule Threadline.OperatorSurface.Coverage.Remediation do
  @moduledoc false

  # What one Coverage row says and offers, built from its Verdict entry: the
  # cause of each finding on the table, or that nothing records it, the other
  # table to fix when the fix is not its own, and text to copy that runs as
  # written. A setup no fix is proven for (see `CaptureSetup`) offers nothing
  # and says to fix it by hand. It reads finding codes and details, never a
  # finding's message.

  alias Threadline.Health.{Finding, FixCommand, FixSQL, TriggerFindings}
  alias Threadline.OperatorSurface.Coverage.{ByHand, FixBlocks}

  @typedoc "Sentence parts; `{:code, value}` renders as code."
  @type text :: [String.t() | {:code, String.t()}]

  @type block :: FixBlocks.block()

  @type pointer :: %{
          kind: :parent | :partition | :cover,
          schema: String.t(),
          table: String.t()
        }

  @type t :: %{
          causes: [text()],
          pointers: [pointer()],
          steps: [text()],
          blocks: [block()],
          by_hand?: boolean()
        }

  # Each of these is fixed by generating capture for the table again.
  @regenerating_reasons [
    :key_mismatch,
    :recorded_column_missing,
    :legacy_trigger_on_non_id_key,
    :no_primary_key,
    :override_on_table_with_primary_key
  ]

  @own_migration "Add capture with your own migration."
  @expression_key "This table is partitioned by an expression, so it can have no primary " <>
                    "key. " <> @own_migration

  # A migration that generates capture for a table with one of these stops.
  @blocking_reasons [
    :override_without_qualifying_index,
    :no_primary_key,
    :override_on_table_with_primary_key
  ]

  @doc false
  # A Covered table that Threadline could not check something about.
  @spec warned?(Threadline.Health.Verdict.entry()) :: boolean()
  def warned?(%{state: :covered, findings: findings}), do: findings != []
  def warned?(_entry), do: false

  @doc false
  @spec for_entry(String.t(), Threadline.Health.Verdict.entry()) :: t()
  def for_entry(schema, %{state: :not_covered} = entry) do
    case entry do
      %{capture_via: nil, by_hand: reason} when reason != nil -> uncovered_by_hand(schema, entry)
      _entry -> uncovered(schema, entry)
    end
  end

  def for_entry(schema, %{table: table, findings: findings} = entry) do
    {own, others} =
      Enum.split_with(findings, &match?(%Finding{schema: ^schema, table: ^table}, &1))

    own = Enum.sort_by(own, &{&1.severity != :error, rank(&1.code)})

    # A row with no fault of its own has nothing to fix by hand either.
    if entry.by_hand && own != [],
      do: found_by_hand(schema, entry, own, others),
      else: found(schema, entry, own, others)
  end

  defp uncovered_by_hand(schema, %{table: table} = entry) do
    %{
      causes: uncovered_causes(entry, :kept),
      pointers: [],
      steps: [ByHand.sentence({schema, table}, entry.by_hand)],
      blocks: [],
      by_hand?: true
    }
  end

  defp found_by_hand(schema, %{table: table} = entry, own, others) do
    %{
      causes: own |> Enum.map(&cause/1) |> Enum.uniq(),
      pointers: pointers(entry.inherited_from, own, others),
      steps: [ByHand.sentence({schema, table}, entry.by_hand)] ++ listed(entry, own),
      blocks: [],
      by_hand?: true
    }
  end

  defp found(schema, %{table: table} = entry, own, others) do
    {command, no_command} =
      schema
      |> command(table, own, entry.group)
      |> possible(entry)
      |> held(schema, entry)

    drops =
      other_drops(schema, table, entry.other_triggers, command, own) ++
        group_drops(entry.group, command)

    cover = cover(entry, command)

    steps =
      Enum.uniq(Enum.flat_map(own, &precondition(&1, entry))) ++
        group_preconditions(entry.group, command) ++
        no_command ++
        choice(command, entry.holds, own) ++
        repeat_options(entry, command) ++ cover_note(cover) ++ listed(entry, own)

    restart? = restart?(own ++ Enum.flat_map(entry.group, & &1.findings))

    opts = [
      restart?: restart?,
      index_in_migration?: entry.hand_made_only?,
      also_index: member_index_statements(entry.group, command),
      cover: cover
    ]

    %{
      causes: own |> Enum.map(&cause/1) |> Enum.uniq(),
      pointers: pointers(entry.inherited_from, own, others),
      steps: steps,
      blocks: FixBlocks.row(schema, own, command, drops, opts),
      by_hand?: false
    }
  end

  # A command whose migration would stop, or would record less than now, is not
  # shown; the row says why instead.
  defp held({command, _none}, schema, %{holds: [_ | _] = holds, table: table})
       when is_binary(command),
       do: {nil, Enum.map(holds, &ByHand.hold({schema, table}, &1))}

  defp held(command, _schema, _entry), do: command

  # No migration can give a table partitioned by an expression the key
  # capture needs.
  defp possible({command, _none}, %{expression_key?: true}) when is_binary(command),
    do: {nil, [[@expression_key]]}

  defp possible(generated, _entry), do: generated

  # The command creates its trigger to run in ordinary sessions only. Where
  # capture runs during replication now, the same migration sets it to again.
  defp cover(_entry, nil), do: []

  defp cover(entry, _command) do
    for {schema, table} <- entry.replicating,
        name = TriggerFindings.canonical_trigger_name(schema, table) do
      {{schema, table}, FixSQL.enable(schema, table, name, :always)}
    end
  end

  defp cover_note([]), do: []

  defp cover_note(_cover),
    do: [
      [
        {:code, "ENABLE ALWAYS"},
        " keeps capture running during replication, as it does now."
      ]
    ]

  # Nothing records a Not covered table under the name Threadline looks for. A
  # partition of an uncaptured parent gets its capture there.
  defp uncovered(schema, %{capture_via: nil, table: table} = entry) do
    context = if recording?(entry), do: :keep, else: :add

    # A `primary_key:` entry that no index could stand in for is put right
    # first: the command's migration would stop on it.
    generated =
      case {entry.override_index, FixCommand.command([{schema, table}])} do
        {{:error, _reason}, _command} -> {nil, []}
        {_index, {:error, reason}} -> {nil, [no_command(reason, context)]}
        {_index, command} -> {command, []}
      end

    {command, no_command} = generated |> possible(entry) |> held(schema, entry)

    # Without a command nothing replaces what records now, so nothing is removed.
    drops = if command, do: uncovered_drops(schema, table, entry), else: []
    cover = cover(entry, command)
    after_command = Enum.map(cover, &elem(&1, 1)) ++ drops

    outcome =
      cond do
        is_nil(command) -> :kept
        drops == [] -> :replaced
        true -> :doubled
      end

    %{
      causes: uncovered_causes(entry, outcome),
      pointers: [],
      steps:
        uncovered_preconditions(entry) ++
          no_command ++ repeat_options(entry, command) ++ cover_note(cover),
      blocks: FixBlocks.uncovered(entry, command, index_statements(entry), after_command),
      by_hand?: false
    }
  end

  defp uncovered(_schema, entry) do
    %{
      causes: uncovered_causes(entry, :doubled),
      pointers: [pointer(:cover, entry.capture_via)],
      steps: [],
      blocks: [],
      by_hand?: false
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

  defp uncovered_preconditions(%{override_index: {:error, :partition_expression}}),
    do: [[@own_migration]]

  # `possible/2` says why there is no command, and there is no key to add.
  defp uncovered_preconditions(%{expression_key?: true}), do: []

  defp uncovered_preconditions(%{override_index: {:error, _reason}}), do: [[correct_entry()]]

  defp uncovered_preconditions(%{identifiable?: false}), do: [add_key()]
  defp uncovered_preconditions(%{override_unneeded?: true}), do: [remove_override()]
  defp uncovered_preconditions(_entry), do: []

  # Triggers under another name keep recording beside the one a command adds.
  # A duplicate finding with statements already removes them.
  defp other_drops(_schema, _table, _names, nil, _findings), do: []

  defp other_drops(schema, table, names, _command, findings) do
    canonical = TriggerFindings.canonical_trigger_name(schema, table)

    case FixBlocks.duplicate(findings) do
      nil -> removals(schema, table, names, canonical)
      %{details: %{statements: _}} -> []
      %{details: %{extra: extra}} -> removals(schema, table, extra, canonical)
    end
  end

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

  # A missing index goes into this row's migration instead, so two tables that
  # both need one never each say the other comes first.
  defp blocks_migration?(%{code: :pk_drift, details: %{reason: reason} = details}),
    do: reason in @blocking_reasons and not is_map_key(details, :statements)

  defp blocks_migration?(_finding), do: false

  defp member_index_statements(_members, nil), do: []

  defp member_index_statements(members, _command) do
    for member <- members,
        %{code: :pk_drift, details: %{statements: statements}} <- member.findings,
        statement <- statements,
        do: statement
  end

  defp restart?(findings),
    do:
      Enum.any?(
        findings,
        &match?(%{details: %{reason: :override_on_table_with_primary_key}}, &1)
      )

  # The generator reads capture options from config. Columns left out of
  # before-values by a flag alone are not known here. (Before-values themselves
  # have to be in config before a command is shown.)
  defp repeat_options(%{before_values?: true}, command) when is_binary(command) do
    [
      [
        "Add ",
        {:code, "--except-columns"},
        " to the command if you used it before, so the same columns stay out of before-values."
      ]
    ]
  end

  defp repeat_options(_entry, _command), do: []

  # With no command to add a replacement, the operator picks what stays.
  defp choice(nil, [], findings) do
    case FixBlocks.duplicate(findings) do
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

  defp choice(_command, _holds, _findings), do: []

  defp both(names) do
    {last, rest} = List.pop_at(names, -1)

    "#{list(rest)} and #{last}"
  end

  # `names` removed in a migration that leaves the trigger `kept` recording.
  defp removals(schema, table, names, kept),
    do: Enum.map(names, &FixSQL.drop_beside(schema, table, &1, kept))

  # A table the host chose not to record still has to be fixed once it has
  # capture that does not work. A warning is not that.
  defp listed(%{expected_gap?: true}, findings) do
    if Enum.any?(findings, &(&1.severity == :error)),
      do: [
        [
          "Listed in ",
          {:code, "expected_uncovered_tables"},
          ", but its capture still needs a fix."
        ]
      ],
      else: []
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

  defp cause(%{code: :capture_trigger_incomplete, details: details}),
    do: ["Capture misses changes: #{Enum.join(TriggerFindings.gaps(details), "; ")}."]

  defp cause(%{code: :legacy_trigger_no_pk_args}),
    do: ["An older release installed this trigger, so Threadline can't detect a key change."]

  defp cause(_finding), do: ["Threadline found a capture problem."]

  defp list(names), do: Enum.join(names, ", ")

  # What has to be true before the command below it can work.
  defp precondition(%{code: :pk_drift, details: %{reason: :no_primary_key}}, entry),
    do: if(entry.expression_key?, do: [], else: [add_key()])

  defp precondition(finding, _entry), do: precondition(finding)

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
        [capitalized(unusable_key(:partition_expression)) ++ [" ", @own_migration]]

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
        context = if FixBlocks.duplicate(findings), do: :duplicate, else: :regenerate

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

  defp regenerates?(%{code: code})
       when code in [:legacy_trigger_no_pk_args, :capture_trigger_incomplete],
       do: true

  defp regenerates?(finding), do: FixBlocks.missing_canonical?(finding)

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
end
