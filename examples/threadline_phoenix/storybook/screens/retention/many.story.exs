defmodule ThreadlinePhoenixWeb.Storybook.Screens.Retention.ManyStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.{Fixtures, RetentionPreview}

  def doc do
    "Compare recent retention runs and their outcomes."
  end

  def source_doc do
    """
    Many Retention history rows

    Fixture: `ThreadlinePhoenixWeb.Storybook.Fixtures.operations_retention(:many)`;
    source: `route.retention`, `job.operator-retention-operations`,
    `source-retention-preview`, and `source-retention-6`. Mounted owners are
    `proof-retention-1` and `proof-retention-2`.

    The deterministic fixture contains three history rows: two completed runs
    and one failed run without a deletion count. The summary shows only the
    recorded counts from completed runs. These values are static fixture data,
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
