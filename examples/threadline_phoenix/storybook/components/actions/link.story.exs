defmodule ThreadlinePhoenixWeb.Storybook.Components.Actions.LinkStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias PhoenixStorybook.Rendering.MarkdownRenderer
  alias ThreadlinePhoenixWeb.Storybook.Components.LinkAdapter
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc do
    nil
  end

  def source_doc do
    %Doc{
      header: MarkdownRenderer.markdown_to_html("Link component variations"),
      body:
        MarkdownRenderer.markdown_to_html("""
        Links tell operators what they can open. Use a short destination label and put any
        identifier in a separate reference when the operator needs to inspect or copy it.

        This preview opens the Retention screen with a failed run in Storybook.
        """)
    }
  end

  def function, do: &LinkAdapter.threadline_link/1

  def imports do
    [{Wrapper, [threadline_preview: 1]}]
  end

  def template do
    """
    <.threadline_preview theme_mode="storybook" surface="transparent">
      <.psb-variation />
    </.threadline_preview>
    """
  end

  def variations do
    [
      %Variation{
        id: :retention_runs,
        description: "Open retention run history",
        attributes: %{href: "/dev/storybook/screens/retention/many"},
        slots: ["Review retention runs"]
      }
    ]
  end
end
