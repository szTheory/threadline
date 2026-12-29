defmodule Threadline.OperatorSurface.Coverage.Remediation do
  @moduledoc false

  # What one Coverage row says and offers, built from its Verdict entry: the
  # cause of each finding on the table, the other table to fix when the fault is
  # not its own, and text to copy that runs as written. It reads finding codes
  # and details, never a finding's message.

  alias Threadline.Health.{Finding, FixCommand}

  @typedoc "Sentence parts; `{:code, value}` renders as code."
  @type text :: [String.t() | {:code, String.t()}]

  @type block :: %{
          kind: :sql | :command,
          value: String.t(),
          copy?: boolean(),
          follow_up: text(),
          step: pos_integer() | nil
        }

  @type pointer :: %{kind: :parent | :partition, schema: String.t(), table: String.t()}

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

  @run_sql "Run this on the database, then select Check again."
  @add_to_migration "Add this to a migration so every environment gets it, " <>
                      "apply it, then select Check again."
  @add_with_capture "Add this to a migration that also adds capture, " <>
                      "apply it, then select Check again."
  @index_wait "Writes to this table wait while the index builds."
  @apply_migration "Apply the migration, then select Check again."
  @apply_and_restart "Apply the migration, restart your app, then select Check again."

  @doc false
  @spec for_entry(String.t(), Threadline.Health.Verdict.entry()) :: t()
  def for_entry(schema, %{table: table, findings: findings} = entry) do
    {own, others} =
      Enum.split_with(findings, &match?(%Finding{schema: ^schema, table: ^table}, &1))

    own = Enum.sort_by(own, &{&1.severity != :error, rank(&1.code)})

    {command, no_command} = command(schema, table, own)

    %{
      causes: own |> Enum.map(&cause/1) |> Enum.uniq(),
      pointers: pointers(entry.inherited_from, own, others),
      steps: Enum.uniq(Enum.flat_map(own, &precondition/1)) ++ no_command,
      blocks: blocks(schema, own, command)
    }
  end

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

  defp cause(%{code: :pk_drift, details: %{reason: :override_without_qualifying_index} = details}) do
    have = if length(details.declared_key) == 1, do: "has", else: "have"

    [
      {:code, "primary_key:"},
      " names #{list(details.declared_key)}, which #{have} no unique index."
    ]
  end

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
  defp precondition(%{code: :pk_drift, details: %{reason: :no_primary_key}}) do
    [
      [
        "First add a primary key, or name a unique index as ",
        {:code, "primary_key:"},
        " in ",
        {:code, ":trigger_capture"},
        " and restart your app."
      ]
    ]
  end

  defp precondition(%{code: :pk_drift, details: %{reason: :override_on_table_with_primary_key}}) do
    [
      [
        "First remove ",
        {:code, "primary_key:"},
        " from this table's ",
        {:code, ":trigger_capture"},
        " entry."
      ]
    ]
  end

  defp precondition(%{
         code: :pk_drift,
         details: %{reason: :override_without_qualifying_index} = details
       })
       when not is_map_key(details, :statements) do
    [
      [
        {:code, "primary_key:"},
        " names a column the table doesn't have. " <>
          "Correct that entry, restart your app, then select Check again."
      ]
    ]
  end

  defp precondition(_finding), do: []

  # The one command that covers every finding needing capture generated again,
  # or the sentence saying why none is shown.
  defp command(schema, table, findings) do
    case command_tables(schema, table, findings) do
      [] ->
        {nil, []}

      tables ->
        case FixCommand.command(tables) do
          {:error, reason} -> {nil, [no_command(reason)]}
          command -> {command, []}
        end
    end
  end

  # A shared function is only fixed by regenerating every table that uses it.
  defp command_tables(schema, table, findings) do
    shared =
      for %{code: :shared_capture_function, details: %{tables: tables}} <- findings,
          name <- tables,
          do: split(name)

    cond do
      shared != [] -> Enum.uniq(shared)
      Enum.any?(findings, &regenerates?/1) -> [{schema, table}]
      true -> []
    end
  end

  # A name holding a dot splits wrongly and then fails the command's name rule,
  # which is the right answer for it.
  defp split(qualified) do
    case String.split(qualified, ".", parts: 2) do
      [schema, table] -> {schema, table}
      [name] -> {name, name}
    end
  end

  defp regenerates?(%{code: :pk_drift, details: %{reason: reason}}),
    do: reason in @regenerating_reasons

  defp regenerates?(%{code: :legacy_trigger_no_pk_args}), do: true
  defp regenerates?(finding), do: missing_canonical?(finding)

  # Dropping the extra triggers would leave no capture at all.
  defp missing_canonical?(%{code: :duplicate_capture_trigger, details: details}),
    do: details.canonical not in details.triggers

  defp missing_canonical?(_finding), do: false

  defp no_command(:unsafe_name) do
    [
      "No command is shown because this name isn't safe to paste into a shell. " <>
        "Add capture with your own migration."
    ]
  end

  defp no_command(:threadline_name) do
    [
      "No command is shown: ",
      {:code, "mix threadline.gen.triggers"},
      " refuses a table named like a Threadline table. Rename it, or list it in ",
      {:code, "expected_uncovered_tables"},
      " and restart your app."
    ]
  end

  # At most one SQL block and one command. When dropping triggers needs capture
  # generated in the same migration, the two are numbered steps.
  defp blocks(schema, findings, command) do
    statements = statements(findings)

    numbered? =
      is_binary(command) and statements != [] and Enum.any?(findings, &missing_canonical?/1)

    fix =
      if numbered?,
        do: numbered_blocks(command, statements),
        else: sql_blocks(statements, findings) ++ command_blocks(command, findings)

    fix ++ check_blocks(schema, findings)
  end

  defp numbered_blocks(command, statements) do
    [
      command_block(command, ["Add the SQL from step 2 to the migration this writes."], 1),
      sql_block(
        statements,
        ["Add this to the migration from step 1, apply it, then select Check again."],
        2
      )
    ]
  end

  defp statements(findings) do
    dropped =
      for %{code: :duplicate_capture_trigger, details: %{extra: extra}} <- findings,
          name <- extra,
          do: name

    findings
    |> Enum.reject(fn
      %{code: :capture_trigger_disabled, details: %{trigger: trigger}} -> trigger in dropped
      _finding -> false
    end)
    |> Enum.flat_map(&Map.get(&1.details, :statements, []))
    |> Enum.uniq()
  end

  defp sql_blocks([], _findings), do: []

  defp sql_blocks(statements, findings),
    do: [sql_block(statements, sql_follow_up(findings), nil)]

  defp sql_block(statements, follow_up, step) do
    %{
      kind: :sql,
      value: Enum.join(statements, "\n"),
      # A control character in a name would not survive a paste.
      copy?: not Enum.any?(statements, &String.match?(&1, ~r/\p{Cc}/u)),
      follow_up: follow_up,
      step: step
    }
  end

  defp sql_follow_up(findings) do
    duplicate = Enum.find(findings, &(&1.code == :duplicate_capture_trigger))
    index? = Enum.any?(findings, &index?/1)

    cond do
      duplicate && missing_canonical?(duplicate) ->
        [@add_with_capture]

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

  defp wait(true), do: [@index_wait]
  defp wait(false), do: []

  defp keep_off(%{details: %{inherited: _}}), do: ["Don't add capture to this partition again."]
  defp keep_off(_finding), do: []

  defp command_blocks(nil, _findings), do: []

  defp command_blocks(command, findings) do
    restart? =
      Enum.any?(
        findings,
        &match?(%{details: %{reason: :override_on_table_with_primary_key}}, &1)
      )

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
