defmodule Threadline.Health.Verdict do
  @moduledoc false

  # The one place that turns trigger coverage and trigger findings into a state
  # per table and a status for the schema. Every surface that reports coverage
  # reads this; none of them derives a state from coverage tuples itself.

  alias Threadline.Capture.TriggerCaptureConfig
  alias Threadline.Health
  alias Threadline.Health.{ExpectedGaps, Finding, TriggerCatalog, TriggerFindings}

  defstruct schema: nil, status: :empty, tables: [], coverage: [], findings: []

  @type state :: :needs_fix | :covered | :expected_gap | :not_covered
  @type status :: :ready | :not_ready | :empty

  @type entry :: %{
          table: String.t(),
          state: state(),
          coverage: Health.coverage_status(),
          findings: [Finding.t()],
          inherited_from: {String.t(), String.t()} | nil,
          capture_via: {String.t(), String.t()} | nil,
          captured_below: [%{schema: String.t(), table: String.t(), trigger: String.t()}],
          partitioned?: boolean(),
          own_function?: boolean(),
          identifiable?: boolean(),
          override_unneeded?: boolean(),
          override_index:
            nil
            | {:ok, [String.t()], [String.t()]}
            | {:error, :missing_column | :partition_expression | {:partition_key, [String.t()]}},
          other_triggers: [String.t()],
          expected_gap?: boolean(),
          group: [member()]
        }

  @typedoc "Another table that uses the same capture function."
  @type member :: %{
          schema: String.t(),
          table: String.t(),
          findings: [Finding.t()],
          other_triggers: [String.t()]
        }

  @type t :: %__MODULE__{
          schema: String.t() | nil,
          status: status(),
          tables: [entry()],
          coverage: [Health.coverage_entry()],
          findings: [Finding.t()]
        }

  @doc """
  Inspects one schema. A failed inspection is an error, never a status.
  """
  @spec fetch(module(), String.t()) :: {:ok, t()} | {:error, Exception.t()}
  def fetch(repo, schema) do
    coverage = Health.trigger_coverage(repo: repo, schema: schema)

    {_own, findings, from_partitions, declared_below, declared} =
      TriggerFindings.run_with_all(repo: repo, schema: schema)

    ancestors = TriggerCatalog.partition_ancestors(repo, schema)
    facts = facts(repo, schema)
    verdict = build(schema, coverage, findings, ancestors, from_partitions)

    {:ok, place(verdict, facts, ancestors, declared_below, declared)}
  rescue
    e -> {:error, e}
  end

  @doc """
  Builds the result from already-fetched coverage tuples and findings. Pure.

  `findings` may hold other schemas' findings. `ancestors` maps a table name to
  its partition ancestors, nearest first, as `{schema, table}`: PostgreSQL
  clones a parent's trigger onto each partition and only the parent is reported,
  so a partition inherits its ancestors' error findings. `from_partitions` maps
  `{schema, table}` to the findings of partitions below it whose own copy of
  the trigger is off, because writes to those partitions are lost.
  """
  @spec build(
          String.t(),
          [Health.coverage_entry()],
          [Finding.t()],
          %{optional(String.t()) => [{String.t(), String.t()}]},
          %{optional({String.t(), String.t()}) => [Finding.t()]}
        ) :: t()
  def build(schema, coverage, findings, ancestors \\ %{}, from_partitions \\ %{}) do
    by_table = Enum.group_by(findings, &{&1.schema, &1.table})

    entries =
      coverage
      |> Enum.map(fn {coverage_status, table} ->
        key = {schema, table}
        own = Map.get(by_table, key, []) ++ Map.get(from_partitions, key, [])
        inherited = inherited(Map.get(ancestors, table, []), by_table)

        %{entry(table, coverage_status, own, inherited) | group: group(key, by_table)}
      end)
      |> Enum.sort_by(& &1.table)

    %__MODULE__{
      schema: schema,
      status: status(entries),
      tables: entries,
      coverage: coverage,
      findings: Enum.filter(findings, &(&1.schema == schema))
    }
  end

  @doc false
  # Adds what the catalog says about each table to a built result. Pure, so
  # fixtures can use it. `facts` maps a table name to any of `:partitioned?`,
  # `:own_function?`, `:identifiable?`, `:override_unneeded?` and
  # `:override_index`, and `declared` maps
  # `{schema, table}` to the names of the triggers declared on it, for this
  # schema's tables and for those they share a capture function with.
  #
  # It also says where a Not covered table of a partitioned tree gets capture. A
  # table above covers its partitions (`capture_via`, the topmost one that is
  # not an expected gap), and a partition that already has a trigger of its own
  # would then record twice (`captured_below`).
  @spec place(t(), map(), map(), map(), map()) :: t()
  def place(%__MODULE__{} = verdict, facts, ancestors, declared_below, declared) do
    gaps = ExpectedGaps.with_config([])

    entries =
      Enum.map(verdict.tables, fn %{table: table} = entry ->
        key = {verdict.schema, table}

        known =
          Map.take(Map.get(facts, table, %{}), [
            :partitioned?,
            :own_function?,
            :identifiable?,
            :override_unneeded?,
            :override_index
          ])

        entry
        |> Map.merge(known)
        |> Map.put(:expected_gap?, table in gaps)
        |> Map.put(:other_triggers, other_triggers(key, Map.get(declared, key, [])))
        |> Map.update!(:group, &place_members(&1, declared))
        |> place_capture(Map.get(ancestors, table, []), Map.get(declared_below, key, []), gaps)
      end)

    %{verdict | tables: entries}
  end

  defp place_capture(%{state: :not_covered} = entry, ancestors, below, gaps) do
    via =
      ancestors |> Enum.reverse() |> Enum.find(fn {_schema, name} -> name not in gaps end)

    %{entry | capture_via: via, captured_below: below}
  end

  defp place_capture(entry, _ancestors, _below, _gaps), do: entry

  defp place_members(members, declared) do
    Enum.map(members, fn member ->
      key = {member.schema, member.table}

      %{member | other_triggers: other_triggers(key, Map.get(declared, key, []))}
    end)
  end

  defp other_triggers(_key, []), do: []

  defp other_triggers({schema, table}, names) do
    canonical = TriggerFindings.canonical_trigger_name(schema, table)

    names |> Enum.reject(&(&1 == canonical)) |> Enum.sort()
  end

  # A table is identifiable by its primary key, or by a `primary_key:` entry
  # with an index that can stand in for one. An entry on a table that has a
  # primary key stops the generated migration, so it has to go first.
  defp facts(repo, schema) do
    config = TriggerCaptureConfig.load()

    repo
    |> TriggerCatalog.table_facts(schema)
    |> Map.new(fn {table, fact} ->
      columns = TriggerFindings.override_columns(config, "#{schema}.#{table}")
      identifiable? = identifiable?(repo, fact, columns)

      {table,
       %{
         partitioned?: fact.partitioned?,
         own_function?: fact.own_function?,
         identifiable?: identifiable?,
         override_unneeded?: fact.primary_key? and columns != nil,
         override_index:
           if(columns && not identifiable?,
             do: override_index(repo, schema, table, fact, columns)
           )
       }}
    end)
  end

  # What a `primary_key:` entry with no index to stand on needs: the columns it
  # names and the statements that build one, or why none would work.
  defp override_index(repo, schema, table, %{oid: oid}, columns) do
    live = TriggerCatalog.columns(repo, oid)

    case TriggerFindings.override_index(repo, schema, table, oid, columns, live) do
      {:ok, statements} -> {:ok, columns, statements}
      {:error, reason} -> {:error, reason}
    end
  end

  defp identifiable?(_repo, %{primary_key?: true}, _columns), do: true
  defp identifiable?(_repo, _fact, nil), do: false

  defp identifiable?(repo, %{oid: oid}, columns),
    do: TriggerCatalog.qualifying_override_index?(repo, oid, columns)

  @doc "Table names in the given state, sorted."
  @spec tables(t(), state()) :: [String.t()]
  def tables(%__MODULE__{tables: entries}, state) do
    for %{state: ^state, table: table} <- entries, do: table
  end

  @doc "Number of tables in the given state."
  @spec count(t(), state()) :: non_neg_integer()
  def count(%__MODULE__{} = verdict, state), do: length(tables(verdict, state))

  defp entry(table, coverage_status, own_findings, {inherited_findings, inherited_from}) do
    findings = own_findings ++ inherited_findings

    %{
      table: table,
      state: state(coverage_status, findings),
      coverage: coverage_status,
      findings: findings,
      inherited_from: inherited_from,
      capture_via: nil,
      captured_below: [],
      partitioned?: false,
      own_function?: false,
      identifiable?: true,
      override_unneeded?: false,
      override_index: nil,
      other_triggers: [],
      expected_gap?: false,
      group: []
    }
  end

  # A table name holding a dot splits wrongly, and the command then refuses it.
  defp group({schema, table} = key, by_table) do
    for %{code: :shared_capture_function, details: %{tables: names}} <-
          Map.get(by_table, key, []),
        name <- names,
        name != "#{schema}.#{table}" do
      [member_schema, member_table] =
        case String.split(name, ".", parts: 2) do
          [_, _] = parts -> parts
          [only] -> [only, only]
        end

      %{
        schema: member_schema,
        table: member_table,
        findings: Map.get(by_table, {member_schema, member_table}, []),
        other_triggers: []
      }
    end
  end

  # The ancestors' error findings, and the nearest ancestor that has one.
  defp inherited(ancestors, by_table) do
    faulty =
      for ancestor <- ancestors,
          errors <- [Enum.filter(Map.get(by_table, ancestor, []), &(&1.severity == :error))],
          errors != [],
          do: {ancestor, errors}

    case faulty do
      [] -> {[], nil}
      [{nearest, _errors} | _] -> {Enum.flat_map(faulty, &elem(&1, 1)), nearest}
    end
  end

  # An error finding wins over every bucket, including an expected gap. Warnings
  # never change a state.
  defp state(coverage_status, findings) do
    cond do
      Enum.any?(findings, &(&1.severity == :error)) -> :needs_fix
      coverage_status == :covered -> :covered
      coverage_status == :expected_uncovered -> :expected_gap
      true -> :not_covered
    end
  end

  defp status([]), do: :empty

  defp status(entries) do
    if Enum.any?(entries, &(&1.state in [:needs_fix, :not_covered])),
      do: :not_ready,
      else: :ready
  end
end
