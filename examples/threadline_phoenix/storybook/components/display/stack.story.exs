defmodule ThreadlinePhoenixWeb.Storybook.Components.Display.StackStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias PhoenixStorybook.Rendering.MarkdownRenderer
  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc do
    nil
  end

  def source_doc do
    %Doc{
      header: MarkdownRenderer.markdown_to_html("Stack component variations"),
      body:
        MarkdownRenderer.markdown_to_html("""
        These examples render the production `Threadline.OperatorSurface.UI.Display.stack/1` with
        its supported `stack`, `section`, `inline`, and `tight` spacing values.

        The gap changes with the relationship between items, from a label and its value to separate sections.
        """)
    }
  end

  def function, do: &UI.Display.stack/1

  def imports do
    [{Wrapper, [threadline_preview: 1]}]
  end

  def template do
    """
    <.threadline_preview theme_mode="storybook" surface="transparent" class="tl-storybook-stack">
      <.psb-variation />
    </.threadline_preview>
    """
  end

  def variations do
    transaction = Fixtures.acme_4521_transaction()

    [
      %Variation{
        id: :stack,
        description: "Retention preview and action",
        attributes: %{gap: "stack"},
        slots: [
          "<strong>Retention preview</strong>",
          "<div><Threadline.OperatorSurface.UI.Actions.button variant=\"secondary\">Preview retention</Threadline.OperatorSurface.UI.Actions.button></div>"
        ]
      },
      %Variation{
        id: :section,
        description: "Related retention sections",
        attributes: %{gap: "section"},
        slots: [
          "<section><strong>Retention preview</strong><p>All eligible history in the worker's configured Threadline audit store is included.</p></section>",
          "<section><strong>No retention runs</strong><p>A run will appear here after a confirmed prune or scheduled retention operation.</p></section>"
        ]
      },
      %Variation{
        id: :inline,
        description: "Two Timeline filters",
        attributes: %{gap: "inline"},
        slots: [
          "<Threadline.OperatorSurface.UI.Form.field id=\"stack-correlation\" type=\"text\" name=\"filter[correlation_id]\" label=\"Correlation ID\" value=\"#{transaction.correlation}\" />",
          "<Threadline.OperatorSurface.UI.Form.field id=\"stack-table\" type=\"text\" name=\"filter[table]\" label=\"Table\" value=\"tickets\" />"
        ]
      },
      %Variation{
        id: :tight,
        description: "Correlation ID and value",
        attributes: %{gap: "tight"},
        slots: [
          "<span class=\"tl-card__meta\">Correlation ID</span>",
          "<code>#{transaction.correlation}</code>"
        ]
      }
    ]
  end
end
