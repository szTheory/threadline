defmodule ThreadlinePhoenixWeb.Storybook.Components.Data.EmptyStateStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias PhoenixStorybook.Rendering.MarkdownRenderer
  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc do
    %Doc{
      header: MarkdownRenderer.markdown_to_html("Empty State component variations"),
      body:
        MarkdownRenderer.markdown_to_html("""
        These variations render the production `UI.Data.empty_state/1` for an empty Audit
        Change history and a filtered result set. The title and body remain caller supplied.

        Fixture provenance: `Fixtures.sample("empty")` supplies the first-run title. The
        filtered-results message is fixed example copy. Neither preview queries the host database.
        """)
    }
  end

  def function, do: &UI.Data.empty_state/1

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
    empty = Fixtures.sample("empty")

    [
      %Variation{
        id: :empty_history,
        description: "First-run empty history before any Audit Changes are captured.",
        note: "Uses the existing empty fixture title and capture guidance.",
        attributes: %{id: "empty-state-story-single-empty-history", role: "status"},
        slots: [
          "<:title>#{empty.title}</:title>",
          "Audit Changes appear after captured database transactions."
        ]
      },
      %Variation{
        id: :filtered_results,
        description: "No matching rows remain under the current filters.",
        note: "Fixed copy illustrates filter guidance; no query or filter interaction runs here.",
        attributes: %{id: "empty-state-story-single-filtered-results", role: "status"},
        slots: [
          "<:title>No changes match these filters</:title>",
          "Clear a filter or widen the time range."
        ]
      }
    ]
  end
end
