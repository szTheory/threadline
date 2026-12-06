defmodule ThreadlinePhoenixWeb.Storybook.Components.Page.SegmentedControlStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias Phoenix.LiveView.JS
  alias PhoenixStorybook.Rendering.MarkdownRenderer
  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc do
    nil
  end

  def source_doc do
    %Doc{
      header: MarkdownRenderer.markdown_to_html("Segmented Control component variations"),
      body:
        MarkdownRenderer.markdown_to_html("""
        These variations use the Actor activity window choices: 1h, 24h, 7d, and 30d.
        Each preview keeps its own selection. Clicking a segment updates the local pressed state;
        it does not filter transactions or call a mounted route.
        """)
    }
  end

  def function, do: &UI.Page.segmented_control/1

  def imports do
    [{Wrapper, [threadline_preview: 1]}, {__MODULE__, [select_segment: 1]}]
  end

  def template do
    """
    <.threadline_preview theme_mode="storybook" surface="transparent">
      <.psb-variation />
    </.threadline_preview>
    """
  end

  def variations do
    [
      %Variation{
        id: :default,
        description: "Actor activity window with 24 hours selected.",
        attributes: %{"aria-label": "Actor activity window"},
        slots: [
          segment("1h", "1"),
          segment("24h", "24", true),
          segment("7d", "168"),
          segment("30d", "720")
        ]
      },
      %Variation{
        id: :alternate_selected,
        description: "Actor activity window with seven days selected.",
        attributes: %{"aria-label": "Actor activity window"},
        slots: [
          segment("1h", "1"),
          segment("24h", "24"),
          segment("7d", "168", true),
          segment("30d", "720")
        ]
      },
      %Variation{
        id: :long_labels,
        description: "Expanded time labels keep each activity window clear when space is tight.",
        attributes: %{"aria-label": "Actor activity window"},
        slots: [
          segment("Past 1 hour", "1"),
          segment("Past 24 hours", "24", true),
          segment("Past 7 days", "168"),
          segment("Past 30 days", "720")
        ]
      }
    ]
  end

  def select_segment(id) do
    segments = "##{id} .tl-segment"

    JS.set_attribute({"aria-pressed", "false"}, to: segments)
    |> JS.remove_class("tl-segment--active", to: segments)
    |> JS.set_attribute({"aria-pressed", "true"})
    |> JS.add_class("tl-segment--active")
  end

  defp segment(label, hours, selected? \\ false) do
    active = if selected?, do: " active", else: ""

    ~s|<:segment#{active} phx-click={select_segment(@psb_variation_attrs[0][:id])} phx-value-hours="#{hours}">#{label}</:segment>|
  end
end
