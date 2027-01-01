defmodule Threadline.Policy.RedactionPresenterCatalogTest do
  use Threadline.DataCase

  alias Threadline.Capture.TriggerSQL
  alias Threadline.Policy.RedactionPresenter

  @repo Threadline.Test.Repo
  @table "threadline_redaction_presenter_users"

  setup_all do
    @repo.query!("DROP TABLE IF EXISTS #{@table}")

    @repo.query!("""
    CREATE TABLE #{@table} (
      id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
      email text NOT NULL,
      password_hash text NOT NULL,
      display_name text NOT NULL DEFAULT ''
    )
    """)

    on_exit(fn ->
      @repo.query!(TriggerSQL.drop_trigger(@table))
      @repo.query!(TriggerSQL.drop_function_for_table(@table))
      @repo.query!("DROP TABLE IF EXISTS #{@table}")
    end)

    :ok
  end

  setup do
    original = Application.get_env(:threadline, :trigger_capture)

    Application.put_env(:threadline, :trigger_capture,
      tables: %{
        @table => [
          exclude: ["password_hash"],
          mask: ["email"],
          mask_placeholder: "[REDACTED]"
        ]
      }
    )

    @repo.query!(TriggerSQL.drop_trigger(@table))
    @repo.query!(TriggerSQL.drop_function_for_table(@table))

    sql =
      TriggerSQL.install_function_for_table(@table,
        exclude: ["password_hash"],
        mask: ["email"],
        mask_placeholder: "[REDACTED]",
        store_changed_from: true
      )

    @repo.query!(sql)
    @repo.query!(TriggerSQL.create_trigger(@table, :per_table))

    on_exit(fn ->
      @repo.query!(TriggerSQL.drop_trigger(@table))
      @repo.query!(TriggerSQL.drop_function_for_table(@table))

      if is_nil(original) do
        Application.delete_env(:threadline, :trigger_capture)
      else
        Application.put_env(:threadline, :trigger_capture, original)
      end
    end)

    :ok
  end

  test "reads deployed trigger SQL from pg_proc and matches Threadline-generated redaction" do
    report = RedactionPresenter.build(repo: @repo, schema: "public")
    row = Enum.find(report.tables, &(&1.table == @table))

    assert %{table: @table, status: :config_matches_deployed} = row
    assert row.configured.exclude == ["password_hash"]
    assert row.configured.mask == ["email"]
    assert row.deployed.exclude == ["password_hash"]
    assert row.deployed.mask == ["email"]
    assert row.deployed.mask_placeholder == "[REDACTED]"
  end
end

