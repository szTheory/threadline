defmodule ThreadlinePhoenixWeb.Storybook.Screens.Coverage.NotRecordedStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.CoveragePreview
  alias ThreadlinePhoenixWeb.Storybook.Fixtures

  def doc do
    "A new table has no capture, so its changes aren't recorded."
  end

  def source_doc do
    """
    A new table has no capture, so its changes aren't recorded.

    Fixture: `Fixtures.coverage_screen(:not_recorded)`. Source: `route.coverage`
    and `job.operator-coverage-readiness`.

    Static screen: it does not check permissions, read the database or run a fix.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :scene, Fixtures.coverage_screen(:not_recorded))

    ~H"""
    <CoveragePreview.screen scene={@scene} id_prefix="coverage-not-recorded" />
    """
  end
end
