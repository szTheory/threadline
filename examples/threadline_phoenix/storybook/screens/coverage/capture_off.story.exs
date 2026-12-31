defmodule ThreadlinePhoenixWeb.Storybook.Screens.Coverage.CaptureOffStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.CoveragePreview
  alias ThreadlinePhoenixWeb.Storybook.Fixtures

  def doc do
    "Capture is switched off on ticket replies."
  end

  def source_doc do
    """
    Capture is switched off on ticket replies.

    Fixture: `Fixtures.coverage_screen(:capture_off)`. Source: `route.coverage`
    and `job.operator-coverage-readiness`.

    Static screen: it does not check permissions, read the database or run a fix.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :scene, Fixtures.coverage_screen(:capture_off))

    ~H"""
    <CoveragePreview.screen scene={@scene} id_prefix="coverage-capture-off" />
    """
  end
end
