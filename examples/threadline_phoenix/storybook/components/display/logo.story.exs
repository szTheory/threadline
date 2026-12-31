defmodule ThreadlinePhoenixWeb.Storybook.Components.Display.LogoStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias PhoenixStorybook.Rendering.MarkdownRenderer
  alias Threadline.OperatorSurface.Components.Logo
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc do
    nil
  end

  def source_doc do
    %Doc{
      header: MarkdownRenderer.markdown_to_html("Logo component variations"),
      body:
        MarkdownRenderer.markdown_to_html("""
        `Threadline.OperatorSurface.Components.Logo.compact/1` draws the light and the dark
        lockup from `brand/assets`, and the theme shows one of them. Use the Storybook theme
        switch to see both. The lockups are hidden from assistive technology, so the link
        around them names the product. This page needs no fixture data.
        """)
    }
  end

  def function, do: &Logo.compact/1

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
    [%Variation{id: :lockup, description: "Threadline lockup", attributes: %{}}]
  end
end
