defmodule ThreadlinePhoenixWeb.Storybook.Screens.Coverage.WithWarningStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.CoveragePreview
  alias ThreadlinePhoenixWeb.Storybook.Fixtures

  def doc do
    "Changes are recorded, but an older trigger means Threadline can't detect a key change."
  end

  def source_doc do
    """
    Changes are recorded, but an older trigger means Threadline can't detect a key change.

    Fixture: `Fixtures.coverage_screen(:with_warning)`. Source: `route.coverage`
    and `job.operator-coverage-readiness`.

    Static screen: it does not check permissions, read the database or run a fix.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :scene, Fixtures.coverage_screen(:with_warning))

    ~H"""
    <CoveragePreview.screen scene={@scene} id_prefix="coverage-with-warning" />
    """
  end
end
