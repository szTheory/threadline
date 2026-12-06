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
        description: "Retention window",
        slots: [
          "<:title>Retention window</:title>",
          "<p>Review retention window pruning runs, failures, and evidence before triggering another destructive retention pass.</p>",
          "<:actions><Threadline.OperatorSurface.UI.Actions.button variant=\"secondary\">Review evidence</Threadline.OperatorSurface.UI.Actions.button></:actions>"
        ]
      }
    ]
  end
end
