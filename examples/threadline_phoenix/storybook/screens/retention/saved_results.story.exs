defmodule ThreadlinePhoenixWeb.Storybook.Screens.Retention.SavedResultsStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.{Fixtures, RetentionPreview}

  def doc do
    "Match the results your app saved to the cleanups by their time."
  end

  def source_doc do
    """
    Audit cleanup with cleanup results

    Fixture: `Fixtures.operations_retention_with_saved_results(:ordinary)`.

    Source: `route.retention` and `job.operator-retention-operations`.

    Renderer: `RetentionHistoryLive.Components.retention_page/1`, which the mounted page
    calls.

    Static screen: it does not read the database, check permissions, estimate,
    refresh or delete anything, and its buttons do nothing.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :scene, Fixtures.operations_retention_with_saved_results(:ordinary))

    ~H"""
    <RetentionPreview.screen scene={@scene} />
    """
  end
end