defmodule Threadline.Policy.RedactionRerunHintTest do
  @moduledoc """
  A row that does not match says to rerun `mix threadline.gen.triggers` only
  where that plain command is what the table's Coverage row offers. Elsewhere it
  says what the row and the finding messages say.
  """

  use Threadline.DataCase

  alias Ecto.Adapters.SQL
  alias Threadline.Capture.{Naming, TriggerSQL}
  alias Threadline.Policy.RedactionPresenter

  @repo Threadline.Test.Repo
  @schema "redaction_hint"
  @table "redaction_hint.orders"

  @drift "Configured redaction does not match deployed trigger SQL."
  @plain "#{@drift} Rerun `mix threadline.gen.triggers` and apply the migration."

  setup do
    config = Application.fetch_env(:threadline, :trigger_capture)
    Application.delete_env(:threadline, :trigger_capture)
    reset!()

    on_exit(fn ->
      case config do
        {:ok, value} -> Application.put_env(:threadline, :trigger_capture, value)
        :error -> Application.delete_env(:threadline, :trigger_capture)
      end

      reset!()
    end)

    query!("CREATE SCHEMA #{@schema}")
    table!("orders")
    :ok
  end

  test "a column config stopped listing is named, and no rerun is advised" do
    per_table!("orders", mask: ["note"])

    expected =
      "#{@drift} Fix: First add note to mask: or exclude: for #{@table} in " <>
        ":trigger_capture and restart your app, or the command would store it unmasked."

    # With an entry that lists nothing, and with no entry at all.
    for config <- [%{@table => []}, %{}] do
      configure(config)

      assert hint("orders") == expected

      assert [^expected] =
               for({_status, rows} <- report().grouped, row <- rows, do: row.hint)
    end

    configure(%{@table => [mask: ["note"], mask_placeholder: "[GONE]"]})
    assert hint("orders") == @plain
  end

  test "a column hidden through another table's function is named" do
    table!("accounts")
    per_table!("accounts", mask: ["note"])
    hand_trigger!(canonical("orders"), "orders", function_of("accounts"))
    configure(%{"#{@schema}.accounts" => [mask: ["note"]]})

    assert hint("orders") =~ "First add note to mask: or exclude: for #{@table} in "
    refute hint("orders") =~ "Rerun"
  end

  test "a function edited by hand is not rerun over" do
    per_table!("orders", mask: ["note"])

    edited =
      Regex.replace(
        ~r/v_data_after \|\| jsonb_build_object\([^\n]*\);/,
        TriggerSQL.install_function_for_table(@table, mask: ["note"]),
        "v_data_after #- '{note}';"
      )

    query!(edited)
    configure(%{@table => [mask: ["note"]]})

    assert hint("orders") =~
             "No command is shown: the capture function of #{@table} was edited by hand"

    refute hint("orders") =~ "Rerun"
  end

  test "a plain rerun keeps the plain hint" do
    query!(TriggerSQL.create_trigger(@table))
    configure(%{@table => [mask: ["note"]]})

    assert hint("orders") == @plain
  end

  test "a plain rerun of a table recording before-values carries the row's reminder" do
    per_table!("orders", store_changed_from: true)
    configure(%{@table => [mask: ["note"], store_changed_from: true]})

    assert hint("orders") ==
             @plain <>
               " Add --except-columns to the command if you used it before, so the same " <>
               "columns stay out of before-values."
  end

  test "a second trigger's removal comes with the command" do
    query!(TriggerSQL.create_trigger(@table))
    hand_trigger!("audit_copy", "orders", global())
    configure(%{@table => [mask: ["note"]]})

    assert hint("orders") =~
             "#{@drift} Fix: mix threadline.gen.triggers --tables #{@table}, add "

    assert hint("orders") =~ ~s|DROP TRIGGER IF EXISTS "audit_copy"|
  end

  test "capture that runs during replication keeps running after the command" do
    query!(TriggerSQL.create_trigger(@table))
    query!("ALTER TABLE #{@table} ENABLE ALWAYS TRIGGER #{canonical("orders")}")
    configure(%{@table => [mask: ["note"]]})

    assert hint("orders") =~ "ENABLE ALWAYS TRIGGER"
    assert hint("orders") =~ " to the end of def up in the migration it writes"
  end

  test "a partition with its own capture is not to be generated again" do
    query!(
      "CREATE TABLE #{@schema}.events (id bigint NOT NULL, region text NOT NULL, note text, " <>
        "PRIMARY KEY (id, region)) PARTITION BY LIST (region)"
    )

    query!(
      "CREATE TABLE #{@schema}.events_eu PARTITION OF #{@schema}.events FOR VALUES IN ('eu')"
    )

    query!(TriggerSQL.create_trigger("#{@schema}.events"))
    query!(TriggerSQL.create_trigger("#{@schema}.events_eu"))

    assert hint("events_eu") ==
             "Could not inspect deployed trigger SQL. Do not assume capture is aligned. " <>
               "This partition has its own capture on top of its parent's, so do not " <>
               "generate capture for it again. Its Coverage row says how to fix it."
  end

  # A partition records through the copy of its parent's trigger, so its hint
  # never says to add capture or to rerun the generator.
  test "a partition under a masked table points at the table above" do
    events!()
    per_table!("events", mask: ["note"])

    # The parent's mask is still configured.
    configure(%{"#{@schema}.events" => [mask: ["note"]]})

    assert hint("events") == "Configured redaction matches deployed trigger redaction."
    assert hint("events_eu") == through_events()

    # The mask was dropped from config: only the parent's row may offer a change.
    configure(%{})

    assert hint("events") ==
             "#{@drift} Fix: First add note to mask: or exclude: for #{@schema}.events in " <>
               ":trigger_capture and restart your app, or the command would store it unmasked."

    assert hint("events_eu") == through_events()
  end

  test "rules configured on a partition alone point at the table above" do
    events!()
    query!(TriggerSQL.create_trigger("#{@schema}.events"))
    configure(%{"#{@schema}.events_eu" => [mask: ["note"]]})

    assert hint("events_eu") == through_events()
  end

  test "a partition two levels down names the captured table" do
    events!()

    query!(
      "CREATE TABLE #{@schema}.events_us PARTITION OF #{@schema}.events FOR VALUES IN ('us') " <>
        "PARTITION BY RANGE (id)"
    )

    query!(
      "CREATE TABLE #{@schema}.events_us_1 PARTITION OF #{@schema}.events_us " <>
        "FOR VALUES FROM (0) TO (1000)"
    )

    per_table!("events", mask: ["note"])
    configure(%{})

    assert hint("events_us") == through_events()
    assert hint("events_us_1") == through_events()
  end

  test "a partition with a hand-added trigger beside the copy is not to be generated again" do
    events!()
    query!(TriggerSQL.create_trigger("#{@schema}.events"))
    hand_trigger!("audit_copy", "events_eu", global())
    configure(%{"#{@schema}.events_eu" => [mask: ["note"]]})

    assert hint("events_eu") ==
             "#{@drift} This partition has its own capture on top of its parent's, so do not " <>
               "generate capture for it again. Its Coverage row says how to fix it."
  end

  test "a configured table the database doesn't have is not to be rerun for" do
    configure(%{"#{@schema}.ghosts" => [mask: ["note"]]})

    assert hint("ghosts") ==
             "#{@drift} This table isn’t in the database. Remove it from the redaction " <>
               "settings, or correct its name."

    refute hint("ghosts") =~ "gen.triggers"
    # The grouped rows the page draws say the same.
    assert [hint("ghosts")] == for({_status, rows} <- report().grouped, row <- rows, do: row.hint)
  end

  defp report, do: RedactionPresenter.build(repo: @repo, schema: @schema)

  defp hint(table) do
    row = Enum.find(report().tables, &(&1.table == "#{@schema}.#{table}"))
    row.hint
  end

  defp configure(tables), do: Application.put_env(:threadline, :trigger_capture, tables: tables)

  # A partitioned `events` with its `eu` partition.
  defp events! do
    query!(
      "CREATE TABLE #{@schema}.events (id bigint NOT NULL, region text NOT NULL, note text, " <>
        "PRIMARY KEY (id, region)) PARTITION BY LIST (region)"
    )

    query!(
      "CREATE TABLE #{@schema}.events_eu PARTITION OF #{@schema}.events FOR VALUES IN ('eu')"
    )
  end

  defp through_events do
    "#{@drift} Fix: This partition records through the capture of #{@schema}.events, so only " <>
      "that table's redaction rules apply here. Follow that table's row."
  end

  defp table!(table) do
    query!("CREATE TABLE #{@schema}.#{table} (id bigint PRIMARY KEY, region text, note text)")
  end

  defp per_table!(table, options) do
    query!(TriggerSQL.install_function_for_table("#{@schema}.#{table}", options))
    query!(TriggerSQL.create_trigger("#{@schema}.#{table}", :per_table))
  end

  defp hand_trigger!(name, table, function) do
    query!(
      "CREATE TRIGGER #{name} AFTER INSERT OR UPDATE OR DELETE ON #{@schema}.#{table} " <>
        "FOR EACH ROW EXECUTE FUNCTION #{function}()"
    )
  end

  defp canonical(table), do: Naming.trigger_name(%{schema: @schema, table: table})
  defp global, do: Threadline.StorageSchema.function("threadline_capture_changes")

  defp function_of(table),
    do: Threadline.StorageSchema.function(Naming.function_name("#{@schema}.#{table}"))

  defp reset! do
    query!("DROP SCHEMA IF EXISTS #{@schema} CASCADE")

    query!("""
    DO $reset$
    DECLARE f regprocedure;
    BEGIN
      FOR f IN
        SELECT p.oid::regprocedure FROM pg_proc p
        JOIN pg_namespace n ON n.oid = p.pronamespace
        WHERE n.nspname = 'threadline'
          AND p.proname LIKE 'threadline\\_capture\\_changes\\_redaction\\_hint%' ESCAPE '\\'
      LOOP
        EXECUTE format('DROP FUNCTION %s CASCADE', f);
      END LOOP;
    END $reset$
    """)
  end

  defp query!(sql), do: SQL.query!(@repo, sql, [])
end
