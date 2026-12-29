defmodule Mix.Tasks.Threadline.VerifyCoverage do
  @shortdoc "Checks configured audited tables have Threadline capture triggers (uses Health.trigger_coverage/1)"

  @moduledoc """
  Verifies that tables listed in application config have Threadline audit
  triggers installed, using the same catalog queries as `Threadline.Health.trigger_coverage/1`.

  ## Configuration

  Hosts must set a non-empty list of public table names (strings only):

      config :threadline, :verify_coverage,
        expected_tables: ["users", "posts"]

  ## Usage

      mix threadline.verify_coverage
      mix threadline.verify_coverage --schema=NAME

  Prints a `TABLE` / `STATUS` report for the expected tables to stdout. STATUS is
  one of:

  - `covered` - the table has an enabled capture trigger and no error finding.
  - `needs_fix` - a finding says the table is not recorded correctly. A partition
    of a faulty partitioned table is `needs_fix` too.
  - `uncovered` - the table has no capture trigger.
  - `expected` - the table has no capture trigger and is also an expected gap
    (`expected_uncovered_tables`). The task prints a note, because the two
    config keys contradict each other.
  - `missing` - the schema has no table with that name.

  A `summary:` line counts the expected tables that are `covered`. A `result:`
  line then states the result for the whole schema, the same one the Coverage
  page shows: `Ready`, `Not ready` or `No tables found`, with the number of
  tables in each state.

  ## Exit status

  Exits with status **1** if any expected table is `missing`, `uncovered` or
  `needs_fix`, or if the schema cannot be inspected ("couldn't check"). Exits
  **0** otherwise. Tables not in `:expected_tables` never fail the task: when
  they are the reason the result is `Not ready`, they are named as not gated.

  Table names in output are public-schema metadata only (same scope as `Health`).

  ## Findings gate

  After the coverage report, this task also checks
  `Threadline.Health.trigger_findings/1` and prints a `FINDINGS` section:

  - An `:error` finding for a table in `:expected_tables` fails the task
    (`exit({:shutdown, 1})`), the same as a missing or uncovered table. So does
    a finding on another table that makes a listed table `needs_fix`, such as
    one on its partitioned parent; a `note:` line names that table.
  - An `:error` finding for a table **not** in `:expected_tables` is printed
    under a heading marking it as not gated, and never fails the
    task, so the positive-list contract stays intact.
  - `:warning` findings are always printed and never fail the task.

  A malformed `config :threadline, :trigger_capture` stops the task with
  `Mix.raise/1` before any findings are checked.

  ## Schema scope

  By default, this task verifies the `"public"` schema. Pass `--schema=NAME`
  to verify a non-`public` schema (e.g. `mix threadline.verify_coverage --schema=tenant_42`).
  NAME is any existing non-system schema, matched exactly (no case folding) and
  bound as a query parameter. Any other value, including one longer than 63
  bytes, exits 1 via `Mix.raise/1` as not found.

  An unknown or invalid switch (for example `--shema=tenant`) or a stray
  positional argument (for example `schema=tenant`) also raises, before the
  repo starts.
  """

  use Mix.Task

  alias Threadline.Capture.TriggerCaptureConfig
  alias Threadline.Health.{CoverageSchemas, Verdict}
  alias Threadline.Verify.CoveragePolicy

  @impl Mix.Task
  def run(argv) do
    {opts, extra, invalid} = OptionParser.parse(argv, strict: [schema: :string])

    # A mistyped switch must not check `public` and report that result.
    if invalid != [] or extra != [] do
      bad = Enum.map(invalid, fn {name, _value} -> name end) ++ extra

      Mix.raise(
        "threadline.verify_coverage: unknown or invalid option(s): #{Enum.join(bad, ", ")}. " <>
          "Valid option: --schema=NAME."
      )
    end

    schema = Keyword.get(opts, :schema, "public")

    Mix.Task.run("app.config", [])
    {:ok, _} = Application.ensure_all_started(:ssl)
    {:ok, _} = Application.ensure_all_started(:postgrex)
    {:ok, _} = Application.ensure_all_started(:ecto_sql)

    repo = resolve_repo!()
    ensure_repo_started!(repo)
    validate_schema!(repo, schema)
    expected = resolve_expected_tables!()
    _ = load_capture_config!()

    verdict = inspect_schema!(repo, schema)
    rows = expected_rows(verdict, expected)
    partition = partition_findings(verdict, expected)
    failed? = violated(rows) > 0 or partition.gated != []

    print_report(rows, verdict)
    print_causes(verdict, expected)
    unless failed?, do: print_not_gated_tables(verdict, expected)
    print_findings(partition)

    if failed?, do: exit({:shutdown, 1})
  end

  defp inspect_schema!(repo, schema) do
    case Verdict.fetch(repo, schema) do
      {:ok, verdict} ->
        verdict

      {:error, exception} ->
        Mix.raise(
          "threadline.verify_coverage: couldn't check schema #{schema}. " <>
            Exception.message(exception)
        )
    end
  end

  # An error finding a listed table carries gates the task even when it names
  # another table: a parent above a partition, or a partition below a parent.
  defp partition_findings(verdict, expected) do
    partition = CoveragePolicy.partition_findings(verdict.findings, expected)
    carried = Enum.map(carried_errors(verdict, expected), &elem(&1, 1))
    gated = Enum.uniq(partition.gated ++ carried)

    %{partition | gated: gated, not_gated: partition.not_gated -- gated}
  end

  # `{listed table, error finding}` for every finding behind a listed row.
  defp carried_errors(verdict, expected) do
    for %{table: table, findings: findings} <- verdict.tables,
        table in expected,
        %{severity: :error} = finding <- findings,
        do: {table, finding}
  end

  # Says why a listed table needs a fix when the finding names another table.
  defp print_causes(verdict, expected) do
    for {table, finding} <- carried_errors(verdict, expected),
        {finding.schema, finding.table} != {verdict.schema, table},
        uniq: true do
      "note: #{table} needs a fix because of the finding on #{finding.schema}.#{finding.table}."
    end
    |> Enum.each(fn note -> Mix.shell().info(note) end)
  end

  # A malformed :trigger_capture config makes TriggerCaptureConfig.load/0
  # raise ArgumentError; surfaced here the same way mix threadline.gen.triggers
  # surfaces it, so this task stops with a readable Mix error instead of a
  # stack trace or a finding.
  defp load_capture_config! do
    TriggerCaptureConfig.load()
  rescue
    e in ArgumentError ->
      Mix.raise("config :threadline, :trigger_capture " <> Exception.message(e))
  end

  defp resolve_repo! do
    case Application.get_env(:threadline, :ecto_repos, []) do
      [] ->
        Mix.raise(
          "Threadline: set :ecto_repos in config — no Ecto repository is configured to run verify_coverage."
        )

      [repo | _] ->
        repo
    end
  end

  defp ensure_repo_started!(repo) do
    case repo.start_link() do
      {:ok, _} -> :ok
      {:error, {:already_started, _}} -> :ok
      {:error, reason} -> Mix.raise("Could not start #{inspect(repo)}: #{inspect(reason)}")
    end
  end

  defp validate_schema!(repo, schema) do
    case CoverageSchemas.validate(repo, schema) do
      {:ok, _schema} ->
        :ok

      {:error, _message} ->
        Mix.raise("threadline.verify_coverage: schema #{inspect(schema)} not found.")
    end
  end

  defp resolve_expected_tables! do
    kw = Application.get_env(:threadline, :verify_coverage)

    tables =
      case kw do
        nil ->
          Mix.raise(
            "Threadline: configure :verify_coverage with :expected_tables — expected_tables is required."
          )

        opts when is_list(opts) ->
          case Keyword.get(opts, :expected_tables) do
            nil ->
              Mix.raise(
                "Threadline: :verify_coverage must include :expected_tables — expected_tables is required."
              )

            [] ->
              Mix.raise(
                "Threadline: :expected_tables must be a non-empty list of table name strings."
              )

            list when is_list(list) ->
              Enum.map(list, &expected_table_name!/1)

            other ->
              Mix.raise(
                "Threadline: :expected_tables must be a list of strings, got: #{inspect(other)}"
              )
          end

        other ->
          Mix.raise("Threadline: :verify_coverage must be a keyword list, got: #{inspect(other)}")
      end

    tables
  end

  defp expected_table_name!(name) when is_binary(name), do: name

  defp expected_table_name!(other) do
    Mix.raise(
      "Threadline: :expected_tables must contain only binary strings, got: #{inspect(other)}"
    )
  end

  # One `{table, status}` per expected table, sorted by name.
  defp expected_rows(verdict, expected) do
    states = Map.new(verdict.tables, &{&1.table, &1.state})

    expected
    |> Enum.uniq()
    |> Enum.sort()
    |> Enum.map(&{&1, row_status(Map.get(states, &1))})
  end

  defp row_status(nil), do: "missing"
  defp row_status(:needs_fix), do: "needs_fix"
  defp row_status(:covered), do: "covered"
  defp row_status(:expected_gap), do: "expected"
  defp row_status(:not_covered), do: "uncovered"

  defp violated(rows),
    do: Enum.count(rows, fn {_table, status} -> status in ~w(missing uncovered needs_fix) end)

  defp print_report(rows, verdict) do
    table_w = rows |> Enum.map(&byte_size(elem(&1, 0))) |> Enum.max(fn -> 0 end)
    table_w = max(table_w, byte_size("TABLE"))

    header = String.pad_trailing("TABLE", table_w) <> "  STATUS"
    rule = String.duplicate("-", String.length(header))

    Mix.shell().info(header)
    Mix.shell().info(rule)

    for {table, status} <- rows do
      Mix.shell().info(String.pad_trailing(table, table_w) <> "  " <> status)
    end

    print_contradictions(rows, verdict)

    covered = Enum.count(rows, &match?({_table, "covered"}, &1))

    Mix.shell().info(
      "summary: #{covered}/#{length(rows)} expected tables covered (#{violated(rows)} violated)"
    )

    Mix.shell().info(result_line(verdict))
  end

  # A table both expected to be audited and expected to be a gap. An error
  # finding can still make it needs_fix, so this reads the coverage entry.
  defp print_contradictions(rows, verdict) do
    gaps = for {:expected_uncovered, table} <- verdict.coverage, into: MapSet.new(), do: table

    Enum.each(rows, fn {table, _status} ->
      if MapSet.member?(gaps, table) do
        Mix.shell().info(
          "note: #{table} is in :expected_tables and in expected_uncovered_tables; " <>
            "remove it from one."
        )
      end
    end)
  end

  defp result_line(%Verdict{} = verdict) do
    "result: #{result_name(verdict.status)} (" <>
      "#{Verdict.count(verdict, :covered)} covered, " <>
      "#{Verdict.count(verdict, :needs_fix)} needs_fix, " <>
      "#{Verdict.count(verdict, :not_covered)} uncovered, " <>
      "#{Verdict.count(verdict, :expected_gap)} expected)"
  end

  defp result_name(:ready), do: "Ready"
  defp result_name(:not_ready), do: "Not ready"
  defp result_name(:empty), do: "No tables found"

  # Printed only when the task passes: whatever keeps the schema Not ready is
  # then in tables the host never listed.
  defp print_not_gated_tables(%Verdict{status: :not_ready} = verdict, expected) do
    blocking =
      Verdict.tables(verdict, :needs_fix) ++ Verdict.tables(verdict, :not_covered)

    names = Enum.sort(blocking -- expected)
    Mix.shell().info("not gated (not in :expected_tables): " <> Enum.join(names, ", "))
  end

  defp print_not_gated_tables(_verdict, _expected), do: :ok

  defp print_findings(%{gated: gated, not_gated: not_gated, warnings: warnings}) do
    Mix.shell().info("")
    Mix.shell().info("FINDINGS")

    printed = gated ++ warnings

    if printed == [] do
      Mix.shell().info("none")
    else
      print_finding_rows(printed)
    end

    _ =
      if not_gated != [] do
        Mix.shell().info("")
        Mix.shell().info("NOT GATED (table not in :expected_tables)")
        print_finding_rows(not_gated)
      end

    Mix.shell().info("")

    if gated == [] and not_gated == [] and warnings == [] do
      Mix.shell().info("findings: none")
    else
      Mix.shell().info(
        "findings: #{length(gated)} gated error(s), #{length(not_gated)} not-gated error(s), " <>
          "#{length(warnings)} warning(s)"
      )
    end
  end

  defp print_finding_rows(findings) do
    rows =
      Enum.map(findings, fn f ->
        {String.upcase(Atom.to_string(f.severity)), Atom.to_string(f.code),
         "#{f.schema}.#{f.table}", f.message}
      end)

    severity_w = max(8, rows |> Enum.map(&byte_size(elem(&1, 0))) |> Enum.max(fn -> 8 end))
    code_w = rows |> Enum.map(&byte_size(elem(&1, 1))) |> Enum.max(fn -> 4 end)
    code_w = max(code_w, byte_size("CODE"))
    table_w = rows |> Enum.map(&byte_size(elem(&1, 2))) |> Enum.max(fn -> 5 end)
    table_w = max(table_w, byte_size("TABLE"))

    header =
      String.pad_trailing("SEVERITY", severity_w) <>
        "  " <>
        String.pad_trailing("CODE", code_w) <>
        "  " <> String.pad_trailing("TABLE", table_w) <> "  MESSAGE"

    rule = String.duplicate("-", String.length(header))

    Mix.shell().info(header)
    Mix.shell().info(rule)

    for {severity, code, table, message} <- rows do
      Mix.shell().info(
        String.pad_trailing(severity, severity_w) <>
          "  " <>
          String.pad_trailing(code, code_w) <>
          "  " <> String.pad_trailing(table, table_w) <> "  " <> message
      )
    end
  end
end
