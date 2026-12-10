defmodule ThreadlinePhoenixWeb.Storybook.Screens.Retention.OrdinaryStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.{Fixtures, RetentionPreview}

  def doc do
    "Review the last cleanup and see the estimate for deleting older history."
  end

  def source_doc do
    """
    Ordinary Retention history and estimate

    Fixture: `ThreadlinePhoenixWeb.Storybook.Fixtures.operations_retention(:ordinary)`;
    source: `route.retention`, `job.operator-retention-operations`,
    `source-retention-preview`, and `source-retention-6`. Mounted owners are
    `proof-retention-1` and `proof-retention-2`.

    This deterministic scene shows a completed run that deleted 14 audit changes
    and a separate estimate for the next run, using the shared production screen.
    It is static fixture data, not a SQL result or recorded outcome. It does not
    run a query, prune, schedule, refresh, or mutate retention data, and it does
    not construct a destructive confirmation target.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :scene, Fixtures.operations_retention(:ordinary))

    ~H"""
    <RetentionPreview.screen scene={@scene} />
    <RetentionPreview.start_screen scene={@scene} />
    """
  end
end
