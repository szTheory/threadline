defmodule ThreadlinePhoenixWeb.Storybook.Components.Overlays.AccordionStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias PhoenixStorybook.Rendering.MarkdownRenderer
  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc do
    %Doc{
      header: MarkdownRenderer.markdown_to_html("Accordion component variations"),
      body:
        MarkdownRenderer.markdown_to_html("""
        These variations render the production `UI.Overlay.accordion/1` with its button, region,
        `aria-controls`, and `aria-expanded` relationship.

        Fixture provenance: Audit Action context and the shared `long_string` sample. The local
        preview shows the component's disclosure behavior; it does not establish persisted host
        state or mounted navigation.
        """)
    }
  end

  def function, do: &UI.Overlay.accordion/1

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
    long_title = Fixtures.sample("long_string")

    [
      %Variation{
        id: :collapsed,
        description:
          "Audit Action details start collapsed with their region connected to the trigger.",
        note:
          "Click the production button to inspect the local disclosure; no host state is persisted.",
        attributes: %{id: "accordion-story-single-collapsed", title: "Show Audit Action details"},
        slots: ["Actor, intent, and correlation details are grouped with the Audit Action."]
      },
      %Variation{
        id: :expanded,
        description: "The same Audit Action detail region can be opened from its trigger.",
        note: "The rendered `aria-expanded` state follows the production local toggle only.",
        attributes: %{id: "accordion-story-single-expanded", title: "Show Audit Action details"},
        slots: [
          "Actor: support.operator@example.invalid. Intent: ticket.reopened. Correlation: ticket:4521."
        ]
      },
      %Variation{
        id: :long_title,
        description:
          "A long audit context title wraps while the disclosure trigger remains available.",
        note:
          "Uses the shared long_string fixture as the trigger title; the detail content remains static.",
        attributes: %{id: "accordion-story-single-long-title", title: long_title},
        slots: ["The complete long Audit Action context remains available inside this region."]
      }
    ]
  end
end
