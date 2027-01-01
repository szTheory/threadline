if Code.ensure_loaded?(Phoenix.LiveView) do
  defmodule Threadline.OperatorSurface.Live.RowHistoryComponent do
    @moduledoc false
    use Phoenix.LiveComponent

    alias Threadline.OperatorSurface.Live.RowHistoryView
    alias Threadline.OperatorSurface.Live.TimelineLive.Helpers

    def update(assigns, socket) do
      schemas = assigns[:threadline_schemas] || %{}
      table = to_string(assigns.table)
      record_id = to_string(assigns.record_id)
      schema_module = schema_for_table(schemas, table)
      snapshot_invalid? = assigns[:snapshot_invalid?] || false

      socket =
        socket
        |> assign(assigns)
        |> assign(:table, table)
        |> assign(:record_id, record_id)
        |> assign(:snapshot_invalid?, snapshot_invalid?)
        |> assign(:scoped, not is_nil(assigns[:scope]))
        |> assign_new(:close_path, fn -> assigns[:base_path] end)
        |> assign_new(:return_label, fn -> "Timeline" end)
        |> assign_new(:context_lost?, fn -> false end)
        |> assign_new(:history_path, fn ->
          "#{assigns[:base_path]}/history/#{encode_segment(table)}/#{encode_segment(record_id)}"
        end)

      if schema_module do
        row_history_opts = [
          repo: assigns.repo,
          scope: assigns[:scope],
          scope_query_fn: assigns[:scope_query_fn],
          limit: :infinity
        ]

        as_of_opts = [
          repo: assigns.repo,
          scope: assigns[:scope],
          scope_query_fn: assigns[:scope_query_fn]
        ]

        try do
          history =
            schema_module
            |> Threadline.row_history(assigns.record_id, row_history_opts)
            |> Enum.map(& &1.audit_change)

          {as_of_dt, snapshot_result} =
            if snapshot_invalid? do
              {nil, nil}
            else
              dt =
                assigns.as_of ||
                  if history != [], do: hd(history).captured_at, else: DateTime.utc_now()

              {dt, Threadline.as_of(schema_module, assigns.record_id, dt, as_of_opts)}
            end

          {:ok,
           socket
           |> assign(:error, nil)
           |> assign(:retryable, false)
           |> assign(:history, history)
           |> assign(:snapshot_result, snapshot_result)
           |> assign(:as_of_dt, as_of_dt)}
        rescue
          _error in DBConnection.ConnectionError ->
            {:ok,
             socket
             |> assign(:error, unavailable_message(socket.assigns.return_label))
             |> assign(:retryable, true)
             |> assign(:history, [])
             |> assign(:snapshot_result, nil)}

          e in ArgumentError ->
            {:ok,
             assign(
               socket,
               :error,
               "Row history could not be loaded for this key: " <> Exception.message(e)
             )
             |> assign(:retryable, false)}
        end
      else
        {:ok,
         assign(
           socket,
           :error,
           "Row history isn’t set up for #{assigns.table}. Ask your developers to add it to the operator surface’s schemas option."
         )
         |> assign(:retryable, false)}
      end
    end

    def handle_event("retry", _params, socket) do
      retry_assigns =
        Map.take(socket.assigns, [
          :id,
          :table,
          :record_id,
          :as_of,
          :snapshot_invalid?,
          :base_path,
          :close_path,
          :return_label,
          :context_lost?,
          :history_path,
          :threadline_schemas,
          :repo,
          :scope,
          :scope_query_fn
        ])

      {:ok, socket} = update(retry_assigns, socket)
      {:noreply, socket}
    end

    def handle_event("update-as-of", %{"as_of" => value}, socket) when is_binary(value) do
      candidate =
        cond do
          String.length(value) == 16 -> value <> ":00Z"
          Regex.match?(~r/T\d{2}:\d{2}:\d{2}(?:\.\d+)?$/, value) -> value <> "Z"
          true -> value
        end

      requested =
        case DateTime.from_iso8601(candidate) do
          {:ok, dt, _offset} -> dt
          _ -> value
        end

      {:noreply, push_patch(socket, to: as_of_path(socket.assigns.history_path, requested))}
    end

    def handle_event("update-as-of", _params, socket) do
      {:noreply, assign(socket, snapshot_invalid?: true, as_of_dt: nil, snapshot_result: nil)}
    end

    def render(assigns) do
      RowHistoryView.drawer(assigns)
    end

    defp schema_for_table(schemas, table) when is_map(schemas) do
      case Map.fetch(schemas, table) do
        {:ok, schema} ->
          schema

        :error ->
          Enum.find_value(schemas, &schema_for_atom_key(&1, table))
      end
    end

    defp schema_for_table(_schemas, _table), do: nil

    defp schema_for_atom_key({key, schema}, table) when is_atom(key) do
      if Atom.to_string(key) == table, do: schema
    end

    defp schema_for_atom_key(_entry, _table), do: nil

    defp as_of_path(history_path, %DateTime{} = as_of),
      do: as_of_path(history_path, DateTime.to_iso8601(as_of))

    defp as_of_path(history_path, as_of) when is_binary(as_of) do
      uri = URI.parse(history_path)
      params = if uri.query, do: URI.decode_query(uri.query), else: %{}
      origin_query = timeline_origin_query(params)
      as_of_query = if as_of == "", do: "", else: URI.encode_query(%{"as_of" => as_of})
      query = Enum.reject([origin_query, as_of_query], &(&1 == "")) |> Enum.join("&")
      path = uri.path || history_path

      if query == "", do: path, else: path <> "?" <> query
    end

    defp timeline_origin_query(params) do
      case Helpers.timeline_filter_query(params) do
        {:ok, filter_query} ->
          Enum.join(Enum.reject(["origin=timeline", filter_query], &(&1 == "")), "&")

        :error ->
          ""
      end
    end

    defp unavailable_message("Timeline"),
      do: "Row history is unavailable. Retry row history or return to Timeline."

    defp unavailable_message(_return_label),
      do: "Row history is unavailable. Retry row history or return to the transaction."

    defp encode_segment(value), do: URI.encode(to_string(value), &URI.char_unreserved?/1)
  end
end
