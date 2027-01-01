defmodule ThreadlinePhoenixWeb.Storybook.InvestigationPreview do
  @moduledoc false
  use Phoenix.Component

  import ThreadlinePhoenixWeb.Storybook.Wrapper

  alias Threadline.OperatorSurface.UI
  alias Threadline.OperatorSurface.Live.TransactionLive
  alias Threadline.OperatorSurface.Live.TimelineLive.{Changes, Filters, Helpers, RecordLookup}
  alias ThreadlinePhoenix.Demo.Manifest
  alias ThreadlinePhoenixWeb.Storybook.Fixtures

  # The tables ReplyDock audits, as its coverage check would list them.
  @audited_tables ~w(ticket_assignments ticket_attachments ticket_replies
                     ticket_sla_deadlines ticket_tags tickets)

  # The transaction a fixture with no ID of its own belongs to.
  @transaction_id "4f8354b3-451a-49e9-b451-f397a5de6650"

  @ticket_reply_id "be1762ea-4371-406c-af82-cbbe4dd27126"

  @timeline_story "/dev/storybook/screens/timeline/several_changes_one_transaction"

  # A Timeline story is the whole screen in one situation. It passes what the
  # mounted page would have loaded, and the results are drawn under the
  # conditions `TimelineLive.render/1` uses.
  attr(:id_prefix, :string, default: "acme-timeline")
  attr(:preview_transaction_path, :string, default: nil)
  attr(:fixture, :map, default: nil)
  attr(:filters, :map, default: nil)
  attr(:changes, :list, default: nil)
  attr(:match_count, :integer, default: nil)
  attr(:older, :boolean, default: false, doc: "More changes than this page holds")
  attr(:form_error, :string, default: nil, doc: "Why the filters were not applied")
  attr(:query_error, :boolean, default: false, doc: "The changes could not be read")
  attr(:future_window_empty, :boolean, default: false)
  attr(:scoped, :boolean, default: false)
  attr(:exports_enabled, :boolean, default: false)

  def timeline(assigns) do
    transaction = assigns.fixture || Fixtures.acme_4521_transaction()

    default_filters =
      Map.put(Manifest.acme_close_timeline_filters(), "correlation_id", transaction.correlation)

    filters = assigns.filters || default_filters

    {changes, match_count} =
      cond do
        assigns.query_error -> {[], nil}
        assigns.form_error -> {[], 0}
        true -> matching_changes(assigns, transaction)
      end

    assigns =
      assigns
      |> assign(:filters, filters)
      |> assign(:changes, changes)
      |> assign(:match_count, match_count)
      |> assign(:audited_tables, @audited_tables)
      |> assign(:unknown_table?, unknown_table?(filters))
      |> assign(:record_lookup, %{table: "", record_id: "", error: nil})

    ~H"""
    <.operator_screen current={:timeline} scoped={@scoped} exports_enabled={@exports_enabled} id_prefix={@id_prefix} script>
      <Filters.timeline_command
        filters_raw={@filters}
        audited_tables={@audited_tables}
        form_error={@form_error}
        timeline_path="/audit/timeline"
        static_preview
        preview_prefix={@id_prefix}
      >
        <:lookup>
          <RecordLookup.lookup
            id={"#{@id_prefix}-lookup"}
            tables={@audited_tables}
            lookup={@record_lookup}
            editable_preview
          />
        </:lookup>
      </Filters.timeline_command>
      <section aria-label="Timeline results">
        <Filters.results_feedback
          form_error={@form_error}
          query_error={@query_error}
          timeline_path="/audit/timeline"
          filter_query={URI.encode_query(@filters)}
          empty_changes={@changes == []}
          unknown_table_attempted={not @query_error and @unknown_table?}
          filters_raw={@filters}
          audited_tables={@audited_tables}
          match_count={@match_count}
          exports_enabled={@exports_enabled}
          static_preview
        />
        <Changes.change_list
          changes={@changes}
          cursor={nil}
          base_path="/audit"
          filters_raw={@filters}
          filter_query={URI.encode_query(@filters)}
          static_preview={true}
          preview_transaction_path={@preview_transaction_path}
        />
        <UI.Page.pager
          :if={@changes != []}
          shown={length(@changes)}
          match_count={@match_count}
          has_older={@older}
          has_newer={false}
          older_event={if @older, do: "next-page"}
          newer_event={nil}
          static_preview
        />
        <Filters.results_empty
          :if={is_nil(@form_error) and not @query_error and not @older and @changes == []}
          timeline_path="/audit/timeline"
          filters_raw={@filters}
          future_window_empty={@future_window_empty}
          static_preview
        />
      </section>
    </.operator_screen>
    """
  end

  defp matching_changes(assigns, transaction) do
    changes = assigns.changes || timeline_changes(transaction)
    {changes, assigns.match_count || length(changes)}
  end

  defp unknown_table?(filters) do
    table = filters["table"]

    table not in [nil, ""] and
      Helpers.unknown_table?([table: table], %{
        schema: "public",
        error: nil,
        last_checked_at: Manifest.last_tuesday(),
        entries: Enum.map(@audited_tables, &%{coverage: :covered, table: &1})
      })
  end

  attr(:id_prefix, :string, default: "acme-transaction")
  attr(:timeline_href, :string, default: @timeline_story)
  attr(:row_history_href, :string, default: nil)
  attr(:fixture, :map, default: nil)
  attr(:scoped, :boolean, default: false)
  attr(:context_lost, :boolean, default: false, doc: "Timeline filters could not be restored")
  attr(:not_found, :boolean, default: false)
  attr(:unavailable, :boolean, default: false)

  def transaction(assigns) do
    fixture = assigns.fixture || Fixtures.acme_4521_transaction()
    rows = transaction_change_rows(fixture.changes, assigns.id_prefix, fixture_time(fixture))
    bundle = transaction_bundle(fixture, Enum.map(rows, &elem(&1, 1)))

    assigns = assign(assigns, bundle: bundle, changes: rows)

    ~H"""
    <.operator_screen current={:timeline} scoped={@scoped} id_prefix={@id_prefix} script>
      <TransactionLive.page
        id_prefix={@id_prefix}
        not_found={@not_found}
        unavailable={@unavailable}
        context_lost?={@context_lost}
        bundle={@bundle}
        changes={@changes}
        base_path={"/audit/transactions/#{@bundle.transaction.id}"}
        timeline_return_path={@timeline_href}
        static_preview
        preview_row_history_path={@row_history_href}
      />
    </.operator_screen>
    """
  end

  # What `Threadline.incident_bundle/2` would hand the Transaction page for a
  # fixture.
  defp transaction_bundle(fixture, changes) do
    actor_ref = fixture_actor_ref(fixture)

    action =
      fixture.audit_action &&
        %{
          name: fixture.audit_action,
          correlation_id: fixture.correlation,
          actor_ref: actor_ref,
          request_id: nil,
          job_id: nil,
          reason: nil
        }

    %{
      transaction: %{
        id: Map.get(fixture, :transaction_id, @transaction_id),
        occurred_at: fixture_time(fixture),
        actor_ref: actor_ref,
        action: action
      },
      action: action,
      changes: changes
    }
  end

  defp fixture_actor_ref(%{actor_ref: actor_ref}), do: actor_ref
  defp fixture_actor_ref(%{actor: "Unknown"}), do: nil
  defp fixture_actor_ref(%{actor: id}), do: %{type: :user, id: id}

  defp fixture_time(fixture), do: Map.get(fixture, :captured_at, Manifest.last_tuesday())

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
        record_id: @ticket_reply_id,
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

    transaction_id = Map.get(fixture, :transaction_id, @transaction_id)

    Enum.map(fixture.changes, fn %{table: table, operation: op} ->
      {"acme-4521-#{table}",
       %{
         transaction_id: transaction_id,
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
  def transaction_change_rows(changes, id_prefix, captured_at \\ Manifest.last_tuesday()) do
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
        Map.get_lazy(change, :table_pk, fn ->
          if change.table == "ticket_replies", do: %{"id" => @ticket_reply_id}, else: %{}
        end)

      {dom_id,
       %{
         change_diff: %{
           "id" => dom_id,
           "op" => change.operation |> Atom.to_string() |> String.upcase(),
           "table_name" => change.table,
           "table_pk" => table_pk,
           "captured_at" => captured_at,
           "field_changes" => fields
         }
       }}
    end)
  end
end
