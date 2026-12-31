defmodule Threadline.Health.TriggerFindings do
  @moduledoc false

  alias Threadline.Capture.{Naming, TriggerCaptureConfig}
  alias Threadline.Health.{CaptureSetup, Finding, FixCommand, FixSQL, TriggerCatalog}
  alias Threadline.StorageSchema

  @operations ~w(insert update delete)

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
    shared_groups = TriggerCatalog.shared_functions(repo)

    partitions =
      repo
      |> TriggerCatalog.partition_triggers()
      |> reject_storage_own_tables()
      |> Enum.group_by(&{&1.schema, &1.table})

    setup = TriggerCatalog.capture_setup(repo)

    # A partition that carries a copy of a trigger from above needs none of its
    # own, so its declared triggers are extras. The duplicate finding is what
    # there is to say about them: a key or enable fix would keep them.
    declared = Enum.reject(triggers, &inherits?(partitions, &1))
    copies = partitions |> Map.values() |> Enum.concat() |> Enum.filter(& &1.inherited?)

    below =
      partitions |> Map.values() |> Enum.flat_map(&inherited_copy_findings(&1, copies, setup))

    all_findings =
      (disabled_findings(declared, copies) ++
         Enum.map(below, &elem(&1, 0)) ++
         duplicate_findings(declared, setup) ++
         incomplete_findings(declared, setup) ++
         key_findings(repo, declared, keys, columns, config, setup) ++
         shared_findings(shared_groups, declared))
      |> Enum.sort_by(&{&1.schema, &1.table, Atom.to_string(&1.code), &1.message})

    findings = filter_by_schema(all_findings, requested_schemas)

    emit_telemetry(findings)

    names = Enum.group_by(triggers, &{&1.schema, &1.table}, & &1.trigger)

    {findings, all_findings, by_ancestor(below), declared_below(partitions), names}
  end

  defp inherits?(partitions, %{schema: schema, table: table}),
    do: partitions |> Map.get({schema, table}, []) |> Enum.any?(& &1.inherited?)

  # `{finding, ancestors}` for one partition that has a copy of a trigger from
  # above: the copies switched off here, and the triggers it declares beside
  # them. While one of its own still fires, writes are not lost, so only the
  # duplicate is reported.
  defp inherited_copy_findings([%{ancestors: ancestors} | _] = rows, all_copies, setup) do
    case Enum.split_with(rows, & &1.inherited?) do
      {[], _declared} ->
        []

      {copies, own} ->
        lost =
          if Enum.any?(own, &fires?/1),
            do: [],
            else:
              copies
              |> Enum.filter(&switched_off_here?/1)
              |> Enum.map(&disabled_finding(&1, enable_mode(&1, all_copies)))

        doubled = if own == [], do: [], else: [inherited_duplicate(copies, own, setup)]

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
  defp disabled_findings(rows, copies) do
    rows
    |> Enum.filter(&(&1.enabled in ["D", "R"]))
    |> Enum.map(&disabled_finding(&1, enable_mode(&1, copies)))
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

  defp disabled_finding(%{schema: schema, table: table} = row, mode) do
    %{trigger: trigger, enabled: enabled} = row
    statement = FixSQL.enable(schema, table, trigger, mode)

    %Finding{
      code: :capture_trigger_disabled,
      severity: :error,
      schema: schema,
      table: table,
      message: disabled_message(schema, table, trigger, enabled, statement),
      details: %{
        trigger: trigger,
        enabled_state: enabled,
        enable_always: mode == :always,
        statements: [statement]
      }
    }
  end

  defp disabled_message(schema, table, trigger, "D", statement) do
    "#{schema}.#{table}: the capture trigger \"#{trigger}\" is disabled; writes are not " <>
      "being captured. Fix: #{statement}"
  end

  defp disabled_message(schema, table, trigger, "R", statement) do
    "#{schema}.#{table}: the capture trigger \"#{trigger}\" fires only for replica sessions " <>
      "under session_replication_role = replica; ordinary application writes are not being " <>
      "captured. Fix: #{statement}"
  end

  # capture_trigger_incomplete: every trigger under a name of Threadline's on a
  # table misses some change, so the table would read Covered when it is not.
  defp incomplete_findings(rows, setup) do
    rows
    |> Enum.filter(&String.starts_with?(&1.trigger, "threadline_audit_"))
    |> Enum.group_by(&{&1.schema, &1.table})
    |> Enum.flat_map(fn {{schema, table}, group} ->
      if Enum.any?(group, &records_every_change?/1) do
        []
      else
        canonical = canonical_trigger_name(schema, table)
        sorted = Enum.sort_by(group, & &1.trigger)

        [incomplete_finding(Enum.find(sorted, hd(sorted), &(&1.trigger == canonical)), setup)]
      end
    end)
  end

  defp records_every_change?(trigger) do
    trigger.per_row? and trigger.operations == @operations and not trigger.column_list? and
      not trigger.condition?
  end

  @doc false
  @spec incomplete_finding(map(), CaptureSetup.t() | nil) :: Finding.t()
  def incomplete_finding(%{schema: schema, table: table, trigger: name} = trigger, setup \\ nil) do
    details = %{
      trigger: name,
      operations: trigger.operations,
      per_row: trigger.per_row?,
      column_list: trigger.column_list?,
      condition: trigger.condition?
    }

    fix =
      case by_hand(setup, {schema, table}) do
        nil -> regenerate_fix(trigger, setup)
        reason -> "by hand. #{reason}"
      end

    %Finding{
      code: :capture_trigger_incomplete,
      severity: :error,
      schema: schema,
      table: table,
      message:
        "#{schema}.#{table}: the capture trigger \"#{name}\" does not record every change: " <>
          "#{Enum.join(gaps(details), "; ")}. Fix: #{fix}",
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

  # Why a table's triggers are not to be changed by a fix offered here, or nil.
  # Fixtures pass no setup.
  defp by_hand(nil, _table), do: nil

  defp by_hand(setup, table) do
    case CaptureSetup.by_hand(setup, table) do
      nil -> nil
      reason -> by_hand_reason(reason)
    end
  end

  defp by_hand_reason({:altered, _table, trigger}),
    do:
      "\"#{trigger}\" differs from the trigger Threadline creates. Replace it in your own migration."

  defp by_hand_reason({:function, {schema, table}, trigger}),
    do:
      "\"#{trigger}\" on #{schema}.#{table} uses another function, so removing it could lose " <>
        "what it records."

  defp by_hand_reason({:beside_partitions, _table, trigger}),
    do: "Removing \"#{trigger}\" would also remove it from the partitions."

  defp by_hand_reason({:levels, {schema, table}}),
    do: "Capture here overlaps with #{schema}.#{table} above. Keep it at one level."

  defp by_hand_reason({:partition_first, {schema, table}}),
    do: "Partition #{schema}.#{table} has its own capture, so fix that first."

  # duplicate_capture_trigger: more than one Threadline trigger on the same
  # {schema, table} — the group key, never the bare table name, so same-named
  # tables in different schemas stay separate.
  defp duplicate_findings(rows, setup) do
    rows
    |> Enum.group_by(&{&1.schema, &1.table})
    |> Enum.flat_map(fn {{schema, table}, group} ->
      duplicate_finding(schema, table, group, setup)
    end)
  end

  @doc false
  # The findings for one table's triggers: none when there is only one.
  @spec duplicate_finding(String.t(), String.t(), [map()], CaptureSetup.t() | nil) :: [
          Finding.t()
        ]
  def duplicate_finding(schema, table, group, setup \\ nil)

  def duplicate_finding(_schema, _table, [_single], _setup), do: []

  def duplicate_finding(schema, table, group, setup) do
    names = group |> Enum.map(& &1.trigger) |> Enum.sort()
    canonical = canonical_trigger_name(schema, table)
    extra = Enum.reject(names, &(&1 == canonical))
    details = %{triggers: names, canonical: canonical, extra: extra}
    reason = by_hand(setup, {schema, table})

    # Without Threadline's own trigger every name is an extra one, and SQL that
    # removed them all would stop recording. So there are no statements, and
    # none where a removal is not proven safe either.
    details =
      if canonical in names and reason == nil,
        do:
          Map.put(details, :statements, kept_statements(schema, table, group, canonical, extra)),
        else: details

    [
      %Finding{
        code: :duplicate_capture_trigger,
        severity: :error,
        schema: schema,
        table: table,
        message: duplicate_message(schema, table, group, details, reason),
        details: details
      }
    ]
  end

  # Where a trigger to be removed runs during replication and the kept one does
  # not, the kept one is set to first.
  defp kept_statements(schema, table, group, kept, extra) do
    kept_row = Enum.find(group, &(&1.trigger == kept))

    cover =
      if not match?(%{enabled: "A"}, kept_row) and replicating_names(group, extra) != [],
        do: [FixSQL.cover_replication(schema, table, kept, extra)],
        else: []

    cover ++ removals(schema, table, extra, kept)
  end

  defp replicating_names(group, names) do
    for %{enabled: enabled, trigger: name} <- group,
        enabled in ["R", "A"],
        name in names,
        do: name
  end

  @doc false
  # The name `gen.triggers` gives this table's trigger, or nil if it has none.
  def canonical_trigger_name(schema, table) do
    Naming.trigger_name(%{schema: schema, table: table})
  rescue
    ArgumentError -> nil
  end

  # The `extra` triggers removed in a migration that leaves `kept` in place.
  defp removals(schema, table, extra, kept),
    do: Enum.map(extra, &FixSQL.drop_beside(schema, table, &1, kept))

  defp duplicate_message(schema, table, group, %{triggers: names} = details, reason) do
    fix =
      if reason,
        do: "by hand. #{reason}",
        else: duplicate_fix(schema, table, group, details)

    "#{schema}.#{table}: #{length(names)} Threadline capture triggers record every write more " <>
      "than once (#{Enum.join(names, ", ")}). Fix: #{fix}"
  end

  # The message is run on this database by a person, so a kept trigger that is
  # off, or runs in fewer sessions than one removed, is turned on first.
  defp duplicate_fix(schema, table, group, %{extra: extra, canonical: kept, statements: _}) do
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

    Enum.join(enable ++ [drop_sentence(schema, table, extra)], " ") <>
      " then #{regenerate(schema, table)} to confirm the canonical trigger."
  end

  defp duplicate_fix(schema, table, group, %{extra: extra, canonical: canonical}) do
    case FixCommand.command([{schema, table}]) do
      {:error, _reason} ->
        "keep one of these triggers and remove the others in your own migration; " <>
          "removing all of them stops recording."

      command ->
        cover =
          if replicating_names(group, extra) != [],
            do: FixSQL.enable(schema, table, canonical, :always) <> " ",
            else: ""

        "#{command}, add #{cover}#{drop_sentence(schema, table, extra)} " <>
          "to the end of def up in the migration it writes, then mix ecto.migrate."
    end
  end

  # A copy cloned from a partitioned table cannot be dropped on its partition,
  # so the partition's declared triggers are the ones to drop. Generating
  # capture for the partition again would bring the duplicate back.
  defp inherited_duplicate([%{schema: schema, table: table} = first | _] = copies, own, setup) do
    inherited = copies |> Enum.map(& &1.trigger) |> Enum.sort()
    extra = own |> Enum.map(& &1.trigger) |> Enum.sort()
    names = Enum.sort(inherited ++ extra)
    copy = Enum.find(copies, first, &fires?/1)
    reason = by_hand(setup, {schema, table})

    details = %{
      triggers: names,
      canonical: first.trigger,
      kept: copy.trigger,
      extra: extra,
      inherited: inherited
    }

    {fix, details} =
      if reason do
        {"by hand. #{reason}", details}
      else
        {sql, statements} = keep_copy(copy, own, extra)

        {Enum.join(sql, " "), Map.put(details, :statements, statements)}
      end

    %Finding{
      code: :duplicate_capture_trigger,
      severity: :error,
      schema: schema,
      table: table,
      message:
        "#{schema}.#{table}: #{length(names)} Threadline capture triggers are on this " <>
          "partition (#{Enum.join(names, ", ")}), and each enabled one records every write. " <>
          "Inherited from the partitioned table above, and kept: #{Enum.join(inherited, ", ")}. " <>
          "Fix: #{fix} " <>
          "Do not generate capture for this partition again.",
      details: details
    }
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
     in_migration ++ removals(schema, table, extra, kept)}
  end

  defp drop_sentence(schema, table, names),
    do: Enum.map_join(names, " ", &FixSQL.drop(schema, table, &1))

  # legacy_trigger_no_pk_args / pk_drift: compares the CANONICAL Threadline
  # trigger's recorded key set (from tgargs, or the legacy implicit {"id"}
  # for a no-argument trigger) against its expected key set — the set
  # `mix threadline.gen.triggers` would record if run now. Only the
  # canonical trigger per {schema, table} is checked: an extra/duplicate
  # trigger already gets its own :duplicate_capture_trigger finding, and
  # checking it too would double-report the same underlying problem (or, for
  # a no-argument copy trigger, misreport a legacy-key warning for a trigger
  # that is going to be dropped anyway). When no trigger in a duplicated
  # group matches the canonical name, the key check is skipped for that
  # table until the duplicates are resolved.
  #
  # Set equality only: recorded/expected are MapSets, never sorted-list
  # comparisons, and no column name is ever downcased or trimmed.
  defp key_findings(repo, triggers, keys, columns, config, setup) do
    triggers
    |> Enum.group_by(&{&1.schema, &1.table})
    |> Enum.flat_map(fn {{schema, table}, group} ->
      case canonical_trigger_for_key_check(schema, table, group) do
        nil -> []
        trigger -> key_finding(repo, trigger, keys, columns, config, setup)
      end
    end)
  end

  defp canonical_trigger_for_key_check(_schema, _table, [single]), do: single

  defp canonical_trigger_for_key_check(schema, table, group) do
    canonical_name = canonical_trigger_name(schema, table)
    Enum.find(group, &(&1.trigger == canonical_name))
  end

  defp key_finding(repo, trigger, keys, columns, config, setup) do
    recorded = recorded_key(trigger)
    {expected, unresolved_reason, unresolved_extra} = expected_key(repo, trigger, keys, config)
    live_cols = Map.get(columns, trigger.relid, MapSet.new())
    missing = missing_key_columns(trigger, unresolved_reason, recorded, live_cols)

    cond do
      unresolved_reason != nil ->
        extra =
          with_index_statements(
            unresolved_extra,
            unresolved_reason,
            repo,
            trigger,
            config,
            live_cols
          )

        [pk_drift(trigger, recorded, expected, unresolved_reason, extra, setup)]

      missing != [] ->
        [
          pk_drift(
            trigger,
            recorded,
            expected,
            :recorded_column_missing,
            %{missing_columns: Enum.sort(missing)},
            setup
          )
        ]

      trigger.nargs == 0 and MapSet.equal?(expected, MapSet.new(["id"])) ->
        [legacy_warning(trigger, recorded, expected, setup)]

      trigger.nargs == 0 ->
        [pk_drift(trigger, recorded, expected, :legacy_trigger_on_non_id_key, %{}, setup)]

      not MapSet.equal?(recorded, expected) ->
        [pk_drift(trigger, recorded, expected, :key_mismatch, %{}, setup)]

      true ->
        []
    end
  end

  # What is known about the index a `primary_key:` override lacks: the
  # statements that build it, or why no statement would work.
  defp with_index_statements(
         extra,
         :override_without_qualifying_index,
         repo,
         %{schema: schema, table: table, relid: relid},
         config,
         live_cols
       ) do
    declared = override_columns(config, "#{schema}.#{table}")

    case override_index(repo, schema, table, relid, declared, live_cols) do
      {:ok, statements} -> Map.put(extra, :statements, statements)
      {:error, {:partition_key, columns}} -> Map.put(extra, :partition_key_missing, columns)
      {:error, :partition_expression} -> Map.put(extra, :partition_expression, true)
      {:error, :missing_column} -> extra
    end
  end

  defp with_index_statements(extra, _reason, _repo, _trigger, _config, _live_cols), do: extra

  @doc false
  # The statements that build the unique index a `primary_key:` entry needs, or
  # why PostgreSQL would refuse them.
  @spec override_index(
          module(),
          String.t(),
          String.t(),
          integer(),
          [String.t()],
          MapSet.t(String.t())
        ) ::
          {:ok, [String.t()]}
          | {:error,
             :missing_column | :partition_expression | {:partition_key, [String.t(), ...]}}
  def override_index(repo, schema, table, relid, declared, live_cols) do
    partition_key = TriggerCatalog.partition_key(repo, relid)

    cond do
      not Enum.all?(declared, &MapSet.member?(live_cols, &1)) -> {:error, :missing_column}
      nil in partition_key -> {:error, :partition_expression}
      partition_key -- declared != [] -> {:error, {:partition_key, partition_key -- declared}}
      true -> {:ok, FixSQL.index(schema, table, declared)}
    end
  end

  defp recorded_key(%{nargs: 0}), do: MapSet.new(["id"])
  defp recorded_key(%{args: args}), do: MapSet.new(args)

  # A recorded column is missing (renamed or dropped) only when no live
  # column of the table matches it under any case — a column that exists
  # under different casing is a byte-exact :key_mismatch, not a rename, so
  # this is the one comparison in this module that folds case, and only to
  # pick a reason, never to decide whether recorded == expected.
  defp missing_key_columns(%{nargs: nargs}, unresolved_reason, _recorded, _live_cols)
       when nargs == 0 or not is_nil(unresolved_reason),
       do: []

  defp missing_key_columns(_trigger, _unresolved_reason, recorded, live_cols) do
    live_lower = MapSet.new(live_cols, &String.downcase/1)

    recorded
    |> MapSet.to_list()
    |> Enum.reject(&MapSet.member?(live_lower, String.downcase(&1)))
  end

  # Expected key set: the configured primary_key: override when a qualifying
  # index exists, else the live primary key, else none — the same
  # resolution `mix threadline.gen.triggers` performs. Returns
  # {expected_or_nil, unresolved_reason_or_nil, extra_details_map}.
  defp expected_key(repo, trigger, keys, config) do
    qualified = "#{trigger.schema}.#{trigger.table}"
    live_pk = Map.get(keys, trigger.relid)

    case override_columns(config, qualified) do
      nil ->
        case live_pk do
          nil -> {nil, :no_primary_key, %{}}
          cols -> {MapSet.new(cols), nil, %{}}
        end

      declared ->
        override_expected_key(repo, trigger.relid, declared, live_pk)
    end
  end

  defp override_expected_key(_repo, _relid, declared, live_pk) when not is_nil(live_pk) do
    {nil, :override_on_table_with_primary_key, %{declared_key: Enum.sort(declared)}}
  end

  defp override_expected_key(repo, relid, declared, nil) do
    if TriggerCatalog.qualifying_override_index?(repo, relid, declared) do
      {MapSet.new(declared), nil, %{}}
    else
      {nil, :override_without_qualifying_index, %{declared_key: Enum.sort(declared)}}
    end
  end

  @doc false
  # The `primary_key:` columns configured for a `schema.table` name, or nil.
  def override_columns(config, qualified) do
    Enum.find_value(config, fn {key, entry} ->
      if Naming.qualified(key) == qualified, do: Keyword.get(entry, :primary_key)
    end)
  end

  defp sorted_key(nil), do: nil
  defp sorted_key(set), do: set |> MapSet.to_list() |> Enum.sort()

  # The command a message offers, or the same instruction in words when the
  # names cannot go into one.
  defp regenerate(schema, table),
    do: regenerate_command([{schema, table}], "regenerate capture for this table")

  defp regenerate_command(tables, in_words) do
    case FixCommand.command(tables) do
      {:error, _reason} -> in_words
      command -> command
    end
  end

  @doc false
  @spec legacy_warning(map(), MapSet.t(), MapSet.t(), CaptureSetup.t() | nil) :: Finding.t()
  def legacy_warning(%{schema: schema, table: table} = trigger, recorded, expected, setup \\ nil) do
    %Finding{
      code: :legacy_trigger_no_pk_args,
      severity: :warning,
      schema: schema,
      table: table,
      message: legacy_warning_message(trigger, setup),
      details: %{
        trigger: trigger.trigger,
        recorded_key: sorted_key(recorded),
        expected_key: sorted_key(expected)
      }
    }
  end

  defp legacy_warning_message(%{schema: schema, table: table, trigger: name} = trigger, setup) do
    qualified = "#{schema}.#{table}"

    "#{qualified}: the capture trigger \"#{name}\" was installed before primary keys " <>
      "were recorded (it has no trigger arguments) and still records the id column. " <>
      "Fix: #{regenerate_fix(trigger, setup)}"
  end

  # A trigger added by hand keeps recording beside the one the command writes,
  # so the same migration has to remove it. One that calls another function may
  # record more than the new trigger would, so it is not removed for the reader,
  # and nor is one the page would not remove. The command's trigger runs in
  # ordinary sessions only, so capture that runs during replication is set to
  # again in the same migration.
  defp regenerate_fix(%{schema: schema, table: table, trigger: name} = trigger, setup) do
    canonical = canonical_trigger_name(schema, table)
    command = FixCommand.command([{schema, table}])
    cover = cover_after_command(setup, schema, table, canonical)
    plain = "#{regenerate(schema, table)}, then mix ecto.migrate."

    cond do
      canonical in [nil, name] or not is_binary(command) ->
        if cover == [],
          do: plain,
          else: "#{add_to_migration(command, cover)}"

      not default_function?(trigger) ->
        "by hand. This trigger was added by hand and calls another function, so " <>
          "removing it could lose what it records."

      reason = by_hand(setup, {schema, table}) ->
        "by hand. #{reason}"

      true ->
        add_to_migration(command, cover ++ [FixSQL.drop(schema, table, name)])
    end
  end

  defp cover_after_command(nil, _schema, _table, _canonical), do: []

  defp cover_after_command(setup, schema, table, canonical) do
    if canonical && CaptureSetup.replicates?(setup, {schema, table}),
      do: [FixSQL.enable(schema, table, canonical, :always)],
      else: []
  end

  defp add_to_migration(command, statements) when is_binary(command) do
    "#{command}, add #{Enum.join(statements, " ")} " <>
      "to the end of def up in the migration it writes, then mix ecto.migrate."
  end

  defp add_to_migration(_no_command, _statements),
    do: "regenerate capture for this table, then mix ecto.migrate."

  defp default_function?(trigger) do
    Map.get(trigger, :function) == "threadline_capture_changes" and
      Map.get(trigger, :function_schema) == StorageSchema.get()
  end

  @doc false
  @spec pk_drift(map(), MapSet.t(), MapSet.t() | nil, atom(), map(), CaptureSetup.t() | nil) ::
          Finding.t()
  def pk_drift(trigger, recorded, expected, reason, extra, setup \\ nil) do
    %{schema: schema, table: table} = trigger

    %Finding{
      code: :pk_drift,
      severity: :error,
      schema: schema,
      table: table,
      message: pk_drift_message(trigger, recorded, expected, reason, extra, setup),
      details:
        Map.merge(
          %{
            trigger: trigger.trigger,
            recorded_key: sorted_key(recorded),
            expected_key: sorted_key(expected),
            reason: reason
          },
          extra
        )
    }
  end

  defp pk_drift_message(
         %{schema: schema, table: table, trigger: name} = trigger,
         recorded,
         expected,
         reason,
         extra,
         setup
       ) do
    qualified = "#{schema}.#{table}"
    recorded_str = format_key(recorded)

    "#{qualified}: the capture trigger \"#{name}\" recorded key #{recorded_str}, but " <>
      pk_drift_reason_text(qualified, expected, reason, extra) <>
      " Fix: #{regenerate_fix(trigger, setup)}"
  end

  defp pk_drift_reason_text(_qualified, expected, :key_mismatch, _extra) do
    "the expected key is #{format_key(expected)}."
  end

  defp pk_drift_reason_text(qualified, expected, :legacy_trigger_on_non_id_key, _extra) do
    "it has no trigger arguments (a legacy no-argument trigger implicitly records id), " <>
      "while #{qualified}'s expected key is #{format_key(expected)}."
  end

  defp pk_drift_reason_text(qualified, _expected, :no_primary_key, _extra) do
    "#{qualified} has no primary key and no configured override, so its expected key " <>
      "could not be resolved. Declare one with: " <>
      ~s(config :threadline, :trigger_capture, tables: %{"#{qualified}" => ) <>
      ~s([primary_key: ["column_name"]]}, backed by a unique index over NOT NULL columns.)
  end

  defp pk_drift_reason_text(qualified, _expected, :override_without_qualifying_index, extra) do
    declared = extra |> Map.fetch!(:declared_key) |> format_key_list()

    "the configured primary_key: override #{declared} for #{qualified} has no qualifying " <>
      "unique index. " <> index_advice(extra)
  end

  defp pk_drift_reason_text(qualified, _expected, :override_on_table_with_primary_key, extra) do
    declared = extra |> Map.fetch!(:declared_key) |> format_key_list()

    "#{qualified} already has a primary key, so its configured primary_key: override " <>
      "#{declared} is not needed. Remove primary_key: from this table's :trigger_capture entry."
  end

  defp pk_drift_reason_text(qualified, _expected, :recorded_column_missing, extra) do
    missing = extra |> Map.fetch!(:missing_columns) |> format_key_list()

    "the recorded column(s) #{missing} no longer exist on #{qualified} (renamed or dropped)."
  end

  defp index_advice(%{partition_key_missing: columns}) do
    "The table is partitioned by #{Enum.join(columns, ", ")}, so a unique index has to " <>
      "include it. Correct that primary_key: entry."
  end

  defp index_advice(%{partition_expression: true}) do
    "The table is partitioned by an expression, so PostgreSQL allows it no unique index."
  end

  defp index_advice(_extra) do
    "Create a unique, non-partial, immediate index over exactly those NOT NULL columns."
  end

  defp format_key(nil), do: "none"
  defp format_key(set), do: set |> sorted_key() |> format_key_list()

  defp format_key_list(list), do: "(" <> Enum.join(list, ", ") <> ")"

  # shared_capture_function: one per-table capture function referenced by
  # Threadline triggers on more than one table. One finding is emitted per
  # affected table, every one naming every table that shares the function
  # and the single fix command that regenerates all of them together —
  # never one table at a time, since regenerating only one of a colliding
  # pair would leave the other applying the wrong redaction rules or stop
  # the migration. The storage schema's own audit tables are excluded from
  # each group the same way every other finding excludes them; a group left
  # with fewer than two tables after that is no longer a sharing problem
  # and is dropped.
  defp shared_findings(groups, declared) do
    hand_named =
      for %{schema: schema, table: table, trigger: name} <- declared,
          canonical_trigger_name(schema, table) not in [nil, name],
          into: MapSet.new(),
          do: {schema, table}

    groups
    |> Enum.map(fn group ->
      tables =
        Enum.reject(group.tables, fn {schema, table} ->
          StorageSchema.owned_table?(schema, table)
        end)

      group
      |> Map.put(:tables, tables)
      |> Map.put(:hand_named, Enum.filter(tables, &MapSet.member?(hand_named, &1)))
    end)
    |> Enum.filter(&(length(&1.tables) > 1))
    |> Enum.flat_map(&shared_finding_group/1)
  end

  @doc false
  # One finding per table sharing a capture function.
  @spec shared_finding_group(map()) :: [Finding.t()]
  def shared_finding_group(%{function_schema: fschema, function: fname, tables: tables} = group) do
    qualified_tables = tables |> Enum.map(fn {s, t} -> "#{s}.#{t}" end) |> Enum.sort()
    function_qualified = "#{fschema}.#{fname}"
    fix = shared_fix(tables, Map.get(group, :hand_named, []))

    Enum.map(tables, fn {schema, table} ->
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

  # Regenerating writes each table's own trigger. One added by hand would keep
  # recording beside it, or stop the migration.
  defp shared_fix(tables, []) do
    command =
      tables
      |> Enum.sort_by(fn {s, t} -> "#{s}.#{t}" end)
      |> regenerate_command("regenerate capture for these tables in one migration")

    "#{command}, then mix ecto.migrate."
  end

  defp shared_fix(_tables, hand_named) do
    named = Enum.map_join(hand_named, ", ", fn {s, t} -> "#{s}.#{t}" end)

    "by hand. A trigger on #{named} was added by hand, so regenerating could stop " <>
      "the migration or record changes twice."
  end

  defp shared_message(schema, table, function_qualified, qualified_tables, fix) do
    qualified = "#{schema}.#{table}"
    others = Enum.reject(qualified_tables, &(&1 == qualified))

    "#{qualified}: its capture trigger's function #{function_qualified} is also used by " <>
      "#{Enum.join(others, ", ")}; #{qualified} may now apply another table's redaction " <>
      "rules. Fix: #{fix}"
  end
end
