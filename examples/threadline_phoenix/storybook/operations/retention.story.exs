defmodule ThreadlinePhoenixWeb.Storybook.Operations.RetentionStory do
  use PhoenixStorybook.Story, :page
  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias Threadline.OperatorSurface.Live.RetentionHistoryLive.Components
  alias Threadline.OperatorSurface.UI

  def doc do
    """
    Retention history and estimate scenes

    This page composes the shared Retention history and estimate renderers for the
    existing static scene IDs: #{Enum.map_join(Fixtures.operation_cases(), ", ", &to_string/1)}.
    Its owner is `route.retention` / `job.operator-retention-operations`, with
    `source-retention-preview`, `source-retention-6`, `proof-retention-1`, and
    `proof-retention-2`. Ordinary history uses the deterministic
    `completed-small14-row record`. `scenario.offboarded-co-retention-boundary` is a
    separate destructive-proof boundary, never executed by this page. Preview counts
    are static projections, not SQL results or recorded outcomes.

    Static composition cannot establish permissions, SQL counts, persistence or
    reconnect safety. Destructive controls are absent and no confirmation target is
    constructed. The empty state is a static example, not a recorded run; the error
    state is also a static projection.
    """
  end

  def render(assigns) do
    assigns =
      assign(
        assigns,
        :scenes,
        Enum.map(Fixtures.operation_cases(), &Fixtures.operations_retention/1)
      )

    ~H"""
    <.threadline_preview theme="dark">
      <UI.Display.stack gap="section">
          <div :for={scene <- @scenes}>
            <UI.Data.data_state :if={scene.scene == :loading} reason={:loading} />
            <Components.retention_preview preview={scene.preview} state={scene.preview_state} />
            <UI.Data.empty_state :if={scene.scene in [:empty, :zero]}><:title>No retention runs</:title>A run appears here after a confirmed prune or scheduled retention operation.</UI.Data.empty_state>
            <UI.Data.error_state :if={scene.scene == :error}><:title>Retention history could not be loaded</:title>The saved runs are unchanged. Refresh to check their current status.</UI.Data.error_state>
            <UI.Data.data_state :if={scene.scene == :denied} reason={:unauthorized} />
            <Components.run_history :if={scene.runs != []} runs={scene.runs} runs_count={scene.runs_count} default_limit={scene.default_limit} retention_summary={scene.retention_summary} retention_actions={scene.retention_actions} streamed={scene.streamed} table_id={scene.table_id} />
          </div>
        </UI.Display.stack>
    </.threadline_preview>
    """
  end
end
