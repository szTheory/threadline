defmodule ThreadlinePhoenixWeb.Storybook.Screens.Exports.OrdinaryStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias Threadline.OperatorSurface.Live.ExportStatusLive

  def doc do
    "A completed Timeline export is ready to download."
  end

  def source_doc do
    """
    Ordinary Export history

    Fixture: `ThreadlinePhoenixWeb.Storybook.Fixtures.operations_exports(:ordinary)`;
    provenance: `scenario.acme-4521-investigation`. Source: `route.exports`,
    `job.operator-export-status`, and `source-exports-6`. Mounted owners:
    `proof-exports-1` and `proof-exports-2`.

    This is a deterministic completed-job projection rendered by the shared
    production history component. Its file path is fixture data; rendering creates
    no export job or file and does not establish permissions, database results,
    downloads, persistence, expiry, or reconnect behavior.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :scene, Fixtures.operations_exports(:ordinary))

    ~H"""
    <.operator_screen current={:exports} exports_enabled policy_enabled evidence_enabled id_prefix="exports-screen">
      <UI.Page.page_header title="Exports">
        <:lede>Download completed Timeline packets, or reopen their source searches.</:lede>
      </UI.Page.page_header>
      <ExportStatusLive.Components.job_history
        id="operation-exports-ordinary"
        job_groups={@scene.job_groups}
        base_path={@scene.base_path}
        static_preview
      />
    </.operator_screen>
    """
  end
end
