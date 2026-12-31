if Code.ensure_loaded?(Phoenix.LiveView) do
  defmodule Threadline.OperatorSurface.Coverage.FixMatrixMessagesTest do
    @moduledoc """
    Whatever a finding message says to run, run as written and alone, never
    leaves a table recorded less or twice, or storing a hidden value, and its
    migration runs on a database without the hand-made changes. One test per
    trigger setup; see `Threadline.Test.CoverageFixMessages`.
    """

    # async: false: creates schemas, changes application env, and runs a Mix
    # task and the migrations it writes.
    use ExUnit.Case, async: false

    alias Threadline.Test.CoverageFixMatrix, as: Matrix
    alias Threadline.Test.CoverageFixMessages, as: Messages
    alias Threadline.Test.CoverageFixScenarios

    @setups CoverageFixScenarios.all() ++ CoverageFixScenarios.partition_cross()

    # A run of every setup runs at least this much, so a message that stops being
    # read, or a setup list that shrinks, cannot pass by doing nothing.
    @command_floor 90
    # Commands run only after the step their message names was taken.
    @after_a_step_floor 10
    @sql_floor 300

    # Every code whose message can carry a command.
    @command_codes [
      :pk_drift,
      :legacy_trigger_no_pk_args,
      :capture_trigger_incomplete,
      :capture_trigger_disabled,
      :duplicate_capture_trigger,
      :shared_capture_function
    ]

    # Places in the tally, after one for each code.
    @followed length(@command_codes) + 1
    @commands @followed + 1
    @after_a_step @commands + 1
    @sql @after_a_step + 1

    setup_all do
      tally = :counters.new(@sql, [])
      on_exit(fn -> assert_ran_enough(tally) end)

      %{tally: tally}
    end

    setup {Matrix, :setup_matrix}

    for setup <- @setups do
      @setup_under_test setup

      test setup.name, %{tmp: tmp, tally: tally} do
        result = Messages.follow(@setup_under_test, tmp)
        count(tally, result)

        violations = for {_code, sentence} <- result.violations, do: sentence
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

    test "a command comes with the steps the message names before it" do
      command = "mix threadline.gen.triggers --tables s.t, then mix ecto.migrate."
      none = %{start: [], end: []}

      add =
        "First add a primary key, or name a unique index as primary_key: in " <>
          ":trigger_capture and restart your app."

      remove = "Remove primary_key: from this table's :trigger_capture entry."

      for {message, steps} <- [
            {"s.t: stale. Fix: #{command}", []},
            {"s.t: stale. Fix: #{add} After that, run #{command}", [add_key: nil]},
            {"s.t: stale. Fix s.u too before you run this. Its row says how. " <>
               "After that, run #{command}", [fix_too: "s.u"]},
            {"s.t: stale. #{remove} Fix: #{command}", [remove_override: nil]},
            {"s.t: stale. Declare one with: config x, backed by a unique index over " <>
               "NOT NULL columns. Fix: #{command}", [declare_key: nil]}
          ] do
        assert {:command, ["s.t"], ^none, ^steps} = Messages.action(message)
      end
    end

    test "a step the runner does not know is not silently skipped" do
      command = "mix threadline.gen.triggers --tables s.t, then mix ecto.migrate."

      for message <- [
            "s.t: stale. Fix: First vacuum the table. After that, run #{command}",
            "s.t: stale. Fix: First vacuum the table. Fix s.u too before you run this. " <>
              "Its row says how. After that, run #{command}"
          ] do
        assert {:unreadable, ^message} = Messages.action(message)
      end
    end

    test "a generator command the runner cannot parse is not silently skipped" do
      command = "mix threadline.gen.triggers --tables s.t"

      for message <- [
            "s.t: stale. Fix: #{command} --force, then mix ecto.migrate.",
            "s.t: stale. Run #{command}, then mix ecto.migrate.",
            "s.t: stale. Fix: #{command}, then mix ecto.migrate. Also X.",
            "s.t: stale. Fix: DROP TRIGGER a ON s.t; then DROP TABLE s.t."
          ] do
        assert {:unreadable, ^message} = Messages.action(message)
      end
    end

    defp count(tally, result) do
      :counters.add(tally, @followed, 1)
      :counters.add(tally, @commands, result.commands)
      :counters.add(tally, @after_a_step, result.after_a_step)
      :counters.add(tally, @sql, result.sql)

      for code <- result.command_codes do
        :counters.add(tally, Enum.find_index(@command_codes, &(&1 == code)) + 1, 1)
      end
    end

    # A run of some of the setups is held to nothing.
    defp assert_ran_enough(tally) do
      if :counters.get(tally, @followed) == length(@setups) do
        assert :counters.get(tally, @commands) >= @command_floor
        assert :counters.get(tally, @after_a_step) >= @after_a_step_floor
        assert :counters.get(tally, @sql) >= @sql_floor

        unrun =
          for {code, at} <- Enum.with_index(@command_codes, 1),
              :counters.get(tally, at) == 0,
              do: code

        assert unrun == []
      end
    end
  end
end
