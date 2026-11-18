defmodule ThreadlinePhoenixWeb.Storybook.Components.Display.CodeBlockStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias PhoenixStorybook.Rendering.MarkdownRenderer
  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc do
    %Doc{
      header: MarkdownRenderer.markdown_to_html("Code Block component variations"),
      body:
        MarkdownRenderer.markdown_to_html("""
        These variations render the production `Threadline.OperatorSurface.UI.Display.code_block/1`
        with ordinary JSON, a long audit summary, non-ASCII fixture text, and a null field.

        Fixture provenance: long, non-ASCII, timezone, and null-field values come from
        `ThreadlinePhoenixWeb.Storybook.Fixtures`; the ordinary Audit Action is a fixed label.

        The block preserves the supplied code as text. It does not execute or fetch the represented data.
        """)
    }
  end

  def function, do: &UI.Display.code_block/1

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
    timezone = Fixtures.sample("timezone_boundary")
    null_fields = Fixtures.sample("null_fields")

    [
      %Variation{
        id: :ordinary,
        description: "Ordinary audit summary encoded as a short JSON object.",
        note: "Uses the existing ticket.reopened example and UTC fixture value.",
        slots: [
          "&#123;\"audit_action\":\"ticket.reopened\",\"captured_at\":\"#{timezone.utc}\"&#125;"
        ]
      },
      %Variation{
        id: :long_content,
        description: "Long audit summary content stays available without truncation.",
        note: "Uses the complete long_string fixture as code text.",
        slots: [Fixtures.sample("long_string")]
      },
      %Variation{
        id: :non_ascii,
        description: "Non-ASCII sample text keeps its original characters.",
        note: "Uses the exact non_ascii fixture without transliteration.",
        slots: [Fixtures.sample("non_ascii")]
      },
      %Variation{
        id: :null_value,
        description: "JSON null remains distinct from a quoted string value.",
        note:
          "The previous field is nil in null_fields; the code sample renders that state as JSON null.",
        slots: ["&#123;\"previous\":null,\"current\":\"#{null_fields.current}\"&#125;"]
      }
    ]
  end
end
