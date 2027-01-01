defmodule ThreadlinePhoenixWeb.Storybook.Screens.Exports.ReadOnlySupportViewStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias Threadline.OperatorSurface.Live.ExportStatusLive
  alias ThreadlinePhoenixWeb.Storybook.Fixtures

  def doc do
    "Export history in a read-only support view."
  end

  def source_doc do
    """
    Read-only support view

    Fixture: `Fixtures.operations_export_page/2` for a scoped account.

    Source: `route.exports`, `job.operator-export-status`, and `source-exports-6`.

    Renderer: `ExportStatusLive.page/1`, which the mounted page calls, drawing
    `Components.scoped_history_unavailable/1`; mounted owners `proof-exports-1` and `proof-exports-2`.

    Static screen: it does not read host data, authorize a request, create or
    download a file, or establish persistence.
    """
  end

  def render(assigns) do
    assigns =
      assign(
        assigns,
        :page,
        Fixtures.operations_export_page(:empty,
          jobs_state: :scoped_unavailable,
          jobs_error: :scoped_unavailable,
          threadline_scope: %{access: :support_read_only}
        )
      )

    ~H"""
    <.operator_screen current={:exports} exports_enabled policy_enabled evidence_enabled id_prefix="exports-scoped">
      <ExportStatusLive.page {@page} static_preview />
    </.operator_screen>
    """
  end
end
