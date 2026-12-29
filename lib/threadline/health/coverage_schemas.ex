defmodule Threadline.Health.CoverageSchemas do
  @moduledoc false

  alias Ecto.Adapters.SQL
  alias Threadline.StorageSchema

  # PostgreSQL's limit for a name, in bytes. It truncates a longer value, which
  # could then match a different schema.
  @max_name_bytes 63

  @doc """
  Validates a PostgreSQL schema name for user-facing coverage surfaces.

  See `validate/2`.
  """
  @spec validate!(module(), String.t()) :: String.t()
  def validate!(repo, schema) when is_binary(schema) do
    case validate(repo, schema) do
      {:ok, schema} -> schema
      {:error, message} -> raise ArgumentError, message
    end
  end

  @doc """
  Accepts any existing non-system schema, looked up by its exact name.

  The name reaches SQL only as a bind parameter, so there is no identifier
  rule here. A caller that writes the name into SQL or DDL must also apply
  `Threadline.StorageSchema.validate_identifier!/2`.
  """
  @spec validate(module(), String.t()) :: {:ok, String.t()} | {:error, String.t()}
  def validate(repo, schema) when is_binary(schema) do
    cond do
      not storable_name?(schema) -> not_found(schema)
      exists?(repo, schema) -> {:ok, schema}
      true -> not_found(schema)
    end
  end

  @doc """
  Whether a rejected value is short and printable enough to show back.
  """
  @spec displayable?(String.t()) :: boolean()
  def displayable?(schema),
    do: byte_size(schema) <= @max_name_bytes and String.printable?(schema)

  defp storable_name?(schema) do
    byte_size(schema) <= @max_name_bytes and String.valid?(schema) and
      not String.contains?(schema, <<0>>)
  end

  defp not_found(schema) do
    if displayable?(schema),
      do: {:error, "Schema #{schema} was not found."},
      else: {:error, "That schema was not found."}
  end

  defp exists?(repo, schema) do
    sql = """
    SELECT 1 FROM pg_namespace
    WHERE nspname = $1
      AND nspname <> 'information_schema'
      AND nspname NOT LIKE 'pg\\_%' ESCAPE '\\'
    LIMIT 1
    """

    %{rows: rows} = SQL.query!(repo, sql, [schema])
    rows != []
  end

  @doc """
  Lists non-system schemas that contain ordinary tables.

  The storage schema is left out when its only tables are Threadline's own.
  """
  @spec available(module()) :: [String.t()]
  def available(repo) do
    sql = """
    SELECT DISTINCT schemaname
    FROM pg_tables
    WHERE schemaname <> 'information_schema'
      AND schemaname NOT LIKE 'pg\\_%' ESCAPE '\\'
    ORDER BY schemaname
    """

    %{rows: rows} = SQL.query!(repo, sql, [])
    schemas = List.flatten(rows)
    storage = StorageSchema.get()

    if storage in schemas and only_owned_tables?(repo, storage),
      do: List.delete(schemas, storage),
      else: schemas
  end

  defp only_owned_tables?(repo, schema) do
    sql = "SELECT tablename FROM pg_tables WHERE schemaname = $1"

    %{rows: rows} = SQL.query!(repo, sql, [schema])
    Enum.all?(rows, fn [table] -> StorageSchema.owned_table?(schema, table) end)
  end

  @doc """
  Lists every `{schema, table}` pair for `mix threadline.health.coverage
  --all-schemas`'s batched enumeration.

  Same non-system-schema predicate as `available/1`, plus one additional
  exclusion: schemas that are themselves a member of a PostgreSQL extension,
  detected only via `pg_depend`. The `pg_extension` catalog's own schema
  column names the extension's OWNING schema, not a schema it was later
  attached to with `ALTER EXTENSION ... ADD SCHEMA`; filtering on that
  column instead would incorrectly drop `public` whenever any extension's
  owning schema is `public` (for example `citext`).
  """
  @spec all_tables(module()) :: [{String.t(), String.t()}]
  def all_tables(repo) do
    sql = """
    SELECT schemaname, tablename
    FROM pg_tables
    WHERE schemaname <> 'information_schema'
      AND schemaname NOT LIKE 'pg\\_%' ESCAPE '\\'
      AND NOT EXISTS (
        SELECT 1
        FROM pg_depend d
        JOIN pg_namespace ns ON ns.oid = d.objid
        WHERE d.classid = 'pg_namespace'::regclass
          AND d.deptype = 'e'
          AND ns.nspname = pg_tables.schemaname
      )
    ORDER BY schemaname, tablename
    """

    %{rows: rows} = SQL.query!(repo, sql, [])
    Enum.map(rows, fn [schema, table] -> {schema, table} end)
  end
end
