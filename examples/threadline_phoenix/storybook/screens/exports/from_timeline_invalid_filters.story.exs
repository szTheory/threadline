defmodule ThreadlinePhoenixWeb.Storybook.Screens.Exports.FromTimelineInvalidFiltersStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias Threadline.OperatorSurface.Live.ExportStatusLive
  alias ThreadlinePhoenixWeb.Storybook.Fixtures

  def doc do
    "Exports opened from Timeline with a filter that cannot be read."
  end

  def source_doc do
    """
    Timeline filters can’t be applied

    Fixture: `Fixtures.operations_export_page(:ordinary, from: :timeline_invalid)`.

    Source: `route.exports`, `job.operator-export-status`, and `source-exports-6`.

    Renderer: `ExportStatusLive.page/1`, which the mounted page calls, drawing
    its Timeline filter card; mounted owners `proof-exports-1` and `proof-exports-2`.

    Static screen: it does not read host data, authorize a request, create or
    download a file, or establish persistence.
    """
  end

  def render(assigns) do
    assigns =
      assign(assigns, :page, Fixtures.operations_export_page(:ordinary, from: :timeline_invalid))

    ~H"""
    <.operator_screen current={:exports} exports_enabled policy_enabled evidence_enabled id_prefix="exports-invalid-filters">
      <ExportStatusLive.page {@page} static_preview />
    </.operator_screen>
    """
  end
end
