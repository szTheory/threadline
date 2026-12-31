defmodule Threadline.OperatorSurface.PolicyShowMixTest do
  use Threadline.DataCase

  import ExUnit.CaptureIO

  alias Mix.Tasks.Threadline.Policy.Show
  alias Threadline.Capture.TriggerSQL

  @drift_table "threadline_policy_show_bravo"
  @introspect_table "threadline_policy_show_charlie"
  @match_table "threadline_policy_show_delta"
  @all_tables [@drift_table, @introspect_table, @match_table]

  setup_all do
    # Several tests here set `storage_schema` to "audit" and then install trigger SQL that
    # references it. This file uses DataCase, not StorageSchemaCase, so nothing here
    # creates that schema — it only existed when a StorageSchemaCase test happened to run
    # first against the same database. That made the file order-dependent, and the
    # dependency is invisible locally: the suite uses no SQL sandbox, so once any run
    # creates `audit` it persists in the developer's database forever. Only a fresh CI
    # database with an unlucky seed exposes it, which is exactly how it surfaced —
    # `Run test suite (min)` failing with 102 cascading
    # `ERROR 3F000 (invalid_schema_name) schema "audit" does not exist`.
    Threadline.StorageSchemaCase.prepare_storage_schema!("audit", Repo)

    Enum.each(@all_tables, fn table ->
      Repo.query!("DROP TABLE IF EXISTS #{table}")

      Repo.query!("""
      CREATE TABLE #{table} (
        id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
        email text NOT NULL,
        password_hash text NOT NULL,
        display_name text NOT NULL DEFAULT ''
      )
      """)
    end)

    on_exit(fn ->
      Enum.each(@all_tables, fn table ->
        Repo.query!(TriggerSQL.drop_trigger(table))
        Repo.query!(TriggerSQL.drop_function_for_table(table))
        Repo.query!("DROP TABLE IF EXISTS #{table}")
      end)
    end)

    :ok
  end

  setup do
    original = Application.get_env(:threadline, :trigger_capture)

    Application.put_env(:threadline, :trigger_capture,
      tables: %{
        @drift_table => [
          mask: ["email"],
          mask_placeholder: "[REDACTED]",
          store_changed_from: true
        ],
        @introspect_table => [],
        @match_table => [exclude: ["password_hash"], mask: ["email"]]
      }
    )

    Enum.each(@all_tables, fn table ->
      Repo.query!(TriggerSQL.drop_trigger(table))
      Repo.query!(TriggerSQL.drop_function_for_table(table))
    end)

    Repo.query!(
      TriggerSQL.install_function_for_table(@drift_table,
        mask: ["email"],
        mask_placeholder: "[DIFFERENT]",
        store_changed_from: true
      )
    )

    Repo.query!(TriggerSQL.create_trigger(@drift_table, :per_table))

    Repo.query!("""
    CREATE OR REPLACE FUNCTION threadline.threadline_capture_changes_#{@introspect_table}()
    RETURNS TRIGGER
    LANGUAGE plpgsql
    AS $threadline_trigger$
    BEGIN
      RETURN NEW;
    END;
    $threadline_trigger$
    """)

    Repo.query!(TriggerSQL.create_trigger(@introspect_table, :per_table))

    Repo.query!(
      TriggerSQL.install_function_for_table(@match_table,
        exclude: ["password_hash"],
        mask: ["email"],
        store_changed_from: true
      )
    )

    Repo.query!(TriggerSQL.create_trigger(@match_table, :per_table))

    Mix.Task.reenable("threadline.policy.show")

    on_exit(fn ->
      Enum.each(@all_tables, fn table ->
        Repo.query!(TriggerSQL.drop_trigger(table))
        Repo.query!(TriggerSQL.drop_function_for_table(table))
      end)

      if is_nil(original) do
        Application.delete_env(:threadline, :trigger_capture)
      else
        Application.put_env(:threadline, :trigger_capture, original)
      end
    end)

    :ok
  end

  describe "mix threadline.policy.show" do
    test "prints the locked columns, statuses, rerun hint, and canonical row order" do
      output =
        capture_io(fn ->
          Show.run([])
        end)

      assert output =~
               ~r/^Policy drift: \d+ drift detected, \d+ could not introspect, \d+ config matches deployed$/m

      assert output =~ ~r/^TABLE\s{2,}STATUS\s{2,}CONFIG\s{2,}DEPLOYED\s{2,}HINT\s*$/m
      assert output =~ "Drift detected"
      assert output =~ "Could not introspect"
      assert output =~ "Config matches deployed"
      assert output =~ "Rerun `mix threadline.gen.triggers` and apply the migration."
      assert output =~ "do not assume capture is aligned."

      bravo_index = byte_index(output, @drift_table)
      charlie_index = byte_index(output, @introspect_table)
      delta_index = byte_index(output, @match_table)

      assert bravo_index < charlie_index
      assert charlie_index < delta_index
    end

    test "advises no rerun where it would stop recording before-values" do
      Application.put_env(:threadline, :trigger_capture,
        tables: %{@drift_table => [mask: ["email"], mask_placeholder: "[REDACTED]"]}
      )

      output = capture_io(fn -> Show.run([]) end)

      [_, details] = String.split(output, "DETAILS #{@drift_table}\n", parts: 2)
      [details | _] = String.split(details, "DETAILS ", parts: 2)

      assert details =~
               "Hint: Configured redaction does not match deployed trigger SQL. " <>
                 "Fix: First set store_changed_from: true for public.#{@drift_table}"

      refute details =~ "Rerun"
    end

    test "returns success even when drift exists and never prints sample values" do
      output =
        capture_io(fn ->
          assert :ok = Show.run([])
        end)

      refute output =~ "alice@example.com"
    end

    test "--json emits the stable top-level contract and exact status enums" do
      output =
        capture_io(fn ->
          Show.run(["--json"])
        end)

      parsed = Jason.decode!(output)

      assert parsed |> Map.keys() |> Enum.sort() ==
               [
                 "config_matches_deployed",
                 "could_not_introspect",
                 "drift_detected",
                 "schema",
                 "tables",
                 "total_tables"
               ]

      assert parsed["schema"] == "public"
      assert is_integer(parsed["total_tables"])
      assert parsed["total_tables"] >= 3
      assert is_integer(parsed["drift_detected"])
      assert is_integer(parsed["could_not_introspect"])
      assert is_integer(parsed["config_matches_deployed"])

      rows_by_table = Map.new(parsed["tables"], &{&1["table"], &1})

      assert Enum.map(parsed["tables"], & &1["table"])
             |> Enum.filter(&(&1 in @all_tables)) == [
               @drift_table,
               @introspect_table,
               @match_table
             ]

      assert rows_by_table[@drift_table]["status"] == "drift_detected"
      assert rows_by_table[@introspect_table]["status"] == "could_not_introspect"
      assert rows_by_table[@match_table]["status"] == "config_matches_deployed"

      for row <- parsed["tables"] do
        assert row |> Map.keys() |> Enum.sort() ==
                 ["configured", "deployed", "diff", "hint", "status", "table", "warning"]

        assert row["configured"] |> Map.keys() |> Enum.sort() ==
                 ["exclude", "mask", "mask_placeholder"]

        assert row["diff"] |> Map.keys() |> Enum.sort() == [
                 "exclude_only_in_config",
                 "exclude_only_in_deployed",
                 "mask_only_in_config",
                 "mask_only_in_deployed",
                 "placeholder_mismatch"
               ]
      end

      refute output =~ "alice@example.com"
      refute output =~ "hunter2"
    end

    test "--schema=support renders selected host schema JSON without changing storage schema" do
      prepare_support_tickets!()

      original_storage_schema = Application.get_env(:threadline, :storage_schema)
      original_trigger_capture = Application.get_env(:threadline, :trigger_capture)

      Application.put_env(:threadline, :storage_schema, "audit")

      Application.put_env(:threadline, :trigger_capture,
        tables: %{
          @match_table => [mask: ["email"]],
          "support.tickets" => [
            exclude: ["password_hash"],
            mask: ["email"],
            mask_placeholder: "[REDACTED]"
          ]
        }
      )

      Repo.query!(
        TriggerSQL.install_function_for_table("support.tickets",
          exclude: ["password_hash"],
          mask: ["email"],
          mask_placeholder: "[REDACTED]",
          store_changed_from: true
        )
      )

      Repo.query!(TriggerSQL.create_trigger("support.tickets", :per_table))
      Mix.Task.reenable("threadline.policy.show")

      on_exit(fn ->
        Repo.query!(TriggerSQL.drop_trigger("support.tickets"))
        Repo.query!(TriggerSQL.drop_function_for_table("support.tickets"))
        Repo.query!("DROP SCHEMA IF EXISTS support CASCADE")
        restore_env(:storage_schema, original_storage_schema)
        restore_env(:trigger_capture, original_trigger_capture)
      end)

      output =
        capture_io(fn ->
          Show.run(["--schema=support", "--json"])
        end)

      parsed = Jason.decode!(output)
      rows_by_table = Map.new(parsed["tables"], &{&1["table"], &1})

      assert parsed["schema"] == "support"
      assert Application.get_env(:threadline, :storage_schema) == "audit"
      assert rows_by_table["support.tickets"]["status"] == "config_matches_deployed"
      refute Map.has_key?(rows_by_table, @match_table)
    end

    test "--schema validates host schema before catalog inspection" do
      Mix.Task.reenable("threadline.policy.show")

      assert_raise Mix.Error,
                   ~r/threadline\.policy\.show: schema "bad-schema" is not a valid PostgreSQL identifier/,
                   fn ->
                     Show.run(["--schema=bad-schema"])
                   end
    end

    test "--schema accepts a mixed-case schema and reports an unknown one as not found" do
      Repo.query!(~s(DROP SCHEMA IF EXISTS "ShowMixed" CASCADE))
      Repo.query!(~s(CREATE SCHEMA "ShowMixed"))
      on_exit(fn -> Repo.query!(~s(DROP SCHEMA IF EXISTS "ShowMixed" CASCADE)) end)

      Mix.Task.reenable("threadline.policy.show")
      output = capture_io(fn -> Show.run(["--schema=ShowMixed", "--json"]) end)
      assert Jason.decode!(output)["schema"] == "ShowMixed"

      Mix.Task.reenable("threadline.policy.show")

      assert_raise Mix.Error,
                   ~r/threadline\.policy\.show: schema "Public" not found\./,
                   fn -> Show.run(["--schema=Public"]) end
    end
  end

  defp byte_index(haystack, needle) do
    case :binary.match(haystack, needle) do
      {index, _length} -> index
      :nomatch -> flunk("expected #{inspect(needle)} in output")
    end
  end

  defp prepare_support_tickets! do
    Repo.query!("DROP SCHEMA IF EXISTS support CASCADE")
    Repo.query!("CREATE SCHEMA support")

    Repo.query!("""
    CREATE TABLE support.tickets (
      id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
      email text NOT NULL,
      password_hash text NOT NULL,
      subject text NOT NULL DEFAULT ''
    )
    """)
  end

  defp restore_env(key, nil), do: Application.delete_env(:threadline, key)
  defp restore_env(key, value), do: Application.put_env(:threadline, key, value)
end
