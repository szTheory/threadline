defmodule ThreadlinePhoenixWeb.Storybook.Screens.Retention.DeniedStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias Threadline.OperatorSurface.Live.RetentionHistoryLive.Components
  alias Threadline.OperatorSurface.UI

  def doc do
    """
    Retention denied-state illustration

    Fixture: `ThreadlinePhoenixWeb.Storybook.Fixtures.operations_retention(:denied)`;
    source: `route.retention`, `job.operator-retention-operations`,
    `source-retention-preview`, and `source-retention-6`. Mounted owners are
    `proof-retention-1` and `proof-retention-2`.

    This deterministic static fixture shows the production denied-state
    renderer. The state is an illustration, not an authorization decision. It is
    not a response from the host. It performs no SQL query, refresh, prune,
    scheduling, or mutation, and constructs no destructive confirmation target.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :scene, Fixtures.operations_retention(:denied))

    ~H"""
    <.threadline_preview theme="dark">
      <Components.retention_preview preview={@scene.preview} state={@scene.preview_state} />
      <UI.Data.data_state :if={@scene.scene == :denied} reason={:unauthorized} />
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
