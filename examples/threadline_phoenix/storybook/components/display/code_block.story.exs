defmodule ThreadlinePhoenixWeb.Storybook.Components.Display.CodeBlockStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias PhoenixStorybook.Rendering.MarkdownRenderer
  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc do
    nil
  end

  def source_doc do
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
    <.threadline_preview theme_mode="storybook" surface="transparent">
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
        description: "Audit action in JSON",
        attributes: %{
          text:
            "{\n  \"audit_action\": \"ticket.reopened\",\n  \"captured_at\": \"#{timezone.utc}\"\n}"
        }
      },
      %Variation{
        id: :long_content,
        description: "Long audit summary content stays available without truncation.",
        attributes: %{
          text: Jason.encode!(%{audit_note: Fixtures.sample("long_string")}, pretty: true)
        }
      },
      %Variation{
        id: :non_ascii,
        description: "Non-ASCII sample text keeps its original characters.",
        attributes: %{
          text: Jason.encode!(%{reply_body: Fixtures.sample("non_ascii")}, pretty: true)
        }
      },
      %Variation{
        id: :null_value,
        description: "JSON null remains distinct from a quoted string value.",
        attributes: %{
          text: "{\n  \"previous\": null,\n  \"current\": \"#{null_fields.current}\"\n}"
        }
      }
    ]
  end
end
