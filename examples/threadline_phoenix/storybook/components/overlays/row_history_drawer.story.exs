defmodule ThreadlinePhoenixWeb.Storybook.Components.Overlays.RowHistoryDrawerStory do
  use PhoenixStorybook.Story, :component

  defoverridable doc: 0

  alias PhoenixStorybook.Rendering.MarkdownRenderer
  alias Threadline.OperatorSurface.Script
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias ThreadlinePhoenixWeb.Storybook.Wrapper

  def doc, do: nil

  def source_doc do
    %Doc{
      header: MarkdownRenderer.markdown_to_html("Row history drawer states"),
      body:
        MarkdownRenderer.markdown_to_html("""
        This is the same production drawer used by the Timeline row-history route and the
        investigation flow. These examples use fixed data. Retry and View latest snapshot are
        available in the live drawer.

        Review the ordinary snapshot, an empty timeline, an unavailable history, an invalid time,
        a deleted snapshot, and long values at a narrow viewport.
        """)
    }
  end

  def function, do: &Threadline.OperatorSurface.Live.RowHistoryView.drawer/1

  def imports do
    [{Wrapper, [threadline_preview: 1]}, {Script, [js: 1]}]
  end

  def template do
    """
    <.threadline_preview theme_mode="storybook" class="tl-storybook-contained-dialog tl-storybook-row-history-preview">
      <.js />
      <.psb-variation />
    </.threadline_preview>
    """
  end

  def variations do
    captured_at = ~U[2026-05-26 14:30:00Z]
    fixture = Fixtures.acme_4521_transaction()
    [reply | _] = fixture.changes
    snapshot = Map.new(reply.fields, &{&1.name, &1.after_value})
    id = "be1762ea-4371-406c-af82-cbbe4dd27126"

    [
      %Variation{
        id: :ordinary,
        description: "A captured support reply with a redacted internal note.",
        attributes:
          drawer_attrs("ordinary", "ticket_replies", id, captured_at,
            history: [%{op: :insert, captured_at: captured_at}],
            snapshot_result: {:ok, snapshot}
          )
      },
      %Variation{
        id: :empty_timeline,
        description: "No row mutations are available inside the audit retention window.",
        attributes:
          drawer_attrs("empty-timeline", "ticket_replies", id, captured_at,
            history: [],
            snapshot_result: {:error, :before_audit_horizon}
          )
      },
      %Variation{
        id: :unavailable,
        description:
          "Audit storage is unavailable and the previous Timeline filters could not be restored.",
        attributes:
          drawer_attrs("unavailable", "ticket_replies", id, nil,
            history: [],
            error: "Row history is unavailable. Retry row history or return to Timeline.",
            retryable: true,
            context_lost?: true,
            return_label: "Timeline"
          )
      },
      %Variation{
        id: :invalid_snapshot_time,
        description: "An invalid timestamp prevents the selected snapshot from loading.",
        attributes:
          drawer_attrs("invalid-time", "ticket_replies", id, nil,
            history: [%{op: :insert, captured_at: captured_at}],
            snapshot_invalid?: true,
            snapshot_result: nil
          )
      },
      %Variation{
        id: :deleted_snapshot,
        description: "A deleted row snapshot directs the support person to an earlier point.",
        attributes:
          drawer_attrs("deleted-snapshot", "ticket_replies", id, captured_at,
            history: [%{op: :delete, captured_at: captured_at}],
            snapshot_result: {:error, :deleted_record}
          )
      },
      %Variation{
        id: :long_values,
        description:
          "Long field names and multilingual text wrap without pushing the drawer off-screen.",
        attributes:
          drawer_attrs("long-values", "customer_support_ticket_replies_archive", id, captured_at,
            history: [
              %{op: :insert, captured_at: captured_at},
              %{op: :update, captured_at: DateTime.add(captured_at, 120, :second)}
            ],
            snapshot_result:
              {:ok,
               %{
                 "customer_support_message_body" => Fixtures.sample("long_string"),
                 "delivery_reference" => "return-label-4521-東京-warehouse-04",
                 "internal_note_body" => "[REDACTED]"
               }}
          )
      }
    ]
  end

  defp drawer_attrs(prefix, table, record_id, as_of_dt, overrides) do
    Map.merge(
      %{
        id: "row-history-#{prefix}",
        table: table,
        record_id: record_id,
        history: [],
        error: nil,
        retryable: false,
        close_path: nil,
        history_path: "/audit/timeline/records/#{table}/#{record_id}/history",
        return_label: "transaction",
        context_lost?: false,
        snapshot_invalid?: false,
        snapshot_result: {:ok, %{}},
        as_of_dt: as_of_dt,
        static_preview: true
      },
      Map.new(overrides)
    )
  end
end
