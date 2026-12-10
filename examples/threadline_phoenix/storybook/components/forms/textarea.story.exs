defmodule ThreadlinePhoenixWeb.Storybook.Components.Forms.TextareaStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias PhoenixStorybook.Rendering.MarkdownRenderer
  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc, do: nil

  def source_doc do
    %Doc{
      header: MarkdownRenderer.markdown_to_html("Textarea"),
      body:
        MarkdownRenderer.markdown_to_html(
          "Use a textarea for notes that span several lines, including the original text of replies in multiple languages."
        )
    }
  end

  def function, do: &UI.Form.field/1

  def imports do
    [{Wrapper, [threadline_preview: 1]}]
  end

  def template do
    """
    <.threadline_preview theme_mode="storybook" surface="transparent" class="tl-storybook-field-message tl-storybook-textarea">
      <.psb-variation />
    </.threadline_preview>
    """
  end

  def variations do
    field = %{type: "textarea", name: "review_note", label: "Review note", maxlength: 500}
    note = "Kept ticket #4521 open while the carrier reissued the return label."

    [
      %Variation{
        id: :filled,
        description: "A short note about a ReplyDock ticket",
        attributes: Map.put(field, :value, note)
      },
      %Variation{
        id: :empty,
        description: "An optional note left blank",
        attributes: Map.put(field, :placeholder, "Add context for the next reviewer")
      },
      %Variation{
        id: :invalid,
        description: "A handoff requires a note",
        attributes:
          Map.merge(field, %{
            required: true,
            errors: ["Summarize what you checked before handing off the review."]
          })
      },
      %Variation{
        id: :multiline,
        description: "Multiple lines with Japanese and French text",
        attributes:
          Map.merge(field, %{
            rows: 7,
            value:
              Enum.join(
                [
                  note,
                  "Order 東京-42 is waiting for the corrected label.",
                  "Customer replied: « Révision reçue à 09:45. »"
                ],
                "\n"
              )
          })
      },
      %Variation{
        id: :read_only,
        description: "A recorded note available to read and select",
        attributes: Map.merge(field, %{value: note, readonly: true})
      }
    ]
  end
end
