if Code.ensure_loaded?(Phoenix.LiveView) do
  defmodule Threadline.OperatorSurface.Live.RowHistoryLive do
    @moduledoc false
    use Phoenix.LiveView

    # This page declares its own form policy, so a change that adds a form control
    # fails the guard in the same diff. See
    # test/threadline/operator_surface/ui_form_policy_contract_test.exs.
    Module.register_attribute(__MODULE__, :ui_form_policy, persist: true)
    @ui_form_policy :formless

    alias Threadline.OperatorSurface.Live.TimelineLive.Helpers
    alias Threadline.OperatorSurface.Presentation
    alias Threadline.OperatorSurface.UI

    def mount(_params, _session, socket) do
      repo =
        socket.assigns[:threadline_repo] || Application.get_env(:threadline, :ecto_repos) |> hd()

      {:ok, assign(socket, :threadline_repo, repo)}
    end

    def handle_params(params, uri, socket) do
      parsed_uri = URI.parse(uri)
      path = parsed_uri.path || ""
      base_path = surface_root(path)
      query_params = decode_query(parsed_uri.query)
      table = params["table"]
      record_id = params["record_id"]

      {origin, context_query} = Helpers.retained_timeline_context(query_params)
      {as_of, snapshot_invalid?} = snapshot_request(params["as_of"])

      {:noreply,
       assign(socket,
         base_path: base_path,
         table: table,
         record_id: record_id,
         context_lost?: origin == :lost,
         as_of: as_of,
         snapshot_invalid?: snapshot_invalid?,
         history_path: row_history_path(base_path, table, record_id, origin, context_query),
         close_path: timeline_path(base_path, origin, context_query)
       )}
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
          <.header base_path={@base_path} table={@table} record_id={@record_id} as_of={@as_of} />
          <.live_component
            module={Threadline.OperatorSurface.Live.RowHistoryComponent}
            id="row-history"
            table={@table}
            record_id={@record_id}
            as_of={@as_of}
            snapshot_invalid?={@snapshot_invalid?}
            base_path={@base_path}
            close_path={@close_path}
            history_path={@history_path}
            return_label="Timeline"
            context_lost?={assigns[:context_lost?] || false}
            threadline_schemas={@threadline_schemas}
            repo={@threadline_repo}
            scope={@threadline_scope}
            scope_query_fn={@threadline_scope_query_fn}
          />
      </UI.Page.shell>
      """
    end

    @doc false
    # The page behind the drawer. Storybook draws the screen with this, so its
    # stories cannot drift from the mounted page.
    attr(:base_path, :string, required: true)
    attr(:table, :string, required: true)
    attr(:record_id, :string, required: true)
    attr(:as_of, :any, default: nil, doc: "The time the URL selects; nil for the latest")
    attr(:static_preview, :boolean, default: false)

    def header(assigns) do
      ~H"""
      <UI.Page.page_header
        title="Row history"
        breadcrumbs={[
          %{label: "Timeline", href: "#{@base_path}/timeline", inert: @static_preview},
          %{label: "Row history - #{@table}"}
        ]}
      >
        <:lede>Inspect the captured state of one row over time, then jump back to the timeline.</:lede>
      </UI.Page.page_header>
      <UI.Page.detail_header title={row_history_detail_title(@table, @record_id)}>
        <:metadata key="Table"><code><%= @table %></code></:metadata>
        <:metadata key="Row id">
          <UI.Display.ref value={@record_id} copy_label="Copy row id" inline />
        </:metadata>
        <:metadata :if={@as_of} key="Selected snapshot">
          <time datetime={Presentation.exact_time(@as_of)} title={Presentation.exact_time(@as_of)}>
            <%= Presentation.human_time(@as_of) %>
          </time>
        </:metadata>
      </UI.Page.detail_header>
      """
    end

    defp snapshot_request(value) when value in [nil, ""], do: {nil, false}

    defp snapshot_request(value) when is_binary(value) do
      case DateTime.from_iso8601(value) do
        {:ok, dt, _offset} -> {dt, false}
        _ -> {nil, true}
      end
    end

    defp snapshot_request(_), do: {nil, true}

    defp decode_query(nil), do: %{}

    defp decode_query(query) do
      URI.decode_query(query)
    rescue
      ArgumentError -> %{}
    end

    defp surface_root(path) when is_binary(path) do
      case Regex.run(~r/^(.*)\/rows\/[^\/]+\/[^\/]+$/, path) do
        [_, root] -> root
        _ -> path
      end
    end

    defp row_history_path(base_path, table, record_id, origin, context_query) do
      path = "#{base_path}/rows/#{encode_segment(table)}/#{encode_segment(record_id)}"
      query = origin_query(origin, context_query)

      if query == "", do: path, else: path <> "?" <> query
    end

    defp timeline_path(base_path, origin, context_query) do
      path = "#{base_path}/timeline"
      query = if origin == :timeline, do: context_query, else: ""

      if query == "", do: path, else: path <> "?" <> query
    end

    defp origin_query(:timeline, context_query),
      do: Enum.join(["origin=timeline", context_query] |> Enum.reject(&(&1 == "")), "&")

    defp origin_query(_origin, _context_query), do: ""

    defp encode_segment(value), do: URI.encode(to_string(value), &URI.char_unreserved?/1)

    defp row_history_detail_title(table, record_id) do
      "#{table} / #{Presentation.short_id(record_id, 14)}"
    end
  end
end
