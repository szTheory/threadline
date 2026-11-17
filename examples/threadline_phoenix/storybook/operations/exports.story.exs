defmodule ThreadlinePhoenixWeb.Storybook.Operations.ExportsStory do
  use PhoenixStorybook.Story, :page
  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias Threadline.OperatorSurface.Live.ExportStatusLive
  alias Threadline.OperatorSurface.UI

  def doc do
    """
    Export status scenes

    This page composes the shared Export status renderer for the existing static scene
    IDs: #{Enum.map_join(Fixtures.operation_cases(), ", ", &to_string/1)}. The owner is
    `route.exports` / `job.operator-export-status`, with `source-exports-6`,
    `proof-exports-1`, and `proof-exports-2`. Ordinary identity is
    `scenario.acme-4521-investigation`; failed delivery is
    `scenario.state-export-failed` / `fixture.state-export-failed.1`.

    Static examples do not establish permissions, query results, file availability,
    downloads, persistence or reconnect safety. Example navigation uses the host's
    `/audit` routes and requires its real authorization and files. Rendering creates
    no file or job. The ordinary completed projection has no expiry value; this is
    illustrative metadata, not the persisted seed-run TTL. The error panel is a
    static projection and does not indicate a live retry.
    """
  end

  def render(assigns) do
    assigns =
      assign(
        assigns,
        :scenes,
        Enum.map(Fixtures.operation_cases(), &Fixtures.operations_exports/1)
      )

    ~H"""
    <.threadline_preview theme="dark">
      <UI.Display.stack gap="section">
          <div :for={scene <- @scenes}>
            <UI.Data.data_state :if={scene.scene == :loading} reason={:loading} />
            <UI.Data.empty_state :if={scene.scene in [:empty, :zero]}><:title>No export jobs</:title>Start an export from Timeline to see its status here.</UI.Data.empty_state>
            <UI.Data.error_state :if={scene.scene == :error}><:title>Export history could not be loaded</:title>Your saved jobs are unchanged; try refreshing this page.</UI.Data.error_state>
            <UI.Data.data_state :if={scene.scene == :denied} reason={:unauthorized} />
            <ExportStatusLive.Components.job_history id={"operation-exports-#{scene.scene}"} :if={scene.job_groups != []} jobs_count={scene.jobs_count} default_limit={scene.default_limit} job_groups={scene.job_groups} base_path={scene.base_path} />
          </div>
        </UI.Display.stack>
    </.threadline_preview>
    """
  end
end
