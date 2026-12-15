defmodule ThreadlinePhoenixWeb.Storybook.Sections.TransactionSummaryStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper

  alias Threadline.OperatorSurface.Live.TransactionLive
  alias Threadline.OperatorSurface.Script
  alias ThreadlinePhoenixWeb.Storybook.{Fixtures, InvestigationPreview}

  def doc,
    do:
      "See who made the changes, when they were captured, and how to find the transaction again."

  def render(assigns) do
    ordinary = Fixtures.seeded_acme_4521_close_transaction()
    imported = Fixtures.imported_support_timeline_change() |> elem(1)

    cases = [
      %{
        id: "ticket-reply",
        title: "Support replies and closes a ticket",
        fixture: ordinary,
        captured_at: ~U[2026-05-26 14:30:00Z]
      },
      %{
        id: "integer-actor-id",
        title: "Support agent with an integer user ID",
        fixture: %{
          ticket: "Northwind ticket #4817",
          actor_ref: %{type: :user, id: 8_431_905_117},
          audit_action: "ticket_assigned",
          correlation: "northwind-4817-assign",
          transaction_id: "907d6936-9ba4-4768-b7c4-3a1af474d05e"
        },
        captured_at: ~U[2026-05-26 14:36:18Z]
      },
      %{
        id: "capture-only",
        title: "Carrier scan captured without an application action",
        fixture: %{
          ticket: "Shipment PX-8012",
          actor: "Unknown",
          audit_action: nil,
          correlation: nil,
          transaction_id: "a72175c1-2578-4df3-9604-2090aea04224"
        },
        captured_at: ~U[2026-05-26 15:12:04Z]
      },
      %{
        id: "long-references",
        title: "Translation import with long identifiers",
        fixture: %{
          ticket: "Acme reply translations for 東京 support",
          actor: imported.transaction.actor_ref.id,
          audit_action: "customer_support_ticket_reply_translations.import_completed",
          correlation: imported.transaction.action.correlation_id,
          transaction_id: imported.transaction_id
        },
        captured_at: imported.captured_at
      }
    ]

    assigns = assign(assigns, :cases, cases)

    ~H"""
    <div class="psb-user-flow">
      <nav aria-label="Transaction summary examples">
        <ul class="psb-user-flow__steps psb-user-flow__examples" role="list">
          <li :for={example <- @cases}><a href={"##{example.id}"}>{example.title}</a></li>
          <li><a href="#transaction-unavailable">Transaction unavailable</a></li>
        </ul>
      </nav>

      <section :for={example <- @cases} id={example.id} class="psb-user-flow__step">
        <h2 class="psb-user-flow__step-title">
          <a class="psb-example-anchor" href={"##{example.id}"}>{example.title}</a>
        </h2>
        <.threadline_preview theme_mode="storybook" class="tl-storybook-transaction-summary" inset>
          <Script.js />
          <InvestigationPreview.transaction_summary id={"#{example.id}-summary"} fixture={example.fixture} captured_at={example.captured_at} />
        </.threadline_preview>
      </section>

      <section id="transaction-unavailable" class="psb-user-flow__step">
        <header>
          <h2 class="psb-user-flow__step-title">
            <a class="psb-example-anchor" href="#transaction-unavailable">Transaction unavailable</a>
          </h2>
          <p class="psb-user-flow__description">Support opens the ticket transaction while audit storage is temporarily unavailable.</p>
        </header>
        <.threadline_preview theme_mode="storybook" inset>
          <TransactionLive.load_error timeline_path="/dev/storybook/screens/timeline" />
        </.threadline_preview>
      </section>
    </div>
    """
  end
end
