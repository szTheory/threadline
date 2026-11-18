defmodule ThreadlinePhoenixWeb.Storybook.Components.Display.StackStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias PhoenixStorybook.Rendering.MarkdownRenderer
  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc do
    %Doc{
      header: MarkdownRenderer.markdown_to_html("Stack component variations"),
      body:
        MarkdownRenderer.markdown_to_html("""
        These examples render the production `Threadline.OperatorSurface.UI.Display.stack/1` with
        its supported `stack`, `section`, `inline`, and `tight` spacing values.

        Each variation shows the same small pair of product labels so the spacing rhythm is easy
        to compare.

        The component story compares static spacing; it does not model page routing or host data.
        """)
    }
  end

  def function, do: &UI.Display.stack/1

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
    Enum.map([:stack, :section, :inline, :tight], fn gap ->
      %Variation{
        id: gap,
        description: "Stack items with the #{gap} spacing rhythm.",
        note: "The labels stay constant so this preview isolates the production gap value.",
        attributes: %{gap: Atom.to_string(gap)},
        slots: ["<span>Audit Transaction</span>", "<span>ticket.reopened</span>"]
      }
    end)
  end
end
