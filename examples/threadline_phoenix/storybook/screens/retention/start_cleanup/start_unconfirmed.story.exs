defmodule ThreadlinePhoenixWeb.Storybook.Screens.Retention.StartCleanup.StartUnconfirmedStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.{Fixtures, RetentionPreview}

  def doc do
    "The request may still be queued. Check the history before you start another."
  end

  def source_doc do
    """
    The cleanup request couldn’t be confirmed

    Fixture: `Fixtures.operations_retention_with_unconfirmed_start/0`.

    Source: `route.retention-start` and `job.operator-retention-operations`.

    Renderer: `RetentionHistoryLive.Components.start_cleanup_page/1`, which the mounted page
    calls.

    Static screen: it does not read the database, check permissions, estimate,
    refresh or delete anything, and its buttons do nothing.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :scene, Fixtures.operations_retention_with_unconfirmed_start())

    ~H"""
    <RetentionPreview.start_screen scene={@scene} />
    """
  end
end
