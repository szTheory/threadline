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
        Review audit readiness for a selected schema. The first example uses
        `fixture.coverage-readiness-ordinary` for `route.coverage` and
        `job.operator-coverage-readiness`. Three tables are covered and
        `schema_migrations` is an expected gap, so the schema is Ready.

        The preview renders the shared production `CoverageLive.Components.coverage_verdict/1`.
        The mounted Coverage route owns database reads, authorization, schema selection,
        refresh, and remediation. See [Coverage by table](/dev/storybook/sections/coverage_table)
        for individual table statuses and remediation guidance.
        The production renderer has no component `id` attribute; PhoenixStorybook provides the
        direct variation anchor. Additional examples cover a schema where every table is
        covered, a table that is not covered, a table that needs a fix, a schema with no
        tables to check, a warning, a failed check with an earlier result and a long schema
        name. The Coverage screen reports a failed check above this section.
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
        description: "The public schema is Ready. Its one expected gap does not block that.",
        attributes: %{snapshot: coverage.snapshot, schema: coverage.schema}
      },
      %Variation{
        id: :ready,
        description: "Every table in the support schema is covered.",
        attributes: %{
          snapshot: inspected([{:covered, "tickets"}, {:covered, "ticket_replies"}]),
          schema: "support"
        }
      },
      %Variation{
        id: :not_ready,
        description: "Ticket replies are not covered.",
        attributes: %{
          snapshot: inspected([{:covered, "tickets"}, {:uncovered, "ticket_replies"}]),
          schema: "public"
        }
      },
      %Variation{
        id: :needs_fix,
        description: "Ticket replies need a fix: their capture trigger is disabled.",
        attributes: %{
          snapshot:
            Fixtures.operations_coverage_disabled_trigger(
              [{:covered, "tickets"}, {:covered, "ticket_replies"}],
              "ticket_replies"
            ),
          schema: "public"
        }
      },
      %Variation{
        id: :empty,
        description: "The archived support schema has no tables to check.",
        attributes: %{snapshot: inspected([]), schema: "support_archive"}
      },
      scene_variation(
        :warnings,
        "The public schema is Ready, and a warning on organizations does not block that.",
        :with_warning
      ),
      scene_variation(
        :earlier_results,
        "The check failed, so the last result stays and offers no next step.",
        :earlier_results
      ),
      scene_variation(:long_schema, "A schema name as long as PostgreSQL allows.", :long_schema)
    ]
  end

  # The same result the Coverage screen story of this situation draws.
  defp scene_variation(id, description, scene) do
    %{snapshot: snapshot, schema: schema} = Fixtures.coverage_screen(scene)

    %Variation{
      id: id,
      description: description,
      attributes: %{snapshot: snapshot, schema: schema}
    }
  end

  defp inspected(tables),
    do: Snapshot.from_coverage(tables, last_checked_at: ~U[2026-05-26 14:30:00Z])
end
