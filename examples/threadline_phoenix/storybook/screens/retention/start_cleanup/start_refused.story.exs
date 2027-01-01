defmodule ThreadlinePhoenixWeb.Storybook.Screens.Retention.StartCleanup.StartRefusedStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.{Fixtures, RetentionPreview}

  def doc do
    "See why a confirmed cleanup didn’t start."
  end

  def source_doc do
    """
    The cleanup couldn’t start

    Fixture: `Fixtures.operations_retention_with_refused_start/0`.

    Source: `route.retention-start` and `job.operator-retention-operations`.

    Renderer: `RetentionHistoryLive.Components.start_cleanup_page/1`, which the mounted page
    calls.

    Static screen: it does not read the database, check permissions, estimate,
    refresh or delete anything, and its buttons do nothing.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :scene, Fixtures.operations_retention_with_refused_start())

    ~H"""
    <RetentionPreview.start_screen scene={@scene} />
    """
  end
end
