defmodule ThreadlinePhoenixWeb.Storybook.Components.Forms.FieldStory do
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
      header: MarkdownRenderer.markdown_to_html("Field component variations"),
      body:
        MarkdownRenderer.markdown_to_html("""
        A field combines a label and input with optional help and validation. Review the
        individual controls in the [Forms catalog](/dev/storybook/components/forms).
        """)
    }
  end

  def function, do: &UI.Form.field/1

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
    [
      %Variation{
        id: :ordinary,
        description: "The label and input used together in a Timeline field",
        attributes: %{
          name: "filter[correlation_id]",
          label: "Request or job ID",
          value: Fixtures.replydock_correlation_refs().ordinary
        }
      }
    ]
  end
end
