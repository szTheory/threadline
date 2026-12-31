defmodule ThreadlinePhoenixWeb.Storybook.Sections.Exports.LongTextStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias Threadline.OperatorSurface.Live.ExportStatusLive

  def doc do
    "Review how long IDs and source filters fit in export history."
  end

  def source_doc do
    """
    Long-text Export history

    Fixture: `ThreadlinePhoenixWeb.Storybook.Fixtures.operations_exports(:long_text)`;
    provenance: the shared `long_id` and `long_string` samples. Source:
    `route.exports`, `job.operator-export-status`, and `source-exports-6`.
    Mounted owners: `proof-exports-1` and `proof-exports-2`.

    The shared production history renderer receives the complete fixture values.
    This static preview does not create an export job or file and does not establish
    permissions, database results, downloads, or persistence.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :scene, Fixtures.operations_exports(:long_text))

    ~H"""
    <.threadline_preview theme_mode="storybook" inset>
      <ExportStatusLive.Components.job_history
        id="operation-exports-long-text"
        job_groups={@scene.job_groups}
        base_path={@scene.base_path}
        static_preview
      />
    </.threadline_preview>
    """
  end
end
