defmodule ThreadlinePhoenixWeb.Storybook.States.NoDataStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias PhoenixStorybook.Rendering.MarkdownRenderer
  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc do
    %Doc{
      header: MarkdownRenderer.markdown_to_html("No Data semantic state"),
      body:
        MarkdownRenderer.markdown_to_html("""
        This story renders `UI.Data.data_state/1` with `reason: :no_data`. The production
        renderer supplies its own filtered-results title, status role and next-step copy; no
        text override or authorization decision is simulated.

        Fixture provenance: fixed no-data copy in the shared production renderer. The preview
        does not execute filters or query host rows.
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
        id: :filtered_results,
        description: "No rows match the active filter set.",
        note: "The production copy is fixed; filters and their query results are not simulated.",
        attributes: %{id: "no-data-story-single-filtered-results", reason: :no_data}
      }
    ]
  end
end
