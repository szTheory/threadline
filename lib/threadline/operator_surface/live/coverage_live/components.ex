if Code.ensure_loaded?(Phoenix.LiveView) do
  defmodule Threadline.OperatorSurface.Live.CoverageLive.Components do
    @moduledoc false

    use Phoenix.Component

    alias Threadline.OperatorSurface.Coverage.Snapshot

    attr(:snapshot, :map, required: true)
    attr(:schema, :string, required: true)

    def coverage_verdict(assigns) do
      ~H"""
      <section class={["tl-coverage-verdict", "tl-coverage-verdict--#{verdict_status(@snapshot)}"]} aria-label="Selected schema readiness">
        <%!-- Density (signal-to-chrome): no "Selected schema readiness" eyebrow
        and no "selected schema: … · Checked …" meta line here. The section is already
        marked by its aria-label and status chip, the verdict heading names the schema
        and readiness, and the page-header meta above owns schema + last-checked —
        restating any of them inside the verdict is chrome. --%>
        <span class={["tl-coverage-verdict__status", "tl-chip", verdict_chip_class(@snapshot)]}>
          <%= verdict_label(@snapshot) %>
        </span>
        <h2 class="tl-coverage-verdict__title"><%= verdict_heading(@snapshot, @schema) %></h2>
        <dl class="tl-coverage-verdict__counts">
          <div class="tl-coverage-verdict__count">
            <dt>Covered</dt>
            <dd><%= @snapshot.covered_count %></dd>
          </div>
          <div class="tl-coverage-verdict__count">
            <dt>Needs capture</dt>
            <dd><%= @snapshot.uncovered_count %></dd>
          </div>
          <div class="tl-coverage-verdict__count">
            <dt>Expected gaps</dt>
            <dd><%= @snapshot.expected_uncovered_count %></dd>
          </div>
        </dl>
        <p class="tl-coverage-verdict__next-step"><%= verdict_next_step(@snapshot, @schema) %></p>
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

    defp verdict_chip_class(snapshot) do
      cond do
        empty_snapshot?(snapshot) -> "tl-chip--warning"
        snapshot.uncovered_count > 0 -> "tl-chip--danger"
        snapshot.expected_uncovered_count > 0 -> "tl-chip--success"
        true -> "tl-chip--success"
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

    defp verdict_heading(snapshot, schema) do
      cond do
        empty_snapshot?(snapshot) ->
          "No audited tables found"

        snapshot.uncovered_count > 0 ->
          count = snapshot.uncovered_count
          verb = if count == 1, do: "needs", else: "need"
          "Not ready for #{schema}: #{count} #{table_word(count)} #{verb} capture."

        snapshot.expected_uncovered_count > 0 ->
          "Ready for tracked tables in #{schema}: #{snapshot.covered_count} covered, #{snapshot.expected_uncovered_count} expected gaps excluded."

        true ->
          "Ready for #{schema}: all tracked tables covered."
      end
    end

    defp verdict_next_step(snapshot, schema) do
      verifier = verifier_command(schema)

      cond do
        empty_snapshot?(snapshot) ->
          "Generate trigger migrations for the tables that should be tracked, apply them, then refresh audit readiness."

        snapshot.uncovered_count > 0 ->
          "Fix rows marked Not audited, apply the migration, run #{verifier}, then refresh."

        snapshot.expected_uncovered_count > 0 ->
          "Expected gaps are excluded from readiness. Run #{verifier}, then refresh."

        true ->
          "Run #{verifier}, then refresh."
      end
    end

    defp verifier_command("public"), do: "mix threadline.verify_coverage"
    defp verifier_command(schema), do: "mix threadline.verify_coverage --schema=#{schema}"

    defp table_word(1), do: "table"
    defp table_word(_), do: "tables"
  end
end
