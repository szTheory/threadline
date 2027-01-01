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
        Audit cleanup metrics, with values from the Retention fixtures. The count of cleanups
        without a deletion count is an illustrative value.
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
    queued = Fixtures.operations_retention(:partial).retention_summary

    # The total counts failed cleanups too: they can delete rows before they stop.
    finished =
      Enum.frequencies_by(Fixtures.operations_retention(:many).runs, fn {_id, run} ->
        run.status
      end)

    rows_deleted = "Rows reported deleted"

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
      },
      %Variation{
        id: :warning,
        description: "A deletion count is missing",
        attributes: %{label: "Cleanups without a deletion count", value: 1, status: "warning"}
      },
      %Variation{
        id: :success,
        description: "Latest cleanup completed",
        attributes: %{label: "Latest cleanup", value: ordinary.latest_status, status: "success"}
      },
      %Variation{
        id: :info,
        description: "Latest cleanup waiting to start",
        attributes: %{label: "Latest cleanup", value: queued.latest_status, status: "info"}
      },
      %Variation{
        id: :signal,
        description: "Time of the last completed cleanup",
        attributes: %{label: "Last completed", value: ordinary.latest_completed, status: "signal"}
      },
      %Variation{
        id: :with_detail,
        description: "Count with the cleanups behind it",
        attributes: %{label: rows_deleted, value: many.total_deleted},
        slots: [
          ~s|<p class="tl-hint">From #{finished["completed"]} completed cleanups and #{finished["failed"]} that failed.</p>|
        ]
      },
      %Variation{
        id: :linked_value,
        description: "Failed count that opens the failed cleanup",
        attributes: %{label: "Failures", status: "danger", numeric: true},
        slots: [
          ~s|<:value_content><Threadline.OperatorSurface.UI.Actions.link href="/dev/storybook/screens/retention/many" aria-label="See the failed cleanup">#{many.failure_count}</Threadline.OperatorSurface.UI.Actions.link></:value_content>|
        ]
      }
    ]
  end
end
