defmodule ThreadlinePhoenixWeb.Storybook.Components.Forms.FieldStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias PhoenixStorybook.Rendering.MarkdownRenderer
  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc do
    %Doc{
      header: MarkdownRenderer.markdown_to_html("Field component variations"),
      body:
        MarkdownRenderer.markdown_to_html("""
        These variations render the production `UI.Form.field/1` with its label, native control,
        optional help or error message, and generated `aria-describedby` relationships. They are
        These static fields do not submit or validate host form data.

        Fixture provenance: `Fixtures.component_assigns("forms").field`, `.help`, and `.error`,
        plus `Fixtures.sample("disabled")`; the empty value is a supported text control value.
        """)
    }
  end

  def function, do: &UI.Form.field/1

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
    forms = Fixtures.component_assigns("forms")
    disabled = Fixtures.sample("disabled")

    [
      %Variation{
        id: :ordinary,
        description: "Ordinary Audit Action field with no help or validation message.",
        note: "Uses the existing text field fixture and leaves the control valid and enabled.",
        attributes: %{name: forms.field.name, label: forms.field.label, value: forms.field.value}
      },
      %Variation{
        id: :with_help,
        description: "Audit Action field with its related help text.",
        note: "The production field links the control to its generated help ID.",
        attributes: %{
          name: forms.field.name,
          label: forms.field.label,
          value: forms.field.value,
          help_text: forms.help
        }
      },
      %Variation{
        id: :invalid,
        description: "Retention policy field with its related validation error.",
        note:
          "Uses the existing form error fixture and links the control to its generated error ID.",
        attributes: %{
          name: "retention_policy",
          label: "Retention policy",
          value: "policy.unknown",
          errors: [forms.error]
        }
      },
      %Variation{
        id: :disabled,
        description: "Disabled Audit Action field while the source is reconnecting.",
        note: "Uses the shared disabled boundary fixture without implying a mounted connection.",
        attributes: %{
          name: forms.field.name,
          label: forms.field.label,
          value: forms.field.value,
          disabled: disabled.disabled
        }
      },
      %Variation{
        id: :empty_value,
        description: "Enabled Audit Action field with an empty value and no error.",
        note: "An empty value is kept distinct from the invalid and disabled variations.",
        attributes: %{name: forms.field.name, label: forms.field.label, value: ""}
      }
    ]
  end
end
