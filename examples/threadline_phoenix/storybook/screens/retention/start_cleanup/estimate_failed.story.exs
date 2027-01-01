defmodule ThreadlinePhoenixWeb.Storybook.Screens.Retention.StartCleanup.EstimateFailedStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.{Fixtures, RetentionPreview}

  def doc do
    "Estimate again when the count couldn’t be made."
  end

  def source_doc do
    """
    The estimate failed

    Fixture: `Fixtures.operations_retention(:error)`.

    Source: `route.retention-start` and `job.operator-retention-operations`.

    Renderer: `RetentionHistoryLive.Components.start_cleanup_page/1`, which the mounted page
    calls.

    Static screen: it does not read the database, check permissions, estimate,
    refresh or delete anything, and its buttons do nothing.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :scene, Fixtures.operations_retention(:error))

    ~H"""
    <RetentionPreview.start_screen scene={@scene} />
    """
  end
end
