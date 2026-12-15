defmodule Mix.Tasks.Threadline.GenRetentionRunProvenanceTest do
  # async: false — the task writes relative to the working directory and reads
  # the global :storage_schema application env, and both are VM-wide.
  use ExUnit.Case, async: false

  alias Mix.Tasks.Threadline.Gen.RetentionRunProvenance

  @migrations "priv/repo/migrations"

  setup do
    previous_shell = Mix.shell()
    previous_schema = Application.fetch_env(:threadline, :storage_schema)
    Mix.shell(Mix.Shell.Process)

    tmp =
      Path.join(
        System.tmp_dir!(),
        "threadline-gen-provenance-#{System.unique_integer([:positive])}"
      )

    File.mkdir_p!(tmp)

    on_exit(fn ->
      Mix.shell(previous_shell)

      case previous_schema do
        {:ok, value} -> Application.put_env(:threadline, :storage_schema, value)
        :error -> Application.delete_env(:threadline, :storage_schema)
      end

      File.rm_rf!(tmp)
    end)

    %{tmp: tmp}
  end

  defp run(tmp, args) do
    File.cd!(tmp, fn -> RetentionRunProvenance.run(args) end)
    drain([])
  end

  defp drain(acc) do
    receive do
      {:mix_shell, :info, [msg]} -> drain([msg | acc])
    after
      0 -> acc |> Enum.reverse() |> Enum.join("\n")
    end
  end

  defp generated(tmp) do
    [tmp, @migrations, "**", "*_threadline_retention_run_provenance.exs"]
    |> Path.join()
    |> Path.wildcard()
  end

  test "writes one idempotent migration that targets the configured storage schema", %{tmp: tmp} do
    Application.put_env(:threadline, :storage_schema, "audit_store")

    run(tmp, ["--migrations-path", @migrations])

    assert [file] = generated(tmp)
    content = File.read!(file)

    assert content =~ ~s|ALTER TABLE "audit_store"."threadline_retention_runs"|
    assert content =~ "ADD COLUMN IF NOT EXISTS origin text"
    assert content =~ "ADD COLUMN IF NOT EXISTS cutoff_at timestamptz"
    assert content =~ "DROP COLUMN IF EXISTS origin"
    assert {:ok, _quoted} = Code.string_to_quoted(content)
  end

  test "a second run writes nothing and names the existing file", %{tmp: tmp} do
    run(tmp, ["--migrations-path", @migrations])
    assert [file] = generated(tmp)

    output = run(tmp, ["--migrations-path", @migrations])

    assert generated(tmp) == [file]
    assert output =~ "already exists"
    assert output =~ Path.basename(file)
  end

  test "rejects unknown options", %{tmp: tmp} do
    assert_raise Mix.Error, ~r/Unknown options/, fn -> run(tmp, ["--bogus"]) end
  end
end
