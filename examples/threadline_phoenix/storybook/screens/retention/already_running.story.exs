defmodule ThreadlinePhoenixWeb.Storybook.Screens.Retention.AlreadyRunningStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.{Fixtures, RetentionPreview}

  def doc do
    "See what you get when a cleanup was already running."
  end

  def source_doc do
    """
    A cleanup already running

    Fixture: `Fixtures.operations_retention_after_already_running/0`.

    Source: `route.retention` and `job.operator-retention-operations`.

    Renderer: `RetentionHistoryLive.Components.retention_page/1`, which the mounted page
    calls.

    Static screen: it does not read the database, check permissions, estimate,
    refresh or delete anything, and its buttons do nothing.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :scene, Fixtures.operations_retention_after_already_running())

    ~H"""
    <RetentionPreview.screen scene={@scene} />
    """
  end
end
