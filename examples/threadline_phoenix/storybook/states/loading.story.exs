defmodule ThreadlinePhoenixWeb.Storybook.States.LoadingStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias PhoenixStorybook.Rendering.MarkdownRenderer
  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc do
    %Doc{
      header: MarkdownRenderer.markdown_to_html("Loading semantic state"),
      body:
        MarkdownRenderer.markdown_to_html("""
        This story renders `UI.Data.data_state/1` with `reason: :loading`. Production supplies the
        fixed loading message, `role=status`, and `aria-busy=true`.

        Fixture provenance: the production renderer's fixed copy. This static preview does not
        start or measure an asynchronous request.
        """)
    }
  end

  def function, do: &UI.Data.data_state/1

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
        id: :loading,
        description: "The data state dispatches to the production loading treatment.",
        note: "Fixed production copy retains status and busy semantics; no request runs here.",
        attributes: %{id: "loading-story-single-loading", reason: :loading}
      }
    ]
  end
end
