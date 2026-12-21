defmodule ThreadlinePhoenixWeb.Storybook.Components.Forms.ErrorStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias PhoenixStorybook.Rendering.MarkdownRenderer
  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc, do: nil

  def source_doc do
    %Doc{
      header: MarkdownRenderer.markdown_to_html("Error component variations"),
      body:
        MarkdownRenderer.markdown_to_html("""
        An inline error tells a support person how to fix a specific field. Pair it with
        an invalid input and connect it through `aria-describedby`. Use an alert for
        feedback about the page or operation as a whole.
        """)
    }
  end

  def function, do: &UI.Form.error/1

  def imports do
    [{Wrapper, [threadline_preview: 1]}]
  end

  def template do
    input_template(:ordinary, "To", "datetime-local", "2026-05-25T23:45")
  end

  def variations do
    [
      %Variation{
        id: :ordinary,
        description: "End time is earlier than the start time",
        slots: ["Choose an end time on or after the start time."]
      },
      %Variation{
        id: :required,
        description: "A saved search needs a name",
        slots: ["Enter a name for this saved search."],
        template: input_template(:required, "Saved search name", "text", "")
      }
    ]
  end

  defp input_template(variation, label, type, value) do
    input_id = "storybook-error-target-#{variation}"
    error_id = "error-story-single-#{variation}"

    """
    <.threadline_preview theme_mode="storybook" surface="transparent" class="tl-storybook-field-message">
      <div class="tl-field tl-field--error">
        <label class="tl-label" for="#{input_id}">#{label}</label>
        <input id="#{input_id}" type="#{type}" value="#{value}" aria-invalid="true" aria-describedby="#{error_id}" class="tl-control" />
        <.psb-variation />
      </div>
    </.threadline_preview>
    """
  end
end
