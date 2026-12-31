defmodule Threadline.Health.FixSQL do
  @moduledoc false

  # The SQL a capture fix offers, and how it is written into a host migration.
  #
  # A migration runs in every environment, and a second trigger or a switched
  # off one is often the work of one database alone. So a statement written for
  # a migration looks at the catalog first: a trigger is removed only where the
  # one that stays records every write, and turned on only where it exists.

  # A quoted identifier or a string literal, with doubled quotes inside.
  @quoted ~S/"(?:[^"]|"")*"|'(?:[^']|'')*'/

  @doc false
  # False when a name in the statement holds a control character, which would
  # not survive a paste. Line breaks between the parts are fine.
  @spec pasteable?(String.t()) :: boolean()
  def pasteable?(statement) do
    @quoted
    |> Regex.compile!()
    |> Regex.scan(statement)
    |> Enum.all?(fn [quoted] -> not String.match?(quoted, ~r/\p{Cc}/u) end)
  end

  @doc false
  # The same statement on one line, for a finding message. Quoted names and
  # values are left as they are.
  @spec one_line(String.t()) :: String.t()
  def one_line(statement) do
    @quoted
    |> Regex.compile!()
    |> Regex.split(statement, include_captures: true)
    |> Enum.with_index()
    |> Enum.map_join(fn
      {quoted, index} when rem(index, 2) == 1 -> quoted
      {between, _index} -> String.replace(between, ~r/\s*\n\s*/, " ")
    end)
  end

  @doc false
  # For a finding message, which a person reads and runs on this database.
  @spec drop(String.t(), String.t(), String.t()) :: String.t()
  def drop(schema, table, name),
    do: "DROP TRIGGER IF EXISTS #{quote_identifier(name)} ON #{qualified(schema, table)};"

  @doc false
  # Removes `name` where `kept` records everything it does: after every row's
  # insert, update and delete, with no column list or condition, and in replica
  # sessions too if `name` fires in them. 29 is the row, insert, delete and
  # update bits of `pg_trigger.tgtype`.
  @spec drop_beside(String.t(), String.t(), String.t(), String.t()) :: String.t()
  def drop_beside(schema, table, name, kept) do
    records =
      "tgname = #{literal(kept)}\n" <>
        "               AND tgenabled IN ('O', 'A') AND tgtype & 29 = 29\n" <>
        "               AND tgqual IS NULL AND tgattr::text = ''\n" <>
        "               AND (tgenabled = 'A' OR NOT EXISTS (\n" <>
        "                     SELECT FROM pg_trigger other\n" <>
        "                     WHERE other.tgrelid = pg_trigger.tgrelid\n" <>
        "                       AND other.tgname = #{literal(name)}\n" <>
        "                       AND other.tgenabled IN ('R', 'A')))"

    only_where(schema, table, records, drop(schema, table, name))
  end

  @typedoc "Which sessions an `ENABLE` turns a trigger on for."
  @type mode :: :origin | :always

  @doc false
  # `ENABLE TRIGGER` runs a trigger in ordinary sessions only, so it is not used
  # where that would stop one running during replication.
  @spec enable(String.t(), String.t(), String.t(), mode()) :: String.t()
  def enable(schema, table, trigger, mode) do
    verb = if mode == :always, do: "ENABLE ALWAYS TRIGGER", else: "ENABLE TRIGGER"

    "ALTER TABLE #{qualified(schema, table)} #{verb} #{quote_identifier(trigger)};"
  end

  @doc false
  # For a migration. It only ever adds sessions: `ENABLE` runs where the trigger
  # is switched off, `ENABLE ALWAYS` wherever it does not already run always.
  @spec enable_if_present(String.t(), String.t(), String.t(), mode()) :: String.t()
  def enable_if_present(schema, table, trigger, mode) do
    state = if mode == :always, do: "tgenabled <> 'A'", else: "tgenabled = 'D'"
    present = "tgname = #{literal(trigger)} AND #{state}"

    only_where(schema, table, present, enable(schema, table, trigger, mode))
  end

  @doc false
  # For a migration: `kept` is set to run during replication where one of the
  # triggers about to be removed does.
  @spec cover_replication(String.t(), String.t(), String.t(), [String.t()]) :: String.t()
  def cover_replication(schema, table, kept, removed) do
    names = Enum.map_join(removed, ", ", &literal/1)

    needed =
      "tgname = #{literal(kept)} AND tgenabled <> 'A'\n" <>
        "               AND EXISTS (\n" <>
        "                     SELECT FROM pg_trigger other\n" <>
        "                     WHERE other.tgrelid = pg_trigger.tgrelid\n" <>
        "                       AND other.tgname IN (#{names})\n" <>
        "                       AND other.tgenabled IN ('R', 'A'))"

    only_where(schema, table, needed, enable(schema, table, kept, :always))
  end

  @doc false
  # What a `primary_key:` entry needs before a table can be recorded by it, in
  # the configured column order.
  @spec index(String.t(), String.t(), [String.t()]) :: [String.t()]
  def index(schema, table, columns) do
    on = qualified(schema, table)

    not_null =
      Enum.map(columns, fn column ->
        "ALTER TABLE #{on} ALTER COLUMN #{quote_identifier(column)} SET NOT NULL;"
      end)

    list = Enum.map_join(columns, ", ", &quote_identifier/1)

    not_null ++ ["CREATE UNIQUE INDEX ON #{on} (#{list});"]
  end

  @doc false
  # One statement as a line of an Ecto migration. PostgreSQL refuses several
  # statements in one `execute`, so each gets its own. The text is a raw sigil,
  # so nothing in a quoted name is read as Elixir.
  @spec execute(String.t()) :: String.t()
  def execute(statement) do
    if String.contains?(statement, ["\n", "|"]),
      do: "execute ~S\"\"\"\n#{statement}\n\"\"\"",
      else: "execute ~S|#{statement}|"
  end

  # A missing table makes `to_regclass` null, so nothing matches.
  defp only_where(schema, table, condition, statement) do
    body =
      "BEGIN\n" <>
        "  IF EXISTS (SELECT FROM pg_trigger\n" <>
        "             WHERE tgrelid = to_regclass(#{literal(qualified(schema, table))})\n" <>
        "               AND #{condition}) THEN\n" <>
        "    #{statement}\n" <>
        "  END IF;\n" <>
        "END"

    tag = dollar_tag(body, "$threadline$", 1)

    "DO #{tag} #{body} #{tag};"
  end

  # A quoted name may hold the tag, which would end the block early.
  defp dollar_tag(body, tag, next) do
    if String.contains?(body, tag),
      do: dollar_tag(body, "$threadline#{next}$", next + 1),
      else: tag
  end

  defp qualified(schema, table), do: "#{quote_identifier(schema)}.#{quote_identifier(table)}"

  defp quote_identifier(name), do: ~s("#{String.replace(name, "\"", "\"\"")}")

  defp literal(value), do: "'" <> String.replace(value, "'", "''") <> "'"
end
