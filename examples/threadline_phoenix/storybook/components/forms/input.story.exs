defmodule ThreadlinePhoenixWeb.Storybook.Components.Forms.InputStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias PhoenixStorybook.Rendering.MarkdownRenderer
  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc do
    %Doc{
      header: MarkdownRenderer.markdown_to_html("Input component variations"),
      body:
        MarkdownRenderer.markdown_to_html("""
        Each variation invokes the production `UI.Form.input/1` function for its supported text,
        checkbox, select, and textarea branches. Native labels name the local controls.
        These static controls do not submit host form data.

        Fixture provenance: `Fixtures.component_assigns("forms").field`, `.checkbox`, `.select`,
        and `.textarea`; `Fixtures.sample("long_string")` and `Fixtures.sample("disabled")`.
        """)
    }
  end

  def function, do: &UI.Form.input/1

  def imports do
    [{Wrapper, [threadline_preview: 1]}]
  end

  def template do
    input_template("Audit Action", "text")
  end

  def variations do
    forms = Fixtures.component_assigns("forms")
    disabled = Fixtures.sample("disabled")

    [
      %Variation{
        id: :text,
        description: "Text input with the ordinary Audit Action value.",
        note: "Uses the existing field fixture and a local native label.",
        attributes: %{name: forms.field.name, value: forms.field.value},
        template: input_template(forms.field.label, "text")
      },
      %Variation{
        id: :checkbox,
        description: "Unchecked checkbox for including redacted values.",
        note: "The checkbox uses the production checkbox branch with the shared form fixture.",
        attributes: %{name: forms.checkbox.name, type: "checkbox", value: false},
        template: input_template(forms.checkbox.label, "checkbox")
      },
      %Variation{
        id: :select,
        description: "Select control with Warning as the chosen severity.",
        note: "The current severity options and warning selection come from the form fixture.",
        attributes: %{
          name: forms.select.name,
          type: "select",
          value: "warning",
          options: [{"Info", "info"}, {"Warning", "warning"}, {"Danger", "danger"}]
        },
        template: input_template("Severity", "select")
      },
      %Variation{
        id: :textarea,
        description: "Textarea with the existing non-ASCII reason value.",
        note: "Uses the existing textarea fixture and its matching native label.",
        attributes: %{
          name: forms.textarea.name,
          type: "textarea",
          value: forms.textarea.value
        },
        template: input_template("Reason", "textarea")
      },
      %Variation{
        id: :disabled,
        description: "Disabled text input while the source is reconnecting.",
        note: "The disabled state comes from the shared reconnecting boundary fixture.",
        attributes: %{
          name: forms.field.name,
          value: forms.field.value,
          disabled: disabled.disabled
        },
        template: input_template(forms.field.label, "disabled")
      },
      %Variation{
        id: :long_value,
        description: "Text input with the complete long audit context as its value.",
        note:
          "Uses the shared long_string sample; the browser can inspect its exact native value.",
        attributes: %{name: forms.field.name, value: Fixtures.sample("long_string")},
        template: input_template(forms.field.label, "long-value")
      }
    ]
  end

  defp input_template(label, variation_id) do
    input_id = "input-story-single-#{variation_id}"

    """
    <.threadline_preview theme="dark">
      <div class="tl-field">
        <label class="tl-label" for="#{input_id}">#{label}</label>
        <.psb-variation />
      </div>
    </.threadline_preview>
    """
  end
end
