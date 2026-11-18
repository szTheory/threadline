defmodule ThreadlinePhoenixWeb.Storybook.Components.Display.RefStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias PhoenixStorybook.Rendering.MarkdownRenderer
  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  @ordinary_ref "chg_00000000-0000-4000-8000-182-data-display-2"

  def doc do
    %Doc{
      header: MarkdownRenderer.markdown_to_html("Reference component variations"),
      body:
        MarkdownRenderer.markdown_to_html("""
        These examples render `Threadline.OperatorSurface.UI.Display.ref/1` with an ordinary
        Audit Change reference, a long identifier, non-ASCII text, and the null-field fixture.

        Fixture provenance: long, non-ASCII, and null inputs come from
        `ThreadlinePhoenixWeb.Storybook.Fixtures`; the ordinary identifier is reused from the
        existing Data Display example.

        Each variation uses a specific copy label. The static preview exposes the component's
        copy affordance and full-value fallback; it does not verify clipboard delivery.
        """)
    }
  end

  def function, do: &UI.Display.ref/1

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
    null_fields = Fixtures.sample("null_fields")

    [
      %Variation{
        id: :ordinary,
        description: "Ordinary Audit Change identifier with its complete value visible.",
        note: "Reuses the ordinary identifier already present in the Data Display fixture.",
        attributes: %{
          value: @ordinary_ref,
          kind: "correlation",
          copy_label: "Copy ordinary Audit Change reference"
        }
      },
      %Variation{
        id: :long_id,
        description: "Long correlation identifier with an inspectable full-value fallback.",
        note:
          "Uses Fixtures.sample(\"long_id\"); the full value stays available in the disclosure and copy source.",
        attributes: %{
          value: Fixtures.sample("long_id"),
          kind: "correlation",
          copy_label: "Copy long Audit Change reference"
        }
      },
      %Variation{
        id: :non_ascii,
        description: "Non-ASCII fixture text rendered as a reference value.",
        note: "Uses the exact existing non_ascii sample without transliteration.",
        attributes: %{
          value: Fixtures.sample("non_ascii"),
          kind: "correlation",
          copy_label: "Copy non-ASCII Audit Change reference"
        }
      },
      %Variation{
        id: :null_value,
        description: "Null previous value from the null_fields fixture.",
        note:
          "The fixture input is nil and the reference renderer displays it as an empty value; Key Value shows its explicit null marker.",
        attributes: %{
          value: null_fields.previous,
          kind: "correlation",
          copy_label: "Copy previous Audit Change value"
        }
      }
    ]
  end
end
