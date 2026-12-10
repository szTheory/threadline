if Code.ensure_loaded?(Phoenix.LiveView) do
  defmodule Threadline.OperatorSurface.Live.CoverageLive.Components do
    @moduledoc false

    use Phoenix.Component

    alias Threadline.OperatorSurface.Coverage.Snapshot
    alias Threadline.OperatorSurface.UI.Display

    attr(:snapshot, :map, required: true)
    attr(:schema, :string, required: true)

    def coverage_verdict(assigns) do
      ~H"""
      <section class={["tl-coverage-verdict", "tl-coverage-verdict--#{verdict_status(@snapshot)}"]} aria-label="Selected schema readiness">
        <Display.card>
          <Display.cluster class="tl-coverage-verdict__header">
            <h2 class="tl-coverage-verdict__title">Coverage for {@schema}</h2>
            <Display.badge class="tl-coverage-verdict__status" variant={verdict_variant(@snapshot)}>
              {verdict_label(@snapshot)}
            </Display.badge>
          </Display.cluster>

          <dl class="tl-coverage-verdict__counts">
            <div class="tl-coverage-verdict__count">
              <dt>Covered</dt>
              <dd>{@snapshot.covered_count}</dd>
            </div>
            <div class="tl-coverage-verdict__count">
              <dt>Needs capture</dt>
              <dd>{@snapshot.uncovered_count}</dd>
            </div>
            <div class="tl-coverage-verdict__count">
              <dt>Expected gaps</dt>
              <dd>{@snapshot.expected_uncovered_count}</dd>
            </div>
          </dl>

          <p class="tl-coverage-verdict__next-step">{verdict_next_step(@snapshot, @schema)}</p>
        </Display.card>
      </section>
      """
    end

    def empty_snapshot?(%Snapshot{
          covered_count: 0,
          uncovered_count: 0,
          expected_uncovered_count: 0,
          last_checked_at: %DateTime{}
        }),
        do: true

    def empty_snapshot?(_), do: false

    defp verdict_status(snapshot) do
      cond do
        empty_snapshot?(snapshot) -> "empty"
        snapshot.uncovered_count > 0 -> "not-ready"
        snapshot.expected_uncovered_count > 0 -> "tracked-ready"
        true -> "ready"
      end
    end

    defp verdict_variant(snapshot) do
      case verdict_status(snapshot) do
        "empty" -> "warning"
        "not-ready" -> "danger"
        _ -> "success"
      end
    end

    defp verdict_label(snapshot) do
      cond do
        empty_snapshot?(snapshot) -> "No audited tables"
        snapshot.uncovered_count > 0 -> "Not ready"
        snapshot.expected_uncovered_count > 0 -> "Ready for tracked tables"
        true -> "Ready"
      end
    end

    defp verdict_next_step(snapshot, schema) do
      verifier = verifier_command(schema)

      cond do
        empty_snapshot?(snapshot) ->
          "Generate trigger migrations for the tables that should be tracked, apply them, then refresh audit readiness."

        snapshot.uncovered_count > 0 ->
          "Fix rows marked Not audited, apply the migration, run #{verifier}, then refresh."

        true ->
          "Run #{verifier}, then refresh."
      end
    end

    defp verifier_command("public"), do: "mix threadline.verify_coverage"
    defp verifier_command(schema), do: "mix threadline.verify_coverage --schema=#{schema}"
  end
end
