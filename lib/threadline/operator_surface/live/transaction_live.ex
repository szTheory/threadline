if Code.ensure_loaded?(Phoenix.LiveView) do
  defmodule Threadline.OperatorSurface.Live.TransactionLive do
    @moduledoc false
    use Phoenix.LiveView
    alias Phoenix.LiveView.JS

    # This page declares its own form policy, so a change that adds a form control
    # fails the guard in the same diff. See
    # test/threadline/operator_surface/ui_form_policy_contract_test.exs.
    Module.register_attribute(__MODULE__, :ui_form_policy, persist: true)
    @ui_form_policy :formless

    import Threadline.OperatorSurface.Live.TransactionLive.Helpers

    alias Threadline.OperatorSurface.Live.TimelineLive.Helpers
    alias Threadline.OperatorSurface.Presentation
    alias Threadline.OperatorSurface.UI
    alias Threadline.Query.FilterParams

    def mount(%{"id" => id}, _session, socket) do
      repo =
        socket.assigns[:threadline_repo] || Application.get_env(:threadline, :ecto_repos) |> hd()

      try do
        case Threadline.incident_bundle(id,
               repo: repo,
               scope: socket.assigns[:threadline_scope],
               scope_query_fn: socket.assigns[:threadline_scope_query_fn]
             ) do
          {:error, :not_found} ->
            {:ok, socket |> assign(:not_found, true) |> assign(:unavailable, false)}

          {:ok, bundle} ->
            {:ok,
             socket
             |> assign(:threadline_repo, repo)
             |> assign(:not_found, false)
             |> assign(:unavailable, false)
             |> assign(:bundle, bundle)
             |> stream_configure(:changes,
               dom_id: fn change -> "change-#{change.change_diff["id"]}" end
             )
             |> stream(:changes, bundle.changes)}
        end
      rescue
        _error in DBConnection.ConnectionError ->
          {:ok,
           socket
           |> assign(:threadline_repo, repo)
           |> assign(:not_found, false)
           |> assign(:unavailable, true)
           |> assign(:failed_id, id)}
      end
    end

    def handle_params(params, uri, socket) do
      uri_parsed = URI.parse(uri)

      {context_state, retained_query} =
        Helpers.retained_timeline_context(safe_decode_query(uri_parsed.query || ""))

      timeline_context_query = if context_state == :timeline, do: retained_query, else: nil
      # Extract base path up to /transactions/:id
      base_path =
        case Regex.run(~r/(.*\/transactions\/[^\/]+)/, uri_parsed.path) do
          [_, path] -> path
          _ -> uri_parsed.path
        end

      socket =
        socket
        |> assign(:base_path, base_path)
        |> assign(:timeline_context_query, timeline_context_query)
        |> assign(:context_lost?, context_state == :lost)
        |> assign(
          :timeline_return_path,
          timeline_return_path(surface_root(base_path), timeline_context_query)
        )
        |> assign(
          :transaction_return_path,
          transaction_return_path(base_path, timeline_context_query)
        )

      if socket.assigns.live_action == :history do
        table = params["table"]
        record_id = params["record_id"]

        {as_of, snapshot_invalid?} = snapshot_request(params["as_of"])

        return_focus_id =
          if socket.assigns[:show_history] == true and socket.assigns[:history_focus_id] do
            socket.assigns.history_focus_id
          else
            row_history_focus_id(table, record_id, as_of)
          end

        {:noreply,
         assign(socket,
           show_history: true,
           history_table: table,
           history_record_id: record_id,
           history_as_of: as_of,
           history_snapshot_invalid?: snapshot_invalid?,
           history_focus_id: return_focus_id,
           history_focus_return_id: nil
         )}
      else
        return_focus_id = socket.assigns[:history_focus_id]

        {:noreply,
         assign(socket,
           show_history: false,
           history_table: nil,
           history_record_id: nil,
           history_as_of: nil,
           history_snapshot_invalid?: false,
           history_focus_id: nil,
           history_focus_return_id: return_focus_id
         )}
      end
    end

    defp snapshot_request(value) when value in [nil, ""], do: {nil, false}

    defp snapshot_request(value) when is_binary(value) do
      case DateTime.from_iso8601(value) do
        {:ok, dt, _offset} -> {dt, false}
        _ -> {nil, true}
      end
    end

    defp snapshot_request(_), do: {nil, true}

    def render(assigns) do
      ~H"""
      <UI.Page.shell
        theme={@threadline_theme}
        time={@threadline_time}
        coverage={@threadline_coverage}
        base_path={surface_root(@base_path)}
        error={@threadline_coverage_error}
        coverage_enabled={@threadline_coverage_enabled}
        policy_enabled={@threadline_policy_enabled}
        evidence_enabled={@threadline_evidence_enabled}
        exports_enabled={@threadline_exports_enabled}
        current={:timeline}
        scoped={not is_nil(assigns[:threadline_scope])}
        scope={assigns[:threadline_scope]}
        script
        main_class="tl-page tl-container"
      >
        <.page
          not_found={@not_found}
          unavailable={@unavailable}
          context_lost?={assigns[:context_lost?] == true and @live_action != :history}
          bundle={if @not_found or @unavailable, do: nil, else: @bundle}
          changes={if @not_found or @unavailable, do: [], else: @streams.changes}
          base_path={@base_path}
          timeline_context_query={@timeline_context_query}
          timeline_return_path={@timeline_return_path}
          transaction_return_path={@transaction_return_path}
        />
        <%= if @show_history and not @not_found and not @unavailable do %>
          <.live_component
            module={Threadline.OperatorSurface.Live.RowHistoryComponent}
            id="row-history"
            table={@history_table}
            record_id={@history_record_id}
            as_of={@history_as_of}
            snapshot_invalid?={@history_snapshot_invalid?}
            base_path={@base_path}
            close_path={@transaction_return_path}
            return_label="transaction"
            context_lost?={assigns[:context_lost?] || false}
            history_path={history_path(@base_path, @history_table, @history_record_id, @timeline_context_query)}
            threadline_schemas={@threadline_schemas}
            repo={@threadline_repo}
            scope={@threadline_scope}
            scope_query_fn={@threadline_scope_query_fn}
          />
        <% end %>
        <div
          :if={@history_focus_return_id}
          id="row-history-focus-return"
          class="hidden"
          aria-hidden="true"
          phx-mounted={JS.focus(to: "##{@history_focus_return_id}") |> JS.push("clear_history_focus_return")}
        />
      </UI.Page.shell>
      """
    end

    @doc false
    # Everything under the header bar, apart from row history. Storybook draws
    # the screen with this, so its stories cannot drift from the mounted page.
    attr(:not_found, :boolean, default: false)
    attr(:unavailable, :boolean, default: false)
    attr(:context_lost?, :boolean, default: false)
    attr(:bundle, :map, default: nil, doc: "nil when not found or unavailable")
    attr(:changes, :any, default: [], doc: "`{dom id, change}` pairs, or the stream of them")
    attr(:base_path, :string, required: true)
    attr(:timeline_context_query, :string, default: nil)
    attr(:timeline_return_path, :string, required: true)
    attr(:transaction_return_path, :string, default: nil)
    attr(:static_preview, :boolean, default: false)
    attr(:preview_row_history_path, :string, default: nil)
    attr(:id_prefix, :string, default: "", doc: "Keeps ids apart when one page draws several")

    def page(assigns) do
      ~H"""
      <UI.Display.alert :if={@context_lost?} variant="warning" data-testid="timeline-context-loss">
        Some Timeline filters could not be restored. Return to Timeline to choose filters before continuing.
      </UI.Display.alert>
      <%= if @not_found do %>
        <.transaction_not_found timeline_return_path={@timeline_return_path} />
      <% else %>
        <%= if @unavailable do %>
          <div class="tl-transaction tl-short-content">
            <UI.Page.page_header
              title="Transaction"
              breadcrumbs={[
              %{label: "Timeline", href: @timeline_return_path},
                %{label: "Transaction"}
              ]}
            >
              <:lede>Changes captured together in one database transaction. Open row history when you need the record state before or after this moment.</:lede>
            </UI.Page.page_header>

            <.load_error retry_path={@transaction_return_path} timeline_path={@timeline_return_path} static_preview={@static_preview} />
          </div>
        <% else %>
          <.transaction_header
            bundle={@bundle}
            base_path={@base_path}
            timeline_context_query={@timeline_context_query}
            timeline_return_path={@timeline_return_path}
            static_preview={@static_preview}
            id_prefix={@id_prefix}
          />

          <%= if Enum.empty?(@bundle.changes) do %>
            <UI.Data.empty_state variant="no_data" role="status" icon={:history}>
              <:title>No row-level changes captured</:title>
              A database transaction was found, but row-level changes were not captured.
              Check audit readiness for this table, then return to Timeline.
              <:actions>
                <.link navigate={@timeline_return_path} class="tl-button tl-button--secondary">
                  <Threadline.OperatorSurface.Components.Icon.icon name={:arrow_left} class="tl-button__icon" />
                  Open timeline
                </.link>
              </:actions>
            </UI.Data.empty_state>
          <% else %>
            <.change_list
              id={prefixed(@id_prefix, "changes-list")}
              id_prefix={@id_prefix}
              changes={@changes}
              all_changes={@bundle.changes}
              count={length(@bundle.changes)}
              base_path={@base_path}
              timeline_context_query={@timeline_context_query}
              static_preview={@static_preview}
              preview_row_history_path={@preview_row_history_path}
            />
          <% end %>
        <% end %>
      <% end %>
      """
    end

    defp prefixed("", id), do: id
    defp prefixed(prefix, id), do: prefix <> "-" <> id

    @doc false
    attr(:retry_path, :string, default: nil)
    attr(:timeline_path, :string, default: nil)
    attr(:static_preview, :boolean, default: false)

    def load_error(assigns) do
      ~H"""
      <UI.Data.error_state>
        <:title>Transaction details unavailable</:title>
        The transaction could not be loaded.<%= if @static_preview or (@retry_path && @timeline_path), do: " Retry or return to Timeline." %>
        <:actions :if={@static_preview || @retry_path || @timeline_path}>
          <.link :if={@static_preview || @retry_path} href={@retry_path || "#"} inert={@static_preview and is_nil(@retry_path)} class="tl-button tl-button--secondary">
            Retry
          </.link>
          <.link :if={@static_preview || @timeline_path} navigate={@timeline_path || "#"} inert={@static_preview and is_nil(@timeline_path)} class="tl-button tl-button--secondary">
            Open timeline
          </.link>
        </:actions>
      </UI.Data.error_state>
      """
    end

    attr(:timeline_return_path, :string, required: true)

    defp transaction_not_found(assigns) do
      ~H"""
          <div class="tl-transaction tl-short-content">
            <UI.Page.page_header
              title="Transaction"
              breadcrumbs={[
                %{label: "Timeline", href: @timeline_return_path},
                %{label: "Transaction"}
              ]}
            >
              <:lede>Changes captured together in one database transaction. Open row history when you need the record state before or after this moment.</:lede>
            </UI.Page.page_header>

            <UI.Data.error_state>
              <:title>Transaction not found</:title>
              No transaction is available at this ID. It may not exist or may be outside the records available to your current scope.
              Return to Timeline and check the transaction id.
              <:actions>
                <.link navigate={@timeline_return_path} class="tl-button tl-button--secondary">
                  <Threadline.OperatorSurface.Components.Icon.icon name={:arrow_left} class="tl-button__icon" />
                  Open timeline
                </.link>
              </:actions>
            </UI.Data.error_state>
          </div>
      """
    end

    attr(:bundle, :map, required: true)
    attr(:base_path, :string, default: nil)
    attr(:timeline_context_query, :string, default: nil)
    attr(:timeline_return_path, :string, required: true)
    attr(:static_preview, :boolean, default: false)
    attr(:id_prefix, :string, default: "")

    defp transaction_header(assigns) do
      ~H"""
      <.transaction_summary
        id={prefixed(@id_prefix, "transaction-summary")}
        title="Transaction"
        timeline_href={@timeline_return_path}
        captured_at={transaction_time(@bundle.transaction)}
        audit_action={transaction_action_label(@bundle.transaction)}
      >
        <:actor>
          <%= case Helpers.actor_ref(%{transaction: @bundle.transaction}) do %>
          <% {kind, id} when is_binary(id) -> %>
            <UI.Display.ref value={"#{kind}/#{id}"} kind="actor" copy_label="Copy actor ref" inline />
            <a
              :if={path = transaction_actor_path(surface_root(@base_path), @bundle.transaction)}
              href={path}
              inert={@static_preview}
              class="tl-link tl-link--deep"
              title="View actor activity"
            >Actor timeline</a>
          <% {"anonymous", nil} -> %>
            Anonymous
          <% _ -> %>
            Unknown
          <% end %>
        </:actor>
        <:reference :if={transaction_correlation_value(@bundle.transaction)} key="Request or job ID">
          <% correlation_id = transaction_correlation_value(@bundle.transaction) %>
          <UI.Display.ref
            value={correlation_id}
            kind="correlation"
            copy_label="Copy request or job ID"
            class="tl-transaction__correlation"
            inline
          />
          <a href={timeline_correlation_path(surface_root(@base_path), correlation_id, @timeline_context_query)} inert={@static_preview} class="tl-link tl-link--deep" title="View changes with this request or job ID in Timeline">
            <Threadline.OperatorSurface.Components.Icon.icon name={:arrow_right} class="tl-button__icon" />
            Open timeline
          </a>
        </:reference>
        <:reference key="Transaction id">
          <UI.Display.ref value={@bundle.transaction.id} kind="uuid" copy_label="Copy transaction id" inline />
        </:reference>
        <:reference :if={action_actor_label(@bundle.action)} key="Action actor">
          <%= action_actor_label(@bundle.action) %>
        </:reference>
        <:reference :if={action_request_id(@bundle.action)} key="Request ID">
          <UI.Display.ref value={action_request_id(@bundle.action)} kind="correlation" copy_label="Copy request id" inline />
        </:reference>
        <:reference :if={action_job_id(@bundle.action)} key="Job ID">
          <UI.Display.ref value={action_job_id(@bundle.action)} kind="correlation" copy_label="Copy job id" inline />
        </:reference>
        <:reference :if={action_reason(@bundle.action)} key="Recorded reason">
          <%= action_reason(@bundle.action) %>
        </:reference>
        <:reference key="Tables"><%= transaction_table_count(@bundle.changes) %></:reference>
      </.transaction_summary>
      """
    end

    @doc false
    attr(:id, :string, required: true)
    attr(:title, :string, required: true)
    attr(:timeline_href, :string, default: nil)
    attr(:captured_at, :any, default: nil)
    attr(:audit_action, :string, default: nil)
    slot(:actor, required: true)

    slot :reference do
      attr(:key, :string, required: true)
    end

    def transaction_summary(assigns) do
      crumbs =
        if assigns.timeline_href do
          [%{label: "Timeline", href: assigns.timeline_href}, %{label: "Transaction"}]
        else
          []
        end

      assigns = assign(assigns, :crumbs, crumbs)

      ~H"""
      <section id={@id} class="tl-transaction-summary tl-transaction__detail-header" aria-label="Transaction summary">
        <UI.Page.page_header title={@title} breadcrumbs={@crumbs} />

        <dl class="tl-transaction-summary__facts">
          <div>
            <dt>Actor</dt>
            <dd>{render_slot(@actor)}</dd>
          </div>
          <div :if={@captured_at}>
            <dt>Captured</dt>
            <dd>
              <% exact_time = Presentation.exact_time(@captured_at) %>
              <% display_time = Presentation.human_time(@captured_at) %>
              <UI.Overlay.tooltip id={"#{@id}-captured-exact"}>
                <:trigger :let={tooltip_id}>
                  <UI.Display.inline_copy
                    value={exact_time}
                    label={"Copy exact captured time for #{display_time}"}
                    class="tl-transaction-summary__time"
                    hint=""
                    aria-describedby={tooltip_id}
                  >
                    <time datetime={exact_time}>{display_time}</time>
                  </UI.Display.inline_copy>
                </:trigger>
                {exact_time}
              </UI.Overlay.tooltip>
            </dd>
          </div>
          <div :if={@audit_action}>
            <dt>Audit action</dt>
            <dd><code>{@audit_action}</code></dd>
          </div>
        </dl>

        <dl :if={@reference != []} class="tl-transaction-summary__references" aria-label="Transaction references">
          <div :for={reference <- @reference}>
            <dt>{reference.key}</dt>
            <dd>{render_slot(reference)}</dd>
          </div>
        </dl>
      </section>
      """
    end

    @doc false
    attr(:name, :string, required: true)
    attr(:before, :map, default: nil)
    attr(:after_value, :map, required: true)
    attr(:copy, :boolean, default: false)
    attr(:id_scope, :string, default: nil)

    def field_comparison(assigns) do
      ~H"""
      <div class={["tl-change__field tl-diff__row", @before && "tl-diff__row--comparison"]}>
        <span class="tl-change__field-name">{@name}</span>
        <div class="tl-diff__values">
          <%= if @before do %>
            <.comparison_value name={@name} axis="Before" token={@before} copy={@copy} show_axis id_scope={@id_scope} />
          <% end %>
          <.comparison_value name={@name} axis="After" token={@after_value} copy={@copy} show_axis={not is_nil(@before)} id_scope={@id_scope} />
        </div>
      </div>
      """
    end

    attr(:name, :string, required: true)
    attr(:axis, :string, required: true)
    attr(:token, :map, required: true)
    attr(:copy, :boolean, required: true)
    attr(:show_axis, :boolean, required: true)
    attr(:id_scope, :string, default: nil)

    defp comparison_value(assigns) do
      assigns =
        assign(assigns,
          label: "#{assigns.name} #{String.downcase(assigns.axis)} value",
          copy_value: if(assigns.copy, do: Presentation.copyable_value(assigns.token))
        )

      ~H"""
      <div class={["tl-diff__cell", @show_axis && "tl-diff__cell--comparison"]}>
        <span :if={@show_axis} class="tl-diff__axis-label">{@axis}</span>
        <div class="tl-diff__value">
          <UI.Display.value token={@token} label={@label} copy_value={@copy_value} id_scope={@id_scope} />
        </div>
      </div>
      """
    end

    attr(:changes, :any, required: true)
    attr(:all_changes, :list, default: nil)
    attr(:count, :integer, default: nil)
    attr(:base_path, :string, default: nil)
    attr(:timeline_context_query, :string, default: nil)
    attr(:static_preview, :boolean, default: false)
    attr(:preview_row_history_path, :string, default: nil)
    attr(:id, :string, default: "changes-list")
    attr(:id_prefix, :string, default: "")

    def change_list(assigns) do
      changes = assigns.all_changes || Enum.map(assigns.changes, &elem(&1, 1))

      assigns =
        assign(assigns,
          table_counts: Enum.frequencies_by(changes, & &1.change_diff["table_name"]),
          minute_counts: Enum.frequencies_by(changes, &change_minute/1)
        )

      ~H"""
          <section class="tl-transaction__changes" aria-labelledby={if @count, do: "#{@id}-title"}>
            <h2 :if={@count} id={"#{@id}-title"} class="tl-transaction__changes-title">
              {@count} {if @count == 1, do: "audit change", else: "audit changes"}
            </h2>
            <div
              id={@id}
              phx-update={unless @static_preview, do: "stream"}
              phx-viewport-top={unless @static_preview, do: "prev-page"}
              phx-viewport-bottom={unless @static_preview, do: "next-page"}
              class="tl-transaction-change-list"
            >
              <div :for={{dom_id, change} <- @changes} id={dom_id} class="tl-change" data-testid="transaction-change-row">
                <% table = change.change_diff["table_name"] %>
                <% captured_at = change.change_diff["captured_at"] %>
                <% exact_time = change_datetime(captured_at) %>
                <% row_history_path =
                  if @static_preview,
                    do: Helpers.routeable_row_ref(change) && (@preview_row_history_path || "#"),
                    else: change_history_path(@base_path, change, @timeline_context_query) %>
                <% record_key =
                  if is_nil(row_history_path) || @table_counts[table] > 1,
                    do: transaction_record_key(change) %>
                <div class="tl-change__summary">
                  <h3 id={"#{dom_id}-heading"} class="tl-change__heading">
                    {change_verb(change.change_diff["op"])} <span class="tl-change__table">{table}</span>
                  </h3>
                  <UI.Display.inline_copy
                    :if={exact_time != ""}
                    value={exact_time}
                    label={"Copy exact change time, #{exact_time}"}
                    class="tl-change__time"
                  >
                    <time id={"#{dom_id}-captured"} datetime={exact_time} title={exact_time}>
                      {if @minute_counts[change_minute(change)] > 1, do: exact_time, else: change_time(captured_at)}
                    </time>
                  </UI.Display.inline_copy>
                  <%= if record_key do %>
                    <% {label, value, copy_label} = record_key %>
                    <div id={"#{dom_id}-record"} class="tl-meta tl-change__record">
                      <span>{label}</span>
                      <UI.Display.ref value={value} kind="uuid" copy_label={copy_label} inline />
                    </div>
                  <% end %>
                </div>
                <div class="tl-change__fields tl-diff">
                  <%= if normalized_fields(change) == [] do %>
                    <% {title, body} = no_fields_message(change.change_diff["op"], row_history_path) %>
                    <div class="tl-empty">
                      <h3 class="tl-empty__title">{title}</h3>
                      <p class="tl-empty__body">{body}</p>
                    </div>
                  <% else %>
                    <%= for field <- normalized_fields(change) do %>
                      <.field_comparison
                        name={field["name"]}
                        before={if has_before_axis?(field), do: Presentation.change_value_token(field, :before)}
                        after_value={Presentation.change_value_token(field, :after)}
                        copy
                        id_scope={"#{dom_id}-#{field["name"]}"}
                      />
                    <% end %>
                  <% end %>
                </div>
                <UI.Actions.link
                  :if={row_history_path}
                  patch={unless @static_preview, do: row_history_path}
                  href={if @static_preview, do: row_history_path}
                  phx-click={unless @static_preview, do: JS.push_focus()}
                  inert={@static_preview and is_nil(@preview_row_history_path)}
                  id={row_history_focus_id(change, @id_prefix)}
                  class="tl-change__history-link"
                  aria-describedby={Enum.join(
                    ["#{dom_id}-heading"] ++
                      if(record_key, do: ["#{dom_id}-record"], else: []) ++
                      if(exact_time != "", do: ["#{dom_id}-captured"], else: []),
                    " "
                  )}
                  data-testid="row-history-link"
                >
                  Row history
                </UI.Actions.link>
              </div>
            </div>
          </section>
      """
    end

    defp change_verb(operation) do
      case Presentation.operation_label(operation) do
        "INSERT" -> "Inserted into"
        "UPDATE" -> "Updated"
        "DELETE" -> "Deleted from"
        _ -> "Changed"
      end
    end

    # Capture stores no field values for a delete, and no changed fields for an
    # update that left every field as it was. Neither is a capture fault, so only
    # the remaining case sends the operator to check audit readiness.
    defp no_fields_message(operation, row_history_path) do
      case Presentation.operation_label(operation) do
        "DELETE" when is_nil(row_history_path) ->
          {"Deletion recorded", "A deletion stores no field values."}

        "DELETE" ->
          {"Deletion recorded", "Any earlier values of this record are in Row history."}

        "UPDATE" ->
          {"No captured field changed", "The update was recorded."}

        _ ->
          {"No row-level changes captured",
           "A database transaction was found, but row-level changes were not captured. " <>
             "Check audit readiness for this table, then return to Timeline."}
      end
    end

    defp change_minute(change) do
      diff = change.change_diff
      minute = diff["captured_at"] |> change_datetime() |> String.slice(0, 16)
      {diff["table_name"], minute}
    end

    def handle_event("prev-page", _, socket) do
      {:noreply, socket}
    end

    def handle_event("next-page", _, socket) do
      {:noreply, socket}
    end

    def handle_event("clear_history_focus_return", _, socket) do
      {:noreply, assign(socket, :history_focus_return_id, nil)}
    end

    # `@base_path` is the request path including `/transactions/:id` for
    # in-LV navigation (history sub-route). The surface header needs the
    # operator surface mount root (e.g. `/audit`) so the coverage badge
    # links to `/audit/coverage`, not `/audit/transactions/:id/coverage`.
    # Strip the `/transactions/...` suffix to recover the mount root.
    defp timeline_correlation_path(base_path, correlation_id, nil)
         when is_binary(correlation_id) do
      "#{base_path}/timeline?#{URI.encode_query(%{"correlation_id" => correlation_id})}"
    end

    defp timeline_correlation_path(base_path, correlation_id, context_query)
         when is_binary(correlation_id) and is_binary(context_query) do
      filters_raw =
        context_query
        |> URI.decode_query()
        |> Map.put("correlation_id", correlation_id)
        |> FilterParams.filters_raw_from_params()

      query = FilterParams.canonical_query(filters_raw)
      "#{base_path}/timeline?#{query}"
    end

    defp timeline_correlation_path(base_path, _correlation_id, _context_query), do: base_path

    defp history_path(base_path, table, record_id, timeline_context_query) do
      path = "#{base_path}/history/#{encode_segment(table)}/#{encode_segment(record_id)}"
      append_timeline_context(path, timeline_context_query)
    end

    defp encode_segment(value), do: URI.encode(to_string(value), &URI.char_unreserved?/1)

    # Reuses the timeline's single-key guard so the two surfaces cannot drift:
    # a composite table_pk, `{}`, or `{"id" => nil}` is not routeable and
    # yields no link rather than a link to the wrong row.
    defp change_history_path(base_path, change, timeline_context_query) do
      case Helpers.routeable_row_ref(change) do
        nil ->
          nil

        record_id ->
          table = change.change_diff["table_name"]
          captured_at = change.change_diff["captured_at"]
          path = "#{base_path}/history/#{encode_segment(table)}/#{encode_segment(record_id)}"
          context = timeline_origin_query(timeline_context_query)

          as_of_query =
            if is_nil(captured_at),
              do: "",
              else: URI.encode_query(%{"as_of" => change_datetime(captured_at)})

          query = Enum.reject([context, as_of_query], &(&1 == "")) |> Enum.join("&")
          if query == "", do: path, else: path <> "?" <> query
      end
    end

    defp safe_decode_query(query) do
      URI.decode_query(query)
    rescue
      ArgumentError -> %{}
    end

    defp timeline_return_path(base_path, nil), do: "#{base_path}/timeline"
    defp timeline_return_path(base_path, ""), do: "#{base_path}/timeline"
    defp timeline_return_path(base_path, query), do: "#{base_path}/timeline?#{query}"

    defp transaction_return_path(base_path, nil), do: base_path
    defp transaction_return_path(base_path, ""), do: base_path <> "?origin=timeline"

    defp transaction_return_path(base_path, query),
      do: base_path <> "?origin=timeline&" <> query

    defp timeline_origin_query(nil), do: ""
    defp timeline_origin_query(""), do: "origin=timeline"
    defp timeline_origin_query(query), do: "origin=timeline&" <> query

    defp append_timeline_context(path, query) do
      case timeline_origin_query(query) do
        "" -> path
        context -> path <> "?" <> context
      end
    end

    defp row_history_focus_id(change, id_prefix) do
      case Helpers.routeable_row_ref(change) do
        nil ->
          nil

        record_id ->
          focus_id =
            row_history_focus_id(
              change.change_diff["table_name"],
              record_id,
              change.change_diff["captured_at"]
            )

          if id_prefix in [nil, ""], do: focus_id, else: id_prefix <> "-" <> focus_id
      end
    end

    defp row_history_focus_id(_table, _record_id, nil), do: nil

    defp row_history_focus_id(table, record_id, as_of) do
      timestamp =
        case as_of do
          %DateTime{} = datetime -> DateTime.to_iso8601(datetime)
          value when is_binary(value) -> normalize_history_timestamp(value)
          _ -> to_string(as_of)
        end

      key = Base.url_encode64("#{table}\0#{record_id}\0#{timestamp}", padding: false)
      "row-history-open-#{key}"
    end

    defp normalize_history_timestamp(value) do
      case DateTime.from_iso8601(value) do
        {:ok, datetime, _offset} -> DateTime.to_iso8601(datetime)
        _ -> value
      end
    end

    defp change_time(value) when is_binary(value) do
      case DateTime.from_iso8601(value) do
        {:ok, dt, _offset} -> Presentation.human_time(dt)
        _ -> value
      end
    end

    defp change_time(%DateTime{} = value), do: Presentation.human_time(value)
    defp change_time(value), do: inspect(value)

    # Semantic <time datetime=…> attributes require UTC-explicit ISO timestamps.
    defp change_datetime(value) when is_binary(value) do
      case DateTime.from_iso8601(value) do
        {:ok, dt, _offset} -> Presentation.exact_time(dt)
        _ -> value
      end
    end

    defp change_datetime(%DateTime{} = value), do: Presentation.exact_time(value)
    defp change_datetime(value), do: to_string(value)

    defp normalized_fields(%{change_diff: %{} = diff}), do: normalized_fields(diff)

    defp normalized_fields(%{} = diff) do
      fields = Map.get(diff, "field_changes", [])

      cond do
        is_list(fields) and fields != [] ->
          fields

        Map.get(diff, "op") == "INSERT" and is_map(Map.get(diff, "data_after")) ->
          diff
          |> Map.fetch!("data_after")
          |> Enum.sort_by(fn {key, _value} -> to_string(key) end)
          |> Enum.map(fn {key, value} ->
            %{"name" => to_string(key), "after" => value}
          end)

        true ->
          []
      end
    end

    defp has_before_axis?(field) when is_map(field) do
      Map.has_key?(field, "before") or Map.has_key?(field, :before) or
        Map.has_key?(field, "prior_state") or Map.has_key?(field, :prior_state)
    end
  end
end
