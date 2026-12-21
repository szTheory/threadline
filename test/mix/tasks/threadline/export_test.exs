defmodule Mix.Tasks.Threadline.ExportTest do
  alias Threadline.Test.Txid
  use Threadline.DataCase

  import ExUnit.CaptureIO

  alias Mix.Tasks.Threadline.Export
  alias Threadline.Capture.{AuditChange, AuditTransaction}

  @repo Threadline.Test.Repo

  test "dry-run prints matching row count without raising" do
    tname = "mix_export_task_#{:erlang.unique_integer([:positive])}"

    txn =
      @repo.insert!(
        AuditTransaction.changeset(%{
          txid: Txid.next(),
          occurred_at: DateTime.utc_now()
        }),
        repo_opts()
      )

    @repo.insert!(
      AuditChange.changeset(%{
        table_schema: "public",
        table_name: tname,
        table_pk: %{"id" => "1"},
        op: "insert",
        data_after: %{},
        captured_at: DateTime.utc_now(),
        transaction_id: txn.id
      }),
      repo_opts()
    )

    out =
      capture_io(fn ->
        Export.run(["--dry-run", "--table", tname])
      end)

    assert out =~ "matching_rows=1"
    assert out =~ "count"
  end
end
