defmodule Threadline.Health.CaptureFunction do
  @moduledoc false

  # Which columns a capture function hides, read from its body. It knows the
  # statements this and earlier releases write. A body that shapes or records
  # the row any other way was changed by hand, and regenerating it could store
  # what it hides, so it is reported as `:unknown`. A body that only returns
  # does nothing, so it hides nothing. Pure.

  # A value up to the statement's end, skipping semicolons inside literals. The
  # generator assigns with `:=` only; `=` is matched so it is not passed by.
  @assignment ~S/\bv_(data_after|row)\s*(:?=)\s*((?:'(?:[^']|'')*'|[^';])*);/
  # A query writing into the row, which the generator never does.
  @written_into ~S/\bINTO\s+(?:STRICT\s+)?v_(?:data_after|row)\b/
  # An insert into the change table, from its column list on.
  @insert ~S/\bINSERT\s+INTO\s+(?:[\w"]+\.)?"?audit_changes"?\s*((?:'(?:[^']|'')*'|[^';])*);/
  # What the generator lists and records: with before-values, without them, and
  # as the first release wrote it. Held without whitespace.
  @columns "id, transaction_id, table_schema, table_name, table_pk, op, data_after, changed_fields"
  @values "gen_random_uuid(), v_tx_id, TG_TABLE_SCHEMA, TG_TABLE_NAME, v_table_pk, " <>
            "lower(TG_OP), v_data_after, v_changed_fields"
  @inserts (for {column, value} <- [
                  {"changed_from, ", "v_changed_from, "},
                  {"changed_from, ", "NULL::jsonb, "},
                  {"", ""}
                ] do
              "(#{@columns}, #{column}captured_at) VALUES (#{@values}, #{value}clock_timestamp())"
              |> String.split()
              |> Enum.join()
            end)
  @literal ~S/'((?:[^']|'')*)'/
  @returns_only ~S/\A\s*BEGIN\s+RETURN\s+(NULL|NEW|OLD)\s*;\s*END\s*;?\s*\z/

  @doc false
  @spec redacted_columns(String.t()) :: [String.t()] | :unknown
  def redacted_columns(source) do
    if Regex.match?(Regex.compile!(@returns_only, "i"), source), do: [], else: read(source)
  end

  defp read(source) do
    if records_as_written?(source) and
         not Regex.match?(Regex.compile!(@written_into, "i"), source),
       do: hidden_columns(source),
       else: :unknown
  end

  # Every insert into the change table is one the generator writes.
  defp records_as_written?(source) do
    case @insert |> Regex.compile!("is") |> Regex.scan(source, capture: :all_but_first) do
      [] -> false
      inserts -> Enum.all?(inserts, fn [rest] -> Enum.join(String.split(rest)) in @inserts end)
    end
  end

  defp hidden_columns(source) do
    hidden =
      @assignment
      |> Regex.compile!("si")
      |> Regex.scan(source, capture: :all_but_first)
      |> Enum.map(fn
        [variable, ":=", value] -> hidden(String.downcase(variable), value)
        [_variable, "=", _value] -> :unknown
      end)

    # Without the row ever being taken whole, this is not a body Threadline wrote.
    if :unknown in hidden or not Enum.any?(hidden, &(&1 == :whole)),
      do: :unknown,
      else: hidden |> Enum.reject(&(&1 == :whole)) |> Enum.concat() |> Enum.uniq()
  end

  defp hidden("row", value) do
    if String.trim(value) in ["to_jsonb(OLD)", "to_jsonb(NEW)"], do: [], else: :unknown
  end

  defp hidden("data_after", value) do
    value = String.trim(value)

    cond do
      value in ["v_row", "to_jsonb(NEW)"] -> :whole
      value == "NULL" -> []
      true -> excluded(value) || masked(value) || :unknown
    end
  end

  # v_data_after - 'column'
  defp excluded(value) do
    case Regex.run(Regex.compile!("\\Av_data_after\\s*-\\s*#{@literal}\\z"), value) do
      [_, column] -> [unquote_literal(column)]
      nil -> nil
    end
  end

  # v_data_after || jsonb_build_object('column', to_jsonb('placeholder'::text), ...)
  defp masked(value) do
    pair = "#{@literal},\\s*to_jsonb\\('(?:[^']|'')*'::text\\)"
    whole = "\\Av_data_after\\s*\\|\\|\\s*jsonb_build_object\\(#{pair}(?:,\\s*#{pair})*\\)\\z"

    if Regex.match?(Regex.compile!(whole, "s"), value) do
      pair
      |> Regex.compile!("s")
      |> Regex.scan(value, capture: :all_but_first)
      |> Enum.map(fn [column] -> unquote_literal(column) end)
    end
  end

  defp unquote_literal(text), do: String.replace(text, "''", "'")
end
