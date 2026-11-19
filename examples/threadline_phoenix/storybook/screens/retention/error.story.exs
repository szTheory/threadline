defmodule ThreadlinePhoenixWeb.Storybook.Screens.Retention.ErrorStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias Threadline.OperatorSurface.Live.RetentionHistoryLive.Components
  alias Threadline.OperatorSurface.UI

  def doc do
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
    <.threadline_preview theme="dark">
      <Components.retention_preview preview={@scene.preview} state={@scene.preview_state} />
      <UI.Data.error_state :if={@scene.scene == :error}>
        <:title>Retention history could not be loaded</:title>
        The saved runs are unchanged. Refresh to check their current status.
      </UI.Data.error_state>
      <Components.run_history
        :if={@scene.runs != []}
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
