defmodule ThreadlinePhoenixWeb.Storybook.Components.Overlays.AccordionStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc, do: nil

  def function, do: &UI.Overlay.accordion/1

  def aliases, do: [Threadline.OperatorSurface.UI]

  def imports do
    [{Wrapper, [threadline_preview: 1]}]
  end

  def template do
    """
    <.threadline_preview theme_mode="storybook" class="tl-storybook-accordion">
      <.psb-variation />
    </.threadline_preview>
    """
  end

  def variations do
    long_title = Fixtures.sample("long_string")

    [
      %Variation{
        id: :multiple_sections,
        description: "Audit event details",
        attributes: %{id: "accordion-story-stack-action", title: "Action"},
        slots: ["Maya Chen reopened ticket #4521 in ReplyDock."],
        template: """
        <.threadline_preview theme_mode="storybook" class="tl-storybook-accordion">
          <div id="accordion-story-stack" role="group" aria-label="Audit event details">
            <.psb-variation />
            <UI.Overlay.accordion id="accordion-story-stack-request" title="Request">
              POST /tickets/4521/reopen
            </UI.Overlay.accordion>
            <UI.Overlay.accordion id="accordion-story-stack-changes" title="Changes">
              Ticket status changed from closed to open.
            </UI.Overlay.accordion>
          </div>
        </.threadline_preview>
        """
      },
      %Variation{
        id: :collapsed,
        description: "Action details",
        attributes: %{id: "accordion-story-single-collapsed", title: "Action details"},
        slots: ["Actor, intent, and correlation details are grouped with the Audit Action."]
      },
      %Variation{
        id: :expanded,
        description: "Request details",
        attributes: %{id: "accordion-story-single-expanded", title: "Request details"},
        slots: [
          "Maya Chen reopened ticket #4521 in ReplyDock."
        ]
      },
      %Variation{
        id: :long_title,
        description: "Long heading",
        attributes: %{id: "accordion-story-single-long-title", title: long_title},
        slots: ["The complete long Audit Action context remains available inside this region."]
      }
    ]
  end
end
