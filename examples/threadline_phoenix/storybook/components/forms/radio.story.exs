defmodule ThreadlinePhoenixWeb.Storybook.Components.Forms.RadioStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias PhoenixStorybook.Rendering.MarkdownRenderer
  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc do
    %Doc{
      header: MarkdownRenderer.markdown_to_html("Radio component variations"),
      body:
        MarkdownRenderer.markdown_to_html("""
        These variations render the production `UI.Form.radio/1` group with native labels and
        independently selectable controls. Disabled radios use the component's disabled state.
        The static examples do not submit an export request.

        Fixture provenance: the ordinary export choices come from
        `Fixtures.component_assigns("forms").radio`; long labels use
        `Fixtures.sample("long_string")` and `Fixtures.sample("non_ascii")`.
        """)
    }
  end

  def function, do: &UI.Form.radio/1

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
    options = Enum.map(Fixtures.component_assigns("forms").radio.options, &{&1, &1})

    long_options = [
      {"Audit: #{Fixtures.sample("long_string")}", "long-audit-context"},
      {"Subject: #{Fixtures.sample("non_ascii")}", "unicode-subject"}
    ]

    [
      %Variation{
        id: :selected,
        description: "CSV selected from the ordinary export format choices.",
        note: "The shared radio fixture supplies both CSV and NDJSON choices.",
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
        note: "The supported nil value leaves both native radio options unchecked.",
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
        note: "The disabled state is applied to each native radio input.",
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
        note: "Uses the shared long_string and non_ascii samples as radio labels.",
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
