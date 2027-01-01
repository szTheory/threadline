defmodule ThreadlinePhoenixWeb.Storybook.Screens.Retention.LoadingStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.{Fixtures, RetentionPreview}

  def doc do
    "Wait while the cleanup history is read."
  end

  def source_doc do
    """
    Loading cleanup history

    Fixture: `Fixtures.operations_retention(:loading)`.

    Source: `route.retention` and `job.operator-retention-operations`.

    Renderer: `RetentionHistoryLive.Components.retention_page/1`, which the mounted page
    calls.

    Static screen: it does not read the database, check permissions, estimate,
    refresh or delete anything, and its buttons do nothing.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :scene, Fixtures.operations_retention(:loading))

    ~H"""
    <RetentionPreview.screen scene={@scene} />
    """
  end
end
