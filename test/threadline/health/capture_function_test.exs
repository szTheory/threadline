defmodule Threadline.Health.CaptureFunctionTest do
  @moduledoc """
  What a capture function hides is read from its body. A body the generator
  writes is read for the columns it hides. A body changed by hand in how it
  shapes or records the row is not read at all, since regenerating it could
  store what it hides.
  """

  use ExUnit.Case, async: true

  alias Threadline.Capture.TriggerSQL
  alias Threadline.Health.CaptureFunction
  alias Threadline.Test.LegacyTriggerSQL

  @table "billing.orders"

  # {options, the columns the body hides}
  @global [
    {[], []},
    {[exclude: ["note"]], ["note"]},
    {[mask: ["note"]], ["note"]},
    {[exclude: ["region"], mask: ["note", "o'brien"]], ["note", "o'brien", "region"]},
    {[mask: ["note"], mask_placeholder: "[GONE]"], ["note"]}
  ]

  @per_table [
    {[store_changed_from: true], []},
    {[store_changed_from: true, except_columns: ["region"]], []},
    {[exclude: ["note"]], ["note"]},
    {[mask: ["note"]], ["note"]},
    {[exclude: ["region"], mask: ["note"]], ["note", "region"]},
    {[mask: ["note"], store_changed_from: true], ["note"]},
    {[exclude: ["note"], store_changed_from: true, except_columns: ["region"]], ["note"]},
    {[mask: ["note"], mask_placeholder: "[GONE]", except_columns: ["region"]], ["note"]}
  ]

  describe "a body the generator writes" do
    test "is read for every option of the function all tables share" do
      for {options, hidden} <- @global, storage <- [[], [storage_schema: "audit_data"]] do
        sql = TriggerSQL.install_function(options ++ storage)

        assert read(sql) == hidden, inspect({options, storage})
      end
    end

    test "is read for every option of a table's own function" do
      for {options, hidden} <- @per_table, storage <- [[], [storage_schema: "audit_data"]] do
        sql = TriggerSQL.install_function_for_table(@table, options ++ storage)

        assert read(sql) == hidden, inspect({options, storage})
      end
    end

    test "is read as an earlier release wrote it" do
      shared =
        LegacyTriggerSQL.v0_10_2_install_function(
          ~s|"threadline"."threadline_capture_changes"|,
          "threadline"
        )

      assert read(shared) == []

      for {options, hidden} <- @per_table do
        sql =
          LegacyTriggerSQL.v0_10_2_install_function_for_table(
            "threadline_capture_changes_orders",
            "threadline",
            options
          )

        assert read(sql) == hidden, inspect(options)
      end
    end

    # The first release recorded no before-values and named its tables bare.
    test "is read as the first release wrote it" do
      body = """
      BEGIN
        IF TG_OP = 'DELETE' THEN
          v_data_after     := NULL;
        ELSE
          v_data_after := to_jsonb(NEW);
        END IF;

        INSERT INTO audit_changes (
          id, transaction_id, table_schema, table_name,
          table_pk, op, data_after, changed_fields, captured_at
        ) VALUES (
          gen_random_uuid(), v_tx_id, TG_TABLE_SCHEMA, TG_TABLE_NAME,
          v_table_pk, lower(TG_OP), v_data_after, v_changed_fields, clock_timestamp()
        );

        RETURN NEW;
      END;
      """

      assert CaptureFunction.redacted_columns(body) == []
    end
  end

  describe "a body changed by hand" do
    test "that hides a column with = instead of :=" do
      for edit <- [
            "v_data_after = v_data_after - 'note';",
            "v_row = to_jsonb(NEW) - 'note';",
            "v_data_after=v_data_after #- '{note}';",
            "V_DATA_AFTER := v_data_after #- '{note}';"
          ] do
        assert edited(&after_the_row_is_taken(&1, edit)) == :unknown, edit
      end

      replaced =
        edited([mask: ["note"]], fn body ->
          String.replace(
            body,
            "v_data_after := v_data_after || ",
            "v_data_after = v_data_after || "
          )
        end)

      assert replaced == :unknown
    end

    test "that writes into the recorded row with a query" do
      edit = "SELECT v_row - 'note' INTO v_data_after;"

      assert edited(&after_the_row_is_taken(&1, edit)) == :unknown
    end

    test "that changes a value as the row is recorded" do
      for {written, by_hand} <- [
            {"v_data_after, v_changed_fields", "v_data_after - 'note', v_changed_fields"},
            {"v_data_after, v_changed_fields", "to_jsonb(NEW) #- '{note}', v_changed_fields"},
            {"v_changed_fields, NULL::jsonb", "v_changed_fields, v_row - 'note'"},
            {"v_table_pk, lower(TG_OP)", "v_table_pk - 'note', lower(TG_OP)"}
          ] do
        assert edited(&String.replace(&1, written, by_hand)) == :unknown, by_hand
      end
    end

    test "that changes a before-value as the row is recorded" do
      edit = &String.replace(&1, "v_changed_from, clock", "v_changed_from - 'note', clock")

      assert edited([store_changed_from: true], edit) == :unknown
    end

    test "that records the row some other way" do
      body =
        body(TriggerSQL.install_function())

      renamed = String.replace(body, "audit_changes\"", "audit_changes_copy\"")
      assert CaptureFunction.redacted_columns(renamed) == :unknown

      second =
        String.replace(
          body,
          "IF TG_OP = 'DELETE' THEN\n    RETURN OLD;",
          "INSERT INTO threadline.audit_changes (data_after) VALUES (to_jsonb(NEW));\n" <>
            "  IF TG_OP = 'DELETE' THEN\n    RETURN OLD;"
        )

      assert second != body
      assert CaptureFunction.redacted_columns(second) == :unknown
    end
  end

  defp read(sql) do
    case sql |> body() |> CaptureFunction.redacted_columns() do
      :unknown -> :unknown
      columns -> Enum.sort(columns)
    end
  end

  # The function's body, which is what PostgreSQL stores as its source.
  defp body(sql) do
    [_, body, _] = String.split(sql, "$threadline_trigger$")
    body
  end

  # The shared function's body with `edit` applied, which must change it.
  defp edited(options \\ [], edit) do
    body =
      body(
        if options == [],
          do: TriggerSQL.install_function(),
          else: TriggerSQL.install_function_for_table(@table, options)
      )

    changed = edit.(body)
    assert changed != body, "the edit changed nothing"

    CaptureFunction.redacted_columns(changed)
  end

  # `statement`, added after the last place the row is taken whole.
  defp after_the_row_is_taken(body, statement) do
    String.replace(body, "v_data_after := v_row;", "v_data_after := v_row;\n    " <> statement)
  end
end
