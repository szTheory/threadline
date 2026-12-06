defmodule ThreadlinePhoenixWeb.Storybook.Sections.Exports.DeniedStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias Threadline.OperatorSurface.Components.UnsupportedView
  alias Threadline.OperatorSurface.Unsupported

  def doc do
    "The operator lacks permission to view export history."
  end

  def source_doc do
    """
    Export history permission state

    Fixture: `ThreadlinePhoenixWeb.Storybook.Fixtures.operations_exports(:denied)`;
    source: `route.exports`, `job.operator-export-status`, and `source-exports-6`.
    Mounted owners: `proof-exports-1` and `proof-exports-2`.

    This story renders `Unsupported.export_denied_descriptor/0` through the same production
    `UnsupportedView.unsupported_view/1` component as the mounted route. The empty denied fixture
    records that there are no job rows in this scene. This static example does not establish that
    a host request was authorized or denied, query export jobs, or create a file.
    """
  end

  def render(assigns) do
    assigns =
      assigns
      |> assign(:scene, Fixtures.operations_exports(:denied))
      |> assign(:descriptor, Unsupported.export_denied_descriptor())

    ~H"""
    <.threadline_preview theme_mode="storybook" surface="theme" inset>
      <UnsupportedView.unsupported_view
        :if={@scene.scene == :denied}
        descriptor={@descriptor}
        base_path={@scene.base_path}
        static_preview={true}
      />
    </.threadline_preview>
    """
  end
end
