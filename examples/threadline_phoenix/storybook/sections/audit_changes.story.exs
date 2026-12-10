defmodule ThreadlinePhoenixWeb.Storybook.Sections.AuditChangesStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias Threadline.OperatorSurface.Live.TransactionLive
  alias Threadline.OperatorSurface.Script
  alias ThreadlinePhoenixWeb.Storybook.{Fixtures, InvestigationPreview}

  def doc, do: "Inspect the row changes saved together in one transaction."

  def render(assigns) do
    acme = Fixtures.seeded_acme_4521_close_transaction()

    examples = [
      %{
        id: "reply-and-close",
        title: "Reply and close ticket #4521",
        description: "Support saved a reply and closed the ticket in the same transaction.",
        changes: InvestigationPreview.transaction_change_rows(acme.changes, "audit-changes-acme"),
        history: "/dev/storybook/user_flows/acme_4521_investigation#investigation-step-history"
      },
      %{
        id: "similar-ticket-updates",
        title: "Three updates in the same minute",
        description:
          "A batch updates two tickets with integer record IDs, then raises the priority of the first ticket before saving.",
        changes: [
          ticket_update(
            "acme-4816-status",
            4816,
            ~U[2026-05-26 14:31:08.042Z],
            "status",
            "open",
            "waiting_for_carrier"
          ),
          ticket_update(
            "acme-4817-status",
            4817,
            ~U[2026-05-26 14:31:08.254Z],
            "status",
            "open",
            "waiting_for_carrier"
          ),
          ticket_update(
            "acme-4816-priority",
            4816,
            ~U[2026-05-26 14:31:08.680Z],
            "priority",
            "normal",
            "high"
          )
        ],
        history: nil
      },
      %{
        id: "composite-record-key",
        title: "Translation import with a composite key",
        description:
          "The Japanese reply has a multi-part record key and a longer captured message.",
        changes: [translation_change()],
        history: nil
      },
      %{
        id: "missing-field-evidence",
        title: "Missing field evidence",
        description: "A legacy import captured the table update without field values.",
        changes: [legacy_import_change()],
        history: nil
      }
    ]

    assigns = assign(assigns, :examples, examples)

    ~H"""
    <div class="psb-user-flow">
      <nav aria-label="Audit change examples">
        <ul class="psb-user-flow__steps psb-user-flow__examples" role="list">
          <li :for={example <- @examples}><a href={"##{example.id}"}>{example.title}</a></li>
          <li><a href="#transaction-unavailable">Transaction unavailable</a></li>
        </ul>
      </nav>
      <section :for={example <- @examples} id={example.id} class="psb-user-flow__step">
        <header>
          <h2 class="psb-user-flow__step-title">{example.title}</h2>
          <p class="psb-user-flow__description">{example.description}</p>
        </header>
        <.threadline_preview theme_mode="storybook" inset>
          <Script.js :if={example.id == "reply-and-close"} />
          <TransactionLive.change_list
            id={"#{example.id}-audit-list"}
            id_prefix={example.id}
            changes={example.changes}
            count={length(example.changes)}
            static_preview
            preview_row_history_path={example.history}
          />
        </.threadline_preview>
      </section>
      <section id="transaction-unavailable" class="psb-user-flow__step">
        <header>
          <h2 class="psb-user-flow__step-title">Transaction unavailable</h2>
          <p class="psb-user-flow__description">Support opens the ticket update while audit storage is temporarily unavailable.</p>
        </header>
        <.threadline_preview theme_mode="storybook" inset>
          <TransactionLive.load_error />
        </.threadline_preview>
      </section>
    </div>
    """
  end

  defp ticket_update(id, ticket_id, captured_at, field, before, after_value) do
    {id,
     %{
       change_diff: %{
         "id" => id,
         "op" => "UPDATE",
         "table_name" => "tickets",
         "table_pk" => %{"id" => ticket_id},
         "captured_at" => captured_at,
         "field_changes" => [%{"name" => field, "before" => before, "after" => after_value}]
       }
     }}
  end

  defp translation_change do
    {id, change} = Fixtures.imported_support_timeline_change()

    {id,
     %{
       change_diff: %{
         "id" => id,
         "op" => "UPDATE",
         "table_name" => change.table_name,
         "table_pk" => Map.put(change.table_pk, "workspace_slug", "acme-enterprise-support-apac"),
         "captured_at" => change.captured_at,
         "field_changes" => [
           %{
             "name" => "translated_reply_body",
             "before" => "返送用ラベルを再発行しました。",
             "after" => "返送用ラベルを再発行し、ご登録のメールアドレスに送信しました。数分経っても届かない場合は、迷惑メールフォルダをご確認ください。"
           }
         ]
       }
     }}
  end

  defp legacy_import_change do
    id = "legacy-import-ticket-4387"

    {id,
     %{
       change_diff: %{
         "id" => id,
         "op" => "UPDATE",
         "table_name" => "tickets",
         "table_pk" => %{},
         "captured_at" => ~U[2026-05-26 12:18:00Z],
         "field_changes" => []
       }
     }}
  end
end
