defmodule ThreadlinePhoenixWeb.Storybook.Screens.Retention.DeniedStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.{Fixtures, RetentionPreview}

  def doc do
    "See what an account without access sees on Audit cleanup."
  end

  def source_doc do
    """
    Retention denied-state illustration

    Fixture: `ThreadlinePhoenixWeb.Storybook.Fixtures.operations_retention(:denied)`;
    source: `route.retention`, `job.operator-retention-operations`,
    `source-retention-preview`, and `source-retention-6`. Mounted owners are
    `proof-retention-1` and `proof-retention-2`.

    This deterministic static fixture shows the production denied-state
    renderer. The state is an illustration, not an authorization decision. It is
    not a response from the host. It performs no SQL query, refresh, prune,
    scheduling, or mutation, and constructs no destructive confirmation target.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :scene, Fixtures.operations_retention(:denied))

    ~H"""
    <RetentionPreview.screen scene={@scene} />
    """
  end
end
