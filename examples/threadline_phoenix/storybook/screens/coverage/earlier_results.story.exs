defmodule ThreadlinePhoenixWeb.Storybook.Screens.Coverage.EarlierResultsStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.CoveragePreview
  alias ThreadlinePhoenixWeb.Storybook.Fixtures

  def doc do
    "The check failed, so the page shows the last result and its time."
  end

  def source_doc do
    """
    The check failed, so the page shows the last result and its time.

    Fixture: `Fixtures.coverage_screen(:earlier_results)`. Source: `route.coverage`
    and `job.operator-coverage-readiness`.

    Static screen: it does not check permissions, read the database or run a fix.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :scene, Fixtures.coverage_screen(:earlier_results))

    ~H"""
    <CoveragePreview.screen scene={@scene} id_prefix="coverage-earlier-results" />
    """
  end
end
