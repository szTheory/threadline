defmodule ThreadlinePhoenixWeb.Storybook.Screens.Exports.NoAccessStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias Threadline.OperatorSurface.Live.ExportStatusLive
  alias ThreadlinePhoenixWeb.Storybook.Fixtures

  def doc do
    "An account without access to export history."
  end

  def source_doc do
    """
    No access to exports

    Fixture: `Fixtures.operations_exports(:denied)`.

    Source: `route.exports`, `job.operator-export-status`, and `source-exports-6`.

    Renderer: `ExportStatusLive.page/1`, which the mounted page calls, drawing
    `UnsupportedView.unsupported_view/1`; mounted owners `proof-exports-1` and `proof-exports-2`.

    Static screen: it does not read host data, authorize a request, create or
    download a file, or establish persistence.
    """
  end

  def render(assigns) do
    assigns =
      assign(
        assigns,
        :page,
        Fixtures.operations_export_page(Fixtures.operations_exports(:denied))
      )

    ~H"""
    <.operator_screen current={:exports} policy_enabled evidence_enabled id_prefix="exports-denied">
      <ExportStatusLive.page {@page} static_preview />
    </.operator_screen>
    """
  end
end
