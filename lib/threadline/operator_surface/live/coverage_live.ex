if Code.ensure_loaded?(Phoenix.LiveView) do
  defmodule Threadline.OperatorSurface.Live.CoverageLive do
    @moduledoc false

    use Phoenix.LiveView

    # This page declares its own form capability. Its native schema selector filters
    # coverage and owns the `/audit/coverage?schema=NAME` URL state.
    Module.register_attribute(__MODULE__, :ui_form_policy, persist: true)
    @ui_form_policy {:has_forms, "schema selector owning ?schema= URL state"}

    alias Threadline.Health.CoverageSchemas
    alias Threadline.OperatorSurface.Components.SurfaceHeader
    alias Threadline.OperatorSurface.Coverage.Snapshot
    alias Threadline.OperatorSurface.Live.CoverageLive.Page
    alias Threadline.OperatorSurface.Live.CoverageLive.Rows
    alias Threadline.OperatorSurface.UI
    alias Threadline.OperatorSurface.Unsupported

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
        |> assign(:public_schema?, false)
        |> assign(:form_error, nil)
        # Open fixes are held here so a patch does not close them.
        |> assign(:open_fixes, MapSet.new())
        |> assign(:manual_checks, 0)
        |> assign(:announcement, nil)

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
      # The value is a catalog name, so it is not trimmed: a schema name may
      # contain spaces.
      schema = if schema == "", do: "public", else: schema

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

    def handle_event("toggle-fix", %{"table" => table}, socket) when is_binary(table) do
      if socket.assigns[:threadline_coverage_enabled] &&
           Enum.any?(socket.assigns.coverage_for_schema.entries, &(&1.table == table)) do
        {:noreply, update(socket, :open_fixes, &toggle(&1, table))}
      else
        {:noreply, socket}
      end
    end

    def handle_event("toggle-fix", _params, socket), do: {:noreply, socket}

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

          {:noreply, announce(socket)}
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

    defp toggle(open, table) do
      if MapSet.member?(open, table),
        do: MapSet.delete(open, table),
        else: MapSet.put(open, table)
    end

    # Only a manual check is announced. The count makes a repeated result new.
    defp announce(socket) do
      %{coverage_for_schema: snapshot, coverage_for_schema_name: schema} = socket.assigns
      count = socket.assigns.manual_checks + 1
      text = SurfaceHeader.result_text(snapshot, snapshot.error, schema)

      socket
      |> assign(:manual_checks, count)
      |> assign(:announcement, %{id: count, text: text})
    end

    def render(assigns) do
      ~H"""
      <UI.Page.shell
        theme={@threadline_theme}
        time={@threadline_time}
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
            <Page.body
              schema_param={@schema_param}
              form_error={@form_error}
              public?={@public_schema?}
              snapshot={@coverage_for_schema}
              available_schemas={@available_schemas}
              base_path={@base_path}
              open_fixes={@open_fixes}
              announcement={@announcement}
            />
          <% else %>
            <Threadline.OperatorSurface.Components.UnsupportedView.unsupported_view
              descriptor={Unsupported.descriptor(:coverage_unavailable)}
            />
          <% end %>
      </UI.Page.shell>
      """
    end

    defdelegate coverage_table(assigns), to: Rows
    defdelegate invalid_schema(assigns), to: Page

    defp schema_display(schema) when is_binary(schema) do
      if CoverageSchemas.displayable?(schema), do: schema, else: "Invalid schema"
    end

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
          socket
          |> assign(:schema_param, schema)
          |> assign_schema_options([schema])
          |> assign(:form_error, nil)
          |> fetch_coverage_for_schema(schema)

        {:invalid, message} ->
          socket
          |> assign(:schema_param, schema_display(schema_param))
          |> assign_schema_options([])
          |> assign_selected_snapshot(nil, Snapshot.empty(nil))
          |> assign(:form_error, message)

        {:unavailable, message} ->
          socket
          |> assign(:schema_param, schema_param)
          # The database just failed; asking it about `public` again would only
          # emit the error event a second time.
          |> assign_schema_options([schema_param], check_public?: false)
          |> assign(:form_error, nil)
          |> assign_selected_snapshot(
            schema_param,
            Snapshot.failed(socket.assigns[:coverage_for_schema], schema_param, message)
          )
      end
    end

    # The selector offers only what opens: the listed schemas, `public` when it
    # exists, and `current` (a validated or uncheckable selection). A rejected
    # value is never added.
    defp assign_schema_options(socket, current, opts \\ []) do
      listed =
        case safe_available_schemas(socket) do
          {:ok, available} -> available
          {:error, :unavailable} -> []
        end

      public? =
        "public" in listed or
          (Keyword.get(opts, :check_public?, true) and
             match?({:ok, _}, safe_validate_schema(socket, "public")))

      options =
        (listed ++ current ++ if(public?, do: ["public"], else: []))
        |> Enum.reject(&(&1 == ""))
        |> Enum.uniq()
        |> Enum.sort()

      socket
      |> assign(:available_schemas, options)
      |> assign(:public_schema?, public?)
    end

    defp fetch_coverage_for_schema(socket, schema) do
      snapshot =
        Snapshot.load(resolve_repo(socket), schema, socket.assigns[:coverage_for_schema])

      assign_selected_snapshot(socket, schema, snapshot)
    end

    defp assign_selected_snapshot(socket, schema, snapshot) do
      socket
      |> reset_on_new_schema(schema)
      |> assign(:coverage_for_schema, snapshot)
      |> assign(:coverage_for_schema_name, schema)
      |> assign(:threadline_coverage, snapshot)
      |> assign(:threadline_coverage_error, snapshot.error)
    end

    # Another schema's rows start closed and unannounced.
    defp reset_on_new_schema(socket, schema) do
      if socket.assigns[:coverage_for_schema_name] == schema do
        socket
      else
        socket
        |> assign(:open_fixes, MapSet.new())
        |> assign(:announcement, nil)
      end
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
  end
end
