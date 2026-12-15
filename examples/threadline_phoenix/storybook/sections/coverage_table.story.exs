defmodule ThreadlinePhoenixWeb.Storybook.Sections.CoverageTableStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias Threadline.OperatorSurface.Coverage.Snapshot
  alias Threadline.OperatorSurface.Live.CoverageLive

  def doc do
    "See which tables are audited, which are excluded from readiness, and which need a trigger."
  end

  def render(assigns) do
    snapshot =
      Snapshot.from_coverage(
        [
          {:covered, "tickets"},
          {:uncovered, "ticket_replies"},
          {:expected_uncovered, "schema_migrations"}
        ],
        last_checked_at: ~U[2026-05-26 14:30:00Z]
      )

    assigns = assign(assigns, :snapshot, snapshot)

    ~H"""
    <.threadline_preview theme_mode="storybook" inset>
      <CoverageLive.coverage_table
        coverage_for_schema={@snapshot}
        schema_param="public"
        base_path="/audit"
        static_preview
      />
    </.threadline_preview>
    """
  end
end
