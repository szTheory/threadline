defmodule ThreadlinePhoenixWeb.Storybook.Screens.Coverage.PartitionNeedsFixStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.CoveragePreview
  alias ThreadlinePhoenixWeb.Storybook.Fixtures

  def doc do
    "Capture is switched off on one partition of a table."
  end

  def source_doc do
    """
    Capture is switched off on one partition of a table.

    Fixture: `Fixtures.coverage_screen(:partition_needs_fix)`. Source: `route.coverage`
    and `job.operator-coverage-readiness`.

    Static screen: it does not check permissions, read the database or run a fix.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :scene, Fixtures.coverage_screen(:partition_needs_fix))

    ~H"""
    <CoveragePreview.screen scene={@scene} id_prefix="coverage-partition-needs-fix" />
    """
  end
end
