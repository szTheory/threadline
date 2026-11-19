defmodule ThreadlinePhoenixWeb.Storybook.Screens.Exports.DeniedStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias Threadline.OperatorSurface.UI

  def doc do
    """
    Export history permission state

    Fixture: `ThreadlinePhoenixWeb.Storybook.Fixtures.operations_exports(:denied)`;
    source: `route.exports`, `job.operator-export-status`, and `source-exports-6`.
    Mounted owners: `proof-exports-1` and `proof-exports-2`.

    The production permission renderer displays this static fixture reason. It does
    not establish that a host request was authorized or denied, and does not query
    export jobs or create a file.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :scene, Fixtures.operations_exports(:denied))

    ~H"""
    <.threadline_preview theme="dark">
      <UI.Data.data_state :if={@scene.scene == :denied} reason={:unauthorized} />
    </.threadline_preview>
    """
  end
end
