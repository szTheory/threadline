defmodule ThreadlinePhoenixWeb.Storybook.Components.Display.CardStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias PhoenixStorybook.Rendering.MarkdownRenderer
  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc do
    %Doc{
      header: MarkdownRenderer.markdown_to_html("A surface for related information and actions.")
    }
  end

  def source_doc do
    %Doc{
      header:
        MarkdownRenderer.markdown_to_html("A quiet surface for related information and actions."),
      body:
        MarkdownRenderer.markdown_to_html("""
        Production `UI.Display.card/1` with ordinary audit content. Actions are static examples.
        """)
    }
  end

  def function, do: &UI.Display.card/1

  def imports do
    [{Wrapper, [threadline_preview: 1]}]
  end

  def template do
    """
    <.threadline_preview theme_mode="storybook" surface="transparent" class="tl-storybook-card">
      <.psb-variation />
    </.threadline_preview>
    """
  end

  def variations do
    transaction = Fixtures.acme_4521_transaction()
    reply = transaction.changes |> hd() |> Map.fetch!(:fields) |> hd() |> Map.fetch!(:after_value)

    [
      %Variation{
        id: :title_body,
        description: "Ticket reply",
        slots: [
          "<:title>#{transaction.ticket}</:title>",
          "<p>#{reply}</p>"
        ]
      },
      %Variation{
        id: :with_actions,
        description: "Audit cleanup",
        slots: [
          "<:title>Audit cleanup</:title>",
          "<p>Check whether past cleanups finished before starting another one.</p>",
          "<:actions><Threadline.OperatorSurface.UI.Actions.button variant=\"secondary\">View results</Threadline.OperatorSurface.UI.Actions.button></:actions>"
        ]
      },
      %Variation{
        id: :body_only,
        description: "Ticket reply without a heading",
        slots: ["<p>#{reply}</p>"]
      },
      %Variation{
        id: :with_meta,
        description: "Ticket reply with its author",
        slots: [
          "<:title>#{transaction.ticket}</:title>",
          "<:meta>#{transaction.actor}</:meta>",
          "<p>#{reply}</p>"
        ]
      }
    ]
  end
end
