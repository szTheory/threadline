defmodule ThreadlinePhoenixWeb.StorybookFixtureCoherenceTest do
  @moduledoc """
  Storybook fixtures show only cleanups and exports the library could have written.

  Records are found by their fields in whatever the fixture functions return, so a
  new fixture needs no entry here.
  """

  use ExUnit.Case, async: true

  alias ThreadlinePhoenix.RecordCoherence
  alias ThreadlinePhoenixWeb.Storybook.Fixtures

  # The scenes, cleanup modes and section states the fixture functions accept.
  @arguments Fixtures.operation_cases() ++ [:scheduled, :stopped, :off, :loaded, []]

  setup_all do
    calls =
      for module <- fixture_modules(),
          {name, arity} <- module.__info__(:functions),
          arguments <- argument_lists(arity),
          {:ok, result} <- [call(module, name, arguments)] do
        {name, result}
      end

    records = calls |> Enum.flat_map(fn {_name, result} -> records(result, []) end) |> Enum.uniq()

    %{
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

    for status <- ~w(queued completed failed) do
      assert Enum.any?(runs, &(&1.status == status)), "no #{status} cleanup fixture found"
    end

    for status <- ~w(pending running completed failed) do
      assert Enum.any?(jobs, &(&1.status == status)), "no #{status} export fixture found"
    end
  end

  test "cleanup fixtures are records the library writes", %{runs: runs} do
    assert Enum.flat_map(runs, &RecordCoherence.run_problems/1) == []
  end

  test "export fixtures are records the library writes", %{jobs: jobs} do
    assert Enum.flat_map(jobs, &RecordCoherence.job_problems/1) == []
  end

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
