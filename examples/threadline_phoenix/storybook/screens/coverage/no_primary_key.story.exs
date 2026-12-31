defmodule ThreadlinePhoenixWeb.Storybook.Screens.Coverage.NoPrimaryKeyStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.CoveragePreview
  alias ThreadlinePhoenixWeb.Storybook.Fixtures

  def doc do
    "A join table needs a primary key before capture can be added."
  end

  def source_doc do
    """
    A join table needs a primary key before capture can be added.

    Fixture: `Fixtures.coverage_screen(:no_primary_key)`. Source: `route.coverage`
    and `job.operator-coverage-readiness`.

    Static screen: it does not check permissions, read the database or run a fix.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :scene, Fixtures.coverage_screen(:no_primary_key))

    ~H"""
    <CoveragePreview.screen scene={@scene} id_prefix="coverage-no-primary-key" />
    """
  end
end
