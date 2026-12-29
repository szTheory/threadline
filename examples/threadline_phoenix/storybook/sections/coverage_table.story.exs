defmodule ThreadlinePhoenixWeb.Storybook.Sections.CoverageTableStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias Threadline.OperatorSurface.Live.CoverageLive
  alias ThreadlinePhoenixWeb.Storybook.Fixtures

  def doc do
    "See which tables need a fix, which are not covered, which are expected gaps, and which are covered."
  end

  def render(assigns) do
    snapshot =
      Fixtures.operations_coverage_disabled_trigger(
        [
          {:covered, "tickets"},
          {:covered, "ticket_attachments"},
          {:uncovered, "ticket_replies"},
          {:expected_uncovered, "schema_migrations"}
        ],
        "ticket_attachments"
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
