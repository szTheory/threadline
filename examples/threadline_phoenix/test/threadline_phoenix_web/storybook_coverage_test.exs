defmodule ThreadlinePhoenixWeb.StorybookCoverageTest do
  @moduledoc """
  Fails when a shared component ships with neither a story nor a named entry in
  `ThreadlinePhoenixWeb.StorybookCoverageManifest`. No browser, no database.
  """
  use ExUnit.Case, async: true

  alias Threadline.OperatorSurface.UI
  alias ThreadlinePhoenixWeb.StorybookCoverage, as: Coverage
  alias ThreadlinePhoenixWeb.StorybookCoverageManifest, as: Manifest

  @kept {:component, Made.UI, :kept}
  @new {:component, Made.UI, :new}
  @gone {:component, Made.UI, :gone}

  describe "compare/3 on made-up inputs" do
    test "names something with no story and no entry" do
      assert Coverage.compare([@kept, @new], MapSet.new([@kept]), []) == [{:missing, @new}]
    end

    test "names a pending or exempt entry that now has a story" do
      manifest = [{@kept, {:pending, 274}}, {@new, {:exempt, "Nothing to draw."}}]

      assert Coverage.compare([@kept, @new], MapSet.new([@kept, @new]), manifest) ==
               [{:now_covered, @kept}, {:now_covered, @new}]
    end

    test "names an entry for something that no longer exists" do
      manifest = [{@gone, {:pending, 274}}]

      assert Coverage.compare([@kept], MapSet.new([@kept]), manifest) == [{:unknown, @gone}]
    end

    test "names a blank reason" do
      manifest = [{@kept, {:exempt, "  \n"}}, {@new, {:exempt, nil}}]

      assert Coverage.compare([@kept, @new], MapSet.new(), manifest) ==
               [{:blank_reason, @kept}, {:blank_reason, @new}]
    end

    test "names a pending entry with no closing phase, and a subject listed twice" do
      manifest = [{@kept, {:pending, 299}}, {@new, {:pending, 274}}, {@new, {:pending, 275}}]

      assert Coverage.compare([@kept, @new], MapSet.new(), manifest) ==
               [{:unknown_phase, @kept}, {:duplicate, @new}]
    end

    test "passes when every gap is listed" do
      manifest = [{@new, {:pending, 274}}, {@gone, {:exempt, "Nothing to draw."}}]

      assert Coverage.compare([@kept, @new, @gone], MapSet.new([@kept]), manifest) == []
    end

    test "tells the reader what to do about each problem" do
      report =
        Coverage.report([{:missing, @new}, {:now_covered, @kept}, {:unknown, @gone}])

      assert report =~ "Made.UI.new/1 has no story"
      assert report =~ "Add a story"
      assert report =~ "pending"
      assert report =~ "exempt"
      assert report =~ "Made.UI.kept/1 now has a story"
      assert report =~ "Delete its entry"
      assert report =~ "Made.UI.gone/1"
      assert report =~ "does not exist"
    end
  end

  describe "primitives" do
    @adapter """
    defmodule Made.Storybook.Adapter do
      alias Threadline.OperatorSurface.UI

      def wrapped(assigns), do: UI.Actions.link(assigns)
    end
    """

    test "a story whose def function names a primitive covers it, through aliases and adapters" do
      env = Coverage.env([@adapter])

      direct =
        story(env, """
        alias Threadline.OperatorSurface.UI
        def function, do: &UI.Display.avatar/1
        """)

      wrapped =
        story(env, """
        alias Made.Storybook.Adapter
        def function, do: &Adapter.wrapped/1
        """)

      covered = Coverage.covered_components([component(UI.Display, :avatar)], [direct])
      assert covered == MapSet.new([{:component, UI.Display, :avatar}])

      assert wrapped.declares == {UI.Actions, :link}
    end

    test "a primitive with no story is reported by name" do
      inventory = [component(UI.Display, :avatar), component(UI.Display, :badge)]

      env = Coverage.env([])

      drawn_elsewhere =
        story(env, """
        alias Threadline.OperatorSurface.UI
        def function, do: &UI.Display.avatar/1
        def template, do: "<UI.Display.badge>Active</UI.Display.badge>"
        """)

      covered = Coverage.covered_components(inventory, [drawn_elsewhere])

      assert Coverage.compare(Enum.map(inventory, &Coverage.subject/1), covered, []) ==
               [{:missing, {:component, UI.Display, :badge}}]
    end

    setup do
      %{tree: Coverage.read_tree()}
    end

    test "every primitive in the real tree has a story or a named entry", %{tree: tree} do
      primitives = Enum.filter(tree.components, &Coverage.primitive?(&1.module))
      inventory = Enum.map(primitives, &Coverage.subject/1)
      covered = Coverage.covered_components(primitives, tree.stories)
      problems = Coverage.compare(inventory, covered, Manifest.entries())

      assert problems == [], Coverage.report(problems)
    end

    test "the real tree is not read as empty", %{tree: tree} do
      assert length(tree.stories) >= 100
      assert length(tree.components) >= 50
      assert length(Enum.uniq_by(tree.components, & &1.module)) >= 8

      for {module, name} <- [
            {UI.Actions, :button},
            {UI.Overlay, :clipboard_toast_templates},
            {Threadline.OperatorSurface.Script, :js}
          ] do
        assert Enum.any?(tree.components, &(&1.module == module and &1.name == name)),
               "expected #{inspect(module)}.#{name}/1 in the inventory"
      end
    end
  end

  defp component(module, name), do: %{module: module, name: name, attrs: []}

  defp story(env, body) do
    Coverage.read_story(
      "components/made/up.story.exs",
      "defmodule Made.UpStory do\n#{body}\nend",
      env
    )
  end
end
