defmodule ThreadlinePhoenixWeb.Storybook.Screens.Retention.StartCleanup.NameDidNotMatchStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.{Fixtures, RetentionPreview}

  def doc do
    "See what happens when the typed policy name is wrong."
  end

  def source_doc do
    """
    The typed name did not match

    Fixture: `Fixtures.operations_retention_confirming(:name_did_not_match)`.

    Source: `route.retention-start` and `job.operator-retention-operations`.

    Renderer: `RetentionHistoryLive.Components.start_cleanup_page/1`, which the mounted page
    calls, with `prune_modal/1` open over it.

    Static screen: it does not read the database, check permissions, estimate,
    refresh or delete anything, and its buttons do nothing.
    """
  end

  def render(assigns) do
    assigns =
      assign(assigns, :scene, Fixtures.operations_retention_confirming(:name_did_not_match))

    ~H"""
    <RetentionPreview.start_screen scene={@scene} />
    """
  end
end
