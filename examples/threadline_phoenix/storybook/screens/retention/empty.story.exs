defmodule ThreadlinePhoenixWeb.Storybook.Screens.Retention.EmptyStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.{Fixtures, RetentionPreview}

  def doc do
    "See Audit cleanup before any cleanup has run."
  end

  def source_doc do
    """
    Empty Retention history

    Fixture: `ThreadlinePhoenixWeb.Storybook.Fixtures.operations_retention(:empty)`;
    source: `route.retention`, `job.operator-retention-operations`,
    `source-retention-preview`, and `source-retention-6`. Mounted owners are
    `proof-retention-1` and `proof-retention-2`.

    This deterministic fixture has no runs and uses the production empty-state
    renderer. The empty history is a static example, not a recorded run or SQL
    result. The page does not establish authorization, query, refresh, prune,
    scheduling, or mutation behavior; destructive controls are absent and no
    destructive confirmation target is constructed.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :scene, Fixtures.operations_retention(:empty))

    ~H"""
    <RetentionPreview.screen scene={@scene} />
    """
  end
end
