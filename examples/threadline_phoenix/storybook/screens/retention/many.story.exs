defmodule ThreadlinePhoenixWeb.Storybook.Screens.Retention.ManyStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias Threadline.OperatorSurface.Live.RetentionHistoryLive.Components

  def doc do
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
