defmodule ThreadlinePhoenixWeb.Storybook.Components.Forms.RadioStory do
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
      header: MarkdownRenderer.markdown_to_html("Radio component variations"),
      body:
        MarkdownRenderer.markdown_to_html("""
        These variations render the production `UI.Form.radio/1` group with native labels and
        independently selectable controls. Disabled radios use the component's disabled state.
        The static examples do not submit an export request.

        Fixture provenance: the ordinary export choices come from
        `Fixtures.component_assigns("forms").radio`; the longer choices describe realistic export scopes.
        """)
    }
  end

  def function, do: &UI.Form.radio/1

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
    options = Enum.map(Fixtures.component_assigns("forms").radio.options, &{&1, &1})

    long_options = [
      {"Ticket history and internal notes for compliance review", "long-audit-context"},
      {"Retours et remboursements · équipe de Montréal", "unicode-subject"}
    ]

    [
      %Variation{
        id: :selected,
        description: "CSV selected from the ordinary export format choices.",
        attributes: %{
          "aria-label": "Export format",
          name: "export_format_selected",
          options: options,
          value: "CSV"
        }
      },
      %Variation{
        id: :unselected,
        description: "No export format selected yet.",
        attributes: %{
          "aria-label": "Export format",
          name: "export_format_unselected",
          options: options,
          value: nil
        }
      },
      %Variation{
        id: :disabled,
        description: "Selected export format with both radio options disabled.",
        attributes: %{
          "aria-label": "Export format",
          name: "export_format_disabled",
          options: options,
          value: "CSV",
          disabled: true
        }
      },
      %Variation{
        id: :long_labels,
        description: "Long and non-ASCII labels wrap without losing option names.",
        attributes: %{
          "aria-label": "Audit context",
          name: "audit_context_long_labels",
          options: long_options,
          value: "unicode-subject"
        }
      }
    ]
  end
end
