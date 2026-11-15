defmodule ThreadlinePhoenixWeb.StorybookStoriesTest do
  @moduledoc false
  use ExUnit.Case, async: true
  require Phoenix.LiveViewTest

  @storybook_root "storybook"
  @backend_path "lib/threadline_phoenix_web/storybook.ex"
  @stress_session_path "lib/threadline_phoenix_web/threadline_stress_session.ex"
  @wrapper_glob "lib/threadline_phoenix_web/storybook/**/*.{ex,exs}"

  @categories [
    {"Foundations", "foundations"},
    {"Primitives", "primitives"},
    {"Forms", "forms"},
    {"States", "states"},
    {"Overlays", "overlays"},
    {"Data Display", "data_display"},
    {"Groups", "groups"},
    {"Patterns", "patterns"},
    {"Operations", "operations"}
  ]

  @ugly_cases ~w(
    long_id
    long_string
    non_ascii
    null_fields
    mixed_severity
    permission_denied
    stale
    reconnecting
    pagination_boundary
    timezone_boundary
    disabled
    error
    empty
    zero_count
  )

  @primitive_contracts [
    {"button", ["<UI.Actions.button"]},
    {"icon button", ["<UI.Actions.icon_button"]},
    {"link", ["<UI.Actions.link"]},
    {"badge", ["<UI.Display.badge"]},
    {"alert", ["<UI.Display.alert"]},
    {"divider", ["<UI.Display.divider"]},
    {"spinner", ["<UI.Display.spinner"]},
    {"avatar", ["<UI.Display.avatar"]},
    {"card", ["<UI.Display.card"]},
    {"stack", ["<UI.Display.stack"]},
    {"cluster", ["<UI.Display.cluster"]},
    {"page header", ["<UI.Page.page_header"]},
    {"pager", ["<UI.Page.pager"]},
    {"stat tile", ["<UI.Display.stat_tile"]}
  ]

  @form_contracts [
    {"field/input", ["<UI.Form.field", "<UI.Form.input"]},
    {"label", ["<UI.Form.label"]},
    {"help text", ["<UI.Form.help"]},
    {"error text", ["<UI.Form.error"]},
    {"error summary", ["<UI.Form.error_summary"]},
    {"field group", ["<UI.Form.field_group"]},
    {"checkbox", [~s|type="checkbox"|]},
    {"radio", ["<UI.Form.radio"]},
    {"switch", ["<UI.Form.switch"]},
    {"select", [~s|type="select"|]},
    {"textarea", [~s|type="textarea"|]},
    {"combobox", ["<UI.Form.combobox"]}
  ]

  @overlay_contracts [
    {"modal", ["<UI.Overlay.modal"]},
    {"drawer", ["<UI.Overlay.drawer"]},
    {"toast", ["<UI.Overlay.toast"]},
    {"tooltip", ["<UI.Overlay.tooltip"]},
    {"popover", ["<UI.Overlay.popover"]},
    {"dropdown", ["<UI.Overlay.dropdown"]},
    {"accordion", ["<UI.Overlay.accordion"]},
    {"tabs", ["<UI.Page.tabs"]},
    {"segmented control", ["<UI.Page.segmented_control"]}
  ]

  @data_display_contracts [
    {"ref", ["<UI.Display.ref"]},
    {"kv", ["<UI.Display.kv"]},
    {"data table", ["<UI.Data.data_table"]},
    {"data panel", ["<UI.Data.data_panel"]},
    {"code block", ["<UI.Display.code_block"]},
    {"detail header", ["<UI.Page.detail_header"]},
    {"toolbar", ["<UI.Page.toolbar"]}
  ]

  @group_story_ids [
    "group.toolbar.current",
    "group.data-panel.current",
    "group.detail-header.current",
    "group.modal-destructive.current",
    "group.offline.current",
    "group.permission-denied.current"
  ]

  @pattern_contracts [
    "toolbar plus filters",
    "detail header plus metadata",
    "data panel plus state and pager",
    "inert destructive modal",
    "offline and reconnect",
    "permission denied"
  ]

  test "backend and wrapper render stories through the Threadline preview context" do
    assert File.exists?(@backend_path), "expected Storybook backend at #{@backend_path}"

    source = File.read!(@backend_path) <> "\n" <> helper_sources()

    assert source =~ "use PhoenixStorybook"
    assert source =~ "content_path"
    assert source =~ @storybook_root
    assert source =~ "threadline_preview"
    assert source =~ "preview_section"
    assert source =~ "Threadline.OperatorSurface.Style.css"
    assert source =~ ~s|class="threadline-ui"|
    assert source =~ "data-tl-theme"

    for theme <- ~w(dark light system) do
      assert source =~ theme, "expected #{theme} theme support in Storybook wrapper"
    end
  end

  test "stress session adapter source-anchors and fails closed while decoding the ledger" do
    assert File.exists?(@stress_session_path),
           "expected example-owned stress session adapter at #{@stress_session_path}"

    source = File.read!(@stress_session_path)

    assert source =~ "__DIR__"
    assert source =~ "../../../../test/fixtures/operator_surface/design-system-ledger.json"
    assert source =~ ~s|"threadline_stress_ledger_entries"|
    assert source =~ "Repository-only: true"
    assert source =~ "Recovery:"
    refute source =~ "File.cwd!"
    refute source =~ "rescue"
  end

  test "story taxonomy includes the required categories and small Patterns branch" do
    source = story_source!()

    for {label, dir} <- @categories do
      assert File.dir?(Path.join(@storybook_root, dir)),
             "expected Storybook category directory #{dir}"

      assert source =~ label or source =~ dir,
             "expected Storybook category label #{label}"
    end
  end

  test "stories document metadata, wrapper usage, theme support, and ugly-data provenance" do
    source = story_source!() <> "\n" <> helper_sources()

    for term <- [
          "curated documentation",
          "fixture provenance",
          "accessibility",
          "theme support",
          "Threadline.OperatorSurface.StressFixtures",
          "threadline_preview",
          ".threadline-ui",
          "data-tl-theme"
        ] do
      assert source =~ term, "expected story metadata or helper source to mention #{term}"
    end

    for ugly_case <- @ugly_cases do
      assert source =~ ugly_case, "missing representative ugly-data case #{ugly_case}"
    end
  end

  test "primitive stories cover the UI-SPEC minimum or provide source-backed rationale" do
    source = story_file!("primitives/button.story.exs")

    for {component, markers} <- @primitive_contracts do
      assert rendered_or_source_backed?(source, component, markers),
             "missing primitive Storybook coverage or source-backed rationale for #{component}"
    end
  end

  test "form stories cover the UI-SPEC minimum or provide source-backed rationale" do
    source = story_file!("forms/field.story.exs")

    for {component, markers} <- @form_contracts do
      assert rendered_or_source_backed?(source, component, markers),
             "missing form Storybook coverage or source-backed rationale for #{component}"
    end
  end

  test "overlay stories cover the UI-SPEC minimum with inert focus-contract examples" do
    source = story_file!("overlays/modal.story.exs")

    for {component, markers} <- @overlay_contracts do
      assert rendered_or_source_backed?(source, component, markers),
             "missing overlay Storybook coverage or source-backed rationale for #{component}"
    end

    assert source =~ "focus"
    assert source =~ "keyboard"
    assert source =~ "inert destructive"
    refute source =~ "phx-submit"
    refute source =~ "JS.push"
  end

  test "data-display stories cover the UI-SPEC minimum with representative ugly data" do
    source = story_file!("data_display/data_table.story.exs") <> "\n" <> helper_sources()

    for {component, markers} <- @data_display_contracts do
      assert rendered_or_source_backed?(source, component, markers),
             "missing data-display Storybook coverage or source-backed rationale for #{component}"
    end

    for ugly_case <- [
          "long_id",
          "null_fields",
          "mixed_severity",
          "pagination_boundary",
          "timezone_boundary",
          "disabled",
          "error",
          "empty"
        ] do
      assert source =~ ugly_case, "missing data-display ugly-data case #{ugly_case}"
    end
  end

  test "group stories are traceable to explicit recurring stress fixture groups" do
    source = story_file!("groups/operator_groups.story.exs")

    assert source =~ "Threadline.OperatorSurface.StressFixtures"
    assert source =~ "fixture provenance"
    assert source =~ "ledger remains"

    for story_id <- @group_story_ids do
      assert source =~ story_id, "missing recurring group Storybook coverage for #{story_id}"
    end
  end

  test "patterns branch stays small and excludes stress page-flow generation" do
    source = story_file!("patterns/operator_patterns.story.exs")

    for contract <- @pattern_contracts do
      assert source =~ contract, "missing small Patterns branch contract #{contract}"
    end

    refute source =~ "test/fixtures/operator_surface/design-system-ledger.json"
    refute source =~ "page.home"
    refute source =~ "page.timeline"
    refute source =~ "footgun."
    refute source =~ "operator-stress"
  end

  test "Phase252 Operations Export is a pure static composition of the production renderer" do
    source = story_file!("operations/exports.story.exs")
    assert source =~ "ExportStatusLive.Components.job_history"

    for reference <- [
          "route.exports",
          "job.operator-export-status",
          "source-exports-6",
          "proof-exports-1",
          "scenario.acme-4521-investigation"
        ] do
      assert source =~ reference
    end

    module = ThreadlinePhoenixWeb.Storybook.Operations.ExportsStory
    Code.ensure_loaded!(module)

    html =
      Phoenix.LiveViewTest.render_component(
        fn assigns -> apply(module, :render, [assigns]) end,
        %{}
      )

    ids = Regex.scan(~r/<[^>]+\bid="([^"]+)"/, html, capture: :all_but_first) |> List.flatten()

    assert length(ids) == length(Enum.uniq(ids)),
           "static compositions must retain unique document IDs"

    assert html =~ "Static Operations Export"
    assert html =~ "data-testid=\"export-jobs\""
    assert html =~ "walk-acme-4521-close"
    assert html =~ "Queued"
    assert html =~ "Pending"
    assert html =~ "Failed"
    assert html =~ "Static examples do not establish permissions"
    # Embedded CSS mentions phx attributes; only actual tag attributes are controls.
    refute Regex.match?(~r/<[^>]*\sphx-(?:submit|click)=/, html)
    refute source =~ "Demo.Seed"
    refute source =~ "Repo."
    fixtures = ThreadlinePhoenixWeb.Storybook.Fixtures

    assert apply(fixtures, :operations_exports, [:ordinary]) ==
             apply(fixtures, :operations_exports, [:ordinary])
  end

  test "Phase252 Retention uses shared read-only production history and preview" do
    source = story_file!("operations/retention.story.exs")

    live_source =
      File.read!("../../lib/threadline/operator_surface/live/retention_history_live.ex")

    assert source =~ "RetentionHistoryLive.Components"
    assert source =~ "Components.run_history"
    assert source =~ "Components.retention_preview"
    assert live_source =~ "RetentionHistoryLive.Components"
    assert live_source =~ "Components.run_history"
    assert live_source =~ "Components.retention_preview"
    module = ThreadlinePhoenixWeb.Storybook.Operations.RetentionStory
    Code.ensure_loaded!(module)

    html =
      Phoenix.LiveViewTest.render_component(
        fn assigns -> apply(module, :render, [assigns]) end,
        %{}
      )

    assert html =~ "Static Operations Retention"
    assert html =~ "Estimated AuditChange candidates"
    assert html =~ "sequential estimates, not a snapshot"
    assert html =~ "Empty-transaction cleanup is disabled"
    assert html =~ "Pending"
    refute Regex.match?(~r/<[^>]*\sphx-(?:submit|click)=/, html)
    ids = Regex.scan(~r/<[^>]+\bid="([^"]+)"/, html, capture: :all_but_first) |> List.flatten()
    assert length(ids) == length(Enum.uniq(ids))
    partial = ThreadlinePhoenixWeb.Storybook.Fixtures.operations_retention(:partial)
    assert partial.retention_summary.latest_completed == "No completed run yet"
    assert partial.retention_summary.total_deleted == nil
    assert html =~ "No completed run yet"
    sample = ThreadlinePhoenixWeb.Storybook.Fixtures.operations_retention(:ordinary)
    [{_, run}] = sample.runs
    assert run.deleted_count == 14
    assert run.duration_ms == 320
    refute Map.has_key?(sample.preview, :target)
    assert sample == ThreadlinePhoenixWeb.Storybook.Fixtures.operations_retention(:ordinary)

    for reference <- [
          "route.retention",
          "job.operator-retention-operations",
          "source-retention-preview",
          "proof-retention-1",
          "scenario.offboarded-co-retention-boundary"
        ] do
      assert source =~ reference
    end
  end

  test "Phase255 Acme #4521 Transaction has a dedicated static Storybook page" do
    story_path = Path.join(@storybook_root, "patterns/acme_4521_transaction.story.exs")

    assert File.exists?(story_path),
           "expected the approved Acme #4521 Transaction excerpt story at #{story_path}"
  end

  test "Phase252 Operations stories link the existing semantic resource and route inventory" do
    inventory = Jason.decode!(File.read!("e2e/support/operator-journey-inventory.json"))
    catalog = Enum.find(inventory["resourceDispositions"], &(&1["id"] == "resource.storybook"))

    for {kind, route} <- [{"exports", "route.exports"}, {"retention", "route.retention"}] do
      path = "operations/#{kind}.story.exs"
      source = story_file!(path)
      reference = Enum.find(catalog["sourceRefs"], &(&1["id"] == "operations-#{kind}"))
      assert reference, "Operations #{kind} must be linked from the existing catalog resource"
      assert reference["path"] == "examples/threadline_phoenix/storybook/#{path}"
      assert source =~ reference["locator"]
      surface = Enum.find(inventory["surfaces"], &(&1["routeId"] == route))
      assert source =~ surface["routeId"]
      assert source =~ surface["jobId"]
      assert Enum.any?(surface["sourceRefs"], &(&1["path"] == reference["path"]))
      for proof <- surface["proofRefs"], do: assert(source =~ proof["id"])
    end
  end

  defp rendered_or_source_backed?(source, component, markers) do
    Enum.all?(markers, &String.contains?(source, &1)) or
      (source =~ "unsupported: #{component}" and
         source =~ "Threadline.OperatorSurface.UI" and
         source =~ "source-backed rationale")
  end

  defp story_source! do
    paths = story_paths()

    assert paths != [],
           "expected curated PhoenixStorybook files under #{@storybook_root}"

    Enum.map_join(paths, "\n", &File.read!/1)
  end

  defp story_paths do
    [Path.join(@storybook_root, "**/*.story.exs"), Path.join(@storybook_root, "**/index.exs")]
    |> Enum.flat_map(&Path.wildcard/1)
    |> Enum.filter(&File.regular?/1)
    |> Enum.uniq()
    |> Enum.sort()
  end

  defp story_file!(relative_path) do
    path = Path.join(@storybook_root, relative_path)

    assert File.exists?(path), "expected curated PhoenixStorybook story file #{path}"
    File.read!(path)
  end

  defp helper_sources do
    @wrapper_glob
    |> Path.wildcard()
    |> Enum.filter(&File.regular?/1)
    |> Enum.map_join("\n", &File.read!/1)
  end
end
