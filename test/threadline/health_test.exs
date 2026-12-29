defmodule Threadline.HealthTest do
  use Threadline.DataCase

  alias Ecto.Adapters.SQL
  alias Threadline.Capture.TriggerSQL
  alias Threadline.Health.CoverageSchemas

  @repo Threadline.Test.Repo

  describe "trigger_coverage/1 — HLTH-01, HLTH-02" do
    test "returns a list of three-tuple variants for tables in public schema" do
      result = Threadline.Health.trigger_coverage(repo: @repo)
      assert is_list(result)

      for item <- result do
        assert match?({:covered, name} when is_binary(name), item) or
                 match?({:uncovered, name} when is_binary(name), item) or
                 match?({:expected_uncovered, name} when is_binary(name), item)
      end
    end

    test "audit tables are not included in the result" do
      result = Threadline.Health.trigger_coverage(repo: @repo)
      table_names = Enum.map(result, fn {_status, name} -> name end)

      refute "audit_transactions" in table_names
      refute "audit_changes" in table_names
      refute "audit_actions" in table_names
    end

    test "HLTH-02: tables without triggers are tagged :uncovered" do
      result = Threadline.Health.trigger_coverage(repo: @repo)
      uncovered = Enum.filter(result, &match?({:uncovered, _}, &1))
      assert is_list(uncovered)
    end

    test "HLTH-01: tables with Threadline triggers are tagged :covered" do
      result = Threadline.Health.trigger_coverage(repo: @repo)
      covered = Enum.filter(result, &match?({:covered, _}, &1))
      assert is_list(covered)
    end
  end

  describe "trigger_coverage/1 — Phase 66 :schema opt (D-33c)" do
    test "default :schema is \"public\" — explicit and absent return same result" do
      default_result = Threadline.Health.trigger_coverage(repo: @repo)
      explicit_result = Threadline.Health.trigger_coverage(repo: @repo, schema: "public")

      assert Enum.sort(default_result) == Enum.sort(explicit_result)
    end
  end

  describe "CoverageSchemas boundary helper" do
    test "validates existing lowercase schemas and rejects invalid input" do
      assert CoverageSchemas.validate(@repo, "public") == {:ok, "public"}

      assert CoverageSchemas.validate(@repo, "Public") ==
               {:error, "Schema Public was not found."}

      assert CoverageSchemas.validate(
               @repo,
               "nonexistent_schema_xyz_definitely_not_present"
             ) ==
               {:error, "Schema nonexistent_schema_xyz_definitely_not_present was not found."}
    end

    test "looks an existing schema up by its exact name, without case folding" do
      for schema <- ["HealthMixed", "health.dotted", ~s(health";quoted)] do
        quoted = quoted_schema(schema)
        SQL.query!(@repo, "DROP SCHEMA IF EXISTS #{quoted} CASCADE", [])
        SQL.query!(@repo, "CREATE SCHEMA #{quoted}", [])
        on_exit(fn -> SQL.query!(@repo, "DROP SCHEMA IF EXISTS #{quoted} CASCADE", []) end)

        assert CoverageSchemas.validate(@repo, schema) == {:ok, schema}
      end

      assert CoverageSchemas.validate(@repo, "healthmixed") ==
               {:error, "Schema healthmixed was not found."}

      assert CoverageSchemas.validate(@repo, "HealthMixed ") ==
               {:error, "Schema HealthMixed  was not found."}
    end

    test "does not open a system schema" do
      for schema <- ["pg_catalog", "pg_toast", "information_schema"] do
        assert CoverageSchemas.validate(@repo, schema) ==
                 {:error, "Schema #{schema} was not found."}
      end
    end

    test "rejects a value PostgreSQL cannot hold as a name before querying" do
      # NoRepo does not exist, so any query would raise.
      for value <- [String.duplicate("a", 64), "public" <> <<0>>, <<"public", 0xFF>>] do
        assert CoverageSchemas.validate(NoRepo, value) ==
                 {:error, "That schema was not found."}
      end
    end

    test "lists non-system schemas with ordinary tables" do
      schemas = CoverageSchemas.available(@repo)

      assert "public" in schemas
      refute "information_schema" in schemas
      refute Enum.any?(schemas, &String.starts_with?(&1, "pg_"))
    end

    test "omits a schema whose only tables are Threadline's own" do
      storage = Threadline.StorageSchema.get()
      assert storage != "public"

      refute storage in CoverageSchemas.available(@repo)
      assert CoverageSchemas.validate(@repo, storage) == {:ok, storage}
    end
  end

  defp quoted_schema(schema), do: ~s(") <> String.replace(schema, ~s("), ~s("")) <> ~s(")

  describe "trigger_coverage/1 — Phase 66 three-bucket policy (D-32, D-32a, D-32b, D-32c)" do
    setup do
      original_health = Application.get_env(:threadline, :health)

      on_exit(fn ->
        if is_nil(original_health) do
          Application.delete_env(:threadline, :health)
        else
          Application.put_env(:threadline, :health, original_health)
        end
      end)

      :ok
    end

    test "schema_migrations is in the :expected_uncovered bucket by default (D-32a baseline)" do
      Application.delete_env(:threadline, :health)

      result = Threadline.Health.trigger_coverage(repo: @repo)

      assert {:expected_uncovered, "schema_migrations"} in result
    end

    test "configured :expected_uncovered_tables flow into the third bucket (D-32b)" do
      Application.put_env(:threadline, :health,
        expected_uncovered_tables: ["threadline_verify_cov_uncovered"]
      )

      result = Threadline.Health.trigger_coverage(repo: @repo)

      assert {:expected_uncovered, "threadline_verify_cov_uncovered"} in result
    end

    test ":audit_anyway removes a baseline entry from the :expected_uncovered bucket (D-32c)" do
      Application.put_env(:threadline, :health, audit_anyway: ["schema_migrations"])

      result = Threadline.Health.trigger_coverage(repo: @repo)

      refute {:expected_uncovered, "schema_migrations"} in result
      # schema_migrations is now treated like any other uncovered table
      assert {:uncovered, "schema_migrations"} in result
    end
  end

  describe "HLTH-05: [:threadline, :health, :checked] telemetry — Phase 66 additive shape" do
    test "trigger_coverage/1 emits :health, :checked event with expected_uncovered measurement" do
      :telemetry.attach(
        "test-health-checked-3-keys",
        [:threadline, :health, :checked],
        fn _name, measurements, _meta, pid ->
          send(pid, {:telemetry, measurements})
        end,
        self()
      )

      on_exit(fn -> :telemetry.detach("test-health-checked-3-keys") end)

      Threadline.Health.trigger_coverage(repo: @repo)

      assert_receive {:telemetry,
                      %{
                        covered: covered,
                        uncovered: uncovered,
                        expected_uncovered: expected_uncovered
                      }}

      assert is_integer(covered)
      assert is_integer(uncovered)
      assert is_integer(expected_uncovered)
    end
  end

  describe "trigger_coverage/1 — backward-compat callsite (Continuity line 71 pattern)" do
    test "membership check {:covered, name} in coverage continues to work for covered tables" do
      coverage = Threadline.Health.trigger_coverage(repo: @repo)
      # threadline_ci_coverage_canary has a trigger installed by the test migration
      assert {:covered, "threadline_ci_coverage_canary"} in coverage
    end
  end

  describe "trigger_coverage/1 — schema isolation regression (Pitfall 1)" do
    @describetag :schema_isolation

    setup do
      SQL.query!(@repo, "DROP SCHEMA IF EXISTS tenant_iso CASCADE", [])
      SQL.query!(@repo, "CREATE SCHEMA tenant_iso", [])

      SQL.query!(@repo, "DROP TABLE IF EXISTS public.iso_test_table", [])

      SQL.query!(
        @repo,
        "CREATE TABLE public.iso_test_table (id bigserial PRIMARY KEY)",
        []
      )

      SQL.query!(
        @repo,
        "CREATE TABLE tenant_iso.iso_test_table (id bigserial PRIMARY KEY)",
        []
      )

      # Trigger only on public.iso_test_table — proves cross-schema isolation
      SQL.query!(
        @repo,
        TriggerSQL.create_trigger("iso_test_table"),
        []
      )

      on_exit(fn ->
        # Trigger drop must succeed even if table is gone; ignore failures.
        try do
          SQL.query!(
            @repo,
            TriggerSQL.drop_trigger("iso_test_table"),
            []
          )
        rescue
          _ -> :ok
        end

        SQL.query!(@repo, "DROP TABLE IF EXISTS public.iso_test_table", [])
        SQL.query!(@repo, "DROP SCHEMA IF EXISTS tenant_iso CASCADE", [])
      end)

      :ok
    end

    test "trigger on public.iso_test_table only — public sees :covered, tenant_iso sees :uncovered" do
      public_result = Threadline.Health.trigger_coverage(repo: @repo, schema: "public")
      tenant_result = Threadline.Health.trigger_coverage(repo: @repo, schema: "tenant_iso")

      assert {:covered, "iso_test_table"} in public_result,
             "expected public.iso_test_table to be :covered (trigger present in public schema)"

      assert {:uncovered, "iso_test_table"} in tenant_result,
             "expected tenant_iso.iso_test_table to be :uncovered — pg_namespace join must filter the trigger out (Pitfall 1)"
    end
  end

  describe "classify/4 — extracted per-table classifier (HLTH-02)" do
    test "storage tables are rejected regardless of covered/expected status" do
      result =
        Threadline.Health.classify(
          Threadline.StorageSchema.get(),
          ["audit_transactions", "audit_changes", "audit_actions", "users"],
          ["audit_transactions", "users"],
          ["audit_changes"]
        )

      assert result == [{:covered, "users"}]
    end

    test "the same names in another schema are host tables" do
      result = Threadline.Health.classify("host_app", ["audit_actions"], [], [])
      assert result == [{:uncovered, "audit_actions"}]
    end

    test "covered beats expected_uncovered when a table is in both sets" do
      result = Threadline.Health.classify("public", ["users"], ["users"], ["users"])
      assert result == [{:covered, "users"}]
    end

    test "expected_uncovered beats uncovered when a table is only in the expected set" do
      result =
        Threadline.Health.classify("public", ["schema_migrations"], [], ["schema_migrations"])

      assert result == [{:expected_uncovered, "schema_migrations"}]
    end

    test "a table in neither set is uncovered" do
      result = Threadline.Health.classify("public", ["orphan"], [], [])
      assert result == [{:uncovered, "orphan"}]
    end
  end

  describe "trigger_coverage/1 result for public is unchanged after the classify/4 extraction" do
    test "matches the pre-extraction three-bucket result" do
      result = Threadline.Health.trigger_coverage(repo: @repo, schema: "public")

      for item <- result do
        assert match?({:covered, name} when is_binary(name), item) or
                 match?({:uncovered, name} when is_binary(name), item) or
                 match?({:expected_uncovered, name} when is_binary(name), item)
      end

      refute Enum.any?(result, fn {_status, name} ->
               name in ~w(audit_transactions audit_changes audit_actions)
             end)

      assert {:covered, "threadline_ci_coverage_canary"} in result
      assert {:expected_uncovered, "schema_migrations"} in result
    end
  end

  describe "trigger_coverage/1 - disabled and replica-only triggers" do
    setup do
      SQL.query!(@repo, "DROP SCHEMA IF EXISTS hlth_cov_state CASCADE", [])
      SQL.query!(@repo, "CREATE SCHEMA hlth_cov_state", [])
      SQL.query!(@repo, "CREATE TABLE hlth_cov_state.t (id bigserial PRIMARY KEY)", [])
      SQL.query!(@repo, TriggerSQL.create_trigger("hlth_cov_state.t"), [])

      on_exit(fn -> SQL.query!(@repo, "DROP SCHEMA IF EXISTS hlth_cov_state CASCADE", []) end)

      :ok
    end

    test "a disabled ('D') trigger is not counted as covered" do
      SQL.query!(
        @repo,
        "ALTER TABLE hlth_cov_state.t DISABLE TRIGGER threadline_audit_hlth_cov_state_t",
        []
      )

      assert {:uncovered, "t"} in Threadline.Health.trigger_coverage(
               repo: @repo,
               schema: "hlth_cov_state"
             )
    end

    test "a replica-only ('R') trigger is not counted as covered" do
      SQL.query!(
        @repo,
        "ALTER TABLE hlth_cov_state.t ENABLE REPLICA TRIGGER threadline_audit_hlth_cov_state_t",
        []
      )

      assert {:uncovered, "t"} in Threadline.Health.trigger_coverage(
               repo: @repo,
               schema: "hlth_cov_state"
             )
    end

    test "an always ('A') trigger is covered" do
      SQL.query!(
        @repo,
        "ALTER TABLE hlth_cov_state.t ENABLE ALWAYS TRIGGER threadline_audit_hlth_cov_state_t",
        []
      )

      assert {:covered, "t"} in Threadline.Health.trigger_coverage(
               repo: @repo,
               schema: "hlth_cov_state"
             )
    end

    test "a plain enabled ('O') trigger is covered" do
      assert {:covered, "t"} in Threadline.Health.trigger_coverage(
               repo: @repo,
               schema: "hlth_cov_state"
             )
    end
  end
end
