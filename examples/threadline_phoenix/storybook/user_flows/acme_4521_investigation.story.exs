defmodule ThreadlinePhoenixWeb.Storybook.UserFlows.Acme4521InvestigationStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.InvestigationPreview

  def doc do
    "A shopper’s ticket closed before their return label arrived. Find who closed ReplyDock ticket #4521 and what they told the shopper."
  end

  def source_doc do
    """
    A shopper says their ticket was closed before their return label arrived. You’re reviewing
    ticket #4521 in ReplyDock, a fictional inbox for customer support teams. Find who closed
    the ticket and what they told the shopper. The static ReplyDock preview uses illustrative
    values, including `req_4521_reply_and_close`; it is separate from the mounted Acme seed's
    `walk-acme-4521-close` correlation and performs no lookup or database read.
    """
  end

  def render(assigns) do
    ~H"""
    <div class="psb-user-flow psb-investigation-flow" aria-label="Missing return label investigation">
      <nav aria-label="Investigation steps">
        <ol class="psb-user-flow__steps">
          <li><a href="#investigation-step-timeline">Search Timeline</a></li>
          <li><a href="#investigation-step-transaction">Inspect the transaction</a></li>
          <li><a href="#investigation-step-history">Check the reply history</a></li>
        </ol>
      </nav>

      <section id="investigation-step-timeline" class="psb-user-flow__step">
        <header>
          <h2 class="psb-user-flow__step-title">Search Timeline</h2>
          <p class="psb-user-flow__description">
            Search Timeline using the ticket’s correlation ID. The reply and ticket update were recorded together.
          </p>
        </header>
        <InvestigationPreview.timeline id_prefix="investigation-timeline" />
      </section>

      <section id="investigation-step-transaction" class="psb-user-flow__step">
        <header>
          <h2 class="psb-user-flow__step-title">Inspect the transaction</h2>
          <p class="psb-user-flow__description">
            Verify that support agent Maya Chen recorded the reply and closed the ticket in the same transaction.
          </p>
        </header>
        <InvestigationPreview.transaction id_prefix="investigation-transaction" />
      </section>

      <section id="investigation-step-history" class="psb-user-flow__step">
        <header>
          <h2 class="psb-user-flow__step-title">Check the reply history</h2>
          <p class="psb-user-flow__description">
            Read the reply Maya saved. She told the shopper she’d sent a new label. The reply
            records what she said, while email delivery would need its own evidence.
          </p>
        </header>
        <InvestigationPreview.row_history_drawer id_prefix="investigation-history" />
      </section>
    </div>
    """
  end
end
