defmodule ThreadlinePhoenixWeb.Storybook.Screens.Coverage.KeyChangedStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.CoveragePreview
  alias ThreadlinePhoenixWeb.Storybook.Fixtures

  def doc do
    "A table's key changed after capture was added."
  end

  def source_doc do
    """
    A table's key changed after capture was added.

    Fixture: `Fixtures.coverage_screen(:key_changed)`. Source: `route.coverage`
    and `job.operator-coverage-readiness`.

    Static screen: it does not check permissions, read the database or run a fix.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :scene, Fixtures.coverage_screen(:key_changed))

    ~H"""
    <CoveragePreview.screen scene={@scene} id_prefix="coverage-key-changed" />
    """
  end
end
