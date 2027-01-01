defmodule ThreadlinePhoenixWeb.Storybook.Screens.Exports.CouldNotQueueStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias Threadline.OperatorSurface.Live.ExportStatusLive
  alias ThreadlinePhoenixWeb.Storybook.Fixtures

  def doc do
    "The export queue refused a Timeline export, which is now listed as failed."
  end

  def source_doc do
    """
    Export couldn’t be queued

    Fixture: `Fixtures.operations_exports_with_refused_queue/0`, with the message the
    queue event puts, after the next refresh.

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
        Fixtures.operations_export_page(Fixtures.operations_exports_with_refused_queue(),
          from: :timeline,
          flash: %{
            "error" =>
              "Export could not be queued. Check the export status, then try again from Timeline."
          }
        )
      )

    ~H"""
    <.operator_screen current={:exports} exports_enabled policy_enabled evidence_enabled id_prefix="exports-refused">
      <ExportStatusLive.page {@page} static_preview />
    </.operator_screen>
    """
  end
end
