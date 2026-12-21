defmodule ThreadlinePhoenixWeb.Storybook.InvestigationPreview do
  @moduledoc false
  use Phoenix.Component

  import ThreadlinePhoenixWeb.Storybook.Wrapper

  alias Threadline.OperatorSurface.UI
  alias Threadline.OperatorSurface.Live.TransactionLive
  alias Threadline.OperatorSurface.Live.TimelineLive.{Changes, Filters, Helpers, RecordLookup}
  alias ThreadlinePhoenix.Demo.Manifest
  alias ThreadlinePhoenixWeb.Storybook.Fixtures

  attr(:id_prefix, :string, default: "acme-timeline")
  attr(:preview_transaction_path, :string, default: nil)
  attr(:fixture, :map, default: nil)
  # A Timeline vignette is the whole screen in one situation. `:results` renders
  # a result set; `:empty` and `:error` render the screen's own empty and
  # read-failure states, so a story never invents a state the app cannot show.
  attr(:state, :atom, default: :results, values: [:results, :empty, :error])
  attr(:filters, :map, default: nil)
  attr(:changes, :list, default: nil)
  attr(:match_count, :integer, default: nil)

  def timeline(assigns) do
    transaction = assigns.fixture || Fixtures.acme_4521_transaction()

    default_filters =
      Map.put(Manifest.acme_close_timeline_filters(), "correlation_id", transaction.correlation)

    filters = assigns.filters || default_filters
    changes = assigns.changes || timeline_changes(transaction)

    assigns =
      assigns
      |> assign(:filters, filters)
      |> assign(:changes, changes)
      |> assign(:match_count, assigns.match_count || length(changes))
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
      <%= case @state do %>
        <% :empty -> %>
          <Filters.results_empty timeline_path="/audit/timeline" filters_raw={@filters} static_preview />
        <% :error -> %>
          <Filters.results_error timeline_path="/audit/timeline" static_preview />
        <% :results -> %>
          <Changes.change_list
            changes={@changes}
            cursor={nil}
            base_path="/audit"
            filters_raw={@filters}
            filter_query={URI.encode_query(@filters)}
            static_preview={true}
            preview_transaction_path={@preview_transaction_path}
          />
          <UI.Page.pager shown={length(@changes)} match_count={@match_count} older_event={nil} newer_event={nil} />
      <% end %>
    </.operator_screen>
    """
  end

  attr(:id_prefix, :string, default: "acme-transaction")

  attr(:timeline_href, :string,
    default: "/dev/storybook/screens/timeline/several_changes_one_transaction"
  )

  attr(:row_history_href, :string, default: nil)
  attr(:fixture, :map, default: nil)

  def transaction(assigns) do
    transaction = assigns.fixture || Fixtures.acme_4521_transaction()

    assigns =
      assigns
      |> assign(:transaction, transaction)
      |> assign(:changes, transaction_change_rows(transaction.changes, assigns.id_prefix))
      |> assign(:captured_at, Manifest.last_tuesday())
      |> assign_new(:timeline_href, fn ->
        "/dev/storybook/screens/timeline/several_changes_one_transaction"
      end)
      |> assign_new(:row_history_href, fn -> nil end)

    ~H"""
    <.operator_screen current={:timeline} scoped={true} id_prefix={@id_prefix} script>
      <.transaction_summary id={"#{@id_prefix}-summary"} fixture={@transaction} captured_at={@captured_at} timeline_href={@timeline_href} />

      <TransactionLive.change_list
          id={"#{@id_prefix}-changes-list"}
          id_prefix={@id_prefix}
          changes={@changes}
          count={length(@changes)}
          base_path="/audit"
          static_preview
          preview_row_history_path={@row_history_href}
        />
    </.operator_screen>
    """
  end

  attr(:id, :string, required: true)
  attr(:fixture, :map, required: true)
  attr(:captured_at, :any, required: true)
  attr(:timeline_href, :string, default: nil)

  def transaction_summary(assigns) do
    actor_ref = Helpers.actor_ref(%{transaction: %{actor_ref: assigns.fixture[:actor_ref]}})
    assigns = assign(assigns, :actor_ref, actor_ref)

    ~H"""
    <TransactionLive.transaction_summary
      id={@id}
      title={@fixture.ticket}
      timeline_href={@timeline_href}
      captured_at={@captured_at}
      audit_action={@fixture.audit_action}
    >
      <:actor>
        <%= case @actor_ref do %>
          <% {kind, id} -> %>
            <UI.Display.ref inline value={"#{kind}/#{id}"} kind="actor" copy_label="Copy actor ref" />
          <% nil -> %>
            {@fixture.actor}
        <% end %>
      </:actor>
      <:reference :if={@fixture.correlation} key="Request or job ID">
        <UI.Display.ref inline value={@fixture.correlation} kind="correlation" copy_label="Copy request or job ID" />
      </:reference>
      <:reference :if={@fixture[:transaction_id]} key="Transaction ID">
        <UI.Display.ref inline value={@fixture.transaction_id} kind="uuid" copy_label="Copy transaction ID" />
      </:reference>
    </TransactionLive.transaction_summary>
    """
  end

  attr(:id_prefix, :string, default: "acme-row-history")
  attr(:fixture, :map, default: nil)

  attr(:timeline_href, :string,
    default: "/dev/storybook/screens/timeline/several_changes_one_transaction"
  )

  def row_history_drawer(assigns) do
    transaction = assigns.fixture || Fixtures.acme_4521_transaction()
    reply = hd(transaction.changes)
    captured_at = Manifest.last_tuesday()
    snapshot = Map.new(reply.fields, &{&1.name, &1.after_value})

    assigns =
      assign(assigns,
        transaction: transaction,
        changes: transaction_change_rows(transaction.changes, "#{assigns.id_prefix}-context"),
        captured_at: captured_at,
        record_id: "be1762ea-4371-406c-af82-cbbe4dd27126",
        history: [%{op: :insert, captured_at: captured_at}],
        snapshot_result: {:ok, snapshot}
      )

    ~H"""
    <.operator_screen current={:timeline} scoped={true} id_prefix={@id_prefix}>
      <div class="psb-static-drawer" data-testid="static-row-history-context">
        <section id="row-history-transaction-context" class="psb-static-drawer__context" aria-label="Transaction behind row history">
          <.transaction_summary id={"#{@id_prefix}-summary"} fixture={@transaction} captured_at={@captured_at} timeline_href={@timeline_href} />

          <section aria-label="Changes in this transaction">
            <TransactionLive.change_list
              id={"#{@id_prefix}-context-changes-list"}
              id_prefix={"#{@id_prefix}-context"}
              changes={@changes}
              base_path="/audit"
              static_preview
            />
          </section>
        </section>

        <Threadline.OperatorSurface.Live.RowHistoryView.drawer
          id={"#{@id_prefix}-drawer"}
          table="ticket_replies"
          record_id={@record_id}
          history={@history}
          close_path="#investigation-step-transaction"
          history_path="/audit/timeline/records/ticket_replies/@acme-4521-ticket-reply-01/history"
          return_label="transaction"
          snapshot_invalid?={false}
          snapshot_result={@snapshot_result}
          as_of_dt={@captured_at}
          static_preview
        />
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
      {"acme-4521-#{table}",
       %{
         transaction_id: "4f8354b3-451a-49e9-b451-f397a5de6650",
         op: Atom.to_string(op),
         table_schema: "public",
         table_name: table,
         table_pk: %{},
         captured_at: Manifest.last_tuesday(),
         transaction: transaction
       }}
    end)
  end

  @doc false
  def transaction_change_rows(changes, id_prefix) do
    Enum.map(changes, fn change ->
      dom_id = "#{id_prefix}-transaction-change-#{change.table}"

      fields =
        Enum.map(change.fields, fn field ->
          field_change = %{"name" => field.name, "after" => field.after_value}

          if change.operation == :insert,
            do: field_change,
            else: Map.put(field_change, "before", field.before_value)
        end)

      table_pk =
        if change.table == "ticket_replies",
          do: %{"id" => "be1762ea-4371-406c-af82-cbbe4dd27126"},
          else: %{}

      {dom_id,
       %{
         change_diff: %{
           "id" => dom_id,
           "op" => change.operation |> Atom.to_string() |> String.upcase(),
           "table_name" => change.table,
           "table_pk" => table_pk,
           "captured_at" => Manifest.last_tuesday(),
           "field_changes" => fields
         }
       }}
    end)
  end
end
