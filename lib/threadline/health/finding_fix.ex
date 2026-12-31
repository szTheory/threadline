defmodule Threadline.Health.FindingFix do
  @moduledoc false

  # What a trigger finding says to do: whether its table is fixed by hand, and
  # the command and statements where it is not.

  alias Threadline.Health.{CaptureSetup, FixCommand, FixSQL}
  alias Threadline.StorageSchema

  @doc false
  # Why a table's triggers are not to be changed by a fix offered here, or nil.
  # Fixtures pass no setup.
  @spec by_hand(CaptureSetup.t() | nil, CaptureSetup.key()) :: String.t() | nil
  def by_hand(nil, _table), do: nil

  def by_hand(setup, table) do
    case CaptureSetup.by_hand(setup, table) do
      nil -> nil
      reason -> by_hand_reason(reason)
    end
  end

  defp by_hand_reason({:altered, _table, trigger}),
    do:
      "\"#{trigger}\" differs from the trigger Threadline creates. Replace it in your own migration."

  defp by_hand_reason({:function, {schema, table}, trigger}),
    do:
      "\"#{trigger}\" on #{schema}.#{table} uses another function, so removing it could lose " <>
        "what it records."

  defp by_hand_reason({:beside_partitions, _table, trigger}),
    do: "Removing \"#{trigger}\" would also remove it from the partitions."

  defp by_hand_reason({:levels, {schema, table}}),
    do: "Capture here overlaps with #{schema}.#{table} above. Keep it at one level."

  defp by_hand_reason({:partition_first, {schema, table}}),
    do: "Partition #{schema}.#{table} has its own capture, so fix that first."

  @doc false
  # The command a message offers, or the same instruction in words when the
  # names cannot go into one.
  @spec regenerate(String.t(), String.t()) :: String.t()
  def regenerate(schema, table),
    do: regenerate_command([{schema, table}], "regenerate capture for this table")

  @doc false
  @spec regenerate_command([CaptureSetup.key()], String.t()) :: String.t()
  def regenerate_command(tables, in_words) do
    case FixCommand.command(tables) do
      {:error, _reason} -> in_words
      command -> command
    end
  end

  @doc false
  # A trigger added by hand keeps recording beside the one the command writes,
  # so the same migration has to remove it. One that calls another function may
  # record more than the new trigger would, so it is not removed for the reader,
  # and nor is one the page would not remove. The command's trigger runs in
  # ordinary sessions only, so capture that runs during replication is set to
  # again in the same migration.
  @spec regenerate_fix(map(), CaptureSetup.t() | nil) :: String.t()
  def regenerate_fix(%{schema: schema, table: table, trigger: name} = trigger, setup) do
    canonical = CaptureSetup.canonical_name(schema, table)
    command = FixCommand.command([{schema, table}])
    cover = cover_after_command(setup, schema, table, canonical)
    plain = "#{regenerate(schema, table)}, then mix ecto.migrate."

    cond do
      canonical in [nil, name] or not is_binary(command) ->
        if cover == [],
          do: plain,
          else: "#{add_to_migration(command, cover)}"

      not default_function?(trigger) ->
        "by hand. This trigger was added by hand and calls another function, so " <>
          "removing it could lose what it records."

      reason = by_hand(setup, {schema, table}) ->
        "by hand. #{reason}"

      true ->
        add_to_migration(command, cover ++ [FixSQL.drop(schema, table, name)])
    end
  end

  defp cover_after_command(nil, _schema, _table, _canonical), do: []

  defp cover_after_command(setup, schema, table, canonical) do
    if canonical && CaptureSetup.replicates?(setup, {schema, table}),
      do: [FixSQL.enable(schema, table, canonical, :always)],
      else: []
  end

  defp add_to_migration(command, statements) when is_binary(command) do
    "#{command}, add #{Enum.join(statements, " ")} " <>
      "to the end of def up in the migration it writes, then mix ecto.migrate."
  end

  defp add_to_migration(_no_command, _statements),
    do: "regenerate capture for this table, then mix ecto.migrate."

  defp default_function?(trigger) do
    Map.get(trigger, :function) == "threadline_capture_changes" and
      Map.get(trigger, :function_schema) == StorageSchema.get()
  end
end
