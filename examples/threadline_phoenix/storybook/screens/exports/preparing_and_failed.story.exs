defmodule ThreadlinePhoenixWeb.Storybook.Screens.Exports.PreparingAndFailedStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias Threadline.OperatorSurface.Live.ExportStatusLive
  alias ThreadlinePhoenixWeb.Storybook.Fixtures

  def doc do
    "Exports still being prepared, beside a finished and a failed one."
  end

  def source_doc do
    """
    Preparing and failed exports

    Fixture: `Fixtures.operations_exports(:many)`.

    Source: `route.exports`, `job.operator-export-status`, and `source-exports-6`.

    Renderer: `ExportStatusLive.page/1`, which the mounted page calls, drawing
    `ExportStatusLive.Components.job_history/1`; mounted owners `proof-exports-1` and `proof-exports-2`.

    Static screen: it does not read host data, authorize a request, create or
    download a file, or establish persistence.
    """
  end

  def render(assigns) do
    assigns =
      assign(assigns, :page, Fixtures.operations_export_page(Fixtures.operations_exports(:many)))

    ~H"""
    <.operator_screen current={:exports} exports_enabled policy_enabled evidence_enabled id_prefix="exports-many">
      <ExportStatusLive.page {@page} static_preview />
    </.operator_screen>
    """
  end
end
