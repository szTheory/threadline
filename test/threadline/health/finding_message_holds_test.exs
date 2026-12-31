defmodule Threadline.Health.FindingMessageHoldsTest do
  @moduledoc """
  A finding message offers `mix threadline.gen.triggers` only where the Coverage
  row for the same table shows it, and otherwise says what the row says. Each
  case builds one trigger setup, reads the row the page would render and the
  messages for the same table, and holds them to the same answer.
  """

  use Threadline.DataCase

  alias Ecto.Adapters.SQL
  alias Threadline.Capture.{Naming, TriggerSQL}
  alias Threadline.Health
  alias Threadline.Health.{CaptureDecision, CaptureSetup, FixSQL, TriggerCatalog, Verdict}
  alias Threadline.OperatorSurface.Coverage.Remediation
  alias Threadline.Test.LegacyTriggerSQL

  @repo Threadline.Test.Repo
  @schema "msg_holds"
  @generate "mix threadline.gen.triggers"

  # The codes whose message is where a command would be.
  @command_codes [
    :pk_drift,
    :legacy_trigger_no_pk_args,
    :capture_trigger_incomplete,
    :shared_capture_function
  ]

  # One case for every hold: {kind, the row's table, the tables its command
  # would generate, the sentence row and message both say}. The last test holds
  # this list to `CaptureSetup`'s type.
  @holds [
    {:shared, "accounts", ["accounts", "orders"],
     "No command is shown: msg_holds.orders shares this capture function and has triggers " <>
       "the command wouldn't replace, so fix it by hand first."},
    {:function_in_use, "accounts", ["accounts"],
     "No command is shown: a trigger on another table also uses the capture function of " <>
       "msg_holds.accounts, so fix that by hand first."},
    {:before_values, "orders", ["orders"],
     "First set store_changed_from: true for msg_holds.orders in :trigger_capture and " <>
       "restart your app, or the command would stop recording before-values."},
    {:missing_column, "orders", ["orders"],
     "First remove the columns msg_holds.orders doesn't have from its mask: or exclude: " <>
       "entry in :trigger_capture and restart your app."},
    {:redacted_key, "orders", ["orders"],
     "First remove the key column of msg_holds.orders from its mask: or exclude: entry in " <>
       ":trigger_capture and restart your app."},
    {:key_type, "orders", ["orders"],
     "No command is shown: Threadline can't use key column ref of msg_holds.orders, whose " <>
       "type it doesn't support. Add capture with your own migration."},
    {:unmasked, "orders", ["orders"],
     "First add note to mask: or exclude: for msg_holds.orders in :trigger_capture and " <>
       "restart your app, or the command would store it unmasked."},
    {:masked_key, "orders", ["orders"],
     "No command is shown: capture hides region, now a key column of msg_holds.orders. " <>
       "Change it in your own migration."},
    {:custom_function, "orders", ["orders"],
     "No command is shown: the capture function of msg_holds.orders was edited by hand, " <>
       "and the command would replace it. Change it in your own migration."}
  ]

  # The same for every by-hand reason: {kind, the row's table, the row's
  # sentence, what the message adds}.
  @by_hand [
    {:altered, "orders",
     "Fix this by hand: threadline_audit_msg_holds_orders differs from the trigger " <>
       "Threadline creates.", " Replace it in your own migration."},
    {:function, "orders",
     "Fix this by hand: audit_copy uses another function, so removing it could lose what " <>
       "it records.", ""},
    {:beside_partitions, "events",
     "Fix this by hand: removing audit_copy would also remove it from the partitions, " <>
       "where it may still be needed.", ""},
    {:levels, "events_eu",
     "Fix this by hand: capture here overlaps with msg_holds.events above, so a change " <>
       "could lose records or double them. Keep it at one level.", ""},
    {:partition_first, "events",
     "Fix partition msg_holds.events_eu first: it has its own capture, so a fix here could " <>
       "lose records or double them.", ""}
  ]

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
    :ok
  end

  for {kind, table, command_tables, sentence} <- @holds do
    test "no command while #{kind} holds it, as on the row" do
      build(unquote(kind))

      assert unquote(kind) in hold_kinds(unquote(command_tables))
      assert_no_command(unquote(table), unquote(sentence))
    end
  end

  for {kind, table, sentence, advice} <- @by_hand do
    test "no command where #{kind} leaves it to hand, as on the row" do
      build(unquote(kind))

      assert unquote(kind) == by_hand_kind(unquote(table))
      assert page_says?(row(unquote(table)), unquote(sentence))
      assert row(unquote(table)).commands == []

      messages = messages(unquote(table))
      assert Enum.any?(messages, &(&1 =~ unquote(sentence <> advice)))
      for message <- messages, do: refute(message =~ @generate)
    end
  end

  test "a table partitioned by an expression is sent to a migration of its own" do
    query!(
      "CREATE TABLE #{@schema}.events (id bigint NOT NULL, region text NOT NULL DEFAULT 'eu', " <>
        "note text) PARTITION BY LIST ((lower(region)))"
    )

    old_trigger!("events")

    assert_no_command(
      "events",
      "This table is partitioned by an expression, so it can have no primary key. " <>
        "Add capture with your own migration."
    )
  end

  test "a shared function waits for a partition with capture at two levels" do
    table!("accounts")
    per_table!("accounts", mask: ["note"])
    configure(%{"accounts" => [mask: ["note"]]})
    partitioned!("events")
    query!(TriggerSQL.create_trigger("#{@schema}.events"))
    hand_trigger!("audit_copy", "events_eu", function_of("accounts"))

    sentence = "No command is shown yet: fix msg_holds.events_eu first. Its row says how."

    page = row("accounts")
    assert page.commands == []
    assert sentence in page.steps

    assert [message] = messages("accounts")
    assert String.ends_with?(message, " Fix: " <> sentence)
  end

  test "a borrowed function's rules are kept until config names them for the borrowing table" do
    table!("accounts")
    per_table!("accounts", mask: ["note"])
    configure(%{"accounts" => [mask: ["note"]]})
    table!("orders")
    hand_trigger!(canonical("orders"), "orders", function_of("accounts"))

    # One command regenerates both, and config says nothing about `orders`.
    sentence =
      "First add note to mask: or exclude: for msg_holds.orders in :trigger_capture and " <>
        "restart your app, or the command would store it unmasked."

    assert_no_command("accounts", sentence)
    assert_no_command("orders", sentence)

    configure(%{"accounts" => [mask: ["note"]], "orders" => [mask: ["note"]]})

    command = "#{@generate} --tables #{@schema}.accounts,#{@schema}.orders"

    for table <- ["accounts", "orders"] do
      assert row(table).commands == [command]
      assert [_ | _] = messages = messages(table)
      for message <- messages, do: assert(message =~ " Fix: #{command}")
    end
  end

  test "a command comes with the reminder the row shows under it" do
    table!("orders")
    per_table!("orders", store_changed_from: true)
    configure(%{"orders" => [store_changed_from: true]})
    move_key!("orders")

    reminder =
      "Add --except-columns to the command if you used it before, so the same columns " <>
        "stay out of before-values."

    command = "#{@generate} --tables #{@schema}.orders"
    page = row("orders")
    assert page.commands == [command]
    assert reminder in page.steps

    assert [message] = messages("orders")
    assert String.ends_with?(message, " Fix: #{command}, then mix ecto.migrate. " <> reminder)
  end

  test "a command that needs another table of the migration fixed says so first" do
    table!("accounts")
    per_table!("accounts", mask: ["note"])
    configure(%{"accounts" => [mask: ["note"]], "orders" => [mask: ["note"]]})
    table!("orders")
    hand_trigger!(canonical("orders"), "orders", function_of("accounts"))
    query!("ALTER TABLE #{@schema}.orders DROP CONSTRAINT orders_pkey")

    first = "Fix msg_holds.orders too before you run this. Its row says how."
    command = "#{@generate} --tables #{@schema}.accounts,#{@schema}.orders"
    page = row("accounts")
    assert page.commands == [command]
    assert first in page.steps

    assert [message] = messages("accounts")

    assert String.ends_with?(
             message,
             " #{first} After that, run #{command}, then mix ecto.migrate."
           )
  end

  test "a shared fix keeps capture running during replication, as the row's does" do
    table!("accounts")
    per_table!("accounts", mask: ["note"])
    configure(%{"accounts" => [mask: ["note"]], "orders" => [mask: ["note"]]})
    table!("orders")
    hand_trigger!(canonical("orders"), "orders", function_of("accounts"))
    query!("ALTER TABLE #{@schema}.orders ENABLE ALWAYS TRIGGER #{canonical("orders")}")

    always = ~s|ALTER TABLE "#{@schema}"."orders" ENABLE ALWAYS TRIGGER "#{canonical("orders")}";|
    page = row("accounts")
    assert Enum.any?(page.migrations, &(&1 =~ always))

    assert [message] = messages("accounts")
    assert message =~ always <> " to the end of def up in the migration it writes"
  end

  # One case for each message that offers a command beside a second trigger:
  # the message removes what the row's migration removes, in the same words.
  for {code, setup} <- [
        pk_drift: :drifted,
        legacy_trigger_no_pk_args: :legacy,
        capture_trigger_incomplete: :old_name
      ] do
    test "a #{code} message removes the trigger added beside capture, as the row does" do
      removed = beside(unquote(setup))
      page = row("orders")
      assert [command] = page.commands

      assert [message] =
               for(%{code: unquote(code)} = f <- findings("orders"), do: f.message)

      assert message =~ " Fix: #{command}, add "

      for name <- removed do
        statement = FixSQL.drop_beside(@schema, "orders", name, canonical("orders"))

        assert message =~ FixSQL.one_line(statement)
        assert Enum.any?(page.migrations, &(&1 =~ statement))
      end
    end
  end

  test "a disabled trigger beside a second one is turned on and the second removed" do
    table!("orders")
    query!(TriggerSQL.create_trigger("#{@schema}.orders"))
    hand_trigger!("audit_copy", "orders", global())
    query!("ALTER TABLE #{@schema}.orders DISABLE TRIGGER #{canonical("orders")}")

    disabled = Enum.find(findings("orders"), &(&1.code == :capture_trigger_disabled))

    assert String.ends_with?(
             disabled.message,
             ~s| Fix: ALTER TABLE "#{@schema}"."orders" ENABLE TRIGGER "#{canonical("orders")}"; | <>
               ~s|DROP TRIGGER IF EXISTS "audit_copy" ON "#{@schema}"."orders";|
           )

    # The details keep the one statement that turns the trigger on.
    assert [statement] = disabled.details.statements
    assert statement =~ "ENABLE"
  end

  test "a disabled trigger beside another, with none of Threadline's name, says the command" do
    table!("orders")
    hand_trigger!("audit_copy", "orders", global())
    hand_trigger!("audit_copy_b", "orders", global())
    query!("ALTER TABLE #{@schema}.orders DISABLE TRIGGER audit_copy")

    disabled = Enum.find(findings("orders"), &(&1.code == :capture_trigger_disabled))

    assert disabled.message =~ " Fix: #{@generate} --tables #{@schema}.orders, add "
    refute disabled.message =~ "ENABLE TRIGGER \"audit_copy\""

    for name <- ["audit_copy", "audit_copy_b"] do
      statement = FixSQL.drop_beside(@schema, "orders", name, canonical("orders"))
      assert disabled.message =~ FixSQL.one_line(statement)
    end
  end

  test "with every trigger off and the command held, only the first is turned on" do
    table!("orders")
    hand_trigger!("audit_copy", "orders", global())
    hand_trigger!("audit_copy_b", "orders", global())
    query!("ALTER TABLE #{@schema}.orders DISABLE TRIGGER audit_copy")
    query!("ALTER TABLE #{@schema}.orders DISABLE TRIGGER audit_copy_b")
    configure(%{"orders" => [mask: ["gone"]]})

    # Both turned on would record every write twice.
    enable = ~s| Fix: ALTER TABLE "#{@schema}"."orders" ENABLE TRIGGER "audit_copy";|
    assert [first, second] = Enum.sort_by(disabled_messages("orders"), &(&1 =~ "audit_copy_b"))
    assert String.ends_with?(first, enable)
    assert second =~ "First remove the columns msg_holds.orders doesn't have"
    refute second =~ "ENABLE"

    # Beside one that fires, turning the other on would record twice.
    query!("ALTER TABLE #{@schema}.orders ENABLE TRIGGER audit_copy_b")

    assert [message] = disabled_messages("orders")
    assert message =~ "First remove the columns msg_holds.orders doesn't have"
    refute message =~ "ENABLE"
  end

  test "a statement put on one line keeps what is quoted as it is" do
    statement = "DO $t$ BEGIN\n  DROP TRIGGER \"a\n  b\" ON t WHERE x = '  y\n z';\nEND $t$;"

    assert FixSQL.one_line(statement) ==
             "DO $t$ BEGIN DROP TRIGGER \"a\n  b\" ON t WHERE x = '  y\n z'; END $t$;"
  end

  test "a table with no key is told to add one before the command for its old trigger" do
    table!("orders", "id bigint NOT NULL")
    hand_trigger!("threadline_audit_orders", "orders", global(), "INSERT")

    first =
      "First add a primary key, or name a unique index as primary_key: in :trigger_capture " <>
        "and restart your app."

    assert first in row("orders").steps

    assert [incomplete] =
             Enum.filter(findings("orders"), &(&1.code == :capture_trigger_incomplete))

    refute incomplete.message =~ @generate <> " --tables #{@schema}.orders, then"
  end

  test "an override with no index to stand on gets the index, and no command" do
    table!("orders", "id bigint NOT NULL")
    configure(%{"orders" => [primary_key: ["id"]]})
    old_trigger!("orders")

    page = row("orders")
    [index] = Enum.filter(page.sql, &(&1 =~ "CREATE UNIQUE INDEX"))

    assert [%{code: :pk_drift, message: message}] = findings("orders")
    assert message =~ " Fix: " <> String.replace(index, "\n", " ")
    refute message =~ @generate
  end

  test "an old trigger on a partition that is not covered points at the table above" do
    query!(
      "CREATE TABLE #{@schema}.events (id bigint PRIMARY KEY, region text, note text) " <>
        "PARTITION BY RANGE (id)"
    )

    query!(
      "CREATE TABLE #{@schema}.events_eu PARTITION OF #{@schema}.events " <>
        "FOR VALUES FROM (0) TO (10)"
    )

    old_trigger!("events_eu", "audit_copy")

    pointer = "Add capture to #{@schema}.events to cover this partition."
    page = row("events_eu")
    assert page.commands == []
    assert [%{kind: :cover, table: "events"}] = page.pointers

    assert [message] =
             for(
               %{code: :legacy_trigger_no_pk_args} = finding <- findings("events_eu"),
               do: finding.message
             )

    assert String.ends_with?(message, " Fix: " <> pointer)
  end

  test "a disabled trigger on a by-hand row is not told to enable it" do
    table!("orders")
    hand_trigger!(canonical("orders"), "orders", global(), "INSERT")
    query!("ALTER TABLE #{@schema}.orders DISABLE TRIGGER #{canonical("orders")}")

    disabled = Enum.find(findings("orders"), &(&1.code == :capture_trigger_disabled))

    assert disabled.message =~ "Fix this by hand: #{canonical("orders")} differs"
    refute disabled.message =~ "ENABLE"
    assert [statement] = disabled.details.statements
    assert statement =~ "ENABLE"
  end

  test "every hold and by-hand reason CaptureSetup can give has a case above" do
    assert Enum.sort(kinds(:hold)) == @holds |> Enum.map(&elem(&1, 0)) |> Enum.sort()
    assert Enum.sort(kinds(:reason)) == @by_hand |> Enum.map(&elem(&1, 0)) |> Enum.sort()
  end

  # -- Setups --------------------------------------------------------------

  defp build(:shared) do
    table!("accounts")
    per_table!("accounts", mask: ["note"])
    configure(%{"accounts" => [mask: ["note"]]})
    table!("orders")
    hand_trigger!(canonical("orders"), "orders", function_of("accounts"))
    hand_trigger!("audit_copy", "orders", function_of("accounts"))
  end

  # `accounts` records through the default function; `orders` calls the one a
  # masked `accounts` would be given.
  defp build(:function_in_use) do
    table!("accounts")
    old_trigger!("accounts")

    query!(TriggerSQL.install_function_for_table("#{@schema}.accounts", mask: ["note"]))

    configure(%{"accounts" => [mask: ["note"]]})
    table!("orders")
    hand_trigger!(canonical("orders"), "orders", function_of("accounts"))
  end

  defp build(:before_values) do
    table!("orders")
    per_table!("orders", store_changed_from: true)
    move_key!("orders")
  end

  defp build(:missing_column) do
    table!("orders")
    old_trigger!("orders")
    configure(%{"orders" => [mask: ["gone"]]})
  end

  defp build(:redacted_key) do
    table!("orders")
    old_trigger!("orders")
    configure(%{"orders" => [mask: ["id"]]})
  end

  defp build(:key_type) do
    table!("orders", "ref numeric PRIMARY KEY")
    old_trigger!("orders")
  end

  defp build(:unmasked) do
    table!("orders")
    per_table!("orders", mask: ["note"])
    move_key!("orders")
  end

  defp build(:masked_key) do
    table!("orders")
    per_table!("orders", mask: ["region"])
    move_key!("orders")
  end

  # The generated masking function with the mask swapped for a removal written
  # by hand, which cannot be read back.
  defp build(:custom_function) do
    table!("orders")
    per_table!("orders", mask: ["note"])

    qualified = "#{@schema}.orders"
    generated = TriggerSQL.install_function_for_table(qualified, mask: ["note"])

    query!(
      Regex.replace(
        ~r/v_data_after \|\| jsonb_build_object\([^\n]*\);/,
        generated,
        "v_data_after #- '{note}';"
      )
    )

    configure(%{"orders" => [mask: ["note"]]})
    move_key!("orders")
  end

  defp build(:altered) do
    table!("orders")
    hand_trigger!(canonical("orders"), "orders", global(), "INSERT")
  end

  defp build(:function) do
    table!("orders")
    old_trigger!("orders")
    query!(TriggerSQL.install_function_for_table("#{@schema}.elsewhere", mask: ["note"]))
    hand_trigger!("audit_copy", "orders", function_of("elsewhere"))
  end

  defp build(:beside_partitions) do
    partitioned!("events")
    old_trigger!("events")
    hand_trigger!("audit_copy", "events", global())
  end

  defp build(:levels) do
    partitioned!("events")
    hand_trigger!("audit_top", "events", global())
    query!(TriggerSQL.create_trigger("#{@schema}.events_eu"))
  end

  defp build(:partition_first) do
    partitioned!("events")
    old_trigger!("events")
    query!(TriggerSQL.create_trigger("#{@schema}.events_eu"))
  end

  # `orders` with a second trigger added by hand beside its own, which needs
  # generating again. Returns the names the migration has to remove.
  defp beside(:drifted) do
    table!("orders")
    query!(TriggerSQL.create_trigger("#{@schema}.orders"))
    move_key!("orders")
    hand_trigger!("audit_copy", "orders", global())
    ["audit_copy"]
  end

  defp beside(:legacy) do
    table!("orders")
    old_trigger!("orders")
    hand_trigger!("audit_copy", "orders", global())
    ["audit_copy"]
  end

  defp beside(:old_name) do
    table!("orders")
    hand_trigger!("threadline_audit_was_orders", "orders", global(), "INSERT")
    hand_trigger!("audit_copy", "orders", global())
    ["audit_copy", "threadline_audit_was_orders"]
  end

  defp table!(table, key \\ "id bigint PRIMARY KEY") do
    query!(
      "CREATE TABLE #{@schema}.#{table} " <>
        "(#{key}, region text NOT NULL DEFAULT 'eu', note text)"
    )
  end

  # `events`, partitioned by region, with one partition.
  defp partitioned!(table) do
    query!(
      "CREATE TABLE #{@schema}.#{table} (id bigint NOT NULL, " <>
        "region text NOT NULL DEFAULT 'eu', note text, PRIMARY KEY (id, region)) " <>
        "PARTITION BY LIST (region)"
    )

    query!(
      "CREATE TABLE #{@schema}.#{table}_eu PARTITION OF #{@schema}.#{table} FOR VALUES IN ('eu')"
    )
  end

  # The table's own capture function, built with `options`, and its trigger.
  defp per_table!(table, options) do
    query!(TriggerSQL.install_function_for_table("#{@schema}.#{table}", options))
    query!(TriggerSQL.create_trigger("#{@schema}.#{table}", :per_table))
  end

  # A trigger as 0.10.2 wrote it: the current name, no key arguments.
  defp old_trigger!(table) do
    query!(LegacyTriggerSQL.v0_10_2_create_trigger(@schema, table, "#{global()}()"))
  end

  defp old_trigger!(table, name), do: hand_trigger!(name, table, global())

  defp hand_trigger!(name, table, function, events \\ "INSERT OR UPDATE OR DELETE") do
    query!(
      "CREATE TRIGGER #{name} AFTER #{events} ON #{@schema}.#{table} " <>
        "FOR EACH ROW EXECUTE FUNCTION #{function}()"
    )
  end

  defp move_key!(table) do
    query!(
      "ALTER TABLE #{@schema}.#{table} DROP CONSTRAINT #{table}_pkey, " <>
        "ADD PRIMARY KEY (id, region)"
    )
  end

  defp configure(tables) do
    Application.put_env(:threadline, :trigger_capture,
      tables: Map.new(tables, fn {table, options} -> {"#{@schema}.#{table}", options} end)
    )
  end

  defp canonical(table), do: Naming.trigger_name(%{schema: @schema, table: table})

  defp global, do: Threadline.StorageSchema.function("threadline_capture_changes")

  defp function_of(table),
    do: Threadline.StorageSchema.function(Naming.function_name("#{@schema}.#{table}"))

  # -- Reading the page and the messages -----------------------------------

  defp assert_no_command(table, sentence) do
    page = row(table)
    assert page.commands == []
    assert page_says?(page, sentence)

    offering =
      for finding <- findings(table),
          finding.code in @command_codes or unfixed_duplicate?(finding),
          do: finding.message

    assert offering != []
    for message <- offering, do: assert(message =~ sentence)
    for message <- messages(table), do: refute(message =~ @generate)
  end

  # A duplicate with no statements to run is one a command would have fixed.
  defp unfixed_duplicate?(%{code: :duplicate_capture_trigger, details: details}),
    do: not Map.has_key?(details, :statements)

  defp unfixed_duplicate?(_finding), do: false

  defp page_says?(page, sentence), do: sentence in page.steps

  # What the Coverage page shows on the table's row.
  defp row(table) do
    {:ok, verdict} = Verdict.fetch(@repo, @schema)
    entry = Enum.find(verdict.tables, &(&1.table == table))
    fix = Remediation.for_entry(@schema, entry)

    %{
      entry: entry,
      steps: Enum.map(fix.steps, &text/1),
      pointers: fix.pointers,
      commands: for(%{kind: :command, value: @generate <> _ = value} <- fix.blocks, do: value),
      sql: for(%{kind: :sql, value: value} <- fix.blocks, do: value),
      migrations: for(%{kind: :migration, value: value} <- fix.blocks, do: value)
    }
  end

  defp text(parts),
    do:
      Enum.map_join(parts, fn
        {:code, value} -> value
        value -> value
      end)

  defp findings(table) do
    for %{table: ^table} = finding <-
          Health.trigger_findings(repo: @repo, schema: @schema),
        do: finding
  end

  defp messages(table), do: Enum.map(findings(table), & &1.message)

  defp disabled_messages(table),
    do: for(%{code: :capture_trigger_disabled} = f <- findings(table), do: f.message)

  defp hold_kinds(tables) do
    tables = Enum.map(tables, &{@schema, &1})
    setup = TriggerCatalog.capture_setup(@repo)

    for hold <- CaptureSetup.holds(setup, tables, CaptureDecision.needs(@repo, tables)),
        do: elem(hold, 0)
  end

  defp by_hand_kind(table) do
    case CaptureSetup.by_hand(TriggerCatalog.capture_setup(@repo), {@schema, table}) do
      nil -> nil
      reason -> elem(reason, 0)
    end
  end

  # The tags of one of `CaptureSetup`'s union types.
  defp kinds(type) do
    {:ok, types} = Code.Typespec.fetch_types(CaptureSetup)

    [{:union, members}] =
      for {:type, {^type, {:type, _, :union, members}, []}} <- types, do: {:union, members}

    for {:type, _, :tuple, [{:atom, _, kind} | _]} <- members, do: kind
  end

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
          AND p.proname LIKE 'threadline\\_capture\\_changes\\_msg\\_holds%' ESCAPE '\\'
      LOOP
        EXECUTE format('DROP FUNCTION %s CASCADE', f);
      END LOOP;
    END $reset$
    """)
  end

  defp query!(sql), do: SQL.query!(@repo, sql, [])
end
