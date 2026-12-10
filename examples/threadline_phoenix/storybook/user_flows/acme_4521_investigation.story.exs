defmodule ThreadlinePhoenixWeb.Storybook.UserFlows.Acme4521InvestigationStory do
  use PhoenixStorybook.Story, :page

  alias ThreadlinePhoenixWeb.Storybook.InvestigationPreview
  alias ThreadlinePhoenixWeb.Storybook.Fixtures

  def doc do
    "Find out who closed Acme ticket #4521 and what reply they saved."
  end

  def source_doc do
    """
    A customer asks what support told them when Acme ticket #4521 was closed. RelayDesk’s demo shortcut supplies the
    request or job ID `walk-acme-4521-close`. Timeline finds changes for that ID across all dates.
    The audit UI does not resolve the host application's ticket number into an audit query.
    This static flow mirrors the shortcut and recorded changes. Its record ID is a visual fixture.
    """
  end

  def render(assigns) do
    ~H"""
    <div class="psb-user-flow psb-investigation-flow" aria-label="Acme ticket #4521 investigation">
      <nav aria-label="Investigation steps">
        <ol class="psb-user-flow__steps">
          <li><a href="#investigation-step-relaydesk">Start in RelayDesk</a></li>
          <li><a href="#investigation-step-timeline">Find the ticket update</a></li>
          <li><a href="#investigation-step-transaction">Inspect the transaction</a></li>
          <li><a href="#investigation-step-history">Read the saved reply</a></li>
        </ol>
      </nav>

      <section id="investigation-step-relaydesk" class="psb-user-flow__step">
        <header>
          <h2 class="psb-user-flow__step-title"><a class="psb-example-anchor" href="#investigation-step-relaydesk">Start in RelayDesk</a></h2>
          <p class="psb-user-flow__description">
            A customer asks what support told them when ticket #4521 was closed.
            Under Quick links in RelayDesk, open <a href="#investigation-step-timeline">Acme ticket #4521 timeline</a>.
          </p>
        </header>
      </section>

      <section id="investigation-step-timeline" class="psb-user-flow__step">
        <header>
          <h2 class="psb-user-flow__step-title"><a class="psb-example-anchor" href="#investigation-step-timeline">Find the ticket update</a></h2>
          <p class="psb-user-flow__description">
            The shortcut opens Timeline and runs the search for you. Select the <strong>UPDATE</strong> on <code>tickets</code> to see what changed.
          </p>
        </header>
        <InvestigationPreview.timeline
          id_prefix="investigation-timeline"
          fixture={Fixtures.seeded_acme_4521_close_transaction()}
          preview_transaction_path="#investigation-step-transaction"
        />
      </section>

      <section id="investigation-step-transaction" class="psb-user-flow__step">
        <header>
          <h2 class="psb-user-flow__step-title"><a class="psb-example-anchor" href="#investigation-step-transaction">Inspect the transaction</a></h2>
          <p class="psb-user-flow__description">
            Check <strong>Actor</strong> to see who closed the ticket. Under <strong>2 audit changes</strong>,
            you’ll see the saved reply and the ticket status change from <strong>open</strong> to <strong>closed</strong>.
            Select <strong>Row history</strong> on the reply to see what was saved.
          </p>
        </header>
        <InvestigationPreview.transaction
          id_prefix="investigation-transaction"
          fixture={Fixtures.seeded_acme_4521_close_transaction()}
          timeline_href="#investigation-step-timeline"
          row_history_href="#investigation-step-history"
        />
      </section>

      <section id="investigation-step-history" class="psb-user-flow__step">
        <header>
          <h2 class="psb-user-flow__step-title"><a class="psb-example-anchor" href="#investigation-step-history">Read the saved reply</a></h2>
          <p class="psb-user-flow__description">
            In <strong>Snapshot</strong>, read the <code>body</code> field to see what support wrote.
            To confirm the customer received it, check the email delivery records.
          </p>
        </header>
        <InvestigationPreview.row_history_drawer id_prefix="investigation-history" fixture={Fixtures.seeded_acme_4521_close_transaction()} timeline_href="#investigation-step-timeline" />
      </section>
    </div>
    """
  end
end
