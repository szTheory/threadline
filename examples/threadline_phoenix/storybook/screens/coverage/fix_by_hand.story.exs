defmodule ThreadlinePhoenixWeb.Storybook.Screens.Coverage.FixByHandStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.CoveragePreview
  alias ThreadlinePhoenixWeb.Storybook.Fixtures

  def doc do
    "Two tables whose triggers have to be fixed by hand."
  end

  def source_doc do
    """
    Two tables whose triggers have to be fixed by hand.

    Fixture: `Fixtures.coverage_screen(:fix_by_hand)`. Source: `route.coverage`
    and `job.operator-coverage-readiness`.

    Static screen: it does not check permissions, read the database or run a fix.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :scene, Fixtures.coverage_screen(:fix_by_hand))

    ~H"""
    <CoveragePreview.screen scene={@scene} id_prefix="coverage-fix-by-hand" />
    """
  end
end
