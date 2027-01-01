defmodule ThreadlinePhoenixWeb.Storybook.Screens.Retention.StartCleanup.RecordsToDeleteStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.{Fixtures, RetentionPreview}

  def doc do
    "Check how many audit changes a cleanup would delete before you start it."
  end

  def source_doc do
    """
    Start a cleanup with changes to delete

    Fixture: `Fixtures.operations_retention(:ordinary)`.

    Source: `route.retention-start` and `job.operator-retention-operations`.

    Renderer: `RetentionHistoryLive.Components.start_cleanup_page/1`, which the mounted page
    calls.

    Static screen: it does not read the database, check permissions, estimate,
    refresh or delete anything, and its buttons do nothing.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :scene, Fixtures.operations_retention(:ordinary))

    ~H"""
    <RetentionPreview.start_screen scene={@scene} />
    """
  end
end
