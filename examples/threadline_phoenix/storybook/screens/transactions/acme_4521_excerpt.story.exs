defmodule ThreadlinePhoenixWeb.Storybook.Screens.Transactions.Acme4521ExcerptStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias Threadline.OperatorSurface.{Presentation, UI}
  alias ThreadlinePhoenixWeb.Storybook.Fixtures

  def doc do
    """
    Acme #4521 transaction excerpt

    This supported static excerpt belongs to `job.acme-4521-investigation`,
    `scenario.acme-4521-investigation`, and `route.transaction` at journey order 2.
    Fixture owners: `fixture-manifest-ticket`, `fixture-manifest-correlation`, and
    `fixture-seed-action`. Existing seeded owners: `proof-4521-db` and
    `proof-4521-action`. Renderer references: `source-transaction-4`,
    `source-txn-state-populated`, `proof-txn-state-populated`,
    `source-txn-state-identity`, and `proof-txn-state-identity`.

    Fixture state: one populated ordinary excerpt with a ticket-reply Insert and ticket
    Update. Audience: the documented authenticated, read-only, organization-scoped support investigator. The displayed event Actor is closer@acme.example.com. It is
    composed from shared production renderers; seeded database/action proofs and mounted
    route proofs remain separate owners.

    Transaction and reply IDs are resolved at runtime and are omitted here; the canonical correlation is the stable reference shown.

    Static composition establishes no route, authorization, query, database, clipboard,
    focus or mutation behavior, and no human comprehension.

    Source: `examples/threadline_phoenix/storybook/screens/transactions/acme_4521_excerpt.story.exs`.
    """
  end

  def render(assigns) do
    assigns =
      assigns
      |> assign(:theme, Map.get(assigns, :theme) || "dark")
      |> assign(:transaction, Fixtures.acme_4521_transaction())
      |> assign(:changes, render_changes(Fixtures.acme_4521_transaction().changes))

    ~H"""
    <.threadline_preview theme={@theme}>
      <UI.Page.page_header title="Acme #4521 Support investigation" />
      <UI.Display.card>
        <UI.Display.stack gap="section">
            <UI.Page.detail_header title="Audit Transaction">
              <:metadata key="Ticket"><%= @transaction.ticket %></:metadata>
              <:metadata key="Audit Action"><%= @transaction.audit_action %></:metadata>
              <:metadata key="Actor"><%= @transaction.actor %></:metadata>
              <:metadata key="Correlation">
                <UI.Display.ref
                  value={@transaction.correlation}
                  kind="correlation"
                  copy_label="Copy correlation id"
                />
              </:metadata>
            </UI.Page.detail_header>

            <section aria-labelledby="acme-4521-audit-changes">
              <h3 id="acme-4521-audit-changes" class="tl-detail-header__title">Audit Changes</h3>
              <UI.Display.stack gap="stack">
                <section
                  :for={change <- @changes}
                  id={"acme-4521-change-#{change.table}"}
                  class="tl-change"
                  aria-label={"#{change.operation_label} #{change.table} Audit Change"}
                >
                  <div class="tl-change__summary">
                    <div class="tl-change__meta">
                      <span class={["tl-change__op", change.operation_modifier]}><%= change.operation_label %></span>
                      <h4 class="tl-change__table"><%= change.table %></h4>
                    </div>
                  </div>

                  <UI.Display.kv class="tl-change__fields">
                    <:item :for={field <- change.fields} key={field.name}>
                      <div class="tl-diff__cell">
                        <span class="tl-diff__axis-label">Before</span>
                        <UI.Display.value
                          token={field.before_token}
                          label={"#{field.name} before value"}
                        />
                      </div>
                      <div class="tl-diff__cell">
                        <span class="tl-diff__axis-label">After</span>
                        <UI.Display.value
                          token={field.after_token}
                          label={"#{field.name} after value"}
                        />
                      </div>
                    </:item>
                  </UI.Display.kv>
                </section>
              </UI.Display.stack>
            </section>
        </UI.Display.stack>
      </UI.Display.card>
    </.threadline_preview>
    """
  end

  defp render_changes(changes) do
    Enum.map(changes, fn change ->
      fields =
        Enum.map(change.fields, fn field ->
          field
          |> Map.put(:before_token, Presentation.value_token(field.before_value))
          |> Map.put(:after_token, Presentation.value_token(field.after_value))
        end)

      change
      |> Map.put(:fields, fields)
      |> Map.put(:operation_label, Presentation.operation_label(change.operation))
      |> Map.put(:operation_modifier, Presentation.operation_modifier(change.operation))
    end)
  end
end
