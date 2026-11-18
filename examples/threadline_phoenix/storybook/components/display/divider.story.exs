defmodule ThreadlinePhoenixWeb.Storybook.Components.Display.DividerStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias PhoenixStorybook.Rendering.MarkdownRenderer
  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc do
    %Doc{
      header: MarkdownRenderer.markdown_to_html("Divider component variations"),
      body:
        MarkdownRenderer.markdown_to_html("""
        These variations render the production `Threadline.OperatorSurface.UI.Display.divider/1`
        element. The labeled example places the separator between two small product-shaped labels.

        The divider is decorative; adjacent content supplies the meaning.
        """)
    }
  end

  def function, do: &UI.Display.divider/1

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
    [
      %Variation{
        id: :default,
        description: "Default horizontal separator.",
        note: "Renders the shared divider without adding labels or host behavior.",
        attributes: %{},
        template: """
        <.threadline_preview theme="dark">
          <.psb-variation />
        </.threadline_preview>
        """
      },
      %Variation{
        id: :labeled_context,
        description: "Horizontal separator between two nearby content labels.",
        note:
          "Adjacent content demonstrates reading order; the line does not add a section heading.",
        attributes: %{},
        template: """
        <.threadline_preview theme="dark">
          <div class="tl-stack tl-stack--tight">
            <span>Current retention policy</span>
            <.psb-variation />
            <span>Next scheduled review</span>
          </div>
        </.threadline_preview>
        """
      }
    ]
  end
end
