defmodule ThreadlinePhoenixWeb.Storybook.Screens.Retention.EmptyStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias Threadline.OperatorSurface.Live.RetentionHistoryLive.Components
  alias Threadline.OperatorSurface.UI

  def doc do
    """
    Empty Retention history

    Fixture: `ThreadlinePhoenixWeb.Storybook.Fixtures.operations_retention(:empty)`;
    source: `route.retention`, `job.operator-retention-operations`,
    `source-retention-preview`, and `source-retention-6`. Mounted owners are
    `proof-retention-1` and `proof-retention-2`.

    This deterministic fixture has no runs and uses the production empty-state
    renderer. The empty history is a static example, not a recorded run or SQL
    result. The page does not establish authorization, query, refresh, prune,
    scheduling, or mutation behavior; destructive controls are absent and no
    destructive confirmation target is constructed.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :scene, Fixtures.operations_retention(:empty))

    ~H"""
    <.threadline_preview theme="dark">
      <Components.retention_preview preview={@scene.preview} state={@scene.preview_state} />
      <UI.Data.empty_state :if={@scene.runs == []}>
        <:title>No retention runs</:title>
        A run appears here after a confirmed prune or scheduled retention operation.
      </UI.Data.empty_state>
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
