defmodule ThreadlinePhoenixWeb.Storybook.Screens.Coverage.PartitionedNotRecordedStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.CoveragePreview
  alias ThreadlinePhoenixWeb.Storybook.Fixtures

  def doc do
    "A partitioned table isn't recorded, and one partition already has its own capture."
  end

  def source_doc do
    """
    A partitioned table isn't recorded, and one partition already has its own capture.

    Fixture: `Fixtures.coverage_screen(:partitioned_not_recorded)`. Source: `route.coverage`
    and `job.operator-coverage-readiness`.

    Static screen: it does not check permissions, read the database or run a fix.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :scene, Fixtures.coverage_screen(:partitioned_not_recorded))

    ~H"""
    <CoveragePreview.screen scene={@scene} id_prefix="coverage-partitioned-not-recorded" />
    """
  end
end
