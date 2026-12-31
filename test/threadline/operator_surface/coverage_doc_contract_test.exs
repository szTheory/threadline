defmodule Threadline.OperatorSurface.CoverageDocContractTest do
  @moduledoc """
  KEEP 1/2: live `*.ex` source literals and router/on_mount ordering, the real
  `mix threadline.health.coverage --json` run plus its schema checks, the
  hardcoded-baseline guard, the atom-leak and SQL-injection refutes, and the
  optional-deps file-scope gate checks — all derived from or asserted
  directly against the live source, never from guide prose alone.
  """

  use ExUnit.Case, async: false

  import ExUnit.CaptureIO

  alias Mix.Tasks.Threadline.Health.Coverage
  alias Threadline.Test.SourceFamily

  @router_path "lib/threadline/operator_surface/router.ex"
  @health_path "lib/threadline/health.ex"
  @policy_path "lib/threadline/health/policy.ex"
  @coverage_lv_path "lib/threadline/operator_surface/live/coverage_live.ex"
  @coverage_components_path "lib/threadline/operator_surface/live/coverage_live/components.ex"
  @coverage_rows_path "lib/threadline/operator_surface/live/coverage_live/rows.ex"
  @coverage_schemas_path "lib/threadline/health/coverage_schemas.ex"
  @on_mount_path "lib/threadline/operator_surface/coverage/on_mount.ex"
  @surface_header_path "lib/threadline/operator_surface/components/surface_header.ex"
  @mix_task_path "lib/mix/tasks/threadline.health.coverage.ex"
  @verify_task_path "lib/mix/tasks/threadline.verify_coverage.ex"
  @row_history_path "lib/threadline/operator_surface/live/row_history_component.ex"

  describe "LV route literal (D-35 #1)" do
    test "router declares live(\"/coverage\", CoverageLive, :index) inside live_session :threadline" do
      src = File.read!(@router_path)

      assert String.contains?(src, ~s|live("/coverage", CoverageLive, :index)|),
             "expected #{@router_path} to declare `live(\"/coverage\", CoverageLive, :index)` inside the live_session :threadline scope per D-35"
    end
  end

  describe "on_mount order (Pitfall 7 / D-30)" do
    test "Auth runs before Coverage.OnMount in the on_mount: list" do
      src = File.read!(@router_path)
      lines = String.split(src, "\n")

      auth_line = Enum.find_index(lines, &String.contains?(&1, "Auth, unquote(opts)"))

      coverage_line =
        Enum.find_index(lines, &String.contains?(&1, "Coverage.OnMount, unquote(opts)"))

      assert auth_line, "expected #{@router_path} to declare {Auth, unquote(opts)}"

      assert coverage_line,
             "expected #{@router_path} to declare {Coverage.OnMount, unquote(opts)}"

      assert auth_line < coverage_line,
             "expected Auth on_mount entry to appear BEFORE Coverage.OnMount in the on_mount: list (Pitfall 7)"
    end
  end

  describe "surface header literals (D-31a, D-35 #3, #4)" do
    test "surface header names the inspected scope without a global completeness claim" do
      src = File.read!(@surface_header_path)
      assert String.contains?(src, "coverage_schema")
      assert String.contains?(src, "Other schemas were not checked.")
      refute String.contains?(src, "All tables captured")
    end

    test "surface_header.ex renders scoped coverage gap counts and status classes" do
      src = File.read!(@surface_header_path)

      assert String.contains?(src, "Not ready ("),
             "expected #{@surface_header_path} to render clear coverage-gap copy"

      assert String.contains?(src, "Couldn't check"),
             "expected #{@surface_header_path} to say when the inspection could not run"

      # Pin the warning chip class literal (D-31a CSS class)
      assert String.contains?(src, "tl-chip--warning"),
             "expected the tl-chip--warning CSS class for the uncovered pill"

      # Pin the neutral chip class literal (D-31a CSS class)
      assert String.contains?(src, "tl-chip--muted"),
             "expected the tl-chip--muted CSS class for the scoped Ready pill"
    end
  end

  describe "table state literals on CoverageLive (D-32d, D-35 #5)" do
    test "rows.ex renders the literal \"Covered\" badge state" do
      src = File.read!(@coverage_rows_path)

      assert String.contains?(src, ">Covered<"),
             "expected literal `Covered` badge in #{@coverage_rows_path}"
    end

    test "rows.ex renders the literal \"Needs a fix\" badge state" do
      src = File.read!(@coverage_rows_path)

      assert String.contains?(src, ">Needs a fix<"),
             "expected literal `Needs a fix` badge in #{@coverage_rows_path}"
    end

    test "rows.ex renders the literal \"Not covered\" badge state" do
      src = File.read!(@coverage_rows_path)

      assert String.contains?(src, ">Not covered<"),
             "expected literal `Not covered` badge in #{@coverage_rows_path}"
    end

    test "rows.ex renders the literal \"Expected gap\" badge state" do
      src = File.read!(@coverage_rows_path)

      assert String.contains?(src, ">Expected gap<"),
             "expected literal `Expected gap` badge in #{@coverage_rows_path}"
    end

    test "coverage_live.ex page heading and schema picker literals" do
      src = SourceFamily.read!(@coverage_lv_path)

      assert String.contains?(src, "Audit coverage"),
             "expected literal page heading `Audit coverage` in #{@coverage_lv_path}"

      assert String.contains?(src, "Apply schema"),
             "expected visible schema picker affordance in #{@coverage_lv_path}"
    end

    test "coverage schema helper error copy contains selected-schema recovery wording (D-33a)" do
      src = File.read!(@coverage_schemas_path)

      assert String.contains?(src, "was not found."),
             "expected selected-schema not-found copy fragment per D-33a in #{@coverage_schemas_path}"
    end

    test "coverage_live.ex shows Check again with phx-click=refresh" do
      src = SourceFamily.read!(@coverage_lv_path)

      assert String.contains?(src, "Check again"),
             "expected `Check again` literal in #{@coverage_lv_path}"

      # A static preview of the page body has no server to tell.
      assert String.contains?(src, ~s|phx-click={if !@static_preview, do: "refresh"}|),
             "expected the live page to bind `refresh` per D-30b in #{@coverage_lv_path}"
    end

    test "coverage_live.ex locks the next-step copy and accent action classes" do
      component_src = File.read!(@coverage_components_path)
      live_src = SourceFamily.read!(@coverage_lv_path)
      rows_src = File.read!(@coverage_rows_path)

      assert String.contains?(
               component_src,
               "Apply each fix outside Threadline, then select Check again."
             )

      assert String.contains?(live_src, ~s|class="tl-button tl-button--secondary"|)

      assert String.contains?(
               rows_src,
               ~s|class="tl-button tl-button--compact tl-button--ghost"|
             )
    end
  end

  describe "Phase 185 selected-schema readiness contracts (COV-01/COV-02/COV-03)" do
    test "coverage_live.ex owns one selected-schema verdict and native schema select" do
      live_src = SourceFamily.read!(@coverage_lv_path)
      component_src = File.read!(@coverage_components_path)

      assert String.contains?(component_src, "Selected schema readiness")
      assert String.contains?(component_src, "tl-coverage-verdict")
      form_src = File.read!("lib/threadline/operator_surface/ui/form.ex")
      assert live_src =~ ~s|<UI.Form.input id={@schema_select_id} name="schema" type="select"|
      assert form_src =~ ~s|def input(%{type: "select"} = assigns)|
      assert form_src =~ ~s|<select id={@id} name={@name}|
      assert String.contains?(live_src, ~s|default: "coverage-schema"|)
      assert String.contains?(live_src, ~s|name="schema"|)
      refute String.contains?(live_src, ~s|<datalist|)
      refute String.contains?(live_src, ~s|list="coverage-schema-options"|)
    end
  end

  describe "Mix-task help text and flags (D-34, D-35 #6, #7)" do
    test "threadline.health.coverage.ex declares @shortdoc with the locked literal" do
      src = File.read!(@mix_task_path)

      assert String.contains?(src, ~s|@shortdoc "Show trigger coverage for audited tables"|),
             "expected literal `@shortdoc \"Show trigger coverage for audited tables\"` in #{@mix_task_path} per D-34"
    end

    test "threadline.health.coverage.ex @moduledoc lists the three usage forms" do
      src = File.read!(@mix_task_path)

      assert String.contains?(src, "mix threadline.health.coverage"),
             "expected literal `mix threadline.health.coverage` in @moduledoc per D-34"

      assert String.contains?(src, "mix threadline.health.coverage --json"),
             "expected literal `mix threadline.health.coverage --json` in @moduledoc per D-34"

      assert String.contains?(src, "mix threadline.health.coverage --schema=NAME"),
             "expected literal `mix threadline.health.coverage --schema=NAME` in @moduledoc per D-34"
    end

    test "threadline.health.coverage.ex declares the OptionParser strict spec [json: :boolean, schema: :string, strict: :boolean, all_schemas: :boolean]" do
      src = File.read!(@mix_task_path)

      assert String.contains?(
               src,
               "strict: [json: :boolean, schema: :string, strict: :boolean, all_schemas: :boolean]"
             ),
             "expected `strict: [json: :boolean, schema: :string, strict: :boolean, all_schemas: :boolean]` OptionParser spec in #{@mix_task_path}"
    end
  end

  describe "--all-schemas docs (229-04 HLTH-02)" do
    test "moduledoc states the --all-schemas usage lines" do
      src = File.read!(@mix_task_path)

      assert String.contains?(src, "mix threadline.health.coverage --all-schemas"),
             "expected literal `mix threadline.health.coverage --all-schemas` in @moduledoc"

      assert String.contains?(src, "mix threadline.health.coverage --all-schemas --json"),
             "expected literal `mix threadline.health.coverage --all-schemas --json` in @moduledoc"
    end

    test "moduledoc states the mutual-exclusion sentence" do
      src = File.read!(@mix_task_path)

      assert String.contains?(src, "cannot be used together"),
             "expected the --schema/--all-schemas mutual-exclusion sentence in @moduledoc"
    end
  end

  describe "Mix-task --json output schema (D-34, D-35 #8, #9, #10)" do
    setup do
      Mix.Task.reenable("threadline.health.coverage")
      :ok
    end

    test "--json emits exactly the locked top-level keys (sorted) plus the additive findings key" do
      output =
        capture_io(fn ->
          Coverage.run(["--json"])
        end)

      parsed = Jason.decode!(output)

      assert parsed |> Map.keys() |> Enum.sort() ==
               ["covered", "expected_uncovered", "findings", "schema", "uncovered"],
             ~s(expected JSON top-level keys to be exactly ["covered", "expected_uncovered", ) <>
               ~s("findings", "schema", "uncovered"] per D-34/D-35 plus the additive findings key)
    end

    test ~s(--json expected_uncovered entries have exactly ["source", "table"] keys with source ∈ {baseline, config}) do
      output =
        capture_io(fn ->
          Coverage.run(["--json"])
        end)

      parsed = Jason.decode!(output)

      for entry <- parsed["expected_uncovered"] do
        assert entry |> Map.keys() |> Enum.sort() == ["source", "table"],
               "expected entry keys to be [\"source\", \"table\"] per D-34, got: #{inspect(Map.keys(entry))}"

        assert entry["source"] in ["baseline", "config"],
               "expected source ∈ [\"baseline\", \"config\"] per D-34, got: #{inspect(entry["source"])}"
      end
    end
  end

  describe "hardcoded baseline (D-32a, D-35 #11)" do
    test "Threadline.Health declares @expected_uncovered_baseline ~w(schema_migrations) and only that" do
      src = File.read!(@health_path)

      assert String.contains?(src, "@expected_uncovered_baseline ~w(schema_migrations)"),
             "expected #{@health_path} to declare exactly `@expected_uncovered_baseline ~w(schema_migrations)` per D-32a — growing this list is a CI-visible decision (do NOT add oban_jobs / oban_peers to the baseline)"
    end
  end

  describe "atom-safety refute (Pitfall 11, D-35 #12)" do
    test "coverage_live.ex source does NOT call String.to_atom (atom-leak vector closed)" do
      src = SourceFamily.read!(@coverage_lv_path)

      refute src =~ ~r/String\.to_atom\b/,
             "atom-leak vector via String.to_atom in #{@coverage_lv_path}"
    end

    test "threadline.health.coverage.ex source does NOT call String.to_atom" do
      src = File.read!(@mix_task_path)

      refute src =~ ~r/String\.to_atom\b/,
             "atom-leak vector via String.to_atom in #{@mix_task_path}"
    end

    test "threadline.verify_coverage.ex source does NOT call String.to_atom" do
      src = File.read!(@verify_task_path)

      refute src =~ ~r/String\.to_atom\b/,
             "atom-leak vector via String.to_atom in #{@verify_task_path}"
    end
  end

  describe "SQL-injection refute (Pitfall 2, D-35 #13)" do
    test "health.ex source does NOT contain interpolated nspname = '# or schemaname = '#" do
      src = File.read!(@health_path)

      refute src =~ ~r/nspname = '#/,
             "SQL-injection vector via interpolated nspname in #{@health_path}"

      refute src =~ ~r/schemaname = '#/,
             "SQL-injection vector via interpolated schemaname in #{@health_path}"

      # Also assert the OLD literal `'public'` interpolation is gone (Plan 01 replaced it with $1)
      refute String.contains?(src, "schemaname = 'public'"),
             "expected the legacy literal `schemaname = 'public'` to be replaced with `schemaname = $1` per D-33c"
    end

    test "coverage_live.ex source does NOT contain interpolated nspname = '#" do
      src = SourceFamily.read!(@coverage_lv_path)

      refute src =~ ~r/nspname = '#/,
             "SQL-injection vector in #{@coverage_lv_path}"
    end

    test "threadline.health.coverage.ex source does NOT contain interpolated nspname = '#" do
      src = File.read!(@mix_task_path)

      refute src =~ ~r/nspname = '#/,
             "SQL-injection vector in #{@mix_task_path}"
    end

    test "threadline.verify_coverage.ex source does NOT contain interpolated nspname = '#" do
      src = File.read!(@verify_task_path)

      refute src =~ ~r/nspname = '#/,
             "SQL-injection vector in #{@verify_task_path}"
    end
  end

  describe "file-scope optional-deps gate (D-36, Pitfall 11)" do
    test "coverage_live.ex first line is the file-scope gate" do
      src = File.read!(@coverage_lv_path)
      first_line = src |> String.split("\n") |> hd()

      assert first_line == "if Code.ensure_loaded?(Phoenix.LiveView) do",
             "expected line 1 of #{@coverage_lv_path} to be the Sentry-idiom file-scope gate, got: #{inspect(first_line)}"
    end

    test "on_mount.ex first line is the file-scope gate" do
      src = File.read!(@on_mount_path)
      first_line = src |> String.split("\n") |> hd()

      assert first_line == "if Code.ensure_loaded?(Phoenix.LiveView) do",
             "expected line 1 of #{@on_mount_path} to be the file-scope gate, got: #{inspect(first_line)}"
    end

    test "surface_header.ex first line is the file-scope gate" do
      src = File.read!(@surface_header_path)
      first_line = src |> String.split("\n") |> hd()

      assert first_line == "if Code.ensure_loaded?(Phoenix.LiveView) do",
             "expected line 1 of #{@surface_header_path} to be the file-scope gate, got: #{inspect(first_line)}"
    end
  end

  describe "NO file-scope gate (D-36 — pure-stdlib for capture-only adopters, D-35 #15)" do
    test "threadline.health.coverage.ex does NOT have a Phoenix.LiveView file-scope gate" do
      src = File.read!(@mix_task_path)

      refute src =~ ~r/Code\.ensure_loaded\?\(Phoenix\.LiveView\)/,
             "expected #{@mix_task_path} to be pure-stdlib (capture-only adopters use this — D-36)"
    end

    test "health/policy.ex does NOT have a Phoenix.LiveView file-scope gate" do
      src = File.read!(@policy_path)

      refute src =~ ~r/Code\.ensure_loaded\?\(Phoenix\.LiveView\)/,
             "expected #{@policy_path} to be pure-stdlib (D-36 — capture-only adopters need this)"
    end
  end

  describe "RowHistoryComponent inheritance (UI-SPEC out-of-scope note)" do
    test "row_history_component.ex does NOT contain its own surface_header invocation" do
      if File.exists?(@row_history_path) do
        src = File.read!(@row_history_path)

        refute String.contains?(src, "Components.SurfaceHeader.surface_header"),
               "RowHistoryComponent should inherit the surface header via TransactionLive's render — see UI-SPEC §\"Out of scope for this UI contract\""
      end
    end
  end
end
