if Code.ensure_loaded?(Phoenix.LiveView) do
  defmodule Threadline.OperatorSurface.Live.TransactionLive.Helpers do
    @moduledoc false

    alias Threadline.OperatorSurface.Live.TimelineLive.Helpers
    alias Threadline.OperatorSurface.Presentation

    # Without this transformation the surface header would append `/coverage` to
    # the transaction path and produce the wrong destination.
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

    defp record_key_value(value) when is_binary(value), do: value
    defp record_key_value(value), do: inspect(value)
  end
end
