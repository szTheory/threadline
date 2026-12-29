if Code.ensure_loaded?(Phoenix.LiveView) do
  defmodule Threadline.OperatorSurface.Live.CoverageLive.Components do
    @moduledoc false

    use Phoenix.Component

    alias Threadline.OperatorSurface.Coverage.Snapshot
    alias Threadline.OperatorSurface.Presentation
    alias Threadline.OperatorSurface.UI.Display

    attr(:snapshot, :map, required: true)
    attr(:schema, :string, required: true)

    def coverage_verdict(assigns) do
      ~H"""
      <section class={["tl-coverage-verdict", "tl-coverage-verdict--#{modifier(@snapshot)}"]} aria-label="Selected schema readiness">
        <div :if={empty_snapshot?(@snapshot)} class="tl-empty">
          <h3 class="tl-empty__title">No tables found</h3>
          <p class="tl-empty__body">Schema {@schema} has no tables to check. Choose another schema.</p>
        </div>

        <Display.card :if={@snapshot.status in [:ready, :not_ready]}>
          <Display.cluster class="tl-coverage-verdict__header">
            <h2 class="tl-coverage-verdict__title">Coverage for {@schema}</h2>
            <Display.badge class="tl-coverage-verdict__status" variant={badge_variant(@snapshot)}>
              {badge_label(@snapshot)}
            </Display.badge>
          </Display.cluster>

          <dl class="tl-coverage-verdict__counts">
            <div class="tl-coverage-verdict__count">
              <dt>Covered</dt>
              <dd>{@snapshot.covered_count}</dd>
            </div>
            <div class="tl-coverage-verdict__count">
              <dt>Needs a fix</dt>
              <dd>{@snapshot.needs_fix_count}</dd>
            </div>
            <div class="tl-coverage-verdict__count">
              <dt>Not covered</dt>
              <dd>{@snapshot.uncovered_count}</dd>
            </div>
            <div class="tl-coverage-verdict__count">
              <dt>Expected gaps</dt>
              <dd>{@snapshot.expected_uncovered_count}</dd>
            </div>
          </dl>

          <.next_step snapshot={@snapshot} schema={@schema} />
        </Display.card>
      </section>
      """
    end

    def empty_snapshot?(%Snapshot{status: :empty, last_checked_at: %DateTime{}}), do: true
    def empty_snapshot?(_), do: false

    defp modifier(%{status: :not_ready}), do: "not-ready"

    defp modifier(%{status: :ready, expected_uncovered_count: count}) when count > 0,
      do: "tracked-ready"

    defp modifier(%{status: :ready}), do: "ready"
    defp modifier(_snapshot), do: "empty"

    defp badge_variant(%{status: :ready}), do: "success"
    defp badge_variant(%{status: :not_ready}), do: "danger"

    defp badge_label(%{status: :ready}), do: "Ready"
    defp badge_label(%{status: :not_ready}), do: "Not ready"

    # One sentence saying what to do next. A Ready schema needs none.
    defp next_step(%{snapshot: %{status: :ready}} = assigns), do: ~H""

    defp next_step(%{snapshot: %{needs_fix_count: 0}} = assigns) do
      ~H"""
      <p class="tl-coverage-verdict__next-step">Add capture to each Not covered table, apply the migration, then select Refresh coverage.</p>
      """
    end

    defp next_step(assigns) do
      {command, subject} = coverage_check(assigns.schema)

      assigns =
        assigns
        |> assign(:command, command)
        |> assign(:subject, subject)
        |> assign(
          :ending,
          if(assigns.snapshot.uncovered_count > 0,
            do: ", then add capture to Not covered tables.",
            else: "."
          )
        )

      ~H"""
      <p class="tl-coverage-verdict__next-step">Run <code>{@command}</code>{@subject} to see why tables need a fix{@ending}</p>
      """
    end

    # A schema name goes into a copyable command only when it is safe to paste
    # into a shell. Otherwise the sentence names the schema in prose.
    defp coverage_check("public"), do: {"mix threadline.health.coverage", ""}

    defp coverage_check(schema) do
      if Presentation.copy_safe_identifier?(schema) do
        {"mix threadline.health.coverage --schema=#{schema}", ""}
      else
        {"mix threadline.health.coverage", " for schema #{schema}"}
      end
    end
  end
end
