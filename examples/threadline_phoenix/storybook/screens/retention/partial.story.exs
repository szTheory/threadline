defmodule ThreadlinePhoenixWeb.Storybook.Screens.Retention.PartialStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.{Fixtures, RetentionPreview}

  def doc do
    "See a cleanup that is queued and hasn’t started."
  end

  def source_doc do
    """
    Partial Retention history

    Fixture: `ThreadlinePhoenixWeb.Storybook.Fixtures.operations_retention(:partial)`;
    source: `route.retention`, `job.operator-retention-operations`,
    `source-retention-preview`, and `source-retention-6`. Mounted owners are
    `proof-retention-1` and `proof-retention-2`.

    The deterministic fixture contains one queued row with a deletion count of
    zero and no start time, duration, or completion time. The shared history
    shows the queued status and says it has not started; there is no completed
    run yet. Its preview is a static estimate, not a partial SQL query result. It is
    not a recorded outcome. This page performs no SQL query, prune, schedule,
    refresh, or mutation and constructs no destructive confirmation target.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :scene, Fixtures.operations_retention(:partial))

    ~H"""
    <RetentionPreview.screen scene={@scene} />
    """
  end
end
