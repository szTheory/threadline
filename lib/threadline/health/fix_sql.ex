defmodule Threadline.Health.FixSQL do
  @moduledoc false

  # The SQL a capture fix offers, and how it is written into a host migration.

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
end
