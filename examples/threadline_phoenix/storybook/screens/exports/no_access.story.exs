defmodule ThreadlinePhoenixWeb.Storybook.Screens.Exports.NoAccessStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias Threadline.OperatorSurface.UI
  alias Threadline.OperatorSurface.Live.ExportStatusLive.Components
  alias ThreadlinePhoenixWeb.Storybook.Fixtures

  def doc do
    "An account without access to export history."
  end

  def source_doc do
    """
    No access to exports

    Fixture: `Fixtures.operations_exports(:denied)`.

    Source: `route.exports`, `job.operator-export-status`, and `source-exports-6`.

    Renderer: `ExportStatusLive.Components.job_history/1`; mounted owners `proof-exports-1` and `proof-exports-2`.

    Static screen: it does not read host data, authorize a request, create or
    download a file, or establish persistence.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :scene, Fixtures.operations_exports(:denied))

    ~H"""
    <.operator_screen current={:exports} exports_enabled={false} policy_enabled evidence_enabled id_prefix="exports-denied">
      <UI.Page.page_header title="Exports">
        <:lede>Download the files you requested from Timeline.</:lede>
      </UI.Page.page_header>
      <Threadline.OperatorSurface.Components.UnsupportedView.unsupported_view descriptor={Threadline.OperatorSurface.Unsupported.export_denied_descriptor()} base_path={@scene.base_path} static_preview={true} />
    </.operator_screen>
    """
  end
end
