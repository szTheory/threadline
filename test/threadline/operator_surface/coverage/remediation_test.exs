defmodule Threadline.OperatorSurface.Coverage.RemediationTest do
  use ExUnit.Case, async: true

  alias Threadline.Health.{FixSQL, Verdict}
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

    test "keeps the drops when the table's own name gets no command" do
      fix = fix("public", "odd-name", captured_below: @below)

      assert [%{kind: :migration, step: nil, value: sql}] = fix.blocks

      assert sql =~
               ~s(DROP TRIGGER IF EXISTS "threadline_audit_events_eu" ON "public"."events_eu";)

      assert text(fix.steps) == [@unsafe_note]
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
