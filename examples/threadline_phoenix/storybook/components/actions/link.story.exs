defmodule ThreadlinePhoenixWeb.Storybook.Components.Actions.LinkStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias PhoenixStorybook.Rendering.MarkdownRenderer
  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc do
    %Doc{
      header: MarkdownRenderer.markdown_to_html("Link component variations"),
      body:
        MarkdownRenderer.markdown_to_html("""
        These link variations render `Threadline.OperatorSurface.UI.Actions.link/1` with
        local fragment destinations and deterministic fixture text from
        `ThreadlinePhoenixWeb.Storybook.Fixtures`.

        The fragments keep this static preview local. Mounted navigation and authorization
        remain owned by the host application.

        PhoenixStorybook 1.2.0 imports Phoenix.Component.link/1 while rendering component
        stories, so this story uses a one-line adapter that delegates directly to the production
        UI.Actions.link/1 function to avoid the import-name collision.
        """)
    }
  end

  def function, do: &__MODULE__.link_for_story/1

  def link_for_story(assigns), do: UI.Actions.link(assigns)

  def imports do
    [{Wrapper, [threadline_preview: 1]}]
  end

  def template do
    """
    <.threadline_preview theme="dark">
      <.psb-variation />
    </.threadline_preview>
    """
  end

  def variations do
    link = Fixtures.component_assigns("primitives").link
    long_id = Fixtures.sample("long_id")

    [
      %Variation{
        id: :deep,
        description: "Deep link to a transaction detail destination.",
        note:
          "Uses the production deep-link styling and a local fragment. Mounted route resolution is not represented here.",
        attributes: %{href: "#transaction-detail", variant: "deep"},
        slots: ["Open audit transaction"]
      },
      %Variation{
        id: :back,
        description: "Back link to the timeline context.",
        note:
          "Uses the production back-link styling and a local fragment. No host navigation occurs in this static story.",
        attributes: %{href: "#timeline", variant: "back"},
        slots: [link.label]
      },
      %Variation{
        id: :long_reference,
        description: "Long audit reference link text remains readable.",
        note:
          "The visible reference uses the long_id fixture. Its destination is local and does not prove mounted route behavior.",
        attributes: %{href: "#audit-change", variant: "deep"},
        slots: ["Open Audit Change #{long_id}"]
      }
    ]
  end
end
