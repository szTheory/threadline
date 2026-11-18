defmodule ThreadlinePhoenixWeb.Storybook.Components.Overlays.DropdownStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias PhoenixStorybook.Rendering.MarkdownRenderer
  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc do
    %Doc{
      header: MarkdownRenderer.markdown_to_html("Dropdown component variations"),
      body:
        MarkdownRenderer.markdown_to_html("""
        These variations render the production `UI.Overlay.dropdown/1` with its menu and trigger
        relationship. The menu starts closed and opens through the production trigger.

        CSV and NDJSON entries are disabled samples without destinations. The mounted Timeline
        owns real exports. Fixture provenance includes the shared `long_string` sample; no export
        is started by this story.
        """)
    }
  end

  def function, do: &UI.Overlay.dropdown/1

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

    [
      %Variation{
        id: :closed,
        description: "Export menu starts closed with disabled CSV and NDJSON entries.",
        note:
          "Click the production trigger to inspect disabled sample items; the mounted Timeline owns exports.",
        attributes: %{id: "dropdown-story-single-closed"},
        slots: [
          "<:trigger>Export actions</:trigger>",
          "<span role=\"menuitem\" aria-disabled=\"true\" tabindex=\"-1\" class=\"tl-link\">Download CSV</span><span role=\"menuitem\" aria-disabled=\"true\" tabindex=\"-1\" class=\"tl-link\">Download NDJSON</span>"
        ]
      },
      %Variation{
        id: :open_preview,
        description: "The export menu opens with both formats disabled and no download link.",
        note:
          "The local menu is a static preview. Real file preparation and delivery remain on the mounted Timeline route.",
        attributes: %{id: "dropdown-story-single-open-preview"},
        slots: [
          "<:trigger>Open export menu</:trigger>",
          "<span role=\"menuitem\" aria-disabled=\"true\" tabindex=\"-1\" class=\"tl-link\">Download CSV</span><span role=\"menuitem\" aria-disabled=\"true\" tabindex=\"-1\" class=\"tl-link\">Download NDJSON</span>"
        ]
      },
      %Variation{
        id: :long_content,
        description:
          "Long audit context appears as a disabled menu sample without a destination.",
        note:
          "The complete shared long_string fixture stays readable; this example does not initiate an export.",
        attributes: %{id: "dropdown-story-single-long-content"},
        slots: [
          "<:trigger>Inspect export context</:trigger>",
          "<span role=\"menuitem\" aria-disabled=\"true\" tabindex=\"-1\" class=\"tl-link\">#{long_text}</span>"
        ]
      }
    ]
  end
end
