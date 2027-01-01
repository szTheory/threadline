defmodule ThreadlinePhoenixWeb.Storybook.Screens.Exports.SignedInUserUnknownStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias Threadline.OperatorSurface.Live.ExportStatusLive
  alias ThreadlinePhoenixWeb.Storybook.Fixtures

  def doc do
    "Export history when the app does not say who is signed in."
  end

  def source_doc do
    """
    Signed-in user unknown

    Fixture: `Fixtures.operations_export_page/2` over the failed read, with no actor.

    Source: `route.exports`, `job.operator-export-status`, and `source-exports-6`.

    Renderer: `ExportStatusLive.page/1`, which the mounted page calls, drawing
    `ExportStatusLive.Components.history_error/1`; mounted owners `proof-exports-1` and `proof-exports-2`.

    Static screen: it does not read host data, authorize a request, create or
    download a file, or establish persistence.
    """
  end

  def render(assigns) do
    assigns =
      assign(
        assigns,
        :page,
        Fixtures.operations_export_page(:error,
          jobs_error: :actor_unavailable,
          threadline_actor_ref: nil
        )
      )

    ~H"""
    <.operator_screen current={:exports} exports_enabled policy_enabled evidence_enabled id_prefix="exports-no-actor">
      <ExportStatusLive.page {@page} static_preview />
    </.operator_screen>
    """
  end
end
