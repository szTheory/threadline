defmodule ThreadlinePhoenixWeb.Storybook.Screens.Coverage.NoTablesStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.CoveragePreview
  alias ThreadlinePhoenixWeb.Storybook.Fixtures

  def doc do
    "The schema has no tables to check."
  end

  def source_doc do
    """
    The schema has no tables to check.

    Fixture: `Fixtures.coverage_screen(:no_tables)`. Source: `route.coverage`
    and `job.operator-coverage-readiness`.

    Static screen: it does not check permissions, read the database or run a fix.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :scene, Fixtures.coverage_screen(:no_tables))

    ~H"""
    <CoveragePreview.screen scene={@scene} id_prefix="coverage-no-tables" />
    """
  end
end
