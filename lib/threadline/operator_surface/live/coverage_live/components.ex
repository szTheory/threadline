if Code.ensure_loaded?(Phoenix.LiveView) do
  defmodule Threadline.OperatorSurface.Live.CoverageLive.Components do
    @moduledoc false

    use Phoenix.Component

    alias Threadline.OperatorSurface.Coverage.Remediation
    alias Threadline.OperatorSurface.Coverage.Snapshot
    alias Threadline.OperatorSurface.Presentation
    alias Threadline.OperatorSurface.UI.Display

    attr(:snapshot, :map, required: true)
    attr(:schema, :string, required: true)

    # A failed inspection. With an earlier result for this schema the old rows
    # stay below, dated; without one there is nothing to show. The error text is
    # never rendered.
    def coverage_alert(%{snapshot: %{error: nil}} = assigns), do: ~H""

    def coverage_alert(%{snapshot: %{last_checked_at: nil}} = assigns) do
      ~H"""
      <Display.alert variant="error" title={"Couldn't check #{@schema}"} data-testid="coverage-unavailable">
        There is no result for this schema. Select Check again to try again.
      </Display.alert>
      """
    end

    # The earlier result had no tables, so there are no rows to show below.
    def coverage_alert(%{snapshot: %{status: :empty}} = assigns) do
      ~H"""
      <Display.alert variant="warning" title={"Couldn't check #{@schema}"}>
        <p>
          No tables were found at <.checked_at at={@snapshot.last_checked_at} />. Select Check again to try again.
        </p>
      </Display.alert>
      """
    end

    def coverage_alert(assigns) do
      ~H"""
      <Display.alert variant="warning" title={"Couldn't check #{@schema}"}>
        <p>
          Showing results from <.checked_at at={@snapshot.last_checked_at} />. Select Check again to try again.
        </p>
      </Display.alert>
      """
    end

    defp checked_at(assigns) do
      ~H"""
      <time datetime={Presentation.exact_time(@at)} title={Presentation.exact_time(@at)}>{Presentation.human_time(@at)}</time>
      """
    end

    # False when a failed inspection has no tables to keep: the alert stands alone.
    def result?(%{error: error, status: :empty}) when is_binary(error), do: false
    def result?(_snapshot), do: true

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

          <.next_step snapshot={@snapshot} />
        </Display.card>
      </section>
      """
    end

    attr(:announcement, :map, default: nil)

    # Read out after a manual check. The region stays in the page so that its
    # new content is announced.
    def check_announcement(assigns) do
      ~H"""
      <p class="tl-sr-only" role="status" aria-live="polite" data-testid="coverage-announcement"><span :if={@announcement} id={"coverage-announcement-#{@announcement.id}"}>{@announcement.text}</span></p>
      """
    end

    def empty_snapshot?(%Snapshot{status: :empty, last_checked_at: %DateTime{}}), do: true
    def empty_snapshot?(_), do: false

    defp modifier(%{error: error}) when is_binary(error), do: "unchecked"
    defp modifier(%{status: :not_ready}), do: "not-ready"

    defp modifier(%{status: :ready, expected_uncovered_count: count}) when count > 0,
      do: "tracked-ready"

    defp modifier(%{status: :ready}), do: "ready"
    defp modifier(_snapshot), do: "empty"

    defp badge_variant(%{error: error}) when is_binary(error), do: "warning"
    defp badge_variant(%{status: :ready}), do: "success"
    defp badge_variant(%{status: :not_ready}), do: "danger"

    defp badge_label(%{error: error}) when is_binary(error), do: "Couldn't check"
    defp badge_label(%{status: :ready}), do: "Ready"
    defp badge_label(%{status: :not_ready}), do: "Not ready"

    # One sentence saying what to do next. Each row carries its own cause and
    # fix, so it is the same for every Not ready result. A Ready schema mentions
    # only warnings, and a result that could not be refreshed offers nothing.
    defp next_step(%{snapshot: %{error: error}} = assigns) when is_binary(error), do: ~H""

    defp next_step(%{snapshot: %{status: :ready, entries: entries}} = assigns) do
      assigns = assign(assigns, :warned, Enum.count(entries, &Remediation.warned?/1))

      ~H"""
      <p :if={@warned == 1} class="tl-coverage-verdict__next-step">1 table has a warning. It does not block Ready.</p>
      <p :if={@warned > 1} class="tl-coverage-verdict__next-step">{@warned} tables have warnings. They do not block Ready.</p>
      """
    end

    defp next_step(assigns) do
      ~H"""
      <p class="tl-coverage-verdict__next-step">Apply each fix outside Threadline, then select Check again.</p>
      """
    end
  end
end
