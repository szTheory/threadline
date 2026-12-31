defmodule Threadline.Health.TriggerCatalog do
  @moduledoc false

  alias Ecto.Adapters.SQL
  alias Threadline.Capture.PrimaryKeySQL
  alias Threadline.Health.{CaptureFunction, CaptureSetup}

  @operations [{"insert", 4}, {"update", 16}, {"delete", 8}]

  # Kept in lockstep with Threadline.Capture.Naming's prefixes by a test pin;
  # the underscore is escaped for LIKE, never interpreted as a wildcard.
  @trigger_name_like "threadline\\_audit\\_%"
  @function_name_like "threadline\\_capture\\_changes\\_%"

  @doc false
  @spec trigger_name_like() :: String.t()
  def trigger_name_like, do: @trigger_name_like

  @doc false
  @spec function_name_like() :: String.t()
  def function_name_like, do: @function_name_like

  @doc false
  @spec threadline_triggers(module()) :: [map()]
  def threadline_triggers(repo) do
    sql = """
    SELECT n.nspname, c.relname, c.oid::bigint, t.tgname, t.tgenabled::text,
           t.tgnargs, t.tgargs, pn.nspname, p.proname, t.tgtype::int,
           t.tgattr::text <> '', t.tgqual IS NOT NULL
    FROM pg_trigger t
    JOIN pg_class c ON c.oid = t.tgrelid
    JOIN pg_namespace n ON n.oid = c.relnamespace
    JOIN pg_proc p ON p.oid = t.tgfoid
    JOIN pg_namespace pn ON pn.oid = p.pronamespace
    WHERE #{identification_predicate()}
    """

    %{rows: rows} = SQL.query!(repo, sql, [])

    Enum.map(rows, &row_to_map/1)
  end

  # The triggers as declared, shared by threadline_triggers/1 and the relid
  # subquery below so the conditions are written once. The copies PostgreSQL
  # clones onto partitions are left out; partition_triggers/1 reads those.
  defp identification_predicate do
    """
    NOT t.tgisinternal
      AND t.tgparentid = 0
      AND #{threadline_predicate()}
    """
  end

  # The single definition of "this trigger is Threadline's". Assumes aliases
  # t (pg_trigger), c (pg_class), n (pg_namespace of c) and p (pg_proc).
  defp threadline_predicate do
    """
    c.relkind IN ('r', 'p')
      AND n.nspname <> 'information_schema'
      AND n.nspname NOT LIKE 'pg\\_%' ESCAPE '\\'
      AND (
        t.tgname LIKE '#{@trigger_name_like}' ESCAPE '\\'
        OR p.proname = 'threadline_capture_changes'
        OR p.proname LIKE '#{@function_name_like}' ESCAPE '\\'
      )
    """
  end

  # The set of relids carrying at least one Threadline trigger, as a scalar
  # subquery text fragment for use in `... IN (...)`.
  defp threadline_relids_sql do
    """
    (
      SELECT c.oid
      FROM pg_trigger t
      JOIN pg_class c ON c.oid = t.tgrelid
      JOIN pg_namespace n ON n.oid = c.relnamespace
      JOIN pg_proc p ON p.oid = t.tgfoid
      WHERE #{identification_predicate()}
    )
    """
  end

  @doc """
  Every Threadline trigger on a partition: the ones the partition declares
  itself, and the copies PostgreSQL cloned from a partitioned table above it
  (`inherited?`). `parent_enabled` is the state of the trigger a copy was
  cloned from, and `nil` for a declared trigger.

  Each entry carries the partition's ancestors as `{schema, table}`, nearest
  first. They can live in other schemas.
  """
  @spec partition_triggers(module()) :: [
          %{
            schema: String.t(),
            table: String.t(),
            trigger: String.t(),
            enabled: String.t(),
            inherited?: boolean(),
            parent_enabled: String.t() | nil,
            ancestors: [{String.t(), String.t()}]
          }
        ]
  def partition_triggers(repo) do
    sql = """
    SELECT n.nspname, c.relname, t.tgname, t.tgenabled::text, t.tgparentid <> 0,
           pt.tgenabled::text, an.nspname, a.relname
    FROM pg_trigger t
    LEFT JOIN pg_trigger pt ON pt.oid = t.tgparentid
    JOIN pg_class c ON c.oid = t.tgrelid
    JOIN pg_namespace n ON n.oid = c.relnamespace
    JOIN pg_proc p ON p.oid = t.tgfoid
    CROSS JOIN LATERAL pg_partition_ancestors(c.oid::regclass) WITH ORDINALITY AS up(relid, ord)
    JOIN pg_class a ON a.oid = up.relid
    JOIN pg_namespace an ON an.oid = a.relnamespace
    WHERE c.relispartition
      AND (t.tgparentid <> 0 OR NOT t.tgisinternal)
      AND a.oid <> c.oid
      AND #{threadline_predicate()}
    ORDER BY n.nspname, c.relname, t.tgname, up.ord
    """

    %{rows: rows} = SQL.query!(repo, sql, [])

    rows
    |> Enum.chunk_by(&Enum.take(&1, 6))
    |> Enum.map(fn [[schema, table, trigger, enabled, inherited?, parent | _] | _] = chunk ->
      %{
        schema: schema,
        table: table,
        trigger: trigger,
        enabled: enabled,
        inherited?: inherited?,
        parent_enabled: parent,
        ancestors: Enum.map(chunk, fn row -> row |> Enum.drop(6) |> List.to_tuple() end)
      }
    end)
  end

  @doc false
  @spec primary_keys(module()) :: %{integer() => [String.t()]}
  def primary_keys(repo) do
    sql = """
    SELECT i.indrelid::bigint, array_agg(a.attname::text ORDER BY k.ord)
    FROM pg_index i
    CROSS JOIN LATERAL unnest(i.indkey::int2[]) WITH ORDINALITY AS k(attnum, ord)
    JOIN pg_attribute a ON a.attrelid = i.indrelid AND a.attnum = k.attnum
    WHERE i.indisprimary
      AND k.ord <= i.indnkeyatts
      AND i.indrelid IN #{threadline_relids_sql()}
    GROUP BY i.indrelid
    """

    %{rows: rows} = SQL.query!(repo, sql, [])

    Map.new(rows, fn [relid, cols] -> {relid, cols} end)
  end

  @doc false
  @spec live_columns(module()) :: %{integer() => MapSet.t(String.t())}
  def live_columns(repo) do
    sql = """
    SELECT a.attrelid::bigint, array_agg(a.attname::text)
    FROM pg_attribute a
    WHERE a.attnum > 0
      AND NOT a.attisdropped
      AND a.attrelid IN #{threadline_relids_sql()}
    GROUP BY a.attrelid
    """

    %{rows: rows} = SQL.query!(repo, sql, [])

    Map.new(rows, fn [relid, cols] -> {relid, MapSet.new(cols)} end)
  end

  @doc false
  @spec columns(module(), integer()) :: MapSet.t(String.t())
  def columns(repo, relid) do
    sql = """
    SELECT attname::text FROM pg_attribute
    WHERE attrelid = $1::oid AND attnum > 0 AND NOT attisdropped
    """

    %{rows: rows} = SQL.query!(repo, sql, [relid])

    MapSet.new(rows, fn [column] -> column end)
  end

  @doc false
  # Every column the table, or a partitioned table below it, is partitioned by.
  # nil stands for an expression. A unique index has to include each of them.
  @spec partition_key(module(), integer()) :: [String.t() | nil]
  def partition_key(repo, relid) do
    sql = """
    SELECT DISTINCT a.attname::text
    FROM pg_partition_tree($1::oid) AS tree
    JOIN pg_partitioned_table p ON p.partrelid = tree.relid
    CROSS JOIN LATERAL unnest(p.partattrs::int2[]) AS k(attnum)
    LEFT JOIN pg_attribute a ON a.attrelid = p.partrelid AND a.attnum = k.attnum
    ORDER BY 1
    """

    %{rows: rows} = SQL.query!(repo, sql, [relid])

    Enum.map(rows, fn [column] -> column end)
  end

  @doc """
  Whether a unique index on `relid` qualifies as the stand-in for a
  `primary_key:` override declaring `declared`.

  Calls `PrimaryKeySQL.qualifying_index_predicate/0` and
  `PrimaryKeySQL.override_index_key_set_sql/0` directly, so this can never
  diverge from the migration's own enforcement. `declared` is passed as a
  `$2::text[]` bind, never interpolated.
  """
  @spec qualifying_override_index?(module(), integer(), [String.t()]) :: boolean()
  def qualifying_override_index?(repo, relid, declared) do
    sql = """
    SELECT EXISTS (
      SELECT 1
      FROM pg_index i
      WHERE i.indrelid = $1
        AND #{PrimaryKeySQL.qualifying_index_predicate()}
        AND NOT EXISTS (
              SELECT 1 FROM unnest(i.indkey::int2[]) WITH ORDINALITY AS k(attnum, ord)
               WHERE k.ord <= i.indnkeyatts AND k.attnum = 0
            )
        AND NOT EXISTS (
              SELECT 1 FROM unnest(i.indkey::int2[]) WITH ORDINALITY AS k(attnum, ord)
              JOIN pg_attribute a ON a.attrelid = i.indrelid AND a.attnum = k.attnum
               WHERE k.ord <= i.indnkeyatts AND NOT a.attnotnull
            )
        AND #{PrimaryKeySQL.override_index_key_set_sql()}
            = (SELECT array_agg(d ORDER BY d) FROM unnest($2::text[]) AS d)
    )
    """

    %{rows: [[result]]} = SQL.query!(repo, sql, [relid, declared])

    result
  end

  @doc """
  Per-table capture functions referenced by Threadline triggers on more
  than one table, across the whole catalog — deliberately unfiltered by
  schema here; `TriggerFindings` filters the resulting findings by table
  schema afterward, since sharing a function can span schemas.

  Only matches `function_name_like/0` — the global default
  `threadline_capture_changes` is shared by design and is never matched here.
  `t.tgparentid = 0` excludes the trigger PostgreSQL clones onto each
  partition of a partitioned table, so a partitioned table's own per-table
  function is never reported as shared with its partitions.

  Returns one entry per shared function: `%{function_schema:, function:,
  tables: [{schema, table}]}`, tables sorted.
  """
  @spec shared_functions(module()) :: [
          %{function_schema: String.t(), function: String.t(), tables: [{String.t(), String.t()}]}
        ]
  def shared_functions(repo) do
    # Schema and table stay separate columns: either may contain a dot.
    sql = """
    SELECT DISTINCT pn.nspname, p.proname, n.nspname, c.relname
    FROM pg_trigger t
    JOIN pg_proc p ON p.oid = t.tgfoid
    JOIN pg_namespace pn ON pn.oid = p.pronamespace
    JOIN pg_class c ON c.oid = t.tgrelid
    JOIN pg_namespace n ON n.oid = c.relnamespace
    WHERE t.tgparentid = 0
      AND NOT t.tgisinternal
      AND p.proname LIKE '#{@function_name_like}' ESCAPE '\\'
    """

    %{rows: rows} = SQL.query!(repo, sql, [])

    rows
    |> Enum.group_by(
      fn [function_schema, function, _schema, _table] -> {function_schema, function} end,
      fn [_function_schema, _function, schema, table] -> {schema, table} end
    )
    |> Enum.filter(fn {_function, tables} -> length(tables) > 1 end)
    |> Enum.map(fn {{function_schema, function}, tables} ->
      %{function_schema: function_schema, function: function, tables: Enum.sort(tables)}
    end)
  end

  @doc """
  The partition ancestors of every partition in `schema`, nearest first, as
  `%{table => [{schema, table}]}`. An ancestor can live in another schema.
  """
  @spec partition_ancestors(module(), String.t()) :: %{String.t() => [{String.t(), String.t()}]}
  def partition_ancestors(repo, schema) do
    sql = """
    SELECT c.relname, an.nspname, a.relname
    FROM pg_class c
    JOIN pg_namespace n ON n.oid = c.relnamespace
    CROSS JOIN LATERAL pg_partition_ancestors(c.oid::regclass) WITH ORDINALITY AS p(relid, ord)
    JOIN pg_class a ON a.oid = p.relid
    JOIN pg_namespace an ON an.oid = a.relnamespace
    WHERE n.nspname = $1
      AND c.relispartition
      AND c.relkind IN ('r', 'p')
      AND a.oid <> c.oid
    ORDER BY c.relname, p.ord
    """

    %{rows: rows} = SQL.query!(repo, sql, [schema])

    Enum.group_by(rows, &hd/1, fn [_table, ancestor_schema, ancestor_table] ->
      {ancestor_schema, ancestor_table}
    end)
  end

  @doc """
  What the catalog says about each table of `schema`: its oid, whether it is a
  partitioned table, whether it has a primary key and whether a trigger on it
  records before-values.
  """
  @spec table_facts(module(), String.t()) :: %{
          String.t() => %{
            oid: integer(),
            partitioned?: boolean(),
            primary_key?: boolean(),
            before_values?: boolean()
          }
        }
  def table_facts(repo, schema) do
    sql = """
    SELECT c.relname, c.oid::bigint, c.relkind = 'p',
           EXISTS (SELECT 1 FROM pg_index i WHERE i.indrelid = c.oid AND i.indisprimary),
           EXISTS (SELECT 1 FROM pg_trigger t
                   JOIN pg_proc p ON p.oid = t.tgfoid
                   WHERE t.tgrelid = c.oid AND NOT t.tgisinternal
                     AND p.proname LIKE '#{@function_name_like}' ESCAPE '\\'
                     AND #{before_values_predicate()})
    FROM pg_class c
    JOIN pg_namespace n ON n.oid = c.relnamespace
    WHERE n.nspname = $1
      AND c.relkind IN ('r', 'p')
    """

    %{rows: rows} = SQL.query!(repo, sql, [schema])

    Map.new(rows, fn [table, oid, partitioned?, primary_key?, before_values?] ->
      {table,
       %{
         oid: oid,
         partitioned?: partitioned?,
         primary_key?: primary_key?,
         before_values?: before_values?
       }}
    end)
  end

  # A capture function that stores `changed_from` builds it with this call, in
  # this release and in 0.10. Assumes the alias p (pg_proc).
  defp before_values_predicate, do: "strpos(p.prosrc, 'jsonb_object_agg(') > 0"

  @doc """
  What `Threadline.Health.CaptureSetup` judges a fix from: the declared triggers,
  the copies PostgreSQL made of them on partitions, and the partition tree.
  """
  @spec capture_setup(module()) :: CaptureSetup.t()
  def capture_setup(repo) do
    CaptureSetup.new(
      capture_triggers(repo),
      partition_parents(repo),
      Threadline.StorageSchema.get(),
      repo |> partition_triggers() |> Enum.filter(& &1.inherited?)
    )
  end

  @doc """
  Every declared Threadline trigger, with what `Threadline.Health.CaptureSetup`
  needs to judge it. `standard?` is the shape `gen.triggers` writes: after every
  insert, update and delete, for each row, with no column list or condition.
  `redacts` lists the columns its function hides, or `:unknown`.
  """
  @spec capture_triggers(module()) :: [Threadline.Health.CaptureSetup.trigger()]
  def capture_triggers(repo) do
    sql = """
    SELECT n.nspname, c.relname, t.tgname,
           t.tgtype = 29 AND t.tgqual IS NULL AND t.tgattr::text = '' AND t.tgconstraint = 0,
           pn.nspname, p.proname, #{before_values_predicate()}, t.tgenabled::text, p.prosrc
    FROM pg_trigger t
    JOIN pg_class c ON c.oid = t.tgrelid
    JOIN pg_namespace n ON n.oid = c.relnamespace
    JOIN pg_proc p ON p.oid = t.tgfoid
    JOIN pg_namespace pn ON pn.oid = p.pronamespace
    WHERE #{identification_predicate()}
    ORDER BY 1, 2, 3
    """

    %{rows: rows} = SQL.query!(repo, sql, [])

    Enum.map(rows, fn [schema, table, trigger, standard?, f_schema, f, before?, enabled, source] ->
      %{
        schema: schema,
        table: table,
        trigger: trigger,
        standard?: standard?,
        function_schema: f_schema,
        function: f,
        before_values?: before?,
        enabled: enabled,
        redacts: CaptureFunction.redacted_columns(source)
      }
    end)
  end

  @doc false
  # Each partition and the partitioned table right above it.
  @spec partition_parents(module()) :: %{{String.t(), String.t()} => {String.t(), String.t()}}
  def partition_parents(repo) do
    sql = """
    SELECT n.nspname, c.relname, pn.nspname, parent.relname
    FROM pg_inherits i
    JOIN pg_class c ON c.oid = i.inhrelid
    JOIN pg_namespace n ON n.oid = c.relnamespace
    JOIN pg_class parent ON parent.oid = i.inhparent
    JOIN pg_namespace pn ON pn.oid = parent.relnamespace
    WHERE c.relispartition AND c.relkind IN ('r', 'p') AND parent.relkind = 'p'
    """

    %{rows: rows} = SQL.query!(repo, sql, [])

    Map.new(rows, fn [schema, table, parent_schema, parent] ->
      {{schema, table}, {parent_schema, parent}}
    end)
  end

  @doc false
  # Each column of the named tables: whether `gen.triggers` accepts its type in
  # a key, and whether it is part of the primary key.
  @spec columns_of(module(), [{String.t(), String.t()}]) :: %{
          {String.t(), String.t()} => [
            %{column: String.t(), supported?: boolean(), primary_key?: boolean()}
          ]
        }
  def columns_of(repo, tables) do
    sql = """
    WITH RECURSIVE wanted AS (
      SELECT c.oid, n.nspname, c.relname
      FROM unnest($1::text[], $2::text[]) AS w(schema_name, table_name)
      JOIN pg_namespace n ON n.nspname = w.schema_name
      JOIN pg_class c ON c.relnamespace = n.oid AND c.relname = w.table_name
    ), base AS (
      SELECT w.nspname, w.relname, a.attrelid, a.attnum, a.attname,
             t.typtype, t.typbasetype, t.typname
      FROM wanted w
      JOIN pg_attribute a ON a.attrelid = w.oid AND a.attnum > 0 AND NOT a.attisdropped
      JOIN pg_type t ON t.oid = a.atttypid
      UNION ALL
      SELECT b.nspname, b.relname, b.attrelid, b.attnum, b.attname,
             t.typtype, t.typbasetype, t.typname
      FROM base b
      JOIN pg_type t ON t.oid = b.typbasetype
      WHERE b.typtype = 'd'
    )
    SELECT b.nspname::text, b.relname::text, b.attname::text,
           bool_or(b.typtype = 'e' OR b.typname::text = ANY($3::text[])),
           bool_or(EXISTS (SELECT 1 FROM pg_index i
                           WHERE i.indrelid = b.attrelid AND i.indisprimary
                             AND b.attnum = ANY(i.indkey::int2[])))
    FROM base b
    GROUP BY b.nspname, b.relname, b.attname, b.attnum
    ORDER BY b.nspname, b.relname, b.attnum
    """

    {schemas, names} = Enum.unzip(tables)
    params = [schemas, names, PrimaryKeySQL.key_type_names()]
    %{rows: rows} = SQL.query!(repo, sql, params)

    Enum.group_by(rows, fn [schema, table | _] -> {schema, table} end, fn
      [_schema, _table, column, supported?, primary_key?] ->
        %{column: column, supported?: supported?, primary_key?: primary_key?}
    end)
  end

  defp row_to_map([schema, table, relid, trigger, enabled, nargs, args, f_schema, f | shape]) do
    [type, column_list?, condition?] = shape

    %{
      schema: schema,
      table: table,
      relid: relid,
      trigger: trigger,
      enabled: enabled,
      nargs: nargs,
      args: decode_tgargs(args || <<>>),
      function_schema: f_schema,
      function: f,
      # pg_trigger.tgtype bits: 1 row, 4 insert, 8 delete, 16 update.
      per_row?: Bitwise.band(type, 1) != 0,
      operations:
        for({operation, bit} <- @operations, Bitwise.band(type, bit) != 0, do: operation),
      column_list?: column_list?,
      condition?: condition?
    }
  end

  @doc false
  @spec decode_tgargs(binary()) :: [String.t()]
  def decode_tgargs(binary) when is_binary(binary) do
    binary
    |> :binary.split(<<0>>, [:global])
    |> drop_trailing_empty()
  end

  defp drop_trailing_empty([]), do: []

  defp drop_trailing_empty(list) do
    case List.last(list) do
      "" -> List.delete_at(list, -1)
      _ -> list
    end
  end
end
