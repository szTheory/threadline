if Code.ensure_loaded?(Phoenix.LiveView) do
  defmodule Threadline.Test.CoverageFixMessages do
    @moduledoc """
    Holds what finding messages say to do to the bar `CoverageFixMatrix` holds
    the Coverage rows to, for one trigger setup.

    Each error or warning message of the setup is read for what it tells its
    reader to do, and that is done as written, alone, on a fresh build:

      * a `mix threadline.gen.triggers --tables` command is run through the real
        task, the statements the message names are put at the start or the end of
        `def up`, and the migration is run, here and on a database built without
        the hand-made changes;
      * a step the message names before that command is carried out first: a
        primary key is added or declared, a `primary_key:` entry is removed, or
        the step the other table's Coverage row gives is taken;
      * SQL the message gives to run on this database is run on it.

    A message that leaves the fix to hand has nothing to follow. Every other
    command is run, and a step this module does not know fails the test.
    Afterwards nothing may be recorded less than before, or twice where it was
    not, no hidden value may be stored in clear, and a table the message gives
    capture to may not record a write twice.
    """

    alias Ecto.Adapters.SQL
    alias Threadline.Health
    alias Threadline.Health.FixSQL
    alias Threadline.Test.CoverageFixMatrix, as: Matrix
    alias Threadline.Test.MigrationHarness, as: Harness
    alias Threadline.Test.Repo

    @task "mix threadline.gen.triggers"

    @command ~r/mix threadline\.gen\.triggers --tables (?<tables>[A-Za-z0-9_.,]+?)(?:, add (?<adds>.+) in the migration it writes)?, then mix ecto\.migrate\./s

    # What may follow a command: nothing, or the reminder about a flag that no
    # setup here was generated with.
    @after_command [
      "",
      " Add --except-columns to the command if you used it before, " <>
        "so the same columns stay out of before-values."
    ]

    # What may follow the SQL a message gives to run.
    @after_sql [
      "",
      " Do not generate capture for this partition again.",
      " Reads and writes to this table wait while this runs."
    ]

    # A guarded block, or one statement up to its semicolon outside quotes.
    @statement ~r/\A\s*(DO (\$\w*\$)\s.*?\2;|(?:ALTER TABLE|DROP TRIGGER|CREATE UNIQUE INDEX) (?:"(?:[^"]|"")*"|'(?:[^']|'')*'|[^;"'])*;)/s
    @sql_words ~r/DROP TRIGGER|ALTER TABLE|CREATE UNIQUE INDEX|DO \$/

    # The sentences that name a step to take before a command. One that names no
    # table is about the message's own.
    @steps [
      declare_key:
        ~r/Declare one with: config .+? backed by a unique index over NOT NULL columns\./,
      add_key:
        ~r/First add a primary key, or name a unique index as primary_key: in :trigger_capture and restart your app\./,
      remove_override:
        ~r/(?:First r|R)emove primary_key: from this table's :trigger_capture entry\./,
      fix_too: ~r/Fix (\S+) too before you run this\. Its row says how\./
    ]

    @ops for prefix <- ["", "replica "],
             op <- ["insert", "update", "delete"],
             do: prefix <> op

    @type step :: {:declare_key | :add_key | :remove_override | :fix_too, String.t() | nil}

    @type action ::
            {:command, [String.t()], %{start: [String.t()], end: [String.t()]}, [step()]}
            | {:sql, [String.t()]}
            | :none
            | {:unreadable, String.t()}

    @doc """
    What `message` tells its reader to do. A command comes with the steps to take
    first, `:none` leaves it to the reader, and `:unreadable` is a command, a
    step or SQL this module cannot follow.
    """
    @spec action(String.t()) :: action()
    def action(message) do
      if message =~ @task, do: command(message), else: sql(message)
    end

    @doc """
    Follows every message of the setup. Returns what broke, as sentences, the
    finding codes whose command was run, how many commands and lots of SQL were
    run, and how many of those commands had a step taken first.
    """
    @spec follow(map(), String.t()) :: %{
            violations: [{atom(), String.t()}],
            command_codes: [atom()],
            commands: non_neg_integer(),
            after_a_step: non_neg_integer(),
            sql: non_neg_integer()
          }
    def follow(setup, tmp) do
      Matrix.put_config(setup.config)
      Matrix.build!(setup, :here)

      read =
        Health.trigger_findings(repo: Repo, schema: Matrix.schemas())
        |> Enum.map(&{about(action(&1.message), "#{&1.schema}.#{&1.table}"), &1})

      unreadable =
        for {{:unreadable, message}, finding} <- read,
            do: {finding.code, "the runner cannot read: #{message}"}

      # Messages that ask for the very same thing are followed once.
      wanted =
        read
        |> Enum.filter(fn {action, _finding} -> runnable?(action) end)
        |> Enum.group_by(&elem(&1, 0), &elem(&1, 1))
        |> Enum.sort()

      violations =
        wanted
        |> Enum.with_index()
        |> Enum.flat_map(fn {{action, [finding | _] = findings}, index} ->
          # The setup just built serves the first one.
          if index > 0 do
            Matrix.put_config(setup.config)
            Matrix.build!(setup, :here)
          end

          said = "the #{finding.code} message on #{finding.schema}.#{finding.table}"

          for sentence <- perform(action, setup, findings, said, tmp),
              do: {finding.code, sentence}
        end)

      commands = Enum.filter(wanted, &match?({{:command, _, _, _}, _}, &1))

      %{
        violations: Enum.uniq(unreadable ++ violations),
        command_codes: for({_action, findings} <- commands, f <- findings, do: f.code),
        commands: length(commands),
        after_a_step: Enum.count(commands, &match?({{:command, _, _, [_ | _]}, _}, &1)),
        sql: length(wanted) - length(commands)
      }
    end

    # -- Doing what a message says -------------------------------------------

    defp runnable?({:command, _tables, _statements, _steps}), do: true
    defp runnable?({:sql, _statements}), do: true
    defp runnable?(_action), do: false

    # Names the message's own table in the steps that name none.
    defp about({:command, tables, statements, steps}, own) do
      steps = for {kind, table} <- steps, do: {kind, table || own}

      {:command, tables, statements, Enum.uniq(steps)}
    end

    defp about(action, _own), do: action

    defp perform({:command, tables, statements, steps}, setup, _findings, said, tmp) do
      before = Matrix.probe()
      {sql, config} = Enum.flat_map_reduce(steps, setup.config, &take/2)
      Matrix.put_config(config)
      file = Harness.generate!(tmp, ["--tables", Enum.join(tables, ",")])
      paste!(file, statements.start, "start of")
      paste!(file, statements.end, "end of")

      case Matrix.migrate(file) do
        :ok ->
          judged(before, "here, after #{said}", tables) ++
            elsewhere(setup, sql, file, said, tables)

        {:error, message} ->
          ["here, following #{said} fails: #{message}"]
      end
    rescue
      error -> ["here, following #{said} fails: #{Exception.message(error)}"]
    end

    defp perform({:sql, statements}, _setup, findings, said, _tmp) do
      before = Matrix.probe()
      Enum.each(statements, &query!/1)

      # An index changes no capture; turning a trigger on or removing one does.
      tables =
        if Enum.any?(statements, &(&1 =~ ~r/ENABLE|DROP TRIGGER/)),
          do: Enum.uniq(for f <- findings, do: "#{f.schema}.#{f.table}"),
          else: []

      judged(before, "here, after #{said}", tables)
    rescue
      error -> ["here, following #{said} fails: #{Exception.message(error)}"]
    end

    # Carries out one step, and returns the SQL it ran and the entries it left.
    defp take({:declare_key, table}, config) do
      [schema, name] = String.split(table, ".", parts: 2)
      statement = ~s|CREATE UNIQUE INDEX "#{name}_declared" ON "#{schema}"."#{name}" (id)|
      query!(statement)

      config =
        Map.put(config, table, Keyword.put(Map.get(config, table, []), :primary_key, ["id"]))

      Matrix.put_config(config)

      {[statement], config}
    end

    defp take({:add_key, table}, config),
      do: Matrix.carry_out!("First add a primary key", table, config)

    defp take({:remove_override, table}, config),
      do: Matrix.carry_out!("First remove primary_key:", table, config)

    # "Its row says how": the Coverage row of the other table is followed.
    defp take({:fix_too, table}, config) do
      case Matrix.first_steps(table) do
        [] -> raise "the row of #{table} says nothing to do first"
        sentences -> Enum.flat_map_reduce(sentences, config, &Matrix.carry_out!(&1, table, &2))
      end
    end

    # The migration on a database that never had the hand-made changes, after the
    # same schema changes.
    defp elsewhere(setup, sql, file, said, tables) do
      Matrix.build!(setup, :elsewhere)
      before = Matrix.probe()
      Enum.each(sql, &query!/1)

      case Matrix.migrate(file) do
        :ok -> judged(before, "elsewhere, after #{said}", tables)
        {:error, message} -> ["elsewhere, following #{said} fails: #{message}"]
      end
    end

    defp judged(before, at, tables) do
      counts = Matrix.probe()

      doubled =
        for table <- tables,
            op <- @ops,
            now = get_in(counts, [table, op]),
            now != nil and now > 1,
            do: "#{at}: #{table} still records an #{op} #{now} times"

      Matrix.broken(before, counts, at) ++ doubled
    end

    defp paste!(_file, [], _where), do: :ok

    defp paste!(file, statements, where) do
      code = Enum.map_join(statements, "\n", &FixSQL.execute/1)
      Matrix.paste!(file, %{value: code, follow_up: where})
    end

    # -- Reading a message ---------------------------------------------------

    defp command(message) do
      with [whole] <- Regex.scan(@command, message) |> Enum.map(&hd/1),
           [before, rest] <- String.split(message, whole),
           true <- String.ends_with?(before, ["Fix: ", "After that, run "]),
           true <- rest in @after_command,
           %{"tables" => tables, "adds" => adds} = Regex.named_captures(@command, whole),
           {:ok, statements} <- additions(adds, %{start: [], end: []}),
           {:ok, steps} <- steps(before) do
        {:command, String.split(tables, ","), statements, steps}
      else
        _other -> {:unreadable, message}
      end
    end

    # The steps a message names before its command. Whatever stands between
    # "Fix" and "After that, run" has to be steps this module knows.
    defp steps(before) do
      found =
        for {kind, sentence} <- @steps,
            match <- Regex.scan(sentence, before),
            do: {kind, Enum.at(match, 1)}

      case Regex.run(~r/(?:Fix: |(?=Fix \S+ too ))(.*)After that, run \z/s, before) do
        [_, asked] -> if known?(asked), do: {:ok, found}, else: :error
        nil -> if String.ends_with?(before, "After that, run "), do: :error, else: {:ok, found}
      end
    end

    defp known?(asked) do
      left =
        Enum.reduce(@steps, asked, fn {_kind, sentence}, left ->
          Regex.replace(sentence, left, "")
        end)

      asked != "" and String.trim(left) == ""
    end

    # "X to the start of def up and Y to the end of def up", or one of the two.
    defp additions("", found), do: {:ok, found}

    defp additions(text, found) do
      case statements(text) do
        {[_ | _] = read, " to the start of def up" <> rest} ->
          additions(String.replace_prefix(rest, " and ", ""), %{found | start: read})

        {[_ | _] = read, " to the end of def up" <> rest} ->
          additions(rest, %{found | end: read})

        _other ->
          :error
      end
    end

    defp sql(message) do
      {statements, rest} =
        case String.split(message, "Fix: ", parts: 2) do
          [_before, fix] -> statements(fix)
          [_all] -> {[], ""}
        end

      cond do
        statements != [] and rest in @after_sql -> {:sql, statements}
        statements == [] and not (message =~ @sql_words) -> :none
        true -> {:unreadable, message}
      end
    end

    # The statements at the start of `text`, and what follows them.
    defp statements(text, found \\ []) do
      case Regex.run(@statement, text) do
        [matched, statement | _tag] ->
          statements(String.replace_prefix(text, matched, ""), [statement | found])

        nil ->
          {Enum.reverse(found), text}
      end
    end

    defp query!(sql), do: SQL.query!(Repo, sql, [])
  end
end
