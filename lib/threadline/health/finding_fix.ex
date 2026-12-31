defmodule Threadline.Health.FindingFix do
  @moduledoc false

  # What a trigger finding says to do, as text. `context` is what
  # `CaptureDecision` reads, so a message offers a command only where the
  # Coverage row does. Fixtures pass none, and then only the names decide.

  alias Threadline.Health.{CaptureDecision, CaptureSetup, FixCommand, FixSQL}
  alias Threadline.StorageSchema

  @by_hand_trigger "by hand. This trigger was added by hand and calls another function, " <>
                     "so removing it could lose what it records."

  # The row of a partition with its own capture offers no command; its finding
  # says how to take that capture off.
  @doubled_row "This partition has its own capture on top of its parent's, so do not " <>
                 "generate capture for it again. Its Coverage row says how to fix it."

  @doc false
  # "Fix: " before a sentence that does not already begin that way.
  @spec labelled(String.t()) :: String.t()
  def labelled("Fix " <> _ = text), do: text
  def labelled(text), do: "Fix: " <> text

  @doc false
  # Why a table's triggers are not to be changed by a fix offered here, as its
  # row says it, or nil.
  @spec by_hand(CaptureDecision.context() | nil, CaptureSetup.key()) :: String.t() | nil
  def by_hand(nil, _table), do: nil

  def by_hand(context, table) do
    case CaptureSetup.by_hand(context.setup, table) do
      nil ->
        nil

      reason ->
        sentence = CaptureDecision.by_hand_sentence(table, reason)

        CaptureDecision.as_text([sentence]) <> advice(reason)
    end
  end

  # What a message adds that the row does not need to.
  defp advice({:altered, _table, _trigger}), do: " Replace it in your own migration."
  defp advice(_reason), do: ""

  @doc false
  # Whether a command may be offered on `row`.
  @spec command?(CaptureDecision.context() | nil, CaptureSetup.key()) :: boolean()
  def command?(context, row) do
    tables = CaptureDecision.command_tables(context, row)

    by_hand(context, row) == nil and is_binary(FixCommand.command(tables)) and
      CaptureDecision.withheld(context, row, tables) == []
  end

  @doc false
  # What a surface that advises rerunning `gen.triggers` for `row` has to say.
  # `{:instead, fix}` where the plain rerun is not the fix its Coverage row
  # offers, in the words a finding message uses; `{:also, reminder}` where it is
  # and the row says more under the command; nil where there is nothing to add.
  @spec rerun_advice(CaptureDecision.context(), CaptureSetup.key()) ::
          {:instead, String.t()} | {:also, String.t()} | nil
  def rerun_advice(context, row) do
    in_tree = partition_fix(context, row)
    by_hand = by_hand(context, row)

    cond do
      in_tree ->
        {:instead, in_tree}

      by_hand ->
        {:instead, labelled(by_hand)}

      row in context.doubled ->
        {:instead, @doubled_row}

      fix = beyond_plain(context, row) ->
        {:instead, labelled(fix)}

      true ->
        case CaptureDecision.repeat(context, row) do
          [] -> nil
          repeat -> {:also, CaptureDecision.as_text(repeat)}
        end
    end
  end

  # What a partition's place in its tree decides, or nil: it records through the
  # copy of a trigger from above, where neither a rerun nor capture of its own is
  # the fix and rules listed for it alone are never applied; or a table above is
  # the one to add capture to. A partition with a trigger of its own keeps the
  # advice for that trigger.
  defp partition_fix(context, row) do
    above =
      not Map.has_key?(context.setup.declared, row) &&
        CaptureDecision.inherited_from(context, row)

    cond do
      above ->
        through_above(above)

      parent = CaptureDecision.parent_to_cover(context, row) ->
        labelled(CaptureDecision.as_text([CaptureDecision.cover_partition(parent)]))

      true ->
        nil
    end
  end

  defp through_above({schema, table}) do
    "Fix: This partition records through the capture of #{schema}.#{table}, so only that " <>
      "table's redaction rules apply here. Follow that table's row."
  end

  # Holds apply whatever the names are. A name no command can carry is otherwise
  # left to the generator, which refuses it.
  defp beyond_plain(context, row) do
    tables = CaptureDecision.command_tables(context, row)

    case CaptureDecision.withheld(context, row, tables) do
      [] -> more_than_plain(context, row, tables, FixCommand.command([row]))
      sentences -> CaptureDecision.as_text(sentences)
    end
  end

  defp more_than_plain(_context, _row, _tables, {:error, _reason}), do: nil

  defp more_than_plain(context, row, tables, plain) do
    fix =
      command_fix(context, row, tables,
        add: CaptureDecision.cover(context, tables),
        in_words:
          "regenerate capture for this table and those that share its function, " <>
            "then mix ecto.migrate."
      )

    if fix != with_reminder(context, row, migration(plain, [], [])), do: fix
  end

  @doc false
  # The command generating `tables`, offered on `row`, with what its migration
  # has to carry; or what to change first. Its migration also removes every
  # other trigger on those tables, as the row's does. Options: `:add`,
  # statements for the end of `def up` before those removals; `:in_words`, said
  # where the names cannot go into a command; `:said`, a key finding's reason
  # whose own text names its first step.
  @spec command_fix(
          CaptureDecision.context() | nil,
          CaptureSetup.key(),
          [CaptureSetup.key()],
          keyword()
        ) :: String.t()
  def command_fix(context, row, tables, opts) do
    case FixCommand.command(tables) do
      {:error, _reason} ->
        Keyword.fetch!(opts, :in_words)

      command ->
        case CaptureDecision.withheld(context, row, tables) do
          [] -> offered(context, row, tables, command, opts)
          sentences -> CaptureDecision.as_text(sentences)
        end
    end
  end

  defp offered(context, row, tables, command, opts) do
    {first, index} =
      CaptureDecision.preconditions(context, row, tables, Keyword.get(opts, :said))

    last =
      Enum.uniq(Keyword.get(opts, :add, []) ++ CaptureDecision.other_removals(context, tables))

    run = migration(command, index, Enum.map(last, &FixSQL.one_line/1))

    step =
      if first == [],
        do: run,
        else: CaptureDecision.as_text(first) <> " After that, run " <> run

    with_reminder(context, row, step)
  end

  defp with_reminder(context, row, step) do
    case CaptureDecision.repeat(context, row) do
      [] -> step
      repeat -> step <> " " <> CaptureDecision.as_text(repeat)
    end
  end

  defp migration(command, [], []), do: "#{command}, then mix ecto.migrate."

  defp migration(command, index, statements) do
    additions =
      [added(index, "start"), added(statements, "end")]
      |> Enum.reject(&is_nil/1)
      |> Enum.join(" and ")

    "#{command}, add #{additions} in the migration it writes, then mix ecto.migrate."
  end

  defp added([], _where), do: nil
  defp added(statements, where), do: "#{Enum.join(statements, " ")} to the #{where} of def up"

  @doc false
  # A trigger added by hand keeps recording beside the one the command writes,
  # so the same migration has to remove it. One that calls another function may
  # record more than the new trigger would, so it is not removed for the reader,
  # and nor is one the page would not remove. A fixture with no context names
  # only the trigger it was given.
  @spec regenerate_fix(map(), CaptureDecision.context() | nil, keyword()) :: String.t()
  def regenerate_fix(%{schema: schema, table: table} = trigger, context, opts \\ []) do
    row = {schema, table}

    case by_hand(context, row) do
      nil -> regenerate(trigger, context, row, opts)
      sentence -> sentence
    end
  end

  defp regenerate(%{schema: schema, table: table, trigger: name} = trigger, context, row, opts) do
    extra? = CaptureSetup.canonical_name(schema, table) not in [nil, name]
    tables = CaptureDecision.command_tables(context, row)

    if extra? and is_binary(FixCommand.command([row])) and not default_function?(trigger) do
      @by_hand_trigger
    else
      kept = CaptureSetup.canonical_name(schema, table)
      drop = if extra?, do: CaptureDecision.removals(row, [name], kept), else: []

      command_fix(context, row, tables,
        add: CaptureDecision.cover(context, tables) ++ drop,
        in_words: "regenerate capture for this table, then mix ecto.migrate.",
        said: Keyword.get(opts, :said)
      )
    end
  end

  defp default_function?(trigger) do
    Map.get(trigger, :function) == "threadline_capture_changes" and
      Map.get(trigger, :function_schema) == StorageSchema.get()
  end
end
