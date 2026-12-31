defmodule Threadline.OperatorSurface.Coverage.ByHand do
  @moduledoc false

  # What a Coverage row says when it offers no fix, or holds back its command.
  # `row` is the `{schema, table}` of the row the sentence is on.

  @type text :: [String.t() | {:code, String.t()}]

  @doc false
  # Why a table's triggers are changed by hand only.
  @spec sentence({String.t(), String.t()}, Threadline.Health.CaptureSetup.reason()) :: text()
  def sentence(_row, {:altered, _table, trigger}) do
    ["Fix this by hand: ", {:code, trigger}, " differs from the trigger Threadline creates."]
  end

  def sentence(row, {:function, table, trigger}) do
    [
      "Fix this by hand: ",
      {:code, trigger},
      on(row, table) <>
        " uses another function, so removing it could lose what it records."
    ]
  end

  def sentence(_row, {:beside_partitions, _table, trigger}) do
    [
      "Fix this by hand: removing ",
      {:code, trigger},
      " would also remove it from the partitions, where it may still be needed."
    ]
  end

  def sentence(_row, {:levels, above}) do
    [
      "Fix this by hand: capture here overlaps with #{name(above)} above, " <>
        "so a change could lose records or double them."
    ]
  end

  def sentence(_row, {:partition_first, partition}) do
    [
      "Fix partition #{name(partition)} first: it has its own capture, " <>
        "so a fix here could lose records or double them."
    ]
  end

  @doc false
  # Why no command is shown yet, or what to do before it is.
  @spec hold({String.t(), String.t()}, Threadline.Health.CaptureSetup.hold()) :: text()
  def hold(row, {:shared, row}) do
    [
      "No command is shown: this table shares a capture function and has triggers " <>
        "the command wouldn't replace, so fix it by hand."
    ]
  end

  def hold(_row, {:shared, member}) do
    [
      "No command is shown: #{name(member)} shares this capture function and has " <>
        "triggers the command wouldn't replace, so fix it by hand first."
    ]
  end

  def hold(_row, {:function_in_use, table}) do
    [
      "No command is shown: a trigger on another table also uses the capture function " <>
        "of #{name(table)}, so fix that by hand first."
    ]
  end

  def hold(_row, {:before_values, table}) do
    [
      "First set ",
      {:code, "store_changed_from: true"},
      " for #{name(table)} in ",
      {:code, ":trigger_capture"},
      " and restart your app, or the command would stop recording before-values."
    ]
  end

  def hold(_row, {:missing_column, table}) do
    [
      "First remove the columns #{name(table)} doesn't have from its ",
      {:code, "mask:"},
      " or ",
      {:code, "exclude:"},
      " entry in ",
      {:code, ":trigger_capture"},
      " and restart your app."
    ]
  end

  def hold(_row, {:redacted_key, table}) do
    [
      "First remove the key column of #{name(table)} from its ",
      {:code, "mask:"},
      " or ",
      {:code, "exclude:"},
      " entry in ",
      {:code, ":trigger_capture"},
      " and restart your app."
    ]
  end

  def hold(_row, {:key_type, table, column}) do
    [
      "No command is shown: Threadline can't use key column ",
      {:code, column},
      " of #{name(table)}, whose type it doesn't support. Add capture with your own migration."
    ]
  end

  def hold(_row, {:unmasked, table, columns}) do
    stored = if length(columns) == 1, do: "it", else: "them"

    [
      "First add ",
      {:code, Enum.join(columns, ", ")},
      " to ",
      {:code, "mask:"},
      " or ",
      {:code, "exclude:"},
      " for #{name(table)} in ",
      {:code, ":trigger_capture"},
      " and restart your app, or the command would store #{stored} unmasked."
    ]
  end

  def hold(_row, {:masked_key, table, column}) do
    [
      "No command is shown: capture hides ",
      {:code, column},
      ", now a key column of #{name(table)}. Change it in your own migration."
    ]
  end

  def hold(_row, {:custom_function, table}) do
    [
      "No command is shown: the capture function of #{name(table)} was edited by hand, " <>
        "and the command would replace it. Change it in your own migration."
    ]
  end

  defp on(table, table), do: ""
  defp on(_row, table), do: " on #{name(table)}"

  defp name({schema, table}), do: "#{schema}.#{table}"
end
