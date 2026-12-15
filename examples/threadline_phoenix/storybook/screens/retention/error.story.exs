defmodule ThreadlinePhoenixWeb.Storybook.Screens.Retention.ErrorStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.{Fixtures, RetentionPreview}

  def doc do
    "See what Audit cleanup shows when cleanup history can’t load."
  end

  def source_doc do
    """
    Retention preview and history error

    Fixture: `ThreadlinePhoenixWeb.Storybook.Fixtures.operations_retention(:error)`;
    source: `route.retention`, `job.operator-retention-operations`,
    `source-retention-preview`, and `source-retention-6`. Mounted owners are
    `proof-retention-1` and `proof-retention-2`.

    This deterministic static projection renders the shared preview and history
    error states. It is not a saved failed run. It is not a retry result. It is
    not an authorization decision. It performs no SQL query, refresh, prune,
    scheduling, or mutation; no destructive confirmation target is constructed.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :scene, Fixtures.operations_retention(:error))

    ~H"""
    <RetentionPreview.screen scene={@scene} />
    <RetentionPreview.start_screen scene={@scene} />
    """
  end
end
