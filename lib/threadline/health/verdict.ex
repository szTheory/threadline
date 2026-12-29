defmodule Threadline.Health.Verdict do
  @moduledoc false

  # The one place that turns trigger coverage and trigger findings into a state
  # per table and a status for the schema. Every surface that reports coverage
  # reads this; none of them derives a state from coverage tuples itself.

  alias Threadline.Health
  alias Threadline.Health.{Finding, TriggerCatalog, TriggerFindings}

  defstruct schema: nil, status: :empty, tables: [], coverage: [], findings: []

  @type state :: :needs_fix | :covered | :expected_gap | :not_covered
  @type status :: :ready | :not_ready | :empty

  @type entry :: %{
          table: String.t(),
          state: state(),
          coverage: Health.coverage_status(),
          findings: [Finding.t()],
          inherited_from: {String.t(), String.t()} | nil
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

    {_own, findings, from_partitions} =
      TriggerFindings.run_with_all(repo: repo, schema: schema)

    ancestors = TriggerCatalog.partition_ancestors(repo, schema)

    {:ok, build(schema, coverage, findings, ancestors, from_partitions)}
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
        entry(table, coverage_status, own, inherited(Map.get(ancestors, table, []), by_table))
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
      inherited_from: inherited_from
    }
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
