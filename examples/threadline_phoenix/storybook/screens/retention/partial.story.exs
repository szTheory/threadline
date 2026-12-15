defmodule ThreadlinePhoenixWeb.Storybook.Screens.Retention.PartialStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.{Fixtures, RetentionPreview}

  def doc do
    "Read a cleanup when some of its details weren’t recorded."
  end

  def source_doc do
    """
    Partial Retention history

    Fixture: `ThreadlinePhoenixWeb.Storybook.Fixtures.operations_retention(:partial)`;
    source: `route.retention`, `job.operator-retention-operations`,
    `source-retention-preview`, and `source-retention-6`. Mounted owners are
    `proof-retention-1` and `proof-retention-2`.

    The deterministic fixture contains one pending row with no deletion count,
    duration, start time, or completion time recorded. The shared history keeps
    the pending status and missing metadata visible; there is no completed run
    yet. Its preview is a static estimate, not a partial SQL query result. It is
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
