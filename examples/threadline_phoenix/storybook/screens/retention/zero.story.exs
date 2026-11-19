defmodule ThreadlinePhoenixWeb.Storybook.Screens.Retention.ZeroStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias Threadline.OperatorSurface.Live.RetentionHistoryLive.Components
  alias Threadline.OperatorSurface.UI

  def doc do
    """
    Zero-count Retention preview

    Fixture: `ThreadlinePhoenixWeb.Storybook.Fixtures.operations_retention(:zero)`;
    source: `route.retention`, `job.operator-retention-operations`,
    `source-retention-preview`, and `source-retention-6`. Mounted owners are
    `proof-retention-1` and `proof-retention-2`.

    This is a separate review route for the deterministic zero-count fixture.
    It has no history rows and shows zero preview candidates. The values are a
    static projection, not a SQL result or recorded outcome. The page performs
    no query, prune, scheduling, refresh, or mutation; no destructive
    confirmation target is constructed.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :scene, Fixtures.operations_retention(:zero))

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
