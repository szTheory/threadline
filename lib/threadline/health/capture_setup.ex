defmodule Threadline.Health.CaptureSetup do
  @moduledoc false

  # Which trigger setups a capture fix may be offered for. The bar for a fix is
  # that no table is left recorded less or twice, and that its migration runs
  # where a hand-made change does not exist. It holds only for the shapes named
  # here; every other setup is fixed by hand. Pure: it reads nothing.

  alias Threadline.Capture.Naming

  @global_function "threadline_capture_changes"

  @type key :: {String.t(), String.t()}

  @typedoc "One trigger Threadline treats as its own, as declared on a table."
  @type trigger :: %{
          schema: String.t(),
          table: String.t(),
          trigger: String.t(),
          standard?: boolean(),
          function_schema: String.t(),
          function: String.t(),
          before_values?: boolean(),
          enabled: String.t(),
          redacts: [String.t()] | :unknown
        }

  @typedoc "What the catalog and config say a new capture migration for a table needs."
  @type need :: %{
          columns: [String.t()],
          key: [String.t()],
          unsupported_columns: [String.t()],
          redacted: [String.t()],
          store_changed_from?: boolean()
        }

  @type reason ::
          {:altered, key(), String.t()}
          | {:function, key(), String.t()}
          | {:beside_partitions, key(), String.t()}
          | {:levels, key()}
          | {:partition_first, key()}

  @type hold ::
          {:shared, key()}
          | {:function_in_use, key()}
          | {:before_values, key()}
          | {:missing_column, key()}
          | {:redacted_key, key()}
          | {:key_type, key(), String.t()}
          | {:unmasked, key(), [String.t()]}
          | {:masked_key, key(), String.t()}
          | {:custom_function, key()}

  @type t :: %{
          declared: %{key() => [trigger()]},
          parents: %{key() => key()},
          children: %{key() => [key()]},
          storage_schema: String.t(),
          replicating: MapSet.t(key())
        }

  @doc false
  # `parents` maps each partition to the partitioned table right above it. The
  # copies PostgreSQL clones onto partitions are not among `triggers`; they are
  # passed as `copies`, for the sessions they run in.
  @spec new([trigger()], %{key() => key()}, String.t(), [map()]) :: t()
  def new(triggers, parents, storage_schema, copies \\ []) do
    %{
      declared: Enum.group_by(triggers, &key/1),
      parents: parents,
      children: Enum.group_by(parents, &elem(&1, 1), &elem(&1, 0)),
      storage_schema: storage_schema,
      replicating:
        for(t <- triggers ++ copies, t.enabled in ["R", "A"], into: MapSet.new(), do: key(t))
    }
  end

  @doc false
  # Whether a trigger on the table, or on a partition below it, runs during
  # replication. `ENABLE` and a new trigger would both stop that.
  @spec replicates?(t(), key()) :: boolean()
  def replicates?(setup, table) do
    table in setup.replicating or
      setup.children |> Map.get(table, []) |> Enum.any?(&replicates?(setup, &1))
  end

  @doc false
  # Why this table's triggers have to be fixed by hand, or nil when they are in
  # a shape its row may build a fix for.
  @spec by_hand(t(), key()) :: reason() | nil
  def by_hand(setup, table) do
    case {above(setup, table), declared(setup, table), below(setup, table)} do
      {[], own, []} -> alone(setup, table, own)
      {[], own, below} -> above_partitions(setup, own, below)
      {above, own, below} -> under_parent(setup, table, above, own, below)
    end
  end

  @doc false
  # Whether the table has triggers and none of them under Threadline's name.
  @spec unnamed?(t(), key()) :: boolean()
  def unnamed?(setup, table) do
    case declared(setup, table) do
      [] -> false
      own -> not Enum.any?(own, &canonical?(&1, table))
    end
  end

  @doc false
  # Why no `gen.triggers` command may be offered for `tables`, which it would
  # generate capture for in one migration. `needs` holds what each one needs.
  @spec holds(t(), [key()], %{key() => need()}) :: [hold()]
  def holds(setup, tables, needs) do
    Enum.flat_map(tables, fn table ->
      need = Map.get(needs, table)

      shared_hold(setup, tables, table) ++
        in_use_hold(setup, tables, table, need) ++
        before_values_hold(setup, table, need) ++
        redaction_holds(setup, tables, needs, table) ++ column_holds(table, need)
    end)
  end

  # A table no partition tree complicates. Threadline's own trigger has to be
  # the one `gen.triggers` writes, and only a trigger that records nothing more
  # than what stays may be removed.
  defp alone(setup, table, own) do
    case split(table, own) do
      {nil, hand_named} ->
        foreign(setup, hand_named, nil)

      {kept, extra} ->
        cond do
          not (kept.standard? and capture?(setup, kept)) -> {:altered, table, kept.trigger}
          extra == [] -> nil
          # A partition's copy of the kept trigger can be off on its own.
          Map.has_key?(setup.children, table) -> {:beside_partitions, table, hd(extra).trigger}
          true -> foreign(setup, extra, kept)
        end
    end
  end

  # Partitions with capture of their own under a table with none: the command
  # adds the table's and the same migration removes theirs. A table that already
  # has a trigger waits for its partitions.
  defp above_partitions(setup, [], below), do: foreign(setup, below, nil)

  defp above_partitions(_setup, _own, [first | _]), do: {:partition_first, key(first)}

  # A partition. It may turn on its copy of the one trigger above it, or drop
  # its own triggers where that copy records everything they do.
  defp under_parent(_setup, _table, [_one], [], []), do: nil

  defp under_parent(setup, table, [kept], own, []) do
    if canonical?(kept) and kept.standard? and capture?(setup, kept) and
         not Map.has_key?(setup.children, table),
       do: foreign(setup, own, kept),
       else: {:levels, key(kept)}
  end

  defp under_parent(_setup, _table, [first | _], _own, _below), do: {:levels, key(first)}

  # The first trigger whose removal could lose something: it records through a
  # function that is neither the default one nor the kept trigger's.
  defp foreign(setup, removed, kept) do
    Enum.find_value(removed, fn trigger ->
      cond do
        default?(setup, trigger) -> nil
        kept && function_of(trigger) == function_of(kept) -> nil
        true -> {:function, key(trigger), trigger.trigger}
      end
    end)
  end

  # One command regenerates every table sharing a function, so each of them has
  # to hold just the trigger the command writes.
  defp shared_hold(_setup, [_only], _table), do: []

  defp shared_hold(setup, _tables, table) do
    case {above(setup, table), declared(setup, table), below(setup, table)} do
      {[], [%{standard?: true} = only], []} ->
        if canonical?(only), do: [], else: [{:shared, table}]

      _other ->
        [{:shared, table}]
    end
  end

  # A migration that gives a table its own function stops when a trigger on a
  # table it does not generate calls that function.
  defp in_use_hold(_setup, _tables, _table, nil), do: []

  defp in_use_hold(setup, tables, table, %{redacted: redacted, store_changed_from?: store?}) do
    if (redacted != [] or store?) and used_elsewhere?(setup, tables, table),
      do: [{:function_in_use, table}],
      else: []
  end

  # The command writes a function from config. A column the current one hides
  # and config no longer lists would be stored in clear from then on.
  defp redaction_holds(setup, tables, needs, table) do
    case Map.fetch(needs, table) do
      {:ok, need} ->
        setup
        |> replaced(table)
        |> Enum.flat_map(&redaction_hold(setup, tables, needs, table, need, &1))
        |> Enum.uniq()

      :error ->
        []
    end
  end

  # The table's own triggers, and those below that the command takes over.
  defp replaced(setup, table), do: declared(setup, table) ++ below(setup, table)

  defp redaction_hold(_setup, _tables, _needs, table, _need, %{redacts: :unknown}),
    do: [{:custom_function, table}]

  defp redaction_hold(setup, tables, needs, table, need, %{redacts: hidden} = trigger) do
    # A function borrowed from another table hides that table's columns, so a
    # column any table of this command still hides is not being given up.
    kept =
      if own_function?(setup, table, trigger),
        do: need.redacted,
        else: Enum.flat_map(tables, &Map.get(needs, &1, %{redacted: []}).redacted)

    lost = Enum.filter(hidden -- kept, &(&1 in need.columns))
    {keys, plain} = Enum.split_with(lost, &(&1 in need.key))

    Enum.map(keys, &{:masked_key, table, &1}) ++
      if(plain == [], do: [], else: [{:unmasked, table, Enum.sort(plain)}])
  end

  defp own_function?(setup, table, trigger) do
    function_of(trigger) == written_function(setup, table)
  rescue
    ArgumentError -> false
  end

  # The function `gen.triggers` would write for a table. A name it can derive
  # none from raises.
  defp written_function(setup, {schema, name}),
    do: {setup.storage_schema, Naming.function_name(%{schema: schema, table: name})}

  defp used_elsewhere?(setup, tables, table) do
    function = written_function(setup, table)

    Enum.any?(setup.declared, fn {other, triggers} ->
      other != table and other not in tables and
        Enum.any?(triggers, &(function_of(&1) == function))
    end)
  rescue
    # A name no function can be derived from gets no command either.
    ArgumentError -> false
  end

  # Regenerating takes capture options from config, so before-values turned on
  # any other way would stop.
  defp before_values_hold(setup, table, need) do
    {kept, _extra} = split(table, declared(setup, table))

    if kept && kept.before_values? && !(need && need.store_changed_from?),
      do: [{:before_values, table}],
      else: []
  end

  # What would stop the migration itself.
  defp column_holds(_table, nil), do: []

  defp column_holds(table, need) do
    missing = need.redacted -- need.columns
    hidden = Enum.filter(need.key, &(&1 in need.redacted))
    unsupported = Enum.filter(need.key, &(&1 in need.unsupported_columns))

    Enum.concat([
      if(missing == [], do: [], else: [{:missing_column, table}]),
      if(hidden == [], do: [], else: [{:redacted_key, table}]),
      Enum.map(unsupported, &{:key_type, table, &1})
    ])
  end

  defp split(table, own) do
    case Enum.split_with(own, &canonical?(&1, table)) do
      {[kept], extra} -> {kept, extra}
      {[], extra} -> {nil, extra}
    end
  end

  defp canonical?(trigger), do: canonical?(trigger, key(trigger))

  defp canonical?(trigger, {schema, table}),
    do: trigger.trigger == canonical_name(schema, table)

  @doc false
  # The name `gen.triggers` gives this table's trigger, or nil if it has none.
  @spec canonical_name(String.t(), String.t()) :: String.t() | nil
  def canonical_name(schema, table) do
    Naming.trigger_name(%{schema: schema, table: table})
  rescue
    ArgumentError -> nil
  end

  defp default?(setup, trigger),
    do: function_of(trigger) == {setup.storage_schema, @global_function}

  # A function `gen.triggers` writes: the default one or a table's own.
  defp capture?(setup, trigger) do
    trigger.function_schema == setup.storage_schema and
      (trigger.function == @global_function or
         String.starts_with?(trigger.function, @global_function <> "_"))
  end

  defp function_of(trigger), do: {trigger.function_schema, trigger.function}

  defp key(%{schema: schema, table: table}), do: {schema, table}

  defp declared(setup, table), do: Map.get(setup.declared, table, [])

  # Declared triggers on the tables above, nearest first.
  defp above(setup, table) do
    case Map.fetch(setup.parents, table) do
      {:ok, parent} -> declared(setup, parent) ++ above(setup, parent)
      :error -> []
    end
  end

  # Declared triggers on every partition below.
  defp below(setup, table) do
    setup.children
    |> Map.get(table, [])
    |> Enum.sort()
    |> Enum.flat_map(&(declared(setup, &1) ++ below(setup, &1)))
  end
end
