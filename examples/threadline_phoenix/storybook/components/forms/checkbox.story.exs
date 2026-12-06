defmodule ThreadlinePhoenixWeb.Storybook.Components.Forms.CheckboxStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias PhoenixStorybook.Rendering.MarkdownRenderer
  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc, do: nil

  def source_doc do
    %Doc{
      header: MarkdownRenderer.markdown_to_html("Checkbox"),
      body:
        MarkdownRenderer.markdown_to_html(
          "Use a checkbox for an independent preference or a required acknowledgment. The preview responds to clicks on the box or its label."
        )
    }
  end

  def function, do: &UI.Form.field/1

  def imports do
    [{Wrapper, [threadline_preview: 1]}]
  end

  def template do
    """
    <.threadline_preview theme_mode="storybook" surface="transparent" class="tl-storybook-field-message">
      <.psb-variation />
    </.threadline_preview>
    """
  end

  def variations do
    remember = %{type: "checkbox", name: "remember_me", label: "Keep me logged in"}
    review_label = "I reviewed the export’s scope before sharing it with the other reviewer"

    [
      %Variation{
        id: :unchecked,
        description: "Optional sign-in preference, unchecked",
        attributes: Map.put(remember, :value, false)
      },
      %Variation{
        id: :checked,
        description: "Optional preference, checked",
        attributes: Map.put(remember, :value, true)
      },
      %Variation{
        id: :invalid,
        description: "A required acknowledgment is missing",
        attributes: %{
          type: "checkbox",
          name: "scope_reviewed",
          label: "I reviewed the export’s scope",
          value: false,
          required: true,
          errors: ["Review the export’s scope and check the box to confirm."]
        }
      },
      %Variation{
        id: :long_label,
        description: "An acknowledgment that wraps on narrow screens",
        attributes: %{type: "checkbox", name: "scope_reviewed", label: review_label, value: true}
      },
      %Variation{
        id: :disabled,
        description: "Sign-in preference unavailable",
        attributes: Map.merge(remember, %{value: true, disabled: true})
      }
    ]
  end
end
