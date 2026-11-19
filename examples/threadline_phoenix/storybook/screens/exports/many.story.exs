defmodule ThreadlinePhoenixWeb.Storybook.Screens.Exports.ManyStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias Threadline.OperatorSurface.Live.ExportStatusLive

  def doc do
    """
    Many-job Export history

    Fixture: `ThreadlinePhoenixWeb.Storybook.Fixtures.operations_exports(:many)`;
    source: `route.exports`, `job.operator-export-status`, and `source-exports-6`.
    Mounted owners: `proof-exports-1` and `proof-exports-2`.

    The deterministic fixture contains five jobs across its existing readiness
    groups. The shared production history renderer shows the matching count and
    statuses; this static preview does not create export jobs or files.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :scene, Fixtures.operations_exports(:many))

    ~H"""
    <.threadline_preview theme="dark">
      <ExportStatusLive.Components.job_history
        id="operation-exports-many"
        jobs_count={@scene.jobs_count}
        default_limit={@scene.default_limit}
        job_groups={@scene.job_groups}
        base_path={@scene.base_path}
      />
    </.threadline_preview>
    """
  end
end
