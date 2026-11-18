defmodule ThreadlinePhoenixWeb.Storybook.Components.Display.CardStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias PhoenixStorybook.Rendering.MarkdownRenderer
  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc do
    %Doc{
      header: MarkdownRenderer.markdown_to_html("Card component variations"),
      body:
        MarkdownRenderer.markdown_to_html("""
        These variations render the production `Threadline.OperatorSurface.UI.Display.card/1` with
        its actual title, meta, body, and actions slots.

        The examples use fixed labels for an audit transaction, a retention review, and Coverage.
        The nested button is a static production component preview and does not trigger host behavior.
        """)
    }
  end

  def function, do: &UI.Display.card/1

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
        id: :title_body,
        description: "Card with a title and concise audit-change body.",
        note: "The title and body use the component's named slots with ordinary product content.",
        slots: [
          "<:title>Audit Transaction #4521</:title>",
          "<p>ticket.reopened changed the reply status.</p>"
        ]
      },
      %Variation{
        id: :with_actions,
        description: "Card with metadata and a secondary review action.",
        note:
          "The action uses the production Button component and remains unbound in this static preview.",
        slots: [
          "<:title>Retention review</:title>",
          "<:meta>Updated 2 hours ago</:meta>",
          "<p>Two Audit Transactions are ready for review.</p>",
          "<:actions><Threadline.OperatorSurface.UI.Actions.button variant=\"secondary\">Review retention</Threadline.OperatorSurface.UI.Actions.button></:actions>"
        ]
      },
      %Variation{
        id: :warning,
        description: "Warning card that calls out a coverage gap.",
        note:
          "The production warning treatment supplements this explicit message; no database is read.",
        attributes: %{variant: "warning"},
        slots: [
          "<:title>Coverage needs review</:title>",
          "<p>One expected table is excluded from readiness.</p>"
        ]
      }
    ]
  end
end
