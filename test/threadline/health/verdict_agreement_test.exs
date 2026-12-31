if Code.ensure_loaded?(Phoenix.LiveView) do
  defmodule Threadline.Health.VerdictAgreementTest.Auth do
    def authorize(_), do: true
  end

  defmodule Threadline.Health.VerdictAgreementTest.Router do
    use Threadline.OperatorSurfaceTest.Router

    alias Threadline.Health.VerdictAgreementTest.Auth

    scope "/" do
      pipe_through(:browser)

      Threadline.OperatorSurface.Router.threadline_operator_surface("/audit",
        adopter_acknowledges_unauthenticated: true,
        coverage_authorize_fn: &Auth.authorize/1
      )
    end
  end

  defmodule Threadline.Health.VerdictAgreementTest.Endpoint do
    use Threadline.OperatorSurfaceTest.Endpoint,
      router: Threadline.Health.VerdictAgreementTest.Router
  end

  defmodule Threadline.Health.VerdictAgreementTest do
    @moduledoc """
    One real-PostgreSQL schema, asserted the same way on every surface that
    reports coverage: the shared result, the Coverage page, the header chip and
    `mix threadline.verify_coverage`.
    """

    # async: false: creates schemas, changes application env and runs a Mix task.
    use ExUnit.Case, async: false

    use Threadline.OperatorSurfaceCase,
      endpoint: Threadline.Health.VerdictAgreementTest.Endpoint

    import ExUnit.CaptureIO

    alias Ecto.Adapters.SQL
    alias Mix.Tasks.Threadline.VerifyCoverage
    alias Threadline.Capture.TriggerSQL
    alias Threadline.Health
    alias Threadline.Health.Verdict
    alias Threadline.Test.LegacyTriggerSQL

    @repo Threadline.Test.Repo
    @schema "verdict_agreement"
    @parent_schema "verdict_agreement_parent"
    @global_function ~s|"threadline"."threadline_capture_changes"|

    # One table per way a table can be, all in one schema.
    @matrix %{
      "covered_t" => :covered,
      "legacy_t" => :covered,
      "disabled_t" => :needs_fix,
      "replica_t" => :needs_fix,
      "drifted_t" => :needs_fix,
      "duplicate_t" => :needs_fix,
      "shared_a" => :needs_fix,
      "shared_b" => :needs_fix,
      "gapfault_t" => :needs_fix,
      "parted" => :needs_fix,
      "parted_eu" => :needs_fix,
      "cloned" => :needs_fix,
      "cloned_eu" => :needs_fix,
      "cloned_us" => :covered,
      "doubled" => :needs_fix,
      "doubled_eu" => :needs_fix,
      "bare_t" => :not_covered,
      "gap_t" => :expected_gap
    }
    @page_chips %{
      covered: "Covered",
      needs_fix: "Needs a fix",
      not_covered: "Not covered",
      expected_gap: "Expected gap"
    }
    @mix_values %{
      covered: "covered",
      needs_fix: "needs_fix",
      not_covered: "uncovered",
      expected_gap: "expected"
    }

    setup_all do
      start_endpoint!(@endpoint)
      :ok
    end

    setup do
      originals =
        for key <- [:verify_coverage, :health] do
          {key, Application.fetch_env(:threadline, key)}
        end

      drop_schema!()
      query!("CREATE SCHEMA #{@schema}")

      on_exit(fn ->
        drop_schema!()

        Enum.each(originals, fn
          {key, {:ok, value}} -> Application.put_env(:threadline, key, value)
          {key, :error} -> Application.delete_env(:threadline, key)
        end)
      end)

      Mix.Task.reenable("threadline.verify_coverage")

      {:ok, conn: build_conn()}
    end

    test "a drifted table is never Covered or Ready on any surface", %{conn: conn} do
      healthy_table!("healthy")
      drifted_table!("drifted")

      {:ok, view, _html} = live(conn, "/audit/coverage?schema=#{@schema}")
      html = render(view)

      assert page_rows(html) == [{"drifted", "Needs a fix"}, {"healthy", "Covered"}]
      assert page_badge(html) == "Not ready"

      drifted_row = row_html(view, "tl-table__row--needs-fix")
      assert drifted_row =~ "drifted"
      assert drifted_row =~ "Capture records"
      assert drifted_row =~ "mix threadline.gen.triggers --tables #{@schema}.drifted"
      refute drifted_row =~ "Add capture"

      assert header_text(view) == "#{@schema}: Not ready (1 table)"
      assert has_element?(view, ~s([data-testid="coverage-status"].tl-chip--warning))

      {reason, output} = verify_coverage(["drifted", "healthy"])

      assert reason == {:shutdown, 1}
      assert mix_rows(output) == %{"drifted" => "needs_fix", "healthy" => "covered"}

      assert {:ok, verdict} = Verdict.fetch(@repo, @schema)
      assert verdict.status == :not_ready
      assert Verdict.tables(verdict, :needs_fix) == ["drifted"]
      assert Verdict.tables(verdict, :covered) == ["healthy"]
      assert Verdict.count(verdict, :needs_fix) == 1
    end

    test "a trigger that skips changes is never Covered or Ready on any surface", %{conn: conn} do
      healthy_table!("healthy")
      table!("partial_t")

      query!(
        "CREATE TRIGGER threadline_audit_#{@schema}_partial_t AFTER INSERT " <>
          "ON #{@schema}.partial_t FOR EACH ROW EXECUTE FUNCTION #{@global_function}('id')"
      )

      {:ok, view, _html} = live(conn, "/audit/coverage?schema=#{@schema}")
      html = render(view)

      assert page_rows(html) == [{"partial_t", "Needs a fix"}, {"healthy", "Covered"}]
      assert page_badge(html) == "Not ready"

      row = row_html(view, "tl-table__row--needs-fix")
      assert row =~ "Capture misses changes"
      assert row =~ "Fix this by hand"
      refute row =~ "data-tl-copy"

      assert header_text(view) == "#{@schema}: Not ready (1 table)"

      {reason, output} = verify_coverage(["partial_t", "healthy"])

      assert reason == {:shutdown, 1}
      assert mix_rows(output) == %{"partial_t" => "needs_fix", "healthy" => "covered"}
      assert output =~ ~r/^ERROR +capture_trigger_incomplete /m
    end

    test "every state reads the same on the page, the header and the Mix task", %{conn: conn} do
      build_matrix!()

      assert {:ok, verdict} = Verdict.fetch(@repo, @schema)
      assert Map.new(verdict.tables, &{&1.table, &1.state}) == @matrix
      assert verdict.status == :not_ready

      {:ok, view, _html} = live(conn, "/audit/coverage?schema=#{@schema}")
      html = render(view)

      # The legacy trigger is covered, and says it could not be fully checked.
      assert Map.new(page_rows(html)) ==
               @matrix
               |> Map.new(fn {table, state} -> {table, @page_chips[state]} end)
               |> Map.put("legacy_t", "Covered Warning")

      assert page_badge(html) == "Not ready"
      assert header_text(view) == "#{@schema}: Not ready (14 tables)"

      {reason, output} = verify_coverage(["absent_t" | Map.keys(@matrix)])

      assert reason == {:shutdown, 1}

      assert mix_rows(output) ==
               @matrix
               |> Map.new(fn {table, state} -> {table, @mix_values[state]} end)
               |> Map.put("absent_t", "missing")

      assert output =~ "summary: 3/19 expected tables covered (15 violated)"
      assert output =~ "result: Not ready (3 covered, 13 needs_fix, 1 uncovered, 1 expected)"
      refute output =~ "not gated (not in :expected_tables)"

      for table <- ["gap_t", "gapfault_t"], do: assert(output =~ contradiction_note(table))
    end

    test "the page offers capture on the partitioned table, not on its partitions",
         %{conn: conn} do
      partitioned!("parted", ["eu", "us"])

      {:ok, view, _html} = live(conn, "/audit/coverage?schema=#{@schema}")
      html = render(view)

      assert offered_command(html, "parted") ==
               "mix threadline.gen.triggers --tables #{@schema}.parted"

      for partition <- ["parted_eu", "parted_us"] do
        assert offered_command(html, partition) == nil

        assert uncovered_actions(html, partition) ==
                 "No capture, so changes aren't recorded. " <>
                   "Add capture to #{@schema}.parted to cover this partition"
      end

      # Running everything the page offers leaves the tree Ready.
      query!(TriggerSQL.create_trigger("#{@schema}.parted"))

      assert {:ok, %{status: :ready}} = Verdict.fetch(@repo, @schema)
    end

    test "a parent whose partition has capture is offered the command only with the drop",
         %{conn: conn} do
      partitioned!("parted", ["eu"])
      query!(TriggerSQL.create_trigger("#{@schema}.parted_eu"))

      {:ok, view, _html} = live(conn, "/audit/coverage?schema=#{@schema}")
      html = render(view)

      assert offered_command(html, "parted") ==
               "mix threadline.gen.triggers --tables #{@schema}.parted"

      actions = uncovered_actions(html, "parted")

      drop =
        ~s|DROP TRIGGER IF EXISTS "threadline_audit_#{@schema}_parted_eu" | <>
          ~s|ON "#{@schema}"."parted_eu";|

      assert actions =~ "1. Command"
      assert actions =~ "2. Migration code"
      assert actions =~ drop

      # Following that text: the parent's migration plus the drop.
      query!(TriggerSQL.create_trigger("#{@schema}.parted"))
      query!(drop)

      assert {:ok, %{status: :ready}} = Verdict.fetch(@repo, @schema)
      assert Health.trigger_findings(repo: @repo, schema: @schema) == []
    end

    test "a listed expected gap prints expected, says why, and passes" do
      table!("gap_t")
      healthy_table!("covered_t")
      Application.put_env(:threadline, :health, expected_uncovered_tables: ["gap_t"])

      {reason, output} = verify_coverage(["covered_t", "gap_t"])

      assert reason == :ok
      assert mix_rows(output) == %{"covered_t" => "covered", "gap_t" => "expected"}
      assert output =~ contradiction_note("gap_t")
      assert output =~ "summary: 1/2 expected tables covered (0 violated)"
      assert output =~ "result: Ready (1 covered, 0 needs_fix, 0 uncovered, 1 expected)"
    end

    test "problems only in unlisted tables pass and are named as not gated" do
      healthy_table!("covered_t")
      table!("bare_t")
      disabled_table!("disabled_t")

      {reason, output} = verify_coverage(["covered_t"])

      assert reason == :ok
      assert output =~ "result: Not ready (1 covered, 1 needs_fix, 1 uncovered, 0 expected)"
      assert output =~ "not gated (not in :expected_tables): bare_t, disabled_t\n"
    end

    test "a listed partition of a faulty parent fails on its own" do
      faulty_partitioned_table!()

      {reason, output} = verify_coverage(["parted_eu"])

      assert reason == {:shutdown, 1}
      assert mix_rows(output) == %{"parted_eu" => "needs_fix"}
      assert output =~ "summary: 0/1 expected tables covered (1 violated)"
      # The finding that fails the listed row is gated, though it names the parent.
      assert output =~ inherited_note("parted_eu", "#{@schema}.parted")
      assert output =~ "findings: 1 gated error(s), 0 not-gated error(s), 0 warning(s)"
      refute output =~ "NOT GATED"
    end

    test "a parent in another schema is named by the task and the page", %{conn: conn} do
      query!("CREATE SCHEMA #{@parent_schema}")

      query!(
        "CREATE TABLE #{@parent_schema}.orders (id bigint NOT NULL, region text NOT NULL, " <>
          "PRIMARY KEY (id, region)) PARTITION BY LIST (region)"
      )

      query!(
        "CREATE TABLE #{@schema}.orders_eu PARTITION OF #{@parent_schema}.orders " <>
          "FOR VALUES IN ('eu')"
      )

      query!(TriggerSQL.create_trigger("#{@parent_schema}.orders"))

      query!(
        "ALTER TABLE #{@parent_schema}.orders " <>
          "DISABLE TRIGGER threadline_audit_#{@parent_schema}_orders"
      )

      {reason, output} = verify_coverage(["orders_eu"])

      assert reason == {:shutdown, 1}
      assert mix_rows(output) == %{"orders_eu" => "needs_fix"}
      assert output =~ inherited_note("orders_eu", "#{@parent_schema}.orders")
      assert output =~ ~r/^ERROR +capture_trigger_disabled +#{@parent_schema}\.orders /m
      assert output =~ "findings: 1 gated error(s), 0 not-gated error(s), 0 warning(s)"
      refute output =~ "findings: none"

      {:ok, view, _html} = live(conn, "/audit/coverage?schema=#{@schema}")

      assert has_element?(
               view,
               ~s|.tl-coverage-pointer a[href="/audit/coverage?schema=#{@parent_schema}"]|,
               "#{@parent_schema}.orders"
             )
    end

    test "a listed parent fails on a partition in another schema that is switched off" do
      query!("CREATE SCHEMA #{@parent_schema}")

      query!(
        "CREATE TABLE #{@schema}.orders (id bigint NOT NULL, region text NOT NULL, " <>
          "PRIMARY KEY (id, region)) PARTITION BY LIST (region)"
      )

      query!(
        "CREATE TABLE #{@parent_schema}.orders_eu PARTITION OF #{@schema}.orders " <>
          "FOR VALUES IN ('eu')"
      )

      query!(TriggerSQL.create_trigger("#{@schema}.orders"))

      query!(
        "ALTER TABLE #{@parent_schema}.orders_eu " <>
          "DISABLE TRIGGER threadline_audit_#{@schema}_orders"
      )

      {reason, output} = verify_coverage(["orders"])

      assert reason == {:shutdown, 1}
      assert mix_rows(output) == %{"orders" => "needs_fix"}
      assert output =~ inherited_note("orders", "#{@parent_schema}.orders_eu")
      assert output =~ "findings: 1 gated error(s), 0 not-gated error(s), 0 warning(s)"
    end

    test "a schema with no tables is No tables found everywhere", %{conn: conn} do
      {:ok, view, _html} = live(conn, "/audit/coverage?schema=#{@schema}")

      assert render(view) =~ "No tables found"
      assert header_text(view) == "#{@schema}: No tables found"

      {reason, output} = verify_coverage(["absent_t"])

      assert reason == {:shutdown, 1}
      assert mix_rows(output) == %{"absent_t" => "missing"}

      assert output =~
               "result: No tables found (0 covered, 0 needs_fix, 0 uncovered, 0 expected)"
    end

    test "a failed inspection exits with couldn't check, never a result" do
      healthy_table!("covered_t")
      Application.put_env(:threadline, :health, expected_uncovered_tables: :not_a_list)

      assert_raise Mix.Error, ~r/couldn't check schema #{@schema}/, fn ->
        verify_coverage(["covered_t"])
      end
    end

    defp inherited_note(table, source) do
      "note: #{table} needs a fix because of the finding on #{source}."
    end

    defp contradiction_note(table) do
      "note: #{table} is in :expected_tables and in expected_uncovered_tables; " <>
        "remove it from one."
    end

    defp build_matrix! do
      healthy_table!("covered_t")
      drifted_table!("drifted_t")
      disabled_table!("disabled_t")
      table!("bare_t")
      table!("gap_t")
      disabled_table!("gapfault_t")
      faulty_partitioned_table!()
      partition_switched_off!()
      partition_captured_twice!()

      healthy_table!("replica_t")

      query!(
        "ALTER TABLE #{@schema}.replica_t " <>
          "ENABLE REPLICA TRIGGER threadline_audit_#{@schema}_replica_t"
      )

      healthy_table!("duplicate_t")

      query!(
        "CREATE TRIGGER audit_copy AFTER INSERT OR UPDATE OR DELETE " <>
          "ON #{@schema}.duplicate_t FOR EACH ROW EXECUTE FUNCTION #{@global_function}()"
      )

      query!(
        "CREATE FUNCTION #{@schema}.threadline_capture_changes_shared() RETURNS trigger " <>
          "LANGUAGE plpgsql AS $$ BEGIN RETURN NULL; END $$"
      )

      for table <- ["shared_a", "shared_b"] do
        table!(table)

        query!(
          "CREATE TRIGGER threadline_audit_#{table} AFTER INSERT OR UPDATE OR DELETE " <>
            "ON #{@schema}.#{table} FOR EACH ROW " <>
            "EXECUTE FUNCTION #{@schema}.threadline_capture_changes_shared('id')"
        )
      end

      table!("legacy_t")

      query!(
        LegacyTriggerSQL.v0_10_2_create_trigger(@schema, "legacy_t", "#{@global_function}()")
      )

      Application.put_env(:threadline, :health,
        expected_uncovered_tables: ["gap_t", "gapfault_t"]
      )
    end

    defp table!(table), do: query!("CREATE TABLE #{@schema}.#{table} (id bigserial PRIMARY KEY)")

    defp disabled_table!(table) do
      healthy_table!(table)

      query!(
        "ALTER TABLE #{@schema}.#{table} DISABLE TRIGGER threadline_audit_#{@schema}_#{table}"
      )
    end

    defp faulty_partitioned_table! do
      query!(
        "CREATE TABLE #{@schema}.parted (id bigint NOT NULL, region text NOT NULL, " <>
          "PRIMARY KEY (id, region)) PARTITION BY LIST (region)"
      )

      query!(
        "CREATE TABLE #{@schema}.parted_eu PARTITION OF #{@schema}.parted FOR VALUES IN ('eu')"
      )

      query!(TriggerSQL.create_trigger("#{@schema}.parted"))
      query!("ALTER TABLE #{@schema}.parted DISABLE TRIGGER threadline_audit_#{@schema}_parted")
    end

    # The parent's trigger stays enabled; one partition's copy of it is off.
    defp partition_switched_off! do
      query!(
        "CREATE TABLE #{@schema}.cloned (id bigint NOT NULL, region text NOT NULL, " <>
          "PRIMARY KEY (id, region)) PARTITION BY LIST (region)"
      )

      for region <- ["eu", "us"] do
        query!(
          "CREATE TABLE #{@schema}.cloned_#{region} PARTITION OF #{@schema}.cloned " <>
            "FOR VALUES IN ('#{region}')"
        )
      end

      query!(TriggerSQL.create_trigger("#{@schema}.cloned"))

      query!(
        "ALTER TABLE #{@schema}.cloned_eu DISABLE TRIGGER threadline_audit_#{@schema}_cloned"
      )
    end

    # The parent and its partition each get capture, so the partition carries
    # its own trigger beside the parent's copy.
    defp partition_captured_twice! do
      partitioned!("doubled", ["eu"])
      query!(TriggerSQL.create_trigger("#{@schema}.doubled"))
      query!(TriggerSQL.create_trigger("#{@schema}.doubled_eu"))
    end

    defp partitioned!(table, regions) do
      query!(
        "CREATE TABLE #{@schema}.#{table} (id bigint NOT NULL, region text NOT NULL, " <>
          "PRIMARY KEY (id, region)) PARTITION BY LIST (region)"
      )

      for region <- regions do
        query!(
          "CREATE TABLE #{@schema}.#{table}_#{region} PARTITION OF #{@schema}.#{table} " <>
            "FOR VALUES IN ('#{region}')"
        )
      end
    end

    # The command an Add capture row shows, or nil when it shows none.
    defp offered_command(html, table) do
      case Regex.run(~r/data-tl-copy="(mix threadline[^"]* #{@schema}\.#{table})"/, html) do
        [_, command] -> command
        nil -> nil
      end
    end

    defp uncovered_actions(html, table) do
      html
      |> LazyHTML.from_fragment()
      |> LazyHTML.query(~s([data-testid="coverage-table"] tbody tr.tl-table__row--uncovered))
      |> Enum.find(&(cell_text(&1, "TABLE") == table))
      |> LazyHTML.query(~s(td[data-label="DETAILS"] .tl-coverage-actions > *))
      |> Enum.map_join(" ", &(&1 |> LazyHTML.text() |> String.trim()))
      |> String.replace(~r/\s+/, " ")
    end

    defp drop_schema! do
      for schema <- [@schema, @parent_schema] do
        query!("DROP SCHEMA IF EXISTS #{schema} CASCADE")
      end
    end

    defp query!(sql), do: SQL.query!(@repo, sql, [])

    defp healthy_table!(table) do
      table!(table)
      query!(TriggerSQL.create_trigger("#{@schema}.#{table}"))
    end

    # The trigger records the key (a, b); the live primary key then becomes
    # (a, b, c), so every write after that is recorded under the wrong key.
    defp drifted_table!(table) do
      query!(
        "CREATE TABLE #{@schema}.#{table} " <>
          "(a int NOT NULL, b int NOT NULL, c int NOT NULL, PRIMARY KEY (a, b))"
      )

      query!(TriggerSQL.create_trigger("#{@schema}.#{table}"))

      query!(
        "ALTER TABLE #{@schema}.#{table} " <>
          "DROP CONSTRAINT #{table}_pkey, ADD PRIMARY KEY (a, b, c)"
      )
    end

    # `{table, chip text}` in the order the page renders the rows.
    defp page_rows(html) do
      html
      |> LazyHTML.from_fragment()
      |> LazyHTML.query(~s([data-testid="coverage-table"] tbody tr))
      |> Enum.map(fn row ->
        chips = LazyHTML.query(row, ~s(td[data-label="STATUS"] .tl-chip))

        {cell_text(row, "TABLE"), Enum.map_join(chips, " ", &LazyHTML.text/1)}
      end)
    end

    defp cell_text(row, label) do
      row
      |> LazyHTML.query(~s(td[data-label="#{label}"]))
      |> LazyHTML.text()
      |> String.trim()
    end

    defp page_badge(html) do
      html
      |> LazyHTML.from_fragment()
      |> LazyHTML.query(".tl-coverage-verdict__status")
      |> LazyHTML.text()
      |> String.trim()
    end

    defp row_html(view, class), do: view |> element("tr.#{class}") |> render()

    defp header_text(view) do
      view
      |> element(~s([data-testid="coverage-status"]))
      |> render()
      |> LazyHTML.from_fragment()
      |> LazyHTML.text()
      |> String.trim()
    end

    # Runs the task in process and returns `{exit reason or :ok, stdout}`.
    defp verify_coverage(expected_tables) do
      Application.put_env(:threadline, :verify_coverage, expected_tables: expected_tables)
      Mix.Task.reenable("threadline.verify_coverage")

      with_io(fn ->
        try do
          VerifyCoverage.run(["--schema=#{@schema}"])
          :ok
        catch
          :exit, reason -> reason
        end
      end)
    end

    # The TABLE/STATUS report rows as a map.
    defp mix_rows(output) do
      ~r/^(\S+)[ ]+(covered|needs_fix|uncovered|expected|missing)$/m
      |> Regex.scan(output, capture: :all_but_first)
      |> Map.new(fn [table, status] -> {table, status} end)
    end
  end
end
