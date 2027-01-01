if Code.ensure_loaded?(Phoenix.LiveView) do
  defmodule Threadline.OperatorSurface.Live.ActorLive do
    @moduledoc false
    use Phoenix.LiveView

    # This page declares its own form capability. Adding a form control must update
    # this declaration so the form-policy contract fails in the same diff. See
    # test/threadline/operator_surface/ui_form_policy_contract_test.exs.
    Module.register_attribute(__MODULE__, :ui_form_policy, persist: true)
    @ui_form_policy :formless

    import Ecto.Query

    require Logger

    alias Threadline.Capture.AuditChange
    alias Threadline.OperatorSurface.Presentation
    alias Threadline.OperatorSurface.UI
    alias Threadline.Query.FilterParams
    alias Threadline.Semantics.ActorRef
    alias Threadline.StorageSchema

    @actor_kinds ~w(user admin service_account job system anonymous)a
    @supported_window_hours [1, 24, 168, 720]

    def mount(%{"kind" => kind, "id" => id}, _session, socket) do
      repo =
        socket.assigns[:threadline_repo] || Application.get_env(:threadline, :ecto_repos) |> hd()

      with {:ok, type} <- safe_actor_kind(kind),
           {:ok, actor_ref} <- ActorRef.new(type, id) do
        {:ok,
         socket
         |> assign(:not_found, false)
         |> assign(:actor_ref, actor_ref)
         |> assign(:repo, repo)
         |> stream_configure(:transactions, dom_id: fn tx -> "tx-#{tx.id}" end)
         |> load_window(24)}
      else
        _ ->
          {:ok, assign(socket, :not_found, true)}
      end
    end

    def handle_params(_params, uri, socket) do
      uri_parsed = URI.parse(uri)

      base_path =
        case Regex.run(~r/(.*)\/actors\/[^\/]+\/[^\/]+/, uri_parsed.path) do
          [_, path] -> path
          _ -> uri_parsed.path
        end

      {:noreply, assign(socket, :base_path, base_path)}
    end

    def render(assigns) do
      ~H"""
      <UI.Page.shell
        theme={@threadline_theme}
        time={@threadline_time}
        coverage={@threadline_coverage}
        base_path={@base_path}
        error={@threadline_coverage_error}
        coverage_enabled={@threadline_coverage_enabled}
        policy_enabled={@threadline_policy_enabled}
        evidence_enabled={@threadline_evidence_enabled}
        exports_enabled={@threadline_exports_enabled}
        current={:timeline}
        scoped={not is_nil(assigns[:threadline_scope])}
        scope={assigns[:threadline_scope]}
        script
        main_class="tl-page"
      >
        <%= cond do %>
          <% @not_found -> %>
            <.page not_found base_path={@base_path} />
          <% @unavailable -> %>
            <.page unavailable base_path={@base_path} actor_ref={@actor_ref} />
          <% true -> %>
            <.page
              base_path={@base_path}
              actor_ref={@actor_ref}
              time_window_hours={@time_window_hours}
              shown_count={@shown_count}
              threadline_scope={assigns[:threadline_scope]}
              transactions={@streams.transactions}
              actor_summaries={@actor_summaries}
              has_ever_acted={@has_ever_acted}
              last_activity={@last_activity}
              next_cursor={@next_cursor}
              prev_cursor={@prev_cursor}
            />
        <% end %>
      </UI.Page.shell>
      """
    end

    @doc false
    # Everything under the header bar. Storybook draws the screen with this, so
    # its stories cannot drift from the mounted page.
    attr(:not_found, :boolean, default: false)
    attr(:unavailable, :boolean, default: false)
    attr(:base_path, :string, required: true)
    attr(:actor_ref, :any, default: nil, doc: "nil when the reference is invalid")
    attr(:time_window_hours, :integer, default: 24)
    attr(:shown_count, :integer, default: 0)
    attr(:threadline_scope, :any, default: nil)

    attr(:transactions, :any,
      default: [],
      doc: "`{dom id, transaction}` pairs, or the stream of them"
    )

    attr(:actor_summaries, :map, default: %{})
    attr(:has_ever_acted, :boolean, default: false)
    attr(:last_activity, :any, default: nil)
    attr(:next_cursor, :any, default: nil)
    attr(:prev_cursor, :any, default: nil)
    attr(:static_preview, :boolean, default: false)
    attr(:id_prefix, :string, default: "")

    def page(assigns) do
      ~H"""
      <%= cond do %>
        <% @not_found -> %>
          <.not_found_state base_path={@base_path} static_preview={@static_preview} />
        <% @unavailable -> %>
          <.unavailable_state
            base_path={@base_path}
            actor_ref={@actor_ref}
            static_preview={@static_preview}
          />
        <% true -> %>
          <.actor_header
            base_path={@base_path}
            actor_ref={@actor_ref}
            time_window_hours={@time_window_hours}
            shown_count={@shown_count}
            threadline_scope={@threadline_scope}
            static_preview={@static_preview}
          />

          <.actor_activity
            base_path={@base_path}
            actor_ref={@actor_ref}
            transactions={@transactions}
            actor_summaries={@actor_summaries}
            time_window_hours={@time_window_hours}
            has_ever_acted={@has_ever_acted}
            last_activity={@last_activity}
            shown_count={@shown_count}
            next_cursor={@next_cursor}
            prev_cursor={@prev_cursor}
            static_preview={@static_preview}
            id_prefix={@id_prefix}
          />
      <% end %>
      """
    end

    attr(:base_path, :string, required: true)
    attr(:static_preview, :boolean, required: true)

    defp not_found_state(assigns) do
      ~H"""
          <div class="tl-transaction">
            <UI.Page.page_header
              title="Actor activity"
              breadcrumbs={[
                Map.put(%{label: "Timeline", href: "#{@base_path}/timeline"}, :inert, @static_preview),
                %{label: "Actor activity"}
              ]}
            >
              <:lede>Review what an actor touched in a time window, then open a transaction to inspect row-level changes.</:lede>
            </UI.Page.page_header>

            <UI.Data.error_state>
              <:title>Invalid actor reference</:title>
              This actor kind and id could not be parsed as a Threadline actor reference.
              Return to Timeline and check the actor reference.
              <:actions>
                <.link
                  navigate={"#{@base_path}/timeline"}
                  inert={@static_preview}
                  class="tl-button tl-button--secondary"
                >
                  <Threadline.OperatorSurface.Components.Icon.icon name={:arrow_left} class="tl-button__icon" />
                  Open timeline
                </.link>
              </:actions>
            </UI.Data.error_state>
          </div>
      """
    end

    attr(:base_path, :string, required: true)
    attr(:actor_ref, ActorRef, required: true)
    attr(:static_preview, :boolean, required: true)

    # A failed read keeps the way back and offers another try. No header, window
    # or rows: none of them were read.
    defp unavailable_state(assigns) do
      ~H"""
          <div class="tl-transaction">
            <UI.Page.breadcrumbs crumbs={[
              Map.put(%{label: "Timeline", href: "#{@base_path}/timeline"}, :inert, @static_preview),
              %{label: "Actor - #{@actor_ref.type}/#{@actor_ref.id}"}
            ]} />

            <div class="tl-page-state" role="alert" data-testid="actor-unavailable">
              <Threadline.OperatorSurface.Components.Icon.icon name={:cloud_off} class="tl-page-state__icon" />
              <h1 class="tl-page-state__title">Actor activity unavailable</h1>
              <p class="tl-page-state__body">Threadline couldn’t load this actor’s activity. Try again.</p>
              <div class="tl-page-state__actions">
                <button
                  type="button"
                  class="tl-button tl-button--compact tl-button--secondary"
                  phx-click={unless @static_preview, do: "retry"}
                >
                  Retry
                </button>
                <a
                  href={timeline_actor_path(@base_path, @actor_ref)}
                  inert={@static_preview}
                  class="tl-button tl-button--compact tl-button--ghost"
                >
                  Open timeline
                </a>
              </div>
            </div>
          </div>
      """
    end

    attr(:base_path, :string, required: true)
    attr(:actor_ref, ActorRef, required: true)
    attr(:time_window_hours, :integer, required: true)
    attr(:shown_count, :integer, required: true)
    attr(:threadline_scope, :any, default: nil)
    attr(:static_preview, :boolean, required: true)

    defp actor_header(assigns) do
      ~H"""
          <div class="tl-transaction">
            <UI.Page.page_header
              title="Actor activity"
              breadcrumbs={[
                Map.put(%{label: "Timeline", href: "#{@base_path}/timeline"}, :inert, @static_preview),
                %{label: "Actor - #{@actor_ref.type}/#{@actor_ref.id}"}
              ]}
            >
              <:lede>Review what this actor touched in a time window, then open a transaction to inspect row-level changes.</:lede>
            </UI.Page.page_header>

            <UI.Page.detail_header title={actor_detail_title(@actor_ref)}>
              <:metadata key="Kind"><%= @actor_ref.type %></:metadata>
              <:metadata :if={@actor_ref.id} key="Actor id">
                <UI.Display.ref value={@actor_ref.id} kind="actor" copy_label="Copy actor id" inline />
              </:metadata>
              <:metadata key="Window"><%= actor_window_label(@time_window_hours) %></:metadata>
              <:metadata key="Transactions"><%= actor_transaction_count(@shown_count) %></:metadata>
              <:metadata key="Visible scope"><%= actor_visible_scope(@threadline_scope) %></:metadata>
              <:actions>
                <a
                  href={timeline_actor_path(@base_path, @actor_ref)}
                  inert={@static_preview}
                  class="tl-button tl-button--compact tl-button--secondary"
                >
                  <Threadline.OperatorSurface.Components.Icon.icon name={:search} class="tl-button__icon" />
                  Open timeline
                </a>
              </:actions>
            </UI.Page.detail_header>

            <UI.Page.segmented_control aria-label="Actor activity window">
              <:segment active={@time_window_hours == 1} phx-click={unless @static_preview, do: "set-window"} phx-value-hours="1">1h</:segment>
              <:segment active={@time_window_hours == 24} phx-click={unless @static_preview, do: "set-window"} phx-value-hours="24">24h</:segment>
              <:segment active={@time_window_hours == 168} phx-click={unless @static_preview, do: "set-window"} phx-value-hours="168">7d</:segment>
              <:segment active={@time_window_hours == 720} phx-click={unless @static_preview, do: "set-window"} phx-value-hours="720">30d</:segment>
            </UI.Page.segmented_control>
          </div>
      """
    end

    attr(:base_path, :string, required: true)
    attr(:actor_ref, ActorRef, required: true)
    attr(:transactions, :any, required: true)
    attr(:actor_summaries, :map, required: true)
    attr(:time_window_hours, :integer, required: true)
    attr(:has_ever_acted, :boolean, required: true)
    attr(:last_activity, :any, default: nil)
    attr(:shown_count, :integer, required: true)
    attr(:next_cursor, :any, default: nil)
    attr(:prev_cursor, :any, default: nil)
    attr(:static_preview, :boolean, required: true)
    attr(:id_prefix, :string, required: true)

    defp actor_activity(assigns) do
      ~H"""
          <%= if not @has_ever_acted do %>
            <UI.Data.empty_state variant="never" role="status" icon={:history}>
              <:title>No actor activity recorded</:title>
              No transactions or actions are linked to this actor yet.
              Run an audited transaction or record a semantic action for this actor, then return here.
              <:actions>
                <a
                  href={timeline_actor_path(@base_path, @actor_ref)}
                  inert={@static_preview}
                  class="tl-button tl-button--secondary"
                >
                  <Threadline.OperatorSurface.Components.Icon.icon name={:search} class="tl-button__icon" />
                  Open timeline
                </a>
              </:actions>
            </UI.Data.empty_state>
          <% else %>
            <%= if no_rows?(@transactions) do %>
              <UI.Data.empty_state variant="no_data" role="status" icon={:funnel}>
                <:title>No actor activity in this window</:title>
                No transactions or actions are linked to this actor in the selected time window.
                <%= if @last_activity do %>This actor was last active <%= Presentation.human_time(@last_activity) %>.<% end %>
                <%= if @time_window_hours == 720 do %>
                  Open Timeline to look further back.
                <% else %>
                  Widen the time window or open Timeline to adjust actor filters.
                <% end %>
                <:actions>
                  <button
                    :if={@time_window_hours != 720}
                    type="button"
                    phx-click={unless @static_preview, do: "set-window"}
                    phx-value-hours="720"
                    class="tl-button tl-button--secondary"
                  >
                    <Threadline.OperatorSurface.Components.Icon.icon name={:history} class="tl-button__icon" />
                    Widen to 30 days
                  </button>
                  <a
                    href={timeline_actor_path(@base_path, @actor_ref)}
                    inert={@static_preview}
                    class="tl-button tl-button--ghost"
                  >
                    <Threadline.OperatorSurface.Components.Icon.icon name={:search} class="tl-button__icon" />
                    Open timeline
                  </a>
                </:actions>
              </UI.Data.empty_state>
            <% else %>
              <div
                id={prefixed(@id_prefix, "transactions-list")}
                phx-update={unless @static_preview, do: "stream"}
                phx-viewport-top={unless @static_preview, do: "prev-page"}
                phx-viewport-bottom={unless @static_preview, do: "next-page"}
                class="tl-viewport"
              >
                <div :for={{dom_id, tx} <- @transactions} id={dom_id} class="tl-change" data-testid="actor-transaction-row">
                  <div class="tl-change__summary">
                    <div class="tl-change__meta">
                      <span class="tl-actor-summary"><%= Map.get(@actor_summaries, tx.id, Presentation.actor_transaction_summary(nil)) %></span>
                      <time class="tl-change__time" datetime={Presentation.exact_time(tx.occurred_at)} title={Presentation.exact_time(tx.occurred_at)}>
                        <%= Presentation.human_time(tx.occurred_at) %>
                      </time>
                    </div>
                    <div class="tl-meta">
                      <span>Transaction <UI.Display.ref value={tx.id} kind="uuid" copy_label="Copy transaction id" inline /></span>
                    </div>
                    <div class="tl-change__actions">
                      <a
                        href={"#{@base_path}/transactions/#{tx.id}"}
                        inert={@static_preview}
                        class="tl-button tl-button--compact tl-button--secondary"
                        data-testid="transaction-link"
                      >
                        <Threadline.OperatorSurface.Components.Icon.icon name={:arrow_right} class="tl-button__icon" />
                        Open transaction
                      </a>
                    </div>
                  </div>
                </div>
              </div>
              <UI.Page.pager
                shown={@shown_count}
                match_count={nil}
                label="Actor activity pagination"
                has_older={@next_cursor != nil}
                has_newer={@prev_cursor != nil}
                older_event="next-page"
                newer_event="prev-page"
                static_preview={@static_preview}
              />
            <% end %>
          <% end %>
      """
    end

    # A stream holds only what the last render added to it.
    defp no_rows?(%Phoenix.LiveView.LiveStream{inserts: inserts}), do: Enum.empty?(inserts)
    defp no_rows?(rows), do: Enum.empty?(rows)

    defp prefixed("", id), do: id
    defp prefixed(prefix, id), do: "#{prefix}-#{id}"

    def handle_event("set-window", %{"hours" => hours_str}, socket) when is_binary(hours_str) do
      case Integer.parse(hours_str) do
        {hours, ""} when hours in @supported_window_hours ->
          {:noreply, load_window(socket, hours)}

        _ ->
          {:noreply, put_flash(socket, :error, "Choose a supported actor activity window.")}
      end
    end

    def handle_event("set-window", _params, socket) do
      {:noreply, put_flash(socket, :error, "Choose a supported actor activity window.")}
    end

    def handle_event("retry", _params, %{assigns: %{unavailable: true}} = socket) do
      {:noreply, load_window(socket, socket.assigns.time_window_hours)}
    end

    def handle_event("retry", _params, socket), do: {:noreply, socket}

    def handle_event("next-page", _, socket) do
      if socket.assigns.next_cursor do
        case read_further(socket, socket.assigns.next_cursor) do
          {:ok, {page, summaries}} ->
            {:noreply,
             socket
             |> assign(:actor_summaries, Map.merge(socket.assigns.actor_summaries, summaries))
             |> assign(:next_cursor, page.cursor)
             |> Phoenix.Component.update(:shown_count, &(&1 + length(page.entries)))
             |> stream(:transactions, page.entries, at: -1)}

          {:error, :unavailable} ->
            {:noreply, unavailable(socket)}
        end
      else
        {:noreply, socket}
      end
    end

    def handle_event("prev-page", _, socket) do
      if socket.assigns.prev_cursor do
        case read_further(socket, {:before, socket.assigns.prev_cursor}) do
          {:ok, {page, summaries}} ->
            {:noreply,
             socket
             |> assign(:actor_summaries, Map.merge(socket.assigns.actor_summaries, summaries))
             |> assign(:prev_cursor, prev_cursor_from_page(page.cursor))
             |> Phoenix.Component.update(:shown_count, &(&1 + length(page.entries)))
             |> stream(:transactions, page.entries, at: 0)}

          {:error, :unavailable} ->
            {:noreply, unavailable(socket)}
        end
      else
        {:noreply, socket}
      end
    end

    # The first page of a window: on open, on a window change and on Retry.
    defp load_window(socket, hours) do
      from_time = DateTime.utc_now() |> DateTime.add(-hours, :hour)

      socket =
        socket
        |> assign(:time_window_hours, hours)
        |> assign(:from_time, from_time)

      read =
        safe_read(fn ->
          page = read_history(socket, %{from: from_time}, from: from_time)
          presence = activity_presence(page.entries, socket)
          {page, presence, summaries(page.entries, socket)}
        end)

      case read do
        {:ok, {page, {has_ever_acted, last_activity}, summaries}} ->
          socket
          |> assign(:unavailable, false)
          |> assign(:actor_summaries, summaries)
          |> assign(:has_ever_acted, has_ever_acted)
          |> assign(:last_activity, last_activity)
          |> assign(:next_cursor, page.cursor)
          |> assign(:prev_cursor, nil)
          |> assign(:shown_count, length(page.entries))
          |> stream(:transactions, page.entries, reset: true)

        {:error, :unavailable} ->
          unavailable(socket)
      end
    end

    defp read_further(socket, cursor) do
      safe_read(fn ->
        from_time = socket.assigns.from_time
        params = %{from: from_time, cursor: cursor}
        page = read_history(socket, params, from: from_time, cursor: cursor)
        {page, summaries(page.entries, socket)}
      end)
    end

    defp read_history(socket, params, query_opts) do
      actor_ref = socket.assigns.actor_ref

      Threadline.Query.actor_history(
        actor_ref,
        [
          repo: socket.assigns.repo,
          scope: socket.assigns[:threadline_scope],
          scope_query_fn: socket.assigns[:threadline_scope_query_fn],
          surface: :actor_history,
          params: Map.put(params, :actor_ref, actor_ref)
        ] ++ query_opts ++ storage_schema_opts(socket)
      )
    end

    # Every read on this page goes through here, so a failed one draws the
    # unavailable state instead of ending the LiveView. The failure is not
    # rendered: its text can name tables, columns or hosts. For the same reason
    # the log holds only the exception's name, or the kind of exit or throw,
    # and nothing from the request.
    defp safe_read(read_fn) do
      {:ok, read_fn.()}
    rescue
      error -> failed_read(inspect(error.__struct__))
    catch
      kind, _reason -> failed_read(Atom.to_string(kind))
    end

    defp failed_read(failure) do
      Logger.warning("threadline actor activity read failed: #{failure}")
      {:error, :unavailable}
    end

    # No rows or cursors survive a failed read, so a late page request finds
    # nothing to ask for. Retry reads the selected window again.
    defp unavailable(socket) do
      socket
      |> assign(:unavailable, true)
      |> assign(:next_cursor, nil)
      |> assign(:prev_cursor, nil)
      |> stream(:transactions, [], reset: true)
    end

    defp prev_cursor_from_page({:before, cursor}), do: cursor
    defp prev_cursor_from_page(nil), do: nil

    # An empty window still needs to tell "never acted" apart from "acted
    # outside this window", so look up the latest activity at any time.
    defp activity_presence([], socket) do
      case read_history(socket, %{}, page_size: 1) do
        %{entries: [latest | _]} -> {true, latest.occurred_at}
        _ -> {false, nil}
      end
    end

    defp activity_presence(_entries, _socket), do: {true, nil}

    defp safe_actor_kind(kind) when is_binary(kind) do
      case Enum.find(@actor_kinds, &(Atom.to_string(&1) == kind)) do
        nil -> {:error, :unknown_actor_type}
        actor_kind -> {:ok, actor_kind}
      end
    end

    defp safe_actor_kind(_), do: {:error, :unknown_actor_type}

    defp actor_detail_title(%ActorRef{type: type}), do: "#{type} actor"

    defp actor_window_label(1), do: "1 hour"
    defp actor_window_label(24), do: "24 hours"
    defp actor_window_label(168), do: "7 days"
    defp actor_window_label(720), do: "30 days"
    defp actor_window_label(hours), do: "#{hours} hours"

    defp actor_transaction_count(1), do: "1 transaction"
    defp actor_transaction_count(count), do: "#{count} transactions"

    defp actor_visible_scope(nil), do: "All visible activity"
    defp actor_visible_scope(_scope), do: "Scoped activity"

    defp timeline_actor_path(base_path, actor_ref) do
      query =
        FilterParams.canonical_query(%{
          "actor_kind" => to_string(actor_ref.type),
          "actor_id" => to_string(actor_ref.id)
        })

      "#{base_path}/timeline?#{query}"
    end

    defp storage_schema_opts(_socket), do: [storage_schema: StorageSchema.get()]

    defp summaries(transactions, socket) do
      actor_summaries(
        transactions,
        socket.assigns.repo,
        socket.assigns[:threadline_scope],
        storage_schema_opts(socket)
      )
    end

    defp actor_summaries(_transactions, _repo, scope, _storage_schema_opts)
         when not is_nil(scope),
         do: %{}

    defp actor_summaries(transactions, repo, _scope, storage_schema_opts) do
      ids = transactions |> Enum.map(& &1.id) |> Enum.reject(&is_nil/1)

      if ids == [] do
        %{}
      else
        AuditChange
        |> where([ac], ac.transaction_id in ^ids)
        |> order_by([ac], asc: ac.transaction_id, desc: ac.captured_at, desc: ac.table_name)
        |> repo.all(StorageSchema.repo_opts(storage_schema_opts))
        |> Enum.group_by(& &1.transaction_id)
        |> Map.new(fn {transaction_id, changes} ->
          {transaction_id,
           Presentation.actor_transaction_summary(Enum.map(changes, &summary_change/1))}
        end)
      end
    end

    defp summary_change(%AuditChange{} = change) do
      %{
        op: change.op,
        table_name: change.table_name,
        field_changes: change.changed_fields || []
      }
    end
  end
end
