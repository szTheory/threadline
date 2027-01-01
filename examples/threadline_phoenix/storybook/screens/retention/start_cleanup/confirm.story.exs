defmodule ThreadlinePhoenixWeb.Storybook.Screens.Retention.StartCleanup.ConfirmStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.{Fixtures, RetentionPreview}

  def doc do
    "Type the policy name to confirm a permanent cleanup."
  end

  def source_doc do
    """
    The confirmation

    Fixture: `Fixtures.operations_retention_confirming/0`.

    Source: `route.retention-start` and `job.operator-retention-operations`.

    Renderer: `RetentionHistoryLive.Components.start_cleanup_page/1`, which the mounted page
    calls, with `prune_modal/1` open over it.

    Static screen: it does not read the database, check permissions, estimate,
    refresh or delete anything, and its buttons do nothing.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :scene, Fixtures.operations_retention_confirming())

    ~H"""
    <RetentionPreview.start_screen scene={@scene} />
    """
  end
end
