defmodule ThreadlinePhoenixWeb.Storybook.Components.Data.LoadingStateStory do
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
      header: MarkdownRenderer.markdown_to_html("Loading State component variations"),
      body:
        MarkdownRenderer.markdown_to_html("""
        `Threadline.OperatorSurface.UI.Data.loading_state/1` holds the place of a region until
        its data arrives, and says so to screen readers. This page needs no fixture data.
        """)
    }
  end

  def function, do: &UI.Data.loading_state/1

  def imports do
    [{Wrapper, [threadline_preview: 1]}]
  end

  def template do
    """
    <.threadline_preview theme_mode="storybook" surface="transparent" class="tl-storybook-layout-row">
      <.psb-variation />
    </.threadline_preview>
    """
  end

  def variations do
    [
      %Variation{id: :default_text, description: "Changes still loading"},
      %Variation{
        id: :own_text,
        description: "Cleanup history still loading",
        slots: ["Loading cleanup history…"]
      }
    ]
  end
end
