defmodule ThreadlinePhoenixWeb.Storybook.Components.Data.ErrorStateStory do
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
      header: MarkdownRenderer.markdown_to_html("Error State component variations"),
      body:
        MarkdownRenderer.markdown_to_html("""
        `Threadline.OperatorSurface.UI.Data.error_state/1` announces itself and moves focus to
        its heading, so the page ends focused on the last one shown. The words are the ones the
        mounted screens use. This page needs no fixture data.
        """)
    }
  end

  def function, do: &UI.Data.error_state/1

  def aliases, do: [Threadline.OperatorSurface.UI]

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
      %Variation{
        id: :default_title,
        description: "Audit data that did not load",
        slots: ["Retry. If it fails again, check your application's logs."]
      },
      %Variation{
        id: :with_actions,
        description: "A transaction that can be tried again",
        slots: [
          "<:title>Transaction details unavailable</:title>",
          "The transaction could not be loaded. Retry or return to Timeline.",
          "<:actions><UI.Actions.button>Retry</UI.Actions.button>" <>
            "<UI.Actions.button>Open timeline</UI.Actions.button></:actions>"
        ]
      }
    ]
  end
end
