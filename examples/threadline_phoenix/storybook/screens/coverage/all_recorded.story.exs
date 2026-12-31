defmodule ThreadlinePhoenixWeb.Storybook.Screens.Coverage.AllRecordedStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.CoveragePreview
  alias ThreadlinePhoenixWeb.Storybook.Fixtures

  def doc do
    "Every table in the schema records its changes."
  end

  def source_doc do
    """
    Every table in the schema records its changes.

    Fixture: `Fixtures.coverage_screen(:all_recorded)`. Source: `route.coverage`
    and `job.operator-coverage-readiness`.

    Static screen: it does not check permissions, read the database or run a fix.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :scene, Fixtures.coverage_screen(:all_recorded))

    ~H"""
    <CoveragePreview.screen scene={@scene} id_prefix="coverage-all-recorded" />
    """
  end
end
