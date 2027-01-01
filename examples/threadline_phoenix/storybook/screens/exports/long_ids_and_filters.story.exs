defmodule ThreadlinePhoenixWeb.Storybook.Screens.Exports.LongIdsAndFiltersStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias Threadline.OperatorSurface.Live.ExportStatusLive
  alias ThreadlinePhoenixWeb.Storybook.Fixtures

  def doc do
    "Long IDs and source filters in export history."
  end

  def source_doc do
    """
    Long IDs and filters

    Fixture: `Fixtures.operations_exports(:long_text)`.

    Source: `route.exports`, `job.operator-export-status`, and `source-exports-6`.

    Renderer: `ExportStatusLive.page/1`, which the mounted page calls, drawing
    `ExportStatusLive.Components.job_history/1`; mounted owners `proof-exports-1` and `proof-exports-2`.

    Static screen: it does not read host data, authorize a request, create or
    download a file, or establish persistence.
    """
  end

  def render(assigns) do
    assigns =
      assign(
        assigns,
        :page,
        Fixtures.operations_export_page(Fixtures.operations_exports(:long_text))
      )

    ~H"""
    <.operator_screen current={:exports} exports_enabled policy_enabled evidence_enabled id_prefix="exports-long">
      <ExportStatusLive.page {@page} static_preview />
    </.operator_screen>
    """
  end
end
