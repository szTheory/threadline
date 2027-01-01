defmodule ThreadlinePhoenixWeb.Storybook.Screens.Retention.StartCleanup.CleanupActiveStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.{Fixtures, RetentionPreview}

  def doc do
    "Wait for the queued or running cleanup to finish before you start another."
  end

  def source_doc do
    """
    Another cleanup is queued or running

    Fixture: `Fixtures.operations_retention_while_a_cleanup_is_active/0`.

    Source: `route.retention-start` and `job.operator-retention-operations`.

    Renderer: `RetentionHistoryLive.Components.start_cleanup_page/1`, which the mounted page
    calls.

    Static screen: it does not read the database, check permissions, estimate,
    refresh or delete anything, and its buttons do nothing.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :scene, Fixtures.operations_retention_while_a_cleanup_is_active())

    ~H"""
    <RetentionPreview.start_screen scene={@scene} />
    """
  end
end
