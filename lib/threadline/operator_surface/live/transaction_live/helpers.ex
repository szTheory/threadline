if Code.ensure_loaded?(Phoenix.LiveView) do
  defmodule Threadline.OperatorSurface.Live.TransactionLive.Helpers do
    @moduledoc false

    alias Threadline.OperatorSurface.Live.TimelineLive.Helpers
    alias Threadline.OperatorSurface.Presentation
    alias Threadline.Query.FilterParams

    # The operator surface mount root (`/audit`). The request path includes
    # `/transactions/:id`, and without this the surface header would append
    # `/coverage` to that and link the wrong page.
    def surface_root(path) when is_binary(path) do
      case Regex.run(~r/^(.*)\/transactions\//, path) do
        [_, root] -> root
        _ -> path
      end
    end

    def surface_root(_), do: nil

    def transaction_record_key(change) do
      case {Helpers.routeable_row_ref(change), change.change_diff["table_pk"]} do
        {id, _} when is_binary(id) ->
          {"Record ID", id, "Copy record ID"}

        {_, key} when is_map(key) and map_size(key) > 0 ->
          value =
            key
            |> Enum.sort()
            |> Enum.map_join(", ", fn {field, value} -> "#{field}=#{record_key_value(value)}" end)

          {"Record key", value, "Copy record key"}

        _ ->
          nil
      end
    end

    def action_actor_label(%{actor_ref: %{type: type, id: id}}) when not is_nil(id),
      do: "#{type}/#{Presentation.truncate_middle(id, 28)}"

    def action_actor_label(%{actor_ref: %{"type" => type, "id" => id}}) when not is_nil(id),
      do: "#{type}/#{Presentation.truncate_middle(id, 28)}"

    def action_actor_label(_), do: nil

    def action_request_id(%{request_id: value}) when is_binary(value) and value != "", do: value
    def action_request_id(_), do: nil

    def action_job_id(%{job_id: value}) when is_binary(value) and value != "", do: value
    def action_job_id(_), do: nil

    def action_reason(%{reason: value}) when is_binary(value) and value != "", do: value
    def action_reason(_), do: nil

    def transaction_actor_path(base_path, %{actor_ref: %{type: type, id: id}})
        when is_binary(base_path) and not is_nil(id),
        do:
          "#{base_path}/actors/#{URI.encode_www_form(to_string(type))}/#{URI.encode_www_form(to_string(id))}"

    def transaction_actor_path(base_path, %{actor_ref: %{"type" => type, "id" => id}})
        when is_binary(base_path) and not is_nil(id),
        do:
          "#{base_path}/actors/#{URI.encode_www_form(to_string(type))}/#{URI.encode_www_form(to_string(id))}"

    def transaction_actor_path(_base_path, _transaction), do: nil

    def transaction_action_label(%{action: %{name: name}}) when is_binary(name) and name != "",
      do: name

    def transaction_action_label(_), do: nil

    def transaction_table_count(changes) do
      count =
        changes
        |> Enum.map(fn change -> change.change_diff["table_name"] end)
        |> Enum.reject(&is_nil/1)
        |> Enum.uniq()
        |> length()

      "#{count} #{if count == 1, do: "table", else: "tables"}"
    end

    # The EXACT full correlation id (never truncated) — UI.Display.ref/1 handles the
    # per-kind visible truncation while binding this full value to data-tl-copy.
    def transaction_correlation_value(%{action: %{correlation_id: correlation_id}})
        when is_binary(correlation_id) and correlation_id != "",
        do: correlation_id

    def transaction_correlation_value(_), do: nil

    def transaction_time(%{occurred_at: %DateTime{} = occurred_at}), do: occurred_at
    def transaction_time(%{inserted_at: %DateTime{} = inserted_at}), do: inserted_at
    def transaction_time(_), do: nil

    def timeline_correlation_path(base_path, correlation_id, nil)
        when is_binary(correlation_id) do
      "#{base_path}/timeline?#{URI.encode_query(%{"correlation_id" => correlation_id})}"
    end

    def timeline_correlation_path(base_path, correlation_id, context_query)
        when is_binary(correlation_id) and is_binary(context_query) do
      filters_raw =
        context_query
        |> URI.decode_query()
        |> Map.put("correlation_id", correlation_id)
        |> FilterParams.filters_raw_from_params()

      query = FilterParams.canonical_query(filters_raw)
      "#{base_path}/timeline?#{query}"
    end

    def timeline_correlation_path(base_path, _correlation_id, _context_query), do: base_path

    def history_path(base_path, table, record_id, timeline_context_query) do
      path = "#{base_path}/history/#{encode_segment(table)}/#{encode_segment(record_id)}"
      append_timeline_context(path, timeline_context_query)
    end

    defp encode_segment(value), do: URI.encode(to_string(value), &URI.char_unreserved?/1)

    # Reuses the timeline's single-key guard so the two surfaces cannot drift:
    # a composite table_pk, `{}`, or `{"id" => nil}` is not routeable and
    # yields no link rather than a link to the wrong row.
    def change_history_path(base_path, change, timeline_context_query) do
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

    def safe_decode_query(query) do
      URI.decode_query(query)
    rescue
      ArgumentError -> %{}
    end

    def timeline_return_path(base_path, nil), do: "#{base_path}/timeline"
    def timeline_return_path(base_path, ""), do: "#{base_path}/timeline"
    def timeline_return_path(base_path, query), do: "#{base_path}/timeline?#{query}"

    def transaction_return_path(base_path, nil), do: base_path
    def transaction_return_path(base_path, ""), do: base_path <> "?origin=timeline"

    def transaction_return_path(base_path, query),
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

    def change_time(value) when is_binary(value) do
      case DateTime.from_iso8601(value) do
        {:ok, dt, _offset} -> Presentation.human_time(dt)
        _ -> value
      end
    end

    def change_time(%DateTime{} = value), do: Presentation.human_time(value)
    def change_time(value), do: inspect(value)

    # Semantic <time datetime=…> attributes require UTC-explicit ISO timestamps.
    def change_datetime(value) when is_binary(value) do
      case DateTime.from_iso8601(value) do
        {:ok, dt, _offset} -> Presentation.exact_time(dt)
        _ -> value
      end
    end

    def change_datetime(%DateTime{} = value), do: Presentation.exact_time(value)
    def change_datetime(value), do: to_string(value)

    defp record_key_value(value) when is_binary(value), do: value
    defp record_key_value(value), do: inspect(value)
  end
end
