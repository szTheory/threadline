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
        with deterministic ordinary and partial export fixtures. The completed lifecycle label is
        distinct from the readiness group: a completed job is downloadable only when the production
        readiness predicate permits it. The unavailable variation has no output file, so it keeps
        its completed lifecycle while showing `File unavailable` and no download action.

        Fixture provenance: `Fixtures.operations_exports(:ordinary)` and
        `Fixtures.operations_exports(:partial)`. The preview does not read the host database,
        authorize a viewer, or refresh jobs. Its production actor, source-search, and eligible
        download links remain visible but are inert in this static preview.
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
    unavailable = Fixtures.operations_exports(:partial)

    [
      %Variation{
        id: :ready,
        description: "Completed export whose production state permits a download.",
        note: "The readiness group and lifecycle label are separate; preview links are inert.",
        attributes: %{
          id: "export-job-history-ready",
          jobs_count: ready.jobs_count,
          default_limit: ready.default_limit,
          job_groups: ready.job_groups,
          base_path: ready.base_path,
          static_preview: true
        }
      },
      %Variation{
        id: :unavailable,
        description: "Completed export without an available output file.",
        note:
          "The lifecycle remains Completed while the row explains that its file is unavailable.",
        attributes: %{
          id: "export-job-history-unavailable",
          jobs_count: unavailable.jobs_count,
          default_limit: unavailable.default_limit,
          job_groups: unavailable.job_groups,
          base_path: unavailable.base_path,
          static_preview: true
        }
      }
    ]
  end
end
