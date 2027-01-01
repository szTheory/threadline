defmodule ThreadlinePhoenixWeb.Storybook.Screens.Exports.ExportUnavailableStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias Threadline.OperatorSurface.Live.ExportStatusLive
  alias ThreadlinePhoenixWeb.Storybook.Fixtures

  def doc do
    "An export link that matches none of this account’s exports."
  end

  def source_doc do
    """
    Export unavailable

    Fixture: `Fixtures.operations_export_page/2` with a chosen export and no matching job.

    Source: `route.exports`, `job.operator-export-status`, and `source-exports-6`.

    Renderer: `ExportStatusLive.page/1`, which the mounted page calls, drawing
    `ExportStatusLive.Components.job_unavailable/1`; mounted owners `proof-exports-1` and `proof-exports-2`.

    Static screen: it does not read host data, authorize a request, create or
    download a file, or establish persistence.
    """
  end

  def render(assigns) do
    assigns =
      assign(
        assigns,
        :page,
        Fixtures.operations_export_page(:ordinary,
          selected_job_id: "00000000-0000-0000-0000-000000000000",
          jobs: []
        )
      )

    ~H"""
    <.operator_screen current={:exports} exports_enabled policy_enabled evidence_enabled id_prefix="exports-unavailable">
      <ExportStatusLive.page {@page} static_preview />
    </.operator_screen>
    """
  end
end
