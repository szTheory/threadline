defmodule Threadline.Health.Verdict do
  @moduledoc false

  # The one place that turns trigger coverage and trigger findings into a state
  # per table and a status for the schema. Every surface that reports coverage
  # reads this; none of them derives a state from coverage tuples itself.

  alias Threadline.Health
  alias Threadline.Health.Finding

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
    findings = Health.trigger_findings(repo: repo, schema: schema)

    {:ok, build(schema, coverage, findings)}
  rescue
    e -> {:error, e}
  end

  @doc """
  Builds the result from already-fetched coverage tuples and findings. Pure.
  """
  @spec build(String.t(), [Health.coverage_entry()], [Finding.t()]) :: t()
  def build(schema, coverage, findings) do
    own_findings = Enum.filter(findings, &(&1.schema == schema))
    by_table = Enum.group_by(own_findings, & &1.table)

    entries =
      coverage
      |> Enum.map(fn {coverage_status, table} ->
        entry(table, coverage_status, Map.get(by_table, table, []))
      end)
      |> Enum.sort_by(& &1.table)

    %__MODULE__{
      schema: schema,
      status: status(entries),
      tables: entries,
      coverage: coverage,
      findings: own_findings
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

  defp entry(table, coverage_status, findings) do
    %{
      table: table,
      state: state(coverage_status, findings),
      coverage: coverage_status,
      findings: findings,
      inherited_from: nil
    }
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
