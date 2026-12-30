if Code.ensure_loaded?(Phoenix.LiveView) do
  defmodule Threadline.Test.CoverageFixMatrix do
    @moduledoc """
    Holds every fix the Coverage rows offer to one bar, for one trigger setup.

    The setup is built in this database. Its rows are rendered, and their copied
    text is used as each row says, one row at a time in the order shown. After
    every step each table is written to and the audit records counted. Nothing
    may be recorded less than before, or twice where it was not. The migrations
    this wrote then run on a second database built without the hand-made
    changes, and are held to the same bar there.

    A setup is `%{name, steps, config, expect}`. `steps` are `{:both, sql}` for
    what migrations install everywhere and `{:here, sql}` for what was done by
    hand in one database. `expect: :ready` also requires the rows to lead to a
    Ready schema.
    """

    import Phoenix.LiveViewTest, only: [render_component: 2]

    alias Ecto.Adapters.SQL
    alias Threadline.OperatorSurface.Coverage.Snapshot
    alias Threadline.OperatorSurface.Live.CoverageLive.Rows
    alias Threadline.Test.MigrationHarness, as: Harness
    alias Threadline.Test.Repo

    @schemas ["fix_matrix", "fix_matrix_b"]
    @generate "mix threadline.gen.triggers "
    @ops ["insert", "update", "delete"]

    def schemas, do: @schemas

    @doc "Every way `setup` breaks the bar, as sentences. Empty means it holds."
    def violations(setup, tmp) do
      put_config(setup.config)

      {result, migrations} = walk(setup, tmp, 0)

      # Where the page shows more than one row to follow, following a later one
      # first is also a way through it.
      others =
        for first <- 1..(result.offered - 1)//1,
            {later, later_migrations} = walk(setup, tmp, first),
            violation <- later.violations ++ elsewhere(setup, later_migrations),
            do: "starting at row #{first + 1}: " <> violation

      result.violations ++ elsewhere(setup, migrations) ++ others
    end

    @doc "Removes what a setup and the migrations it ran left behind."
    def reset! do
      drops = Enum.map_join(@schemas, "\n", &"DROP SCHEMA IF EXISTS #{&1} CASCADE;")

      query!("""
      DO $reset$
      DECLARE f regprocedure;
      BEGIN
        #{drops}
        FOR f IN
          SELECT p.oid::regprocedure FROM pg_proc p
          JOIN pg_namespace n ON n.oid = p.pronamespace
          WHERE n.nspname = 'threadline'
            AND p.proname LIKE 'threadline\\_capture\\_changes\\_fix\\_matrix%' ESCAPE '\\'
        LOOP
          EXECUTE format('DROP FUNCTION %s CASCADE', f);
        END LOOP;
      END $reset$
      """)
    end

    defp put_config(config) do
      if config == %{},
        do: Application.delete_env(:threadline, :trigger_capture),
        else: Application.put_env(:threadline, :trigger_capture, tables: config)
    end

    defp build!(setup, environment) do
      reset!()

      # One commit for the whole setup: committing each statement is what takes
      # the time.
      {:ok, _} =
        Repo.transaction(fn ->
          for schema <- @schemas, do: query!("CREATE SCHEMA #{schema}")
          query!(probe_function())

          for {where, statement} <- setup.steps, where == :both or environment == :here do
            query!(statement)
          end
        end)
    end

    # Follows one row at a time until no row offers anything new. `first` is the
    # position, among the rows that offer something, followed before the rest.
    defp walk(setup, tmp, first) do
      build!(setup, :here)

      state = %{
        counts: probe(),
        followed: MapSet.new(),
        migrations: [],
        violations: [],
        offered: 0
      }

      state = follow(setup, tmp, first, state, 0)

      {state, state.migrations}
    end

    defp follow(setup, _tmp, _first, state, step) when step > 12 do
      %{state | violations: state.violations ++ ["#{setup.name}: the rows never settle"]}
    end

    defp follow(setup, tmp, first, state, step) do
      offered = Enum.reject(rows(), &(&1.blocks == [] or waiting?(&1)))
      state = if step == 0, do: %{state | offered: length(offered)}, else: state
      pending = Enum.reject(offered, &MapSet.member?(state.followed, values(&1)))

      case Enum.at(pending, if(step == 0, do: first, else: 0)) || List.first(pending) do
        nil ->
          ready(setup, state, first)

        row ->
          case apply_row(row, tmp) do
            {:ok, migrations} ->
              counts = probe()
              broken = broken(state.counts, counts, "here, after the #{row.table} row")

              state = %{
                state
                | counts: counts,
                  followed: MapSet.put(state.followed, values(row)),
                  migrations: state.migrations ++ migrations,
                  violations: state.violations ++ broken
              }

              follow(setup, tmp, first, state, step + 1)

            {:error, message} ->
              %{
                state
                | violations: state.violations ++ ["here, the #{row.table} row fails: #{message}"]
              }
          end
      end
    end

    defp ready(%{expect: :ready}, state, 0) do
      case Enum.reject(rows(), &(&1.status =~ ~r/^(Covered|Expected gap)/)) do
        [] ->
          state

        left ->
          told = Enum.map_join(left, "; ", &"#{&1.table}: #{&1.text}")
          %{state | violations: state.violations ++ ["does not reach Ready: #{told}"]}
      end
    end

    defp ready(_setup, state, _first), do: state

    # A row that names something to do before its command can work.
    defp waiting?(row),
      do: Enum.any?(row.steps, &(&1 =~ ~r/^First |too before you run this/))

    defp values(row), do: Enum.map(row.blocks, & &1.value)

    # The migrations one database has run, run on another that was built without
    # the hand-made changes.
    defp elsewhere(_setup, []), do: []

    defp elsewhere(setup, migrations) do
      build!(setup, :elsewhere)

      {_counts, violations} =
        Enum.reduce(migrations, {probe(), []}, fn file, {before, violations} ->
          case migrate(file) do
            :ok ->
              counts = probe()
              broken = broken(before, counts, "elsewhere, after #{Path.basename(file)}")
              {counts, violations ++ broken}

            {:error, message} ->
              {before, violations ++ ["elsewhere, #{Path.basename(file)} fails: #{message}"]}
          end
        end)

      Harness.cleanup!(migrations)
      violations
    end

    # Does with each copied value what the line under it says, without editing
    # it: a command writes a migration, text for a migration is pasted into one,
    # and anything else is run on the database.
    defp apply_row(row, tmp) do
      {commands, rest} =
        Enum.split_with(row.blocks, &String.starts_with?(&1.value, @generate))

      {pasted, run} = Enum.split_with(rest, &(&1.follow_up =~ "migration"))

      for block <- run, statement <- String.split(block.value, "\n"), do: query!(statement)

      case {commands, pasted} do
        {[], []} ->
          {:ok, []}

        {[], pasted} ->
          paste_and_run(new_migration!(tmp), pasted)

        {[%{value: @generate <> arguments}], pasted} ->
          if String.starts_with?(arguments, "--tables") do
            paste_and_run(Harness.generate!(tmp, String.split(arguments, " ")), pasted)
          else
            {:ok, []}
          end
      end
    rescue
      error -> {:error, Exception.message(error)}
    end

    defp paste_and_run(file, pasted) do
      Enum.each(pasted, &paste!(file, &1))

      case migrate(file) do
        :ok ->
          # Kept on disk to run again elsewhere; forgotten so it can.
          Harness.cleanup!([file])
          {:ok, [file]}

        error ->
          error
      end
    end

    defp migrate(file) do
      {:ok, _log} = Harness.migrate_up(file)
      :ok
    rescue
      error -> {:error, Exception.message(error)}
    end

    # An empty migration, as `mix ecto.gen.migration` leaves one to paste into.
    defp new_migration!(tmp) do
      unique = System.unique_integer([:positive])
      directory = Path.join(tmp, "priv/repo/migrations")
      file = Path.join(directory, "#{30_000_000_000_000 + unique}_pasted_fix.exs")
      File.mkdir_p!(directory)

      File.write!(file, """
      defmodule CoverageFixMatrixPasted#{unique} do
        use Ecto.Migration

        def up do
        end

        def down do
        end
      end
      """)

      file
    end

    defp paste!(file, %{value: code, follow_up: follow_up}) do
      {anchor, replacement} =
        if follow_up =~ "start of",
          do: {"def up do\n", "def up do\n" <> code <> "\n"},
          else: {"\n  end\n\n  def down do", "\n" <> code <> "\n  end\n\n  def down do"}

      source = File.read!(file)
      true = source =~ anchor
      File.write!(file, String.replace(source, anchor, replacement, global: false))
    end

    # The page's rows, in the order it shows them, for each schema with tables.
    defp rows do
      %{rows: found} =
        query!("""
        SELECT DISTINCT n.nspname::text FROM pg_class c
        JOIN pg_namespace n ON n.oid = c.relnamespace
        WHERE n.nspname = ANY(#{schema_array()}) AND c.relkind IN ('r', 'p')
        """)

      found |> List.flatten() |> Enum.sort() |> Enum.flat_map(&rows/1)
    end

    defp rows(schema) do
      snapshot = Snapshot.load(Repo, schema)
      nil = snapshot.error

      (&Rows.coverage_table/1)
      |> render_component(
        coverage_for_schema: snapshot,
        schema_param: schema,
        base_path: "/audit",
        static_preview: true,
        open_fixes: MapSet.new()
      )
      |> LazyHTML.from_fragment()
      |> LazyHTML.query("tbody tr")
      |> Enum.map(&row(&1, schema))
    end

    defp row(node, schema) do
      blocks =
        node
        |> LazyHTML.query(".tl-fix")
        |> Enum.flat_map(fn fix ->
          fix
          |> LazyHTML.query("[data-tl-copy]")
          |> LazyHTML.attribute("data-tl-copy")
          |> Enum.map(&%{value: &1, follow_up: text(fix, ".tl-row-action__hint")})
        end)

      %{
        table: "#{schema}.#{text(node, ~s(td[data-label="TABLE"]))}",
        status: text(node, ~s(td[data-label="STATUS"])),
        steps: node |> LazyHTML.query(".tl-coverage-step") |> Enum.map(&text/1),
        text: text(node, ~s(td[data-label="DETAILS"])),
        blocks: blocks
      }
    end

    defp text(node, selector), do: node |> LazyHTML.query(selector) |> text()

    defp text(node),
      do: node |> LazyHTML.text() |> String.replace(~r/\s+/, " ") |> String.trim()

    # What one insert, one update and one delete leave in the audit trail, for
    # every table rows can be written to. Each table is written to and rolled
    # back, so nothing stays.
    defp probe do
      %{rows: [[counts]]} = query!("SELECT fix_matrix.probe(#{schema_array()})")

      counts
    end

    # One round trip for all the tables. Each block raises to undo its writes;
    # what it counted stays in the variable.
    defp probe_function do
      """
      CREATE FUNCTION fix_matrix.probe(schemas text[]) RETURNS jsonb LANGUAGE plpgsql AS $probe$
      DECLARE
        t record;
        counted jsonb;
        result jsonb := '{}';
      BEGIN
        FOR t IN
          SELECT n.nspname::text AS schema, c.relname::text AS name,
                 format('%I.%I', n.nspname, c.relname) AS host
          FROM pg_class c JOIN pg_namespace n ON n.oid = c.relnamespace
          WHERE n.nspname = ANY(schemas) AND c.relkind = 'r'
        LOOP
          BEGIN
            EXECUTE format('INSERT INTO %s (id, region, note) VALUES (1, %L, ''a'')', t.host,
                           CASE WHEN right(t.name, 3) = '_us' THEN 'us' ELSE 'eu' END);
            EXECUTE format('UPDATE %s SET note = ''b'' WHERE id = 1', t.host);
            EXECUTE format('DELETE FROM %s WHERE id = 1', t.host);

            SELECT jsonb_build_object(
                     'insert', count(*) FILTER (WHERE op = 'insert'),
                     'update', count(*) FILTER (WHERE op = 'update'),
                     'delete', count(*) FILTER (WHERE op = 'delete'),
                     'before_values', count(changed_from))
              INTO counted
              FROM threadline.audit_changes
             WHERE table_schema = t.schema AND table_name = t.name;

            RAISE EXCEPTION USING ERRCODE = 'P0099';
          EXCEPTION WHEN SQLSTATE 'P0099' THEN
            result := result || jsonb_build_object(t.schema || '.' || t.name, counted);
          END;
        END LOOP;

        RETURN result;
      END $probe$
      """
    end

    defp schema_array, do: "ARRAY['#{Enum.join(@schemas, "','")}']"

    defp broken(before, counts, at) do
      for {table, was} <- before,
          now = Map.get(counts, table),
          now != nil,
          op <- @ops ++ ["before_values"],
          sentence = judged(op, was[op], now[op]),
          sentence != nil,
          do: "#{at}: #{table} #{sentence}"
    end

    # Records may appear where there were none, and a double may become one.
    defp judged("before_values", was, now) do
      if was > 0 and now == 0, do: "no longer records before-values"
    end

    defp judged(op, was, now) do
      cond do
        now < min(was, 1) -> "no longer records an #{op} (#{was} -> #{now})"
        now > max(was, 1) -> "records an #{op} #{now} times (#{was} -> #{now})"
        true -> nil
      end
    end

    defp query!(sql), do: SQL.query!(Repo, sql, [])
  end
end
