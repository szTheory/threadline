defmodule ThreadlinePhoenixWeb.Storybook.Screens.Exports.ErrorStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias Threadline.OperatorSurface.UI

  def doc do
    """
    Export history error

    Fixture: `ThreadlinePhoenixWeb.Storybook.Fixtures.operations_exports(:error)`;
    source: `route.exports`, `job.operator-export-status`, and `source-exports-6`.
    Mounted owners: `proof-exports-1` and `proof-exports-2`.

    This deterministic scene renders the production error state. It is not a saved
    failed job, and it does not indicate a live retry, query result, or host
    authorization decision. The seeded failed-job record remains with its separate
    mounted proof owner.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :scene, Fixtures.operations_exports(:error))

    ~H"""
    <.threadline_preview theme="dark">
      <UI.Data.error_state :if={@scene.scene == :error}>
        <:title>Export history could not be loaded</:title>
        Your saved jobs are unchanged; try refreshing this page.
      </UI.Data.error_state>
    </.threadline_preview>
    """
  end
end
