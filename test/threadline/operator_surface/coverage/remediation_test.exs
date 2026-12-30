defmodule Threadline.OperatorSurface.Coverage.RemediationTest do
  use ExUnit.Case, async: true

  alias Threadline.Health.{Finding, FixSQL, Verdict}
  alias Threadline.OperatorSurface.Coverage.Remediation

  @unsafe_note "No command is shown because this name isn't safe to paste into a shell. " <>
                 "Add capture with your own migration."

  @below [
    %{schema: "public", table: "events_eu", trigger: "threadline_audit_events_eu"},
    %{schema: "Odd Schema", table: "events_us", trigger: ~s(audit "us")}
  ]

  describe "a Not covered table" do
    test "offers the command for it" do
      fix = fix("public", "tickets")

      assert text(fix.causes) == ["No capture, so changes aren't recorded."]

      assert [%{kind: :command, step: nil, value: value}] = fix.blocks
      assert value == "mix threadline.gen.triggers --tables public.tickets"
    end

    test "names its schema in the command" do
      assert [%{value: "mix threadline.gen.triggers --tables tenant_iso.tickets"}] =
               fix("tenant_iso", "tickets").blocks
    end

    test "says why there is no command for a name a shell would misread" do
      for {schema, table} <- [{"public", "unsafe; touch /tmp/pwned"}, {"tenant iso", "tickets"}] do
        fix = fix(schema, table)

        assert fix.blocks == []
        assert text(fix.steps) == [@unsafe_note]
      end
    end

    test "above captured partitions, numbers the command and the drops" do
      fix = fix("public", "events", captured_below: @below)

      assert [%{kind: :command, step: 1}, %{kind: :migration, step: 2, copy?: true, value: code}] =
               fix.blocks

      assert code =~
               ~s(DROP TRIGGER IF EXISTS "threadline_audit_events_eu" ON "public"."events_eu";)

      assert code =~ ~s(DROP TRIGGER IF EXISTS "audit ""us""" ON "Odd Schema"."events_us";)
      assert code =~ ~s|to_regclass('"Odd Schema"."events_us"')|
      assert code =~ ~s(tgname = 'threadline_audit_events'\n)
    end

    test "offers no removal when the table's own name gets no command" do
      for facts <- [
            [other_triggers: ["audit_us"]],
            [captured_below: Enum.take(@below, 1)]
          ] do
        fix = fix("public", "order-items", facts)

        assert fix.blocks == []

        assert text(fix.steps) == [
                 "No command is shown because this name isn't safe to paste into a shell. " <>
                   "Keep the current capture: removing it stops recording."
               ]
      end
    end

    test "with nothing recording and no command, says to write a migration" do
      assert text(fix("public", "order-items").steps) == [@unsafe_note]
    end
  end

  describe "a table listed as an expected gap" do
    test "is said to need a fix only when its capture does not work" do
      warning = %Finding{
        code: :legacy_trigger_no_pk_args,
        severity: :warning,
        schema: "public",
        table: "tickets",
        message: "legacy",
        details: %{trigger: "threadline_audit_tickets"}
      }

      for {severity, listed} <- [
            {:warning, []},
            {:error, ["Listed in expected_uncovered_tables, but its capture still needs a fix."]}
          ] do
        findings = [%{warning | severity: severity}]
        [entry] = Verdict.build("public", [{:covered, "tickets"}], findings).tables

        fix = Remediation.for_entry("public", %{entry | expected_gap?: true})

        assert text(fix.steps) == listed
      end
    end
  end

  describe "SQL written into a migration" do
    test "a statement the raw sigil cannot hold on one line becomes a heredoc" do
      piped = ~s|DROP TRIGGER "a\|b" ON "public"."t";|

      assert FixSQL.execute(piped) == "execute ~S\"\"\"\n" <> piped <> "\n\"\"\""
      assert FixSQL.execute("SELECT 1;") == "execute ~S|SELECT 1;|"
    end
  end

  defp fix(schema, table, facts \\ []) do
    [entry] = Verdict.build(schema, [{:uncovered, table}], []).tables

    Remediation.for_entry(schema, Map.merge(entry, Map.new(facts)))
  end

  defp text(sentences) do
    Enum.map(sentences, fn parts ->
      Enum.map_join(parts, fn
        {:code, value} -> value
        value -> value
      end)
    end)
  end
end
