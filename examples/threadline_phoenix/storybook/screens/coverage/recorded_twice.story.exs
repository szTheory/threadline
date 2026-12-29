defmodule ThreadlinePhoenixWeb.Storybook.Screens.Coverage.RecordedTwiceStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.CoveragePreview
  alias ThreadlinePhoenixWeb.Storybook.Fixtures

  def doc do
    "Two capture triggers record every ticket change twice."
  end

  def source_doc do
    """
    Two capture triggers record every ticket change twice.

    Fixture: `Fixtures.coverage_screen(:recorded_twice)`. Source: `route.coverage`
    and `job.operator-coverage-readiness`.

    Static screen: it does not check permissions, read the database or run a fix.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :scene, Fixtures.coverage_screen(:recorded_twice))

    ~H"""
    <CoveragePreview.screen scene={@scene} id_prefix="coverage-recorded-twice" />
    """
  end
end
