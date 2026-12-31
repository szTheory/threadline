defmodule Threadline.Health.TriggerFindings do
  @moduledoc false

  alias Threadline.Capture.TriggerCaptureConfig
  alias Threadline.Health.{CaptureDecision, CaptureSetup, Finding, FindingFix, FixSQL}
  alias Threadline.Health.{KeyDriftFindings, TriggerCatalog}
  alias Threadline.StorageSchema

  @operations ~w(insert update delete)

  @doc false
  defdelegate canonical_trigger_name(schema, table), to: CaptureSetup, as: :canonical_name

  @doc false
  @spec codes() :: [Finding.code()]
  def codes do
    [
      :legacy_trigger_no_pk_args,
      :pk_drift,
      :shared_capture_function,
      :duplicate_capture_trigger,
      :capture_trigger_disabled,
      :capture_trigger_incomplete
    ]
  end

  @doc false
  @spec run(keyword()) :: [Finding.t()]
  def run(opts), do: opts |> run_with_all() |> elem(0)

  @doc false
  # One catalog pass returning {findings for the requested schemas, findings for
  # every schema, partition findings keyed by each ancestor, triggers partitions
  # declare keyed by each ancestor, declared trigger names keyed by
  # {schema, table}}. A partition can inherit a finding from a
  # parent in another schema, and a parent records wrongly when a partition
  # below it does. Telemetry counts the first list, and fires once.
  @spec run_with_all(keyword()) ::
          {[Finding.t()], [Finding.t()], %{{String.t(), String.t()} => [Finding.t()]},
           %{{String.t(), String.t()} => [map()]}, %{{String.t(), String.t()} => [String.t()]}}
  def run_with_all(opts) do
    repo = Keyword.fetch!(opts, :repo)
    requested_schemas = normalize_schema(opts)
    # Called unwrapped, so a malformed :trigger_capture config raises the
    # same ArgumentError TriggerCaptureConfig.load/0 raises.
    config = TriggerCaptureConfig.load()

    triggers =
      repo
      |> TriggerCatalog.threadline_triggers()
      |> reject_storage_own_tables()

    keys = TriggerCatalog.primary_keys(repo)
    columns = TriggerCatalog.live_columns(repo)
    shared_groups = shared_groups(repo)
    partitions = partitions(repo)

    # What the messages read to offer a command only where the row would.
    context = context(repo, shared_groups, partitions, [])

    # A partition that carries a copy of a trigger from above needs none of its
    # own, so its declared triggers are extras. The duplicate finding is what
    # there is to say about them: a key or enable fix would keep them.
    declared = Enum.reject(triggers, &inherits?(partitions, &1))
    copies = partitions |> Map.values() |> Enum.concat() |> Enum.filter(& &1.inherited?)

    below =
      partitions |> Map.values() |> Enum.flat_map(&inherited_copy_findings(&1, copies, context))

    doubled_fixes = doubled_fixes(declared, context)

    all_findings =
      (disabled_findings(declared, copies, context, doubled_fixes) ++
         Enum.map(below, &elem(&1, 0)) ++
         duplicate_findings(declared, context) ++
         incomplete_findings(declared, context) ++
         KeyDriftFindings.run(repo, declared, keys, columns, config, context) ++
         shared_findings(shared_groups, context))
      |> Enum.sort_by(&{&1.schema, &1.table, Atom.to_string(&1.code), &1.message})

    findings = filter_by_schema(all_findings, requested_schemas)

    emit_telemetry(findings)

    names = Enum.group_by(triggers, &{&1.schema, &1.table}, & &1.trigger)

    {findings, all_findings, by_ancestor(below), declared_below(partitions), names}
  end

  @doc false
  # What the messages read, for a surface that advises a command without running
  # the findings. `asked` are its tables, which may have no trigger.
  @spec decision_context(module(), [CaptureSetup.key()]) :: CaptureDecision.context()
  def decision_context(repo, asked),
    do: context(repo, shared_groups(repo), partitions(repo), asked)

  defp context(repo, shared_groups, partitions, asked) do
    CaptureDecision.context(
      repo,
      TriggerCatalog.capture_setup(repo),
      Enum.map(shared_groups, & &1.tables),
      doubled(partitions),
      asked
    )
  end

  defp partitions(repo) do
    repo
    |> TriggerCatalog.partition_triggers()
    |> reject_storage_own_tables()
    |> Enum.group_by(&{&1.schema, &1.table})
  end

  defp inherits?(partitions, %{schema: schema, table: table}),
    do: partitions |> Map.get({schema, table}, []) |> Enum.any?(& &1.inherited?)

  # The partitions with capture of their own beside a copy of their parent's.
  defp doubled(partitions) do
    for {table, rows} <- partitions,
        Enum.any?(rows, & &1.inherited?) and not Enum.all?(rows, & &1.inherited?),
        into: MapSet.new(),
        do: table
  end

  # `{finding, ancestors}` for one partition that has a copy of a trigger from
  # above: the copies switched off here, and the triggers it declares beside
  # them. While one of its own still fires, writes are not lost, so only the
  # duplicate is reported.
  defp inherited_copy_findings([%{ancestors: ancestors} | _] = rows, all_copies, context) do
    case Enum.split_with(rows, & &1.inherited?) do
      {[], _declared} ->
        []

      {copies, own} ->
        {doubled, remedy} =
          if own == [], do: {[], nil}, else: inherited_duplicate(copies, own, context)

        lost =
          if Enum.any?(own, &fires?/1),
            do: [],
            else:
              copies
              |> Enum.filter(&switched_off_here?/1)
              |> Enum.map(&disabled_finding(&1, enable_mode(&1, all_copies), context, remedy))

        Enum.map(lost ++ doubled, &{&1, ancestors})
    end
  end

  defp fires?(%{enabled: enabled}), do: enabled not in ["D", "R"]

  # A copy switched off together with its parent is left out; the parent's own
  # trigger reports that.
  defp switched_off_here?(%{parent_enabled: parent_enabled} = copy),
    do: not fires?(copy) and parent_enabled not in ["D", "R"]

  # Adding capture to a table above one of these would double its records.
  defp declared_below(partitions) do
    pairs =
      for rows <- Map.values(partitions),
          %{inherited?: false, ancestors: ancestors} = row <- rows,
          ancestor <- ancestors,
          do: {ancestor, Map.take(row, [:schema, :table, :trigger])}

    pairs |> Enum.sort() |> Enum.group_by(&elem(&1, 0), &elem(&1, 1))
  end

  defp by_ancestor(below) do
    pairs = for {finding, ancestors} <- below, ancestor <- ancestors, do: {ancestor, finding}

    Enum.group_by(pairs, &elem(&1, 0), &elem(&1, 1))
  end

  defp normalize_schema(opts) do
    case Keyword.fetch(opts, :schema) do
      :error ->
        nil

      {:ok, schema} when is_binary(schema) ->
        [schema]

      {:ok, [_ | _] = list} ->
        if Enum.all?(list, &is_binary/1) do
          list
        else
          invalid_schema!(list)
        end

      {:ok, other} ->
        invalid_schema!(other)
    end
  end

  @spec invalid_schema!(term()) :: no_return()
  defp invalid_schema!(value) do
    raise ArgumentError,
          ":schema must be a string or a non-empty list of strings, got: #{inspect(value)}"
  end

  defp reject_storage_own_tables(rows),
    do: Enum.reject(rows, &StorageSchema.owned_table?(&1.schema, &1.table))

  defp filter_by_schema(findings, nil), do: findings

  defp filter_by_schema(findings, schemas),
    do: Enum.filter(findings, &(&1.schema in schemas))

  defp emit_telemetry(findings) do
    errors = Enum.count(findings, &(&1.severity == :error))
    warnings = Enum.count(findings, &(&1.severity == :warning))
    Threadline.Telemetry.emit_findings_checked(errors, warnings)
  end

  # capture_trigger_disabled: a Threadline trigger that is disabled ('D') or
  # fires only for replica sessions ('R').
  defp disabled_findings(rows, copies, context, doubled_fixes) do
    rows
    |> Enum.filter(&(&1.enabled in ["D", "R"]))
    |> Enum.map(fn row ->
      remedy = Map.get(doubled_fixes, {row.schema, row.table, row.trigger})

      disabled_finding(row, enable_mode(row, copies), context, remedy)
    end)
  end

  # Enabling a partitioned table's trigger sets every partition's copy too, so
  # one that runs during replication has to be kept running.
  defp enable_mode(%{enabled: "R"}, _copies), do: :always

  defp enable_mode(%{schema: schema, table: table, trigger: name}, copies) do
    replicating? =
      Enum.any?(copies, fn copy ->
        copy.trigger == name and replicates?(copy) and {schema, table} in copy.ancestors
      end)

    if replicating?, do: :always, else: :origin
  end

  defp replicates?(%{enabled: enabled}), do: enabled in ["R", "A"]

  @doc false
  def disabled_finding(%{enabled: enabled} = trigger),
    do: disabled_finding(trigger, if(enabled == "R", do: :always, else: :origin))

  # `remedy`, where given, is what the table's duplicate finding says to do, and
  # this message says it instead of turning the trigger on.
  defp disabled_finding(row, mode, context \\ nil, remedy \\ nil) do
    %{schema: schema, table: table, trigger: trigger, enabled: enabled} = row
    statement = FixSQL.enable(schema, table, trigger, mode)
    fix = remedy || FindingFix.by_hand(context, {schema, table}) || statement

    %Finding{
      code: :capture_trigger_disabled,
      severity: :error,
      schema: schema,
      table: table,
      message: disabled_message(schema, table, trigger, enabled, FindingFix.labelled(fix)),
      details: %{
        trigger: trigger,
        enabled_state: enabled,
        enable_always: mode == :always,
        statements: [statement]
      }
    }
  end

  defp disabled_message(schema, table, trigger, "D", fix) do
    "#{schema}.#{table}: the capture trigger \"#{trigger}\" is disabled; writes are not " <>
      "being captured. #{fix}"
  end

  defp disabled_message(schema, table, trigger, "R", fix) do
    "#{schema}.#{table}: the capture trigger \"#{trigger}\" fires only for replica sessions " <>
      "under session_replication_role = replica; ordinary application writes are not being " <>
      "captured. #{fix}"
  end

  # capture_trigger_incomplete: every trigger under a name of Threadline's on a
  # table misses some change, so the table would read Covered when it is not.
  defp incomplete_findings(rows, context) do
    rows
    |> Enum.filter(&String.starts_with?(&1.trigger, "threadline_audit_"))
    |> Enum.group_by(&{&1.schema, &1.table})
    |> Enum.flat_map(fn {{schema, table}, group} ->
      if Enum.any?(group, &records_every_change?/1) do
        []
      else
        canonical = CaptureSetup.canonical_name(schema, table)
        sorted = Enum.sort_by(group, & &1.trigger)

        [incomplete_finding(Enum.find(sorted, hd(sorted), &(&1.trigger == canonical)), context)]
      end
    end)
  end

  defp records_every_change?(trigger) do
    trigger.per_row? and trigger.operations == @operations and not trigger.column_list? and
      not trigger.condition?
  end

  @doc false
  @spec incomplete_finding(map(), CaptureDecision.context() | nil) :: Finding.t()
  def incomplete_finding(%{schema: schema, table: table, trigger: name} = trigger, context \\ nil) do
    details = %{
      trigger: name,
      operations: trigger.operations,
      per_row: trigger.per_row?,
      column_list: trigger.column_list?,
      condition: trigger.condition?
    }

    fix = FindingFix.regenerate_fix(trigger, context)

    %Finding{
      code: :capture_trigger_incomplete,
      severity: :error,
      schema: schema,
      table: table,
      message:
        "#{schema}.#{table}: the capture trigger \"#{name}\" does not record every change: " <>
          "#{Enum.join(gaps(details), "; ")}. #{FindingFix.labelled(fix)}",
      details: details
    }
  end

  @doc false
  # The changes an incomplete trigger misses, from the finding's details.
  @spec gaps(map()) :: [String.t()]
  def gaps(details) do
    missing = @operations -- details.operations

    [
      missing != [] && "it doesn't run on #{Enum.join(missing, " or ")}",
      details.column_list && "it runs on an update only when listed columns change",
      details.condition && "its WHEN condition can skip changes",
      not details.per_row && "it runs once per statement, not once per row"
    ]
    |> Enum.filter(& &1)
  end

  # duplicate_capture_trigger: more than one Threadline trigger on the same
  # {schema, table} — the group key, never the bare table name, so same-named
  # tables in different schemas stay separate.
  defp duplicate_findings(rows, context) do
    rows
    |> Enum.group_by(&{&1.schema, &1.table})
    |> Enum.flat_map(fn {{schema, table}, group} ->
      duplicate_finding(schema, table, group, context)
    end)
  end

  # What a switched-off trigger's message says on a table with several, by
  # trigger. Turning one on beside another that fires would record every write
  # twice, so it says what the duplicate finding does.
  defp doubled_fixes(rows, context) do
    for {{schema, table}, [_, _ | _] = group} <- Enum.group_by(rows, &{&1.schema, &1.table}),
        {details, fix} = duplicate_remedy(schema, table, group, context),
        name <- details.triggers -- to_turn_on(group, details, context),
        into: %{},
        do: {{schema, table, name}, fix}
  end

  # The one trigger whose message still turns it on: the first by name, as the
  # Coverage page does, and only where all are off and there is nothing to run.
  defp to_turn_on([%{schema: schema, table: table} | _] = group, details, context) do
    if Map.has_key?(details, :statements) or Enum.any?(group, &fires?/1) or
         FindingFix.command?(context, {schema, table}),
       do: [],
       else: Enum.take(details.triggers, 1)
  end

  @doc false
  # The findings for one table's triggers: none when there is only one.
  @spec duplicate_finding(String.t(), String.t(), [map()], CaptureDecision.context() | nil) :: [
          Finding.t()
        ]
  def duplicate_finding(schema, table, group, context \\ nil)

  def duplicate_finding(_schema, _table, [_single], _context), do: []

  def duplicate_finding(schema, table, group, context) do
    {details, fix} = duplicate_remedy(schema, table, group, context)

    [
      %Finding{
        code: :duplicate_capture_trigger,
        severity: :error,
        schema: schema,
        table: table,
        message: duplicate_message(schema, table, details.triggers, fix),
        details: details
      }
    ]
  end

  # The details of a table's duplicate finding, and what it says to do.
  defp duplicate_remedy(schema, table, group, context) do
    names = group |> Enum.map(& &1.trigger) |> Enum.sort()
    canonical = CaptureSetup.canonical_name(schema, table)
    extra = Enum.reject(names, &(&1 == canonical))
    details = %{triggers: names, canonical: canonical, extra: extra}
    reason = FindingFix.by_hand(context, {schema, table})

    # Without Threadline's own trigger every name is an extra one, and SQL that
    # removed them all would stop recording. So there are no statements, and
    # none where a removal is not proven safe either.
    details =
      if canonical in names and reason == nil,
        do:
          Map.put(details, :statements, kept_statements(schema, table, group, canonical, extra)),
        else: details

    {details, reason || duplicate_fix(schema, table, group, details, context)}
  end

  # Where a trigger to be removed runs during replication and the kept one does
  # not, the kept one is set to first.
  defp kept_statements(schema, table, group, kept, extra) do
    kept_row = Enum.find(group, &(&1.trigger == kept))

    cover =
      if not match?(%{enabled: "A"}, kept_row) and replicating_names(group, extra) != [],
        do: [FixSQL.cover_replication(schema, table, kept, extra)],
        else: []

    cover ++ CaptureDecision.removals({schema, table}, extra, kept)
  end

  defp replicating_names(group, names) do
    for %{enabled: enabled, trigger: name} <- group,
        enabled in ["R", "A"],
        name in names,
        do: name
  end

  defp duplicate_message(schema, table, names, fix) do
    "#{schema}.#{table}: #{length(names)} Threadline capture triggers record every write more " <>
      "than once (#{Enum.join(names, ", ")}). #{FindingFix.labelled(fix)}"
  end

  # The message is run on this database by a person, so a kept trigger that is
  # off, or runs in fewer sessions than one removed, is turned on first.
  defp duplicate_fix(schema, table, group, %{statements: _} = details, _context) do
    %{extra: extra, canonical: kept} = details
    state = group |> Enum.find(%{}, &(&1.trigger == kept)) |> Map.get(:enabled)
    replicating? = state == "R" or replicating_names(group, extra) != []

    enable =
      cond do
        state in ["D", "R"] ->
          [FixSQL.enable(schema, table, kept, if(replicating?, do: :always, else: :origin))]

        state == "O" and replicating? ->
          [FixSQL.enable(schema, table, kept, :always)]

        true ->
          []
      end

    # No regenerate step: it would reset which sessions the kept trigger fires in
    # and drop before-values that were set only by a generator flag.
    Enum.join(enable ++ [drop_sentence(schema, table, extra)], " ")
  end

  defp duplicate_fix(schema, table, group, %{extra: extra, canonical: canonical}, context) do
    row = {schema, table}

    cover =
      if canonical && replicating_names(group, extra) != [],
        do: [FixSQL.enable(schema, table, canonical, :always)],
        else: []

    FindingFix.command_fix(context, row, CaptureDecision.command_tables(context, row),
      add: cover ++ CaptureDecision.removals(row, extra, canonical),
      in_words:
        "keep one of these triggers and remove the others in your own migration; " <>
          "removing all of them stops recording."
    )
  end

  # A copy cloned from a partitioned table cannot be dropped on its partition,
  # so the partition's declared triggers are the ones to drop. Generating
  # capture for the partition again would bring the duplicate back. Returns the
  # finding, in a list, and what it says to do.
  defp inherited_duplicate([%{schema: schema, table: table} = first | _] = copies, own, context) do
    inherited = copies |> Enum.map(& &1.trigger) |> Enum.sort()
    extra = own |> Enum.map(& &1.trigger) |> Enum.sort()
    names = Enum.sort(inherited ++ extra)
    copy = Enum.find(copies, first, &fires?/1)
    reason = FindingFix.by_hand(context, {schema, table})

    details = %{
      triggers: names,
      canonical: first.trigger,
      kept: copy.trigger,
      extra: extra,
      inherited: inherited
    }

    {fix, details} =
      if reason do
        {reason, details}
      else
        {sql, statements} = keep_copy(copy, own, extra)

        {Enum.join(sql, " "), Map.put(details, :statements, statements)}
      end

    remedy = fix <> " Do not generate capture for this partition again."

    finding = %Finding{
      code: :duplicate_capture_trigger,
      severity: :error,
      schema: schema,
      table: table,
      message:
        "#{schema}.#{table}: #{length(names)} Threadline capture triggers are on this " <>
          "partition (#{Enum.join(names, ", ")}), and each enabled one records every write. " <>
          "Inherited from the partitioned table above, and kept: #{Enum.join(inherited, ", ")}. " <>
          FindingFix.labelled(remedy),
      details: details
    }

    {[finding], remedy}
  end

  # `{statements to read, statements for a migration}` that leave only the copy
  # from above. It is turned on before the others go, whether or not one of them
  # records now, and set to run during replication where one of them does.
  defp keep_copy(%{schema: schema, table: table, trigger: kept} = copy, own, extra) do
    mode = if Enum.any?([copy | own], &replicates?/1), do: :always, else: :origin
    enable = FixSQL.enable(schema, table, kept, mode)

    {turn_on, in_migration} =
      cond do
        not fires?(copy) ->
          {[enable], [FixSQL.enable_if_present(schema, table, kept, mode)]}

        mode == :always and copy.enabled != "A" ->
          {[enable], [FixSQL.cover_replication(schema, table, kept, extra)]}

        true ->
          {[], []}
      end

    {turn_on ++ Enum.map(extra, &FixSQL.drop(schema, table, &1)),
     in_migration ++ CaptureDecision.removals({schema, table}, extra, kept)}
  end

  defp drop_sentence(schema, table, names),
    do: Enum.map_join(names, " ", &FixSQL.drop(schema, table, &1))

  # shared_capture_function: one per-table capture function referenced by
  # Threadline triggers on more than one table. One finding is emitted per
  # affected table, every one naming every table that shares the function and,
  # where its row offers one, the single command that regenerates all of them
  # together — never one table at a time, since regenerating only one of a
  # colliding pair would leave the other applying the wrong redaction rules or
  # stop the migration. The storage schema's own audit tables are excluded from
  # each group the same way every other finding excludes them; a group left
  # with fewer than two tables after that is no longer a sharing problem and is
  # dropped.
  defp shared_groups(repo) do
    repo
    |> TriggerCatalog.shared_functions()
    |> Enum.map(fn group ->
      tables =
        Enum.reject(group.tables, fn {schema, table} ->
          StorageSchema.owned_table?(schema, table)
        end)

      %{group | tables: tables}
    end)
    |> Enum.filter(&(length(&1.tables) > 1))
  end

  defp shared_findings(groups, context),
    do: Enum.flat_map(groups, &shared_finding_group(&1, context))

  @doc false
  # One finding per table sharing a capture function.
  @spec shared_finding_group(map(), CaptureDecision.context() | nil) :: [Finding.t()]
  def shared_finding_group(
        %{function_schema: fschema, function: fname, tables: tables},
        context \\ nil
      ) do
    qualified_tables = tables |> Enum.map(fn {s, t} -> "#{s}.#{t}" end) |> Enum.sort()
    function_qualified = "#{fschema}.#{fname}"

    Enum.map(tables, fn {schema, table} ->
      fix = shared_fix(context, {schema, table}, tables)

      %Finding{
        code: :shared_capture_function,
        severity: :error,
        schema: schema,
        table: table,
        message: shared_message(schema, table, function_qualified, qualified_tables, fix),
        details: %{function: function_qualified, tables: qualified_tables}
      }
    end)
  end

  # Regenerating writes each table's own trigger. Where the row would not offer
  # the command, such as beside a trigger added by hand, neither does this.
  defp shared_fix(context, row, group) do
    FindingFix.by_hand(context, row) || shared_command(context, row, group)
  end

  defp shared_command(context, row, group) do
    tables =
      if context,
        do: CaptureDecision.command_tables(context, row),
        else: Enum.sort_by(group, fn {s, t} -> "#{s}.#{t}" end)

    FindingFix.command_fix(context, row, tables,
      add: CaptureDecision.cover(context, tables),
      in_words: "regenerate capture for these tables in one migration, then mix ecto.migrate."
    )
  end

  defp shared_message(schema, table, function_qualified, qualified_tables, fix) do
    qualified = "#{schema}.#{table}"
    others = Enum.reject(qualified_tables, &(&1 == qualified))

    "#{qualified}: its capture trigger's function #{function_qualified} is also used by " <>
      "#{Enum.join(others, ", ")}; #{qualified} may now apply another table's redaction " <>
      "rules. #{FindingFix.labelled(fix)}"
  end
end
