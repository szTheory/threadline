defmodule ThreadlinePhoenixWeb.Storybook.Screens.Coverage.SchemaNotFoundStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.CoveragePreview
  alias ThreadlinePhoenixWeb.Storybook.Fixtures

  def doc do
    "The web address names a schema that doesn't exist."
  end

  def source_doc do
    """
    The web address names a schema that doesn't exist.

    Fixture: `Fixtures.coverage_screen(:schema_not_found)`. Source: `route.coverage`
    and `job.operator-coverage-readiness`.

    Static screen: it does not check permissions, read the database or run a fix.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :scene, Fixtures.coverage_screen(:schema_not_found))

    ~H"""
    <CoveragePreview.screen scene={@scene} id_prefix="coverage-schema-not-found" />
    """
  end
end
