defmodule ThreadlinePhoenixWeb.Storybook.InvestigationPreview do
  @moduledoc false
  use Phoenix.Component

  import ThreadlinePhoenixWeb.Storybook.Wrapper

  alias Threadline.OperatorSurface.{Presentation, UI}
  alias Threadline.OperatorSurface.Live.TransactionLive
  alias Threadline.OperatorSurface.Live.TimelineLive.{Changes, Filters, RecordLookup}
  alias ThreadlinePhoenix.Demo.Manifest
  alias ThreadlinePhoenixWeb.Storybook.Fixtures

  attr(:id_prefix, :string, default: "acme-timeline")

  def timeline(assigns) do
    transaction = Fixtures.acme_4521_transaction()

    filters = %{
      "from" => "2026-05-26T00:00",
      "to" => "2026-05-28T00:00",
      "correlation_id" => transaction.correlation
    }

    assigns =
      assigns
      |> assign(:filters, filters)
      |> assign(:changes, timeline_changes(transaction))
      |> assign(:record_tables, ["ticket_replies", "tickets"])
      |> assign(:record_lookup, %{table: "", record_id: "", error: nil})

    ~H"""
    <.operator_screen current={:timeline} scoped={true} id_prefix={@id_prefix} script>
      <Filters.timeline_command
        filters_raw={@filters}
        audited_tables={@record_tables}
        timeline_path="/audit/timeline"
        static_preview
        preview_prefix={@id_prefix}
      >
        <:lookup>
          <RecordLookup.lookup
            id={"#{@id_prefix}-lookup"}
            tables={@record_tables}
            lookup={@record_lookup}
            editable_preview
          />
        </:lookup>
      </Filters.timeline_command>
      <Changes.change_list
        changes={@changes}
        cursor={nil}
        base_path="/audit"
        timeline_path="/audit/timeline"
        schemas={%{}}
        filters_raw={@filters}
        filter_query={URI.encode_query(@filters)}
        static_preview={true}
      />
      <UI.Page.pager shown={length(@changes)} match_count={length(@changes)} older_event={nil} newer_event={nil} />
    </.operator_screen>
    """
  end

  attr(:id_prefix, :string, default: "acme-transaction")

  def transaction(assigns) do
    transaction = Fixtures.acme_4521_transaction()

    assigns =
      assigns
      |> assign(:transaction, transaction)
      |> assign(:changes, render_changes(transaction.changes))
      |> assign(:captured_at, Manifest.last_tuesday())

    ~H"""
    <.operator_screen current={:timeline} scoped={true} id_prefix={@id_prefix} script>
      <UI.Page.page_header
        title="Transaction"
        breadcrumbs={[
          %{label: "Timeline"},
          %{label: "Transaction"}
        ]}
      >
        <:lede>Changes captured together in one database transaction.</:lede>
      </UI.Page.page_header>

      <UI.Page.detail_header title={@transaction.ticket}>
        <:metadata key="Audit action">{@transaction.audit_action}</:metadata>
        <:metadata key="Actor">{@transaction.actor}</:metadata>
        <:metadata key="Correlation ID">
          <UI.Display.ref inline
            value={@transaction.correlation}
            kind="correlation"
            copy_label="Copy correlation id"
          />
        </:metadata>
        <:metadata key="Captured"><time datetime={Presentation.exact_time(@captured_at)}>{@captured_at |> Presentation.human_time()}</time></:metadata>
        <:metadata key="Changes">{length(@changes)}</:metadata>
      </UI.Page.detail_header>

      <section class="tl-transaction" aria-labelledby={"#{@id_prefix}-changes-title"}>
        <h2 id={"#{@id_prefix}-changes-title"} class="tl-detail-header__title">Audit changes</h2>
        <div class="tl-change-list">
          <article
            :for={change <- @changes}
            id={"#{@id_prefix}-change-#{change.table}"}
            class="tl-change"
          >
            <div class="tl-change__summary">
              <div class="tl-change__meta">
                <span class={["tl-change__op", change.operation_modifier]}>{change.operation_label}</span>
                <h3 class="tl-change__table">{change.table}</h3>
              </div>
            </div>
            <div class="tl-change__fields tl-diff">
              <TransactionLive.field_comparison
                :for={field <- change.fields}
                name={field.name}
                before={if change.operation != :insert, do: field.before_token}
                after_value={field.after_token}
              />
            </div>
          </article>
        </div>
      </section>
    </.operator_screen>
    """
  end

  attr(:id_prefix, :string, default: "acme-row-history")

  def row_history_drawer(assigns) do
    transaction = Fixtures.acme_4521_transaction()
    [reply | _] = transaction.changes
    [body, internal_note] = reply.fields

    assigns =
      assign(assigns,
        captured_at: Manifest.last_tuesday(),
        transaction: transaction,
        body: body.after_value,
        internal_note: internal_note.after_value
      )

    ~H"""
    <.operator_screen current={:timeline} scoped={true} id_prefix={@id_prefix}>
      <UI.Page.page_header
        title="Transaction"
        breadcrumbs={[
          %{label: "Timeline"},
          %{label: "Transaction"}
        ]}
      >
        <:lede>Changes captured together in one database transaction.</:lede>
      </UI.Page.page_header>

      <UI.Page.detail_header title={@transaction.ticket}>
        <:metadata key="Audit action">{@transaction.audit_action}</:metadata>
        <:metadata key="Actor">{@transaction.actor}</:metadata>
        <:metadata key="Correlation ID"><code>{@transaction.correlation}</code></:metadata>
      </UI.Page.detail_header>

      <div class="psb-static-drawer">
        <UI.Overlay.drawer
          id={"#{@id_prefix}-drawer"}
          class="tl-row-history-drawer"
          data-testid="row-history-drawer"
        >
          <div class="tl-subview__header">
            <div>
              <h2 id={"#{@id_prefix}-title"} class="tl-subview__title">
                Row history: ticket_replies
              </h2>
              <p id={"#{@id_prefix}-description"} class="tl-modal__body">
                Inspect the captured reply and its redacted internal note.
              </p>
            </div>
          </div>

          <div class="tl-subview__content">
            <section class="tl-subview__panel" aria-labelledby={"#{@id_prefix}-timeline-title"}>
              <h3 id={"#{@id_prefix}-timeline-title"} class="tl-subview__panel-title">Row timeline</h3>
              <ol class="tl-subview__timeline">
                <li>
                  <span class="tl-change__op">Insert</span>
                  <time datetime={Presentation.exact_time(@captured_at)}>{Presentation.human_time(@captured_at)}</time>
                </li>
              </ol>
            </section>

            <section class="tl-subview__panel" aria-labelledby={"#{@id_prefix}-snapshot-title"}>
              <h3 id={"#{@id_prefix}-snapshot-title"} class="tl-subview__panel-title">Captured reply</h3>
              <UI.Display.kv>
                <:item key="Body">{@body}</:item>
                <:item key="Internal note">{@internal_note}</:item>
              </UI.Display.kv>
            </section>
          </div>
        </UI.Overlay.drawer>
      </div>
    </.operator_screen>
    """
  end

  def timeline_changes(fixture) do
    transaction = %{
      actor_ref: %{type: "user", id: fixture.actor},
      action: %{correlation_id: fixture.correlation}
    }

    Enum.map(fixture.changes, fn %{table: table, operation: op} ->
      {"replydock-4521-#{table}",
       %{
         op: Atom.to_string(op),
         table_schema: "public",
         table_name: table,
         table_pk: %{},
         captured_at: Manifest.last_tuesday(),
         transaction: transaction
       }}
    end)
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
