if Code.ensure_loaded?(Phoenix.LiveView) do
  defmodule Threadline.OperatorSurface.Coverage.FixMatrixPartitionTest do
    @moduledoc """
    The same bar as `FixMatrixTest`, for every state of a partitioned table's
    trigger against every state of two partitions.
    """

    # async: false: creates schemas, changes application env, and runs a Mix
    # task and the migrations it writes.
    use ExUnit.Case, async: false

    alias Threadline.Test.CoverageFixMatrix, as: Matrix
    alias Threadline.Test.CoverageFixScenarios

    setup {Matrix, :setup_matrix}

    for setup <- CoverageFixScenarios.partition_cross() do
      @setup_under_test setup

      test setup.name, %{tmp: tmp} do
        violations = Matrix.violations(@setup_under_test, tmp)

        assert violations == [], Enum.join(violations, "\n")
      end
    end
  end
end
