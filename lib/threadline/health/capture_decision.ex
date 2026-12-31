defmodule Threadline.Health.CaptureDecision do
  @moduledoc false

  # Whether a `gen.triggers` command may be offered for a table, and what to say
  # where it may not. The Coverage page and the finding messages both ask here,
  # so they give the same answer in the same words. It reads the catalog and
  # `:trigger_capture`; `CaptureSetup` judges the triggers.

  alias Threadline.Capture.{Naming, TriggerCaptureConfig}
  alias Threadline.Health.{CaptureSetup, ExpectedGaps, FixSQL, TriggerCatalog}

  @typedoc "Sentence parts; `{:code, value}` renders as code."
  @type text :: [String.t() | {:code, String.t()}]

  @type index_error ::
          :missing_column | :partition_expression | {:partition_key, [String.t(), ...]}

  @typedoc "What the catalog says about one table, beyond its triggers."
  @type fact :: %{
          partitioned?: boolean(),
          before_values?: boolean(),
          identifiable?: boolean(),
          expression_key?: boolean(),
          override_unneeded?: boolean(),
          override_index: nil | {:ok, [String.t()], [String.t()]} | {:error, index_error()}
        }

  @typedoc "What finding messages read, from one catalog pass."
  @type context :: %{
          setup: CaptureSetup.t(),
          needs: %{CaptureSetup.key() => CaptureSetup.need()},
          facts: %{CaptureSetup.key() => fact()},
          shared: %{CaptureSetup.key() => [CaptureSetup.key()]},
          doubled: MapSet.t(CaptureSetup.key()),
          gaps: [String.t()]
        }

  @doc false
  # `shared` lists the tables of each shared capture function, `doubled` the
  # partitions whose own capture runs beside their parent's, and `asked` the
  # tables to answer for that may have no trigger.
  @spec context(module(), CaptureSetup.t(), [[CaptureSetup.key()]], MapSet.t(), [
          CaptureSetup.key()
        ]) :: context()
  def context(repo, setup, shared, doubled, asked \\ []) do
    tables = Enum.uniq(Map.keys(setup.declared) ++ asked)

    facts =
      for schema <- tables |> Enum.map(&elem(&1, 0)) |> Enum.uniq(),
          {table, fact} <- facts(repo, schema),
          into: %{},
          do: {{schema, table}, fact}

    %{
      setup: setup,
      needs: needs(repo, tables),
      facts: facts,
      shared: members(shared),
      doubled: doubled,
      gaps: ExpectedGaps.with_config([])
    }
  end

  defp members(groups) do
    pairs =
      for group <- groups, table <- group, other <- group, other != table, do: {table, other}

    pairs |> Enum.uniq() |> Enum.group_by(&elem(&1, 0), &elem(&1, 1))
  end

  @doc false
  # What `gen.triggers` would generate for each table, from the same config.
  @spec needs(module(), [CaptureSetup.key()]) :: %{CaptureSetup.key() => CaptureSetup.need()}
  def needs(repo, tables) do
    config = TriggerCaptureConfig.load()
    columns = TriggerCatalog.columns_of(repo, tables)

    Map.new(tables, fn {schema, table} = key ->
      {key, need(Map.get(columns, key, []), capture_entry(config, "#{schema}.#{table}"))}
    end)
  end

  defp need(columns, entry) do
    detected = for %{primary_key?: true, column: column} <- columns, do: column

    %{
      columns: Enum.map(columns, & &1.column),
      key: Keyword.get(entry, :primary_key) || detected,
      unsupported_columns: for(%{supported?: false, column: column} <- columns, do: column),
      redacted: Keyword.get(entry, :exclude, []) ++ Keyword.get(entry, :mask, []),
      store_changed_from?: Keyword.get(entry, :store_changed_from, false) == true
    }
  end

  defp capture_entry(config, qualified) do
    Enum.find_value(config, [], fn {key, entry} ->
      if Naming.qualified(key) == qualified, do: entry
    end)
  end

  @doc false
  # The `primary_key:` columns configured for a `schema.table` name, or nil.
  def override_columns(config, qualified) do
    Enum.find_value(config, fn {key, entry} ->
      if Naming.qualified(key) == qualified, do: Keyword.get(entry, :primary_key)
    end)
  end

  @doc false
  # The facts of each table in `schema`, by table name. A table is identifiable
  # by its primary key, or by a `primary_key:` entry with an index that can
  # stand in for one. An entry on a table that has a primary key stops the
  # generated migration, so it has to go first.
  @spec facts(module(), String.t()) :: %{String.t() => fact()}
  def facts(repo, schema) do
    config = TriggerCaptureConfig.load()

    repo
    |> TriggerCatalog.table_facts(schema)
    |> Map.new(fn {table, fact} ->
      columns = override_columns(config, "#{schema}.#{table}")
      identifiable? = identifiable?(repo, fact, columns)

      {table,
       %{
         partitioned?: fact.partitioned?,
         before_values?: fact.before_values?,
         identifiable?: identifiable?,
         # A table partitioned by an expression can have no unique index.
         expression_key?:
           fact.partitioned? and not identifiable? and
             nil in TriggerCatalog.partition_key(repo, fact.oid),
         override_unneeded?: fact.primary_key? and columns != nil,
         override_index:
           if(columns && not identifiable?,
             do: table_index(repo, schema, table, fact, columns)
           )
       }}
    end)
  end

  # What a `primary_key:` entry with no index to stand on needs: the columns it
  # names and the statements that build one, or why none would work.
  defp table_index(repo, schema, table, %{oid: oid}, columns) do
    live = TriggerCatalog.columns(repo, oid)

    case override_index(repo, schema, table, oid, columns, live) do
      {:ok, statements} -> {:ok, columns, statements}
      {:error, reason} -> {:error, reason}
    end
  end

  defp identifiable?(_repo, %{primary_key?: true}, _columns), do: true
  defp identifiable?(_repo, _fact, nil), do: false

  defp identifiable?(repo, %{oid: oid}, columns),
    do: TriggerCatalog.qualifying_override_index?(repo, oid, columns)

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
        ) :: {:ok, [String.t()]} | {:error, index_error()}
  def override_index(repo, schema, table, relid, declared, live_cols) do
    partition_key = TriggerCatalog.partition_key(repo, relid)

    cond do
      not Enum.all?(declared, &MapSet.member?(live_cols, &1)) -> {:error, :missing_column}
      nil in partition_key -> {:error, :partition_expression}
      partition_key -- declared != [] -> {:error, {:partition_key, partition_key -- declared}}
      true -> {:ok, FixSQL.index(schema, table, declared)}
    end
  end

  @doc false
  # Why no command may be shown for a row, given what was found about it. Empty
  # means one may. A table partitioned by an expression can never be given the
  # key capture needs; anything else is a hold.
  @spec reasons(CaptureSetup.key(), %{
          required(:expression_key?) => boolean(),
          required(:holds) => [CaptureSetup.hold()],
          optional(atom()) => term()
        }) :: [text()]
  def reasons(_row, %{expression_key?: true}), do: [expression_key()]
  def reasons(row, %{holds: holds}), do: Enum.map(holds, &hold_sentence(row, &1))

  @doc false
  # The tables one command for `row` generates: the row's, and every table that
  # shares its capture function. A fixture with no context names the row's only.
  @spec command_tables(context() | nil, CaptureSetup.key()) :: [CaptureSetup.key()]
  def command_tables(nil, row), do: [row]

  def command_tables(context, row) do
    [row | Map.get(context.shared, row, [])]
    |> Enum.sort_by(fn {schema, table} -> "#{schema}.#{table}" end)
  end

  @doc false
  # Why no command generating `tables` may be offered on `row`.
  @spec withheld(context() | nil, CaptureSetup.key(), [CaptureSetup.key()]) :: [text()]
  def withheld(nil, _row, _tables), do: []

  def withheld(context, row, tables) do
    case Enum.find(tables, &(&1 in context.doubled)) do
      nil ->
        reasons(row, %{
          expression_key?: match?(%{expression_key?: true}, context.facts[row]),
          holds: CaptureSetup.holds(context.setup, Enum.sort(tables), context.needs)
        })

      doubled ->
        [fix_first(doubled)]
    end
  end

  @doc false
  # The `names` on a table other than the trigger `gen.triggers` writes there.
  # Each records beside that one.
  @spec other_triggers(CaptureSetup.key(), [String.t()]) :: [String.t()]
  def other_triggers({schema, table}, names) do
    canonical = CaptureSetup.canonical_name(schema, table)

    names |> Enum.reject(&(&1 == canonical)) |> Enum.sort()
  end

  @doc false
  # Removes `names` from a table in a migration that leaves the trigger `kept`
  # recording, each only where `kept` records everything it does. A table with
  # no name for that trigger gets no command, and loses nothing.
  @spec removals(CaptureSetup.key(), [String.t()], String.t() | nil) :: [String.t()]
  def removals(_table, _names, nil), do: []

  def removals({schema, table}, names, kept),
    do: for(name <- names, name != kept, do: FixSQL.drop_beside(schema, table, name, kept))

  @doc false
  # What a migration generating `tables` also has to remove, or what stays
  # beside the new triggers records every write twice.
  @spec other_removals(context() | nil, [CaptureSetup.key()]) :: [String.t()]
  def other_removals(nil, _tables), do: []

  def other_removals(context, tables) do
    Enum.flat_map(Enum.sort(tables), fn {schema, table} = key ->
      names = for trigger <- Map.get(context.setup.declared, key, []), do: trigger.trigger

      removals(key, other_triggers(key, names), CaptureSetup.canonical_name(schema, table))
    end)
  end

  @doc false
  # What has to be true before the command for `tables` can run, as sentences,
  # and the index statements its migration carries. `said` is the key finding's
  # reason when its own message already names that step.
  @spec preconditions(context() | nil, CaptureSetup.key(), [CaptureSetup.key()], atom()) ::
          {[text()], [String.t()]}
  def preconditions(nil, _row, _tables, _said), do: {[], []}

  def preconditions(context, row, tables, said) do
    members =
      for table <- tables, table != row, blocks?(context.facts[table]), do: fix_too(table)

    index =
      for table <- [row | tables -- [row]],
          %{override_index: {:ok, _columns, statements}} <- [context.facts[table]],
          statement <- statements,
          do: statement

    {own_step(context.facts[row], row, said) ++ members, index}
  end

  defp own_step(%{override_unneeded?: true}, _row, :override_on_table_with_primary_key), do: []
  defp own_step(%{override_unneeded?: true}, _row, _said), do: [remove_override()]
  defp own_step(%{override_index: {:ok, _, _}}, _row, _said), do: []
  defp own_step(%{override_index: {:error, _}}, row, _said), do: [correct_override(row)]
  defp own_step(%{identifiable?: false}, _row, :no_primary_key), do: []
  defp own_step(%{identifiable?: false}, _row, _said), do: [add_key()]
  defp own_step(_fact, _row, _said), do: []

  # A migration that generates capture for this table stops, and no statement
  # carried with it would help.
  defp blocks?(%{override_unneeded?: true}), do: true
  defp blocks?(%{override_index: {:ok, _, _}}), do: false
  defp blocks?(%{identifiable?: false}), do: true
  defp blocks?(_fact), do: false

  @doc false
  # The reminder to repeat a generator flag, where the row records before-values.
  @spec repeat(context() | nil, CaptureSetup.key()) :: [text()]
  def repeat(nil, _row), do: []

  def repeat(context, row) do
    if match?(%{before_values?: true}, context.facts[row]), do: [repeat_options()], else: []
  end

  @doc false
  # The command creates its trigger to run in ordinary sessions only. Where
  # capture runs during replication now, the same migration sets it to again.
  @spec cover(context() | nil, [CaptureSetup.key()]) :: [String.t()]
  def cover(nil, _tables), do: []

  def cover(context, tables) do
    for {schema, table} = key <- Enum.sort(tables),
        name = CaptureSetup.canonical_name(schema, table),
        CaptureSetup.replicates?(context.setup, key),
        do: FixSQL.enable(schema, table, name, :always)
  end

  @doc false
  # The nearest table above with capture under Threadline's name, whose trigger
  # PostgreSQL copies onto this partition, or nil.
  @spec inherited_from(context(), CaptureSetup.key()) :: CaptureSetup.key() | nil
  def inherited_from(context, row) do
    context.setup.parents
    |> ancestors(row)
    |> Enum.find(fn above ->
      context.setup.declared |> Map.get(above, []) |> Enum.any?(&recorded_name?/1)
    end)
  end

  @doc false
  # The table above that a Not covered partition's row says to add capture to,
  # or nil. Only a row with no capture under Threadline's name, no fault and no
  # copy from above is Not covered.
  @spec parent_to_cover(context() | nil, CaptureSetup.key()) :: CaptureSetup.key() | nil
  def parent_to_cover(nil, _row), do: nil

  def parent_to_cover(context, {_schema, table} = row) do
    triggers = Map.get(context.setup.declared, row, [])

    not_covered? =
      table not in context.gaps and not Map.has_key?(context.shared, row) and
        not Enum.any?(triggers, &(recorded_name?(&1) or &1.enabled in ["D", "R"])) and
        inherited_from(context, row) == nil

    if not_covered? do
      context.setup.parents
      |> ancestors(row)
      |> Enum.reverse()
      |> Enum.find(fn {_schema, name} -> name not in context.gaps end)
    end
  end

  defp recorded_name?(trigger), do: String.starts_with?(trigger.trigger, "threadline_audit_")

  # Nearest first.
  defp ancestors(parents, table) do
    case Map.fetch(parents, table) do
      {:ok, parent} -> [parent | ancestors(parents, parent)]
      :error -> []
    end
  end

  @doc false
  # Why a table's triggers are changed by hand only. `row` is the
  # `{schema, table}` of the row the sentence is on.
  @spec by_hand_sentence(CaptureSetup.key(), CaptureSetup.reason()) :: text()
  def by_hand_sentence(_row, {:altered, _table, trigger}) do
    ["Fix this by hand: ", {:code, trigger}, " differs from the trigger Threadline creates."]
  end

  def by_hand_sentence(row, {:function, table, trigger}) do
    [
      "Fix this by hand: ",
      {:code, trigger},
      on(row, table) <>
        " uses another function, so removing it could lose what it records."
    ]
  end

  def by_hand_sentence(_row, {:beside_partitions, _table, trigger}) do
    [
      "Fix this by hand: removing ",
      {:code, trigger},
      " would also remove it from the partitions, where it may still be needed."
    ]
  end

  def by_hand_sentence(_row, {:levels, above}) do
    [
      "Fix this by hand: capture here overlaps with #{name(above)} above, " <>
        "so a change could lose records or double them. Keep it at one level."
    ]
  end

  def by_hand_sentence(_row, {:partition_first, partition}) do
    [
      "Fix partition #{name(partition)} first: it has its own capture, " <>
        "so a fix here could lose records or double them."
    ]
  end

  @doc false
  # Why no command is shown yet, or what to do before it is.
  @spec hold_sentence(CaptureSetup.key(), CaptureSetup.hold()) :: text()
  def hold_sentence(row, {:shared, row}) do
    [
      "No command is shown: this table shares a capture function and has triggers " <>
        "the command wouldn't replace, so fix it by hand."
    ]
  end

  def hold_sentence(_row, {:shared, member}) do
    [
      "No command is shown: #{name(member)} shares this capture function and has " <>
        "triggers the command wouldn't replace, so fix it by hand first."
    ]
  end

  def hold_sentence(_row, {:function_in_use, table}) do
    [
      "No command is shown: a trigger on another table also uses the capture function " <>
        "of #{name(table)}, so fix that by hand first."
    ]
  end

  def hold_sentence(_row, {:before_values, table}) do
    [
      "First set ",
      {:code, "store_changed_from: true"},
      " for #{name(table)} in ",
      {:code, ":trigger_capture"},
      " and restart your app, or the command would stop recording before-values."
    ]
  end

  def hold_sentence(_row, {:missing_column, table}) do
    [
      "First remove the columns #{name(table)} doesn't have from its ",
      {:code, "mask:"},
      " or ",
      {:code, "exclude:"},
      " entry in ",
      {:code, ":trigger_capture"},
      " and restart your app."
    ]
  end

  def hold_sentence(_row, {:redacted_key, table}) do
    [
      "First remove the key column of #{name(table)} from its ",
      {:code, "mask:"},
      " or ",
      {:code, "exclude:"},
      " entry in ",
      {:code, ":trigger_capture"},
      " and restart your app."
    ]
  end

  def hold_sentence(_row, {:key_type, table, column}) do
    [
      "No command is shown: Threadline can't use key column ",
      {:code, column},
      " of #{name(table)}, whose type it doesn't support. Add capture with your own migration."
    ]
  end

  def hold_sentence(_row, {:unmasked, table, columns}) do
    stored = if length(columns) == 1, do: "it", else: "them"

    [
      "First add ",
      {:code, Enum.join(columns, ", ")},
      " to ",
      {:code, "mask:"},
      " or ",
      {:code, "exclude:"},
      " for #{name(table)} in ",
      {:code, ":trigger_capture"},
      " and restart your app, or the command would store #{stored} unmasked."
    ]
  end

  def hold_sentence(_row, {:masked_key, table, column}) do
    [
      "No command is shown: capture hides ",
      {:code, column},
      ", now a key column of #{name(table)}. Change it in your own migration."
    ]
  end

  def hold_sentence(_row, {:custom_function, table}) do
    [
      "No command is shown: the capture function of #{name(table)} was edited by hand, " <>
        "and the command would replace it. Change it in your own migration."
    ]
  end

  @doc false
  def own_migration, do: "Add capture with your own migration."

  @doc false
  @spec expression_key() :: text()
  def expression_key,
    do: [
      "This table is partitioned by an expression, so it can have no primary key. " <>
        own_migration()
    ]

  @doc false
  # A table of the command whose own capture runs beside its parent's.
  @spec fix_first(CaptureSetup.key()) :: text()
  def fix_first(table),
    do: ["No command is shown yet: fix #{name(table)} first. Its row says how."]

  @doc false
  @spec fix_too(CaptureSetup.key()) :: text()
  def fix_too(table), do: ["Fix #{name(table)} too before you run this. Its row says how."]

  @doc false
  @spec add_key() :: text()
  def add_key do
    [
      "First add a primary key, or name a unique index as ",
      {:code, "primary_key:"},
      " in ",
      {:code, ":trigger_capture"},
      " and restart your app."
    ]
  end

  @doc false
  @spec remove_override() :: text()
  def remove_override do
    [
      "First remove ",
      {:code, "primary_key:"},
      " from this table's ",
      {:code, ":trigger_capture"},
      " entry."
    ]
  end

  # For a message: the page's row names the fault and ends with a button.
  defp correct_override(table) do
    [
      "First correct the ",
      {:code, "primary_key:"},
      " entry for #{name(table)} in ",
      {:code, ":trigger_capture"},
      " and restart your app."
    ]
  end

  @doc false
  # The generator reads capture options from config. Columns left out of
  # before-values by a flag alone are not known here.
  @spec repeat_options() :: text()
  def repeat_options do
    [
      "Add ",
      {:code, "--except-columns"},
      " to the command if you used it before, so the same columns stay out of before-values."
    ]
  end

  @doc false
  # The page renders the same words around a link to the table.
  @spec cover_partition(CaptureSetup.key()) :: text()
  def cover_partition(parent), do: ["Add capture to #{name(parent)} to cover this partition."]

  @doc false
  # Sentences as one line of plain text, for a message.
  @spec as_text([text()]) :: String.t()
  def as_text(sentences) do
    Enum.map_join(sentences, " ", fn parts ->
      Enum.map_join(parts, fn
        {:code, value} -> value
        value -> value
      end)
    end)
  end

  defp on(table, table), do: ""
  defp on(_row, table), do: " on #{name(table)}"

  defp name({schema, table}), do: "#{schema}.#{table}"
end
