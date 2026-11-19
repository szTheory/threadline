defmodule ThreadlinePhoenixWeb.Storybook.Screens.Retention.PartialStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias Threadline.OperatorSurface.Live.RetentionHistoryLive.Components

  def doc do
    """
    Partial Retention history

    Fixture: `ThreadlinePhoenixWeb.Storybook.Fixtures.operations_retention(:partial)`;
    source: `route.retention`, `job.operator-retention-operations`,
    `source-retention-preview`, and `source-retention-6`. Mounted owners are
    `proof-retention-1` and `proof-retention-2`.

    The deterministic fixture contains one pending row with no deletion count,
    duration, start time, or completion time recorded. The shared history keeps
    the pending status and missing metadata visible; there is no completed run
    yet. Its preview is a static estimate, not a partial SQL query result. It is
    not a recorded outcome. This page performs no SQL query, prune, schedule,
    refresh, or mutation and constructs no destructive confirmation target.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :scene, Fixtures.operations_retention(:partial))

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
