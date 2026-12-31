defmodule Threadline.OperatorSurface.Coverage.FixBlocks do
  @moduledoc false

  # The text a Coverage row offers to copy and the line under each piece: what
  # runs on the database, what goes into a migration, and in what order.

  alias Threadline.Health.{Finding, FixCommand, FixSQL}

  @typedoc "One thing to copy; `follow_up` is sentence parts."
  @type block :: %{
          kind: :sql | :migration | :command,
          value: String.t(),
          copy?: boolean(),
          follow_up: [String.t() | {:code, String.t()}],
          step: pos_integer() | nil
        }

  @known_codes [
    :capture_trigger_disabled,
    :duplicate_capture_trigger,
    :pk_drift,
    :legacy_trigger_no_pk_args,
    :shared_capture_function,
    :capture_trigger_incomplete
  ]

  @run_sql "Run this on the database, then select Check again."
  @add_to_migration "Add this to a migration so every environment gets it, " <>
                      "apply it, then select Check again."
  @index_wait "Reads and writes to this table wait while this runs."
  @apply_migration "Apply the migration, then select Check again."
  @apply_and_restart "Apply the migration, restart your app, then select Check again."

  @doc false
  # The blocks for a table nothing records. `after_command` is what the same
  # migration has to run once the command's trigger is there.
  @spec uncovered(map(), String.t() | nil, [String.t()], [String.t()]) :: [block()]
  def uncovered(_entry, nil, _index, _after_command), do: []

  def uncovered(entry, command, [], []) do
    follow_up = if entry.override_unneeded?, do: @apply_and_restart, else: @apply_migration

    [command_block(command, [follow_up], nil)]
  end

  def uncovered(_entry, command, index, after_command),
    do: numbered_blocks(command, index, after_command)

  # At most one SQL block and one command. When dropping triggers needs capture
  # generated in the same migration, the two are numbered steps.
  #
  # `index_in_migration?` is set for a table with no trigger under Threadline's
  # name. Its command follows once the index exists, and runs wherever
  # migrations do, so the index has to be built there too. `also_index` is what
  # another table the command generates needs, and `cover` lists
  # `{finding_table, statement}` for triggers the command's migration has to set
  # to run during replication again.
  @doc false
  @spec row(String.t(), [Finding.t()], String.t() | nil, [String.t()], keyword()) :: [block()]
  def row(schema, findings, command, drops, opts) do
    cover = Keyword.get(opts, :cover, [])
    also_index = Keyword.get(opts, :also_index, [])
    findings = Enum.map(findings, &covered_by(&1, cover))
    numbered? = numbered?(command, findings, drops ++ cover ++ also_index)
    migration? = migration?(findings, Keyword.fetch!(opts, :index_in_migration?))
    statements = statements(findings, drops, command, numbered? or migration?, cover)

    fix =
      if numbered? do
        numbered_row(command, findings, statements, also_index, cover)
      else
        sql_blocks(statements, findings, migration?) ++
          command_blocks(command, Keyword.fetch!(opts, :restart?))
      end

    fix ++ check_blocks(schema, findings)
  end

  # Anything else the command's migration has to carry makes numbered steps.
  defp numbered?(nil, _findings, _carried), do: false

  defp numbered?(_command, findings, carried),
    do: carried != [] or Enum.any?(findings, &(missing_canonical?(&1) or index?(&1)))

  defp migration?(findings, index_in_migration?) do
    Enum.any?(findings, &removes?/1) or
      (index_in_migration? and Enum.any?(findings, &index?/1))
  end

  # An index goes in before the trigger that needs it is created.
  defp numbered_row(command, findings, statements, also_index, cover) do
    index = Enum.uniq(Enum.flat_map(findings, &finding_index/1) ++ also_index)
    rest = Enum.map(cover, &elem(&1, 1)) ++ (statements -- index)
    locked = if also_index == [], do: "this table", else: "these tables"

    numbered_blocks(command, index, rest, locked)
  end

  # Where the command's migration sets the kept trigger to run during
  # replication itself, a duplicate finding's own statement for that is left out.
  defp covered_by(%{code: :duplicate_capture_trigger, details: details} = finding, cover) do
    table = {finding.schema, finding.table}

    case details do
      %{statements: statements} ->
        if List.keymember?(cover, table, 0) do
          redundant =
            FixSQL.cover_replication(
              finding.schema,
              finding.table,
              details.canonical,
              details.extra
            )

          %{finding | details: %{details | statements: List.delete(statements, redundant)}}
        else
          finding
        end

      _by_hand ->
        finding
    end
  end

  defp covered_by(finding, _cover), do: finding

  # Step 1 writes a migration, and the code that follows goes before or after
  # what it wrote.
  defp numbered_blocks(command, before, rest, locked \\ "this table") do
    code =
      Enum.reject(
        [{before, at_start(rest == [], locked)}, {rest, at_end(rest)}],
        fn {statements, _follow_up} -> statements == [] end
      )

    steps = if length(code) == 2, do: "steps 2 and 3", else: "step 2"
    add = "Add the code from #{steps} to the migration this writes."

    [command_block(command, [add], 1)] ++
      Enum.with_index(code, fn {statements, follow_up}, index ->
        migration_block(statements, follow_up, index + 2)
      end)
  end

  defp at_start(last?, locked) do
    apply = if last?, do: ", apply it, then select Check again. ", else: ". "

    [
      "Add this at the start of ",
      {:code, "def up"},
      " in that migration" <> apply <> "Reads and writes to #{locked} wait while it runs."
    ]
  end

  # The generated `down` drops the new trigger, and nothing puts the removed
  # ones back.
  defp at_end(statements) do
    rollback =
      if Enum.any?(statements, &String.contains?(&1, "DROP TRIGGER")),
        do: " Rolling it back does not restore removed triggers.",
        else: ""

    [
      "Add this at the end of ",
      {:code, "def up"},
      " in that migration, apply it, then select Check again." <> rollback
    ]
  end

  # What goes into a migration has to run where the trigger to turn on does not
  # exist.
  defp statements(findings, drops, command, migration?, cover) do
    off = left_off(findings, drops, command) ++ switched_on(findings, cover)

    findings
    |> Enum.reject(&(&1.code == :capture_trigger_disabled and &1.details.trigger in off))
    |> Enum.flat_map(&finding_statements(&1, migration?))
    |> Enum.concat(drops)
    |> Enum.uniq()
  end

  # The triggers something else here already turns on: one the command's
  # migration covers, or a partition's copy that its duplicate finding keeps.
  defp switched_on(findings, cover) do
    covered =
      for %{code: :capture_trigger_disabled} = finding <- findings,
          List.keymember?(cover, {finding.schema, finding.table}, 0),
          do: finding.details.trigger

    case duplicate(findings) do
      %{details: %{kept: kept, statements: _}} -> [kept | covered]
      _other -> covered
    end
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
    mode = if details.enable_always, do: :always, else: :origin

    [FixSQL.enable_if_present(finding.schema, finding.table, details.trigger, mode)]
  end

  defp finding_statements(%{details: details}, _migration?),
    do: Map.get(details, :statements, [])

  defp sql_blocks([], _findings, _migration?), do: []

  # Extra triggers are removed in every environment, so through a migration.
  # Anything else is put right on this database.
  defp sql_blocks(statements, findings, migration?) do
    follow_up = sql_follow_up(findings, migration?)

    if migration?,
      do: [migration_block(statements, follow_up, nil)],
      else: [block(:sql, statements, statements, follow_up, nil)]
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

  defp sql_follow_up(findings, migration?) do
    duplicate = Enum.find(findings, &removes?/1)
    index? = Enum.any?(findings, &index?/1)

    cond do
      migration? ->
        kept = if duplicate, do: keep_off(duplicate), else: []

        [Enum.join(wait(index?) ++ [@add_to_migration] ++ kept, " ")]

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

  @doc false
  # The table's duplicate finding, or nil.
  @spec duplicate([Finding.t()]) :: Finding.t() | nil
  def duplicate(findings), do: Enum.find(findings, &(&1.code == :duplicate_capture_trigger))

  @doc false
  # A duplicate without Threadline's own trigger: dropping the extra ones would
  # leave no capture at all.
  @spec missing_canonical?(Finding.t()) :: boolean()
  def missing_canonical?(%{code: :duplicate_capture_trigger, details: details}),
    do: details.canonical not in details.triggers

  def missing_canonical?(_finding), do: false
end
