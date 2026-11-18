defmodule ThreadlinePhoenixWeb.Storybook.Components.Overlays.PopoverStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias PhoenixStorybook.Rendering.MarkdownRenderer
  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc do
    %Doc{
      header: MarkdownRenderer.markdown_to_html("Popover component variations"),
      body:
        MarkdownRenderer.markdown_to_html("""
        These variations render the production `UI.Overlay.popover/1`. Each panel starts closed;
        its trigger opens the associated dialog preview.

        Fixture provenance: retention policy metadata plus shared `long_string` and `non_ascii`
        samples. These local examples do not establish mounted authorization, focus lifecycle, or
        reads from host data.
        """)
    }
  end

  def function, do: &UI.Overlay.popover/1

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
        description: "Policy popover starts closed and remains linked to its trigger.",
        note:
          "Click the production trigger to inspect this local dialog; no host policy data is read.",
        attributes: %{id: "popover-story-single-closed"},
        slots: [
          "<:trigger>Inspect policy</:trigger>",
          "<p>Retention policy: <code>retention.default</code></p>"
        ]
      },
      %Variation{
        id: :open_preview,
        description: "Policy details open from their associated trigger.",
        note:
          "The click previews this production popover only; it does not load mounted policy state.",
        attributes: %{id: "popover-story-single-open-preview"},
        slots: [
          "<:trigger>Open policy preview</:trigger>",
          "<p>Retention policy: <code>retention.default</code></p><p>Review the retention window before a mounted operation.</p>"
        ]
      },
      %Variation{
        id: :long_content,
        description:
          "Long policy context and Unicode values remain readable in the dialog panel.",
        note: "Uses shared deterministic stress samples; content remains a static fixture.",
        attributes: %{id: "popover-story-single-long-content"},
        slots: [
          "<:trigger>Inspect long policy context</:trigger>",
          "<p>#{long_text}</p><p>#{unicode_text}</p>"
        ]
      }
    ]
  end
end
