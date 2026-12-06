defmodule ThreadlinePhoenixWeb.Storybook.Components.Display.DividerStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias PhoenixStorybook.Rendering.MarkdownRenderer
  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc do
    nil
  end

  def source_doc do
    %Doc{
      header: MarkdownRenderer.markdown_to_html("Divider component variations"),
      body:
        MarkdownRenderer.markdown_to_html("""
        These variations render the production `Threadline.OperatorSurface.UI.Display.divider/1`
        element. The contextual example uses labels from the Retention window screen.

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
    <.threadline_preview theme_mode="storybook" surface="transparent">
      <div style="inline-size: min(22rem, calc(100vw - 4rem)); max-inline-size: 100%;">
        <.psb-variation />
      </div>
    </.threadline_preview>
    """
  end

  def variations do
    [
      %Variation{
        id: :default,
        description: "Horizontal divider",
        attributes: %{}
      },
      %Variation{
        id: :labeled_context,
        description: "Between retention sections",
        attributes: %{},
        template: """
        <.threadline_preview theme_mode="storybook" surface="transparent">
          <div class="tl-stack" style="inline-size: min(22rem, calc(100vw - 4rem)); max-inline-size: 100%;">
            <span>Retention window</span>
            <.psb-variation />
            <span>Retention preview</span>
          </div>
        </.threadline_preview>
        """
      }
    ]
  end
end
