defmodule ThreadlinePhoenixWeb.Storybook.Screens.Retention.SavedResultsCantLoadStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.{Fixtures, RetentionPreview}

  def doc do
    "See the cleanup log when the saved results can’t be read."
  end

  def source_doc do
    """
    Cleanup results that can’t load

    Fixture: `Fixtures.operations_retention_with_saved_results(:ordinary, :error)`.

    Source: `route.retention` and `job.operator-retention-operations`.

    Renderer: `RetentionHistoryLive.Components.retention_page/1`, which the mounted page
    calls.

    Static screen: it does not read the database, check permissions, estimate,
    refresh or delete anything, and its buttons do nothing.
    """
  end

  def render(assigns) do
    assigns =
      assign(assigns, :scene, Fixtures.operations_retention_with_saved_results(:ordinary, :error))

    ~H"""
    <RetentionPreview.screen scene={@scene} />
    """
  end
end
