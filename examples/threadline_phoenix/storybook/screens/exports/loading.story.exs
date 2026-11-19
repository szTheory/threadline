defmodule ThreadlinePhoenixWeb.Storybook.Screens.Exports.LoadingStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias Threadline.OperatorSurface.UI

  def doc do
    """
    Loading Export history

    Fixture: `ThreadlinePhoenixWeb.Storybook.Fixtures.operations_exports(:loading)`;
    source: `route.exports`, `job.operator-export-status`, and `source-exports-6`.
    Mounted owners: `proof-exports-1` and `proof-exports-2`.

    The production loading renderer shows the fixture's named state. This static
    example does not issue a live query, measure refresh, or establish permissions
    or persistence.
    """
  end

  def render(assigns) do
    assigns = assign(assigns, :scene, Fixtures.operations_exports(:loading))

    ~H"""
    <.threadline_preview theme="dark">
      <UI.Data.data_state :if={@scene.scene == :loading} reason={:loading} />
    </.threadline_preview>
    """
  end
end
