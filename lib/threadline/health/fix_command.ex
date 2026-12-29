defmodule Threadline.Health.FixCommand do
  @moduledoc false

  # The single rule for when a `mix threadline.gen.triggers` command may be
  # offered, so no surface prints a command the generator would refuse or a
  # shell would misread.

  alias Threadline.StorageSchema

  @max_identifier_bytes 63

  @doc false
  # The generator's own identifier rule. Mixed case is allowed: it means nothing
  # to a shell, and the generator quotes it.
  @spec safe_name?(String.t()) :: boolean()
  def safe_name?(name) do
    byte_size(name) <= @max_identifier_bytes and name =~ ~r/\A[A-Za-z_][A-Za-z0-9_]*\z/
  end

  @doc false
  # The command for `{schema, table}` pairs, or why there is none.
  @spec command([{String.t(), String.t()}, ...]) ::
          String.t() | {:error, :unsafe_name} | {:error, :threadline_name}
  def command([_ | _] = tables) do
    cond do
      not Enum.all?(tables, fn {schema, table} -> safe_name?(schema) and safe_name?(table) end) ->
        {:error, :unsafe_name}

      # gen.triggers refuses these by table name alone, whatever the schema.
      Enum.any?(tables, fn {_schema, table} -> threadline_name?(table) end) ->
        {:error, :threadline_name}

      true ->
        "mix threadline.gen.triggers --tables " <>
          Enum.map_join(tables, ",", fn {schema, table} -> schema <> "." <> table end)
    end
  end

  defp threadline_name?(table), do: StorageSchema.owned_table?(StorageSchema.get(), table)
end
