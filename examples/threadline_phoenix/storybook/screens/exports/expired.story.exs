defmodule ThreadlinePhoenixWeb.Storybook.Screens.Exports.ExpiredStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias Threadline.OperatorSurface.Live.ExportStatusLive
  alias ThreadlinePhoenixWeb.Storybook.Fixtures

  def doc do
    "A finished export whose file has expired. It can no longer be downloaded."
  end

  def source_doc do
    """
    Export expired

    Fixture: `Fixtures.operations_exports_with_expired_file/0`: the completed
    export, eight days old.

    Source: `route.exports`, `job.operator-export-status`, and `source-exports-6`.

    Renderer: `ExportStatusLive.page/1`, which the mounted page calls, drawing
    `ExportStatusLive.Components.job_history/1`.

    Static screen: it does not read host data, authorize a request, create or
    download a file, or establish persistence.
    """
  end

  def render(assigns) do
    assigns =
      assign(
        assigns,
        :page,
        Fixtures.operations_export_page(Fixtures.operations_exports_with_expired_file())
      )

    ~H"""
    <.operator_screen current={:exports} exports_enabled policy_enabled evidence_enabled id_prefix="exports-expired">
      <ExportStatusLive.page {@page} static_preview />
    </.operator_screen>
    """
  end
end
