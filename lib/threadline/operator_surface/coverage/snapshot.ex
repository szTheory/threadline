defmodule Threadline.OperatorSurface.Coverage.Snapshot do
  @moduledoc false

  alias Threadline.Health.Verdict

  # `uncovered` keeps its name and means Not covered; a table that needs a fix
  # is counted only under `needs_fix`.
  defstruct schema: nil,
            status: :empty,
            covered_count: 0,
            needs_fix_count: 0,
            uncovered_count: 0,
            expected_uncovered_count: 0,
            last_checked_at: nil,
            error: nil,
            entries: [],
            tables: [covered: [], needs_fix: [], uncovered: [], expected_uncovered: []]

  @type bucket :: :covered | :needs_fix | :uncovered | :expected_uncovered
  @type t :: %__MODULE__{
          schema: String.t() | nil,
          status: Verdict.status(),
          covered_count: non_neg_integer(),
          needs_fix_count: non_neg_integer(),
          uncovered_count: non_neg_integer(),
          expected_uncovered_count: non_neg_integer(),
          last_checked_at: DateTime.t() | nil,
          error: String.t() | nil,
          entries: [Verdict.entry()],
          tables: [{bucket(), [String.t()]}]
        }

  @doc """
  Inspects `schema` and builds its Snapshot.

  When the inspection fails, `previous` is kept with the error set only if it is
  an earlier result for the same schema. Another schema's result is never reused.
  """
  @spec load(module(), String.t(), t() | nil) :: t()
  def load(repo, schema, previous \\ nil) do
    case Verdict.fetch(repo, schema) do
      {:ok, verdict} ->
        from_verdict(verdict)

      {:error, exception} ->
        Threadline.Telemetry.emit_health_checked_error(exception)
        failed(previous, schema, Exception.message(exception))
    end
  end

  @doc "The Snapshot for an inspection of `schema` that could not run."
  @spec failed(t() | nil, String.t(), String.t()) :: t()
  def failed(
        %__MODULE__{schema: schema, last_checked_at: %DateTime{}} = previous,
        schema,
        message
      ),
      do: %{previous | error: message}

  def failed(_previous, schema, message), do: %{empty(nil) | schema: schema, error: message}

  @doc """
  Builds a Snapshot from a `Threadline.Health.Verdict`.

  `:last_checked_at` is read from `opts` (defaults to `DateTime.utc_now/0`).
  """
  @spec from_verdict(Verdict.t(), keyword()) :: t()
  def from_verdict(%Verdict{} = verdict, opts \\ []) do
    tables = [
      covered: Verdict.tables(verdict, :covered),
      needs_fix: Verdict.tables(verdict, :needs_fix),
      uncovered: Verdict.tables(verdict, :not_covered),
      expected_uncovered: Verdict.tables(verdict, :expected_gap)
    ]

    %__MODULE__{
      schema: verdict.schema,
      status: verdict.status,
      covered_count: length(tables[:covered]),
      needs_fix_count: length(tables[:needs_fix]),
      uncovered_count: length(tables[:uncovered]),
      expected_uncovered_count: length(tables[:expected_uncovered]),
      last_checked_at: Keyword.get(opts, :last_checked_at, DateTime.utc_now()),
      error: nil,
      entries: verdict.tables,
      tables: tables
    }
  end

  @doc """
  Builds a Snapshot from `Threadline.Health.trigger_coverage/1` tuples with no
  findings, for fixtures and component tests. `:schema` defaults to `"public"`.
  """
  @spec from_coverage([Threadline.Health.coverage_entry()], keyword()) :: t()
  def from_coverage(coverage, opts \\ []) when is_list(coverage) do
    opts
    |> Keyword.get(:schema, "public")
    |> Verdict.build(coverage, [])
    |> from_verdict(opts)
  end

  @doc """
  Empty snapshot: nothing has been inspected.
  """
  def empty(last_checked_at \\ nil), do: %__MODULE__{last_checked_at: last_checked_at}
end
