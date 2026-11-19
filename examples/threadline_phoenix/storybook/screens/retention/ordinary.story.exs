defmodule ThreadlinePhoenixWeb.Storybook.Screens.Retention.OrdinaryStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias Threadline.OperatorSurface.Live.RetentionHistoryLive.Components

  def doc do
    """
    Ordinary Retention history and estimate

    Fixture: `ThreadlinePhoenixWeb.Storybook.Fixtures.operations_retention(:ordinary)`;
    source: `route.retention`, `job.operator-retention-operations`,
    `source-retention-preview`, and `source-retention-6`. Mounted owners are
    `proof-retention-1` and `proof-retention-2`.

    This deterministic scene shows the completed-small14-row record and a
    14-AuditChange preview projection through the shared production renderers.
    It is static fixture data, not a SQL result or recorded outcome. It does not
    run a query, prune, schedule, refresh, or mutate retention data, and it does
    not construct a destructive confirmation target.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :scene, Fixtures.operations_retention(:ordinary))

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
