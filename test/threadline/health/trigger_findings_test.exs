defmodule Threadline.Health.TriggerFindingsTest do
  use Threadline.DataCase

  alias Ecto.Adapters.SQL
  alias Threadline.Capture.{Naming, TriggerSQL}
  alias Threadline.Health
  alias Threadline.Health.{CaptureFunction, Finding, TriggerCatalog}
  alias Threadline.Test.LegacyTriggerSQL

  @repo Threadline.Test.Repo

  setup do
    SQL.query!(@repo, "DROP SCHEMA IF EXISTS hlth_find_state CASCADE", [])
    SQL.query!(@repo, "CREATE SCHEMA hlth_find_state", [])

    on_exit(fn ->
      SQL.query!(@repo, "DROP SCHEMA IF EXISTS hlth_find_state CASCADE", [])
    end)

    :ok
  end

  describe "capture_trigger_disabled — disabled ('D')" do
    setup do
      SQL.query!(
        @repo,
        "CREATE TABLE hlth_find_state.disabled_t (id bigserial PRIMARY KEY)",
        []
      )

      SQL.query!(@repo, TriggerSQL.create_trigger("hlth_find_state.disabled_t"), [])

      SQL.query!(
        @repo,
        "ALTER TABLE hlth_find_state.disabled_t DISABLE TRIGGER threadline_audit_hlth_find_state_disabled_t",
        []
      )

      :ok
    end

    test "returns exactly one :capture_trigger_disabled error with the exact fix" do
      findings = Health.trigger_findings(repo: @repo, schema: "hlth_find_state")

      assert [
               %Finding{
                 code: :capture_trigger_disabled,
                 severity: :error,
                 schema: "hlth_find_state",
                 table: "disabled_t"
               } = finding
             ] = findings

      assert finding.message =~ "hlth_find_state.disabled_t"
      assert finding.message =~ "ENABLE TRIGGER"
      assert finding.details.enabled_state == "D"
    end

    test "re-enabling the trigger returns []" do
      SQL.query!(
        @repo,
        "ALTER TABLE hlth_find_state.disabled_t ENABLE TRIGGER threadline_audit_hlth_find_state_disabled_t",
        []
      )

      assert Health.trigger_findings(repo: @repo, schema: "hlth_find_state") == []
    end
  end

  describe "capture_trigger_disabled — replica-only ('R')" do
    setup do
      SQL.query!(
        @repo,
        "CREATE TABLE hlth_find_state.replica_t (id bigserial PRIMARY KEY)",
        []
      )

      SQL.query!(@repo, TriggerSQL.create_trigger("hlth_find_state.replica_t"), [])

      SQL.query!(
        @repo,
        "ALTER TABLE hlth_find_state.replica_t ENABLE REPLICA TRIGGER threadline_audit_hlth_find_state_replica_t",
        []
      )

      :ok
    end

    test "returns the finding with enabled_state R and the replica fix" do
      assert [%Finding{} = finding] =
               Health.trigger_findings(repo: @repo, schema: "hlth_find_state")

      assert finding.details.enabled_state == "R"
      assert finding.message =~ "ENABLE ALWAYS TRIGGER"
      assert finding.message =~ "session_replication_role"
    end

    test "ENABLE ALWAYS TRIGGER returns []" do
      SQL.query!(
        @repo,
        "ALTER TABLE hlth_find_state.replica_t ENABLE ALWAYS TRIGGER threadline_audit_hlth_find_state_replica_t",
        []
      )

      assert Health.trigger_findings(repo: @repo, schema: "hlth_find_state") == []
    end
  end

  describe "telemetry" do
    test "emits [:threadline, :health, :findings_checked] once per call" do
      SQL.query!(
        @repo,
        "CREATE TABLE hlth_find_state.telemetry_t (id bigserial PRIMARY KEY)",
        []
      )

      SQL.query!(@repo, TriggerSQL.create_trigger("hlth_find_state.telemetry_t"), [])

      SQL.query!(
        @repo,
        "ALTER TABLE hlth_find_state.telemetry_t DISABLE TRIGGER threadline_audit_hlth_find_state_telemetry_t",
        []
      )

      :telemetry.attach(
        "test-findings-checked",
        [:threadline, :health, :findings_checked],
        fn _name, measurements, _meta, pid -> send(pid, {:telemetry, measurements}) end,
        self()
      )

      on_exit(fn -> :telemetry.detach("test-findings-checked") end)

      Health.trigger_findings(repo: @repo, schema: "hlth_find_state")

      assert_receive {:telemetry, %{errors: 1, warnings: 0}}
    end
  end

  describe "decode_tgargs/1" do
    test "splits on NUL and drops only the trailing empty element" do
      assert TriggerCatalog.decode_tgargs(<<"a", 0, "b", 0>>) == ["a", "b"]
      assert TriggerCatalog.decode_tgargs(<<>>) == []
    end
  end

  describe "Finding struct" do
    test "every severity is :error or :warning" do
      SQL.query!(
        @repo,
        "CREATE TABLE hlth_find_state.severity_t (id bigserial PRIMARY KEY)",
        []
      )

      SQL.query!(@repo, TriggerSQL.create_trigger("hlth_find_state.severity_t"), [])

      SQL.query!(
        @repo,
        "ALTER TABLE hlth_find_state.severity_t DISABLE TRIGGER threadline_audit_hlth_find_state_severity_t",
        []
      )

      findings = Health.trigger_findings(repo: @repo, schema: "hlth_find_state")
      assert findings != []

      for finding <- findings do
        assert finding.severity in [:error, :warning]
      end
    end

    test "@enforce_keys raises on a missing key" do
      assert_raise ArgumentError, fn ->
        struct!(Finding, %{code: :pk_drift})
      end
    end
  end

  describe "duplicate_capture_trigger" do
    setup do
      SQL.query!(@repo, "DROP SCHEMA IF EXISTS hlth_find_dup CASCADE", [])
      SQL.query!(@repo, "CREATE SCHEMA hlth_find_dup", [])
      SQL.query!(@repo, "CREATE TABLE hlth_find_dup.dup_t (id bigserial PRIMARY KEY)", [])
      SQL.query!(@repo, TriggerSQL.create_trigger("hlth_find_dup.dup_t"), [])

      on_exit(fn -> SQL.query!(@repo, "DROP SCHEMA IF EXISTS hlth_find_dup CASCADE", []) end)

      :ok
    end

    test "a copy trigger calling the global function gives one duplicate finding" do
      SQL.query!(
        @repo,
        ~s'CREATE TRIGGER audit_copy_dup_t AFTER INSERT OR UPDATE OR DELETE ON hlth_find_dup.dup_t FOR EACH ROW EXECUTE FUNCTION "threadline"."threadline_capture_changes"()',
        []
      )

      assert [%Finding{code: :duplicate_capture_trigger} = finding] =
               Health.trigger_findings(repo: @repo, schema: "hlth_find_dup")

      assert finding.details.extra == ["audit_copy_dup_t"]
      assert finding.details.canonical == "threadline_audit_hlth_find_dup_dup_t"

      assert finding.message =~
               ~s(DROP TRIGGER IF EXISTS "audit_copy_dup_t" ON "hlth_find_dup"."dup_t";)

      assert finding.message =~
               ~s(DROP TRIGGER IF EXISTS "audit_copy_dup_t" ON "hlth_find_dup"."dup_t";)

      refute finding.message =~ "gen.triggers"

      SQL.query!(@repo, "DROP TRIGGER audit_copy_dup_t ON hlth_find_dup.dup_t", [])
      assert Health.trigger_findings(repo: @repo, schema: "hlth_find_dup") == []
    end

    test "an unrelated trigger calling a non-Threadline function is never counted as a duplicate" do
      SQL.query!(
        @repo,
        "CREATE TRIGGER unrelated_trg BEFORE UPDATE ON hlth_find_dup.dup_t FOR EACH ROW EXECUTE FUNCTION suppress_redundant_updates_trigger()",
        []
      )

      assert Health.trigger_findings(repo: @repo, schema: "hlth_find_dup") == []
    end

    test "two triggers where neither is the canonical name lists both as extra" do
      SQL.query!(
        @repo,
        "DROP TRIGGER threadline_audit_hlth_find_dup_dup_t ON hlth_find_dup.dup_t",
        []
      )

      SQL.query!(
        @repo,
        ~s'CREATE TRIGGER audit_copy_a AFTER INSERT OR UPDATE OR DELETE ON hlth_find_dup.dup_t FOR EACH ROW EXECUTE FUNCTION "threadline"."threadline_capture_changes"()',
        []
      )

      SQL.query!(
        @repo,
        ~s'CREATE TRIGGER audit_copy_b AFTER INSERT OR UPDATE OR DELETE ON hlth_find_dup.dup_t FOR EACH ROW EXECUTE FUNCTION "threadline"."threadline_capture_changes"()',
        []
      )

      assert [%Finding{code: :duplicate_capture_trigger} = finding] =
               Health.trigger_findings(repo: @repo, schema: "hlth_find_dup")

      assert finding.details.extra == ["audit_copy_a", "audit_copy_b"]
    end

    test "a public-schema table's duplicate finding uses the fully qualified fix command" do
      SQL.query!(@repo, "DROP TABLE IF EXISTS hlth_find_dup_public_t", [])
      SQL.query!(@repo, "CREATE TABLE hlth_find_dup_public_t (id bigserial PRIMARY KEY)", [])
      SQL.query!(@repo, TriggerSQL.create_trigger("public.hlth_find_dup_public_t"), [])

      SQL.query!(
        @repo,
        ~s'CREATE TRIGGER audit_copy_public AFTER INSERT OR UPDATE OR DELETE ON hlth_find_dup_public_t FOR EACH ROW EXECUTE FUNCTION "threadline"."threadline_capture_changes"()',
        []
      )

      on_exit(fn -> SQL.query!(@repo, "DROP TABLE IF EXISTS hlth_find_dup_public_t", []) end)

      assert finding =
               Health.trigger_findings(repo: @repo, schema: "public")
               |> Enum.find(
                 &(&1.code == :duplicate_capture_trigger and
                     &1.table == "hlth_find_dup_public_t")
               )

      assert finding.message =~
               ~s(DROP TRIGGER IF EXISTS "audit_copy_public" ON "public"."hlth_find_dup_public_t";)

      refute finding.message =~ "gen.triggers"
    end
  end

  describe "pin: LIKE prefixes match Naming's prefixes" do
    alias Threadline.Capture.Naming

    test "trigger_name_like/0 and function_name_like/0 are pinned to Naming's prefixes" do
      trigger_prefix =
        TriggerCatalog.trigger_name_like()
        |> String.replace("\\_", "_")
        |> String.trim_trailing("%")

      function_prefix =
        TriggerCatalog.function_name_like()
        |> String.replace("\\_", "_")
        |> String.trim_trailing("%")

      assert trigger_prefix <> "pin_t" == Naming.trigger_name("pin_t")
      assert function_prefix <> "pin_t" == Naming.function_name("pin_t")
    end
  end

  describe "schema adjacency, filtering and empty edge" do
    setup do
      SQL.query!(@repo, "DROP SCHEMA IF EXISTS hlth_find_a CASCADE", [])
      SQL.query!(@repo, "DROP SCHEMA IF EXISTS hlth_find_b CASCADE", [])
      SQL.query!(@repo, "CREATE SCHEMA hlth_find_a", [])
      SQL.query!(@repo, "CREATE SCHEMA hlth_find_b", [])

      for schema <- ["hlth_find_a", "hlth_find_b"] do
        SQL.query!(@repo, "CREATE TABLE #{schema}.same_t (id bigserial PRIMARY KEY)", [])
        SQL.query!(@repo, TriggerSQL.create_trigger("#{schema}.same_t"), [])

        SQL.query!(
          @repo,
          "ALTER TABLE #{schema}.same_t DISABLE TRIGGER threadline_audit_#{schema}_same_t",
          []
        )
      end

      on_exit(fn ->
        SQL.query!(@repo, "DROP SCHEMA IF EXISTS hlth_find_a CASCADE", [])
        SQL.query!(@repo, "DROP SCHEMA IF EXISTS hlth_find_b CASCADE", [])
      end)

      :ok
    end

    test "same-named tables in two schemas each get their own finding" do
      findings = Health.trigger_findings(repo: @repo, schema: ["hlth_find_a", "hlth_find_b"])
      schemas = Enum.map(findings, & &1.schema) |> Enum.sort()

      assert schemas == ["hlth_find_a", "hlth_find_b"]
    end

    test "schema: string filters to only that schema" do
      findings = Health.trigger_findings(repo: @repo, schema: "hlth_find_a")
      assert [%Finding{schema: "hlth_find_a", table: "same_t"}] = findings
    end

    test "omitting :schema returns both among all schemas" do
      findings = Health.trigger_findings(repo: @repo)
      schemas = Enum.map(findings, & &1.schema)

      assert "hlth_find_a" in schemas
      assert "hlth_find_b" in schemas
    end

    test "schema: [] and a non-string schema raise ArgumentError" do
      assert_raise ArgumentError, fn -> Health.trigger_findings(repo: @repo, schema: []) end

      assert_raise ArgumentError, fn ->
        Health.trigger_findings(repo: @repo, schema: :hlth_find_a)
      end
    end

    test "a schema with no Threadline triggers returns []" do
      SQL.query!(@repo, "DROP SCHEMA IF EXISTS hlth_find_empty CASCADE", [])
      SQL.query!(@repo, "CREATE SCHEMA hlth_find_empty", [])

      assert Health.trigger_findings(repo: @repo, schema: "hlth_find_empty") == []

      SQL.query!(@repo, "DROP SCHEMA IF EXISTS hlth_find_empty CASCADE", [])
    end
  end

  describe "ordering" do
    setup do
      SQL.query!(@repo, "DROP SCHEMA IF EXISTS hlth_find_order CASCADE", [])
      SQL.query!(@repo, "CREATE SCHEMA hlth_find_order", [])
      SQL.query!(@repo, "CREATE TABLE hlth_find_order.mixed_t (id bigserial PRIMARY KEY)", [])
      SQL.query!(@repo, TriggerSQL.create_trigger("hlth_find_order.mixed_t"), [])

      SQL.query!(
        @repo,
        ~s'CREATE TRIGGER audit_copy_mixed AFTER INSERT OR UPDATE OR DELETE ON hlth_find_order.mixed_t FOR EACH ROW EXECUTE FUNCTION "threadline"."threadline_capture_changes"()',
        []
      )

      SQL.query!(
        @repo,
        "ALTER TABLE hlth_find_order.mixed_t DISABLE TRIGGER threadline_audit_hlth_find_order_mixed_t",
        []
      )

      on_exit(fn -> SQL.query!(@repo, "DROP SCHEMA IF EXISTS hlth_find_order CASCADE", []) end)

      :ok
    end

    test "one table with both a duplicate and a disabled trigger yields both codes, sorted, and stable across calls" do
      first = Health.trigger_findings(repo: @repo, schema: "hlth_find_order")
      second = Health.trigger_findings(repo: @repo, schema: "hlth_find_order")

      assert [
               %Finding{code: :capture_trigger_disabled},
               %Finding{code: :duplicate_capture_trigger}
             ] = first

      assert first == second
    end
  end

  # A message's removal for a migration, on one line: it runs only where the
  # table's own trigger records every write.
  defp guarded_drop(name, table) do
    ~s|DO $threadline$ BEGIN IF EXISTS (SELECT FROM pg_trigger | <>
      ~s|WHERE tgrelid = to_regclass('"hlth_find_state"."#{table}"') | <>
      ~s|AND tgname = 'threadline_audit_hlth_find_state_#{table}' | <>
      ~s|AND tgenabled IN ('O', 'A') AND tgtype & 29 = 29 | <>
      ~s|AND tgqual IS NULL AND tgattr::text = '' | <>
      ~s|AND (tgenabled = 'A' OR NOT EXISTS ( SELECT FROM pg_trigger other | <>
      ~s|WHERE other.tgrelid = pg_trigger.tgrelid AND other.tgname = '#{name}' | <>
      ~s|AND other.tgenabled IN ('R', 'A')))) THEN | <>
      ~s|DROP TRIGGER IF EXISTS "#{name}" ON "hlth_find_state"."#{table}"; END IF; END $threadline$;|
  end

  describe "details.statements" do
    @statements_schema "hlth_find_state"

    test "a disabled trigger carries the statement its message offers" do
      captured!("orders")

      run!(
        "ALTER TABLE hlth_find_state.orders " <>
          "DISABLE TRIGGER threadline_audit_hlth_find_state_orders"
      )

      assert [%{details: %{statements: [statement]}, message: message}] = findings("orders")

      assert statement ==
               ~s(ALTER TABLE "hlth_find_state"."orders" ) <>
                 ~s(ENABLE TRIGGER "threadline_audit_hlth_find_state_orders";)

      assert String.ends_with?(message, statement)
    end

    test "a duplicate lists each DROP as its own statement" do
      captured!("orders")
      extra!("audit_copy_a", "orders")
      extra!("audit_copy_b", "orders")

      assert [%{details: %{statements: statements}}] = findings("orders")

      kept = "threadline_audit_hlth_find_state_orders"

      assert statements == [
               removal("audit_copy_a", "orders", kept),
               removal("audit_copy_b", "orders", kept)
             ]
    end

    test "an override leaving out the partition key has no statements and says why" do
      run!(
        "CREATE TABLE hlth_find_state.events (id bigint NOT NULL, region text NOT NULL) " <>
          "PARTITION BY LIST (region)"
      )

      run!("CREATE UNIQUE INDEX events_key ON hlth_find_state.events (id, region)")

      run!(
        TriggerSQL.create_trigger("hlth_find_state.events", :default,
          primary_key: ["id", "region"]
        )
      )

      override!("hlth_find_state.events", ["id"])

      assert [%{details: details, message: message}] = findings("events")

      refute Map.has_key?(details, :statements)
      assert details.partition_key_missing == ["region"]

      assert message =~
               "The table is partitioned by region, so a unique index has to include it."
    end

    test "a duplicate without the canonical trigger carries no statements" do
      run!("CREATE TABLE hlth_find_state.orders (id bigserial PRIMARY KEY)")
      extra!("audit_copy_a", "orders")
      extra!("audit_copy_b", "orders")

      assert [%{details: details, message: message}] = findings("orders")

      # Removing both alone would stop recording, so SQL alone repairs nothing.
      refute Map.has_key?(details, :statements)

      assert String.ends_with?(
               message,
               "Fix: mix threadline.gen.triggers --tables hlth_find_state.orders, add " <>
                 guarded_drop("audit_copy_a", "orders") <>
                 " " <>
                 guarded_drop("audit_copy_b", "orders") <>
                 " to the end of def up in the migration it writes, then mix ecto.migrate."
             )
    end

    test "a doubled partition turns a switched-off copy on before the DROP" do
      run!(
        "CREATE TABLE hlth_find_state.events (id bigint NOT NULL, region text NOT NULL, " <>
          "PRIMARY KEY (id, region)) PARTITION BY LIST (region)"
      )

      run!(
        "CREATE TABLE hlth_find_state.events_eu PARTITION OF hlth_find_state.events " <>
          "FOR VALUES IN ('eu')"
      )

      run!(TriggerSQL.create_trigger("hlth_find_state.events"))
      run!(TriggerSQL.create_trigger("hlth_find_state.events_eu"))

      run!(
        "ALTER TABLE hlth_find_state.events_eu " <>
          "DISABLE TRIGGER threadline_audit_hlth_find_state_events"
      )

      assert [%{details: %{statements: statements}}] = findings("events_eu")

      copy = "threadline_audit_hlth_find_state_events"
      on = ~s("hlth_find_state"."events_eu")

      assert statements == [
               only_where(
                 "events_eu",
                 "tgname = '#{copy}' AND tgenabled = 'D'",
                 ~s(ALTER TABLE #{on} ENABLE TRIGGER "#{copy}";)
               ),
               removal("threadline_audit_hlth_find_state_events_eu", "events_eu", copy)
             ]
    end

    test "an override with no index carries the statements that build one" do
      override_without_index!(["user_id", "account_id"])

      assert [%{details: %{reason: :override_without_qualifying_index} = details}] =
               findings("memberships")

      table = ~s("hlth_find_state"."memberships")

      assert details.statements == [
               ~s(ALTER TABLE #{table} ALTER COLUMN "user_id" SET NOT NULL;),
               ~s(ALTER TABLE #{table} ALTER COLUMN "account_id" SET NOT NULL;),
               ~s|CREATE UNIQUE INDEX ON #{table} ("user_id", "account_id");|
             ]
    end

    test "an override naming a column the table lacks carries no statements" do
      override_without_index!(["account_id", "member_id"])

      assert [%{details: %{reason: :override_without_qualifying_index} = details}] =
               findings("memberships")

      refute Map.has_key?(details, :statements)
    end

    defp removal(name, table, kept) do
      only_where(
        table,
        "tgname = '#{kept}'\n               AND tgenabled IN ('O', 'A') AND tgtype & 29 = 29" <>
          "\n               AND tgqual IS NULL AND tgattr::text = ''" <>
          "\n               AND (tgenabled = 'A' OR NOT EXISTS (" <>
          "\n                     SELECT FROM pg_trigger other" <>
          "\n                     WHERE other.tgrelid = pg_trigger.tgrelid" <>
          "\n                       AND other.tgname = '#{name}'" <>
          "\n                       AND other.tgenabled IN ('R', 'A')))",
        ~s(DROP TRIGGER IF EXISTS "#{name}" ON "hlth_find_state"."#{table}";)
      )
    end

    # A statement that runs only on a database where `condition` holds.
    defp only_where(table, condition, statement) do
      """
      DO $threadline$ BEGIN
        IF EXISTS (SELECT FROM pg_trigger
                   WHERE tgrelid = to_regclass('"hlth_find_state"."#{table}"')
                     AND #{condition}) THEN
          #{statement}
        END IF;
      END $threadline$;\
      """
    end

    defp override_without_index!(columns) do
      previous = Application.fetch_env(:threadline, :trigger_capture)

      on_exit(fn ->
        case previous do
          {:ok, value} -> Application.put_env(:threadline, :trigger_capture, value)
          :error -> Application.delete_env(:threadline, :trigger_capture)
        end
      end)

      table = "#{@statements_schema}.memberships"
      run!("CREATE TABLE #{table} (account_id bigint NOT NULL, user_id bigint NOT NULL)")

      # Capture can only be installed while the index exists, so it goes after.
      run!("CREATE UNIQUE INDEX memberships_pair ON #{table} (account_id, user_id)")
      run!(TriggerSQL.create_trigger(table, :default, primary_key: ["account_id", "user_id"]))
      run!("DROP INDEX #{@statements_schema}.memberships_pair")

      Application.put_env(:threadline, :trigger_capture,
        tables: %{"#{@statements_schema}.memberships" => [primary_key: columns]}
      )
    end

    defp captured!(table) do
      run!("CREATE TABLE hlth_find_state.#{table} (id bigserial PRIMARY KEY)")
      run!(TriggerSQL.create_trigger("hlth_find_state.#{table}"))
    end

    defp extra!(name, table) do
      run!(
        "CREATE TRIGGER #{name} AFTER INSERT ON hlth_find_state.#{table} FOR EACH ROW " <>
          ~s|EXECUTE FUNCTION "threadline"."threadline_capture_changes"()|
      )
    end

    defp override!(table, columns) do
      previous = Application.fetch_env(:threadline, :trigger_capture)

      on_exit(fn ->
        case previous do
          {:ok, value} -> Application.put_env(:threadline, :trigger_capture, value)
          :error -> Application.delete_env(:threadline, :trigger_capture)
        end
      end)

      Application.put_env(:threadline, :trigger_capture,
        tables: %{table => [primary_key: columns]}
      )
    end

    defp findings(table) do
      [repo: @repo, schema: "hlth_find_state"]
      |> Health.trigger_findings()
      |> Enum.filter(&(&1.table == table))
    end

    defp run!(sql), do: SQL.query!(@repo, sql, [])
  end

  describe "the mix command in a message" do
    @message_schema "hlth_find_state"

    test "a name the generator accepts keeps each message byte for byte" do
      legacy!("msg_legacy")
      drifted!("msg_drift")
      doubled!("msg_dup", ["audit_copy", "threadline_audit_hlth_find_state_msg_dup"])
      shared!(["msg_a", "msg_b"])

      assert message("msg_legacy", :legacy_trigger_no_pk_args) ==
               "hlth_find_state.msg_legacy: the capture trigger " <>
                 ~s("threadline_audit_hlth_find_state_msg_legacy" ) <>
                 "was installed before primary keys were recorded (it has no trigger " <>
                 "arguments) and still records the id column. Fix: " <>
                 "mix threadline.gen.triggers --tables hlth_find_state.msg_legacy, " <>
                 "then mix ecto.migrate."

      assert message("msg_drift", :pk_drift) ==
               "hlth_find_state.msg_drift: the capture trigger " <>
                 ~s("threadline_audit_hlth_find_state_msg_drift" ) <>
                 "recorded key (b), but the expected key is (a). Fix: " <>
                 "mix threadline.gen.triggers --tables hlth_find_state.msg_drift, " <>
                 "then mix ecto.migrate."

      assert message("msg_dup", :duplicate_capture_trigger) ==
               "hlth_find_state.msg_dup: 2 Threadline capture triggers record every write " <>
                 "more than once (audit_copy, threadline_audit_hlth_find_state_msg_dup). " <>
                 ~s(Fix: DROP TRIGGER IF EXISTS "audit_copy" ON "hlth_find_state"."msg_dup";)

      assert message("msg_a", :shared_capture_function) ==
               "hlth_find_state.msg_a: its capture trigger's function " <>
                 "threadline.threadline_capture_changes_msg is also used by " <>
                 "hlth_find_state.msg_b; hlth_find_state.msg_a may now apply another " <>
                 "table's redaction rules. Fix: mix threadline.gen.triggers --tables " <>
                 "hlth_find_state.msg_a,hlth_find_state.msg_b, then mix ecto.migrate."
    end

    test "a trigger added by hand is removed by the migration the command writes" do
      legacy!("hand_legacy", "audit_copy")
      drifted!("hand_drift", "audit_copy")

      for {table, code} <- [hand_legacy: :legacy_trigger_no_pk_args, hand_drift: :pk_drift] do
        assert String.ends_with?(
                 message("#{table}", code),
                 "Fix: mix threadline.gen.triggers --tables hlth_find_state.#{table}, add " <>
                   guarded_drop("audit_copy", "#{table}") <>
                   " to the end of def up in the migration it writes, then mix ecto.migrate."
               )
      end
    end

    test "a trigger added by hand with its own function is fixed by hand" do
      sql!(
        "CREATE FUNCTION hlth_find_state.threadline_capture_changes_kept() RETURNS trigger " <>
          "LANGUAGE plpgsql AS $$ BEGIN RETURN NULL; END $$"
      )

      sql!("CREATE TABLE hlth_find_state.hand_own (id bigserial PRIMARY KEY)")

      trigger!(
        "audit_copy",
        "hand_own",
        "hlth_find_state.threadline_capture_changes_kept",
        ""
      )

      assert String.ends_with?(
               message("hand_own", :legacy_trigger_no_pk_args),
               "Fix this by hand: audit_copy uses another function, so removing it " <>
                 "could lose what it records."
             )
    end

    test "a shared function with a trigger added by hand is fixed by hand" do
      shared!(["msg_a", "msg_b"])
      trigger!("audit_copy", "msg_b", "threadline.threadline_capture_changes_msg", "'id'")

      assert String.ends_with?(
               message("msg_a", :shared_capture_function),
               "Fix: No command is shown: hlth_find_state.msg_b shares this capture " <>
                 "function and has triggers the command wouldn't replace, so fix it by " <>
                 "hand first."
             )

      assert String.ends_with?(
               message("msg_b", :shared_capture_function),
               "Fix: No command is shown: this table shares a capture function and has " <>
                 "triggers the command wouldn't replace, so fix it by hand."
             )
    end

    test "a name a shell would misread gets the instruction in words" do
      legacy!("odd-legacy")
      drifted!("odd-drift")
      doubled!("odd-dup", ["audit_copy_a", "audit_copy_b"])
      shared!(["odd-shared", "msg_b"])

      assert String.ends_with?(
               message("odd-legacy", :legacy_trigger_no_pk_args),
               "Fix: regenerate capture for this table, then mix ecto.migrate."
             )

      assert String.ends_with?(
               message("odd-drift", :pk_drift),
               "Fix: regenerate capture for this table, then mix ecto.migrate."
             )

      assert String.ends_with?(
               message("odd-dup", :duplicate_capture_trigger),
               "Fix: keep one of these triggers and remove the others in your own " <>
                 "migration; removing all of them stops recording."
             )

      # One unsafe name in a shared group withholds the command from every table.
      assert String.ends_with?(
               message("msg_b", :shared_capture_function),
               "Fix: regenerate capture for these tables in one migration, " <>
                 "then mix ecto.migrate."
             )

      # A name with no trigger of Threadline's own is fixed by hand, as its row
      # says.
      assert String.ends_with?(
               message("odd-shared", :shared_capture_function),
               "Fix this by hand: threadline_audit_msg uses another function, so " <>
                 "removing it could lose what it records."
             )

      for finding <- Health.trigger_findings(repo: @repo, schema: @message_schema) do
        refute finding.message =~ "mix threadline.gen.triggers"
      end
    end

    test "a table named like a Threadline table gets no command" do
      drifted!("audit_actions")

      assert String.ends_with?(
               message("audit_actions", :pk_drift),
               "Fix: regenerate capture for this table, then mix ecto.migrate."
             )
    end

    defp message(table, code) do
      [finding] =
        [repo: @repo, schema: @message_schema]
        |> Health.trigger_findings()
        |> Enum.filter(&(&1.table == table and &1.code == code))

      finding.message
    end

    defp legacy!(table, trigger \\ nil) do
      sql!(~s|CREATE TABLE hlth_find_state."#{table}" (id bigserial PRIMARY KEY)|)
      trigger!(trigger || generated_name(table), table, global_capture_function(), "")
    end

    defp drifted!(table, trigger \\ nil) do
      sql!(
        ~s|CREATE TABLE hlth_find_state."#{table}" | <>
          "(a int NOT NULL, b int NOT NULL, PRIMARY KEY (a))"
      )

      trigger!(trigger || generated_name(table), table, global_capture_function(), "'b'")
    end

    # The name `gen.triggers` gives the table's trigger. A table it refuses has
    # none, so any Threadline name stands in.
    defp generated_name(table) do
      if table =~ ~r/\A[A-Za-z_][A-Za-z0-9_]*\z/,
        do: "threadline_audit_hlth_find_state_#{table}",
        else: "threadline_audit_msg"
    end

    defp doubled!(table, triggers) do
      sql!(~s|CREATE TABLE hlth_find_state."#{table}" (id bigserial PRIMARY KEY)|)

      for name <- triggers do
        sql!(
          ~s|CREATE TRIGGER #{name} AFTER INSERT OR UPDATE OR DELETE ON | <>
            ~s|hlth_find_state."#{table}" FOR EACH ROW | <>
            "EXECUTE FUNCTION #{global_capture_function()}('id')"
        )
      end
    end

    # A capture function lives in the storage schema; anywhere else the row is
    # fixed by hand.
    defp shared!(tables) do
      function = "threadline.threadline_capture_changes_msg"
      on_exit(fn -> sql!("DROP FUNCTION IF EXISTS #{function}() CASCADE") end)

      sql!(
        "CREATE FUNCTION #{function}() RETURNS trigger " <>
          "LANGUAGE plpgsql AS $$ BEGIN RETURN NULL; END $$"
      )

      for table <- tables do
        sql!(~s|CREATE TABLE hlth_find_state."#{table}" (id bigserial PRIMARY KEY)|)
        trigger!(generated_name(table), table, function, "'id'")
      end
    end

    defp global_capture_function, do: ~s|"threadline"."threadline_capture_changes"|

    defp trigger!(name, table, function, args) do
      sql!(
        ~s|CREATE TRIGGER #{name} AFTER INSERT OR UPDATE OR DELETE ON | <>
          ~s|hlth_find_state."#{table}" FOR EACH ROW EXECUTE FUNCTION #{function}(#{args})|
      )
    end

    defp sql!(sql), do: SQL.query!(@repo, sql, [])
  end

  describe "shared_capture_function" do
    setup do
      for schema <- ["hlth_share", "hlth_share_x", "hlth_share_y"] do
        SQL.query!(@repo, "DROP SCHEMA IF EXISTS #{schema} CASCADE", [])
        SQL.query!(@repo, "CREATE SCHEMA #{schema}", [])
      end

      on_exit(fn ->
        for schema <- ["hlth_share", "hlth_share_x", "hlth_share_y"] do
          SQL.query!(@repo, "DROP SCHEMA IF EXISTS #{schema} CASCADE", [])
        end

        SQL.query!(
          @repo,
          "DROP FUNCTION IF EXISTS #{quote_ident(Naming.function_name("hlth_share.a"))}()",
          []
        )

        SQL.query!(
          @repo,
          "DROP FUNCTION IF EXISTS #{quote_ident(Naming.function_name("hlth_share.parted"))}()",
          []
        )

        SQL.query!(
          @repo,
          "DROP FUNCTION IF EXISTS #{quote_ident(Naming.function_name("hlth_share_x.a"))}()",
          []
        )
      end)

      :ok
    end

    defp quote_ident(name), do: ~s("threadline"."#{name}")

    test "a per-table function shared by two tables yields one finding per table naming both, and the same regenerate-all fix" do
      config = Application.fetch_env(:threadline, :trigger_capture)

      on_exit(fn ->
        case config do
          {:ok, value} -> Application.put_env(:threadline, :trigger_capture, value)
          :error -> Application.delete_env(:threadline, :trigger_capture)
        end
      end)

      Application.put_env(:threadline, :trigger_capture,
        tables: %{"hlth_share.a" => [mask: ["note"]]}
      )

      SQL.query!(@repo, "CREATE TABLE hlth_share.a (id bigserial PRIMARY KEY, note text)", [])
      SQL.query!(@repo, TriggerSQL.install_function_for_table("hlth_share.a", mask: ["note"]), [])
      SQL.query!(@repo, TriggerSQL.create_trigger("hlth_share.a", :per_table, []), [])

      SQL.query!(@repo, "CREATE TABLE hlth_share.b (id bigserial PRIMARY KEY)", [])
      fn_name = Naming.function_name("hlth_share.a")

      SQL.query!(
        @repo,
        LegacyTriggerSQL.v0_10_2_create_trigger(
          "hlth_share",
          "b",
          ~s|"threadline"."#{fn_name}"()|
        ),
        []
      )

      findings =
        Health.trigger_findings(repo: @repo, schema: "hlth_share")
        |> Enum.filter(&(&1.code == :shared_capture_function))

      assert length(findings) == 2

      for finding <- findings do
        assert finding.details.function == "threadline.#{fn_name}"
        assert finding.details.tables == ["hlth_share.a", "hlth_share.b"]
        assert finding.message =~ "mix threadline.gen.triggers --tables hlth_share.a,hlth_share.b"
      end

      SQL.query!(@repo, TriggerSQL.create_trigger("hlth_share.b"), [])

      remaining =
        Health.trigger_findings(repo: @repo, schema: "hlth_share")
        |> Enum.filter(&(&1.code == :shared_capture_function))

      assert remaining == []
    end

    test "two tables on the global default function are never reported as shared" do
      SQL.query!(@repo, "CREATE TABLE hlth_share.g1 (id bigserial PRIMARY KEY)", [])
      SQL.query!(@repo, TriggerSQL.create_trigger("hlth_share.g1"), [])
      SQL.query!(@repo, "CREATE TABLE hlth_share.g2 (id bigserial PRIMARY KEY)", [])
      SQL.query!(@repo, TriggerSQL.create_trigger("hlth_share.g2"), [])

      findings =
        Health.trigger_findings(repo: @repo, schema: "hlth_share")
        |> Enum.filter(&(&1.code == :shared_capture_function))

      assert findings == []
    end

    test "the shared-function check scans the whole catalog even when :schema narrows the return (D-02)" do
      SQL.query!(@repo, "CREATE TABLE hlth_share_x.a (id bigserial PRIMARY KEY, note text)", [])

      SQL.query!(
        @repo,
        TriggerSQL.install_function_for_table("hlth_share_x.a", mask: ["note"]),
        []
      )

      SQL.query!(@repo, TriggerSQL.create_trigger("hlth_share_x.a", :per_table, []), [])

      SQL.query!(@repo, "CREATE TABLE hlth_share_y.b (id bigserial PRIMARY KEY)", [])
      fn_name = Naming.function_name("hlth_share_x.a")

      SQL.query!(
        @repo,
        LegacyTriggerSQL.v0_10_2_create_trigger(
          "hlth_share_y",
          "b",
          ~s|"threadline"."#{fn_name}"()|
        ),
        []
      )

      assert [%Finding{code: :shared_capture_function} = finding] =
               Health.trigger_findings(repo: @repo, schema: "hlth_share_x")

      assert finding.table == "a"
      assert finding.message =~ "hlth_share_y.b"
    end

    test "a partitioned table's own per-table function is never reported as shared with its partitions" do
      SQL.query!(
        @repo,
        "CREATE TABLE hlth_share.parted (id bigint, k int, note text, PRIMARY KEY (id, k)) PARTITION BY LIST (k)",
        []
      )

      SQL.query!(
        @repo,
        "CREATE TABLE hlth_share.parted_1 PARTITION OF hlth_share.parted FOR VALUES IN (1)",
        []
      )

      SQL.query!(
        @repo,
        "CREATE TABLE hlth_share.parted_2 PARTITION OF hlth_share.parted FOR VALUES IN (2)",
        []
      )

      SQL.query!(
        @repo,
        TriggerSQL.install_function_for_table("hlth_share.parted", mask: ["note"]),
        []
      )

      SQL.query!(@repo, TriggerSQL.create_trigger("hlth_share.parted", :per_table, []), [])

      findings =
        Health.trigger_findings(repo: @repo, schema: "hlth_share")
        |> Enum.filter(&(&1.table == "parted"))

      assert findings == []
    end
  end

  describe "capture_trigger_incomplete" do
    setup do
      table = "hlth_find_state.partial_t"
      query!("CREATE TABLE #{table} (id bigint PRIMARY KEY, note text)")

      {:ok, table: table, name: "threadline_audit_hlth_find_state_partial_t"}
    end

    defp partial_trigger(name, table, events, level \\ "ROW", condition \\ "") do
      query!(
        "CREATE TRIGGER #{name} AFTER #{events} ON #{table} FOR EACH #{level} #{condition} " <>
          "EXECUTE FUNCTION " <>
          "#{Threadline.StorageSchema.function("threadline_capture_changes")}('id')"
      )
    end

    test "flags a trigger that skips operations, and says to replace it by hand", context do
      partial_trigger(context.name, context.table, "INSERT")

      assert [%Finding{code: :capture_trigger_incomplete, severity: :error} = finding] =
               Health.trigger_findings(repo: @repo, schema: "hlth_find_state")

      assert finding.details.operations == ["insert"]
      assert finding.message =~ "it doesn't run on update or delete"
      assert finding.message =~ "Fix this by hand: #{context.name} differs"
      refute finding.message =~ "mix threadline.gen.triggers"
      refute Map.has_key?(finding.details, :statements)
    end

    test "flags a column list, a WHEN condition and a statement-level trigger", context do
      for {events, level, condition, key, sentence} <- [
            {"INSERT OR UPDATE OF note OR DELETE", "ROW", "", :column_list, "listed columns"},
            {"INSERT", "ROW", "WHEN (false)", :condition, "WHEN condition"},
            {"INSERT OR UPDATE OR DELETE", "STATEMENT", "", :per_row, "once per statement"}
          ] do
        partial_trigger(context.name, context.table, events, level, condition)

        assert [%Finding{code: :capture_trigger_incomplete} = finding] =
                 Health.trigger_findings(repo: @repo, schema: "hlth_find_state")

        assert finding.details[key] == (key != :per_row)
        assert finding.message =~ sentence

        query!("DROP TRIGGER #{context.name} ON #{context.table}")
      end
    end

    test "a trigger under an older name is replaced by the command", context do
      partial_trigger("threadline_audit_partial_t_old", context.table, "INSERT")

      assert [%Finding{code: :capture_trigger_incomplete} = finding] =
               Health.trigger_findings(repo: @repo, schema: "hlth_find_state")

      assert finding.message =~ "mix threadline.gen.triggers --tables hlth_find_state.partial_t"
      assert finding.message =~ ~s|DROP TRIGGER IF EXISTS "threadline_audit_partial_t_old"|
    end

    test "keeps a duplicate's DROP out of reach while the kept trigger is altered", context do
      partial_trigger(context.name, context.table, "INSERT")
      partial_trigger("audit_copy", context.table, "INSERT OR UPDATE OR DELETE")

      assert [duplicate] =
               for(
                 %{code: :duplicate_capture_trigger} = finding <-
                   Health.trigger_findings(repo: @repo, schema: "hlth_find_state"),
                 do: finding
               )

      refute Map.has_key?(duplicate.details, :statements)
      refute duplicate.message =~ "DROP TRIGGER"
      assert duplicate.message =~ "Fix this by hand: #{context.name} differs"
    end

    test "is silent when another Threadline trigger records everything", context do
      partial_trigger("threadline_audit_partial_t_old", context.table, "INSERT")
      query!(TriggerSQL.create_trigger(context.table))

      codes =
        for finding <- Health.trigger_findings(repo: @repo, schema: "hlth_find_state"),
            do: finding.code

      assert codes == [:duplicate_capture_trigger]
    end

    test "does not flag what any generator option or earlier release writes", context do
      options = [store_changed_from: true, except_columns: ["note"], exclude: ["note"]]
      query!(TriggerSQL.install_function_for_table(context.table, options))
      query!(TriggerSQL.create_trigger(context.table, :per_table))

      query!("CREATE TABLE hlth_find_state.older_t (id bigint PRIMARY KEY)")
      global = Threadline.StorageSchema.function("threadline_capture_changes") <> "()"
      query!(LegacyTriggerSQL.v0_10_2_create_trigger("hlth_find_state", "older_t", global))

      codes =
        for finding <- Health.trigger_findings(repo: @repo, schema: "hlth_find_state"),
            do: finding.code

      assert codes == [:legacy_trigger_no_pk_args]

      query!("DROP TABLE #{context.table}")

      query!(
        "DROP FUNCTION " <>
          Threadline.StorageSchema.function(
            Naming.function_name(%{schema: "hlth_find_state", table: "partial_t"})
          ) <> "()"
      )
    end
  end

  describe "the columns a capture function hides" do
    @placeholder "it's [hidden]; really"

    test "are read from every body this and earlier releases write" do
      schema = Threadline.StorageSchema.get()
      redaction = [mask: ["note", "email"], exclude: ["secret"], mask_placeholder: @placeholder]

      bodies = [
        {TriggerSQL.install_function(), []},
        {TriggerSQL.install_function(redaction), ["secret", "note", "email"]},
        {TriggerSQL.install_function_for_table("orders", [store_changed_from: true] ++ redaction),
         ["secret", "note", "email"]},
        {TriggerSQL.install_function_for_table("orders",
           store_changed_from: true,
           except_columns: ["note"]
         ), []},
        {LegacyTriggerSQL.v0_10_2_install_function(~s|"#{schema}"."f"|, schema), []},
        {LegacyTriggerSQL.v0_10_2_install_function_for_table("f", schema, redaction),
         ["secret", "note", "email"]},
        {LegacyTriggerSQL.v0_10_2_install_function_for_table("f", schema,
           store_changed_from: true
         ), []}
      ]

      for {body, hidden} <- bodies do
        read = CaptureFunction.redacted_columns(body)

        assert is_list(read), body
        assert Enum.sort(read) == Enum.sort(hidden), body
      end
    end

    test "are unknown for a body shaped by hand" do
      body = TriggerSQL.install_function_for_table("orders", mask: ["note"])

      # A body that only returns does nothing, so it hides nothing. One that does
      # more could record through another function.
      assert CaptureFunction.redacted_columns("BEGIN RETURN NEW; END") == []
      assert CaptureFunction.redacted_columns("\nBEGIN\n  RETURN NULL;\nEND;\n") == []

      delegating = "BEGIN PERFORM record_elsewhere(); RETURN NULL; END"
      assert CaptureFunction.redacted_columns(delegating) == :unknown

      for edited <- [
            String.replace(
              body,
              ~r/v_data_after \|\| jsonb_build_object\([^\n]*\);/,
              "NULL::jsonb;"
            ),
            String.replace(body, ~r/v_data_after\s*:= NULL;/, "v_data_after := v_row - 'note';")
          ] do
        assert edited != body
        assert CaptureFunction.redacted_columns(edited) == :unknown, edited
      end
    end
  end

  defp query!(sql), do: SQL.query!(@repo, sql, [])
end
