defmodule ThreadlinePhoenixWeb.Storybook.Screens.Exports.FromTimelineStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias Threadline.OperatorSurface.Live.ExportStatusLive
  alias ThreadlinePhoenixWeb.Storybook.Fixtures

  def doc do
    "Exports opened with the filters carried from Timeline, ready to queue."
  end

  def source_doc do
    """
    Opened from Timeline

    Fixture: `Fixtures.operations_export_page(:ordinary, from: :timeline)`.

    Source: `route.exports`, `job.operator-export-status`, and `source-exports-6`.

    Renderer: `ExportStatusLive.page/1`, which the mounted page calls, drawing
    its Timeline filter card; mounted owners `proof-exports-1` and `proof-exports-2`.

    Static screen: it does not read host data, authorize a request, create or
    download a file, or establish persistence.
    """
  end

  def render(assigns) do
    assigns =
      assign(assigns, :page, Fixtures.operations_export_page(:ordinary, from: :timeline))

    ~H"""
    <.operator_screen current={:exports} exports_enabled policy_enabled evidence_enabled id_prefix="exports-from-timeline">
      <ExportStatusLive.page {@page} static_preview />
    </.operator_screen>
    """
  end
end
