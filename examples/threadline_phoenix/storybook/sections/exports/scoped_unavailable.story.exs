defmodule ThreadlinePhoenixWeb.Storybook.Sections.Exports.ScopedUnavailableStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias Threadline.OperatorSurface.Live.ExportStatusLive.Components

  def doc do
    "Export history is unavailable with limited record access."
  end

  def source_doc do
    """
    Scoped export history unavailable

    Route and job: `route.exports` and `job.operator-export-status`. Source references:
    `source-exports-scoped-unavailable` and `source-exports-scoped-screen`.

    State: a scoped Export session cannot inspect background job history because jobs do not
    persist host scope. The operator can return to Timeline and use the existing scope-aware CSV,
    JSON, or NDJSON downloads. This is distinct from a completed job with no file and from Export
    capability denial.

    The screen uses the production `Components.scoped_history_unavailable/1` fragment. Its static
    Timeline link is inert; this story does not resolve host scope, authorize a request, query jobs,
    or perform a download. Mounted owners `proof-exports-scoped-general-mounted` and
    `proof-exports-scoped-export-mounted` establish the scoped guard and no-read behavior.
    """
  end

  def render(assigns) do
    ~H"""
    <.threadline_preview theme_mode="storybook" surface="theme" inset>
      <Components.scoped_history_unavailable base_path="/audit" static_preview={true} />
    </.threadline_preview>
    """
  end
end
