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
        Links show support people where they can go. Use a short destination label and put any
        identifier in a separate reference when they need to inspect or copy it.

        This preview opens the Retention screen with a failed run in Storybook. The quieter
        link leads back to a Timeline preview.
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
        description: "Open cleanup history",
        attributes: %{href: "/dev/storybook/screens/retention/many"},
        slots: ["See recent cleanups"]
      },
      %Variation{
        id: :back_to_timeline,
        description: "Return to Timeline",
        attributes: %{variant: "back", href: "/dev/storybook/screens/timeline/busy_shift"},
        slots: ["Back to Timeline"]
      }
    ]
  end
end
