if Code.ensure_loaded?(Phoenix.LiveView) do
  defmodule Threadline.Test.CoverageFixMatrix do
    @moduledoc """
    Holds what the Coverage rows offer to one bar, for one trigger setup.

    The setup is built in this database, its rows are rendered, and everything a
    row asks for is done as the row says: copied text is used unchanged, and a
    step that says "First" or "Correct that entry" is carried out. Every order
    the page allows is walked. After each action every table is written to, in an
    ordinary session and in a replica session, and the audit records counted:

      * nothing may be recorded less than before, or twice where it was not, and
        no value that was hidden may be stored in clear;
      * every action has to change the page;
      * following the rows has to end with every table Covered, unless part of
        the setup is fixed by hand. A table may stay otherwise only if it is, or
        waits on, a table the page said from the start is fixed by hand, and its
        row has to say what to do;
      * the migrations written along the way have to run on a second database
        built without the hand-made changes, and are held to the same bar there.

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
    @ops for prefix <- ["", "replica "],
             op <- ["insert", "update", "delete"],
             do: prefix <> op
    # A row that says one of these is fixed by hand.
    @by_hand ~r/by hand|your own migration|No command is shown|Rename |expected_uncovered_tables, or/
    @max_actions 12

    def schemas, do: @schemas

    @doc "ExUnit setup: keeps the app env, and removes what a matrix test leaves."
    def setup_matrix(_context) do
      shell = Mix.shell()
      Mix.shell(Mix.Shell.Process)
      config = Application.fetch_env(:threadline, :trigger_capture)

      tmp =
        Path.join(
          System.tmp_dir!(),
          # CI runs partitions side by side, and each VM counts from the start.
          "threadline-fix-matrix-#{System.pid()}-#{System.unique_integer([:positive])}"
        )

      File.mkdir_p!(tmp)

      ExUnit.Callbacks.on_exit(fn ->
        Mix.shell(shell)

        case config do
          {:ok, value} -> Application.put_env(:threadline, :trigger_capture, value)
          :error -> Application.delete_env(:threadline, :trigger_capture)
        end

        Harness.cleanup!(Harness.migration_files(tmp))
        reset!()
        File.rm_rf!(tmp)
      end)

      {:ok, tmp: tmp}
    end

    @doc "Every way `setup` breaks the bar, as sentences. Empty means it holds."
    def violations(setup, tmp) do
      run = start(setup)
      {found, _seen} = explore(setup, tmp, run, {[], MapSet.new([state(run)])})

      Enum.uniq(found)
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

    # The steps of the walk that `CoverageFixMessages` shares: one way to build a
    # setup, write to its tables, run a migration and judge what changed.

    @doc "Sets `:trigger_capture` to the setup's table entries."
    def put_config(config) do
      if config == %{},
        do: Application.delete_env(:threadline, :trigger_capture),
        else: Application.put_env(:threadline, :trigger_capture, tables: config)
    end

    @doc "The steps `table`'s row says to take before anything is copied, as written."
    def first_steps(table) do
      for row <- rows(),
          row.table == table,
          step <- row.steps,
          step =~ ~r/^First |Correct that entry/,
          do: step
    end

    @doc """
    Carries out the step `sentence` asks for on `table`, as the walk does.
    Returns the SQL it ran and the `:trigger_capture` entries it left.
    """
    def carry_out!(sentence, table, config) do
      case perform(:first, sentence, %{table: table}, %{config: config}, nil) do
        {:ok, effects, config} -> {for({:sql, statement} <- effects, do: statement), config}
        {:error, message} -> raise message
      end
    end

    @doc """
    Builds the setup in this database. `:elsewhere` leaves out what was done by
    hand in one database only.
    """
    def build!(setup, environment) do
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

    # -- Walking the page ----------------------------------------------------

    # Depth first over the orders the page allows. The database is in `run`'s
    # state on the way in; a second action from the same state rebuilds it, and a
    # state already walked is not walked again.
    defp explore(setup, tmp, run, {violations, seen}) do
      cond do
        run.stopped? ->
          {violations ++ run.violations, seen}

        run.depth > @max_actions ->
          {violations ++ run.violations ++ ["the rows never settle"], seen}

        true ->
          case actions(run.rows) do
            [] ->
              settle(setup, run, violations, seen)

            actions ->
              actions
              |> Enum.with_index()
              |> Enum.reduce({violations, seen}, &follow(setup, tmp, run, &1, &2))
          end
      end
    end

    defp follow(setup, tmp, run, {action, index}, {violations, seen}) do
      if index > 0, do: restore(setup, run)

      next = step(tmp, run, action)
      state = state(next)

      if not next.stopped? and MapSet.member?(seen, state),
        do: {violations ++ next.violations, seen},
        else: explore(setup, tmp, next, {violations, MapSet.put(seen, state)})
    end

    defp state(run), do: {run.rows, run.counts, run.config}

    defp start(setup) do
      put_config(setup.config)
      build!(setup, :here)
      rows = rows()

      %{
        rows: rows,
        first_rows: rows,
        counts: probe(),
        config: setup.config,
        effects: [],
        depth: 0,
        violations: [],
        stopped?: false
      }
    end

    # Puts the database back into `run`'s state: what was done is done again,
    # without reading the page or writing to the tables on the way.
    defp restore(setup, run) do
      build!(setup, :here)

      for effect <- run.effects do
        case effect do
          {:migration, file, config} ->
            put_config(config)
            :ok = migrate(file)

          {_where, statement} ->
            query!(statement)
        end
      end

      put_config(run.config)
    end

    # Nothing is left to do on the page. The same migrations in the same order
    # run the same elsewhere, so they are run there once.
    defp settle(setup, run, violations, seen) do
      events = Enum.reject(run.effects, &match?({:here_sql, _}, &1))
      key = {:elsewhere, Enum.map(events, &written/1)}
      settled = violations ++ run.violations ++ settled(setup, run)

      if MapSet.member?(seen, key),
        do: {settled, seen},
        else: {settled ++ elsewhere(setup, events), MapSet.put(seen, key)}
    end

    # A migration without the module name, which is new every time.
    defp written({:migration, file, _config}),
      do: file |> File.read!() |> String.replace(~r/\Adefmodule .*\n/, "")

    defp written(event), do: event

    # What the page lets the reader do now. Two rows that ask for the very same
    # thing are one action: doing it from either has the same effect.
    defp actions(rows) do
      rows
      |> Enum.flat_map(fn row ->
        firsts = Enum.filter(row.steps, &(&1 =~ ~r/^First |Correct that entry/))
        waiting? = Enum.any?(row.steps, &(&1 =~ "too before you run this"))
        command? = Enum.any?(row.blocks, &String.starts_with?(&1.value, @generate))

        instructions = Enum.map(firsts, &%{id: {row.table, :first, &1}, row: row})

        if row.blocks == [] or waiting? or (firsts != [] and command?),
          do: instructions,
          else: instructions ++ [%{id: {row.table, :copy, values(row)}, row: row}]
      end)
      |> Enum.uniq_by(&effect/1)
    end

    defp effect(%{id: {_table, :copy, _values}, row: row}), do: row.blocks

    # A sentence that names its table means the same on any row.
    defp effect(%{id: {table, :first, sentence}}) do
      if sentence =~ ~r/fix_matrix/, do: sentence, else: {table, sentence}
    end

    defp step(tmp, run, %{id: {table, kind, payload}, row: row}) do
      run = %{run | depth: run.depth + 1}

      case perform(kind, payload, row, run, tmp) do
        {:error, message} ->
          stop(run, "here, #{table} fails: #{message}")

        {:ok, effects, config} ->
          counts = probe()
          rows = rows()
          broken = broken(run.counts, counts, "here, after the #{table} row")

          idle =
            if rows == run.rows,
              do: ["#{table}: doing what the row says changes nothing: #{inspect(payload)}"],
              else: []

          %{
            run
            | rows: rows,
              counts: counts,
              config: config,
              effects: run.effects ++ effects,
              violations: run.violations ++ broken ++ idle,
              stopped?: idle != []
          }
      end
    end

    defp stop(run, message),
      do: %{run | violations: run.violations ++ [message], stopped?: true}

    # Nothing is left to do on the page.
    defp settled(setup, run) do
      by_hand_first = by_hand(run.first_rows)
      by_hand_now = by_hand(run.rows)
      waits_on_by_hand = point(run.rows, by_hand_first)
      left = Enum.reject(run.rows, &done?/1)

      stuck =
        Enum.flat_map(left, fn row ->
          cond do
            row.blocks != [] ->
              ["#{row.table}: offers text that cannot be followed: #{row.text}"]

            row.table not in by_hand_now ->
              ["#{row.table}: nothing to do, and no one is told why: #{row.text}"]

            row.table not in waits_on_by_hand ->
              ["#{row.table}: was offered a fix and did not end Covered: #{row.text}"]

            true ->
              []
          end
        end)

      not_ready =
        if setup.expect == :ready and left != [],
          do: ["does not reach Ready: " <> Enum.map_join(left, "; ", &"#{&1.table}: #{&1.text}")],
          else: []

      stuck ++ not_ready
    end

    defp done?(row), do: row.status =~ ~r/^(Covered|Expected gap)/

    # The tables whose rows say they are fixed by hand, or point at one that is.
    defp by_hand(rows) do
      said = for row <- rows, row.text =~ @by_hand, into: MapSet.new(), do: row.table

      point(rows, said)
    end

    defp point(rows, found) do
      more =
        for row <- rows,
            row.table not in found,
            not done?(row),
            Enum.any?(found, &String.contains?(row.text, &1)),
            into: found,
            do: row.table

      if MapSet.size(more) == MapSet.size(found), do: found, else: point(rows, more)
    end

    # -- Doing what a row says -----------------------------------------------

    # Does with each copied value what the line under it says, without editing
    # it: a command writes a migration, text for a migration is pasted into one,
    # and anything else is run on the database.
    defp perform(:copy, _values, row, run, tmp) do
      {commands, rest} =
        Enum.split_with(row.blocks, &String.starts_with?(&1.value, @generate))

      {pasted, sql} = Enum.split_with(rest, &(&1.follow_up =~ "migration"))
      run_here = run_here(sql)
      file = migration_for(commands, pasted, tmp)

      case file && paste_and_run(file, pasted) do
        nil -> {:ok, run_here, run.config}
        :ok -> {:ok, run_here ++ [{:migration, file, run.config}], run.config}
        error -> error
      end
    rescue
      error -> {:error, Exception.message(error)}
    end

    defp perform(:first, sentence, row, run, _tmp) do
      cond do
        sentence =~ "First add a primary key" ->
          add_key(row.table, run)

        sentence =~ "First remove primary_key:" or sentence =~ "Correct that entry" ->
          configure(run, row.table, &Keyword.delete(&1, :primary_key))

        true ->
          case entry_change(sentence) do
            {table, change} -> configure(run, table, change)
            nil -> {:error, "the matrix cannot carry out: #{sentence}"}
          end
      end
    rescue
      error -> {:error, Exception.message(error)}
    end

    defp run_here(blocks) do
      for block <- blocks, statement <- String.split(block.value, "\n") do
        query!(statement)
        {:here_sql, statement}
      end
    end

    # The migration the row's text goes into, if any of it goes into one.
    defp migration_for([], [], _tmp), do: nil
    defp migration_for([], _pasted, tmp), do: new_migration!(tmp)

    defp migration_for([%{value: @generate <> arguments}], _pasted, tmp) do
      if String.starts_with?(arguments, "--tables"),
        do: Harness.generate!(tmp, String.split(arguments, " "))
    end

    # A partitioned table's key has to include its partition key.
    defp add_key(table, run) do
      [schema, name] = String.split(table, ".", parts: 2)
      qualified = ~s|"#{schema}"."#{name}"|
      columns = if partitioned?(qualified), do: "id, region", else: "id"
      statement = "ALTER TABLE #{qualified} ADD PRIMARY KEY (#{columns})"
      query!(statement)

      {:ok, [{:sql, statement}], run.config}
    end

    # `{table, change}` for a sentence that asks to change its capture entry.
    defp entry_change(sentence) do
      store = ~r/First set store_changed_from: true for (\S+) in/
      missing = ~r/First remove the columns (\S+) doesn't have/
      key = ~r/First remove the key column of (\S+) from/
      unmasked = ~r/First add (.+) to mask: or exclude: for (\S+) in/

      cond do
        match = Regex.run(store, sentence) ->
          [_, table] = match
          {table, &Keyword.put(&1, :store_changed_from, true)}

        match = Regex.run(missing, sentence) ->
          [_, table] = match
          columns = columns(table)
          {table, &only(&1, fn column -> column in columns end)}

        match = Regex.run(key, sentence) ->
          [_, table] = match
          keys = key_columns(table)
          {table, &only(&1, fn column -> column not in keys end)}

        match = Regex.run(unmasked, sentence) ->
          [_, names, table] = match
          added = String.split(names, ", ")
          {table, fn entry -> Keyword.update(entry, :mask, added, &Enum.uniq(&1 ++ added)) end}

        true ->
          nil
      end
    end

    defp configure(run, table, change) do
      entry = change.(Map.get(run.config, table, []))

      config =
        if entry == [],
          do: Map.delete(run.config, table),
          else: Map.put(run.config, table, entry)

      put_config(config)

      {:ok, [], config}
    end

    defp only(entry, keep?),
      do: Enum.reduce([:mask, :exclude], entry, &only(&2, &1, keep?))

    defp only(entry, option, keep?) do
      case Enum.filter(Keyword.get(entry, option, []), keep?) do
        [] -> Keyword.delete(entry, option)
        kept -> Keyword.put(entry, option, kept)
      end
    end

    defp partitioned?(qualified) do
      %{rows: [[partitioned?]]} =
        query!("""
        SELECT relkind = 'p' OR relispartition FROM pg_class
        WHERE oid = '#{qualified}'::regclass
        """)

      partitioned?
    end

    defp columns(table) do
      %{rows: rows} =
        query!("""
        SELECT attname::text FROM pg_attribute
        WHERE attrelid = '#{table}'::regclass AND attnum > 0 AND NOT attisdropped
        """)

      List.flatten(rows)
    end

    defp key_columns(table) do
      %{rows: rows} =
        query!("""
        SELECT a.attname::text FROM pg_index i
        JOIN pg_attribute a ON a.attrelid = i.indrelid AND a.attnum = ANY(i.indkey::int2[])
        WHERE i.indrelid = '#{table}'::regclass AND i.indisprimary
        """)

      List.flatten(rows)
    end

    # The migrations and schema changes one database has had, run on another that
    # was built without the hand-made changes.
    defp elsewhere(_setup, []), do: []

    defp elsewhere(setup, events) do
      build!(setup, :elsewhere)

      {_counts, violations} =
        Enum.reduce(events, {probe(), []}, fn event, {before, violations} ->
          {name, result} = replay(event)

          case result do
            :ok ->
              counts = probe()
              broken = broken(before, counts, "elsewhere, after #{name}")
              {counts, violations ++ broken}

            {:error, message} ->
              {before, violations ++ ["elsewhere, #{name} fails: #{message}"]}
          end
        end)

      violations
    end

    defp replay({:migration, file, config}) do
      put_config(config)
      {Path.basename(file), migrate(file)}
    end

    defp replay({:sql, statement}) do
      query!(statement)
      {statement, :ok}
    rescue
      error -> {statement, {:error, Exception.message(error)}}
    end

    defp paste_and_run(file, pasted) do
      Enum.each(pasted, &paste!(file, &1))
      migrate(file)
    end

    @doc """
    Runs a migration and returns `:ok` or `{:error, message}`. It is run again
    when a branch is replayed, and elsewhere, so its module is forgotten.
    """
    def migrate(file) do
      {:ok, _log} = Harness.migrate_up(file)
      :ok
    rescue
      error -> {:error, Exception.message(error)}
    after
      Harness.cleanup!([file])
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

    @doc "Puts `code` at the start or the end of the migration's `def up`, as `follow_up` says."
    def paste!(file, %{value: code, follow_up: follow_up}) do
      {anchor, replacement} =
        if follow_up =~ "start of",
          do: {"def up do\n", "def up do\n" <> code <> "\n"},
          else: {"\n  end\n\n  def down do", "\n" <> code <> "\n  end\n\n  def down do"}

      source = File.read!(file)
      true = source =~ anchor
      File.write!(file, String.replace(source, anchor, replacement, global: false))
    end

    # -- Reading the page ----------------------------------------------------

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

    defp values(row), do: Enum.map(row.blocks, & &1.value)

    defp text(node, selector), do: node |> LazyHTML.query(selector) |> text()

    defp text(node),
      do: node |> LazyHTML.text() |> String.replace(~r/\s+/, " ") |> String.trim()

    # -- Writing to every table ----------------------------------------------

    @doc """
    What one insert, one update and one delete leave in the audit trail, for
    every table rows can be written to. Each table is written to and rolled
    back, so nothing stays.
    """
    def probe do
      %{rows: [[counts]]} = query!("SELECT fix_matrix.probe(#{schema_array()})")

      counts
    end

    # One round trip for all the tables. Each block raises to undo its writes and
    # its replication role; what it counted stays in the variable.
    defp probe_function do
      """
      CREATE FUNCTION fix_matrix.probe(schemas text[]) RETURNS jsonb LANGUAGE plpgsql AS $probe$
      DECLARE
        t record;
        role text;
        prefix text;
        counted jsonb;
        result jsonb := '{}';
      BEGIN
        FOR t IN
          SELECT n.nspname::text AS schema, c.relname::text AS name,
                 format('%I.%I', n.nspname, c.relname) AS host
          FROM pg_class c JOIN pg_namespace n ON n.oid = c.relnamespace
          WHERE n.nspname = ANY(schemas) AND c.relkind = 'r'
        LOOP
          FOREACH role IN ARRAY ARRAY['origin', 'replica'] LOOP
            prefix := CASE role WHEN 'replica' THEN 'replica ' ELSE '' END;

            BEGIN
              EXECUTE format('SET LOCAL session_replication_role = %L', role);
              EXECUTE format('INSERT INTO %s (id, region, note) VALUES (1, %L, ''a'')', t.host,
                             CASE WHEN right(t.name, 3) = '_us' THEN 'us' ELSE 'eu' END);
              EXECUTE format('UPDATE %s SET note = ''b'' WHERE id = 1', t.host);
              EXECUTE format('DELETE FROM %s WHERE id = 1', t.host);

              SELECT jsonb_build_object(
                       prefix || 'insert', count(*) FILTER (WHERE op = 'insert'),
                       prefix || 'update', count(*) FILTER (WHERE op = 'update'),
                       prefix || 'delete', count(*) FILTER (WHERE op = 'delete'),
                       prefix || 'before_values', count(changed_from),
                       prefix || 'clear', count(*) FILTER (
                         WHERE data_after ->> 'note' IN ('a', 'b')
                            OR changed_from ->> 'note' IN ('a', 'b')))
                INTO counted
                FROM threadline.audit_changes
               WHERE table_schema = t.schema AND table_name = t.name;

              RAISE EXCEPTION USING ERRCODE = 'P0099';
            EXCEPTION WHEN SQLSTATE 'P0099' THEN
              result := jsonb_set(result, ARRAY[t.schema || '.' || t.name],
                          coalesce(result -> (t.schema || '.' || t.name), '{}') || counted);
            END;
          END LOOP;
        END LOOP;

        RETURN result;
      END $probe$
      """
    end

    defp schema_array, do: "ARRAY['#{Enum.join(@schemas, "','")}']"

    @doc "Every table of `counts` that breaks the bar against `before`, as sentences."
    def broken(before, counts, at) do
      for {table, was} <- before,
          now = Map.get(counts, table),
          now != nil,
          sentence <- judge(was, now),
          do: "#{at}: #{table} #{sentence}"
    end

    # Records may appear where there were none, and a double may become one.
    defp judge(was, now) do
      records =
        for op <- @ops, sentence = judged(op, was[op], now[op]), sentence != nil, do: sentence

      values =
        for prefix <- ["", "replica "],
            sentence <- values(was, now, prefix),
            do: sentence

      records ++ values
    end

    defp values(was, now, prefix) do
      before =
        if was[prefix <> "before_values"] > 0 and now[prefix <> "before_values"] == 0,
          do: ["no longer records #{prefix}before-values"],
          else: []

      hidden? = was[prefix <> "insert"] > 0 and was[prefix <> "clear"] == 0

      clear =
        if hidden? and now[prefix <> "clear"] > 0,
          do: ["now stores a hidden value in clear (#{prefix}writes)"],
          else: []

      before ++ clear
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
