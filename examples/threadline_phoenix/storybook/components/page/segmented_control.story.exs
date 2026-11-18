defmodule ThreadlinePhoenixWeb.Storybook.Components.Page.SegmentedControlStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias PhoenixStorybook.Rendering.MarkdownRenderer
  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc do
    %Doc{
      header: MarkdownRenderer.markdown_to_html("Segmented Control component variations"),
      body:
        MarkdownRenderer.markdown_to_html("""
        These variations show the production Segmented Control with its current theme choices.

        The default labels are Dark, Light, and System. The alternate and longer labels are authored
        static examples. `aria-pressed` exposes the rendered selection; the controls have no click
        handler and do not change application settings.
        """)
    }
  end

  def function, do: &UI.Page.segmented_control/1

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
        id: :default,
        description: "Theme choices with Dark selected.",
        note:
          "The original Dark, Light, and System labels remain connected to aria-pressed states.",
        attributes: %{"aria-label": "Theme support"},
        slots: [
          "<:segment active>Dark</:segment>",
          "<:segment>Light</:segment>",
          "<:segment>System</:segment>"
        ]
      },
      %Variation{
        id: :alternate_selected,
        description: "Theme choices with Light selected.",
        note: "The selected segment remains a static preview with no phx-click handler.",
        attributes: %{"aria-label": "Theme support"},
        slots: [
          "<:segment>Dark</:segment>",
          "<:segment active>Light</:segment>",
          "<:segment>System</:segment>"
        ]
      },
      %Variation{
        id: :long_labels,
        description: "Longer theme labels with the system setting selected.",
        note: "The full authored labels should wrap within the component at narrow widths.",
        attributes: %{"aria-label": "Theme support"},
        slots: [
          "<:segment>Use a dark theme</:segment>",
          "<:segment>Use a light theme</:segment>",
          "<:segment active>Follow the system setting</:segment>"
        ]
      }
    ]
  end
end
