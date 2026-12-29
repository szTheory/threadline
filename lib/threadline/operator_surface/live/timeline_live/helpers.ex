if Code.ensure_loaded?(Phoenix.LiveView) do
  defmodule Threadline.OperatorSurface.Live.TimelineLive.Helpers do
    @moduledoc false

    alias Threadline.OperatorSurface.Presentation
    alias Threadline.Query
    alias Threadline.Query.FilterParams

    @default_window_hours 24
    @active_filter_keys ~w(table_schema table actor_kind actor_id correlation_id)

    @doc false
    def default_window_hours, do: @default_window_hours

    @doc false
    def actor_path(base_path, change) when is_binary(base_path) do
      case actor_ref(change) do
        {type, id} when is_binary(type) and is_binary(id) and id != "" ->
          "#{base_path}/actors/#{URI.encode_www_form(type)}/#{URI.encode_www_form(id)}"

        _ ->
          nil
      end
    end

    def actor_path(_base_path, _change), do: nil

    @doc false
    def actor_ref(%{transaction: %{actor_ref: %{type: type, id: id}}}) when not is_nil(id),
      do: {to_string(type), to_string(id)}

    def actor_ref(%{transaction: %{actor_ref: %{"type" => type, "id" => id}}})
        when not is_nil(id),
        do: {to_string(type), to_string(id)}

    def actor_ref(%{transaction: %{actor_ref: %{type: :anonymous}}}), do: {"anonymous", nil}
    def actor_ref(%{transaction: %{actor_ref: %{"type" => "anonymous"}}}), do: {"anonymous", nil}
    def actor_ref(_), do: nil

    @doc false
    def correlation_id(%{transaction: %{action: %{correlation_id: correlation_id}}})
        when is_binary(correlation_id) and correlation_id != "",
        do: correlation_id

    def correlation_id(_), do: nil

    @doc false
    def correlation_path(base_path, correlation_id) when is_binary(correlation_id) do
      "#{base_path}?#{URI.encode_query(%{"correlation_id" => correlation_id})}"
    end

    def correlation_path(base_path, _correlation_id), do: base_path

    @doc false
    def transaction_path(base_path, transaction_id, filters_raw, preserve_empty_from?)
        when is_binary(base_path) and is_map(filters_raw) and is_boolean(preserve_empty_from?) do
      path = "#{base_path}/transactions/#{encode_segment(transaction_id)}"

      case timeline_origin_query(filters_raw, preserve_empty_from?) do
        {:ok, query} -> path <> "?" <> query
        :error -> path
      end
    end

    @doc false
    def table_ref(%{table_name: table_name}), do: Presentation.secondary_ref(table_name, 30)
    def table_ref(_change), do: Presentation.secondary_ref("", 30)

    @doc false
    def routeable_row_ref(change) do
      case routeable_row_identity(change) do
        {_table, record_id} -> record_id
        nil -> nil
      end
    end

    @doc false
    def safe_row_history_path(base_path, change, schemas)
        when is_binary(base_path) and is_map(schemas) do
      safe_row_history_path(base_path, change, schemas, %{})
    end

    def safe_row_history_path(_base_path, _change, _schemas), do: nil

    def safe_row_history_path(base_path, change, schemas, filters_raw)
        when is_binary(base_path) and is_map(schemas) and is_map(filters_raw) do
      safe_row_history_path(base_path, change, schemas, filters_raw, false)
    end

    def safe_row_history_path(_base_path, _change, _schemas, _filters_raw), do: nil

    def safe_row_history_path(
          base_path,
          change,
          schemas,
          filters_raw,
          preserve_empty_from?
        )
        when is_binary(base_path) and is_map(schemas) and is_map(filters_raw) and
               is_boolean(preserve_empty_from?) do
      with {table, record_id} <- routeable_row_identity(change),
           route_table when is_binary(route_table) <-
             row_history_route_table(schemas, table, host_table_schema(change)) do
        row_history_path(base_path, route_table, record_id, filters_raw, preserve_empty_from?)
      else
        _ ->
          nil
      end
    end

    def safe_row_history_path(_base_path, _change, _schemas, _filters_raw, _preserve_empty_from?),
      do: nil

    @doc false
    def row_history_path(base_path, table, record_id, filters_raw, preserve_empty_from?) do
      path = "#{base_path}/rows/#{encode_segment(table)}/#{encode_segment(record_id)}"

      case timeline_origin_query(filters_raw, preserve_empty_from?) do
        {:ok, query} -> path <> "?" <> query
        :error -> path
      end
    end

    @timeline_filter_keys ~w(from to table_schema table actor_kind actor_id correlation_id)
    @unsupported_filters "These Timeline filters are not supported. Update the filters before applying them."
    @inverted_window "Choose an end time on or after the start time."

    # Validate the original UI/stored input before normalization can discard it.
    # The shared parser deliberately keeps its unknown-key-dropping contract.
    @doc false
    def validate_ui_filter_input(%{} = params) do
      cond do
        not Enum.all?(params, fn {key, value} -> is_binary(key) and is_binary(value) end) ->
          {:error, @unsupported_filters}

        map_size(params) > 0 and map_size(Map.take(params, @timeline_filter_keys)) == 0 ->
          {:error, @unsupported_filters}

        true ->
          with {:ok, filters} <- FilterParams.parse(params),
               :ok <- validate_timeline_window(filters[:from], filters[:to]),
               :ok <- validate_timeline_filters(filters) do
            {:ok, filters}
          else
            {:error, message} -> {:error, message}
          end
      end
    end

    def validate_ui_filter_input(_params), do: {:error, @unsupported_filters}

    defp validate_timeline_window(%DateTime{} = from, %DateTime{} = to) do
      if DateTime.compare(from, to) == :gt, do: {:error, @inverted_window}, else: :ok
    end

    defp validate_timeline_window(_from, _to), do: :ok

    @doc false
    def retained_timeline_context(%{} = params) do
      case params["origin"] do
        "timeline" ->
          filter_params = Map.drop(params, ["origin", "as_of"])

          case validate_ui_filter_input(filter_params) do
            {:ok, _filters} ->
              query = FilterParams.canonical_query(filter_params)
              query = preserve_empty_from(query, filter_params["from"] == "")
              {:timeline, query}

            _ ->
              {:lost, ""}
          end

        origin when origin in [nil, ""] ->
          {:default, ""}

        _ ->
          {:lost, ""}
      end
    end

    def retained_timeline_context(_params), do: {:lost, ""}

    @doc false
    def timeline_filter_query(%{} = params) do
      if params["origin"] == "timeline" do
        filters_raw = FilterParams.filters_raw_from_params(params)
        preserve_empty_from? = Map.has_key?(params, "from") and params["from"] == ""

        validated_filter_query(filters_raw, preserve_empty_from?)
      else
        :error
      end
    end

    def timeline_filter_query(_params), do: :error

    defp timeline_origin_query(filters_raw, preserve_empty_from?) do
      case validated_filter_query(filters_raw, preserve_empty_from?) do
        {:ok, filter_query} ->
          {:ok, Enum.join(Enum.reject(["origin=timeline", filter_query], &(&1 == "")), "&")}

        :error ->
          :error
      end
    end

    defp preserve_empty_from(query, true) do
      cond do
        query == "" -> "from="
        String.starts_with?(query, "from=") -> query
        true -> "from=&" <> query
      end
    end

    defp preserve_empty_from(query, false), do: query

    defp validated_filter_query(filters_raw, preserve_empty_from?) do
      with {:ok, filters} <- FilterParams.parse(filters_raw),
           :ok <- validate_timeline_filters(filters) do
        query = FilterParams.canonical_query(filters_raw)
        {:ok, preserve_empty_from(query, preserve_empty_from?)}
      else
        _ -> :error
      end
    end

    defp validate_timeline_filters(filters) do
      Query.validate_timeline_filters!(filters)
    rescue
      error in ArgumentError -> {:error, error.message}
    end

    defp row_history_route_table(schemas, table, table_schema) when is_map(schemas) do
      schema = normalize_host_table_schema(table_schema)
      table = String.trim(table)

      case row_history_schema_for_table(schemas, table, schema) do
        nil -> nil
        _schema -> row_history_table_identity(table, schema)
      end
    end

    defp row_history_schema_for_table(_schemas, "", _schema), do: nil

    defp row_history_schema_for_table(schemas, table, "public") do
      schema_for_public_table(schemas, table)
    end

    defp row_history_schema_for_table(schemas, table, schema) do
      Map.get(schemas, "#{schema}.#{table}")
    end

    defp row_history_table_identity(table, "public"), do: table
    defp row_history_table_identity(table, schema), do: "#{schema}.#{table}"

    defp schema_for_public_table(schemas, table) when is_map(schemas) do
      case Map.fetch(schemas, table) do
        {:ok, schema} -> schema
        :error -> Enum.find_value(schemas, &atom_key_schema(&1, table))
      end
    end

    defp atom_key_schema({key, schema}, table) when is_atom(key) do
      if Atom.to_string(key) == table, do: schema
    end

    defp atom_key_schema(_entry, _table), do: nil

    defp host_table_schema(%{table_schema: table_schema}),
      do: normalize_host_table_schema(table_schema)

    defp host_table_schema(%{change_diff: %{} = diff}) do
      diff
      |> Map.get("table_schema", Map.get(diff, :table_schema))
      |> normalize_host_table_schema()
    end

    defp host_table_schema(_change), do: "public"

    defp normalize_host_table_schema(schema) when is_binary(schema) do
      case String.trim(schema) do
        "" -> "public"
        value -> value
      end
    end

    defp normalize_host_table_schema(_schema), do: "public"

    defp routeable_row_identity(%{table_name: table, table_pk: table_pk}),
      do: routeable_row_identity(table, table_pk)

    defp routeable_row_identity(%{change_diff: %{} = diff}) do
      table = Map.get(diff, "table_name") || Map.get(diff, :table_name)
      table_pk = Map.get(diff, "table_pk") || Map.get(diff, :table_pk)

      routeable_row_identity(table, table_pk)
    end

    defp routeable_row_identity(_change), do: nil

    defp routeable_row_identity(table, %{} = table_pk) when is_binary(table) do
      table = String.trim(table)

      with true <- table != "",
           [{_key, value}] <- Map.to_list(table_pk),
           true <- routeable_row_value?(value) do
        {table, to_string(value)}
      else
        _ -> nil
      end
    end

    defp routeable_row_identity(_table, _table_pk), do: nil

    defp routeable_row_value?(value) when is_binary(value), do: String.trim(value) != ""
    defp routeable_row_value?(value) when is_integer(value), do: true
    defp routeable_row_value?(value) when is_float(value), do: true
    defp routeable_row_value?(_value), do: false

    defp encode_segment(value), do: URI.encode(to_string(value), &URI.char_unreserved?/1)

    # Renders the match count for the status line:
    # - At/above the cap (10_001) → "10,000+" so the UI does not imply an exact count
    # - Below the cap → exact integer with thousands separators
    @doc false
    def filter_window_summary(%{} = raw) do
      from_raw = Map.get(raw, "from", "")
      to_raw = Map.get(raw, "to", "")

      with {:ok, %DateTime{} = from} <- parse_window_datetime(from_raw),
           {:ok, %DateTime{} = to} <- parse_window_datetime(to_raw) do
        detail = "#{format_window_datetime(from)} to #{format_window_datetime(to)}"

        %{
          label: window_duration_label(from, to),
          detail: detail,
          title: detail
        }
      else
        {:ok, nil} ->
          partial_window_summary(from_raw, to_raw)

        {:error, _reason} ->
          %{
            label: "Custom",
            detail: "Invalid date value",
            title: "Invalid date value"
          }
      end
    end

    def filter_window_summary(_), do: default_window_summary()

    @doc false
    def active_filter_pairs(%{} = raw) do
      Enum.flat_map(@active_filter_keys, fn key ->
        case Map.get(raw, key) do
          value when is_binary(value) and value != "" -> [{filter_label(key), value}]
          _ -> []
        end
      end)
    end

    def active_filter_pairs(_), do: []

    @doc false
    def removable_filter_entries(%{} = raw) do
      table_entries(raw) ++ actor_entries(raw) ++ request_entries(raw)
    end

    def removable_filter_entries(_), do: []

    defp actor_entries(raw) do
      actor_kind = filter_text(raw, "actor_kind")
      actor_id = filter_text(raw, "actor_id")

      cond do
        actor_kind == "" and actor_id == "" -> []
        actor_kind == "anonymous" -> [{"actor", "Actor", "Anonymous"}]
        actor_kind != "" and actor_id != "" -> [{"actor", "Actor", "#{actor_id} (#{actor_kind})"}]
        actor_kind != "" -> [{"actor", "Actor type", actor_kind}]
        true -> [{"actor", "Actor ID", actor_id}]
      end
    end

    defp table_entries(raw) do
      Enum.flat_map([{"table_schema", "Schema"}, {"table", "Table"}], fn {key, label} ->
        filter_entry(raw, key, label)
      end)
    end

    defp filter_entry(raw, key, label) do
      case Map.get(raw, key) do
        value when is_binary(value) and value != "" -> [{key, label, value}]
        _ -> []
      end
    end

    defp request_entries(raw) do
      case Map.get(raw, "correlation_id") do
        value when is_binary(value) and value != "" ->
          [{"correlation_id", "Request or job ID", value}]

        _ ->
          []
      end
    end

    defp filter_text(raw, key) do
      case Map.get(raw, key) do
        value when is_binary(value) -> value
        _ -> ""
      end
    end

    @doc false
    def remove_filter_path(base_path, filters_raw, key)
        when is_binary(base_path) and is_map(filters_raw) and is_binary(key) do
      next_filters = drop_filter(filters_raw, key)

      case FilterParams.canonical_query(next_filters) do
        "" -> base_path
        query -> base_path <> "?" <> query
      end
    end

    def remove_filter_path(_base_path, _filters_raw, _key), do: nil

    defp drop_filter(filters_raw, "window"), do: Map.drop(filters_raw, ["from", "to"])

    defp drop_filter(filters_raw, key) when key in ["actor", "actor_kind", "actor_id"],
      do: Map.drop(filters_raw, ["actor_kind", "actor_id"])

    defp drop_filter(filters_raw, key), do: Map.delete(filters_raw, key)

    @doc false
    def saved_search_summary(%{} = filters_raw) do
      filters_summary =
        filters_raw
        |> active_filter_pairs()
        |> Enum.map_join(", ", fn {label, value} -> "#{label}: #{value}" end)

      [filter_window_summary(filters_raw).detail, filters_summary]
      |> Enum.reject(&(&1 in [nil, ""]))
      |> Enum.join(", ")
    end

    def saved_search_summary(_), do: "Timeline filters"

    @doc false
    def advanced_filter_count(%{} = raw) do
      raw
      |> Map.take(["table_schema", "correlation_id"])
      |> Enum.count(fn {_key, value} -> is_binary(value) and value != "" end)
    end

    def advanced_filter_count(_), do: 0

    defp parse_window_datetime(value) when value in [nil, ""], do: {:ok, nil}

    defp parse_window_datetime(value) when is_binary(value) do
      padded =
        cond do
          String.ends_with?(value, "Z") -> value
          String.length(value) == 16 -> value <> ":00Z"
          String.length(value) == 19 -> value <> "Z"
          true -> value
        end

      case DateTime.from_iso8601(padded) do
        {:ok, dt, _offset} -> {:ok, dt}
        _ -> {:error, :invalid_datetime}
      end
    end

    defp parse_window_datetime(_), do: {:error, :invalid_datetime}

    defp partial_window_summary("", "") do
      %{label: "All dates", detail: "No date filter applied", title: "No date filter applied"}
    end

    defp partial_window_summary(from_raw, "") when is_binary(from_raw) do
      case parse_window_datetime(from_raw) do
        {:ok, %DateTime{} = from} ->
          detail = "From #{format_window_datetime(from)}"
          %{label: "From", detail: detail, title: detail}

        _ ->
          %{label: "Custom", detail: "Invalid date value", title: "Invalid date value"}
      end
    end

    defp partial_window_summary("", to_raw) when is_binary(to_raw) do
      case parse_window_datetime(to_raw) do
        {:ok, %DateTime{} = to} ->
          detail = "Until #{format_window_datetime(to)}"
          %{label: "Until", detail: detail, title: detail}

        _ ->
          %{label: "Custom", detail: "Invalid date value", title: "Invalid date value"}
      end
    end

    defp partial_window_summary(_from_raw, _to_raw),
      do: %{label: "Custom", detail: "Invalid date value", title: "Invalid date value"}

    defp default_window_summary do
      %{
        label: "Last 24h",
        detail: "Default rolling window",
        title: "Default rolling 24 hour window"
      }
    end

    defp window_duration_label(%DateTime{} = from, %DateTime{} = to) do
      seconds = DateTime.diff(to, from, :second)

      cond do
        seconds == @default_window_hours * 3600 ->
          "24h"

        seconds > 0 and rem(seconds, 86_400) == 0 and seconds <= 86_400 * 14 ->
          "#{div(seconds, 86_400)}d"

        seconds > 0 and rem(seconds, 3600) == 0 and seconds < 86_400 ->
          "#{div(seconds, 3600)}h"

        true ->
          "Custom"
      end
    end

    defp format_window_datetime(%DateTime{} = dt) do
      "#{dt.year}-#{pad2(dt.month)}-#{pad2(dt.day)} #{pad2(dt.hour)}:#{pad2(dt.minute)} UTC"
    end

    defp pad2(value) when is_integer(value) and value < 10, do: "0#{value}"
    defp pad2(value) when is_integer(value), do: Integer.to_string(value)

    defp filter_label("table_schema"), do: "host schema"
    defp filter_label("actor_kind"), do: "actor kind"
    defp filter_label("actor_id"), do: "actor id"
    defp filter_label("correlation_id"), do: "request or job ID"
    defp filter_label(key), do: key

    @doc false
    def invalid_filter_message(@unsupported_filters), do: @unsupported_filters
    def invalid_filter_message(@inverted_window), do: @inverted_window

    def invalid_filter_message("actor id is required for non-anonymous actors"),
      do: "Enter an actor ID to apply this filter."

    def invalid_filter_message("actor kind is required when actor id is present"),
      do: "Choose an actor kind to apply this filter."

    def invalid_filter_message(message) do
      target = invalid_filter_target(message)

      "Timeline filters could not be applied. Fix the #{target} filter, then apply filters again. #{message}"
    end

    defp invalid_filter_target(message) when is_binary(message) do
      cond do
        String.contains?(message, "correlation_id") -> "request or job ID"
        String.contains?(message, "actor_kind") -> "actor kind"
        String.contains?(message, "actor_id") -> "actor id"
        String.contains?(message, "table_schema") -> "host schema"
        String.contains?(message, "table") -> "table"
        String.starts_with?(message, "invalid datetime:") -> "time window"
        true -> "named"
      end
    end

    defp invalid_filter_target(_message), do: "named"

    # Table suggestions and the unknown-table message read only the permitted
    # coverage snapshot, which lists `public`. A denied, failed or stale check
    # names no table and claims nothing. Audited means a trigger is recording:
    # a table that needs a fix counts only if its trigger still fires.
    @doc false
    def audited_tables(snapshot) do
      if coverage_known?(snapshot),
        do: for(%{coverage: :covered, table: table} <- snapshot.entries, do: table),
        else: []
    end

    @doc false
    def unknown_table?(filters, snapshot) do
      table = Keyword.get(filters, :table)

      not is_nil(table) and coverage_known?(snapshot) and
        Keyword.get(filters, :table_schema) in [nil, "public"] and
        table not in audited_tables(snapshot)
    end

    defp coverage_known?(%{schema: "public", error: nil, last_checked_at: %DateTime{}}), do: true
    defp coverage_known?(_snapshot), do: false

    @doc false
    def unknown_table_message(table, audited_tables) do
      table_name =
        table
        |> to_string()
        |> String.trim()
        |> case do
          "" -> "selected table"
          value -> value
        end

      # Only `public` was checked, and a blank Table schema queries every one.
      base =
        "No audited table named `#{table_name}` in the public schema. Select an audited table or clear the table filter."

      case audited_tables do
        [] -> base
        tables -> base <> " Audited tables: " <> Enum.join(tables, ", ")
      end
    end

    # Distinguish the two successful empty states: a first-run empty (no narrowing
    # filter beyond the time window) is `never` (history icon); a filtered-but-empty
    # result is `no_data` (funnel icon). AsyncResult/empty cannot make this call —
    # the page author branches it from whether a narrowing filter is active.
    @timeline_narrowing_filters ~w(table table_schema actor_kind actor_id correlation_id)

    defp timeline_filters_active?(%{} = raw) do
      Enum.any?(@timeline_narrowing_filters, fn key ->
        value = Map.get(raw, key)
        is_binary(value) and String.trim(value) != ""
      end)
    end

    defp timeline_filters_active?(_), do: false

    defp timeline_empty_reason(_raw, true), do: :future_window

    defp timeline_empty_reason(raw, false),
      do: if(timeline_filters_active?(raw), do: :filtered, else: :first_run)

    @doc false
    def timeline_empty_variant(raw, future_window_empty) do
      case timeline_empty_reason(raw, future_window_empty) do
        :filtered -> "no_data"
        _ -> "never"
      end
    end

    @doc false
    def timeline_empty_icon(raw, future_window_empty) do
      case timeline_empty_reason(raw, future_window_empty) do
        :filtered -> :funnel
        _ -> :history
      end
    end

    @doc false
    def timeline_empty_title(raw, future_window_empty) do
      case timeline_empty_reason(raw, future_window_empty) do
        :future_window -> "No captured changes in this time window"
        :first_run -> "No captured changes in this window"
        :filtered -> "No changes match these filters"
      end
    end

    @doc false
    def timeline_empty_body(raw, future_window_empty) do
      case timeline_empty_reason(raw, future_window_empty) do
        :future_window ->
          "This window has no matching changes, but Threadline has audit data outside it. Move the window back toward recent activity or clear filters."

        :first_run ->
          "No audit changes were captured in this window. Reset to last 24h or widen the time range."

        :filtered ->
          "Try a wider date range or adjust the filters, then apply again."
      end
    end

    @doc false
    def timeline_empty_action_label(raw, future_window_empty) do
      case timeline_empty_reason(raw, future_window_empty) do
        :first_run -> "Reset to last 24h"
        _ -> "Clear filters"
      end
    end

    @doc false
    def op_row_modifier(op) do
      case op |> to_string() |> String.downcase() do
        "insert" -> "tl-change--insert"
        "update" -> "tl-change--update"
        "delete" -> "tl-change--delete"
        _ -> nil
      end
    end

    def canonical_filters(filters_raw) do
      case FilterParams.canonical_query(filters_raw) do
        "" -> %{"from" => ""}
        query -> URI.decode_query(query)
      end
    end

    def future_leaning_window?(filters) do
      now = DateTime.utc_now()

      filters
      |> Keyword.take([:from, :to])
      |> Enum.any?(fn {_key, value} ->
        match?(%DateTime{}, value) and DateTime.compare(value, now) == :gt
      end)
    end
  end
end
