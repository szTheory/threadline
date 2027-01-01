defmodule ThreadlinePhoenixWeb.Storybook.Screens.Exports.DetailsFailedStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias Threadline.OperatorSurface.Live.ExportStatusLive
  alias ThreadlinePhoenixWeb.Storybook.Fixtures

  def doc do
    "One failed export and how to try again."
  end

  def source_doc do
    """
    Details of a failed export

    Fixture: `Fixtures.operations_export_page(:many, detail: "failed")`.

    Source: `route.exports`, `job.operator-export-status`, and `source-exports-6`.

    Renderer: `ExportStatusLive.page/1`, which the mounted page calls, drawing
    `ExportStatusLive.Components.job_detail/1`; mounted owners `proof-exports-1` and `proof-exports-2`.

    Static screen: it does not read host data, authorize a request, create or
    download a file, or establish persistence.
    """
  end

  def render(assigns) do
    assigns =
      assign(assigns, :page, Fixtures.operations_export_page(:many, detail: "failed"))

    ~H"""
    <.operator_screen current={:exports} exports_enabled policy_enabled evidence_enabled id_prefix="exports-details-failed">
      <ExportStatusLive.page {@page} static_preview />
    </.operator_screen>
    """
  end
end
