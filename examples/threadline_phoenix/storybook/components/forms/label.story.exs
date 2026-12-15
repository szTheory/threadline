defmodule ThreadlinePhoenixWeb.Storybook.Components.Forms.LabelStory do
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
      header: MarkdownRenderer.markdown_to_html("Label component variations"),
      body:
        MarkdownRenderer.markdown_to_html("""
        These examples render the production `UI.Form.label/1` function with a local native
        textbox for each label's `for` relationship. The controls do not submit to the host app.

        Timeline uses this label through the [Field story](/dev/storybook/components/forms/field),
        where the label is shown with its input, help, and validation.
        """)
    }
  end

  def function, do: &UI.Form.label/1

  def imports do
    [{Wrapper, [threadline_preview: 1]}]
  end

  def template do
    label_template("storybook-label-target-ordinary")
  end

  def variations do
    [
      %Variation{
        id: :ordinary,
        description: "Label for Timeline's Request or job ID filter.",
        attributes: %{for: "storybook-label-target-ordinary"},
        slots: ["Request or job ID"],
        template: label_template("storybook-label-target-ordinary")
      }
    ]
  end

  defp label_template(input_id) do
    """
    <.threadline_preview theme_mode="storybook" surface="transparent">
      <div class="tl-field">
        <.psb-variation />
        <input id="#{input_id}" name="filter[correlation_id]" type="text" value="#{Fixtures.replydock_correlation_refs().ordinary}" class="tl-control" />
      </div>
    </.threadline_preview>
    """
  end
end
