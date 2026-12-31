defmodule Threadline.Health.FindingMessageHoldsTest do
  @moduledoc """
  A finding message offers `mix threadline.gen.triggers` only where the Coverage
  row for the same table shows it. Each case builds one trigger setup, reads the
  row the page would render and the messages for the same table, and holds them
  to the same answer.
  """

  use Threadline.DataCase

  alias Ecto.Adapters.SQL
  alias Threadline.Capture.TriggerSQL
  alias Threadline.Health
  alias Threadline.Health.Verdict
  alias Threadline.OperatorSurface.Coverage.Remediation

  @repo Threadline.Test.Repo
  @schema "msg_holds"
  @generate "mix threadline.gen.triggers"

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

  test "a held key-drift row and its message give the same answer" do
    table!("orders")
    per_table!("orders", store_changed_from: true)
    move_key!("orders")

    sentence =
      "First set store_changed_from: true for #{@schema}.orders in :trigger_capture " <>
        "and restart your app, or the command would stop recording before-values."

    page = row("orders")
    assert page.commands == []
    assert sentence in page.steps

    assert [message] = messages("orders")
    refute message =~ @generate
    assert String.ends_with?(message, " Fix: " <> sentence)
  end

  defp table!(table, columns \\ "id bigint PRIMARY KEY") do
    query!(
      "CREATE TABLE #{@schema}.#{table} " <>
        "(#{columns}, region text NOT NULL DEFAULT 'eu', note text)"
    )
  end

  # The table's own capture function, built with `options`, and its trigger.
  defp per_table!(table, options) do
    query!(TriggerSQL.install_function_for_table("#{@schema}.#{table}", options))
    query!(TriggerSQL.create_trigger("#{@schema}.#{table}", :per_table))
  end

  defp move_key!(table) do
    query!(
      "ALTER TABLE #{@schema}.#{table} DROP CONSTRAINT #{table}_pkey, " <>
        "ADD PRIMARY KEY (id, region)"
    )
  end

  # What the Coverage page shows on the table's row.
  defp row(table) do
    {:ok, verdict} = Verdict.fetch(@repo, @schema)
    entry = Enum.find(verdict.tables, &(&1.table == table))
    fix = Remediation.for_entry(@schema, entry)

    %{
      entry: entry,
      steps: Enum.map(fix.steps, &text/1),
      pointers: fix.pointers,
      commands: for(%{kind: :command, value: @generate <> _ = value} <- fix.blocks, do: value)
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
