defmodule ThreadlinePhoenixWeb.Storybook.Components.Forms.ComboboxStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias PhoenixStorybook.Rendering.MarkdownRenderer
  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc do
    %Doc{
      header: MarkdownRenderer.markdown_to_html("Combobox component variations"),
      body:
        MarkdownRenderer.markdown_to_html("""
        These variations render the production `UI.Form.combobox/1` with an associated native
        label, text input, and hidden listbox. With LiveView JavaScript unavailable, the input
        still accepts free text. These static examples do not select an option or read host data.

        Fixture provenance: `Fixtures.component_assigns("forms").combobox`, the existing
        support-operator/system-actor options, `Fixtures.sample("long_string")`, and
        `Fixtures.sample("non_ascii")`. The renderer does not expose a disabled-input state:
        global attributes are placed on the outer wrapper, so this story does not claim one.
        """)
    }
  end

  def function, do: &UI.Form.combobox/1

  def imports do
    [{Wrapper, [threadline_preview: 1]}]
  end

  def template do
    combobox_template("combobox-story-single-populated")
  end

  def variations do
    combobox = Fixtures.component_assigns("forms").combobox

    options = [
      {"Support operator", "support.operator@example.invalid"},
      {"System actor", "system:retention"}
    ]

    long_options = [
      {"Audit: #{Fixtures.sample("long_string")}", "audit-long-context"},
      {"Subject: #{Fixtures.sample("non_ascii")}", "unicode-subject"}
    ]

    [
      %Variation{
        id: :populated,
        description: "Actor combobox with the existing support operator value.",
        note: "The local listbox remains closed; this static story does not choose an option.",
        attributes: %{
          id: "combobox-story-single-populated",
          name: combobox.name,
          value: combobox.value,
          options: options
        },
        template: combobox_template("combobox-story-single-populated")
      },
      %Variation{
        id: :empty_value,
        description: "Actor combobox ready for new text with no current value.",
        note: "An empty value is distinct from populated and long-option examples.",
        attributes: %{
          id: "combobox-story-single-empty-value",
          name: combobox.name,
          value: "",
          options: options
        },
        template: combobox_template("combobox-story-single-empty-value")
      },
      %Variation{
        id: :long_options,
        description: "Long audit context and non-ASCII subject options.",
        note: "Uses shared stress samples to check option text without submitting or selecting.",
        attributes: %{
          id: "combobox-story-single-long-options",
          name: combobox.name,
          value: "",
          options: long_options
        },
        template: combobox_template("combobox-story-single-long-options")
      }
    ]
  end

  defp combobox_template(input_id) do
    """
    <.threadline_preview theme="dark">
      <div class="tl-field">
        <label class="tl-label" for="#{input_id}">Actor</label>
        <.psb-variation />
      </div>
    </.threadline_preview>
    """
  end
end
