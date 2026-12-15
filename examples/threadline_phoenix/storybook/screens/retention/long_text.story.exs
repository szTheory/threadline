defmodule ThreadlinePhoenixWeb.Storybook.Screens.Retention.LongTextStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.{Fixtures, RetentionPreview}

  def doc do
    "Check that long table names and cleanup IDs stay readable."
  end

  def source_doc do
    """
    Long-text Retention history and estimate

    Fixture: `ThreadlinePhoenixWeb.Storybook.Fixtures.operations_retention(:long_text)`;
    source: `route.retention`, `job.operator-retention-operations`,
    `source-retention-preview`, and `source-retention-6`. Mounted owners are
    `proof-retention-1` and `proof-retention-2`.

    This deterministic fixture preserves the complete `Fixtures.sample("long_id")`
    run identifier, large recorded count, and existing preview copy without
    abbreviation. The preview and history values are static fixture data, not
    SQL results or new outcomes. The page performs no query, prune, scheduling,
    refresh, or mutation, and constructs no destructive confirmation target.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :scene, Fixtures.operations_retention(:long_text))

    ~H"""
    <RetentionPreview.screen scene={@scene} />
    <RetentionPreview.start_screen scene={@scene} />
    """
  end
end
