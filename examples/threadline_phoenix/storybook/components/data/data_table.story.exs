defmodule ThreadlinePhoenixWeb.Storybook.Components.Data.DataTableStory do
  use PhoenixStorybook.Story, :component
  defoverridable doc: 0

  alias PhoenixStorybook.Rendering.MarkdownRenderer
  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc do
    %Doc{
      header: MarkdownRenderer.markdown_to_html("Data Table component variations"),
      body:
        MarkdownRenderer.markdown_to_html("""
        These variations render the production `UI.Data.data_table/1` with empty, one-row,
        many-row, long-value, and mixed-severity data. The production table uses each column
        label for both its header and responsive cell label.

        Fixture provenance: the three deterministic Audit Change rows from the former Data Display
        example, `Fixtures.sample("long_id")`, `Fixtures.sample("non_ascii")`,
        `Fixtures.sample("null_fields")`, and `Fixtures.sample("timezone_boundary")`.

        These static rows do not query host data or establish mounted permissions.
        """)
    }
  end

  def function, do: &UI.Data.data_table/1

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
    rows = rows()

    [
      %Variation{
        id: :zero,
        description: "Empty Audit Change table with its headers and no fabricated rows.",
        note: "Uses an empty row list; zero is a real table state, not an empty-state component.",
        attributes: table_attributes("zero", []),
        slots: columns()
      },
      %Variation{
        id: :one,
        description: "One existing system-actor Audit Change row.",
        note:
          "Shows row identity, danger severity, a null current value, and its local capture time.",
        attributes: table_attributes("one", [Enum.at(rows, 1)]),
        slots: columns()
      },
      %Variation{
        id: :many,
        description: "All three deterministic Audit Change rows together.",
        note: "Keeps the existing ticket, reply, and export rows with their original values.",
        attributes: table_attributes("many", rows),
        slots: columns()
      },
      %Variation{
        id: :long_values,
        description: "The existing long identifier and non-ASCII actor in a single row.",
        note: "Uses the first existing row without shortening its identifier or actor value.",
        attributes: table_attributes("long-values", [List.first(rows)]),
        slots: columns()
      },
      %Variation{
        id: :mixed_severity,
        description: "Warning, danger, and success rows retain their production status stripes.",
        note: "The existing rows supply warning, danger, and success `data-status` values.",
        attributes: table_attributes("mixed-severity", rows),
        slots: columns()
      }
    ]
  end

  defp table_attributes(variation, rows) do
    table_id = "data-table-story-single-#{variation}"

    %{
      id: table_id,
      "aria-label": "Audit Change records: #{variation |> String.replace("-", " ")}",
      tbody_id: "#{table_id}-body",
      rows: rows,
      row_id: fn row -> "#{table_id}-#{row.key}" end,
      row_status: fn row -> row.severity end
    }
  end

  defp columns do
    [
      "<:col :let={row} label=\"Audit Change\"><%= row.id %></:col>",
      "<:col :let={row} label=\"Subject\"><%= row.subject %></:col>",
      "<:col :let={row} label=\"Audit Action\"><%= row.action %></:col>",
      "<:col :let={row} label=\"Actor\"><%= row.actor %></:col>",
      "<:col :let={row} label=\"Severity\"><%= row.severity %></:col>",
      "<:col :let={row} label=\"Previous value\"><%= row.previous || \"null\" %></:col>",
      "<:col :let={row} label=\"Current value\"><%= row.current %></:col>",
      "<:col :let={row} label=\"Captured at\"><%= row.captured_at %></:col>"
    ]
  end

  defp rows do
    null_fields = Fixtures.sample("null_fields")
    timezone = Fixtures.sample("timezone_boundary")

    [
      %{
        key: "row-1",
        id: Fixtures.sample("long_id"),
        subject: "ticket:4521",
        action: "ticket.reopened",
        actor: Fixtures.sample("non_ascii"),
        severity: "warning",
        previous: null_fields.previous,
        current: "open",
        captured_at: timezone.utc
      },
      %{
        key: "row-2",
        id: "chg_00000000-0000-4000-8000-182-data-display-2",
        subject: "ticket_reply:991",
        action: "reply.redacted",
        actor: "system:policy",
        severity: "danger",
        previous: "visible",
        current: null_fields.rendered,
        captured_at: timezone.local
      },
      %{
        key: "row-3",
        id: "chg_00000000-0000-4000-8000-182-data-display-3",
        subject: "audit_export:ndjson",
        action: "export.downloaded",
        actor: "support.operator@example.invalid",
        severity: "success",
        previous: "queued",
        current: "downloaded",
        captured_at: "2026-06-27T01:18:30Z"
      }
    ]
  end
end
