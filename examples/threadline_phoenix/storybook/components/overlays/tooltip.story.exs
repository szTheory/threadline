defmodule ThreadlinePhoenixWeb.Storybook.Components.Overlays.TooltipStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias PhoenixStorybook.Rendering.MarkdownRenderer
  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc do
    %Doc{
      header: MarkdownRenderer.markdown_to_html("Tooltip component variations"),
      body:
        MarkdownRenderer.markdown_to_html("""
        These variations render the production `UI.Overlay.tooltip/1` with a trigger connected to
        a `role=tooltip` node by `aria-describedby`.

        Fixture provenance: a reconnecting-source explanation and the shared `long_string` and
        `non_ascii` samples. The renderer always emits its tooltip node and exposes no open/close
        control; the variations inspect content and association, not a hidden or interactive state.
        """)
    }
  end

  def function, do: &UI.Overlay.tooltip/1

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
    long_text = Fixtures.sample("long_string")
    unicode_text = Fixtures.sample("non_ascii")

    [
      %Variation{
        id: :closed,
        description: "Short help text connected to its trigger.",
        note:
          "The production renderer always emits the tooltip node; this is not a closed-state interaction demo.",
        attributes: %{id: "tooltip-story-single-closed"},
        slots: [
          "<:trigger><button type=\"button\" class=\"tl-button tl-button--secondary\">Why disabled?</button></:trigger>",
          "Refresh is disabled while the source is reconnecting."
        ]
      },
      %Variation{
        id: :open_preview,
        description: "A static tooltip content preview with the same trigger relationship.",
        note:
          "UI.Overlay.tooltip/1 has no open-state API; this variation shows its rendered content and association only.",
        attributes: %{id: "tooltip-story-single-open-preview"},
        slots: [
          "<:trigger><button type=\"button\" class=\"tl-button tl-button--secondary\">Inspect refresh status</button></:trigger>",
          "The source is reconnecting; refresh is unavailable until it returns."
        ]
      },
      %Variation{
        id: :long_content,
        description:
          "Long audit context and non-ASCII content remain associated with the trigger.",
        note:
          "Uses shared stress samples; the static component does not establish mounted focus behavior.",
        attributes: %{id: "tooltip-story-single-long-content"},
        slots: [
          "<:trigger><button type=\"button\" class=\"tl-button tl-button--secondary\">Audit context</button></:trigger>",
          "#{long_text} #{unicode_text}"
        ]
      }
    ]
  end
end
