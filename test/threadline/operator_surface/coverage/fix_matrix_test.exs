if Code.ensure_loaded?(Phoenix.LiveView) do
  defmodule Threadline.OperatorSurface.Coverage.FixMatrixTest do
    @moduledoc """
    Whatever a Coverage row offers to copy, used as its line says, never leaves
    a table recorded less or twice, and the migration it writes runs on a
    database without the hand-made changes. One test per trigger setup; see
    `Threadline.Test.CoverageFixMatrix`.
    """

    # async: false: creates schemas, changes application env, and runs a Mix
    # task and the migrations it writes.
    use ExUnit.Case, async: false

    alias Threadline.Test.CoverageFixMatrix, as: Matrix
    alias Threadline.Test.CoverageFixScenarios
    alias Threadline.Test.MigrationHarness, as: Harness

    setup do
      shell = Mix.shell()
      Mix.shell(Mix.Shell.Process)
      config = Application.fetch_env(:threadline, :trigger_capture)

      tmp =
        Path.join(
          System.tmp_dir!(),
          "threadline-fix-matrix-#{System.unique_integer([:positive])}"
        )

      File.mkdir_p!(tmp)

      on_exit(fn ->
        Mix.shell(shell)

        case config do
          {:ok, value} -> Application.put_env(:threadline, :trigger_capture, value)
          :error -> Application.delete_env(:threadline, :trigger_capture)
        end

        Harness.cleanup!(Harness.migration_files(tmp))
        Matrix.reset!()
        File.rm_rf!(tmp)
      end)

      {:ok, tmp: tmp}
    end

    for setup <- CoverageFixScenarios.all() do
      @setup_under_test setup

      test setup.name, %{tmp: tmp} do
        violations = Matrix.violations(@setup_under_test, tmp)

        assert violations == [], Enum.join(violations, "\n")
      end
    end
  end
end
