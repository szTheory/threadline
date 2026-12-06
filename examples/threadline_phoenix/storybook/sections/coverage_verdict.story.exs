defmodule ThreadlinePhoenixWeb.Storybook.Sections.CoverageVerdictStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias PhoenixStorybook.Rendering.MarkdownRenderer
  alias Threadline.OperatorSurface.Coverage.Snapshot
  alias Threadline.OperatorSurface.Live.CoverageLive.Components
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc, do: source_doc()

  def source_doc do
    %Doc{
      header: MarkdownRenderer.markdown_to_html("Coverage readiness section"),
      body:
        MarkdownRenderer.markdown_to_html("""
        Review audit readiness for a selected schema. The tracked-ready example uses
        `fixture.coverage-readiness-ordinary` for `route.coverage` and
        `job.operator-coverage-readiness`. Three tables are covered and
        `schema_migrations` is an expected gap.

        The preview renders the shared production `CoverageLive.Components.coverage_verdict/1`.
        The mounted Coverage route owns database reads, authorization, schema selection,
        refresh, and remediation. See [Coverage by table](/dev/storybook/sections/coverage_table)
        for individual table statuses and remediation guidance.
        The production renderer has no component `id` attribute; PhoenixStorybook provides the
        direct variation anchor. Additional examples cover a schema with complete capture, a
        missing trigger, and an inspected schema with no audited tables. A failed inspection is
        reported by the Coverage screen before the readiness section renders.
        """)
    }
  end

  def function, do: &Components.coverage_verdict/1
  def layout, do: :one_column

  def imports do
    [{Wrapper, [threadline_preview: 1]}]
  end

  def template do
    """
    <.threadline_preview theme_mode="storybook" inset>
      <.psb-variation />
    </.threadline_preview>
    """
  end

  def variations do
    coverage = Fixtures.operations_coverage_readiness()

    [
      %Variation{
        id: :tracked_ready,
        description:
          "The public schema is ready for tracked tables, with one expected gap excluded.",
        attributes: %{snapshot: coverage.snapshot, schema: coverage.schema}
      },
      %Variation{
        id: :ready,
        description: "All tracked tables in the support schema are covered.",
        attributes: %{
          snapshot: inspected([{:covered, "tickets"}, {:covered, "ticket_replies"}]),
          schema: "support"
        }
      },
      %Variation{
        id: :not_ready,
        description: "Ticket replies are missing audit capture.",
        attributes: %{
          snapshot: inspected([{:covered, "tickets"}, {:uncovered, "ticket_replies"}]),
          schema: "public"
        }
      },
      %Variation{
        id: :empty,
        description: "The archived support schema has no audited tables.",
        attributes: %{snapshot: inspected([]), schema: "support_archive"}
      }
    ]
  end

  defp inspected(tables),
    do: Snapshot.from_coverage(tables, last_checked_at: ~U[2026-05-26 14:30:00Z])
end
