defmodule ThreadlinePhoenixWeb.Storybook.Screens.Retention.NotRunningStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.{Fixtures, RetentionPreview}

  def doc do
    "See Audit cleanup when its job isn’t running."
  end

  def source_doc do
    """
    Automatic cleanup not running

    Fixture: `Fixtures.operations_retention_with_cleanup_mode(:empty, :stopped)`.

    Source: `route.retention` and `job.operator-retention-operations`.

    Renderer: `RetentionHistoryLive.Components.retention_page/1`, which the mounted page
    calls.

    Static screen: it does not read the database, check permissions, estimate,
    refresh or delete anything, and its buttons do nothing.
    """
  end

  def render(assigns) do
    assigns =
      assign(assigns, :scene, Fixtures.operations_retention_with_cleanup_mode(:empty, :stopped))

    ~H"""
    <RetentionPreview.screen scene={@scene} />
    """
  end
end
