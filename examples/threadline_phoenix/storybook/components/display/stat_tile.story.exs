defmodule ThreadlinePhoenixWeb.Storybook.Components.Display.StatTileStory do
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
      header: MarkdownRenderer.markdown_to_html("Stat Tile component variations"),
      body:
        MarkdownRenderer.markdown_to_html("""
        These are the same metrics used in Retention History, with counts from the Retention fixtures.
        """)
    }
  end

  def function, do: &UI.Display.stat_tile/1

  def imports do
    [{Wrapper, [threadline_preview: 1]}]
  end

  def template do
    """
    <.threadline_preview theme_mode="storybook" surface="transparent" class="tl-storybook-layout-row">
      <.psb-variation />
    </.threadline_preview>
    """
  end

  def variations do
    ordinary = Fixtures.operations_retention(:ordinary).retention_summary
    many = Fixtures.operations_retention(:many).retention_summary
    large = Fixtures.operations_retention(:long_text).retention_summary
    rows_deleted = "Recorded rows deleted in finished runs"

    [
      %Variation{
        id: :zero,
        description: "No failed runs",
        attributes: %{label: "Failures", value: ordinary.failure_count}
      },
      %Variation{
        id: :one,
        description: "One failed run",
        attributes: %{label: "Failures", value: many.failure_count, status: "danger"}
      },
      %Variation{
        id: :many,
        description: "Recorded deletions",
        attributes: %{label: rows_deleted, value: many.total_deleted}
      },
      %Variation{
        id: :long_label,
        description: "Large count on a narrow screen",
        attributes: %{
          label: rows_deleted,
          value: large.total_deleted,
          class: "tl-storybook-layout-row--narrow"
        }
      }
    ]
  end
end
