if Code.ensure_loaded?(Phoenix.LiveView) do
  defmodule Threadline.OperatorSurface.CoverageFixLoopTest.Auth do
    def authorize(_), do: true
  end

  defmodule Threadline.OperatorSurface.CoverageFixLoopTest.Router do
    use Threadline.OperatorSurfaceTest.Router

    alias Threadline.OperatorSurface.CoverageFixLoopTest.Auth

    scope "/" do
      pipe_through(:browser)

      Threadline.OperatorSurface.Router.threadline_operator_surface("/audit",
        adopter_acknowledges_unauthenticated: true,
        coverage_authorize_fn: &Auth.authorize/1
      )
    end
  end

  defmodule Threadline.OperatorSurface.CoverageFixLoopTest.Endpoint do
    use Threadline.OperatorSurfaceTest.Endpoint,
      router: Threadline.OperatorSurface.CoverageFixLoopTest.Router
  end

  defmodule Threadline.OperatorSurface.CoverageFixLoopTest do
    @moduledoc """
    An operator reads why a table needs a fix, copies what its row offers, runs
    that text unchanged, selects Check again and reaches a Covered table in a
    Ready schema.
    """

    # async: false: creates schemas, changes application env, and runs a Mix
    # task and the migrations it writes.
    use ExUnit.Case, async: false

    use Threadline.OperatorSurfaceCase,
      endpoint: Threadline.OperatorSurface.CoverageFixLoopTest.Endpoint

    alias Ecto.Adapters.SQL
    alias Threadline.Capture.{Naming, TriggerSQL}
    alias Threadline.StorageSchema
    alias Threadline.Test.LegacyTriggerSQL
    alias Threadline.Test.MigrationHarness, as: Harness

    @repo Threadline.Test.Repo
    @schema "coverage_fix_loop"
    @global_function ~s|"threadline"."threadline_capture_changes"|
    @generate "mix threadline.gen.triggers "
    @at_the_start "Add this at the start of def up in that migration, apply it, " <>
                    "then select Check again. " <>
                    "Reads and writes to this table wait while it runs."
    @apply_migration "Apply the migration, then select Check again."
    @add_the_code "Add the code from step 2 to the migration this writes."
    @at_the_end "Add this at the end of def up in that migration, apply it, " <>
                  "then select Check again. " <>
                  "Rolling it back does not restore removed triggers."
    @repeat_flags "Add --except-columns to the command if you used it before, " <>
                    "so the same columns stay out of before-values."
    @add_to_migration "Add this to a migration so every environment gets it, " <>
                        "apply it, then select Check again."

    setup_all do
      start_endpoint!(@endpoint)
      :ok
    end

    setup do
      previous_shell = Mix.shell()
      Mix.shell(Mix.Shell.Process)

      originals =
        for key <- [:trigger_capture, :health], do: {key, Application.fetch_env(:threadline, key)}

      tmp =
        Path.join(System.tmp_dir!(), "threadline-fix-loop-#{System.unique_integer([:positive])}")

      File.mkdir_p!(tmp)
      query!("DROP SCHEMA IF EXISTS #{@schema} CASCADE")
      query!("CREATE SCHEMA #{@schema}")

      on_exit(fn ->
        Mix.shell(previous_shell)

        Enum.each(originals, fn
          {key, {:ok, value}} -> Application.put_env(:threadline, key, value)
          {key, :error} -> Application.delete_env(:threadline, key)
        end)

        Harness.cleanup!(Harness.migration_files(tmp))
        query!("DROP SCHEMA IF EXISTS #{@schema} CASCADE")
        File.rm_rf!(tmp)
      end)

      {:ok, conn: build_conn(), tmp: tmp}
    end

    describe "capture switched off" do
      test "the copied ENABLE statement, then Check again, gives Covered and Ready",
           %{conn: conn, tmp: tmp} do
        healthy_table!("orders")
        query!("ALTER TABLE #{@schema}.orders DISABLE TRIGGER #{trigger("orders")}")

        view = open!(conn)

        assert chip(view, "orders") == "Needs a fix"

        assert causes(view, "orders") == [
                 "Capture is switched off, so changes aren't recorded. " <>
                   "Changes made while it was off are not in history."
               ]

        statement =
          ~s|ALTER TABLE "#{@schema}"."orders" ENABLE TRIGGER "#{trigger("orders")}";|

        assert copy_values(view, "orders") == [statement]
        assert has_element?(view, ~s|button[aria-label="Copy SQL for #{@schema}.orders"]|)

        apply_copied!(view, "orders", tmp)

        assert_recorded!(view, "orders")
      end
    end

    describe "capture that runs only during replication" do
      test "the copied ENABLE ALWAYS statement gives Covered and Ready",
           %{conn: conn, tmp: tmp} do
        healthy_table!("orders")
        query!("ALTER TABLE #{@schema}.orders ENABLE REPLICA TRIGGER #{trigger("orders")}")

        view = open!(conn)

        assert causes(view, "orders") == [
                 "Capture runs only during replication, so your app's changes aren't recorded."
               ]

        assert copy_values(view, "orders") == [
                 ~s|ALTER TABLE "#{@schema}"."orders" ENABLE ALWAYS TRIGGER "#{trigger("orders")}";|
               ]

        apply_copied!(view, "orders", tmp)

        assert_recorded!(view, "orders")
      end
    end

    describe "a trigger from an older release" do
      test "the optional command clears the warning", %{conn: conn, tmp: tmp} do
        table!("orders")

        query!(
          LegacyTriggerSQL.v0_10_2_create_trigger(@schema, "orders", "#{@global_function}()")
        )

        view = open!(conn)

        assert chip(view, "orders") == "Covered Warning"
        assert copy_values(view, "orders") == [command("orders")]

        apply_copied!(view, "orders", tmp)

        assert_recorded!(view, "orders")
        assert causes(view, "orders") == []
      end
    end

    describe "a write recorded twice" do
      test "with the canonical trigger present, only the DROP is copied", %{conn: conn, tmp: tmp} do
        healthy_table!("orders")
        extra_trigger!("audit_copy", "orders")
        assert records_per_write("orders") == 2

        view = open!(conn)

        assert causes(view, "orders") == [
                 "2 capture triggers record every change more than once."
               ]

        assert copy_values(view, "orders") == [pasted([removal("audit_copy", "orders")])]
        assert block_labels(view, "orders") == ["Migration code"]
        assert follow_ups(view, "orders") == [@add_to_migration]

        apply_copied!(view, "orders", tmp)

        assert_recorded!(view, "orders")
        assert records_per_write("orders") == 1
      end

      test "without it, step 1 generates capture and step 2 drops the others",
           %{conn: conn, tmp: tmp} do
        table!("orders")
        extra_trigger!("audit_copy_a", "orders")
        extra_trigger!("audit_copy_b", "orders")

        view = open!(conn)

        assert copy_values(view, "orders") == [
                 command("orders"),
                 pasted([removal("audit_copy_a", "orders"), removal("audit_copy_b", "orders")])
               ]

        assert block_labels(view, "orders") == ["1. Command", "2. Migration code"]
        assert follow_ups(view, "orders") == [@add_the_code, @at_the_end]

        apply_copied!(view, "orders", tmp)

        assert_recorded!(view, "orders")
        assert records_per_write("orders") == 1
      end

      test "on a partition with its own capture, only its own trigger is dropped",
           %{conn: conn, tmp: tmp} do
        partitioned!("events", "events_eu")
        query!(TriggerSQL.create_trigger("#{@schema}.events"))
        query!(TriggerSQL.create_trigger("#{@schema}.events_eu"))

        view = open!(conn)

        assert causes(view, "events_eu") == [
                 "This partition has its own capture on top of its parent's."
               ]

        assert copy_values(view, "events_eu") == [
                 pasted([removal(trigger("events_eu"), "events_eu", trigger("events"))])
               ]

        assert follow_ups(view, "events_eu") == [
                 @add_to_migration <> " Don't add capture to this partition again."
               ]

        assert pointers(view, "events") == ["Fix partition #{@schema}.events_eu."]
        assert copy_values(view, "events") == []

        apply_copied!(view, "events_eu", tmp)

        assert_recorded!(view, "events_eu")
      end
    end

    describe "a primary_key: entry with no unique index on a table with no capture" do
      test "the index is pasted before the command's trigger", %{conn: conn, tmp: tmp} do
        query!(
          "CREATE TABLE #{@schema}.memberships " <>
            "(account_id bigint NOT NULL, user_id bigint NOT NULL)"
        )

        configure_key!("memberships", ["account_id", "user_id"])

        view = open!(conn)

        assert causes(view, "memberships") == [
                 "No capture, and primary_key: names account_id, user_id, " <>
                   "which have no unique index."
               ]

        assert steps(view, "memberships") == []
        assert block_labels(view, "memberships") == ["1. Command", "2. Migration code"]

        assert follow_ups(view, "memberships") == [@add_the_code, @at_the_start]

        apply_copied!(view, "memberships", tmp)

        insert = "INSERT INTO #{@schema}.memberships (account_id, user_id) VALUES (1, 2)"
        assert records_by(insert, "memberships") == 1
        check_again!(view, "memberships")
      end

      test "the index goes first and the partition's trigger is dropped last",
           %{conn: conn, tmp: tmp} do
        keyless_partitioned!("events")
        query!("CREATE UNIQUE INDEX ON #{@schema}.events_eu (id, region)")
        keys = ["id", "region"]

        Application.put_env(:threadline, :trigger_capture,
          tables: %{
            "#{@schema}.events" => [primary_key: keys],
            "#{@schema}.events_eu" => [primary_key: keys]
          }
        )

        partition = "#{@schema}.events_eu"
        query!(TriggerSQL.create_trigger(partition, :default, primary_key: keys))

        view = open!(conn)

        assert causes(view, "events") == [
                 "Partitions below have their own capture, " <>
                   "so adding it here alone would record their changes twice.",
                 "primary_key: names id, region, which have no unique index."
               ]

        assert block_labels(view, "events") ==
                 ["1. Command", "2. Migration code", "3. Migration code"]

        apply_copied!(view, "events", tmp)

        insert = "INSERT INTO #{@schema}.events (id, region) VALUES (1, 'eu')"
        assert records_by(insert, "events_eu") == 1
        check_again!(view, "events")
      end

      test "on a partitioned table with the partition key, the index is built",
           %{conn: conn, tmp: tmp} do
        keyless_partitioned!("events")
        configure_key!("events", ["id", "region"])

        view = open!(conn)

        apply_copied!(view, "events", tmp)

        insert = "INSERT INTO #{@schema}.events (id, region) VALUES (1, 'eu')"
        assert records_by(insert, "events_eu") == 1
        check_again!(view, "events")
      end

      test "a partitioned table that leaves out the partition key is offered nothing",
           %{conn: conn} do
        keyless_partitioned!("events")
        configure_key!("events", ["id"])

        view = open!(conn)

        assert causes(view, "events") == [
                 "No capture, and primary_key: leaves out region, the partition key."
               ]

        assert steps(view, "events") == [
                 "Correct that entry, restart your app, then select Check again."
               ]

        assert copy_values(view, "events") == []
      end

      test "a column the table doesn't have is offered nothing", %{conn: conn} do
        query!("CREATE TABLE #{@schema}.memberships (account_id bigint NOT NULL)")
        configure_key!("memberships", ["account_id", "gone"])

        view = open!(conn)

        assert causes(view, "memberships") == [
                 "No capture, and primary_key: names a column the table doesn't have."
               ]

        assert copy_values(view, "memberships") == []
      end
    end

    describe "a partitioned table recorded by an entry that leaves out its partition key" do
      test "no SQL is offered that PostgreSQL would refuse", %{conn: conn} do
        keyless_partitioned!("events")
        query!("CREATE UNIQUE INDEX ON #{@schema}.events (id, region)")
        override!("events", ["id", "region"])
        configure_key!("events", ["id"])

        view = open!(conn)

        assert steps(view, "events") == [
                 "primary_key: leaves out region, the partition key. " <>
                   "Correct that entry, restart your app, then select Check again."
               ]

        assert copy_values(view, "events") == []
      end
    end

    # Trigger names are cut at 63 bytes, so a long partitioned name and its
    # partition's derive the same one.
    test "above a partition whose trigger name is the same, the command alone migrates",
         %{conn: conn, tmp: tmp} do
      table = "account_membership_event_stream"
      partition = table <> "_2026"
      assert trigger(table) == trigger(partition)

      partitioned!(table, partition)
      query!(TriggerSQL.create_trigger("#{@schema}.#{partition}"))

      view = open!(conn)

      assert causes(view, table) == [
               "Partitions below have their own capture. Adding it here replaces theirs."
             ]

      assert copy_values(view, table) == [command(table)]

      apply_copied!(view, table, tmp)

      insert = "INSERT INTO #{@schema}.#{table} (id, region) VALUES (1, 'eu')"
      assert records_by(insert, partition) == 1
      check_again!(view, table)
    end

    # The copied lines go into a migration that every environment runs, and a
    # second trigger is often added by hand in one database only. Each test
    # copies here, changes the database into another environment, then migrates.
    describe "the same migration on another database" do
      test "without the extra trigger, it migrates and keeps capture",
           %{conn: conn, tmp: tmp} do
        healthy_table!("orders")
        extra_trigger!("prod_only_copy", "orders")
        blocks = conn |> open!() |> blocks("orders")

        query!("DROP TRIGGER prod_only_copy ON #{@schema}.orders")
        apply_blocks!(blocks, tmp)

        assert records_per_write("orders") == 1
      end

      for {name, change} <- [
            {"without Threadline's own trigger", "DROP TRIGGER %{trigger} ON %{table}"},
            {"with Threadline's own trigger switched off",
             "ALTER TABLE %{table} DISABLE TRIGGER %{trigger}"}
          ] do
        test "#{name}, the only capture there is stays", %{conn: conn, tmp: tmp} do
          healthy_table!("orders")
          extra_trigger!("audit_copy", "orders")
          blocks = conn |> open!() |> blocks("orders")

          unquote(change)
          |> String.replace("%{trigger}", trigger("orders"))
          |> String.replace("%{table}", "#{@schema}.orders")
          |> query!()

          apply_blocks!(blocks, tmp)

          assert records_per_write("orders") == 1
        end
      end

      test "without a partition that exists here, it still migrates",
           %{conn: conn, tmp: tmp} do
        partitioned!("events", "events_eu")
        query!(TriggerSQL.create_trigger("#{@schema}.events"))
        query!(TriggerSQL.create_trigger("#{@schema}.events_eu"))
        blocks = conn |> open!() |> blocks("events_eu")

        query!("DROP TABLE #{@schema}.events_eu")

        apply_blocks!(blocks, tmp)
      end

      test "without the trigger that was switched off here, it still migrates",
           %{conn: conn, tmp: tmp} do
        healthy_table!("orders")
        extra_trigger!("audit_copy", "orders")
        query!("ALTER TABLE #{@schema}.orders DISABLE TRIGGER #{trigger("orders")}")
        blocks = conn |> open!() |> blocks("orders")

        query!("DROP TRIGGER #{trigger("orders")} ON #{@schema}.orders")
        apply_blocks!(blocks, tmp)

        assert records_per_write("orders") == 1
      end

      test "with a switched-off trigger and an extra one, it records once",
           %{conn: conn, tmp: tmp} do
        healthy_table!("orders")
        extra_trigger!("audit_copy", "orders")
        query!("ALTER TABLE #{@schema}.orders DISABLE TRIGGER #{trigger("orders")}")

        view = open!(conn)

        apply_copied!(view, "orders", tmp)

        assert_recorded!(view, "orders")
        assert records_per_write("orders") == 1
      end

      test "the command and its removals run on a database that has neither trigger",
           %{conn: conn, tmp: tmp} do
        table!("orders")
        extra_trigger!("audit_copy", "orders")
        blocks = conn |> open!() |> blocks("orders")

        query!("DROP TRIGGER audit_copy ON #{@schema}.orders")
        apply_blocks!(blocks, tmp)

        assert records_per_write("orders") == 1
      end
    end

    # `gen.triggers` refuses these names, so nothing on the row can put capture
    # back. Each test runs whatever the row offers before judging it.
    describe "where no command can add capture" do
      test "a table named like a Threadline table keeps its only trigger",
           %{conn: conn, tmp: tmp} do
        table!("audit_actions")
        extra_trigger!("billing_audit", "audit_actions")

        view = open!(conn)

        assert run_offered!(view, "audit_actions", tmp) == []
        assert records_per_write("audit_actions") == 1

        assert causes(view, "audit_actions") == [
                 "A trigger with another name records changes here."
               ]

        assert steps(view, "audit_actions") == [
                 "No command is shown: mix threadline.gen.triggers refuses a table named " <>
                   "like a Threadline table. Keep the current capture: " <>
                   "removing it stops recording."
               ]
      end

      test "two triggers on a name a shell would misread are both left alone",
           %{conn: conn, tmp: tmp} do
        odd_table!(["audit_a", "audit_b"])

        view = open!(conn)

        assert run_offered!(view, "order-items", tmp) == []
        assert odd_records() == 2

        assert steps(view, "order-items") == [
                 "No command is shown because this name isn't safe to paste into a shell.",
                 "Keep one of audit_a and audit_b and remove the others in your own " <>
                   "migration. Removing all of them stops recording."
               ]
      end

      test "a switched-off trigger beside a working one is not turned on",
           %{conn: conn, tmp: tmp} do
        odd_table!(["audit_a", "audit_b"])
        query!(~s|ALTER TABLE #{@schema}."order-items" DISABLE TRIGGER audit_a|)

        view = open!(conn)

        assert run_offered!(view, "order-items", tmp) == []
        assert odd_records() == 1
      end

      test "with every trigger switched off, only one is turned on",
           %{conn: conn, tmp: tmp} do
        odd_table!(["audit_a", "audit_b"])
        query!(~s|ALTER TABLE #{@schema}."order-items" DISABLE TRIGGER ALL|)

        view = open!(conn)

        assert [%{value: statement}] = run_offered!(view, "order-items", tmp)

        assert statement ==
                 ~s|ALTER TABLE "#{@schema}"."order-items" ENABLE TRIGGER "audit_a";|

        assert odd_records() == 1
      end

      test "partitions keep their capture under a parent with no command",
           %{conn: conn, tmp: tmp} do
        query!(
          ~s|CREATE TABLE #{@schema}."events-log" (id bigint NOT NULL, region text NOT NULL, | <>
            "PRIMARY KEY (id, region)) PARTITION BY LIST (region)"
        )

        query!(
          ~s|CREATE TABLE #{@schema}.events_eu PARTITION OF #{@schema}."events-log" | <>
            "FOR VALUES IN ('eu')"
        )

        query!(TriggerSQL.create_trigger("#{@schema}.events_eu"))

        view = open!(conn)

        assert run_offered!(view, "events-log", tmp) == []

        assert causes(view, "events-log") == ["Partitions below have their own capture."]

        insert = ~s|INSERT INTO #{@schema}."events-log" (id, region) VALUES (1, 'eu')|
        assert records_by(insert, "events_eu") == 1
      end

      test "Threadline's own trigger stays and the extra one is removed",
           %{conn: conn, tmp: tmp} do
        healthy_table!("audit_actions")
        extra_trigger!("billing_audit", "audit_actions")

        view = open!(conn)

        apply_copied!(view, "audit_actions", tmp)

        assert records_per_write("audit_actions") == 1
      end
    end

    describe "a capture key that no longer matches" do
      test "a changed primary key", %{conn: conn, tmp: tmp} do
        drifted_table!("orders")

        view = open!(conn)

        assert causes(view, "orders") == [
                 "Capture records a, b as the key, but the table's key is a, b, c."
               ]

        assert copy_values(view, "orders") == [command("orders")]
        assert has_element?(view, ~s|button[aria-label="Copy command for #{@schema}.orders"]|)
        assert follow_ups(view, "orders") == [@apply_migration]

        apply_copied!(view, "orders", tmp)

        assert_recorded!(view, "orders")
      end

      test "a mixed-case table name", %{conn: conn, tmp: tmp} do
        drifted_table!("OrderLines", ~s|"OrderLines"|)

        view = open!(conn)

        assert copy_values(view, "OrderLines") == [command("OrderLines")]

        apply_copied!(view, "OrderLines", tmp)

        assert_recorded!(view, "OrderLines")
      end

      test "a recorded key column that is gone", %{conn: conn, tmp: tmp} do
        healthy_table!("orders")
        query!("ALTER TABLE #{@schema}.orders RENAME COLUMN id TO order_id")

        view = open!(conn)

        assert causes(view, "orders") == [
                 "Capture records key column id, which the table no longer has."
               ]

        assert copy_values(view, "orders") == [command("orders")]

        apply_copied!(view, "orders", tmp)

        assert_recorded!(view, "orders")
      end

      test "an older trigger on a table keyed by something else", %{conn: conn, tmp: tmp} do
        query!("CREATE TABLE #{@schema}.orders (code text PRIMARY KEY)")

        query!(
          LegacyTriggerSQL.v0_10_2_create_trigger(@schema, "orders", "#{@global_function}()")
        )

        view = open!(conn)

        assert causes(view, "orders") == [
                 "An older trigger records id, but the table's key is code."
               ]

        assert copy_values(view, "orders") == [command("orders")]

        apply_copied!(view, "orders", tmp)

        assert_recorded!(view, "orders")
      end

      test "a dropped primary key asks for one first", %{conn: conn, tmp: tmp} do
        healthy_table!("orders")
        query!("ALTER TABLE #{@schema}.orders DROP CONSTRAINT orders_pkey")

        view = open!(conn)

        assert causes(view, "orders") == [
                 "The table has no primary key, so a change can't be matched to its record."
               ]

        assert steps(view, "orders") == [
                 "First add a primary key, or name a unique index as primary_key: " <>
                   "in :trigger_capture and restart your app."
               ]

        assert copy_values(view, "orders") == [command("orders")]

        query!(
          "ALTER TABLE #{@schema}.orders " <>
            "ADD COLUMN uid uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY"
        )

        apply_copied!(view, "orders", tmp)

        assert_recorded!(view, "orders")
      end
    end

    describe "a primary_key: entry in :trigger_capture" do
      test "without a unique index, the copied SQL builds one", %{conn: conn, tmp: tmp} do
        join_table!("memberships")
        override!("memberships", ["account_id", "user_id"])
        query!("DROP INDEX #{@schema}.memberships_pair")
        query!("ALTER TABLE #{@schema}.memberships ALTER COLUMN account_id DROP NOT NULL")

        view = open!(conn)

        assert causes(view, "memberships") == [
                 "primary_key: names account_id, user_id, which have no unique index."
               ]

        table = ~s|"#{@schema}"."memberships"|

        assert copy_values(view, "memberships") == [
                 Enum.join(
                   [
                     ~s|ALTER TABLE #{table} ALTER COLUMN "account_id" SET NOT NULL;|,
                     ~s|ALTER TABLE #{table} ALTER COLUMN "user_id" SET NOT NULL;|,
                     ~s|CREATE UNIQUE INDEX ON #{table} ("account_id", "user_id");|
                   ],
                   "\n"
                 )
               ]

        assert follow_ups(view, "memberships") == [
                 "Reads and writes to this table wait while this runs. " <>
                   "Run this, then select Check again."
               ]

        apply_copied!(view, "memberships", tmp)

        assert_recorded!(view, "memberships")
      end

      test "on a table that now has a primary key, is removed first", %{conn: conn, tmp: tmp} do
        join_table!("memberships")
        override!("memberships", ["account_id", "user_id"])
        query!("ALTER TABLE #{@schema}.memberships ADD COLUMN id bigserial PRIMARY KEY")

        view = open!(conn)

        assert causes(view, "memberships") == [
                 "Config sets primary_key: for a table that has a primary key."
               ]

        assert steps(view, "memberships") == [
                 "First remove primary_key: from this table's :trigger_capture entry."
               ]

        assert copy_values(view, "memberships") == [command("memberships")]

        assert follow_ups(view, "memberships") == [
                 "Apply the migration, restart your app, then select Check again."
               ]

        Application.delete_env(:threadline, :trigger_capture)

        apply_copied!(view, "memberships", tmp)

        assert_recorded!(view, "memberships")
      end
    end

    describe "tables sharing a capture function" do
      test "one command lists every affected table", %{conn: conn, tmp: tmp} do
        # A capture function sits in the storage schema, outside the one this
        # module drops.
        function = StorageSchema.function("threadline_capture_changes_fix_loop_shared")
        on_exit(fn -> query!("DROP FUNCTION IF EXISTS #{function}() CASCADE") end)

        query!(
          "CREATE OR REPLACE FUNCTION #{function}() RETURNS trigger " <>
            "LANGUAGE plpgsql AS $$ BEGIN RETURN NULL; END $$"
        )

        for table <- ["accounts", "orders"] do
          table!(table)

          query!(
            "CREATE TRIGGER #{trigger(table)} AFTER INSERT OR UPDATE OR DELETE " <>
              "ON #{@schema}.#{table} FOR EACH ROW EXECUTE FUNCTION #{function}('id')"
          )
        end

        view = open!(conn)

        assert causes(view, "orders") == [
                 "Shares a capture function with #{@schema}.accounts, " <>
                   "so one can apply the other's field rules."
               ]

        both =
          "mix threadline.gen.triggers --tables #{@schema}.accounts,#{@schema}.orders"

        assert copy_values(view, "accounts") == [both]
        assert copy_values(view, "orders") == [both]

        apply_copied!(view, "orders", tmp)

        assert_recorded!(view, "orders")
        assert chip(view, "accounts") == "Covered"
      end
    end

    # The command reads capture options from config, so before-values turned on
    # with a flag have to be in config before a command is shown.
    test "a table recording before-values asks for them in config first",
         %{conn: conn, tmp: tmp} do
      table!("orders")
      query!("ALTER TABLE #{@schema}.orders ADD COLUMN note text")
      qualified = "#{@schema}.orders"
      query!(TriggerSQL.install_function_for_table(qualified, store_changed_from: true))
      query!(TriggerSQL.create_trigger(qualified, :per_table))
      query!("ALTER TABLE #{qualified} ADD COLUMN ref bigint NOT NULL DEFAULT 0")
      query!("ALTER TABLE #{qualified} DROP CONSTRAINT orders_pkey")
      query!("ALTER TABLE #{qualified} ADD PRIMARY KEY (id, ref)")

      view = open!(conn)

      assert copy_values(view, "orders") == []
      assert steps(view, "orders") == [before_values_first("orders")]

      store_before_values!(["orders"])
      view |> element("button", "Check again") |> render_click()

      assert copy_values(view, "orders") == [command("orders")]
      assert steps(view, "orders") == [@repeat_flags]

      apply_copied!(view, "orders", tmp)

      assert_recorded!(view, "orders")
      assert before_values_of_an_update("orders") == 1
    end

    # One command generates capture for every table that uses the function, so
    # what it needs is what all of them need.
    describe "what the other tables sharing a function need" do
      setup do
        table!("accounts")
        :ok
      end

      test "one command regenerates them, and each keeps its before-values",
           %{conn: conn, tmp: tmp} do
        table!("orders")
        query!("ALTER TABLE #{@schema}.accounts ADD COLUMN note text")
        query!("ALTER TABLE #{@schema}.orders ADD COLUMN note text")
        shared_capture!("accounts")
        shared_trigger!("accounts", "orders", trigger("orders"))
        store_before_values!(["accounts", "orders"])

        view = open!(conn)

        assert steps(view, "accounts") == [@repeat_flags]

        apply_copied!(view, "accounts", tmp)

        for table <- ["accounts", "orders"] do
          assert records_per_write(table) == 1
          assert before_values_of_an_update(table) == 1
        end
      end

      # The command's migration would stop on the hand-named trigger, which
      # calls the function the command gives to `accounts` alone.
      test "a hand-named trigger on one leaves every row to be fixed by hand",
           %{conn: conn} do
        table!("orders")
        shared_capture!("accounts")
        shared_trigger!("accounts", "orders", "audit_copy")
        store_before_values!(["accounts", "orders"])

        view = open!(conn)

        assert copy_values(view, "accounts") == []
        assert copy_values(view, "orders") == []

        assert steps(view, "accounts") == [
                 "No command is shown: #{@schema}.orders shares this capture function " <>
                   "and has triggers the command wouldn't replace, so fix it by hand first."
               ]

        assert steps(view, "orders") == [
                 "Fix this by hand: audit_copy uses another function, " <>
                   "so removing it could lose what it records."
               ]

        assert records_per_write("orders") == 1
      end

      test "a table with no key is named before the command is run", %{conn: conn} do
        query!("CREATE TABLE #{@schema}.lines (a int PRIMARY KEY)")
        shared_capture!("accounts")
        shared_trigger!("accounts", "lines", trigger("lines"))
        query!("ALTER TABLE #{@schema}.lines DROP CONSTRAINT lines_pkey")
        store_before_values!(["accounts", "lines"])

        view = open!(conn)

        assert steps(view, "accounts") == [
                 "Fix #{@schema}.lines too before you run this. Its row says how.",
                 @repeat_flags
               ]
      end

      # Dropping the partition's trigger would lose its before-values, so the
      # partition is fixed by hand and the command waits for it.
      test "no command while one would record its parent's writes twice", %{conn: conn} do
        partitioned!("events", "events_eu")
        query!(TriggerSQL.create_trigger("#{@schema}.events"))
        shared_capture!("accounts")
        shared_trigger!("accounts", "events_eu", "audit_copy")

        view = open!(conn)

        assert copy_values(view, "accounts") == []
        assert copy_values(view, "events_eu") == []

        assert steps(view, "accounts") == [
                 "No command is shown yet: fix #{@schema}.events_eu first. " <>
                   "Its row says how."
               ]

        assert steps(view, "events_eu") == [
                 "Fix this by hand: audit_copy uses another function, " <>
                   "so removing it could lose what it records."
               ]
      end
    end

    describe "a table that isn't recorded yet" do
      test "the copied command adds capture", %{conn: conn, tmp: tmp} do
        table!("orders")

        view = open!(conn)

        assert causes(view, "orders") == ["No capture, so changes aren't recorded."]
        assert copy_values(view, "orders") == [command("orders")]
        assert follow_ups(view, "orders") == [@apply_migration]

        apply_copied!(view, "orders", tmp)

        assert_recorded!(view, "orders")
      end

      test "with no primary key, asks for one first", %{conn: conn, tmp: tmp} do
        query!("CREATE TABLE #{@schema}.memberships (account_id bigint NOT NULL)")

        view = open!(conn)

        assert causes(view, "memberships") == [
                 "No capture, and no primary key to identify rows."
               ]

        assert steps(view, "memberships") == [
                 "First add a primary key, or name a unique index as primary_key: " <>
                   "in :trigger_capture and restart your app."
               ]

        assert copy_values(view, "memberships") == [command("memberships")]

        query!("ALTER TABLE #{@schema}.memberships ADD COLUMN id bigserial PRIMARY KEY")

        apply_copied!(view, "memberships", tmp)

        assert_recorded!(view, "memberships")
      end

      test "with a hand-named trigger, adds capture and drops it in one go",
           %{conn: conn, tmp: tmp} do
        table!("orders")
        extra_trigger!("audit_copy", "orders")

        view = open!(conn)

        assert causes(view, "orders") == [
                 "A trigger with another name records changes here, " <>
                   "so adding capture alone would record them twice."
               ]

        assert copy_values(view, "orders") == [
                 command("orders"),
                 pasted([removal("audit_copy", "orders")])
               ]

        assert block_labels(view, "orders") == ["1. Command", "2. Migration code"]

        apply_copied!(view, "orders", tmp)

        assert_recorded!(view, "orders")
        assert records_per_write("orders") == 1
      end

      test "above partitions with their own capture, both parts are copied",
           %{conn: conn, tmp: tmp} do
        partitioned!("events", "events_eu")
        query!(TriggerSQL.create_trigger("#{@schema}.events_eu"))

        view = open!(conn)

        assert causes(view, "events") == [
                 "Partitions below have their own capture, " <>
                   "so adding it here alone would record their changes twice."
               ]

        assert copy_values(view, "events") == [
                 command("events"),
                 pasted([removal(trigger("events_eu"), "events_eu", trigger("events"))])
               ]

        assert block_labels(view, "events") == ["1. Command", "2. Migration code"]

        apply_copied!(view, "events", tmp)

        check_again!(view, "events")
        assert chip(view, "events_eu") == "Covered"

        insert = "INSERT INTO #{@schema}.events (id, region) VALUES (1, 'eu')"
        assert records_by(insert, "events_eu") == 1
      end

      test "a hand-named trigger on a table that needs a fix is dropped with it",
           %{conn: conn, tmp: tmp} do
        query!(
          "CREATE TABLE #{@schema}.orders " <>
            "(a int NOT NULL, b int NOT NULL, c int NOT NULL, PRIMARY KEY (a, b))"
        )

        query!(
          "CREATE TRIGGER audit_copy AFTER INSERT OR UPDATE OR DELETE " <>
            "ON #{@schema}.orders FOR EACH ROW " <>
            "EXECUTE FUNCTION #{@global_function}('a', 'b')"
        )

        query!(
          "ALTER TABLE #{@schema}.orders DROP CONSTRAINT orders_pkey, " <>
            "ADD PRIMARY KEY (a, b, c)"
        )

        view = open!(conn)

        assert chip(view, "orders") == "Needs a fix"

        assert copy_values(view, "orders") == [
                 command("orders"),
                 pasted([removal("audit_copy", "orders")])
               ]

        assert block_labels(view, "orders") == ["1. Command", "2. Migration code"]

        apply_copied!(view, "orders", tmp)

        assert_recorded!(view, "orders")

        insert = "INSERT INTO #{@schema}.orders (a, b, c) VALUES (1, 2, 3)"
        assert records_by(insert, "orders") == 1
      end
    end

    describe "View activity" do
      test "names the schema for a public table too", %{conn: conn} do
        table = "fix_loop_public_probe"
        query!("DROP TABLE IF EXISTS public.#{table}")
        on_exit(fn -> query!("DROP TABLE IF EXISTS public.#{table}") end)
        query!("CREATE TABLE public.#{table} (id bigserial PRIMARY KEY)")
        query!(TriggerSQL.create_trigger(table))

        {:ok, view, _html} = live(conn, "/audit/coverage?schema=public")

        assert activity_query(view, table) == %{"table_schema" => "public", "table" => table}
      end
    end

    # Does with each copied value what the line under it says, without editing
    # it: a command writes a migration, text for a migration is pasted into one,
    # and anything else is run on the database.
    defp apply_copied!(view, table, tmp) do
      blocks = blocks(view, table)
      assert blocks != [], "#{table} offers nothing to copy"
      apply_blocks!(blocks, tmp)
    end

    defp run_offered!(view, table, tmp) do
      offered = blocks(view, table)
      if offered != [], do: apply_blocks!(offered, tmp)
      offered
    end

    # A table whose name no command or trigger name can be derived from.
    defp odd_table!(triggers) do
      query!(~s|CREATE TABLE #{@schema}."order-items" (id bigserial PRIMARY KEY)|)
      Enum.each(triggers, &extra_trigger!(&1, ~s|"order-items"|))
    end

    defp odd_records,
      do: records_by(~s|INSERT INTO #{@schema}."order-items" DEFAULT VALUES|, "order-items")

    defp apply_blocks!(blocks, tmp) do
      {commands, rest} = Enum.split_with(blocks, &String.starts_with?(&1.value, @generate))
      {pasted, run} = Enum.split_with(rest, &(&1.follow_up =~ "migration"))

      Enum.each(run, fn block ->
        for statement <- String.split(block.value, "\n"), do: query!(statement)
      end)

      migrate!(commands, pasted, tmp)
    end

    defp migrate!([], [], _tmp), do: :ok
    defp migrate!([], pasted, tmp), do: tmp |> new_migration!() |> paste_and_run!(pasted)

    defp migrate!([%{value: @generate <> arguments}], pasted, tmp),
      do: tmp |> Harness.generate!(String.split(arguments, " ")) |> paste_and_run!(pasted)

    # An empty migration, as `mix ecto.gen.migration` leaves one to paste into.
    defp new_migration!(tmp) do
      unique = System.unique_integer([:positive])
      directory = Path.join(tmp, "priv/repo/migrations")
      file = Path.join(directory, "#{30_000_000_000_000 + unique}_pasted_fix.exs")
      File.mkdir_p!(directory)

      File.write!(file, """
      defmodule CoverageFixPasted#{unique} do
        use Ecto.Migration

        def up do
        end

        def down do
        end
      end
      """)

      file
    end

    defp paste_and_run!(file, pasted) do
      Enum.each(pasted, &paste!(file, &1))
      {:ok, _log} = Harness.migrate_up(file)
      Harness.cleanup!([file])
    end

    defp paste!(file, %{value: code, follow_up: follow_up}) do
      {anchor, replacement} =
        if follow_up =~ "start of",
          do: {"def up do\n", "def up do\n" <> code <> "\n"},
          else: {"\n  end\n\n  def down do", "\n" <> code <> "\n  end\n\n  def down do"}

      source = File.read!(file)
      assert source =~ anchor
      File.write!(file, String.replace(source, anchor, replacement, global: false))
    end

    # What the row offers to copy, each value with the line that says what to do.
    defp blocks(view, table) do
      view
      |> row(table)
      |> LazyHTML.query(".tl-fix")
      |> Enum.flat_map(fn fix ->
        fix
        |> LazyHTML.query("[data-tl-copy]")
        |> LazyHTML.attribute("data-tl-copy")
        |> Enum.map(&%{value: &1, follow_up: text(fix, ".tl-row-action__hint")})
      end)
    end

    defp check_again!(view, table) do
      view |> element("button", "Check again") |> render_click()

      assert chip(view, table) == "Covered"
      assert header_text(view) == "#{@schema}: Ready"
    end

    defp assert_recorded!(view, table) do
      check_again!(view, table)
      assert activity_query(view, table) == %{"table_schema" => @schema, "table" => table}
    end

    defp open!(conn, schema \\ @schema) do
      {:ok, view, _html} = live(conn, "/audit/coverage?schema=#{schema}")
      view
    end

    defp row(view, table) do
      found =
        view
        |> render()
        |> LazyHTML.from_fragment()
        |> LazyHTML.query(~s([data-testid="coverage-table"] tbody tr))
        |> Enum.find(&(text(&1, ~s(td[data-label="TABLE"])) == table))

      assert found, "no row for #{table}"
      found
    end

    defp text(node, selector),
      do: node |> LazyHTML.query(selector) |> LazyHTML.text() |> squish()

    defp squish(string), do: string |> String.replace(~r/\s+/, " ") |> String.trim()

    # A warned row carries two chips.
    defp chip(view, table),
      do: view |> texts(table, ~s(td[data-label="STATUS"] .tl-chip)) |> Enum.join(" ")

    defp causes(view, table), do: texts(view, table, ".tl-coverage-cause")
    defp steps(view, table), do: texts(view, table, ".tl-coverage-step")
    defp pointers(view, table), do: texts(view, table, ".tl-coverage-pointer")
    defp follow_ups(view, table), do: texts(view, table, ".tl-fix .tl-row-action__hint")
    defp block_labels(view, table), do: texts(view, table, ".tl-command-copy__label")

    defp texts(view, table, selector) do
      view
      |> row(table)
      |> LazyHTML.query(selector)
      |> Enum.map(&(&1 |> LazyHTML.text() |> squish()))
    end

    defp copy_values(view, table) do
      view
      |> row(table)
      |> LazyHTML.query("[data-tl-copy]")
      |> LazyHTML.attribute("data-tl-copy")
    end

    defp activity_query(view, table) do
      [href] = view |> row(table) |> LazyHTML.query("a") |> LazyHTML.attribute("href")
      href |> URI.parse() |> Map.fetch!(:query) |> URI.decode_query()
    end

    defp header_text(view) do
      view
      |> element(~s([data-testid="coverage-status"]))
      |> render()
      |> LazyHTML.from_fragment()
      |> LazyHTML.text()
      |> String.trim()
    end

    defp trigger(table), do: Naming.trigger_name(%{schema: @schema, table: table})

    defp command(table), do: "mix threadline.gen.triggers --tables #{@schema}.#{table}"

    # Removes `name` only where `kept` records every insert, update and delete.
    defp removal(name, table, kept \\ nil) do
      on = ~s|"#{@schema}"."#{table}"|

      """
      DO $threadline$ BEGIN
        IF EXISTS (SELECT FROM pg_trigger
                   WHERE tgrelid = to_regclass('#{on}')
                     AND tgname = '#{kept || trigger(table)}'
                     AND tgenabled IN ('O', 'A') AND tgtype & 29 = 29
                     AND tgqual IS NULL AND tgattr::text = ''
                     AND (tgenabled = 'A' OR NOT EXISTS (
                           SELECT FROM pg_trigger other
                           WHERE other.tgrelid = pg_trigger.tgrelid
                             AND other.tgname = '#{name}'
                             AND other.tgenabled IN ('R', 'A')))) THEN
          DROP TRIGGER IF EXISTS "#{name}" ON #{on};
        END IF;
      END $threadline$;\
      """
    end

    # The same statements as lines of an Ecto migration.
    defp pasted(statements),
      do: Enum.map_join(statements, "\n", &~s|execute ~S"""\n#{&1}\n"""|)

    defp table!(table),
      do: query!("CREATE TABLE #{@schema}.#{table} (id bigserial PRIMARY KEY)")

    defp healthy_table!(table) do
      table!(table)
      query!(TriggerSQL.create_trigger("#{@schema}.#{table}"))
    end

    # A second trigger calling Threadline capture under a hand-written name.
    defp extra_trigger!(name, table) do
      query!(
        "CREATE TRIGGER #{name} AFTER INSERT OR UPDATE OR DELETE ON #{@schema}.#{table} " <>
          "FOR EACH ROW EXECUTE FUNCTION #{@global_function}()"
      )
    end

    # `owner` records before-values through its own capture function.
    defp shared_capture!(owner) do
      qualified = "#{@schema}.#{owner}"
      query!(TriggerSQL.install_function_for_table(qualified, store_changed_from: true))
      query!(TriggerSQL.create_trigger(qualified, :per_table))
    end

    # A trigger on `sharer` that calls `owner`'s capture function.
    defp shared_trigger!(owner, sharer, name) do
      function = StorageSchema.function(Naming.function_name("#{@schema}.#{owner}"))

      query!(
        "CREATE TRIGGER #{name} AFTER INSERT OR UPDATE OR DELETE " <>
          "ON #{@schema}.#{sharer} FOR EACH ROW EXECUTE FUNCTION #{function}()"
      )
    end

    defp store_before_values!(tables) do
      entries = Map.new(tables, &{"#{@schema}.#{&1}", [store_changed_from: true]})
      Application.put_env(:threadline, :trigger_capture, tables: entries)
    end

    defp before_values_first(table) do
      "First set store_changed_from: true for #{@schema}.#{table} in :trigger_capture " <>
        "and restart your app, or the command would stop recording before-values."
    end

    # How many records of one update hold the values from before it.
    defp before_values_of_an_update(table) do
      %{rows: [[id]]} = query!("INSERT INTO #{@schema}.#{table} DEFAULT VALUES RETURNING id")
      before = with_before_values(table)
      query!("UPDATE #{@schema}.#{table} SET note = 'b' WHERE id = #{id}")
      with_before_values(table) - before
    end

    defp with_before_values(table) do
      %{rows: [[count]]} =
        SQL.query!(
          @repo,
          "SELECT count(changed_from) FROM threadline.audit_changes " <>
            "WHERE table_schema = $1 AND table_name = $2",
          [@schema, table]
        )

      count
    end

    # The trigger records the key (a, b); the live primary key then becomes
    # (a, b, c).
    defp drifted_table!(table, sql_name \\ nil) do
      name = sql_name || table

      query!(
        "CREATE TABLE #{@schema}.#{name} " <>
          "(a int NOT NULL, b int NOT NULL, c int NOT NULL, PRIMARY KEY (a, b))"
      )

      query!(TriggerSQL.create_trigger("#{@schema}.#{table}"))

      query!(
        ~s|ALTER TABLE #{@schema}.#{name} DROP CONSTRAINT "#{table}_pkey", | <>
          "ADD PRIMARY KEY (a, b, c)"
      )
    end

    defp partitioned!(table, partition) do
      query!(
        "CREATE TABLE #{@schema}.#{table} (id bigint NOT NULL, region text NOT NULL, " <>
          "PRIMARY KEY (id, region)) PARTITION BY LIST (region)"
      )

      query!(
        "CREATE TABLE #{@schema}.#{partition} PARTITION OF #{@schema}.#{table} " <>
          "FOR VALUES IN ('eu')"
      )
    end

    defp configure_key!(table, columns) do
      Application.put_env(:threadline, :trigger_capture,
        tables: %{"#{@schema}.#{table}" => [primary_key: columns]}
      )
    end

    # A partitioned table with no primary key, and one partition.
    defp keyless_partitioned!(table) do
      query!(
        "CREATE TABLE #{@schema}.#{table} (id bigint NOT NULL, region text NOT NULL) " <>
          "PARTITION BY LIST (region)"
      )

      query!(
        "CREATE TABLE #{@schema}.#{table}_eu PARTITION OF #{@schema}.#{table} " <>
          "FOR VALUES IN ('eu')"
      )
    end

    # A table with no primary key, captured through a `primary_key:` override.
    defp join_table!(table) do
      query!(
        "CREATE TABLE #{@schema}.#{table} " <>
          "(account_id bigint NOT NULL, user_id bigint NOT NULL)"
      )

      query!("CREATE UNIQUE INDEX #{table}_pair ON #{@schema}.#{table} (account_id, user_id)")
    end

    defp override!(table, columns) do
      Application.put_env(:threadline, :trigger_capture,
        tables: %{"#{@schema}.#{table}" => [primary_key: columns]}
      )

      query!(TriggerSQL.create_trigger("#{@schema}.#{table}", :default, primary_key: columns))
    end

    defp records_per_write(table),
      do: records_by("INSERT INTO #{@schema}.#{table} DEFAULT VALUES", table)

    # Audit rows outlive a test, so only the ones this statement adds count.
    defp records_by(statement, table) do
      before = recorded(table)
      query!(statement)
      recorded(table) - before
    end

    defp recorded(table) do
      %{rows: [[count]]} =
        SQL.query!(
          @repo,
          "SELECT count(*) FROM threadline.audit_changes " <>
            "WHERE table_schema = $1 AND table_name = $2",
          [@schema, table]
        )

      count
    end

    defp query!(sql), do: SQL.query!(@repo, sql, [])
  end
end
