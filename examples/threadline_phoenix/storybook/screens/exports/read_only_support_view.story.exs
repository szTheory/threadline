defmodule ThreadlinePhoenixWeb.Storybook.Screens.Exports.ReadOnlySupportViewStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias Threadline.OperatorSurface.UI
  alias Threadline.OperatorSurface.Live.ExportStatusLive.Components
  alias ThreadlinePhoenixWeb.Storybook.Fixtures

  def doc do
    "Export history in a read-only support view."
  end

  def source_doc do
    """
    Read-only support view

    State: `Components.scoped_history_unavailable/1`.

    Source: `route.exports`, `job.operator-export-status`, and `source-exports-6`.

    Renderer: `ExportStatusLive.Components.job_history/1`; mounted owners `proof-exports-1` and `proof-exports-2`.

    Static screen: it does not read host data, authorize a request, create or
    download a file, or establish persistence.
    """
  end

  def render(assigns) do
    ~H"""
    <.operator_screen current={:exports} exports_enabled policy_enabled evidence_enabled id_prefix="exports-scoped">
      <UI.Page.page_header title="Exports">
        <:lede>Download the files you requested from Timeline.</:lede>
      </UI.Page.page_header>
      <Components.scoped_history_unavailable base_path="/audit" static_preview={true} />
    </.operator_screen>
    """
  end
end
