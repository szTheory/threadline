defmodule ThreadlinePhoenixWeb.StorybookCoverageTest do
  @moduledoc """
  Fails when a shared component, a declared variant or an operator screen ships
  with neither a story nor a named entry in
  `ThreadlinePhoenixWeb.StorybookCoverageManifest`. No browser, no database.
  """
  use ExUnit.Case, async: true

  alias PhoenixStorybook.Stories.{Variation, VariationGroup}

  alias Threadline.OperatorSurface.{Live, UI}
  alias ThreadlinePhoenixWeb.StorybookCoverage, as: Coverage
  alias ThreadlinePhoenixWeb.StorybookCoverageManifest, as: Manifest

  @kept {:component, Made.UI, :kept}
  @new {:component, Made.UI, :new}
  @gone {:component, Made.UI, :gone}

  setup_all do
    %{tree: Coverage.read_tree()}
  end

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
      alias Threadline.OperatorSurface.{Live, UI}

      def wrapped(assigns), do: UI.Actions.link(assigns)
    end
    """

    test "a story whose def function names a primitive covers it, through aliases and adapters" do
      env = Coverage.env([@adapter])

      direct =
        story(env, """
        alias Threadline.OperatorSurface.{Live, UI}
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
        alias Threadline.OperatorSurface.{Live, UI}
        def function, do: &UI.Display.avatar/1
        def template, do: "<UI.Display.badge>Active</UI.Display.badge>"
        """)

      covered = Coverage.covered_components(inventory, [drawn_elsewhere])

      assert Coverage.compare(Enum.map(inventory, &Coverage.subject/1), covered, []) ==
               [{:missing, {:component, UI.Display, :badge}}]
    end
  end

  describe "variants" do
    setup do
      env = Coverage.env([])

      badge =
        story(env, """
        alias Threadline.OperatorSurface.UI
        def function, do: &UI.Display.badge/1
        def template, do: "<.psb-variation /><UI.Display.badge variant=\\"accent\\">x</UI.Display.badge>"
        """)

      badge =
        Coverage.with_variations(badge, [
          %Variation{id: :info, attributes: %{variant: "info"}},
          %VariationGroup{
            id: :more,
            variations: [%Variation{id: :warning, attributes: %{variant: "warning"}}]
          }
        ])

      %{env: env, badge: badge}
    end

    test "a value is covered when its story sets it, or it is the default", %{badge: badge} do
      values = ~w(info warning accent danger neutral)
      variants = for value <- values, do: variant(UI.Display, :badge, :variant, value, "neutral")

      assert covered_values(variants, [badge]) == ~w(accent info neutral warning)
    end

    test "a value set on the variation tag in the template counts", %{env: env} do
      drawer =
        story(env, """
        alias Threadline.OperatorSurface.UI
        def function, do: &UI.Overlay.drawer/1
        def template, do: "<.psb-variation motion={:immediate} />"
        """)

      variants = [variant(UI.Overlay, :drawer, :motion, :immediate, :standard)]

      assert covered_values(variants, [drawer]) == [:immediate]
    end

    test "with no story of its own, not even the default is covered", %{badge: badge} do
      variants = [
        variant(UI.Actions, :button, :variant, "info", "secondary"),
        variant(UI.Actions, :button, :variant, "secondary", "secondary")
      ]

      assert covered_values(variants, [badge]) == []
    end

    test "a new value of a covered component is reported by name", %{badge: badge} do
      variants = [variant(UI.Display, :badge, :variant, "new", "neutral")]
      covered = Coverage.covered_variants(variants, [badge])

      report =
        Coverage.report(Coverage.compare(Enum.map(variants, &Coverage.subject/1), covered, []))

      assert report =~ ~s|UI.Display.badge/1 variant="new" has no story|
    end
  end

  describe "patterns and areas" do
    @preview """
    defmodule Made.Storybook.Preview do
      use Phoenix.Component
      alias Threadline.OperatorSurface.Live.TimelineLive.{Changes, Filters}
      alias Threadline.OperatorSurface.Live.TransactionLive

      def results(assigns) do
        ~H\"\"\"
        <.rows />
        \"\"\"
      end

      defp rows(assigns), do: ~H|<Changes.change_list />|

      def filters(assigns), do: ~H|<Filters.filter_form />|

      def summary(assigns), do: TransactionLive.transaction_summary(assigns)
    end
    """

    test "a story covers what it names, through aliases, tags and delegates" do
      env = Coverage.env([])

      section =
        story(env, """
        alias Threadline.OperatorSurface.Live.{CoverageLive, EvidenceLive}
        alias Threadline.OperatorSurface.Live.TimelineLive.Filters, as: Narrowing

        def render(assigns) do
          ~H\"\"\"
          <%!-- <Narrowing.results_error /> --%>
          <CoverageLive.coverage_table />
          <Narrowing.results_empty />
          <EvidenceLive.saved_evidence />
          \"\"\"
        end
        """)

      areas = [
        component(Live.CoverageLive.Rows, :coverage_table),
        component(Live.EvidenceLive, :saved_evidence),
        component(Live.TimelineLive.Filters, :results_empty),
        component(Live.TimelineLive.Filters, :results_error)
      ]

      assert covered_names(areas, [section]) == [:coverage_table, :results_empty, :saved_evidence]
    end

    test "a preview module counts for the function the story calls, and no other" do
      env = Coverage.env([@preview])

      section =
        story(env, """
        alias Made.Storybook.Preview
        def render(assigns), do: ~H|<Preview.results />|
        def other(assigns), do: Preview.summary(assigns)
        """)

      areas = [
        component(Live.TimelineLive.Changes, :change_list),
        component(Live.TimelineLive.Filters, :filter_form),
        component(Live.TransactionLive, :transaction_summary)
      ]

      assert covered_names(areas, [section]) == [:change_list, :transaction_summary]
    end

    test "being drawn in a screen or a user flow does not count" do
      env = Coverage.env([@preview])

      body = """
      alias Made.Storybook.Preview
      def render(assigns), do: ~H|<Preview.results />|
      """

      areas = [component(Live.TimelineLive.Changes, :change_list)]

      for dir <- ~w(screens/made user_flows) do
        assert covered_names(areas, [story(env, body, dir)]) == []
      end

      for dir <- ~w(components/made groups sections) do
        assert covered_names(areas, [story(env, body, dir)]) == [:change_list]
      end
    end
  end

  describe "screens" do
    test "are the live routes under /audit, one per module and action" do
      routes = [
        route("/audit", Live.StartLive, :index),
        route("/audit/timeline", Live.TimelineLive, :index),
        route("/audit/again", Live.TimelineLive, :index),
        route("/audit/__stress", Live.StressLive, :index),
        route("/auditor", Made.Live, :index),
        route("/users/log_in", Made.Live, :new),
        %{path: "/audit/theme", metadata: %{}}
      ]

      assert Coverage.live_screens(routes) == [
               {:screen, Live.StartLive, :index},
               {:screen, Live.TimelineLive, :index},
               {:screen, Live.StressLive, :index}
             ]
    end

    test "a route needs a mapped folder that holds a story" do
      screens = for action <- [:index, :new, :show], do: {:screen, Made.Live, action}
      folders = %{{Made.Live, :index} => "made", {Made.Live, :new} => "made/new"}

      covered = Coverage.covered_screens(screens, folders, MapSet.new(["made"]))
      report = Coverage.report(Coverage.compare(screens, covered, []))

      assert covered == MapSet.new([{:screen, Made.Live, :index}])
      assert report =~ "screen Made.Live :new has no story"
      assert report =~ "screen Made.Live :show has no story"
    end

    test "a story folder no route owns, and a mapping for no route, are reported" do
      screens = [{:screen, Made.Live, :index}]
      folders = %{{Made.Live, :index} => "made", {Made.Live, :gone} => "gone"}

      assert Coverage.folder_problems(screens, folders, MapSet.new(["made", "stray"])) == [
               {:unmapped_folder, "stray"},
               {:unknown, {:screen, Made.Live, :gone}}
             ]
    end
  end

  describe "the real tree" do
    test "every component, variant and screen has a story or a named entry", %{tree: tree} do
      problems = Coverage.problems(tree, Manifest.entries(), Manifest.screen_folders())

      assert problems == [], Coverage.report(problems)
    end

    test "leaves no story for a later phase to write" do
      assert Enum.reject(Manifest.entries(), &match?({_, {:exempt, _}}, &1)) == []
    end

    test "is not read as empty", %{tree: tree} do
      assert length(tree.stories) >= 100
      assert length(tree.components) >= 50
      assert length(Enum.uniq_by(tree.components, & &1.module)) >= 8
      assert length(Coverage.variants(tree.components)) >= 30
      assert length(tree.screens) >= 10
      assert MapSet.size(tree.screen_folders) >= 8
      assert map_size(tree.env.previews) >= 5

      for {module, name} <- [
            {UI.Actions, :button},
            {UI.Overlay, :clipboard_toast_templates},
            {Threadline.OperatorSurface.Script, :js}
          ] do
        assert Enum.any?(tree.components, &(&1.module == module and &1.name == name)),
               "expected #{inspect(module)}.#{name}/1 in the inventory"
      end
    end

    test "has no slot attribute with declared values, which this check cannot see", %{tree: tree} do
      assert Coverage.slot_values(tree.components) == [],
             "teach StorybookCoverage.variants/1 about slot attribute values"
    end
  end

  defp component(module, name), do: %{module: module, name: name, attrs: []}

  defp variant(module, name, attr, value, default),
    do: %{module: module, name: name, attr: attr, value: value, default: default}

  defp covered_values(variants, stories) do
    covered = Coverage.covered_variants(variants, stories)
    Enum.sort(for {:variant, _, _, _, value} <- covered, do: value)
  end

  defp covered_names(components, stories) do
    covered = Coverage.covered_components(components, stories)
    Enum.sort(for {:component, _, name} <- covered, do: name)
  end

  defp route(path, module, action),
    do: %{path: path, metadata: %{phoenix_live_view: {module, action, [], %{}}}}

  defp story(env, body, dir \\ "components/made") do
    Coverage.read_story("#{dir}/up.story.exs", "defmodule Made.UpStory do\n#{body}\nend", env)
  end
end
