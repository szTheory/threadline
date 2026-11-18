defmodule ThreadlinePhoenixWeb.Storybook.States.FallbackStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias PhoenixStorybook.Rendering.MarkdownRenderer
  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc do
    %Doc{
      header: MarkdownRenderer.markdown_to_html("Fallback error state"),
      body:
        MarkdownRenderer.markdown_to_html("""
        This story renders the generic fallback clause of `UI.Data.data_state/1`. Production keeps
        the failure copy distinct from unavailable, permission, redacted, and pruned states.

        Fixture provenance: the production renderer's fixed error copy. This static preview does
        not simulate a failed host request or retry.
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
        id: :unknown_reason,
        description: "An unrecognized reason uses the production error fallback.",
        note: "The fallback keeps its alert role and retry/log guidance; no retry is triggered.",
        attributes: %{id: "fallback-story-single-unknown-reason", reason: :unknown}
      }
    ]
  end
end
