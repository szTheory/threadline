defmodule ThreadlinePhoenixWeb.Storybook.States.PrunedStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias PhoenixStorybook.Rendering.MarkdownRenderer
  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc do
    %Doc{
      header: MarkdownRenderer.markdown_to_html("Pruned semantic state"),
      body:
        MarkdownRenderer.markdown_to_html("""
        These variations render `UI.Data.data_state/1` with `reason: :pruned`. Production copy
        distinguishes permanent retention deletion from an empty result or a redacted value.

        Fixture provenance: `Fixtures.component_assigns("states").pruned.as_of`. The preview
        does not read retention policy or establish a deletion decision.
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
    pruned = Fixtures.component_assigns("states").pruned

    [
      %Variation{
        id: :pruned,
        description: "Retention permanently removed this audit data.",
        note: "No retention timestamp is supplied in this base state.",
        attributes: %{id: "pruned-story-single-pruned", reason: pruned.reason}
      },
      %Variation{
        id: :as_of_boundary,
        description: "The pruned state includes its existing as-of date boundary.",
        note: "Uses the exact timestamp from the existing pruned-state fixture.",
        attributes: %{
          id: "pruned-story-single-as-of-boundary",
          reason: pruned.reason,
          as_of: pruned.as_of
        }
      }
    ]
  end
end
