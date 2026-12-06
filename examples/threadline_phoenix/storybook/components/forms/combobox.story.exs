defmodule ThreadlinePhoenixWeb.Storybook.Components.Forms.ComboboxStory do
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
      header: MarkdownRenderer.markdown_to_html("Combobox component variations"),
      body:
        MarkdownRenderer.markdown_to_html("""
        These variations render the production `UI.Form.combobox/1` with an associated native
        label, text input, and collapsed listbox. The preview filters the supplied fixture
        options locally. The input also accepts a free-text value.

        Fixture provenance: `Fixtures.component_assigns("forms").combobox`, the existing
        names and roles from the sample ReplyDock inbox. The renderer does not expose a disabled-input state:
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
      {"Maya Chen", "maya.chen@replydock.example"},
      {"Retention worker", "system:retention"}
    ]

    long_options = [
      {"Maya Chen · North America support and carrier escalations",
       "maya.chen@replydock.example"},
      {"Élodie Martin · Retours et remboursements", "elodie.martin@replydock.example"}
    ]

    [
      %Variation{
        id: :populated,
        description: "Support operator selected",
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
        description: "Actor names with longer team labels and accented characters.",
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
    <.threadline_preview theme_mode="storybook" surface="transparent" class="tl-storybook-anchored">
      <div class="tl-field">
        <label class="tl-label" for="#{input_id}">Actor</label>
        <.psb-variation />
      </div>
    </.threadline_preview>
    """
  end
end
