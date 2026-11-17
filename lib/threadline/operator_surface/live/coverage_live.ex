if Code.ensure_loaded?(Phoenix.LiveView) do
  defmodule Threadline.OperatorSurface.Live.CoverageLive do
    @moduledoc false

    use Phoenix.LiveView

    # This page declares its own form capability. Its native schema selector filters
    # coverage and owns the `/audit/coverage?schema=NAME` URL state.
    Module.register_attribute(__MODULE__, :ui_form_policy, persist: true)
    @ui_form_policy {:has_forms, "schema selector owning ?schema= URL state"}

    alias Threadline.Health.CoverageSchemas
    alias Threadline.OperatorSurface.Coverage.Snapshot
    alias Threadline.OperatorSurface.Live.CoverageLive.Components
    alias Threadline.OperatorSurface.Presentation
    alias Threadline.OperatorSurface.UI
    alias Threadline.OperatorSurface.Unsupported

    @baseline ~w(schema_migrations)

    # :threadline_coverage and :threadline_coverage_error are populated by
    # Coverage.OnMount BEFORE this mount/3 runs (router on_mount: order
    # locked: Auth -> Coverage.OnMount -> mount/3). We additionally hold
    # :coverage_for_schema (the snapshot specific to the requested ?schema=)
    # and :form_error (set when ?schema=NAME is invalid).
    def mount(_params, _session, socket) do
      initial = socket.assigns[:threadline_coverage] || Snapshot.empty(nil)

      socket =
        socket
        |> assign(:base_path, nil)
        |> assign(:schema_param, "public")
        |> assign(:coverage_for_schema, initial)
        |> assign(:coverage_for_schema_name, "public")
        |> assign(:available_schemas, [])
        |> assign(:form_error, nil)

      {:ok, socket}
    end

    def handle_params(params, uri, socket) do
      uri_parsed = URI.parse(uri)
      base_path = (uri_parsed.path || "") |> String.replace_suffix("/coverage", "")
      socket = assign(socket, :base_path, base_path)

      schema_param = Map.get(params, "schema", "public")

      if socket.assigns[:threadline_coverage_enabled] do
        {:noreply, load_selected_schema(socket, schema_param)}
      else
        {:noreply, socket}
      end
    end

    def handle_event("select-schema", %{"schema" => schema}, socket) when is_binary(schema) do
      schema =
        case String.trim(to_string(schema)) do
          "" -> "public"
          value -> value
        end

      {:noreply,
       push_patch(socket,
         to: "#{socket.assigns.base_path}/coverage?#{URI.encode_query(%{"schema" => schema})}"
       )}
    end

    def handle_event("select-schema", _params, socket) do
      {:noreply,
       socket
       |> assign(:schema_param, "Invalid schema")
       |> assign(:form_error, "Choose a schema from the list.")
       |> assign_selected_snapshot(nil, Snapshot.empty(nil))}
    end

    def handle_event("refresh", _params, socket) do
      cond do
        not socket.assigns[:threadline_coverage_enabled] ->
          {:noreply, socket}

        socket.assigns[:form_error] ->
          {:noreply, socket}

        true ->
          # Cancel pending timer (Pitfall 6 — manual refresh races a tick).
          # Process.cancel_timer/1 is idempotent on already-fired timers (returns false).
          if ref = socket.assigns[:threadline_timer_ref] do
            _cancel_result = Process.cancel_timer(ref)
            :ok
          end

          schema = socket.assigns[:schema_param] || "public"
          socket = load_selected_schema(socket, schema)

          # Reschedule using the same interval Coverage.OnMount uses.
          interval =
            socket.assigns[:threadline_coverage_poll_ms] ||
              Application.get_env(:threadline, :coverage_poll_ms, 30_000)

          new_ref = Process.send_after(self(), :threadline_refresh_coverage, interval)
          socket = assign(socket, :threadline_timer_ref, new_ref)

          {:noreply, socket}
      end
    end

    def terminate(_reason, socket) do
      if timer_ref = socket.assigns[:threadline_timer_ref] do
        case Process.cancel_timer(timer_ref) do
          _result -> :ok
        end
      end

      :ok
    end

    def render(assigns) do
      ~H"""
      <UI.Page.shell
        theme={@threadline_theme}
        coverage={@threadline_coverage}
        coverage_schema={@coverage_for_schema_name}
        base_path={@base_path}
        error={@threadline_coverage_error}
        coverage_enabled={@threadline_coverage_enabled}
        policy_enabled={@threadline_policy_enabled}
        evidence_enabled={@threadline_evidence_enabled}
        exports_enabled={@threadline_exports_enabled}
        current={:coverage}
        script
        main_class="tl-page"
      >
          <%= if @threadline_coverage_enabled do %>
            <.coverage_header
              schema_param={@schema_param}
              form_error={@form_error}
              coverage_for_schema={@coverage_for_schema}
              available_schemas={@available_schemas}
            />

            <%= if @form_error do %>
              <.render_invalid_schema schema={@schema_param} form_error={@form_error} base_path={@base_path} />
            <% else %>
              <%= if unavailable_selected_schema?(@coverage_for_schema) do %>
                <div class="tl-alert tl-alert--error" role="alert" data-testid="coverage-unavailable">
                  Coverage could not be read for schema <%= @schema_param %>. Retry the inspection. No coverage result is confirmed.
                </div>
              <% else %>
                <%= if stale_selected_schema?(@coverage_for_schema) do %>
                  <div class="tl-alert tl-alert--warning" role="status">
                    Showing last successful inspection from <%= last_label(@coverage_for_schema.last_checked_at) %>. The current refresh failed; these rows may be stale.
                  </div>
                <% end %>

                <Components.coverage_verdict snapshot={@coverage_for_schema} schema={@schema_param} />

                <%= if Components.empty_snapshot?(@coverage_for_schema) do %>
                  <div class="tl-empty">
                    <h3 class="tl-empty__title">No tables found</h3>
                    <p class="tl-empty__body">
                      No tables found in schema <%= @schema_param %> during this inspection. Other schemas were not inspected.
                    </p>
                  </div>
                <% else %>
                  <.coverage_table
                    coverage_for_schema={@coverage_for_schema}
                    schema_param={@schema_param}
                    base_path={@base_path}
                  />
                <% end %>
              <% end %>
            <% end %>
          <% else %>
            <Threadline.OperatorSurface.Components.UnsupportedView.unsupported_view
              descriptor={Unsupported.descriptor(:coverage_unavailable)}
              base_path={@base_path}
            />
          <% end %>
      </UI.Page.shell>
      """
    end

    attr(:schema_param, :string, required: true)
    attr(:form_error, :string, default: nil)
    attr(:coverage_for_schema, :map, required: true)
    attr(:available_schemas, :list, default: [])

    defp coverage_header(assigns) do
      ~H"""
            <UI.Page.page_header title="Audit coverage">
              <:lede>
                Selected-schema audit readiness and table-level capture gaps.
              </:lede>
              <:meta>
                Schema: <%= @schema_param %>
                <%= if is_nil(@form_error) and @coverage_for_schema.last_checked_at do %>
                  · <%= Presentation.checked_label(@coverage_for_schema.last_checked_at) %>
                <% end %>
              </:meta>
              <:actions>
                <.schema_form schema={@schema_param} available_schemas={@available_schemas} />
                <button
                  type="button"
                  phx-click="refresh"
                  class="tl-button tl-button--quiet-primary"
                  disabled={not is_nil(@form_error)}
                  aria-disabled={not is_nil(@form_error)}
                >
                  <Threadline.OperatorSurface.Components.Icon.icon name={:refresh} class="tl-button__icon" />
                  Refresh coverage
                </button>
              </:actions>
            </UI.Page.page_header>
      """
    end

    attr(:coverage_for_schema, :map, required: true)
    attr(:schema_param, :string, required: true)
    attr(:base_path, :string, required: true)

    defp coverage_table(assigns) do
      ~H"""
                <div class="tl-table-wrap" data-testid="coverage-table">
                  <table aria-label={"Coverage for schema #{@schema_param}"} class="tl-table tl-table--coverage tl-table--compact tl-table--sticky tl-table--actionable tl-table--responsive">
                    <thead>
                      <tr><th>TABLE</th><th>STATUS</th><th>SOURCE</th><th>Actions</th></tr>
                    </thead>
                    <tbody>
                      <%= for table <- @coverage_for_schema.tables[:uncovered] do %>
                        <% remediation = Presentation.coverage_remediation(table, schema: @schema_param) %>
                        <tr class="tl-table__row--uncovered">
                          <td data-label="TABLE"><code><%= table %></code></td>
                          <td data-label="STATUS"><span class="tl-chip tl-chip--danger">Not audited</span></td>
                          <td data-label="SOURCE">missing trigger</td>
                          <td data-label="Actions" class="tl-table__actions">
                            <div class="tl-coverage-actions">
                              <details class="tl-row-action tl-row-action--capture">
                                <summary class="tl-row-action__summary">
                                  <Threadline.OperatorSurface.Components.Icon.icon name={:warning} class="tl-button__icon" />
                                  <span><%= remediation.label %></span>
                                </summary>
                                <div class="tl-row-action__body">
                                  <div :if={remediation.command} class="tl-command-copy">
                                    <code class="tl-remediation__command"><%= remediation.command %></code>
                                    <button :if={Threadline.OperatorSurface.Script.enabled?()} type="button" class="tl-copy tl-copy--command" data-tl-copy={remediation.command} aria-label={"Copy #{@schema_param}.#{table} capture command"}>
                                      Copy
                                    </button>
                                    <span :if={Threadline.OperatorSurface.Script.enabled?()} class="tl-copy-status" data-tl-copy-status role="status" aria-live="polite" aria-atomic="true"></span>
                                  </div>
                                  <span class="tl-hint tl-row-action__hint"><%= remediation.follow_up %></span>
                                </div>
                              </details>
                            </div>
                          </td>
                        </tr>
                      <% end %>
                      <%= for table <- @coverage_for_schema.tables[:expected_uncovered] do %>
                        <tr class="tl-table__row--expected" title={tooltip_for(table)}>
                          <td data-label="TABLE"><code><%= table %></code></td>
                          <td data-label="STATUS"><span class="tl-chip tl-chip--warning">Expected gap</span></td>
                          <td data-label="SOURCE"><%= source_for(table) %></td>
                          <td data-label="Actions" class="tl-table__actions">
                            <div class="tl-coverage-actions">
                              <span class="tl-hint">Excluded from readiness</span>
                            </div>
                          </td>
                        </tr>
                      <% end %>
                      <%= for table <- @coverage_for_schema.tables[:covered] do %>
                        <tr class="tl-table__row--covered">
                          <td data-label="TABLE"><code><%= table %></code></td>
                          <td data-label="STATUS"><span class="tl-chip tl-chip--success">Covered</span></td>
                          <td data-label="SOURCE">trigger present</td>
                          <td data-label="Actions" class="tl-table__actions">
                            <div class="tl-coverage-actions">
                              <.link navigate={timeline_table_path(@base_path, table, @schema_param)} class="tl-button tl-button--compact tl-button--quiet-primary">
                                <Threadline.OperatorSurface.Components.Icon.icon name={:search} class="tl-button__icon" />
                                View activity
                              </.link>
                            </div>
                          </td>
                        </tr>
                      <% end %>
                    </tbody>
                  </table>
                </div>
      """
    end

    attr(:schema, :string, required: true)
    attr(:form_error, :string, required: true)
    attr(:base_path, :string, required: true)

    defp render_invalid_schema(assigns) do
      ~H"""
      <div class="tl-alert tl-alert--error" role="alert">
        <p><%= @form_error %></p>
        <p>Choose a schema from the list or use public schema.</p>
        <.link navigate={coverage_path(@base_path, "public")} class="tl-button tl-button--quiet-primary">
          Use public schema
        </.link>
      </div>
      """
    end

    attr(:schema, :string, required: true)
    attr(:available_schemas, :list, default: [])

    defp schema_form(assigns) do
      ~H"""
      <form phx-submit="select-schema" class="tl-schema-picker" aria-label="Coverage schema">
        <label class="tl-schema-picker__label" for="coverage-schema">Schema</label>
        <select id="coverage-schema" name="schema" class="tl-control tl-schema-picker__control">
          <option :for={option <- schema_options(@available_schemas, @schema)} value={option} selected={option == @schema}>
            <%= option %>
          </option>
        </select>
        <button type="submit" class="tl-button tl-button--quiet-primary">Apply schema</button>
      </form>
      """
    end

    defp schema_display(schema) when is_binary(schema), do: schema
    defp schema_display(_schema), do: "Invalid schema"

    defp validate_schema(socket, schema) when is_binary(schema) do
      socket
      |> resolve_repo()
      |> CoverageSchemas.validate(schema)
    end

    defp safe_available_schemas(socket) do
      {:ok, available_schemas(socket)}
    rescue
      _ -> {:error, :unavailable}
    end

    defp safe_validate_schema(socket, schema) when is_binary(schema) do
      case validate_schema(socket, schema) do
        {:ok, schema} -> {:ok, schema}
        {:error, message} -> {:invalid, message}
      end
    rescue
      e ->
        Threadline.Telemetry.emit_health_checked_error(e)
        {:unavailable, Exception.message(e)}
    end

    defp safe_validate_schema(_socket, _schema), do: {:invalid, "Choose a schema from the list."}

    defp load_selected_schema(socket, schema_param) do
      case safe_validate_schema(socket, schema_param) do
        {:ok, schema} ->
          schemas =
            case safe_available_schemas(socket) do
              {:ok, available} -> available
              {:error, :unavailable} -> ["public", schema]
            end

          socket
          |> assign(:schema_param, schema)
          |> assign(:available_schemas, schemas)
          |> assign(:form_error, nil)
          |> fetch_coverage_for_schema(schema)

        {:invalid, message} ->
          schemas =
            case safe_available_schemas(socket) do
              {:ok, available} -> available
              {:error, :unavailable} -> ["public"]
            end

          socket
          |> assign(:schema_param, schema_display(schema_param))
          |> assign(:available_schemas, schemas)
          |> assign_selected_snapshot(nil, Snapshot.empty(nil))
          |> assign(:form_error, message)

        {:unavailable, message} ->
          schemas = ["public", schema_param]

          socket
          |> assign(:schema_param, schema_param)
          |> assign(:available_schemas, schemas)
          |> assign(:form_error, nil)
          |> assign_selected_snapshot(
            schema_param,
            failed_snapshot(socket, schema_param, message)
          )
      end
    end

    defp fetch_coverage_for_schema(socket, schema) do
      repo = resolve_repo(socket)
      now = DateTime.utc_now()

      try do
        coverage = Threadline.Health.trigger_coverage(repo: repo, schema: schema)
        snapshot = Snapshot.from_coverage(coverage, last_checked_at: now)

        assign_selected_snapshot(socket, schema, snapshot)
      rescue
        e ->
          message = Exception.message(e)
          Threadline.Telemetry.emit_health_checked_error(e)

          socket
          |> assign_selected_snapshot(schema, failed_snapshot(socket, schema, message))
      end
    end

    defp failed_snapshot(socket, schema, message) do
      previous = socket.assigns[:coverage_for_schema]
      previous_schema = socket.assigns[:coverage_for_schema_name]

      case {previous_schema, previous} do
        {^schema, %Snapshot{last_checked_at: %DateTime{}} = last_good} ->
          %{last_good | error: message}

        _ ->
          %{Snapshot.empty(nil) | error: message}
      end
    end

    defp assign_selected_snapshot(socket, schema, snapshot) do
      socket
      |> assign(:coverage_for_schema, snapshot)
      |> assign(:coverage_for_schema_name, schema)
      |> assign(:threadline_coverage, snapshot)
      |> assign(:threadline_coverage_error, snapshot.error)
    end

    defp resolve_repo(socket) do
      socket.assigns[:threadline_repo] ||
        Application.get_env(:threadline, :ecto_repos, []) |> List.first()
    end

    defp available_schemas(socket) do
      socket
      |> resolve_repo()
      |> CoverageSchemas.available()
    end

    defp last_label(%DateTime{} = ts), do: Presentation.human_time(ts)
    defp last_label(_), do: "never"

    defp coverage_path(base_path, schema) do
      "#{base_path}/coverage?#{URI.encode_query(%{"schema" => schema})}"
    end

    defp schema_options(available_schemas, schema) do
      (["public", schema] ++ List.wrap(available_schemas))
      |> Enum.reject(&is_nil/1)
      |> Enum.map(&to_string/1)
      |> Enum.reject(&(&1 == ""))
      |> Enum.uniq()
      |> Enum.sort()
    end

    defp stale_selected_schema?(%Snapshot{error: error}) when is_binary(error) do
      String.trim(error) != ""
    end

    defp stale_selected_schema?(_), do: false

    defp unavailable_selected_schema?(%Snapshot{error: error, last_checked_at: nil})
         when is_binary(error) do
      String.trim(error) != ""
    end

    defp unavailable_selected_schema?(_), do: false

    defp source_for(table) do
      if table in @baseline, do: "baseline", else: "config"
    end

    defp tooltip_for(table) do
      if table in @baseline do
        "Baseline: schema_migrations"
      else
        "Configured via :expected_uncovered_tables"
      end
    end

    defp timeline_table_path(base_path, table, "public") do
      "#{base_path}/timeline?#{URI.encode_query(%{"table" => table})}"
    end

    defp timeline_table_path(base_path, table, schema) do
      "#{base_path}/timeline?#{URI.encode_query(%{"table_schema" => schema, "table" => table})}"
    end
  end
end
