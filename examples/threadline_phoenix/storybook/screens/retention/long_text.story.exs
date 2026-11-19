defmodule ThreadlinePhoenixWeb.Storybook.Screens.Retention.LongTextStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias Threadline.OperatorSurface.Live.RetentionHistoryLive.Components

  def doc do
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
    <.threadline_preview theme="dark">
      <Components.retention_preview preview={@scene.preview} state={@scene.preview_state} />
      <Components.run_history
        runs={@scene.runs}
        runs_count={@scene.runs_count}
        default_limit={@scene.default_limit}
        retention_summary={@scene.retention_summary}
        retention_actions={@scene.retention_actions}
        streamed={@scene.streamed}
        table_id={@scene.table_id}
      />
    </.threadline_preview>
    """
  end
end
