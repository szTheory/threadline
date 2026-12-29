defmodule Threadline.Health.VerdictTest do
  @moduledoc """
  Real-PostgreSQL rules behind the shared coverage result: which tables are
  reported at all, and when a table needs a fix.
  """

  use Threadline.DataCase

  import Threadline.TelemetryHelpers, only: [attach_telemetry!: 1]

  alias Ecto.Adapters.SQL
  alias Threadline.Capture.TriggerSQL
  alias Threadline.Health
  alias Threadline.Health.Verdict
  alias Threadline.StorageSchema
  alias Threadline.Test.LegacyTriggerSQL

  @repo Threadline.Test.Repo
  @schema "verdict_rules"
  @other_schema "verdict_rules_other"
  @dotted_schema "verdict.rules"
  @odd_storage "verdict_rules_storage"
  @global_function ~s|"threadline"."threadline_capture_changes"|
  @owned ~w(
    audit_transactions
    audit_changes
    audit_actions
    threadline_export_jobs
    threadline_retention_runs
    threadline_saved_views
    threadline_evidence_records
  )
  # The test suite rejects leftover public.audit_* tables, so only these
  # stand-ins are ever created in public.
  @public_stand_ins ~w(
    threadline_export_jobs
    threadline_retention_runs
    threadline_saved_views
    threadline_evidence_records
  )

  setup do
    originals =
      for key <- [:storage_schema, :health, :trigger_capture] do
        {key, Application.fetch_env(:threadline, key)}
      end

    drop_schemas!()
    query!("CREATE SCHEMA #{@schema}")

    on_exit(fn ->
      Enum.each(originals, fn
        {key, {:ok, value}} -> Application.put_env(:threadline, key, value)
        {key, :error} -> Application.delete_env(:threadline, key)
      end)

      drop_schemas!()
    end)

    :ok
  end

  describe "Threadline's own tables" do
    test "a dedicated storage schema lists none of them" do
      storage = StorageSchema.get()
      assert storage == "threadline"

      %{rows: rows} = query!("SELECT tablename FROM pg_tables WHERE schemaname = '#{storage}'")
      assert @owned -- List.flatten(rows) == []

      assert [repo: @repo, schema: storage] |> Health.trigger_coverage() |> owned_names() == []

      by_schema = Health.coverage_by_schema(repo: @repo)
      assert by_schema |> Map.get(storage, []) |> owned_names() == []
    end

    test "public storage lists none of them in public" do
      on_exit(fn ->
        for table <- @public_stand_ins, do: query!("DROP TABLE IF EXISTS public.#{table}")
      end)

      for table <- @public_stand_ins, do: query!("CREATE TABLE public.#{table} (id bigint)")
      Application.put_env(:threadline, :storage_schema, "public")

      assert [repo: @repo] |> Health.trigger_coverage() |> owned_names() == []
      assert Health.coverage_by_schema(repo: @repo)["public"] |> owned_names() == []
    end

    test "a host table with the same name in another schema is listed and blocks Ready" do
      query!("CREATE TABLE #{@schema}.audit_actions (id bigserial PRIMARY KEY)")

      assert Health.trigger_coverage(repo: @repo, schema: @schema) ==
               [{:uncovered, "audit_actions"}]

      assert Health.coverage_by_schema(repo: @repo)[@schema] == [{:uncovered, "audit_actions"}]

      assert {:ok, verdict} = Verdict.fetch(@repo, @schema)
      assert Verdict.tables(verdict, :not_covered) == ["audit_actions"]
      assert verdict.status == :not_ready
    end
  end

  describe "names PostgreSQL allows and Threadline's generator does not" do
    test "a shared function in a schema with a dot marks its own two tables" do
      schema = ~s|"#{@dotted_schema}"|
      query!("CREATE SCHEMA #{schema}")
      shared_function!(schema)

      for table <- ~w(one two) do
        query!("CREATE TABLE #{schema}.#{table} (id bigserial PRIMARY KEY)")

        trigger!(
          "threadline_audit_dotted_#{table}",
          "#{schema}.#{table}",
          "#{schema}.threadline_capture_changes_shared",
          "'id'"
        )
      end

      findings = Health.trigger_findings(repo: @repo, schema: @dotted_schema)

      assert Enum.map(findings, &{&1.code, &1.schema, &1.table}) == [
               {:shared_capture_function, @dotted_schema, "one"},
               {:shared_capture_function, @dotted_schema, "two"}
             ]

      assert {:ok, verdict} = Verdict.fetch(@repo, @dotted_schema)
      assert Verdict.tables(verdict, :needs_fix) == ["one", "two"]
    end

    test "triggered tables with non-identifier names in the storage schema are inspected" do
      query!("CREATE SCHEMA #{@odd_storage}")
      shared_function!(@odd_storage)

      for {table, trigger} <- [{"odd-name", "odd_hyphen"}, {"odd name", "odd_space"}] do
        query!(~s|CREATE TABLE #{@odd_storage}."#{table}" (id bigserial PRIMARY KEY)|)

        trigger!(
          "threadline_audit_#{trigger}",
          ~s|#{@odd_storage}."#{table}"|,
          "#{@odd_storage}.threadline_capture_changes_shared",
          ""
        )
      end

      Application.put_env(:threadline, :storage_schema, @odd_storage)

      findings = Health.trigger_findings(repo: @repo, schema: @odd_storage)

      assert for(%{code: :shared_capture_function, table: table} <- findings, do: table) ==
               ["odd name", "odd-name"]

      assert Health.legacy_key_findings(repo: @repo, schema: @odd_storage) == []

      assert {:ok, verdict} = Verdict.fetch(@repo, @odd_storage)
      assert Verdict.tables(verdict, :needs_fix) == ["odd name", "odd-name"]
    end
  end

  describe "partitions of a faulty parent" do
    setup do
      query!("CREATE SCHEMA #{@other_schema}")

      query!(
        "CREATE TABLE #{@schema}.events (id bigint NOT NULL, region text NOT NULL, " <>
          "PRIMARY KEY (id, region)) PARTITION BY LIST (region)"
      )

      query!(
        "CREATE TABLE #{@schema}.events_eu PARTITION OF #{@schema}.events FOR VALUES IN ('eu')"
      )

      query!(
        "CREATE TABLE #{@other_schema}.events_us PARTITION OF #{@schema}.events " <>
          "FOR VALUES IN ('us')"
      )

      query!(TriggerSQL.create_trigger("#{@schema}.events"))
      :ok
    end

    test "a healthy parent leaves every partition covered" do
      assert {:ok, verdict} = Verdict.fetch(@repo, @schema)
      assert Verdict.tables(verdict, :covered) == ["events", "events_eu"]
      assert verdict.status == :ready

      assert {:ok, other} = Verdict.fetch(@repo, @other_schema)
      assert Verdict.tables(other, :covered) == ["events_us"]
    end

    test "a disabled parent trigger marks every partition, in any schema" do
      query!(
        "ALTER TABLE #{@schema}.events DISABLE TRIGGER threadline_audit_verdict_rules_events"
      )

      assert_partitions_inherit(:capture_trigger_disabled)
    end

    test "a drifted parent key marks every partition, in any schema" do
      query!("ALTER TABLE #{@schema}.events ADD COLUMN seq int NOT NULL DEFAULT 0")

      query!(
        "ALTER TABLE #{@schema}.events DROP CONSTRAINT events_pkey, " <>
          "ADD PRIMARY KEY (id, region, seq)"
      )

      assert_partitions_inherit(:pk_drift)
    end

    test "findings_checked fires once, counting only the inspected schema's findings" do
      query!(
        "ALTER TABLE #{@schema}.events DISABLE TRIGGER threadline_audit_verdict_rules_events"
      )

      ref = attach_telemetry!([[:threadline, :health, :findings_checked]])

      assert {:ok, _verdict} = Verdict.fetch(@repo, @other_schema)

      assert_receive {[:threadline, :health, :findings_checked], ^ref, %{errors: 0, warnings: 0},
                      _metadata}

      refute_receive {[:threadline, :health, :findings_checked], ^ref, _, _}, 0
    end
  end

  describe "a partition whose own copy of the capture trigger is switched off" do
    @partition_trigger "threadline_audit_verdict_rules_events"

    setup do
      query!("CREATE SCHEMA #{@other_schema}")

      query!(
        "CREATE TABLE #{@schema}.events (id bigint NOT NULL, region text NOT NULL, " <>
          "PRIMARY KEY (id, region)) PARTITION BY LIST (region)"
      )

      query!(
        "CREATE TABLE #{@schema}.events_eu PARTITION OF #{@schema}.events FOR VALUES IN ('eu')"
      )

      query!(
        "CREATE TABLE #{@other_schema}.events_us PARTITION OF #{@schema}.events " <>
          "FOR VALUES IN ('us') PARTITION BY LIST (id)"
      )

      query!(
        "CREATE TABLE #{@schema}.events_us_one PARTITION OF #{@other_schema}.events_us " <>
          "FOR VALUES IN (1)"
      )

      query!(TriggerSQL.create_trigger("#{@schema}.events"))
      :ok
    end

    test "disabled: the partition and every table above it need a fix" do
      query!("ALTER TABLE #{@schema}.events_us_one DISABLE TRIGGER #{@partition_trigger}")

      assert_partition_fault({@schema, "events_us_one"}, "D")
    end

    test "replica only: the partition and every table above it need a fix" do
      query!("ALTER TABLE #{@schema}.events_us_one ENABLE REPLICA TRIGGER #{@partition_trigger}")

      assert_partition_fault({@schema, "events_us_one"}, "R")
    end

    test "a fault on a middle partition is reported once and reaches both directions" do
      query!("ALTER TABLE #{@other_schema}.events_us DISABLE TRIGGER #{@partition_trigger}")

      assert [%{schema: @other_schema, table: "events_us"}] =
               Health.trigger_findings(repo: @repo, schema: [@schema, @other_schema])

      assert {:ok, verdict} = Verdict.fetch(@repo, @schema)
      assert Verdict.tables(verdict, :needs_fix) == ["events", "events_us_one"]
      assert Verdict.tables(verdict, :covered) == ["events_eu"]

      assert %{inherited_from: {@other_schema, "events_us"}} = entry(verdict, "events_us_one")
    end

    test "a partition attached without a fault leaves the whole tree ready" do
      assert Health.trigger_findings(repo: @repo, schema: [@schema, @other_schema]) == []

      assert {:ok, verdict} = Verdict.fetch(@repo, @schema)
      assert Verdict.tables(verdict, :covered) == ["events", "events_eu", "events_us_one"]
      assert verdict.status == :ready
    end

    defp assert_partition_fault({schema, table}, enabled_state) do
      assert [
               %{
                 code: :capture_trigger_disabled,
                 severity: :error,
                 schema: ^schema,
                 table: ^table,
                 message: message,
                 details: %{trigger: @partition_trigger, enabled_state: ^enabled_state}
               }
             ] = Health.trigger_findings(repo: @repo, schema: [@schema, @other_schema])

      assert message =~ ~s|ALTER TABLE "#{schema}"."#{table}"|

      assert {:ok, verdict} = Verdict.fetch(@repo, @schema)
      assert Verdict.tables(verdict, :needs_fix) == ["events", "events_us_one"]
      assert Verdict.tables(verdict, :covered) == ["events_eu"]
      assert verdict.status == :not_ready
      assert %{inherited_from: nil} = entry(verdict, "events")

      assert {:ok, other} = Verdict.fetch(@repo, @other_schema)
      assert Verdict.tables(other, :needs_fix) == ["events_us"]
      assert [%{table: ^table}] = entry(other, "events_us").findings
      # The struct's own finding list stays limited to the inspected schema.
      assert other.findings == []
    end
  end

  describe "states and status" do
    test "an expected gap with a disabled trigger needs a fix" do
      table!("gap_t")
      query!(TriggerSQL.create_trigger("#{@schema}.gap_t"))
      query!("ALTER TABLE #{@schema}.gap_t DISABLE TRIGGER threadline_audit_verdict_rules_gap_t")
      Application.put_env(:threadline, :health, expected_uncovered_tables: ["gap_t"])

      assert {:ok, verdict} = Verdict.fetch(@repo, @schema)
      assert Verdict.tables(verdict, :needs_fix) == ["gap_t"]
      assert verdict.status == :not_ready
    end

    test "an expected gap on its own does not block Ready" do
      table!("gap_t")
      Application.put_env(:threadline, :health, expected_uncovered_tables: ["gap_t"])

      assert {:ok, verdict} = Verdict.fetch(@repo, @schema)
      assert Verdict.tables(verdict, :expected_gap) == ["gap_t"]
      assert verdict.status == :ready
    end

    test "a warning alone leaves a table covered" do
      table!("legacy_t")

      query!(
        LegacyTriggerSQL.v0_10_2_create_trigger(@schema, "legacy_t", "#{@global_function}()")
      )

      assert {:ok, verdict} = Verdict.fetch(@repo, @schema)
      assert [%{state: :covered, findings: [%{severity: :warning}]}] = verdict.tables
      assert verdict.status == :ready
    end

    test "a schema with no tables is empty, never ready" do
      assert {:ok, verdict} = Verdict.fetch(@repo, @schema)
      assert verdict.tables == []
      assert verdict.status == :empty
    end

    test "a failed inspection is an error, not a status" do
      Application.put_env(:threadline, :trigger_capture, tables: %{"x" => [primary_key: "id"]})

      assert {:error, %ArgumentError{}} = Verdict.fetch(@repo, @schema)
    end
  end

  defp assert_partitions_inherit(code) do
    parent = {@schema, "events"}

    assert {:ok, verdict} = Verdict.fetch(@repo, @schema)
    assert Verdict.tables(verdict, :needs_fix) == ["events", "events_eu"]
    assert verdict.status == :not_ready

    assert %{inherited_from: nil} = entry(verdict, "events")

    assert %{inherited_from: ^parent, findings: [%{code: ^code}]} = entry(verdict, "events_eu")

    assert {:ok, other} = Verdict.fetch(@repo, @other_schema)
    assert Verdict.tables(other, :needs_fix) == ["events_us"]
    assert other.status == :not_ready
    assert %{inherited_from: ^parent, findings: [%{code: ^code}]} = entry(other, "events_us")
    # The struct's own finding list stays limited to the inspected schema.
    assert other.findings == []
  end

  defp entry(verdict, table), do: Enum.find(verdict.tables, &(&1.table == table))

  defp owned_names(coverage) do
    for {_status, table} <- List.wrap(coverage), table in @owned, do: table
  end

  defp table!(table), do: query!("CREATE TABLE #{@schema}.#{table} (id bigserial PRIMARY KEY)")

  defp shared_function!(schema) do
    query!(
      "CREATE FUNCTION #{schema}.threadline_capture_changes_shared() RETURNS trigger " <>
        "LANGUAGE plpgsql AS $$ BEGIN RETURN NULL; END $$"
    )
  end

  defp trigger!(name, table, function, args) do
    query!(
      "CREATE TRIGGER #{name} AFTER INSERT OR UPDATE OR DELETE ON #{table} " <>
        "FOR EACH ROW EXECUTE FUNCTION #{function}(#{args})"
    )
  end

  defp drop_schemas! do
    for schema <- [@schema, @other_schema, ~s|"#{@dotted_schema}"|, @odd_storage] do
      query!("DROP SCHEMA IF EXISTS #{schema} CASCADE")
    end
  end

  defp query!(sql), do: SQL.query!(@repo, sql, [])
end
