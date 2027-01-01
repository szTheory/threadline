defmodule ThreadlinePhoenixWeb.StorybookFixtureCoherenceTest do
  @moduledoc """
  Storybook fixtures show only cleanups and exports the library could have written.

  Records are found by their fields in whatever the fixture functions return, so a
  new fixture needs no entry here.
  """

  use ExUnit.Case, async: true

  alias Threadline.OperatorSurface.Presentation
  alias ThreadlinePhoenix.RecordCoherence
  alias ThreadlinePhoenixWeb.Storybook.Fixtures

  # The scenes, cleanup modes, section states and failure codes the fixture
  # functions accept.
  @arguments Fixtures.operation_cases() ++
               [:scheduled, :stopped, :off, :loaded, []] ++
               ~w(invalid_policy disabled Abandoned)

  @started ~U[2026-03-02 09:00:00.000000Z]
  @day_later ~U[2026-03-03 10:00:00.000000Z]

  # What each writer of a failed cleanup leaves: `Threadline.Retention` for a run
  # that fails while deleting or is refused before it starts, and
  # `Threadline.Retention.Pruner` for a worker that could not start and for the
  # sweep of unfinished runs.
  @deleting %{
    error_message: "prune_error",
    started_at: @started,
    completed_at: ~U[2026-03-02 09:00:38.000000Z],
    duration_ms: 38_000,
    deleted_count: 4_200,
    cutoff_at: ~U[2026-01-31 09:00:00.000000Z]
  }
  @refused %{
    error_message: "invalid_policy",
    started_at: nil,
    completed_at: @started,
    duration_ms: 0,
    deleted_count: 0,
    cutoff_at: nil
  }
  @abandoned_running %{
    error_message: "Abandoned",
    started_at: @started,
    completed_at: @day_later,
    duration_ms: nil,
    deleted_count: 1_500,
    cutoff_at: ~U[2026-01-31 09:00:00.000000Z]
  }
  @abandoned_queued %{
    error_message: "Abandoned",
    started_at: nil,
    completed_at: @day_later,
    duration_ms: nil,
    deleted_count: 0,
    cutoff_at: nil
  }

  setup_all do
    calls =
      for module <- fixture_modules(),
          {name, arity} <- module.__info__(:functions),
          arguments <- argument_lists(arity),
          {:ok, result} <- [call(module, name, arguments)] do
        {name, result}
      end

    records = calls |> Enum.flat_map(fn {_name, result} -> records(result, []) end) |> Enum.uniq()

    saved =
      for {_name, %{saved_results: %{rows: [_ | _] = rows}, runs: runs}} <- calls,
          uniq: true,
          do: {rows, Enum.map(runs, &elem(&1, 1))}

    %{
      saved: saved,
      called: calls |> Enum.map(&elem(&1, 0)) |> Enum.uniq(),
      runs: for({:run, run} <- records, do: run),
      jobs: for({:job, job} <- records, do: job)
    }
  end

  test "every cleanup and export fixture function is read", %{called: called} do
    unread =
      for module <- fixture_modules(),
          {name, _arity} <- module.__info__(:functions),
          Atom.to_string(name) =~ ~r/retention|cleanup|export/,
          name not in called,
          do: name

    assert unread == []
  end

  test "enough records are found for the rules to mean something", %{runs: runs, jobs: jobs} do
    assert length(runs) >= 9
    assert length(jobs) >= 6

    for status <- ~w(queued running completed failed) do
      assert Enum.any?(runs, &(&1.status == status)), "no #{status} cleanup fixture found"
    end

    for code <- ~w(prune_error invalid_policy disabled Abandoned) do
      assert Enum.any?(runs, &(&1.status == "failed" and &1.error_message == code)),
             "no cleanup fixture failed with #{code}"
    end

    for status <- ~w(pending running completed failed) do
      assert Enum.any?(jobs, &(&1.status == status)), "no #{status} export fixture found"
    end
  end

  describe "the cleanup rule for a failed run" do
    test "accepts what each writer leaves" do
      for writer <- [
            @deleting,
            # The worker could not start, so the run never did.
            %{@refused | error_message: "prune_error"},
            @refused,
            %{@refused | error_message: "disabled"},
            @abandoned_running,
            @abandoned_queued
          ] do
        assert RecordCoherence.run_problems(failed(writer)) == [], inspect(writer)
      end
    end

    test "rejects what no writer leaves" do
      for shape <- [
            %{@deleting | error_message: "timeout"},
            %{@deleting | error_message: nil},
            %{@deleting | completed_at: nil},
            %{@deleting | duration_ms: nil},
            %{@deleting | duration_ms: 12},
            %{@deleting | deleted_count: nil},
            %{@deleting | completed_at: ~U[2026-03-02 08:59:59.000000Z]},
            # A run that never started deleted nothing and took no time.
            %{@refused | error_message: "prune_error", deleted_count: 5},
            %{@refused | error_message: "prune_error", duration_ms: 12},
            %{@refused | started_at: @started},
            %{@refused | deleted_count: 3},
            %{@refused | duration_ms: 12},
            %{@refused | duration_ms: nil},
            %{@refused | completed_at: nil},
            %{@refused | cutoff_at: @started},
            %{@refused | error_message: "disabled", started_at: @started},
            %{@refused | error_message: "disabled", deleted_count: 3},
            %{@abandoned_running | duration_ms: 90_000_000},
            %{@abandoned_running | completed_at: nil},
            %{@abandoned_running | deleted_count: nil},
            %{@abandoned_running | cutoff_at: nil},
            # The sweep only takes a run that has waited a day.
            %{@abandoned_running | completed_at: ~U[2026-03-02 10:00:00.000000Z]},
            %{@abandoned_queued | completed_at: ~U[2026-03-02 10:00:00.000000Z]},
            %{@abandoned_queued | deleted_count: 3},
            %{@abandoned_queued | duration_ms: 0},
            %{@abandoned_queued | cutoff_at: @started}
          ] do
        assert RecordCoherence.run_problems(failed(shape)) != [], inspect(shape)
      end
    end
  end

  defp failed(attrs) do
    Map.merge(%{id: "made", status: "failed", origin: "manual", inserted_at: @started}, attrs)
  end

  test "a finished export without an expiry is not one the library writes" do
    completed = %{
      id: "made",
      status: "completed",
      started_at: @started,
      completed_at: @day_later,
      file_path: "made.csv",
      error_message: nil,
      expires_at: @day_later
    }

    failed = %{completed | status: "failed", completed_at: nil, error_message: "prune_error"}

    for job <- [completed, failed] do
      assert RecordCoherence.job_problems(job) == []
      assert RecordCoherence.job_problems(%{job | expires_at: nil}) != []
    end
  end

  test "an export shown as ready to download has not expired" do
    for scene <- [:ordinary, :many] do
      completed = Enum.filter(export_jobs(Fixtures.operations_exports(scene)), & &1.file_path)
      assert completed != []

      for job <- completed do
        assert Presentation.export_readiness(job) == :ready, inspect({scene, job.expires_at})
        assert DateTime.compare(job.expires_at, DateTime.utc_now()) == :gt
      end
    end

    [expired] = export_jobs(Fixtures.operations_exports_with_expired_file())

    assert Presentation.export_readiness(expired) == :unavailable
    assert DateTime.compare(expired.expires_at, DateTime.utc_now()) == :lt
  end

  # Saved results sit beside the log of cleanups, to be matched to one by time.
  test "each saved result shown with a cleanup log was recorded during a listed cleanup",
       %{saved: saved} do
    assert saved != []

    for {results, runs} <- saved, result <- results do
      assert Enum.any?(runs, fn run ->
               run.status == "completed" and
                 DateTime.compare(run.started_at, result.recorded_at) != :gt and
                 DateTime.compare(result.recorded_at, run.completed_at) != :gt
             end),
             "no listed cleanup was running at #{result.recorded_at}"
    end
  end

  # `threadline_retention_runs` keys a run by a UUID and counts into an `integer`.
  test "cleanup fixtures hold values the table can hold", %{runs: runs} do
    for run <- runs do
      assert {:ok, _} = Ecto.UUID.cast(run.id), inspect(run.id)
      assert is_nil(run.deleted_count) or run.deleted_count <= 2_147_483_647, inspect(run.id)
    end
  end

  test "cleanup fixtures are records the library writes", %{runs: runs} do
    assert Enum.flat_map(runs, &RecordCoherence.run_problems/1) == []
  end

  test "export fixtures are records the library writes", %{jobs: jobs} do
    assert Enum.flat_map(jobs, &RecordCoherence.job_problems/1) == []
  end

  defp export_jobs(scene), do: Enum.flat_map(scene.job_groups, & &1.jobs)

  defp fixture_modules do
    {:ok, modules} = :application.get_key(:threadline_phoenix, :modules)

    modules =
      Enum.filter(modules, fn module ->
        name = inspect(module)

        String.starts_with?(name, "ThreadlinePhoenixWeb.Storybook.") and
          String.ends_with?(name, "Fixtures")
      end)

    Enum.each(modules, &Code.ensure_loaded!/1)
    modules
  end

  defp argument_lists(0), do: [[]]

  defp argument_lists(arity) do
    for argument <- @arguments, rest <- argument_lists(arity - 1), do: [argument | rest]
  end

  # Most combinations fit no function. The test above fails if a cleanup or export
  # function is left with none that fits.
  defp call(module, name, arguments) do
    {:ok, apply(module, name, arguments)}
  rescue
    _error -> :not_these_arguments
  end

  defp records(%{status: _, deleted_count: _} = run, found), do: [{:run, run} | found]
  defp records(%{status: _, query_params: _} = job, found), do: [{:job, job} | found]
  defp records(%{} = map, found), do: map |> Map.values() |> Enum.reduce(found, &records/2)
  defp records([head | tail], found), do: records(tail, records(head, found))
  defp records(tuple, found) when is_tuple(tuple), do: records(Tuple.to_list(tuple), found)
  defp records(_other, found), do: found
end
