defmodule ThreadlinePhoenixWeb.Storybook.Screens.Coverage.CouldntCheckStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.CoveragePreview
  alias ThreadlinePhoenixWeb.Storybook.Fixtures

  def doc do
    "The check failed and there is no earlier result."
  end

  def source_doc do
    """
    The check failed and there is no earlier result.

    Fixture: `Fixtures.coverage_screen(:couldnt_check)`. Source: `route.coverage`
    and `job.operator-coverage-readiness`.

    Static screen: it does not check permissions, read the database or run a fix.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :scene, Fixtures.coverage_screen(:couldnt_check))

    ~H"""
    <CoveragePreview.screen scene={@scene} id_prefix="coverage-couldnt-check" />
    """
  end
end
