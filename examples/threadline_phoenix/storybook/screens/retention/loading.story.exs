defmodule ThreadlinePhoenixWeb.Storybook.Screens.Retention.LoadingStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias Threadline.OperatorSurface.Live.RetentionHistoryLive.Components
  alias Threadline.OperatorSurface.UI

  def doc do
    """
    Loading Retention preview

    Fixture: `ThreadlinePhoenixWeb.Storybook.Fixtures.operations_retention(:loading)`;
    source: `route.retention`, `job.operator-retention-operations`,
    `source-retention-preview`, and `source-retention-6`. Mounted owners are
    `proof-retention-1` and `proof-retention-2`.

    This deterministic static fixture renders the shared loading state and
    preview renderer. It is not a live request, scheduled operation, SQL result, or
    recorded outcome. The page does not query, refresh, prune, schedule, mutate,
    or construct a destructive confirmation target.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :scene, Fixtures.operations_retention(:loading))

    ~H"""
    <.threadline_preview theme="dark">
      <UI.Data.data_state reason={:loading} />
      <Components.retention_preview preview={@scene.preview} state={@scene.preview_state} />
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
