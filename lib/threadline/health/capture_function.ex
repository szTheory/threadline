defmodule Threadline.Health.CaptureFunction do
  @moduledoc false

  # Which columns a capture function hides, read from its body. It knows the
  # statements this and earlier releases write. A body that shapes the recorded
  # row any other way was changed by hand, and regenerating it could store what
  # it hides, so it is reported as `:unknown`. A body that never writes to
  # `audit_changes` stores nothing, so it hides nothing. Pure.

  # A value up to the statement's end, skipping semicolons inside literals.
  @assignment ~S/\bv_(data_after|row)\s*:=\s*((?:'(?:[^']|'')*'|[^';])*);/
  @literal ~S/'((?:[^']|'')*)'/

  @doc false
  @spec redacted_columns(String.t()) :: [String.t()] | :unknown
  def redacted_columns(source) do
    if String.contains?(source, "audit_changes"), do: read(source), else: []
  end

  defp read(source) do
    assignments =
      @assignment
      |> Regex.compile!("s")
      |> Regex.scan(source, capture: :all_but_first)

    hidden = Enum.map(assignments, fn [variable, value] -> hidden(variable, value) end)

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
