defmodule ThreadlinePhoenixWeb.Storybook.Screens.Retention.CleanupOffStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.{Fixtures, RetentionPreview}

  def doc do
    "See Audit cleanup when automatic cleanup is turned off."
  end

  def source_doc do
    """
    Automatic cleanup off

    Fixture: `Fixtures.operations_retention_with_cleanup_mode(:ordinary, :off)`.

    Source: `route.retention` and `job.operator-retention-operations`.

    Renderer: `RetentionHistoryLive.Components.retention_page/1`, which the mounted page
    calls.

    Static screen: it does not read the database, check permissions, estimate,
    refresh or delete anything, and its buttons do nothing.
    """
  end

  def render(assigns) do
    assigns =
      assign(assigns, :scene, Fixtures.operations_retention_with_cleanup_mode(:ordinary, :off))

    ~H"""
    <RetentionPreview.screen scene={@scene} />
    """
  end
end
