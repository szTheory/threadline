defmodule ThreadlinePhoenixWeb.Storybook.Components.Overlays.TooltipStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc, do: nil

  def function, do: &UI.Overlay.tooltip/1

  def imports do
    [{Wrapper, [threadline_preview: 1]}]
  end

  def template do
    """
    <.threadline_preview theme_mode="storybook" class="tl-storybook-anchored">
      <.psb-variation />
    </.threadline_preview>
    """
  end

  def variations do
    long_text = Fixtures.sample("long_string")
    unicode_text = Fixtures.sample("non_ascii")

    [
      %Variation{
        id: :closed,
        description: "Why refresh is unavailable",
        attributes: %{id: "tooltip-story-single-closed"},
        slots: [
          "<:trigger :let={description_id}><button aria-describedby={description_id} type=\"button\" class=\"tl-button tl-button--secondary\">Refresh status</button></:trigger>",
          "Refresh is paused while the connection recovers."
        ]
      },
      %Variation{
        id: :open_preview,
        description: "How to reopen the search",
        attributes: %{id: "tooltip-story-single-open-preview"},
        slots: [
          "<:trigger :let={description_id}><button aria-describedby={description_id} type=\"button\" class=\"tl-button tl-button--secondary\">Reopen source search</button></:trigger>",
          "Open Timeline with the filters used for this export."
        ]
      },
      %Variation{
        id: :long_content,
        description: "Long text",
        attributes: %{id: "tooltip-story-single-long-content"},
        slots: [
          "<:trigger :let={description_id}><button aria-describedby={description_id} type=\"button\" class=\"tl-button tl-button--secondary\">Audit context</button></:trigger>",
          "#{long_text} #{unicode_text}"
        ]
      }
    ]
  end
end
