defmodule ThreadlinePhoenixWeb.Storybook.Sections.Exports.ManyStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias Threadline.OperatorSurface.Live.ExportStatusLive

  def doc do
    "Review a queue with completed, running, and failed jobs."
  end

  def source_doc do
    """
    Many-job Export history

    Fixture: `ThreadlinePhoenixWeb.Storybook.Fixtures.operations_exports(:many)`;
    source: `route.exports`, `job.operator-export-status`, and `source-exports-6`.
    Mounted owners: `proof-exports-1` and `proof-exports-2`.

    The deterministic fixture contains five jobs across its existing readiness
    groups. Search filters the visible fixture rows. The preview does not create
    export jobs or files.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :scene, Fixtures.operations_exports(:many))

    ~H"""
    <Threadline.OperatorSurface.Script.js />
    <.threadline_preview theme_mode="storybook" inset>
      <ExportStatusLive.Components.job_history
        id="operation-exports-many"
        job_groups={@scene.job_groups}
        base_path={@scene.base_path}
        static_preview
      />
    </.threadline_preview>
    """
  end
end
