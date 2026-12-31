defmodule Threadline.Health.KeyDriftFindings do
  @moduledoc false

  # Whether each table's capture trigger records the key its rows have now:
  # `:pk_drift` and `:legacy_trigger_no_pk_args`.

  alias Threadline.Capture.Naming
  alias Threadline.Health.{CaptureSetup, Finding, FindingFix, FixSQL, TriggerCatalog}

  @doc false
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
  @spec run(
          module(),
          [map()],
          map(),
          map(),
          map(),
          CaptureSetup.t() | nil
        ) :: [Finding.t()]
  def run(repo, triggers, keys, columns, config, setup) do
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
    canonical_name = CaptureSetup.canonical_name(schema, table)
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
      "Fix: #{FindingFix.regenerate_fix(trigger, setup)}"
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
      " Fix: #{FindingFix.regenerate_fix(trigger, setup)}"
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
end
