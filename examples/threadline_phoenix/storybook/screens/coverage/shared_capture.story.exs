defmodule ThreadlinePhoenixWeb.Storybook.Screens.Coverage.SharedCaptureStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.CoveragePreview
  alias ThreadlinePhoenixWeb.Storybook.Fixtures

  def doc do
    "A copied table shares its capture with the original."
  end

  def source_doc do
    """
    A copied table shares its capture with the original.

    Fixture: `Fixtures.coverage_screen(:shared_capture)`. Source: `route.coverage`
    and `job.operator-coverage-readiness`.

    Static screen: it does not check permissions, read the database or run a fix.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :scene, Fixtures.coverage_screen(:shared_capture))

    ~H"""
    <CoveragePreview.screen scene={@scene} id_prefix="coverage-shared-capture" />
    """
  end
end
