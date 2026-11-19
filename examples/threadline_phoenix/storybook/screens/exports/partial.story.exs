defmodule ThreadlinePhoenixWeb.Storybook.Screens.Exports.PartialStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias Threadline.OperatorSurface.Live.ExportStatusLive

  def doc do
    """
    Export history with partial metadata

    Fixture: `ThreadlinePhoenixWeb.Storybook.Fixtures.operations_exports(:partial)`;
    source: `route.exports`, `job.operator-export-status`, and `source-exports-6`.
    Mounted owners: `proof-exports-1` and `proof-exports-2`.

    The deterministic fixture has one completed row with its file path and start
    time absent. The shared production history renderer preserves those omissions;
    this static example does not claim file availability, a persisted outcome, or a
    downloadable export.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :scene, Fixtures.operations_exports(:partial))

    ~H"""
    <.threadline_preview theme="dark">
      <ExportStatusLive.Components.job_history
        id="operation-exports-partial"
        jobs_count={@scene.jobs_count}
        default_limit={@scene.default_limit}
        job_groups={@scene.job_groups}
        base_path={@scene.base_path}
      />
    </.threadline_preview>
    """
  end
end
