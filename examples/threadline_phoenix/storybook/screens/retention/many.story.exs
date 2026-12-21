defmodule ThreadlinePhoenixWeb.Storybook.Screens.Retention.ManyStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.{Fixtures, RetentionPreview}

  def doc do
    "See which cleanups finished, which stopped, and what to do next."
  end

  def source_doc do
    """
    Many Retention history rows

    Fixture: `ThreadlinePhoenixWeb.Storybook.Fixtures.operations_retention(:many)`;
    source: `route.retention`, `job.operator-retention-operations`,
    `source-retention-preview`, and `source-retention-6`. Mounted owners are
    `proof-retention-1` and `proof-retention-2`.

    The deterministic fixture contains four history rows, newest first: a
    scheduled run that failed after deleting 4,200 rows, an hourly run that
    deleted 312, a manual run that deleted 18,342, and an earlier run that
    found nothing to delete. The newest row says what happens next.
    These values are static fixture data,
    not SQL results or new run outcomes. This page performs no query, prune,
    scheduling, refresh, or mutation, and constructs no destructive
    confirmation target.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :scene, Fixtures.operations_retention(:many))

    ~H"""
    <RetentionPreview.screen scene={@scene} />
    """
  end
end
