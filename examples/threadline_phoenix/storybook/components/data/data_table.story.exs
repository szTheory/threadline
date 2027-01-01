defmodule ThreadlinePhoenixWeb.Storybook.Components.Data.DataTableStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias PhoenixStorybook.Rendering.MarkdownRenderer
  alias Threadline.OperatorSurface.Presentation
  alias Threadline.OperatorSurface.StressFixtures
  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc do
    nil
  end

  def source_doc do
    %Doc{
      header: MarkdownRenderer.markdown_to_html("Data Table component variations"),
      body:
        MarkdownRenderer.markdown_to_html("""
        These variations render the production `UI.Data.data_table/1` with an empty table, a
        ReplyDock ticket change, repeated operations, long values, and mixed row statuses. Each
        column label supplies both its header and its responsive cell label.

        Fixture provenance: `Fixtures.acme_4521_transaction()`, the 25-row `state.many`
        StressFixtures data, `Fixtures.sample("long_id")`, `Fixtures.sample("non_ascii")`,
        `Fixtures.sample("mixed_severity")`, and `Fixtures.sample("timezone_boundary")`.

        These static rows do not query host data or establish mounted permissions.
        """)
    }
  end

  def function, do: &UI.Data.data_table/1
  def layout, do: :one_column

  def imports do
    [{Wrapper, [threadline_preview: 1]}]
  end

  def template do
    """
    <.threadline_preview theme_mode="storybook" surface="transparent" class="tl-storybook-data-table">
      <div class="tl-table-wrap">
        <.psb-variation />
      </div>
    </.threadline_preview>
    """
  end

  def variations do
    rows = rows()
    repeated_label_rows = repeated_label_rows()

    [
      %Variation{
        id: :one,
        description: "Ticket #4521 changes from open to closed in one captured update.",
        attributes: table_attributes("one", [Enum.at(rows, 1)]),
        slots: columns()
      },
      %Variation{
        id: :many,
        description: "The reply and ticket update captured by one transaction.",
        attributes: table_attributes("many", rows),
        slots: columns()
      },
      %Variation{
        id: :zero,
        description: "No captured changes; the table keeps its headers without invented rows.",
        attributes: table_attributes("zero", []),
        slots: columns()
      },
      %Variation{
        id: :repeated_labels,
        description: "A ReplyDock import adds 25 replies with distinct change IDs.",
        attributes: table_attributes("repeated-labels", repeated_label_rows),
        slots: repeated_label_columns()
      },
      %Variation{
        id: :long_values,
        description:
          "An imported reply carries a carrier request ID and a French delivery update.",
        attributes: table_attributes("long-values", [long_value_row(rows)]),
        slots: List.insert_at(columns(), 2, correlation_column())
      },
      %Variation{
        id: :mixed_severity,
        description:
          "Capture coverage, audit cleanups, and redaction checks need different follow-up.",
        attributes:
          table_attributes(
            "mixed-severity",
            severity_rows(),
            "Illustrative system checks by status"
          ),
        slots: severity_columns()
      },
      %Variation{
        id: :row_actions,
        description: "Each captured change has its own link in the last column.",
        attributes: table_attributes("row-actions", rows),
        slots: columns() ++ [view_action()]
      },
      %Variation{
        id: :default_density,
        description: "The same two changes with the table’s default row spacing.",
        attributes: Map.delete(table_attributes("default-density", rows), :class),
        slots: columns()
      }
    ]
  end

  defp view_action do
    ~s|<:action :let={row}><Threadline.OperatorSurface.UI.Actions.link href={"#data-table-story-single-row-actions-" <> row.key} aria-label={"View change to " <> row.record}>View change</Threadline.OperatorSurface.UI.Actions.link></:action>|
  end

  defp table_attributes(variation, rows, aria_label \\ nil) do
    table_id = "data-table-story-single-#{variation}"

    %{
      id: table_id,
      "aria-label":
        aria_label || "Audit Change records: #{variation |> String.replace("-", " ")}",
      class: "tl-table--compact",
      tbody_id: "#{table_id}-body",
      rows: rows,
      row_id: fn row -> "#{table_id}-#{row.key}" end,
      row_status: fn row -> row.severity end
    }
  end

  defp columns do
    [
      ~s|<:col :let={row} label="Operation"><Threadline.OperatorSurface.UI.Display.badge variant={row.operation_variant}>{row.operation}</Threadline.OperatorSurface.UI.Display.badge></:col>|,
      ~s|<:col :let={row} label="Record"><code>{row.record}</code></:col>|,
      ~s|<:col :let={row} label="Actor">{row.actor}</:col>|,
      ~s|<:col :let={row} label="Captured at"><time datetime={row.captured_at} class="tl-table__date">{row.captured_label}</time></:col>|,
      ~s|<:col :let={row} label="Before">{row.previous}</:col>|,
      ~s|<:col :let={row} label="After">{row.current}</:col>|
    ]
  end

  defp severity_columns do
    [
      ~s|<:col :let={row} label="Check">{row.label}</:col>|,
      ~s|<:col :let={row} label="Status"><Threadline.OperatorSurface.UI.Display.badge variant={row.severity}>{row.status}</Threadline.OperatorSurface.UI.Display.badge></:col>|,
      ~s|<:col :let={row} label="Count"><span class="tl-table__number">{row.count}</span></:col>|
    ]
  end

  defp repeated_label_columns do
    [
      change_id_column(),
      ~s|<:col :let={row} label="Operation"><Threadline.OperatorSurface.UI.Display.badge variant="success">{String.capitalize(row.operation)}</Threadline.OperatorSurface.UI.Display.badge></:col>|,
      ~s|<:col :let={row} label="Table"><code>{row.record}</code></:col>|,
      ~s|<:col :let={row} label="Actor">{row.actor}</:col>|,
      ~s|<:col :let={row} label="Captured at"><time datetime={row.captured_at} title={row.captured_at}>{row.captured_label}</time></:col>|
    ]
  end

  defp change_id_column do
    "<:col :let={row} label=\"Audit Change\"><code>{row.id}</code></:col>"
  end

  defp correlation_column do
    ~s|<:col :let={row} label="Request or job ID"><code>{row.correlation}</code></:col>|
  end

  defp repeated_label_rows do
    {:ok, %{data: %{rows: changes}}} = StressFixtures.by_id("state.many")

    changes
    |> Enum.with_index(1)
    |> Enum.map(fn {change, index} ->
      {:ok, captured_at, _offset} = DateTime.from_iso8601(change.changed_at)

      %{
        key: "state-many-#{index}",
        id: change.id,
        operation: change.operation,
        record: change.table,
        actor: change.actor,
        severity: "neutral",
        captured_at: change.changed_at,
        captured_label: captured_label(captured_at)
      }
    end)
  end

  defp severity_rows do
    Fixtures.sample("mixed_severity")
    |> Enum.with_index(1)
    |> Enum.map(fn {row, index} ->
      labels = %{"success" => "Passed", "warning" => "Review", "danger" => "Failed"}
      Map.merge(row, %{key: "status-#{index}", status: Map.fetch!(labels, row.severity)})
    end)
  end

  defp long_value_row(rows) do
    rows
    |> List.first()
    |> Map.merge(%{
      correlation: Fixtures.sample("long_id"),
      current: "body: #{Fixtures.sample("non_ascii")}"
    })
  end

  defp rows do
    timezone = Fixtures.sample("timezone_boundary")
    transaction = Fixtures.acme_4521_transaction()
    {:ok, captured_at, _offset} = DateTime.from_iso8601(timezone.utc)

    transaction.changes
    |> Enum.with_index(1)
    |> Enum.map(fn {change, index} ->
      fields = change.fields

      %{
        key: "replydock-#{index}",
        operation: change.operation |> Atom.to_string() |> String.capitalize(),
        record: "#{change.table} (ticket #4521)",
        operation_variant: if(change.operation == :insert, do: "success", else: "info"),
        actor: transaction.actor,
        severity: "neutral",
        previous:
          if(change.operation == :insert,
            do: "No prior row",
            else: field_values(fields, :before_value)
          ),
        current: field_values(fields, :after_value),
        captured_at: timezone.utc,
        captured_label: captured_label(captured_at)
      }
    end)
  end

  defp captured_label(time) do
    Presentation.human_time(time, now: DateTime.add(time, 1, :day))
  end

  defp field_values(fields, value_key) do
    Enum.map_join(fields, "\n", fn field ->
      "#{field.name}: #{Map.fetch!(field, value_key)}"
    end)
  end
end
