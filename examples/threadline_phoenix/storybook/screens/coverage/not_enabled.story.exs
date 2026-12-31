defmodule ThreadlinePhoenixWeb.Storybook.Screens.Coverage.NotEnabledStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.CoveragePreview
  alias ThreadlinePhoenixWeb.Storybook.Fixtures

  def doc do
    "The app hasn't enabled Coverage."
  end

  def source_doc do
    """
    The app hasn't enabled Coverage.

    Fixture: `Fixtures.coverage_screen(:not_enabled)`. Source: `route.coverage`
    and `job.operator-coverage-readiness`.

    Static screen: it does not check permissions, read the database or run a fix.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :scene, Fixtures.coverage_screen(:not_enabled))

    ~H"""
    <CoveragePreview.screen scene={@scene} id_prefix="coverage-not-enabled" />
    """
  end
end
