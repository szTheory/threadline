defmodule ThreadlinePhoenixWeb.Storybook.Components.Data.ExportJobHistoryStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias PhoenixStorybook.Rendering.MarkdownRenderer
  alias Threadline.OperatorSurface, as: UI
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc do
    %Doc{
      header: MarkdownRenderer.markdown_to_html("Export job history component"),
      body:
        MarkdownRenderer.markdown_to_html("""
        This component renders the shared production `ExportStatusLive.Components.job_history/1`
        with the deterministic ordinary export fixture. The completed lifecycle label is distinct
        from the readiness group: a completed job is downloadable only when the production
        readiness predicate permits it.

        Fixture provenance: `Fixtures.operations_exports(:ordinary)`. The preview does not read
        the host database, authorize a viewer, refresh jobs, navigate, or download the file.
        """)
    }
  end

  def function, do: &UI.Live.ExportStatusLive.Components.job_history/1

  def imports do
    [{Wrapper, [threadline_preview: 1]}]
  end

  def template do
    """
    <.threadline_preview theme_mode="storybook" surface="transparent">
      <.psb-variation />
    </.threadline_preview>
    """
  end

  def variations do
    ready = Fixtures.operations_exports(:ordinary)

    [
      %Variation{
        id: :ready,
        description: "Completed export with a permitted download action.",
        note: "The readiness group and lifecycle label are shown separately.",
        attributes: %{
          id: "export-job-history-ready",
          jobs_count: ready.jobs_count,
          default_limit: ready.default_limit,
          job_groups: ready.job_groups,
          base_path: ready.base_path
        }
      }
    ]
  end
end
