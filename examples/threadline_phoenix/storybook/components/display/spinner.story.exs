defmodule ThreadlinePhoenixWeb.Storybook.Components.Display.SpinnerStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias PhoenixStorybook.Rendering.MarkdownRenderer
  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc do
    %Doc{
      header: MarkdownRenderer.markdown_to_html("Spinner component variations"),
      body:
        MarkdownRenderer.markdown_to_html("""
        These examples render the production `Threadline.OperatorSurface.UI.Display.spinner/1`.
        The status-context variation keeps the spinner decorative and places its accessible loading
        text in the surrounding `role=status` region.

        Both examples are fixed previews and do not simulate an asynchronous request.
        """)
    }
  end

  def function, do: &UI.Display.spinner/1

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
    [
      %Variation{
        id: :default,
        description: "Decorative spinner glyph by itself.",
        note: "The SVG is hidden from assistive technology when it has no adjacent status text.",
        attributes: %{"aria-hidden": "true"}
      },
      %Variation{
        id: :status_context,
        description: "Decorative spinner beside accessible loading status text.",
        note:
          "The role=status parent and fixed text are presentational; no asynchronous work is simulated.",
        attributes: %{"aria-hidden": "true"},
        template: """
        <.threadline_preview theme="dark">
          <div class="tl-cluster tl-cluster--start" role="status" aria-live="polite">
            <.psb-variation />
            <span>Loading audit changes</span>
          </div>
        </.threadline_preview>
        """
      }
    ]
  end
end
