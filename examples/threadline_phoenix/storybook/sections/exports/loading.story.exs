defmodule ThreadlinePhoenixWeb.Storybook.Sections.Exports.LoadingStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias Threadline.OperatorSurface.Live.ExportStatusLive.Components

  def doc do
    "The export history is loading."
  end

  def source_doc do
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
    <.threadline_preview theme_mode="storybook" inset>
      <Components.history_loading :if={@scene.scene == :loading} />
    </.threadline_preview>
    """
  end
end
