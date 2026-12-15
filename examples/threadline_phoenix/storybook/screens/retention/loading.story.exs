defmodule ThreadlinePhoenixWeb.Storybook.Screens.Retention.LoadingStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.{Fixtures, RetentionPreview}

  def doc do
    "Wait while Threadline counts what a cleanup would delete."
  end

  def source_doc do
    """
    Loading Retention preview

    Fixture: `ThreadlinePhoenixWeb.Storybook.Fixtures.operations_retention(:loading)`;
    source: `route.retention`, `job.operator-retention-operations`,
    `source-retention-preview`, and `source-retention-6`. Mounted owners are
    `proof-retention-1` and `proof-retention-2`.

    This deterministic static fixture renders the shared loading state and
    preview renderer. It is not a live request, scheduled operation, SQL result, or
    recorded outcome. The page does not query, refresh, prune, schedule, mutate,
    or construct a destructive confirmation target.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :scene, Fixtures.operations_retention(:loading))

    ~H"""
    <RetentionPreview.screen scene={@scene} />
    <RetentionPreview.start_screen scene={@scene} />
    """
  end
end
