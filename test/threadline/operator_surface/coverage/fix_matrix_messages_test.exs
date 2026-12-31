if Code.ensure_loaded?(Phoenix.LiveView) do
  defmodule Threadline.OperatorSurface.Coverage.FixMatrixMessagesTest do
    @moduledoc """
    Whatever a finding message says to run, run as written and alone, never
    leaves a table recorded less or twice, or storing a hidden value, and its
    migration runs on a database without the hand-made changes. See
    `Threadline.Test.CoverageFixMessages`.
    """

    # async: false: creates schemas, changes application env, and runs a Mix
    # task and the migrations it writes.
    use ExUnit.Case, async: false

    alias Threadline.Test.CoverageFixMatrix, as: Matrix
    alias Threadline.Test.CoverageFixMessages, as: Messages
    alias Threadline.Test.CoverageFixScenarios

    setup {Matrix, :setup_matrix}

    # A second hand-added trigger: following one message must not double.
    @setups Enum.filter(
              CoverageFixScenarios.all(),
              &(&1.name in ["plain: own off, added two", "plain: own old_insert_only, added copy"])
            )

    for setup <- @setups do
      @setup_under_test setup

      test setup.name, %{tmp: tmp} do
        violations =
          for {_code, sentence} <- Messages.follow(@setup_under_test, tmp).violations,
              do: sentence

        assert violations == [], Enum.join(violations, "\n")
      end
    end

    test "a message that leaves the fix to hand causes no action" do
      for message <- [
            "s.t: the capture trigger \"a\" is disabled. Fix this by hand: a differs.",
            "s.t: 2 triggers. Fix: keep one of these triggers and remove the others in " <>
              "your own migration; removing all of them stops recording.",
            "s.t: stale. Fix: regenerate capture for this table, then mix ecto.migrate."
          ] do
        assert Messages.action(message) == :none
      end
    end

    test "a generator command the runner cannot parse is not silently skipped" do
      for message <- [
            "s.t: stale. Fix: mix threadline.gen.triggers --tables s.t --force, then mix ecto.migrate.",
            "s.t: stale. Run mix threadline.gen.triggers --tables s.t, then mix ecto.migrate.",
            "s.t: stale. Fix: mix threadline.gen.triggers --tables s.t, then mix ecto.migrate. Also X.",
            "s.t: stale. Fix: DROP TRIGGER a ON s.t; then DROP TABLE s.t."
          ] do
        assert {:unreadable, ^message} = Messages.action(message)
      end
    end
  end
end
