defmodule ThreadlinePhoenixWeb.Storybook.Components.Page.DetailHeaderStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias PhoenixStorybook.Rendering.MarkdownRenderer
  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc do
    %Doc{
      header: MarkdownRenderer.markdown_to_html("Detail Header component variations"),
      body:
        MarkdownRenderer.markdown_to_html("""
        These variations render `Threadline.OperatorSurface.UI.Page.detail_header/1` with its
        production title, metadata, and actions slots.

        Fixture provenance: `ThreadlinePhoenixWeb.Storybook.Fixtures.sample("long_id")`. The
        action and reference-copy controls are static previews; they do not navigate or deliver
        clipboard content from a mounted record.
        """)
    }
  end

  def function, do: &UI.Page.detail_header/1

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
    long_reference = Fixtures.sample("long_id")

    [
      %Variation{
        id: :ordinary,
        description: "Detail Header with its required title and no optional slots.",
        note:
          "The production detail heading is an h2 so the surrounding page can retain its single h1.",
        attributes: %{title: "Audit Transaction #4521"}
      },
      %Variation{
        id: :metadata,
        description: "Detail Header with actor and Audit Action metadata rows.",
        note: "Metadata values are fixed examples and do not describe a live host record.",
        attributes: %{title: "Audit Transaction #4521"},
        slots: [
          "<:metadata key=\"Actor\">support.operator@example.invalid</:metadata>",
          "<:metadata key=\"Audit Action\">ticket.reopened</:metadata>"
        ]
      },
      %Variation{
        id: :with_actions,
        description: "Detail Header with an unbound production review action.",
        note:
          "The action uses the production Button component and remains inert in the static preview.",
        attributes: %{title: "Audit Transaction #4521"},
        slots: [
          "<:actions><Threadline.OperatorSurface.UI.Actions.button id=\"detail-header-story-with-actions-compare\" type=\"button\" variant=\"secondary\">Compare changes</Threadline.OperatorSurface.UI.Actions.button></:actions>"
        ]
      },
      %Variation{
        id: :long_reference,
        description: "Detail Header metadata with the complete long Audit Transaction reference.",
        note:
          "The reference keeps its full value available; its copy control does not establish mounted clipboard delivery.",
        attributes: %{title: "Audit Transaction #4521"},
        slots: [
          "<:metadata key=\"Audit Transaction\"><Threadline.OperatorSurface.UI.Display.ref value=\"#{long_reference}\" kind=\"correlation\" copy_label=\"Copy Audit Transaction reference\" /></:metadata>"
        ]
      }
    ]
  end
end
