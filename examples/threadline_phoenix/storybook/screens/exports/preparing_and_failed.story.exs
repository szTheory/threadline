defmodule ThreadlinePhoenixWeb.Storybook.Screens.Exports.PreparingAndFailedStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias Threadline.OperatorSurface.UI
  alias Threadline.OperatorSurface.Live.ExportStatusLive.Components
  alias ThreadlinePhoenixWeb.Storybook.Fixtures

  def doc do
    "A queue with completed, preparing and failed exports."
  end

  def source_doc do
    """
    Preparing and failed exports

    Fixture: `Fixtures.operations_exports(:many)`.

    Source: `route.exports`, `job.operator-export-status`, and `source-exports-6`.

    Renderer: `ExportStatusLive.Components.job_history/1`; mounted owners `proof-exports-1` and `proof-exports-2`.

    Static screen: it does not read host data, authorize a request, create or
    download a file, or establish persistence.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :scene, Fixtures.operations_exports(:many))

    ~H"""
    <.operator_screen current={:exports} exports_enabled policy_enabled evidence_enabled id_prefix="exports-preparing">
      <UI.Page.page_header title="Exports">
        <:lede>Download the files you requested from Timeline.</:lede>
      </UI.Page.page_header>
      <Components.job_history id="exports-preparing-jobs" job_groups={@scene.job_groups} base_path={@scene.base_path} static_preview />
    </.operator_screen>
    """
  end
end
