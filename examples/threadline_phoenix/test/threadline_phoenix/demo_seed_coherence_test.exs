defmodule ThreadlinePhoenix.DemoSeedCoherenceTest do
  @moduledoc """
  The seeded demo holds only cleanups, exports and results that read as real ones.
  """

  use ThreadlinePhoenix.DataCase, async: false

  @moduletag :demo_contract

  alias Threadline.Governance.{EvidenceRecord, ExportJob, RetentionRun}
  alias Threadline.StorageSchema
  alias ThreadlinePhoenix.Demo.Reset
  alias ThreadlinePhoenix.RecordCoherence

  setup do
    Ecto.Adapters.SQL.Sandbox.unboxed_run(Repo, fn ->
      assert :ok = Reset.run()
    end)
  end

  test "seeded cleanups are records the library writes" do
    runs = all(RetentionRun)

    assert length(runs) >= 3
    assert Enum.any?(runs, &(&1.status == "failed"))
    assert Enum.flat_map(runs, &RecordCoherence.run_problems/1) == []
  end

  # An unfinished cleanup disables Estimate deletions and Start the cleanup, and
  # nothing in the demo would ever finish one.
  test "no seeded cleanup is left unfinished" do
    assert Enum.filter(all(RetentionRun), &(&1.status in ~w(queued running))) == []
  end

  test "seeded exports are records the library writes" do
    jobs = all(ExportJob)

    assert length(jobs) >= 5
    assert Enum.flat_map(jobs, &RecordCoherence.job_problems/1) == []
  end

  test "seeded results use statuses that read as outcomes" do
    records = all(EvidenceRecord)
    statuses = records |> Enum.map(& &1.summary_status) |> Enum.uniq()

    assert length(records) >= 8
    assert statuses -- ~w(queued pending running completed failed) == []

    cleanup_statuses =
      for %{subject: "retention_run"} = record <- records, do: record.summary_status

    assert cleanup_statuses != []
    assert cleanup_statuses -- RecordCoherence.run_statuses() == []
  end

  defp all(schema) do
    Ecto.Adapters.SQL.Sandbox.unboxed_run(Repo, fn ->
      Repo.all(schema, StorageSchema.repo_opts())
    end)
  end
end
