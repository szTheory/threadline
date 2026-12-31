if Code.ensure_loaded?(Phoenix.LiveView) do
  defmodule Threadline.OperatorSurface.Coverage.FixMatrixTest do
    @moduledoc """
    Whatever a Coverage row asks for, done as it says, never leaves a table
    recorded less or twice, leads a table with a fix to Covered, and runs on a
    database without the hand-made changes. One test per trigger setup; see
    `Threadline.Test.CoverageFixMatrix`.
    """

    # async: false: creates schemas, changes application env, and runs a Mix
    # task and the migrations it writes.
    use ExUnit.Case, async: false

    alias Threadline.Test.CoverageFixMatrix, as: Matrix
    alias Threadline.Test.CoverageFixScenarios

    setup {Matrix, :setup_matrix}

    for setup <- CoverageFixScenarios.all() do
      @setup_under_test setup

      test setup.name, %{tmp: tmp} do
        violations = Matrix.violations(@setup_under_test, tmp)

        assert violations == [], Enum.join(violations, "\n")
      end
    end
  end
end
