defmodule ThreadlinePhoenixWeb.Storybook.Screens.Coverage.LongNamesStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.CoveragePreview
  alias ThreadlinePhoenixWeb.Storybook.Fixtures

  def doc do
    "Long table names wrap, and a name that isn't safe to paste gets no command."
  end

  def source_doc do
    """
    Long table names wrap, and a name that isn't safe to paste gets no command.

    Fixture: `Fixtures.coverage_screen(:long_names)`. Source: `route.coverage`
    and `job.operator-coverage-readiness`.

    Static screen: it does not check permissions, read the database or run a fix.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :scene, Fixtures.coverage_screen(:long_names))

    ~H"""
    <CoveragePreview.screen scene={@scene} id_prefix="coverage-long-names" />
    """
  end
end
