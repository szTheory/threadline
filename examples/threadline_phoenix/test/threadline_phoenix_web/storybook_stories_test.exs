defmodule ThreadlinePhoenixWeb.StorybookStoriesTest do
  @moduledoc false
  use ExUnit.Case, async: true
  require Phoenix.LiveViewTest

  @storybook_root "storybook"
  @backend_path "lib/threadline_phoenix_web/storybook.ex"
  @storybook_inventory_path "e2e/support/operator-journey-inventory.json"
  @stress_session_path "lib/threadline_phoenix_web/threadline_stress_session.ex"
  @wrapper_glob "lib/threadline_phoenix_web/storybook/**/*.{ex,exs}"

  @categories [
    {"Primitives", "components"},
    {"Patterns", "groups"},
    {"Sections", "sections"},
    {"Screens", "screens"},
    {"User Flows", "user_flows"}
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

  @overlay_contracts [
    {"modal", "components/overlays/modal.story.exs", "UI.Overlay.modal/1"},
    {"drawer", "components/overlays/drawer.story.exs", "UI.Overlay.drawer/1"},
    {"toast", "components/overlays/toast.story.exs", "UI.Overlay.toast/1"},
    {"tooltip", "components/overlays/tooltip.story.exs", "UI.Overlay.tooltip/1"},
    {"popover", "components/overlays/popover.story.exs", "UI.Overlay.popover/1"},
    {"dropdown", "components/overlays/dropdown.story.exs", "UI.Overlay.dropdown/1"},
    {"accordion", "components/overlays/accordion.story.exs", "UI.Overlay.accordion/1"},
    {"row history drawer", "components/overlays/row_history_drawer.story.exs",
     "Threadline.OperatorSurface.Live.RowHistoryView.drawer/1"}
  ]

  @data_display_component_stories [
    {"components/display/ref.story.exs", "def function, do: &UI.Display.ref/1", "long_id"},
    {"components/display/kv.story.exs", "def function, do: &UI.Display.kv/1",
     "timezone_boundary"},
    {"components/display/code_block.story.exs", "def function, do: &UI.Display.code_block/1",
     "long_string"},
    {"components/page/detail_header.story.exs", "def function, do: &UI.Page.detail_header/1",
     "detail-header"},
    {"components/page/toolbar.story.exs", "def function, do: &UI.Page.toolbar/1", "disabled"},
    {"components/data/data_table.story.exs", "def function, do: &UI.Data.data_table/1",
     "long_id"},
    {"components/data/data_panel.story.exs", "def function, do: &UI.Data.data_panel/1",
     "pagination_boundary"}
  ]

  @group_story_ids ["group.detail-header.current"]

  @focused_group_contracts [
    {
      "detail_header",
      "group.detail-header.current",
      "group.detail_header.current",
      "groups/detail_header.story.exs",
      "/dev/storybook/groups/detail_header",
      ThreadlinePhoenixWeb.Storybook.Groups.DetailHeaderStory,
      "UI.Page.detail_header",
      "Reply added"
    }
  ]

  test "backend and wrapper render stories through the Threadline preview context" do
    assert File.exists?(@backend_path), "expected Storybook backend at #{@backend_path}"

    source = File.read!(@backend_path) <> "\n" <> helper_sources()

    assert source =~ "use PhoenixStorybook"
    assert source =~ "content_path"
    assert source =~ @storybook_root
    assert source =~ "threadline_preview"
    refute source =~ "preview_section"
    assert source =~ "Threadline.OperatorSurface.Style.css"
    assert source =~ ~s|class="threadline-ui"|
    assert source =~ "data-tl-theme"

    for theme <- ~w(dark light system) do
      assert source =~ theme, "expected #{theme} theme support in Storybook wrapper"
    end
  end

  test "the authored catalog is discovered with native documentation and product-only previews" do
    story_paths = Path.wildcard(Path.join(@storybook_root, "**/*.story.exs")) |> Enum.sort()
    assert story_paths != []
    assert Path.wildcard(Path.join(@storybook_root, "components/**/*.story.exs")) != []

    wrapper = File.read!("lib/threadline_phoenix_web/storybook/wrapper.ex")
    refute wrapper =~ "def preview_section(assigns)", "the annotation renderer must be retired"

    for path <- story_paths do
      source = File.read!(path)

      assert source =~ ~r/^\s*def doc(?: do|,)/m,
             "#{path} must keep native Storybook documentation"

      refute source =~ "preview_section",
             "#{path} must not render story annotations in product UI"
    end
  end

  test "Phase261 native discovery" do
    content_path = Path.expand("../../storybook", __DIR__)
    tree = PhoenixStorybook.Entries.content_tree(content_path: content_path)
    backend_root = ThreadlinePhoenixWeb.Storybook.find_entry_by_path("")
    root = List.first(tree)
    story_paths = PhoenixStorybook.Entries.leaves(tree) |> Enum.map(& &1.path)

    recognized_indexes =
      Path.wildcard(Path.join(content_path, "**/*.index.exs"))
      |> Enum.map(&Path.relative_to(&1, content_path))
      |> Enum.sort()

    assert root, "the pinned scanner must discover a nonempty Storybook tree"
    assert root == backend_root, "the compiled backend must expose the pinned scanner's tree"
    assert story_paths != [], "the pinned scanner must discover at least one story"
    assert "/components/actions/button" in story_paths

    backend = ThreadlinePhoenixWeb.Storybook
    refute Enum.any?(backend.flat_list(), &String.starts_with?(&1.path, "/components/guides"))

    archived_paths = ~w(
      /components/data/data_panel /components/data/stale_banner /components/forms/combobox
      /components/forms/field /components/forms/label
      /components/forms/error_summary /components/forms/radio /components/forms/switch
      /components/page/tabs
    )

    assert Enum.map(backend.leaves(), & &1.path) ==
             Enum.reject(
               story_paths,
               &(&1 in archived_paths or String.starts_with?(&1, "/components/guides/"))
             )

    for path <- archived_paths do
      assert {:ok, _story} = backend.load_story(String.trim_leading(path, "/"))
    end

    assert {:ok, _guide} = backend.load_story("components/guides/actions_display_page")

    for category <- ~w(actions display forms data page overlays) do
      path = "components/#{category}"
      assert {:ok, directory} = backend.load_story(path)
      assert backend.storybook_path(directory) == "/#{path}"
    end

    assert Enum.map(Enum.sort_by(root.entries, & &1.index), &{&1.name, &1.path, &1.index}) == [
             {"User Flows", "/user_flows", 0},
             {"Screens", "/screens", 1},
             {"Sections", "/sections", 2},
             {"Patterns", "/groups", 3},
             {"Primitives", "/components", 4}
           ]

    assert Path.wildcard(Path.join(content_path, "**/index.exs")) == [],
           "all authored indexes must use the pinned .index.exs suffix"

    assert Enum.all?(
             recognized_indexes,
             &String.ends_with?(&1, PhoenixStorybook.Entries.index_file_suffix())
           )

    assert root.name ==
             if(File.exists?(Path.join(content_path, "_.index.exs")),
               do: "Threadline",
               else: "Storybook"
             )

    components = Enum.find(root.entries, &(&1.path == "/components"))
    assert components, "the current scanner tree must retain the Components folder"

    for {relative_index, folder_path, expected_name, expected_index} <- [
          {"components/_.index.exs", "/components", "Primitives", 4},
          {"components/actions/_.index.exs", "/components/actions", "Actions", 0},
          {"components/display/_.index.exs", "/components/display", "Display", 1},
          {"components/forms/_.index.exs", "/components/forms", "Forms", 2},
          {"components/data/_.index.exs", "/components/data", "Data", 3},
          {"components/page/_.index.exs", "/components/page", "Page", 4},
          {"components/overlays/_.index.exs", "/components/overlays", "Overlays", 5},
          {"groups/_.index.exs", "/groups", "Patterns", 3}
        ] do
      folder = Enum.find(PhoenixStorybook.Entries.flat_list(tree), &(&1.path == folder_path))

      if File.exists?(Path.join(content_path, relative_index)) do
        assert folder.name == expected_name
        assert folder.index == expected_index
      else
        refute relative_index in recognized_indexes
      end
    end

    references = catalog_source_refs!()
    reference_ids = Enum.map(references, & &1["id"])
    assert length(reference_ids) == length(Enum.uniq(reference_ids))

    for reference <- references do
      path =
        Path.join(File.cwd!(), Path.relative_to(reference["path"], "examples/threadline_phoenix"))

      assert File.regular?(path),
             "missing canonical Storybook source #{reference["id"]}: #{reference["path"]}"

      assert File.read!(path) =~ reference["locator"], "stale locator for #{reference["id"]}"
    end

    catalog_story_references =
      Enum.filter(references, fn reference ->
        String.starts_with?(reference["path"], "examples/threadline_phoenix/storybook/") and
          String.ends_with?(reference["path"], ".story.exs")
      end)

    catalog_story_paths =
      catalog_story_references
      |> Enum.map(&Path.relative_to(&1["path"], "examples/threadline_phoenix"))
      |> Enum.uniq()
      |> Enum.sort()

    authored_story_paths =
      Path.wildcard(Path.join(content_path, "**/*.story.exs"))
      |> Enum.map(&Path.relative_to(&1, File.cwd!()))
      |> Enum.sort()

    assert catalog_story_paths == authored_story_paths,
           "the canonical inventory must cover every authored Storybook story exactly by path"

    catalog_story_routes =
      catalog_story_references
      |> Enum.map(&catalog_story_route!(&1["id"]))
      |> Enum.uniq()
      |> Enum.sort()

    discovered_story_routes = Enum.map(story_paths, &"/dev/storybook#{&1}") |> Enum.sort()

    assert catalog_story_routes == discovered_story_routes,
           "every inventory story source must resolve to one scanner-discovered route"

    for path <- story_paths do
      assert {:ok, story} =
               ThreadlinePhoenixWeb.Storybook.load_story(String.trim_leading(path, "/"))

      case story.doc() do
        nil ->
          :ok

        %PhoenixStorybook.Stories.Doc{body: nil} ->
          :ok

        caption when is_binary(caption) ->
          refute String.contains?(String.trim(caption), "\n\n"), path

        %PhoenixStorybook.Stories.Doc{body: body} when path == "/sections/coverage_verdict" ->
          assert body =~ "/dev/storybook/sections/coverage_table"

        _ ->
          flunk("#{path} puts source notes in the visible story documentation")
      end

      if story.storybook_type() == :component do
        assert Enum.all?(story.variations(), &is_nil(&1.note)), path
      end
    end
  end

  test "Phase260 Button story owns its production renderer and linkable variations" do
    assert_component_story_contract!(
      ThreadlinePhoenixWeb.Storybook.Components.Actions.ButtonStory,
      "components/actions/button.story.exs",
      Threadline.OperatorSurface.UI.Actions,
      :button,
      ~w(primary primary_with_icon secondary retry_row_history ghost ghost_with_icon danger disabled icon_only compact)a
    )

    assert_component_story_contract!(
      ThreadlinePhoenixWeb.Storybook.Components.Actions.IconButtonStory,
      "components/actions/icon_button.story.exs",
      Threadline.OperatorSurface.UI.Actions,
      :icon_button,
      ~w(default disabled)a
    )

    assert_component_story_contract!(
      ThreadlinePhoenixWeb.Storybook.Components.Actions.DisclosureButtonStory,
      "components/actions/disclosure_button.story.exs",
      Threadline.OperatorSurface.UI.Actions,
      :disclosure_button,
      ~w(collapsed expanded dialog disabled narrow)a
    )

    link_story = ThreadlinePhoenixWeb.Storybook.Components.Actions.LinkStory
    Code.ensure_loaded!(link_story)
    link_renderer = apply(link_story, :function, [])

    assert {:module, ThreadlinePhoenixWeb.Storybook.Components.LinkAdapter} =
             :erlang.fun_info(link_renderer, :module)

    assert {:name, :threadline_link} = :erlang.fun_info(link_renderer, :name)
    assert {:arity, 1} = :erlang.fun_info(link_renderer, :arity)

    link_variations = apply(link_story, :variations, [])
    assert Enum.map(link_variations, & &1.id) == [:retention_runs, :back_to_timeline]

    assert Enum.all?(
             link_variations,
             &(is_binary(&1.description) and String.trim(&1.description) != "")
           )

    assert Enum.all?(link_variations, &is_nil(&1.note))

    link_source = story_file!("components/actions/link.story.exs")
    assert link_source =~ "def function, do: &LinkAdapter.threadline_link/1"
    assert link_source =~ "use PhoenixStorybook.Story, :component"
    refute link_source =~ "preview_section"

    link_adapter = File.read!("lib/threadline_phoenix_web/storybook/components/link_adapter.ex")
    assert link_adapter =~ "def threadline_link(assigns), do: UI.Actions.link(assigns)"

    root_index = catalog_source_file!("storybook-root-index")

    actions_index =
      catalog_source_file!(
        "catalog-path-examples-threadline-phoenix-storybook-components-actions-index-exs"
      )

    components_index = catalog_source_file!("storybook-components-branch")
    assert root_index =~ ~s|entry("components"), do: [name: "Primitives"|
    assert actions_index =~ ~s|entry("button"), do: [name: "Button"|
    assert actions_index =~ ~s|entry("icon_button"), do: [name: "Icon Button"|
    assert actions_index =~ ~s|entry("link"), do: [name: "Link"|

    for {slug, label, index} <- [
          {"actions", "Actions", 0},
          {"display", "Display", 1},
          {"forms", "Forms", 2},
          {"data", "Data", 3},
          {"page", "Page", 4},
          {"overlays", "Overlays", 5}
        ] do
      assert components_index =~ "entry(\"#{slug}\"), do: [name: \"#{label}\", index: #{index}]"
    end
  end

  test "Phase260 Display stories own their production renderers and linkable variations" do
    for {story, path, function, variation_ids} <- [
          {ThreadlinePhoenixWeb.Storybook.Components.Display.BadgeStory,
           "components/display/badge.story.exs", :badge,
           ~w(info warning danger success accent muted neutral)a},
          {ThreadlinePhoenixWeb.Storybook.Components.Display.AlertStory,
           "components/display/alert.story.exs", :alert,
           ~w(info warning success error with_action error_with_action long_text)a},
          {ThreadlinePhoenixWeb.Storybook.Components.Display.DividerStory,
           "components/display/divider.story.exs", :divider, ~w(default labeled_context)a},
          {ThreadlinePhoenixWeb.Storybook.Components.Display.SpinnerStory,
           "components/display/spinner.story.exs", :spinner, ~w(default status_context)a},
          {ThreadlinePhoenixWeb.Storybook.Components.Display.AvatarStory,
           "components/display/avatar.story.exs", :avatar, ~w(default descriptive_alt slate)a},
          {ThreadlinePhoenixWeb.Storybook.Components.Display.CardStory,
           "components/display/card.story.exs", :card,
           ~w(title_body with_actions body_only with_meta)a},
          {ThreadlinePhoenixWeb.Storybook.Components.Display.StackStory,
           "components/display/stack.story.exs", :stack, ~w(stack section inline tight)a},
          {ThreadlinePhoenixWeb.Storybook.Components.Display.ClusterStory,
           "components/display/cluster.story.exs", :cluster, ~w(start end)a},
          {ThreadlinePhoenixWeb.Storybook.Components.Display.StatTileStory,
           "components/display/stat_tile.story.exs", :stat_tile,
           ~w(zero one many long_label warning success info signal with_detail linked_value)a},
          {ThreadlinePhoenixWeb.Storybook.Components.Display.RefStory,
           "components/display/ref.story.exs", :ref,
           ~w(ordinary long_id non_ascii null_value uuid correlation arn actor hash path email url timestamp table short_label)a},
          {ThreadlinePhoenixWeb.Storybook.Components.Display.FullValueStory,
           "components/display/full_value.story.exs", :full_value,
           ~w(correlation_id request_context)a},
          {ThreadlinePhoenixWeb.Storybook.Components.Display.KvStory,
           "components/display/kv.story.exs", :kv,
           ~w(populated null_fields timezone_boundary long_values)a},
          {ThreadlinePhoenixWeb.Storybook.Components.Display.CodeBlockStory,
           "components/display/code_block.story.exs", :code_block,
           ~w(ordinary long_content non_ascii null_value)a}
        ] do
      assert_component_story_contract!(
        story,
        path,
        Threadline.OperatorSurface.UI.Display,
        function,
        variation_ids,
        "Display"
      )
    end

    display_index = story_file!("components/display/_.index.exs")

    for {slug, label, index} <- [
          {"badge", "Badge", 0},
          {"alert", "Alert", 1},
          {"divider", "Divider", 2},
          {"spinner", "Spinner", 3},
          {"avatar", "Avatar", 4},
          {"card", "Card", 5},
          {"stack", "Stack", 6},
          {"cluster", "Cluster", 7},
          {"stat_tile", "Stat Tile", 8},
          {"ref", "Reference", 9},
          {"full_value", "Full Value", 10},
          {"kv", "Key Value", 11},
          {"code_block", "Code Block", 12}
        ] do
      assert display_index =~ "entry(\"#{slug}\"), do: [name: \"#{label}\", index: #{index}]"
    end

    badge_source = story_file!("components/display/badge.story.exs")

    assert badge_source =~
             ~s({:warning, "Deployed redaction policy unavailable", "Could not inspect"})

    refute badge_source =~ ":long_text"

    alert_source = story_file!("components/display/alert.story.exs")
    assert alert_source =~ "role=alert"

    assert alert_source =~
             "Helpers.unknown_table_message(\"東京_support_ticket_delivery_attempts_archive\""

    spinner_source = story_file!("components/display/spinner.story.exs")
    assert spinner_source =~ ~s|role="status" aria-live="polite"|
    assert spinner_source =~ "Loading audit changes"
    assert spinner_source =~ ~s|"aria-hidden": "true"|

    avatar_source = story_file!("components/display/avatar.story.exs")
    assert avatar_source =~ "data:image/svg+xml,"
    assert avatar_source =~ ~s(alt: "Maya Chen")
    assert avatar_source =~ ~s(tooltip_id: "avatar-maya-chen-name")

    display_styles =
      File.read!("../../lib/threadline/operator_surface/style/06a_layout_primitives.css")

    assert display_styles =~ ".tl-spinner"
    assert display_styles =~ "animation: tl-spin var(--tl-motion-spin) linear infinite"
    assert display_styles =~ ".tl-avatar"
    assert display_styles =~ "width: var(--tl-space-10)"

    card_source = story_file!("components/display/card.story.exs")

    for slot <- ~w(title actions) do
      assert card_source =~ "<:#{slot}>"
    end

    assert card_source =~ "Threadline.OperatorSurface.UI.Actions.button"

    stat_tile_source = story_file!("components/display/stat_tile.story.exs")
    assert stat_tile_source =~ "Fixtures.operations_retention(:ordinary).retention_summary"
    assert stat_tile_source =~ "Fixtures.operations_retention(:many).retention_summary"
    assert stat_tile_source =~ "Fixtures.operations_retention(:long_text).retention_summary"
    assert stat_tile_source =~ "Rows reported deleted"

    ref_source = story_file!("components/display/ref.story.exs")
    assert ref_source =~ "Fixtures.replydock_correlation_refs()"
    assert ref_source =~ "null_fields.previous"
    assert ref_source =~ "inline: true"
    assert ref_source =~ "Copy request or job ID"

    kv_source = story_file!("components/display/kv.story.exs")
    assert kv_source =~ "null_fields.current"
    assert kv_source =~ "Captured at (UTC)"
    assert kv_source =~ "timezone.local"
    assert kv_source =~ "Fixtures.sample(\"long_string\")"
    assert kv_source =~ "Fixtures.sample(\"non_ascii\")"
    assert kv_source =~ "Fixtures.acme_4521_transaction()"

    code_block_source = story_file!("components/display/code_block.story.exs")
    assert code_block_source =~ "Fixtures.sample(\"long_string\")"
    assert code_block_source =~ "Fixtures.sample(\"non_ascii\")"
    assert code_block_source =~ "null_fields.current"

    [ordinary, _, _, null_value] =
      ThreadlinePhoenixWeb.Storybook.Components.Display.CodeBlockStory.variations()

    assert String.starts_with?(ordinary.attributes.text, "{\n  ")
    assert Jason.decode!(ordinary.attributes.text)["audit_action"] == "ticket.reopened"
    assert %{"previous" => nil} = Jason.decode!(null_value.attributes.text)
    assert code_block_source =~ "It does not execute or fetch the represented data"
  end

  test "Phase260 Page component stories own their production renderers and variations" do
    for {story, path, function, variation_ids} <- [
          {ThreadlinePhoenixWeb.Storybook.Components.Page.PageHeaderStory,
           "components/page/page_header.story.exs", :page_header,
           ~w(title_only with_actions display with_trail)a},
          {ThreadlinePhoenixWeb.Storybook.Components.Page.BreadcrumbsStory,
           "components/page/breadcrumbs.story.exs", :breadcrumbs,
           ~w(transaction long_current_location single_page)a},
          {ThreadlinePhoenixWeb.Storybook.Components.Page.PagerStory,
           "components/page/pager.story.exs", :pager,
           ~w(zero one many older_boundary newer_boundary actor_single_page)a},
          {ThreadlinePhoenixWeb.Storybook.Components.Page.ToolbarStory,
           "components/page/toolbar.story.exs", :toolbar,
           ~w(ordinary disabled long_content no_actions)a},
          {ThreadlinePhoenixWeb.Storybook.Components.Page.DetailHeaderStory,
           "components/page/detail_header.story.exs", :detail_header,
           ~w(ordinary metadata with_actions long_reference metadata_only long_title)a},
          {ThreadlinePhoenixWeb.Storybook.Components.Page.TabsStory,
           "components/page/tabs.story.exs", :tabs, ~w(default alternate_selected long_labels)a},
          {ThreadlinePhoenixWeb.Storybook.Components.Page.SegmentedControlStory,
           "components/page/segmented_control.story.exs", :segmented_control,
           ~w(default alternate_selected long_labels)a}
        ] do
      optional_variations =
        case function do
          :segmented_control -> ~w(actor_history_window actor_history_window_max)a
          _ -> []
        end

      assert_component_story_contract!(
        story,
        path,
        Threadline.OperatorSurface.UI.Page,
        function,
        variation_ids,
        "Page",
        false,
        optional_variations
      )
    end

    page_index = story_file!("components/page/_.index.exs")
    browser_owner = File.read!(Path.expand("../../e2e/tests/operator-storybook.spec.ts", __DIR__))

    focused_paths = browser_owner

    [receipt_sources] =
      Regex.run(~r/const phase260SourcePaths = \[(.*?)\];/s, browser_owner,
        capture: :all_but_first
      )

    for route <- [
          "/dev/storybook/components/page/page_header",
          "/dev/storybook/components/page/breadcrumbs",
          "/dev/storybook/components/page/active_filters",
          "/dev/storybook/components/page/pager",
          "/dev/storybook/components/page/toolbar",
          "/dev/storybook/components/page/detail_header",
          "/dev/storybook/components/page/tabs",
          "/dev/storybook/components/page/segmented_control"
        ] do
      assert focused_paths =~ route
    end

    assert receipt_sources =~ "storybookContentSourcePaths"
    assert receipt_sources =~ "lib/threadline/operator_surface/ui/page.ex"

    for {slug, label, index} <- [
          {"page_header", "Page Header", 0},
          {"breadcrumbs", "Breadcrumbs", 1},
          {"active_filters", "Active Filters", 2},
          {"pager", "Pager", 3},
          {"toolbar", "Toolbar", 4},
          {"detail_header", "Detail Header", 5},
          {"tabs", "Tabs", 6},
          {"segmented_control", "Segmented Control", 7}
        ] do
      assert page_index =~ "entry(\"#{slug}\"), do: [name: \"#{label}\", index: #{index}]"
    end

    page_header_source = story_file!("components/page/page_header.story.exs")
    assert page_header_source =~ "Check again"
    assert page_header_source =~ "Threadline.OperatorSurface.UI.Actions.button"

    pager_source = story_file!("components/page/pager.story.exs")
    assert pager_source =~ "Fixtures.sample(\"zero_count\")"
    assert pager_source =~ "Fixtures.sample(\"pagination_boundary\")"
    assert pager_source =~ "Fixtures.acme_4521_transaction().changes"
    assert pager_source =~ "older_boundary"
    assert pager_source =~ "newer_boundary"
    normalized_pager_source = Regex.replace(~r/\s+/, pager_source, " ")
    assert normalized_pager_source =~ "the available directions in time"

    toolbar_source = story_file!("components/page/toolbar.story.exs")
    assert toolbar_source =~ "Fixtures.sample(\"disabled\")"
    assert toolbar_source =~ "Use the full dot-separated action name."
    assert toolbar_source =~ "disabled>Apply filters"
    assert toolbar_source =~ "<:actions>"

    detail_header_source = story_file!("components/page/detail_header.story.exs")
    assert detail_header_source =~ "Fixtures.replydock_correlation_refs().long"
    assert detail_header_source =~ "Copy request or job ID"
    assert detail_header_source =~ "metadata"
    normalized_detail_header_source = Regex.replace(~r/\s+/, detail_header_source, " ")

    assert normalized_detail_header_source =~
             "Click a request or job ID to copy its complete value."

    tabs_source = story_file!("components/page/tabs.story.exs")
    assert tabs_source =~ "def function, do: &UI.Page.tabs/1"

    normalized_tabs_source = String.replace(tabs_source, "\\\"", "\"")

    assert normalized_tabs_source =~
             ~s|id=\"storybook-tab-action\" controls=\"storybook-panel-action\" active|

    assert normalized_tabs_source =~
             ~s|id=\"storybook-panel-action\" role=\"tabpanel\" aria-labelledby=\"storybook-tab-action\"|

    assert tabs_source =~ "alternate_selected"
    assert tabs_source =~ "long_labels"
    refute tabs_source =~ "phx-click=\""

    segmented_source = story_file!("components/page/segmented_control.story.exs")
    assert segmented_source =~ "def function, do: &UI.Page.segmented_control/1"
    assert segmented_source =~ "Actor activity window"
    assert segmented_source =~ "segment(\"1h\", \"1\")"
    assert segmented_source =~ "segment(\"24h\", \"24\", true)"
    assert segmented_source =~ "segment(\"7d\", \"168\", true)"
    assert segmented_source =~ "segment(\"30d\", \"720\")"
    assert segmented_source =~ "phx-click={select_segment(@psb_variation_attrs[0][:id])}"

    for {source, expected_ids} <- [
          {tabs_source,
           ~w(storybook-tab-action storybook-tab-change storybook-tab-actor storybook-tab-action-alternate storybook-tab-change-alternate storybook-tab-actor-alternate storybook-tab-action-long storybook-tab-change-long storybook-tab-actor-long)},
          {segmented_source, ["Past 1 hour", "Past 24 hours", "Past 7 days", "Past 30 days"]}
        ] do
      assert Enum.all?(expected_ids, &String.contains?(source, &1))
    end
  end

  test "Phase260 Form Label and Help stories own their renderers and native relationships" do
    for {story, path, function, variation_ids} <- [
          {ThreadlinePhoenixWeb.Storybook.Components.Forms.LabelStory,
           "components/forms/label.story.exs", :label, [:ordinary]},
          {ThreadlinePhoenixWeb.Storybook.Components.Forms.HelpStory,
           "components/forms/help.story.exs", :help, ~w(ordinary date_window)a}
        ] do
      assert_component_story_contract!(
        story,
        path,
        Threadline.OperatorSurface.UI.Form,
        function,
        variation_ids,
        "Form"
      )
    end

    forms_index = story_file!("components/forms/_.index.exs")
    assert forms_index =~ "def folder_name, do: \"Forms\""
    assert forms_index =~ "entry(\"label\"), do: [name: \"Label\", index: 0]"
    assert forms_index =~ "entry(\"help\"), do: [name: \"Help\", index: 1]"

    label_source = story_file!("components/forms/label.story.exs")
    assert label_source =~ "for: \"storybook-label-target-ordinary\""
    assert label_source =~ "(/dev/storybook/components/forms/field)"

    help_source = story_file!("components/forms/help.story.exs")
    assert help_source =~ "aria-describedby="
    assert help_source =~ "help-story-single-"
    assert help_source =~ "Times are in UTC."
    assert help_source =~ "Fixtures.replydock_correlation_refs().ordinary"

    browser_owner = File.read!(Path.expand("../../e2e/tests/operator-storybook.spec.ts", __DIR__))

    focused_paths = browser_owner

    [receipt_sources] =
      Regex.run(~r/const phase260SourcePaths = \[(.*?)\];/s, browser_owner,
        capture: :all_but_first
      )

    for route <- [
          "/dev/storybook/components/forms/label",
          "/dev/storybook/components/forms/help"
        ] do
      assert focused_paths =~ route
    end

    assert receipt_sources =~ "storybookContentSourcePaths"
    assert receipt_sources =~ "lib/threadline/operator_surface/ui/form.ex"
  end

  test "Phase260 Form Error, Input and Field stories own production controls and states" do
    for {story, path, function, variation_ids} <- [
          {ThreadlinePhoenixWeb.Storybook.Components.Forms.ErrorStory,
           "components/forms/error.story.exs", :error, ~w(ordinary required)a},
          {ThreadlinePhoenixWeb.Storybook.Components.Forms.InputStory,
           "components/forms/input.story.exs", :field,
           ~w(text empty invalid long_value disabled suggestions)a},
          {ThreadlinePhoenixWeb.Storybook.Components.Forms.CheckboxStory,
           "components/forms/checkbox.story.exs", :field,
           ~w(unchecked checked invalid long_label disabled)a},
          {ThreadlinePhoenixWeb.Storybook.Components.Forms.TextareaStory,
           "components/forms/textarea.story.exs", :field,
           ~w(filled empty invalid multiline read_only)a},
          {ThreadlinePhoenixWeb.Storybook.Components.Forms.SelectStory,
           "components/forms/select.story.exs", :field,
           ~w(unselected selected invalid unavailable long_option disabled)a},
          {ThreadlinePhoenixWeb.Storybook.Components.Forms.DateTimeStory,
           "components/forms/date_time.story.exs", :field,
           ~w(selected open_ended at_minimum before_minimum disabled)a},
          {ThreadlinePhoenixWeb.Storybook.Components.Forms.FieldStory,
           "components/forms/field.story.exs", :field, [:ordinary]}
        ] do
      assert_component_story_contract!(
        story,
        path,
        Threadline.OperatorSurface.UI.Form,
        function,
        variation_ids,
        "Form"
      )
    end

    forms_index = story_file!("components/forms/_.index.exs")
    assert forms_index =~ "entry(\"error\"), do: [name: \"Error\", index: 2]"
    assert forms_index =~ "entry(\"input\"), do: [name: \"Text input\", index: 3]"
    assert forms_index =~ "entry(\"field\"), do: [name: \"Field\", index: 4]"

    error_source = story_file!("components/forms/error.story.exs")
    assert error_source =~ ~s(aria-invalid="true")
    assert error_source =~ "Choose an end time on or after the start time."
    assert error_source =~ "Enter a name for this saved search."

    input_source = story_file!("components/forms/input.story.exs")

    for fixture <- ~w(field correlation_id disabled long_value) do
      assert input_source =~ fixture
    end

    refute input_source =~ ~s(type: "checkbox")
    refute input_source =~ ~s(type: "select")
    refute input_source =~ ~s(type: "textarea")

    field_source = story_file!("components/forms/field.story.exs")

    assert field_source =~ "(/dev/storybook/components/forms)"
    assert input_source =~ "input-story-audited-tables"

    browser_owner = File.read!(Path.expand("../../e2e/tests/operator-storybook.spec.ts", __DIR__))

    focused_paths = browser_owner

    [receipt_sources] =
      Regex.run(~r/const phase260SourcePaths = \[(.*?)\];/s, browser_owner,
        capture: :all_but_first
      )

    for route <- [
          "/dev/storybook/components/forms/error",
          "/dev/storybook/components/forms/input",
          "/dev/storybook/components/forms/field"
        ] do
      assert focused_paths =~ route
    end

    assert receipt_sources =~ "storybookContentSourcePaths"
  end

  test "Phase260 Form Error Summary, Field Group and Radio stories own semantics" do
    for {story, path, function, variation_ids} <- [
          {ThreadlinePhoenixWeb.Storybook.Components.Forms.ErrorSummaryStory,
           "components/forms/error_summary.story.exs", :error_summary,
           ~w(one_error multiple_errors long_error)a},
          {ThreadlinePhoenixWeb.Storybook.Components.Forms.FieldGroupStory,
           "components/forms/field_group.story.exs", :field_group, ~w(ordinary long_legend)a},
          {ThreadlinePhoenixWeb.Storybook.Components.Forms.RadioStory,
           "components/forms/radio.story.exs", :radio,
           ~w(selected unselected disabled long_labels)a}
        ] do
      assert_component_story_contract!(
        story,
        path,
        Threadline.OperatorSurface.UI.Form,
        function,
        variation_ids,
        "Form"
      )
    end

    forms_index = story_file!("components/forms/_.index.exs")
    assert forms_index =~ "entry(\"error_summary\"), do: [name: \"Error Summary\", index: 5]"
    assert forms_index =~ "entry(\"field_group\"), do: [name: \"Field Group\", index: 6]"
    assert forms_index =~ "entry(\"radio\"), do: [name: \"Radio\", index: 7]"

    error_summary = story_file!("components/forms/error_summary.story.exs")
    assert error_summary =~ "mounted focus lifecycle"
    assert error_summary =~ "Fixture provenance"
    assert error_summary =~ "support-history-90d"

    field_group = story_file!("components/forms/field_group.story.exs")
    assert field_group =~ "Fixtures.replydock_correlation_refs().ordinary"
    assert field_group =~ "Fixtures.acme_4521_transaction().changes"
    assert field_group =~ "Search changes for a support incident (UTC)"

    radio = story_file!("components/forms/radio.story.exs")
    assert radio =~ "disabled: true"
    assert radio =~ "équipe de Montréal"

    form_owner =
      File.read!(Path.expand("../../../../lib/threadline/operator_surface/ui/form.ex", __DIR__))

    assert form_owner =~ "attr(:disabled, :boolean, default: false)"
    assert form_owner =~ "disabled={@disabled}"

    browser_owner = File.read!(Path.expand("../../e2e/tests/operator-storybook.spec.ts", __DIR__))

    focused_paths = browser_owner

    [receipt_sources] =
      Regex.run(~r/const phase260SourcePaths = \[(.*?)\];/s, browser_owner,
        capture: :all_but_first
      )

    for route <- [
          "/dev/storybook/components/forms/error_summary",
          "/dev/storybook/components/forms/field_group",
          "/dev/storybook/components/forms/radio"
        ] do
      assert focused_paths =~ route
    end

    assert receipt_sources =~ "storybookContentSourcePaths"
  end

  test "Actions, Display and Page guide is native documentation for every focused owner" do
    source = story_file!("components/guides/actions_display_page.story.exs")

    [doc] =
      Regex.run(~r/(?:def source_doc do|def doc do)\s+"""(.*?)"""/s, source,
        capture: :all_but_first
      )

    links =
      Regex.scan(
        ~r/href="(\/dev\/storybook\/components\/(?:actions|display|page)\/[^"]+)"/,
        source
      )
      |> Enum.map(&List.last/1)
      |> Enum.sort()

    # The guide links the focused catalog, i.e. every component the backend still
    # serves — archived stories stay loadable by URL but must not be advertised.
    expected_links =
      ThreadlinePhoenixWeb.Storybook.leaves()
      |> Enum.map(& &1.path)
      |> Enum.filter(
        &String.starts_with?(&1, ~w(/components/actions /components/display /components/page))
      )
      |> Enum.map(&("/dev/storybook" <> &1))
      |> Enum.sort()

    assert links == expected_links
    assert doc =~ "Storybook documentation only."
    refute source =~ "threadline_preview"
    refute source =~ "<UI."
    refute source =~ "class=\"threadline-ui"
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

  test "story taxonomy matches the required review levels" do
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
          "def doc do",
          "fixture provenance",
          "Threadline.OperatorSurface.StressFixtures",
          "threadline_preview",
          ~s(class="threadline-ui"),
          "data-tl-theme"
        ] do
      assert source =~ term, "expected story metadata or helper source to mention #{term}"
    end

    for ugly_case <- @ugly_cases do
      assert source =~ ugly_case, "missing representative ugly-data case #{ugly_case}"
    end
  end

  test "Form stories keep notes in native documentation" do
    form_guide = story_file!("components/guides/forms.story.exs")

    [form_doc] =
      Regex.run(~r/(?:def source_doc do|def doc do)\s+"""(.*?)"""\s+end/s, form_guide,
        capture: :all_but_first
      )

    assert form_doc =~ "Form component guide"
    assert form_doc =~ "Storybook documentation only."
    assert form_doc =~ "fixture provenance"
    assert form_doc =~ "static component examples do not submit or validate host form data"

    focused_form_links =
      ThreadlinePhoenixWeb.Storybook.leaves()
      |> Enum.map(& &1.path)
      |> Enum.filter(&String.starts_with?(&1, "/components/forms/"))

    assert focused_form_links != []

    for component <- focused_form_links do
      assert form_doc =~ "/dev/storybook#{component}"
      assert form_guide =~ ~s(href="/dev/storybook#{component}")
    end

    assert form_guide =~ "data-storybook-guide"
    refute form_guide =~ "threadline_preview"
    refute form_guide =~ "<UI.Form."
    refute form_guide =~ "preview_section"
  end

  test "Disclosures is native overlay guidance with one focused owner per link" do
    source = story_file!("components/guides/overlays.story.exs")
    doc = source_doc(ThreadlinePhoenixWeb.Storybook.Components.Guides.OverlaysStory)
    [template] = Regex.run(~r/~H"""(.*?)"""/s, source, capture: :all_but_first)

    assert doc =~ "Overlay component directory"
    assert doc =~ "Storybook documentation only."
    assert doc =~ "deterministic Storybook content"
    assert doc =~ "do not establish"
    assert template =~ "data-storybook-guide"
    refute source =~ "threadline_preview"
    refute source =~ "UI.Overlay."
    refute source =~ "UI.Display."

    owner_routes = [
      "/dev/storybook/components/overlays/toast",
      "/dev/storybook/components/overlays/reconnect_banner",
      "/dev/storybook/components/overlays/tooltip",
      "/dev/storybook/components/overlays/popover",
      "/dev/storybook/components/overlays/dropdown",
      "/dev/storybook/components/overlays/accordion",
      catalog_story_route!("storybook-overlay-modal-owner"),
      catalog_story_route!("storybook-overlay-drawer-owner"),
      "/dev/storybook/components/page/tabs",
      "/dev/storybook/components/page/segmented_control"
    ]

    for route <- owner_routes do
      assert doc =~ route
    end

    assert length(Regex.scan(~r/\]\(\/dev\/storybook\//, doc)) == length(owner_routes)
    refute story_file!("components/guides/data_display.story.exs") =~ "Data Display contracts"
  end

  test "every rendered production UI function has an exact focused native owner" do
    story_paths = Path.wildcard(Path.join(@storybook_root, "**/*.story.exs"))
    story_sources = Map.new(story_paths, &{&1, File.read!(&1)})

    calls =
      story_sources
      |> Enum.flat_map(fn {path, source} ->
        Regex.scan(
          ~r/<(?:Threadline\.OperatorSurface\.)?UI\.(Actions|Data|Display|Form|Overlay|Page)\.([a-z_]+)/,
          source,
          capture: :all_but_first
        )
        |> Enum.map(fn [namespace, function] -> {"UI.#{namespace}.#{function}/1", path} end)
      end)
      |> Enum.uniq()

    owner_index =
      story_sources
      |> Enum.flat_map(fn {path, source} ->
        Regex.scan(~r/def function,\s*do:\s*&([A-Za-z0-9_.]+)\/1/, source,
          capture: :all_but_first
        )
        |> Enum.map(fn
          ["LinkAdapter.threadline_link"] -> {"UI.Actions.link/1", path}
          [function] -> {function <> "/1", path}
        end)
      end)
      |> Enum.group_by(&elem(&1, 0), &elem(&1, 1))

    for {function, caller} <- calls do
      case function do
        "UI.Form.field/1" ->
          owners = Map.fetch!(owner_index, function)
          inputs = ~w(checkbox date_time field input select textarea)

          assert Enum.sort(owners) ==
                   Enum.map(inputs, &"storybook/components/forms/#{&1}.story.exs")

        "UI.Display.value/1" ->
          assert caller == "storybook/screens/transactions/reply_and_close.story.exs"
          assert story_sources[caller] =~ "<UI.Display.value"

        _ ->
          owners = Map.get(owner_index, function, [])

          assert length(owners) == 1,
                 "#{function} rendered by #{caller} needs one focused component owner"
      end
    end

    assert_exact_story_owner(
      owner_index,
      "UI.Overlay.accordion/1",
      "storybook/components/overlays/accordion.story.exs"
    )

    refute exact_story_owner?(
             owner_index,
             "UI.Overlay.accordion/1",
             "storybook/components/guides/overlays.story.exs"
           )

    refute exact_story_owner?(
             Map.delete(owner_index, "UI.Overlay.accordion/1"),
             "UI.Overlay.accordion/1",
             "storybook/components/overlays/accordion.story.exs"
           )

    refute exact_story_owner?(
             Map.update!(
               owner_index,
               "UI.Overlay.accordion/1",
               &(&1 ++ ["storybook/components/guides/overlays.story.exs"])
             ),
             "UI.Overlay.accordion/1",
             "storybook/components/overlays/accordion.story.exs"
           )
  end

  test "Phase260 Toast and Reconnect Banner stories own their production renderers" do
    assert_component_story_contract!(
      ThreadlinePhoenixWeb.Storybook.Components.Overlays.ToastStory,
      "components/overlays/toast.story.exs",
      Threadline.OperatorSurface.UI.Overlay,
      :toast,
      ~w(success error)a,
      "Overlay"
    )

    assert_component_story_contract!(
      ThreadlinePhoenixWeb.Storybook.Components.Overlays.ReconnectBannerStory,
      "components/overlays/reconnect_banner.story.exs",
      Threadline.OperatorSurface.UI.Overlay,
      :reconnect_banner,
      ~w(disconnected reconnecting)a,
      "Overlay",
      true
    )

    overlays_index = story_file!("components/overlays/_.index.exs")
    assert overlays_index =~ "entry(\"toast\"), do: [name: \"Toast\", index: 0]"

    assert overlays_index =~
             "entry(\"reconnect_banner\"), do: [name: \"Reconnect Banner\", index: 1]"

    toast = story_file!("components/overlays/toast.story.exs")
    assert toast =~ ~s|theme_mode="storybook"|
    assert toast =~ ~s|kind: "success"|

    reconnect = story_file!("components/overlays/reconnect_banner.story.exs")
    assert reconnect =~ "data-phx-main"
    assert reconnect =~ "phx-error"
    assert reconnect =~ "phx-loading"
    assert reconnect =~ ~s|theme_mode="storybook"|

    browser_owner = File.read!(Path.expand("../../e2e/tests/operator-storybook.spec.ts", __DIR__))

    focused_paths = browser_owner

    [receipt_sources] =
      Regex.run(~r/const phase260SourcePaths = \[(.*?)\];/s, browser_owner,
        capture: :all_but_first
      )

    for route <- [
          "/dev/storybook/components/overlays/toast",
          "/dev/storybook/components/overlays/reconnect_banner"
        ] do
      assert focused_paths =~ route
    end

    assert receipt_sources =~ "storybookContentSourcePaths"
  end

  test "Phase260 disclosures have isolated component owners and meaningful variations" do
    for {story, path, function, ids} <- [
          {ThreadlinePhoenixWeb.Storybook.Components.Overlays.TooltipStory,
           "components/overlays/tooltip.story.exs", :tooltip,
           ~w(closed open_preview pinned long_content)a},
          {ThreadlinePhoenixWeb.Storybook.Components.Overlays.PopoverStory,
           "components/overlays/popover.story.exs", :popover,
           ~w(closed open_preview long_content)a},
          {ThreadlinePhoenixWeb.Storybook.Components.Overlays.DropdownStory,
           "components/overlays/dropdown.story.exs", :dropdown,
           ~w(closed open_preview long_content disabled)a},
          {ThreadlinePhoenixWeb.Storybook.Components.Overlays.AccordionStory,
           "components/overlays/accordion.story.exs", :accordion,
           ~w(multiple_sections collapsed expanded long_title)a}
        ] do
      assert_component_story_contract!(
        story,
        path,
        Threadline.OperatorSurface.UI.Overlay,
        function,
        ids,
        "Overlay",
        true
      )
    end

    tooltip = story_file!("components/overlays/tooltip.story.exs")
    assert tooltip =~ "aria-describedby"
    assert tooltip =~ "aria-describedby={description_id}"
    assert tooltip =~ "Fixtures.sample(\"long_string\")"
    assert tooltip =~ "Fixtures.sample(\"non_ascii\")"

    popover = story_file!("components/overlays/popover.story.exs")
    assert popover =~ "Fixtures.sample(\"long_string\")"
    assert popover =~ "Fixtures.sample(\"non_ascii\")"

    overlay_renderer =
      File.read!(
        Path.expand("../../../../lib/threadline/operator_surface/ui/overlay.ex", __DIR__)
      )

    assert overlay_renderer =~ "aria-controls={@id}"
    assert overlay_renderer =~ "aria-haspopup=\"dialog\""

    dropdown = story_file!("components/overlays/dropdown.story.exs")
    assert dropdown =~ ~s|JS.exec("data-tl-close"|
    assert dropdown =~ ~s|role="menuitem" aria-disabled="true"|
    refute dropdown =~ "href=\\\"/audit/exports"

    overlays_index = story_file!("components/overlays/_.index.exs")

    for {route, label} <- [
          {"tooltip", "Tooltip"},
          {"popover", "Popover"},
          {"dropdown", "Dropdown"},
          {"accordion", "Accordion"}
        ] do
      assert overlays_index =~ ~s|entry("#{route}"), do: [name: "#{label}"|
      assert File.exists?(Path.join(@storybook_root, "components/overlays/#{route}.story.exs"))
    end

    browser_owner = File.read!(Path.expand("../../e2e/tests/operator-storybook.spec.ts", __DIR__))

    for route <- [
          "/dev/storybook/components/overlays/tooltip",
          "/dev/storybook/components/overlays/popover",
          "/dev/storybook/components/overlays/dropdown",
          "/dev/storybook/components/overlays/accordion"
        ] do
      assert browser_owner =~ route
    end

    assert browser_owner =~ "storybookContentSourcePaths"
  end

  test "Switch and Combobox component stories own their production controls" do
    for {story, path, function, variation_ids} <- [
          {ThreadlinePhoenixWeb.Storybook.Components.Forms.SwitchStory,
           "components/forms/switch.story.exs", :switch, ~w(checked unchecked disabled)a},
          {ThreadlinePhoenixWeb.Storybook.Components.Forms.ComboboxStory,
           "components/forms/combobox.story.exs", :combobox,
           ~w(populated empty_value long_options)a}
        ] do
      assert_component_story_contract!(
        story,
        path,
        Threadline.OperatorSurface.UI.Form,
        function,
        variation_ids,
        "Form",
        true
      )
    end

    switch = story_file!("components/forms/switch.story.exs")

    for state <- ~w(checked unchecked disabled),
        do: assert(switch =~ "switch-story-single-#{state}")

    assert switch =~ "disabled: disabled.disabled"

    combobox = story_file!("components/forms/combobox.story.exs")

    for state <- ~w(populated empty-value long-options),
        do: assert(combobox =~ "combobox-story-single-#{state}")

    assert combobox =~ "disabled-input state"
    assert combobox =~ "global attributes are placed on the outer wrapper"
  end

  test "Data Table and Data Panel own separate focused component stories" do
    assert_component_story_contract!(
      ThreadlinePhoenixWeb.Storybook.Components.Data.DataTableStory,
      "components/data/data_table.story.exs",
      Threadline.OperatorSurface.UI.Data,
      :data_table,
      ~w(one many zero repeated_labels long_values mixed_severity row_actions default_density)a,
      "Data",
      true
    )

    assert_component_story_contract!(
      ThreadlinePhoenixWeb.Storybook.Components.Data.DataPanelStory,
      "components/data/data_panel.story.exs",
      Threadline.OperatorSurface.UI.Data,
      :data_panel,
      ~w(populated loading empty error stale no_data permission unavailable)a,
      "Data",
      true
    )

    data_index =
      catalog_source_file!(
        "catalog-path-examples-threadline-phoenix-storybook-components-data-index-exs"
      )

    assert data_index =~ ~s|def folder_name, do: "Data"|
    assert data_index =~ ~s|entry("data_table"), do: [name: "Data Table"|
    assert data_index =~ ~s|entry("data_panel"), do: [name: "Data Panel"|

    table = story_file!("components/data/data_table.story.exs")

    assert table =~
             ~r/<.threadline_preview theme_mode="storybook"[^>]*>\s*<div class="tl-table-wrap">\s*<.psb-variation/

    assert table =~ "Fixtures.sample(\"long_id\")"
    assert table =~ "Fixtures.sample(\"non_ascii\")"
    assert table =~ "row_id: fn row ->"
    assert table =~ "row_status: fn row -> row.severity end"
    assert table =~ "tbody_id:"
    assert table =~ ~s|<:col :let={row} label=\\"Audit Change\\">|

    repeated_labels =
      ThreadlinePhoenixWeb.Storybook.Components.Data.DataTableStory.variations()
      |> Enum.find(&(&1.id == :repeated_labels))

    assert repeated_labels
    repeated_rows = repeated_labels.attributes.rows
    assert length(repeated_rows) == 25
    assert Enum.map(repeated_rows, & &1.operation) == List.duplicate("insert", 25)
    assert repeated_rows |> Enum.map(& &1.id) |> Enum.uniq() |> length() == 25

    assert Enum.all?(repeated_rows, &(&1.record != "" and &1.captured_at != ""))

    panel = story_file!("components/data/data_panel.story.exs")
    assert panel =~ "state: :loading"
    assert panel =~ "state: :empty"
    assert panel =~ "state: :error"
    assert panel =~ "as_of: stale.as_of"
    assert panel =~ "slots: [data_slot(), pager_slot(boundary)]"
    assert panel =~ "slots: [data_slot()]"
  end

  test "Stale Banner and Coverage Verdict own focused Data component stories" do
    assert_component_story_contract!(
      ThreadlinePhoenixWeb.Storybook.Components.Data.StaleBannerStory,
      "components/data/stale_banner.story.exs",
      Threadline.OperatorSurface.UI.Data,
      :stale_banner,
      ~w(ordinary long_object_label no_timestamp)a,
      "Data",
      true
    )

    stale_banner = story_file!("components/data/stale_banner.story.exs")
    assert stale_banner =~ "Fixtures.sample(\"stale\")"
    assert stale_banner =~ "ticket replies from the North America support inbox"
    assert stale_banner =~ "stale-banner-story-single-long-object-label"

    coverage_module = ThreadlinePhoenixWeb.Storybook.Sections.CoverageVerdictStory
    Code.ensure_loaded!(coverage_module)
    renderer = apply(coverage_module, :function, [])

    assert {:module, Threadline.OperatorSurface.Live.CoverageLive.Components} =
             :erlang.fun_info(renderer, :module)

    assert {:name, :coverage_verdict} = :erlang.fun_info(renderer, :name)
    assert {:arity, 1} = :erlang.fun_info(renderer, :arity)

    [variation | boundaries] = apply(coverage_module, :variations, [])

    assert Enum.map(boundaries, & &1.id) ==
             [:ready, :not_ready, :needs_fix, :empty, :warnings, :earlier_results, :long_schema]

    assert variation.id == :tracked_ready
    assert variation.description != ""
    assert is_nil(variation.note)
    assert variation.attributes.schema == "public"
    assert variation.attributes.snapshot.covered_count == 3
    assert variation.attributes.snapshot.uncovered_count == 0
    assert variation.attributes.snapshot.expected_uncovered_count == 1

    coverage_verdict = story_file!("sections/coverage_verdict.story.exs")
    assert coverage_verdict =~ "def function, do: &Components.coverage_verdict/1"
    assert coverage_verdict =~ "fixture.coverage-readiness-ordinary"
    assert coverage_verdict =~ ~s|threadline_preview theme_mode="storybook"|
    assert coverage_verdict =~ "PhoenixStorybook provides the"

    data_index =
      catalog_source_file!(
        "catalog-path-examples-threadline-phoenix-storybook-components-data-index-exs"
      )

    assert data_index =~ ~s|entry("stale_banner"), do: [name: "Stale Banner"|
    refute data_index =~ ~s|entry("coverage_verdict")|

    assert story_file!("sections/_.index.exs") =~
             ~s|entry("coverage_verdict"), do: [name: "Coverage readiness"|
  end

  test "Modal and Drawer keep Storybook documentation outside product compositions" do
    overlay_stories = [
      {
        ThreadlinePhoenixWeb.Storybook.Components.Overlays.ModalStory,
        :modal,
        "Destructive retention confirmation",
        "long_id audit reference from the Threadline sample fixtures",
        "The mounted retention route owns authorization and deletion.",
        "Open standard dialog",
        [
          {:default, "modal-story-single-default-title", "modal-story-single-default-description",
           "storybook-prune-confirm",
           "Permanently remove audit records older than the configured retention window."},
          {:long_content, "modal-story-single-long-content-title",
           "modal-story-single-long-content-description", "storybook-prune-confirm-long",
           "The first return label expired"},
          {:confirmation_error, "modal-story-single-confirmation-error-title",
           "modal-story-single-confirmation-error-description", "storybook-prune-confirm-error",
           "The confirmation does not match"}
        ],
        "Prune records permanently"
      },
      {
        ThreadlinePhoenixWeb.Storybook.Components.Overlays.DrawerStory,
        :drawer,
        "Audit action filter drawer",
        "representative audit action value ticket.reopened",
        "Mounted route filtering remains with the host activity screen.",
        "Open audit filters",
        [
          {:default, "drawer-story-single-default-title",
           "drawer-story-single-default-description", "drawer-action",
           "Filter the activity list to matching audit actions."},
          {:long_content, "drawer-story-single-long-content-title",
           "drawer-story-single-long-content-description", "drawer-action-long",
           "The first return label expired"},
          {:immediate_motion, "drawer-story-single-immediate-motion-title",
           "drawer-story-single-immediate-motion-description", "drawer-action-immediate",
           "Filter the activity list to matching audit actions."}
        ],
        "Apply filters"
      }
    ]

    for {
          module,
          function_name,
          purpose,
          provenance,
          limitation,
          trigger,
          variation_expectations,
          product_action
        } <- overlay_stories do
      Code.ensure_loaded!(module)

      component_function = apply(module, :function, [])

      assert :erlang.fun_info(component_function, :module) ==
               {:module, Threadline.OperatorSurface.UI.Overlay}

      assert :erlang.fun_info(component_function, :name) == {:name, function_name}
      assert apply(module, :aliases, []) == [Threadline.OperatorSurface.UI]

      assert apply(module, :imports, []) == [
               {ThreadlinePhoenixWeb.Storybook.Wrapper, [threadline_preview: 1]}
             ]

      doc = source_doc(module)
      assert %PhoenixStorybook.Stories.Doc{} = doc
      assert doc.header =~ purpose
      assert doc.body =~ provenance
      assert doc.body =~ limitation

      template = apply(module, :template, [])
      assert template =~ "threadline_preview"
      assert template =~ trigger
      assert template =~ "tl-storybook-contained-dialog"
      assert template =~ "JS.push_focus()"
      refute template =~ "preview_section"

      variations = apply(module, :variations, [])

      expected_ids =
        if module == ThreadlinePhoenixWeb.Storybook.Components.Overlays.ModalStory,
          do: [:default, :long_content, :confirmation_error],
          else: [:default, :long_content, :immediate_motion]

      assert Enum.map(variations, & &1.id) == expected_ids

      all_slot_ids =
        for {variation, {variation_id, title_id, description_id, control_id, content}} <-
              Enum.zip(variations, variation_expectations),
            into: [] do
          assert variation.id == variation_id

          expected_description =
            cond do
              variation_id == :immediate_motion ->
                "closes without the slide-out animation"

              module != ThreadlinePhoenixWeb.Storybook.Components.Overlays.ModalStory ->
                if(variation_id == :default, do: "Open", else: "long")

              variation_id == :default ->
                "Standard dialog"

              variation_id == :long_content ->
                "Long content"

              variation_id == :confirmation_error ->
                "Confirmation error"
            end

          assert variation.description =~ expected_description
          assert is_nil(variation.note)
          assert variation.attributes.show == false
          assert Map.has_key?(variation.attributes, :on_cancel)
          assert variation.template =~ "threadline_preview"
          assert variation.template =~ "<.psb-variation/>"

          slots = Enum.join(variation.slots, "\n")
          assert slots =~ title_id
          assert slots =~ description_id
          assert slots =~ control_id
          assert slots =~ content
          if variation_id == :default, do: assert(slots =~ product_action)

          ids = Regex.scan(~r/\bid="([^"]+)"/, slots, capture: :all_but_first) |> List.flatten()
          assert length(ids) == length(Enum.uniq(ids))
          refute slots =~ "static preview"
          refute slots =~ "focus behavior"
          refute slots =~ "isolated drawer preview"
          ids
        end
        |> List.flatten()

      assert length(all_slot_ids) == length(Enum.uniq(all_slot_ids)),
             "each Modal/Drawer variation must own distinct labels and controls"
    end
  end

  test "overlay stories cover the UI-SPEC minimum with inert focus-contract examples" do
    modal_source = story_file!("components/overlays/modal.story.exs")

    for {component, path, production_function} <- @overlay_contracts do
      source = story_file!(path)

      [owner] =
        Regex.run(~r/def function,\s*do:\s*&([A-Za-z0-9_.]+\/1)/, source, capture: :all_but_first)

      assert owner == production_function,
             "#{component} must point directly to #{production_function} in #{path}"
    end

    assert modal_source =~ "focus"
    assert modal_source =~ "inert destructive"
    refute modal_source =~ "phx-submit"

    assert modal_source =~ "modal_template(:default, \"Open standard dialog\")"

    assert String.contains?(
             modal_source,
             "JS.push(\"psb-assign\", value: %{variation_id: :" <>
               <<35>> <>
               "{variation_id}, show: true})"
           )

    assert length(Regex.scan(~r/JS\.push\(/, modal_source)) == 5

    assert length(
             Regex.scan(
               ~r/JS\.push\("psb-assign", value: %\{variation_id: :default, show: false\}\)/,
               modal_source
             )
           ) == 1

    assert modal_source =~ "variation_id: :long_content, show: false"
    assert modal_source =~ "variation_id: :confirmation_error, show: false"
    assert modal_source =~ "Fixtures.sample(\"long_string\")"

    assert modal_source =~ ~r/attributes:\s*%\{\s*show:\s*false,\s*on_cancel:/s
    refute modal_source =~ "<form"

    [destructive_button] =
      Regex.run(~r/<button\b[^>]*>\s*Prune records permanently\s*<\/button>/s, modal_source)

    is_inert_button = fn button ->
      button =~
        ~r/\A<button\b[^>]*\btype="button"[^>]*>\s*Prune records permanently\s*<\/button>\z/s and
        not Regex.match?(
          ~r/\b(?:phx-[\w-]+|on[a-z]+|href|formaction|formmethod|form)\s*=/i,
          button
        )
    end

    assert is_inert_button.(destructive_button)

    wired_button =
      String.replace(
        destructive_button,
        ">Prune records permanently",
        ~s| phx-click={JS.push("retention.prune")}>Prune records permanently|
      )

    refute wired_button == destructive_button

    refute is_inert_button.(wired_button),
           "the destructive-action negative control must reject event wiring"
  end

  test "Data Display guide links to native component owners outside product previews" do
    source = story_file!("components/guides/data_display.story.exs")

    [doc] =
      Regex.run(~r/(?:def source_doc do|def doc do)\s+"""(.*?)"""\s+end/s, source,
        capture: :all_but_first
      )

    [render] = Regex.run(~r/~H"""(.*?)"""/s, source, capture: :all_but_first)

    assert doc =~ "Data Display component guide"

    assert doc =~
             "Fixture provenance: individual component stories use deterministic Storybook fixtures."

    assert doc =~ "Storybook documentation only."
    refute render =~ "threadline_preview"
    assert render =~ "data-storybook-guide"
    refute render =~ "threadline-ui"

    for href <- [
          "/dev/storybook/components/display/ref",
          "/dev/storybook/components/display/kv",
          "/dev/storybook/components/display/code_block",
          "/dev/storybook/components/page/page_header",
          "/dev/storybook/components/page/pager",
          "/dev/storybook/components/page/toolbar",
          "/dev/storybook/components/page/detail_header",
          "/dev/storybook/components/page/tabs",
          "/dev/storybook/components/page/segmented_control",
          "/dev/storybook/components/data/data_table",
          "/dev/storybook/components/data/data_panel"
        ] do
      assert doc =~ href
    end
  end

  test "Data Display component stories own focused production renderers and fixtures" do
    for {path, renderer, fixture_marker} <- @data_display_component_stories do
      source = story_file!(path)

      assert source =~ "use PhoenixStorybook.Story, :component",
             "#{path} must be a component story"

      assert source =~ renderer, "#{path} must bind its production renderer"
      assert source =~ "def variations do", "#{path} must own variations separately"

      assert source =~ fixture_marker,
             "#{path} must retain fixture provenance for #{fixture_marker}"
    end
  end

  test "each allowlisted group fixture has one focused story and duplicate galleries are absent" do
    references = catalog_source_refs!()

    focused_paths =
      @focused_group_contracts
      |> Enum.map(fn {_, _, _, path, _, _, _, _} ->
        "examples/threadline_phoenix/#{@storybook_root}/#{path}"
      end)
      |> Enum.sort()

    focused_references =
      Enum.filter(references, fn reference ->
        String.starts_with?(
          reference["path"],
          "examples/threadline_phoenix/#{@storybook_root}/groups/"
        ) and
          String.ends_with?(reference["path"], ".story.exs") and
          reference["fixtureId"] in @group_story_ids
      end)

    assert Enum.map(focused_references, & &1["path"]) |> Enum.sort() == focused_paths

    focused_story_ids = Enum.map(@focused_group_contracts, &elem(&1, 1))
    assert Enum.sort(focused_story_ids) == Enum.sort(@group_story_ids)

    registered_group_stories =
      Path.wildcard(Path.join(@storybook_root, "groups/*.story.exs"))
      |> Enum.sort()

    assert registered_group_stories ==
             [
               Path.join(@storybook_root, "groups/app_shell.story.exs"),
               Path.join(@storybook_root, "groups/clipboard_feedback.story.exs"),
               Path.join(@storybook_root, "groups/timeline_filters.story.exs")
               | Enum.map(@focused_group_contracts, fn {_, _, _, path, _, _, _, _} ->
                   Path.join(@storybook_root, path)
                 end)
             ]
             |> Enum.sort()

    refute File.exists?(Path.join(@storybook_root, "groups/operator_groups.story.exs"))
    refute File.exists?(Path.join(@storybook_root, "patterns/operator_patterns.story.exs"))

    retired_gallery_ids = [
      "catalog-path-examples-threadline-phoenix-storybook-groups-operator-groups-story-exs",
      "catalog-path-examples-threadline-phoenix-storybook-patterns-operator-patterns-story-exs"
    ]

    refute Enum.any?(references, &(&1["id"] in retired_gallery_ids))
  end

  test "focused group pages keep their canonical fixture and static boundary in native docs" do
    references = catalog_source_refs!()

    for {key, story_id, fixture_key, path, route, module, renderer, preview_marker} <-
          @focused_group_contracts do
      source = story_file!(path)
      assert source =~ ~s|Fixtures.group_sample("#{key}")|
      assert source =~ renderer

      expected_path = "examples/threadline_phoenix/#{@storybook_root}/#{path}"
      [reference] = Enum.filter(references, &(&1["path"] == expected_path))
      assert reference["catalogRoute"] == route
      assert reference["fixtureId"] == story_id
      assert reference["fixtureKey"] == fixture_key
      assert reference["limitation"] =~ "Static Storybook composition"
      assert catalog_story_route!(reference["id"]) == route

      Code.ensure_loaded!(module)
      doc = source_doc(module)
      html = render_story(module)

      assert doc =~ "Fixture identity: `#{story_id}`"
      assert doc =~ "fixture key: `#{fixture_key}`"
      assert doc =~ "does not read a mounted record"
      assert html =~ preview_marker
      assert html =~ ~s|class="threadline-ui"|
      refute html =~ story_id
      refute html =~ "No mounted product route"
    end
  end

  test "Acme transaction excerpt keeps native documentation outside the product composition" do
    stories = [
      {
        ThreadlinePhoenixWeb.Storybook.Screens.Transactions.ReplyAndCloseStory,
        "screens/transactions/reply_and_close.story.exs",
        "Acme ticket #4521",
        ["seeded reply", "ticket closure"],
        ["route.transaction", "proof-4521-db"],
        [
          "Transaction",
          "ticket_replied_and_closed",
          "closer@acme.example.com",
          "walk-acme-4521-close"
        ],
        []
      }
    ]

    for {module, path, purpose, documentation_markers, preview_annotations, product_markers,
         forbidden_preview_copy} <-
          stories do
      Code.ensure_loaded!(module)
      doc = source_doc(module)
      html = render_story(module)

      assert doc =~ purpose, "#{path} must identify its purpose in native Storybook documentation"

      for marker <- documentation_markers do
        assert doc =~ marker, "#{path} must retain #{marker} in native Storybook documentation"
      end

      assert html =~ ~s|class="threadline-ui"|

      for annotation <- preview_annotations do
        refute html =~ annotation,
               "#{path} must not render Storybook-authored annotation #{annotation} as product UI"
      end

      for annotation <- forbidden_preview_copy do
        refute html =~ annotation,
               "#{path} must not render fixture-ledger copy #{annotation} as product UI"
      end

      for marker <- product_markers do
        assert html =~ marker, "#{path} must retain production content #{marker}"
      end
    end
  end

  test "Phase261 Exports expose ordinary, empty, and failed states as focused scene pages" do
    stories = [
      {
        "ordinary",
        ThreadlinePhoenixWeb.Storybook.Screens.Exports.ReadyToDownloadStory,
        "ExportStatusLive.Components.job_history",
        ["scenario.acme-4521-investigation", "completed-job projection"],
        ["data-testid=\"export-jobs\"", "Completed"]
      },
      {
        "empty",
        ThreadlinePhoenixWeb.Storybook.Sections.Exports.EmptyStory,
        "Components.history_empty",
        ["production empty-state renderer", "does not read host data"],
        ["No export jobs", "Start an export from Timeline"]
      },
      {
        "error",
        ThreadlinePhoenixWeb.Storybook.Sections.Exports.ErrorStory,
        "Components.history_error",
        ["retry button is inert", "seeded failed-job record"],
        ["role=\"alert\"", "Export history could not be loaded", "Refresh export history"]
      },
      {
        "denied",
        ThreadlinePhoenixWeb.Storybook.Sections.Exports.DeniedStory,
        "UnsupportedView.unsupported_view",
        [
          "Unsupported.export_denied_descriptor/0",
          "does not establish that a host request was authorized or denied"
        ],
        ["Export access needed", "Ask your developers to give your account export access."]
      },
      {
        "many",
        ThreadlinePhoenixWeb.Storybook.Sections.Exports.ManyStory,
        "ExportStatusLive.Components.job_history",
        ["four jobs across its existing readiness groups", "does not create export jobs"],
        ["Completed", "Queued", "Processing", "Failed"]
      },
      {
        "long_text",
        ThreadlinePhoenixWeb.Storybook.Sections.Exports.LongTextStory,
        "ExportStatusLive.Components.job_history",
        ["shared `long_id` and `long_string` samples", "complete fixture values"],
        ["return label"]
      }
    ]

    scenes = Enum.map(stories, &elem(&1, 0))

    operation_cases =
      Enum.map(ThreadlinePhoenixWeb.Storybook.Fixtures.operation_cases(), &Atom.to_string/1)

    assert scenes == operation_cases -- ~w(zero partial loading)

    assert story_file!("sections/export_job_history.story.exs") =~
             "Fixtures.operations_exports(:partial)"

    for {scene, module, renderer, documentation_markers, content_markers} <- stories do
      {story_level, story_slug} =
        if scene == "ordinary", do: {"screens", "ready_to_download"}, else: {"sections", scene}

      source = story_file!("#{story_level}/exports/#{story_slug}.story.exs")
      assert source =~ "Fixtures.operations_exports(:#{scene})"
      assert source =~ renderer
      refute source =~ "Demo.Seed"
      refute source =~ "Repo."

      Code.ensure_loaded!(module)
      doc = source_doc(module)
      normalized_doc = Regex.replace(~r/\s+/, doc, " ")

      html =
        Phoenix.LiveViewTest.render_component(
          fn assigns -> apply(module, :render, [assigns]) end,
          %{}
        )

      for marker <-
            [
              "route.exports",
              "job.operator-export-status",
              "source-exports-6",
              "proof-exports-1",
              "proof-exports-2",
              "operations_exports(:#{scene})"
            ] ++ documentation_markers do
        assert normalized_doc =~ marker,
               "#{scene} Export documentation must retain #{marker}"
      end

      assert html =~ ~s|class="threadline-ui"|
      for marker <- content_markers, do: assert(html =~ marker)
      refute html =~ "Static examples do not establish permissions"

      fixture =
        apply(ThreadlinePhoenixWeb.Storybook.Fixtures, :operations_exports, [
          String.to_existing_atom(scene)
        ])

      assert fixture ==
               apply(ThreadlinePhoenixWeb.Storybook.Fixtures, :operations_exports, [
                 String.to_existing_atom(scene)
               ])

      if scene == "partial" do
        [job] = Enum.flat_map(fixture.job_groups, & &1.jobs)
        assert fixture.jobs_count == 1
        assert is_nil(job.file_path)
        assert %DateTime{} = job.started_at
      end

      if scene == "zero" do
        assert fixture.jobs_count == 0
        assert fixture.job_groups == []
      end

      if scene == "many" do
        jobs = Enum.flat_map(fixture.job_groups, & &1.jobs)
        assert fixture.jobs_count == 4

        assert Enum.sort(Enum.map(jobs, & &1.status)) == [
                 "completed",
                 "failed",
                 "pending",
                 "running"
               ]
      end

      if scene == "long_text" do
        [job] = Enum.flat_map(fixture.job_groups, & &1.jobs)
        assert fixture.jobs_count == 1
        assert job.id == ThreadlinePhoenixWeb.Storybook.Fixtures.sample("long_id")

        assert job.query_params["correlation_id"] ==
                 ThreadlinePhoenixWeb.Storybook.Fixtures.sample("long_string")

        assert html =~ ThreadlinePhoenixWeb.Storybook.Fixtures.sample("long_id")
        assert html =~ ThreadlinePhoenixWeb.Storybook.Fixtures.sample("long_string")
      end
    end
  end

  test "Phase261 Retention screens preserve their fixture scene and static boundary" do
    long_id = ThreadlinePhoenixWeb.Storybook.Fixtures.sample("long_id")

    stories = [
      {
        "ordinary",
        ThreadlinePhoenixWeb.Storybook.Screens.Retention.OrdinaryStory,
        ["Recent cleanups", "Completed"],
        ["completed run that deleted 14 audit changes", "separate estimate for the next run"]
      },
      {
        "empty",
        ThreadlinePhoenixWeb.Storybook.Screens.Retention.EmptyStory,
        ["No cleanups recorded"],
        ["no runs", "not a recorded run"]
      },
      {
        "loading",
        ThreadlinePhoenixWeb.Storybook.Screens.Retention.StartCleanup.LoadingStory,
        ["Estimating deletions…", "role=\"status\""],
        ["loading state", "not a live request"]
      },
      {
        "error",
        ThreadlinePhoenixWeb.Storybook.Screens.Retention.ErrorStory,
        ["Cleanup history could not be loaded"],
        [
          "static projection",
          "not a saved failed run",
          "not a retry result",
          "not an authorization decision",
          "no SQL query, refresh, prune, scheduling, or mutation"
        ]
      },
      {
        "denied",
        ThreadlinePhoenixWeb.Storybook.Screens.Retention.DeniedStory,
        ["Audit cleanup isn’t turned on"],
        [
          "illustration",
          "not an authorization decision",
          "not a response from the host",
          "no SQL query, refresh, prune, scheduling, or mutation"
        ]
      },
      {
        "partial",
        ThreadlinePhoenixWeb.Storybook.Screens.Retention.PartialStory,
        [
          "Not started",
          "No start time recorded"
        ],
        [
          "one queued row",
          "no start time, duration, or completion time",
          "queued status and says it has not started",
          "no completed run yet",
          "static estimate",
          "not a partial SQL query result",
          "not a recorded outcome",
          "no SQL query, prune, schedule, refresh, or mutation"
        ]
      },
      {
        "zero",
        ThreadlinePhoenixWeb.Storybook.Screens.Retention.StartCleanup.ZeroStory,
        ["Nothing to delete"],
        ["separate review route", "zero-count fixture", "zero preview candidates"]
      },
      {
        "many",
        ThreadlinePhoenixWeb.Storybook.Screens.Retention.ManyStory,
        ["Completed", "Failed", "Run cleanup again", "4200 before it stopped"],
        ["four history rows", "failed after deleting", "found nothing to delete"]
      },
      {
        "long_text",
        ThreadlinePhoenixWeb.Storybook.Screens.Retention.LongTextStory,
        ["2147483647", "service_account/" <> long_id],
        ["complete", "long_id", "without abbreviation"]
      }
    ]

    scenes = Enum.map(stories, &elem(&1, 0))

    operation_cases =
      Enum.map(ThreadlinePhoenixWeb.Storybook.Fixtures.operation_cases(), &Atom.to_string/1)

    assert scenes == operation_cases, "Retention must own every operation scene exactly once"

    for {scene, module, content_markers, documentation_markers} <- stories do
      source =
        story_file!(
          if scene in ["zero", "loading"],
            do: "screens/retention/start_cleanup/#{scene}.story.exs",
            else: "screens/retention/#{scene}.story.exs"
        )

      assert source =~ "Fixtures.operations_retention(:#{scene})"
      # One story shows exactly one screen: Start a cleanup for its own two
      # states, the Audit cleanup page for everything else.
      if scene in ["zero", "loading"] do
        assert source =~ "<RetentionPreview.start_screen scene={@scene} />"
        refute source =~ "<RetentionPreview.screen scene={@scene} />"
      else
        assert source =~ "<RetentionPreview.screen scene={@scene} />"
        refute source =~ "start_screen"
      end

      refute source =~ "Repo."
      refute source =~ "Demo.Seed"
      refute source =~ "Pruner.trigger_if_target"

      Code.ensure_loaded!(module)
      doc = source_doc(module)
      normalized_doc = Regex.replace(~r/\s+/, doc, " ")

      for marker <-
            [
              "route.retention",
              "job.operator-retention-operations",
              "source-retention-preview",
              "source-retention-6",
              "proof-retention-1",
              "proof-retention-2",
              "operations_retention(:#{scene})",
              "static",
              "SQL",
              "destructive confirmation target"
            ] ++ documentation_markers do
        assert normalized_doc =~ marker,
               "#{scene} Retention documentation must retain #{marker}"
      end

      html =
        Phoenix.LiveViewTest.render_component(
          fn assigns -> apply(module, :render, [assigns]) end,
          %{}
        )

      assert html =~ ~s|data-threadline-screen-preview="true"|
      assert html =~ ~s|data-tl-theme="storybook"|
      assert html =~ ~s|class="tl-page"|

      if scene in ["zero", "loading"] do
        assert html =~ "Start a cleanup"
        refute html =~ "Recent cleanups"
      end

      if scene == "zero" do
        refute html =~ "Start the cleanup"
        refute html =~ "Estimate deletions"
      end

      if scene not in ["denied", "zero", "loading"] do
        assert html =~ "Audit cleanup"
        assert html =~ "Start a cleanup"
        assert html =~ "Recent cleanups"
      end

      for marker <- content_markers, do: assert(html =~ marker)
      refute Regex.match?(~r/<[^>]*\sphx-(?:submit|click)=/, html)

      fixture =
        apply(ThreadlinePhoenixWeb.Storybook.Fixtures, :operations_retention, [
          String.to_existing_atom(scene)
        ])

      assert fixture.scene == String.to_existing_atom(scene)
      assert fixture.runs_count == length(fixture.runs)
      assert fixture.retention_actions == %{evidence_path: nil}
    end

    ordinary = ThreadlinePhoenixWeb.Storybook.Fixtures.operations_retention(:ordinary)
    assert ordinary.runs_count == 1
    assert ordinary.retention_summary.total_deleted == 14
    assert ordinary.preview.result.deleted_changes == 14

    empty = ThreadlinePhoenixWeb.Storybook.Fixtures.operations_retention(:empty)
    assert empty.runs == []
    assert is_nil(empty.preview)
    assert empty.preview_state == :idle

    loading = ThreadlinePhoenixWeb.Storybook.Fixtures.operations_retention(:loading)
    assert loading.runs == []
    assert is_nil(loading.preview)
    assert loading.preview_state == :loading

    error = ThreadlinePhoenixWeb.Storybook.Fixtures.operations_retention(:error)
    assert error.runs == []
    assert is_nil(error.preview)
    assert error.preview_state == :error

    denied = ThreadlinePhoenixWeb.Storybook.Fixtures.operations_retention(:denied)
    assert denied.runs == []
    assert is_nil(denied.preview)
    assert denied.preview_state == :error

    partial = ThreadlinePhoenixWeb.Storybook.Fixtures.operations_retention(:partial)
    assert partial.runs_count == 1
    assert partial.retention_summary.latest_completed == "No completed cleanup yet"
    assert is_nil(partial.retention_summary.total_deleted)
    assert partial.preview.result.deleted_changes == 14
    assert partial.preview.policy.delete_empty_transactions == false
    [{_dom_id, partial_run}] = partial.runs
    assert partial_run.status == "queued"
    assert partial_run.deleted_count == 0
    assert is_nil(partial_run.duration_ms)
    assert is_nil(partial_run.started_at)
    assert is_nil(partial_run.completed_at)

    zero = ThreadlinePhoenixWeb.Storybook.Fixtures.operations_retention(:zero)
    assert zero.runs == []
    assert zero.runs_count == 0
    assert zero.preview_state == :ready
    assert zero.preview.result.deleted_changes == 0
    assert zero.preview.result.deleted_transactions == 0

    many = ThreadlinePhoenixWeb.Storybook.Fixtures.operations_retention(:many)
    assert many.runs_count == 4
    assert many.retention_summary.total_deleted == 22_854
    assert many.retention_summary.missing_deletion_counts == 0
    assert many.retention_summary.failure_count == 1
    assert is_binary(many.latest_failure_id)
    assert Enum.count(many.runs, fn {_dom_id, run} -> run.status == "completed" end) == 3
    assert Enum.count(many.runs, fn {_dom_id, run} -> run.status == "failed" end) == 1
    assert many.preview_state == :idle
    assert is_nil(many.preview)

    long_text = ThreadlinePhoenixWeb.Storybook.Fixtures.operations_retention(:long_text)
    assert long_text.runs_count == 1
    [{_dom_id, long_text_run}] = long_text.runs
    assert long_text_run.actor_ref.id == long_id
    assert long_text_run.deleted_count == 2_147_483_647
    assert long_text.retention_summary.total_deleted == 2_147_483_647
    assert long_text.preview.result.deleted_changes == 14
  end

  test "Phase261 Acme #4521 transaction excerpt renders its deterministic scenario and shared renderers" do
    fixture = ThreadlinePhoenixWeb.Storybook.Fixtures.seeded_acme_4521_close_transaction()

    assert fixture == %{
             ticket: "Acme ticket #4521",
             audit_action: "ticket_replied_and_closed",
             actor: "closer@acme.example.com",
             correlation: "walk-acme-4521-close",
             transaction_id: "ba526824-0f20-40c6-a1e0-996bd9ede650",
             changes: [
               %{
                 table: "ticket_replies",
                 operation: :insert,
                 table_pk: %{"id" => "be1762ea-4371-406c-af82-cbbe4dd27126"},
                 fields: [
                   %{
                     name: "body",
                     before_value: "(absent)",
                     after_value: "Thanks — we're closing this out."
                   },
                   %{
                     name: "internal_note_body",
                     before_value: "(absent)",
                     after_value: "[REDACTED]"
                   }
                 ]
               },
               %{
                 table: "tickets",
                 operation: :update,
                 fields: [%{name: "status", before_value: "open", after_value: "closed"}]
               }
             ]
           }

    assert fixture == ThreadlinePhoenixWeb.Storybook.Fixtures.seeded_acme_4521_close_transaction()
    assert length(fixture.changes) == 2
    assert Enum.map(fixture.changes, & &1.operation) == [:insert, :update]
    assert Enum.flat_map(fixture.changes, & &1.fields) |> length() == 3

    html = render_acme_4521_story(nil)
    assert html =~ ~s|data-tl-theme="storybook"|
    # The mounted page's own title; it has no room for a ticket name.
    assert html =~ ~r/<h1\b[^>]*>\s*Transaction\s*<\/h1>/
    assert html =~ ~s|data-tl-copy="#{fixture.transaction_id}"|
    assert html =~ fixture.audit_action
    assert html =~ fixture.actor
    assert html =~ fixture.correlation
    assert html =~ "Inserted into"
    assert html =~ ~s|Updated <span class="tl-change__table">tickets</span>|
    assert html =~ "tl-value--redacted"

    for value <- [
          "ticket_replies",
          "tickets",
          "body",
          "internal_note_body",
          "status",
          "[REDACTED]",
          "open",
          "closed"
        ] do
      assert html =~ value
    end

    [reply | _] = hd(fixture.changes).fields
    assert html =~ Phoenix.HTML.safe_to_string(Phoenix.HTML.html_escape(reply.after_value))
    assert length(Regex.scan(~r/>Before</, html)) == 1
    assert length(Regex.scan(~r/>After</, html)) == 1

    redacted_token =
      Regex.run(~r/<span class="tl-value tl-value--redacted"([^>]*)>\[REDACTED\]<\/span>/, html)

    assert redacted_token
    refute Enum.at(redacted_token, 1) =~ "title="

    ids = Regex.scan(~r/<[^>]+\bid="([^"]+)"/, html, capture: :all_but_first) |> List.flatten()
    assert length(ids) == length(Enum.uniq(ids))
    refute Regex.match?(~r/<form\b/i, html)
    assert html =~ ~s|data-tl-copy="#{fixture.correlation}"|

    story_source = story_file!("screens/transactions/reply_and_close.story.exs")
    assert story_source =~ "InvestigationPreview.transaction"

    refute story_source =~ "Demo.Seed"
    refute story_source =~ "Repo."
    refute story_source =~ "synthetic-secret-canary"
    refute story_source =~ "Internal:"
  end

  test "Phase261 operation scenes and Acme excerpt link the canonical catalog and route inventory" do
    inventory = Jason.decode!(File.read!("e2e/support/operator-journey-inventory.json"))
    catalog = Enum.find(inventory["resourceDispositions"], &(&1["id"] == "resource.storybook"))

    operation_suites = [
      {"export", "exports", "route.exports", "job.operator-export-status", "operations_exports"},
      {"retention", "retention", "route.retention", "job.operator-retention-operations",
       "operations_retention"}
    ]

    for {catalog_key, screen_folder, route_id, job_id, fixture_function} <- operation_suites do
      surface = Enum.find(inventory["surfaces"], &(&1["routeId"] == route_id))
      assert surface, "#{route_id} must keep its mounted route and proof owners"

      # Exports has no "zero" scene, and no "loading" one: the jobs are read before
      # the page is drawn, so the mounted page never shows its loading text.
      scene_names =
        ThreadlinePhoenixWeb.Storybook.Fixtures.operation_cases()
        |> Enum.map(&Atom.to_string/1)
        |> Enum.reject(&(screen_folder == "exports" and &1 in ["zero", "loading"]))

      assert length(scene_names) == if(screen_folder == "exports", do: 7, else: 9)

      for scene <- scene_names do
        scene_key = String.replace(scene, "_", "-")

        level =
          if screen_folder == "exports" and scene != "ordinary", do: "sections", else: "screens"

        story_path = operation_scene_story_path(screen_folder, scene, level)

        expected_locator =
          if catalog_key == "export" and scene == "error",
            do: "Components.history_error",
            else: "Fixtures.#{fixture_function}(:#{scene})"

        source = story_file!(story_path)
        catalog_id = "catalog-#{catalog_key}-screen-#{scene_key}"
        surface_id = "source-#{screen_folder}-screen-#{scene_key}"

        catalog_reference = Enum.find(catalog["sourceRefs"], &(&1["id"] == catalog_id))
        assert catalog_reference, "#{route_id} #{scene} must be linked from resource.storybook"
        assert catalog_reference["path"] == "examples/threadline_phoenix/storybook/#{story_path}"
        assert catalog_reference["locator"] == expected_locator
        assert source =~ catalog_reference["locator"]

        surface_reference = Enum.find(surface["sourceRefs"], &(&1["id"] == surface_id))
        assert surface_reference, "#{route_id} #{scene} must map to its exact story source"
        assert surface_reference["path"] == catalog_reference["path"]
        assert surface_reference["locator"] == catalog_reference["locator"]
        assert source =~ route_id
        assert source =~ job_id
        # Each fixture screen documents the shared route scenarios. Route-specific
        # owners (for example, the Export denial fallback) remain linked in the
        # inventory and their owning story/test contracts, not in every scene doc.
        for proof <- Enum.filter(surface["proofRefs"], &(&1["kind"] == "scenario-owner")) do
          assert source =~ proof["id"]
        end
      end

      screen_story_paths =
        catalog["sourceRefs"]
        |> Enum.filter(fn reference ->
          Enum.any?(~w(screens sections), fn level ->
            String.starts_with?(
              reference["path"],
              "examples/threadline_phoenix/storybook/#{level}/#{screen_folder}/"
            )
          end) and String.ends_with?(reference["path"], ".story.exs")
        end)
        |> Enum.map(& &1["path"])
        |> Enum.uniq()

      expected_story_paths =
        Enum.map(scene_names, fn scene ->
          level =
            if screen_folder == "exports" and scene != "ordinary", do: "sections", else: "screens"

          scene =
            if screen_folder == "exports" and scene == "ordinary",
              do: "ready_to_download",
              else: scene

          if screen_folder == "retention" and scene in ["zero", "loading"] do
            "examples/threadline_phoenix/storybook/screens/retention/start_cleanup/#{scene}.story.exs"
          else
            "examples/threadline_phoenix/storybook/#{level}/#{screen_folder}/#{scene}.story.exs"
          end
        end)

      expected_story_paths =
        if screen_folder == "exports",
          do: [
            "examples/threadline_phoenix/storybook/sections/exports/scoped_unavailable.story.exs"
            | Enum.reject(expected_story_paths, &String.ends_with?(&1, "/partial.story.exs"))
          ],
          else: expected_story_paths

      # Every operation scene must be linked from the catalog; extra vignette
      # stories in the same screen folder are expected and allowed.
      assert Enum.sort(expected_story_paths -- screen_story_paths) == []
    end

    refute Enum.any?(
             catalog["sourceRefs"],
             &(&1["id"] in [
                 "catalog-operation-exports",
                 "catalog-operation-retention",
                 "operations-exports",
                 "operations-retention"
               ])
           )

    story_path = "screens/transactions/reply_and_close.story.exs"
    story_source = story_file!(story_path)

    resource_reference =
      Enum.find(
        catalog["sourceRefs"],
        &(&1["id"] == "catalog-transaction-screen-acme-4521-excerpt")
      )

    assert resource_reference,
           "the Transaction story must be linked from the existing Storybook resource"

    assert resource_reference["path"] == "examples/threadline_phoenix/storybook/#{story_path}"
    assert story_source =~ resource_reference["locator"]

    surface = Enum.find(inventory["surfaces"], &(&1["routeId"] == "route.transaction"))

    route_reference =
      Enum.find(surface["sourceRefs"], &(&1["id"] == "source-transaction-story-acme-4521"))

    assert route_reference, "route.transaction must point to the same selected static story"
    assert route_reference["path"] == resource_reference["path"]
    assert route_reference["locator"] == resource_reference["locator"]
    assert surface["jobId"] == "job.acme-4521-investigation"
    assert surface["journeyOrder"] == 2
    assert Enum.any?(surface["sourceRefs"], &(&1["path"] == resource_reference["path"]))

    scenario =
      Enum.find(inventory["scenarios"], &(&1["id"] == "scenario.acme-4521-investigation"))

    assert scenario["jobId"] == surface["jobId"]
    assert scenario["selection"]["routeIds"] |> Enum.at(2) == surface["routeId"]

    scenario_story_reference =
      Enum.find(scenario["sourceRefs"], &(&1["id"] == "scenario-4521-story-excerpt"))

    assert scenario_story_reference["path"] == resource_reference["path"]
    assert scenario_story_reference["locator"] == resource_reference["locator"]

    proof_refs = MapSet.new(surface["proofRefs"], & &1["id"])

    for proof <- surface["uiCoverage"]["populated"]["proofRefIds"],
        do: assert(MapSet.member?(proof_refs, proof))
  end

  test "Coverage keeps the tracked-ready verdict in its shared section" do
    story_path = "sections/coverage_verdict.story.exs"
    story_source = story_file!(story_path)
    refute File.exists?(Path.join(@storybook_root, "screens/coverage/tracked_ready.story.exs"))

    page_source = File.read!("../../lib/threadline/operator_surface/live/coverage_live/page.ex")
    assert story_source =~ "def function, do: &Components.coverage_verdict/1"
    assert page_source =~ "Components.coverage_verdict"
    refute story_source =~ "operator_screen"

    story = ThreadlinePhoenixWeb.Storybook.Sections.CoverageVerdictStory
    assert story.source_doc().body =~ "job.operator-coverage-readiness"
    assert story.source_doc().body =~ "fixture.coverage-readiness-ordinary"
    tracked = Enum.find(story.variations(), &(&1.id == :tracked_ready))
    html = Phoenix.LiveViewTest.render_component(story.function(), tracked.attributes)

    verdict_regex =
      ~r/<section\b(?=[^>]*class="[^"]*tl-coverage-verdict)(?=[^>]*aria-label="Selected schema readiness")[^>]*>.*?<\/section>/s

    assert length(Regex.scan(verdict_regex, html)) == 1
    [verdict] = Regex.run(verdict_regex, html)
    assert verdict =~ "tl-coverage-verdict--tracked-ready"
    assert verdict =~ "Coverage for public"

    assert verdict =~ ~r/tl-coverage-verdict__status[^>]*>\s*Ready\s*</

    for {label, count} <- [
          {"Covered", 3},
          {"Needs a fix", 0},
          {"Not covered", 0},
          {"Expected gaps", 1}
        ] do
      assert verdict =~ ~r/<dt>#{label}<\/dt>\s*<dd>#{count}<\/dd>/
    end

    refute Regex.match?(
             ~r/<(?:form|button|a|input|select|textarea)\b|\sphx-(?:submit|click|change|blur|focus|hook)=/i,
             verdict
           )

    static_verdict_is_valid? = fn content ->
      String.contains?(
        content,
        "Coverage for public"
      ) and
        String.contains?(content, "<dt>Covered</dt>") and
        String.contains?(content, "<dd>3</dd>") and
        String.contains?(content, "<dt>Needs a fix</dt>") and
        String.contains?(content, "<dt>Not covered</dt>") and
        String.contains?(content, "<dd>0</dd>") and
        String.contains?(content, "<dt>Expected gaps</dt>") and
        String.contains?(content, "<dd>1</dd>") and
        not Regex.match?(
          ~r/<(?:form|button|a|input|select|textarea)\b|\sphx-(?:submit|click|change|blur|focus|hook)=/i,
          content
        ) and
        not Regex.match?(
          ~r/<[^>]*\bhidden(?:\s|=|>)/i,
          content
        ) and
        not Regex.match?(
          ~r/style="[^"]*(?:display\s*:\s*none|visibility\s*:\s*hidden|opacity\s*:\s*0)/i,
          content
        )
    end

    assert static_verdict_is_valid?.(verdict)

    wired_control =
      String.replace(verdict, "<section", ~s(<section phx-click="refresh"), global: false)

    refute static_verdict_is_valid?.(wired_control)

    hidden_verdict =
      String.replace(verdict, "<section", ~s(<section style="display:none"), global: false)

    refute static_verdict_is_valid?.(hidden_verdict)
    wrong_count = String.replace(verdict, "<dd>3</dd>", "<dd>2</dd>", global: false)
    refute static_verdict_is_valid?.(wrong_count)

    fixture = ThreadlinePhoenixWeb.Storybook.Fixtures.operations_coverage_readiness()
    assert fixture == ThreadlinePhoenixWeb.Storybook.Fixtures.operations_coverage_readiness()
    assert fixture.fixture_id == "fixture.coverage-readiness-ordinary"
    assert fixture.represented_state == "tracked-ready"
    assert fixture.schema == "public"
    assert fixture.snapshot.error == nil
    assert fixture.snapshot.last_checked_at == ~U[2026-05-26 14:30:00Z]

    assert fixture.snapshot.covered_count ==
             length(Keyword.fetch!(fixture.snapshot.tables, :covered))

    assert fixture.snapshot.uncovered_count ==
             length(Keyword.fetch!(fixture.snapshot.tables, :uncovered))

    assert fixture.snapshot.expected_uncovered_count ==
             length(Keyword.fetch!(fixture.snapshot.tables, :expected_uncovered))

    assert {fixture.snapshot.covered_count, fixture.snapshot.uncovered_count,
            fixture.snapshot.expected_uncovered_count} == {3, 0, 1}

    inventory = Jason.decode!(File.read!("e2e/support/operator-journey-inventory.json"))
    catalog = Enum.find(inventory["resourceDispositions"], &(&1["id"] == "resource.storybook"))
    route = Enum.find(inventory["surfaces"], &(&1["routeId"] == "route.coverage"))

    catalog_reference =
      Enum.find(catalog["sourceRefs"], &(&1["id"] == "operations-coverage-readiness"))

    assert catalog_reference["path"] == "examples/threadline_phoenix/storybook/#{story_path}"
    assert catalog_reference["locator"] == "Components.coverage_verdict"
    assert route["jobId"] == "job.operator-coverage-readiness"

    route_story_reference =
      Enum.find(route["sourceRefs"], &(&1["id"] == "source-coverage-story-ordinary"))

    assert route_story_reference["path"] == "examples/threadline_phoenix/storybook/#{story_path}"
    assert route_story_reference["locator"] == catalog_reference["locator"]

    for id <- [
          "source-coverage-story-ordinary",
          "source-coverage-fixture-ordinary",
          "source-coverage-verdict"
        ] do
      assert Enum.any?(route["sourceRefs"], &(&1["id"] == id))
    end

    assert Enum.any?(route["proofRefs"], &(&1["id"] == "proof-coverage-story-static"))

    assert route["uiCoverage"]["populated"]["sourceRefIds"]
           |> Enum.member?("source-coverage-story-ordinary")

    assert route["uiCoverage"]["populated"]["proofRefIds"]
           |> Enum.member?("proof-coverage-story-static")
  end

  test "Coverage readiness shows the needs-a-fix and empty states" do
    story = ThreadlinePhoenixWeb.Storybook.Sections.CoverageVerdictStory

    [needs_fix, empty] =
      for id <- [:needs_fix, :empty] do
        variation = Enum.find(story.variations(), &(&1.id == id))
        Phoenix.LiveViewTest.render_component(story.function(), variation.attributes)
      end

    assert needs_fix =~ "tl-coverage-verdict--not-ready"
    assert needs_fix =~ ~r/tl-coverage-verdict__status[^>]*>\s*Not ready\s*</
    assert needs_fix =~ ~r/<dt>Needs a fix<\/dt>\s*<dd>1<\/dd>/

    assert needs_fix =~ "Apply each fix outside Threadline, then select Check again."

    assert empty =~ "No tables found"
    assert empty =~ "Schema support_archive has no tables to check. Choose another schema."
    refute empty =~ "tl-coverage-verdict__status"
  end

  test "Coverage by table previews the production table without a repeated verdict" do
    story = ThreadlinePhoenixWeb.Storybook.Sections.CoverageTableStory
    html = render_story(story)

    text = plain_text(html)

    assert html =~ ~s|data-testid="coverage-table"|
    assert html =~ ~r/<tr class="tl-table__row--needs-fix">.*?ticket_attachments.*?Needs a fix/s
    assert html =~ ~r/<tr class="tl-table__row--uncovered">.*?ticket_replies.*?Not covered/s
    assert text =~ "Capture is switched off, so changes aren't recorded."
    assert text =~ "No capture, so changes aren't recorded."
    assert text =~ "Add capture"
    assert text =~ "Expected gap"
    assert text =~ "Does not block Ready"
    assert html =~ "tl-table__row--warning"
    assert text =~ "Optional fix"
    assert text =~ "Add capture to public.ticket_events to cover this partition"
    assert text =~ "Fix partition public.ticket_events_2026_12."
    assert text =~ "Changes are listed under each partition."
    refute html =~ ~s|aria-label="Selected schema readiness"|
    refute html =~ ~s|data-threadline-screen-preview="true"|
  end

  # slug, sidebar label, header result, and what the screen's body says
  @coverage_screens [
    {"all_recorded", "Every table recorded", "public: Ready",
     ["View activity", "Covered", "Changes are listed under each partition."]},
    {"with_warning", "Ready with a warning", "public: Ready",
     [
       "1 table has a warning. It does not block Ready.",
       "An older release installed this trigger, so Threadline can't detect a key change.",
       "Optional fix",
       "mix threadline.gen.triggers --tables public.organizations"
     ]},
    {"not_recorded", "A table isn't recorded", "public: Not ready (1 table)",
     [
       "No capture, so changes aren't recorded.",
       "Add capture",
       "mix threadline.gen.triggers --tables public.ticket_attachments",
       "which applies in every schema"
     ]},
    {"no_primary_key", "Table without a primary key", "public: Not ready (1 table)",
     [
       "No capture, and no primary key to identify rows.",
       "First add a primary key",
       "mix threadline.gen.triggers --tables public.ticket_tags"
     ]},
    {"partitioned_not_recorded", "Partitioned table not recorded", "public: Not ready (2 tables)",
     [
       "Partitions below have their own capture",
       "1. Command",
       "2. Migration code",
       "DROP TRIGGER IF EXISTS",
       "Rolling it back does not restore removed triggers.",
       "Add capture to public.ticket_events to cover this partition"
     ]},
    {"partition_needs_fix", "A partition needs a fix", "public: Not ready (2 tables)",
     [
       "Fix partition public.ticket_events_2026_12.",
       "Capture is switched off, so changes aren't recorded.",
       ~s|ALTER TABLE "public"."ticket_events_2026_12" ENABLE TRIGGER|
     ]},
    {"capture_off", "Capture switched off", "public: Not ready (1 table)",
     [
       "Changes made while it was off are not in history.",
       ~s|ALTER TABLE "public"."ticket_replies" ENABLE TRIGGER|
     ]},
    {"recorded_twice", "Recorded twice", "public: Not ready (1 table)",
     [
       "2 capture triggers record every change more than once.",
       "Migration code",
       "Add this to a migration so every environment gets it",
       ~s|DROP TRIGGER IF EXISTS "tickets_audit_capture" ON "public"."tickets";|
     ]},
    {"key_changed", "Primary key changed", "public: Not ready (1 table)",
     [
       "Capture records id as the key, but the table's key is agent_id, organization_id.",
       "mix threadline.gen.triggers --tables public.org_memberships"
     ]},
    {"shared_capture", "Two tables share capture", "public: Not ready (2 tables)",
     [
       "Shares a capture function with public.tickets_archive",
       "Shares a capture function with public.tickets,",
       "public.tickets_archive",
       "Add --except-columns to the command if you used it before"
     ]},
    {"fix_by_hand", "Triggers to fix by hand", "public: Not ready (3 tables)",
     [
       "Fix this by hand: tickets_audit_capture uses another function",
       "Fix this by hand: threadline_audit_organizations differs from the trigger",
       "Fix this by hand: threadline_audit_agents differs from the trigger",
       "Capture misses changes: it doesn't run on update or delete.",
       "2 capture triggers record every change more than once."
     ]},
    {"long_names", "Long names, and a name without a command", "public: Not ready (3 tables)",
     [
       "customer_satisfaction_survey_response_attachment_archive_2019",
       "outbound_carrier_return_label_delivery_attempt_history",
       "No command is shown because this name isn't safe to paste into a shell."
     ]},
    {"couldnt_check", "Couldn't check", "public: Couldn't check",
     ["There is no result for this schema. Select Check again to try again."]},
    {"earlier_results", "Earlier results shown", "public: Couldn't check",
     ["Showing results from", "ticket_attachments"]},
    {"no_tables", "No tables found", "support_archive: No tables found",
     ["Schema support_archive has no tables to check. Choose another schema."]},
    {"schema_not_found", "Schema not found", "Coverage not inspected",
     ["Schema support_2019 was not found.", "Use public schema"]},
    {"not_enabled", "Coverage isn't turned on", nil, ["Coverage isn’t turned on"]}
  ]

  test "a Coverage row to fix by hand offers nothing to copy" do
    html = without_styles(render_story(coverage_story("fix_by_hand")))
    [main] = Regex.run(~r/<main\b[^>]*>.*<\/main>/s, html)

    refute main =~ "data-tl-copy"
    refute main =~ "DROP TRIGGER"
    refute main =~ "ENABLE TRIGGER"
    refute main =~ "mix threadline."
  end

  test "Coverage screens list the seventeen situations and nothing else" do
    index = ThreadlinePhoenixWeb.Storybook.Screens.CoverageIndex
    Code.ensure_loaded!(index)

    assert index.folder_name() == "Coverage"
    assert length(@coverage_screens) == 17

    for {{slug, label, _result, _body}, position} <- Enum.with_index(@coverage_screens) do
      assert index.entry(slug) == [name: label, index: position]
    end

    assert Path.wildcard(Path.join(@storybook_root, "screens/coverage/*.story.exs"))
           |> Enum.map(&Path.basename(&1, ".story.exs"))
           |> Enum.sort() ==
             @coverage_screens |> Enum.map(&elem(&1, 0)) |> Enum.sort()
  end

  test "each Coverage screen shows its situation on the whole page, with inert controls" do
    for {slug, _label, result, body} <- @coverage_screens do
      html = without_styles(render_story(coverage_story(slug)))
      [main] = Regex.run(~r/<main\b[^>]*>.*<\/main>/s, html)
      text = plain_text(main)

      assert html =~ ~s|data-threadline-screen-preview="true"|, slug
      assert text =~ "Audit coverage" or slug == "not_enabled", slug

      for expected <- body, do: assert(text =~ expected, "#{slug}: #{expected}")

      chip = Regex.run(~r/<a\b[^>]*data-testid="coverage-status"[^>]*>(.*?)<\/a>/s, html)

      if result do
        assert [_, words] = chip
        assert plain_text(words) == result, slug
      else
        refute chip, slug
      end

      refute main =~ ~r/\sphx-(?:click|submit)=/, slug

      for tag <- Regex.scan(~r/<(?:a|form)\b[^>]*>/, main) |> List.flatten() do
        assert tag =~ ~r/\sinert(?:=|\s|>)/, "#{slug}: #{tag}"
      end

      outside_inert_forms =
        String.replace(main, ~r/<form\b[^>]*\sinert[^>]*>.*?<\/form>/s, "")

      for tag <- Regex.scan(~r/<button\b[^>]*>/, outside_inert_forms) |> List.flatten() do
        assert tag =~ ~r/\sinert(?:=|\s|>)/, "#{slug}: #{tag}"
      end

      refute text =~ ~r/static|preview|storybook/i, slug
    end
  end

  test "the Coverage walkthrough goes from the verdict through the fix to Check again" do
    story = ThreadlinePhoenixWeb.Storybook.UserFlows.CoverageFixStory
    Code.ensure_loaded!(story)
    html = without_styles(render_story(story))

    [find, apply_fix, check] =
      for step <- ~w(find apply check) do
        [section] =
          Regex.run(
            ~r/<section id="coverage-fix-step-#{step}".*?(?=<section id="coverage-fix-step-|\z)/s,
            html
          )

        section
      end

    titles =
      ~r/psb-user-flow__step-title"><a[^>]*>(.*?)<\/a>/s
      |> Regex.scan(html, capture: :all_but_first)
      |> Enum.map(fn [title] -> plain_text(title) end)

    assert titles == [
             "Find the table that isn't recorded",
             "Turn capture back on",
             "Check again"
           ]

    rows = fn step ->
      ~r/<td data-label="TABLE"><code>([^<]+)<\/code>/
      |> Regex.scan(step, capture: :all_but_first)
      |> List.flatten()
      |> Enum.sort()
    end

    assert rows.(find) == rows.(apply_fix)
    assert rows.(find) == rows.(check)

    counts = fn step ->
      ~r/<dt>[^<]+<\/dt>\s*<dd>(\d+)<\/dd>/
      |> Regex.scan(step, capture: :all_but_first)
      |> Enum.map(fn [count] -> String.to_integer(count) end)
    end

    # Covered, Needs a fix, Not covered, Expected gaps.
    assert counts.(find) == [5, 1, 0, 1]
    assert counts.(check) == [6, 0, 0, 1]
    assert length(rows.(check)) == Enum.sum(counts.(find))

    assert plain_text(apply_fix) =~ ~s|ALTER TABLE "public"."ticket_replies" ENABLE TRIGGER|
    refute check =~ "tl-table__row--needs-fix"

    schema_ids =
      ~r/\sid="([^"]+-schema)"/ |> Regex.scan(html, capture: :all_but_first) |> List.flatten()

    assert schema_ids == ["coverage-fix-find-schema", "coverage-fix-check-schema"]

    # Each copy control's description has its own id, though two steps show one row.
    code_ids = ~r/\sid="([^"]+-fix-\d+)"/ |> Regex.scan(html, capture: :all_but_first)
    assert code_ids != []
    assert code_ids == Enum.uniq(code_ids)

    description = story.doc() |> String.replace(~r/\s+/, " ")
    assert description =~ "expected_tables"
    assert description =~ "whichever --schema the run uses"
  end

  defp coverage_story(slug) do
    module =
      Module.concat([
        ThreadlinePhoenixWeb.Storybook.Screens.Coverage,
        Macro.camelize(slug) <> "Story"
      ])

    Code.ensure_loaded!(module)
    module
  end

  test "Timeline screen preview renders the canonical Acme investigation" do
    story_path = "screens/timeline/several_changes_one_transaction.story.exs"
    story_source = story_file!(story_path)
    story = ThreadlinePhoenixWeb.Storybook.Screens.Timeline.SeveralChangesOneTransactionStory
    html = render_story(story)
    doc = source_doc(story)
    inventory = Jason.decode!(File.read!(@storybook_inventory_path))
    route = Enum.find(inventory["surfaces"], &(&1["routeId"] == "route.timeline"))

    source_reference =
      Enum.find(
        route["sourceRefs"],
        &(&1["id"] == "source-timeline-story-several-changes-one-transaction")
      )

    assert source_reference["path"] == "examples/threadline_phoenix/storybook/#{story_path}"

    assert source_reference["locator"] ==
             "defmodule ThreadlinePhoenixWeb.Storybook.Screens.Timeline.SeveralChangesOneTransactionStory"

    assert story_source =~ "InvestigationPreview.timeline"
    assert doc =~ "Static screen"
    assert doc =~ "seeded_acme_4521_close_transaction"
    refute doc =~ "req_4521_reply_and_close"
    assert doc =~ "does not run a query"
    assert html =~ "Look up a record"
    assert html =~ ~s|id="timeline-one-transaction-lookup"|
    assert html =~ "ticket_replies"
    assert html =~ "closer@acme.example.com"

    [record_lookup_details] =
      Regex.scan(~r/<details\b[^>]*class="[^"]*tl-timeline-record-lookup[^"]*"[^>]*>/, html)
      |> List.flatten()

    refute Regex.match?(~r/\bopen(?:\s|=|>)/, record_lookup_details)
    refute Regex.match?(~r/<[^>]+\sdata-phx-main(?:\s|=|>)/, html)
  end

  test "Timeline results leave field validation to the filter pattern" do
    results = render_story(ThreadlinePhoenixWeb.Storybook.Sections.TimelineResultsStory)
    filters = render_story(ThreadlinePhoenixWeb.Storybook.Patterns.TimelineFiltersStory)

    refute results =~ "Actor ID required"
    assert filters =~ ~s(id="filters-need-correction")
    assert filters =~ "Actor ID required"
  end

  test "Timeline record lookup section renders editable normal and validation examples together" do
    source = story_file!("sections/timeline_record_lookup.story.exs")
    html = render_story(ThreadlinePhoenixWeb.Storybook.Sections.TimelineRecordLookupStory)

    assert source =~ "<RecordLookup.lookup"
    assert source =~ "editable_preview"
    assert html =~ ~s(id="record-lookup-story-lookup")
    assert html =~ ~s(id="record-lookup-story-validation")
    assert html =~ "Choose a table to open record history."
    assert html =~ "be1762ea-4371-406c-af82-cbbe4dd27126"
    assert html =~ "ticket_replies"
    refute html =~ "open-row-history"
    refute html =~ ~r/<[^>]+\sinert(?:\s|=|>)/
  end

  test "Timeline results shows a full support shift and distinct recovery states" do
    story = ThreadlinePhoenixWeb.Storybook.Sections.TimelineResultsStory
    html = render_story(story)
    rows = ThreadlinePhoenixWeb.Storybook.Fixtures.support_shift_timeline_changes()
    assert length(rows) == 50
    assert rows == Enum.sort_by(rows, fn {_id, row} -> row.captured_at end, {:desc, DateTime})
    assert length(Enum.uniq_by(rows, &elem(&1, 0))) == 50
    assert MapSet.new(rows, fn {_id, row} -> row.op end) == MapSet.new(~w(insert update delete))

    assert length(Regex.scan(~r/data-testid="timeline-row"/, html)) == 53
    assert length(Regex.scan(~r/class="tl-timeline-row__transaction"/, html)) == 53
    assert html =~ "Showing 50 of 50 matching changes"
    assert html =~ "maya.chen@acme.example.com"
    assert html =~ "ticket-sla-clock"
    assert html =~ "customer_support_ticket_reply_translations"
    assert html =~ "enterprise-support-translation-sync@integrations.acme.example.com"
    refute html =~ "acme-enterprise-support-translation-sync-2026-05-26-apac-import-260491"
    refute html =~ "Show IDs and links"
    assert html =~ "No changes match these filters"
    assert html =~ "Couldn’t load changes"
    assert_inert_button(html, "Retry search")
  end

  test "Clipboard feedback shows a pinned toast and a real copy control" do
    html = render_story(ThreadlinePhoenixWeb.Storybook.Groups.ClipboardFeedbackStory)
    assert html =~ ~s|id="pinned"|
    assert html =~ ~s|class="tl-toast tl-toast--success tl-copy-toast"|
    assert html =~ ~r/>\s*Copied to clipboard\s*</
    assert html =~ ~s|id="copy-a-reference"|
    assert html =~ ~s|data-tl-copy="return-label-4521-東京-warehouse-04"|
    assert html =~ ~s|data-tl-copy-toast-template="success"|
  end

  test "Audit changes section uses production rows for ordinary, composite key, and recovery states" do
    html = render_story(ThreadlinePhoenixWeb.Storybook.Sections.AuditChangesStory)
    assert length(Regex.scan(~r/data-testid="transaction-change-row"/, html)) == 8
    assert length(Regex.scan(~r/class="tl-meta tl-change__record"/, html)) == 4

    assert html =~
             ~r/id="acme-4816-status-captured"[^>]*>.*?<\/time>.*?id="acme-4816-status-record"[^>]*>.*?class="tl-change__fields tl-diff"/s

    refute html =~ "Change details"

    assert html =~ "2 audit changes"
    assert html =~ "Copy record ID"
    assert html =~ "Copy record key"
    assert html =~ ~s|data-tl-copy="4816"|
    assert html =~ ~s|data-tl-copy="4817"|
    assert html =~ ~r/>\s*2026-05-26T14:31:08\.042Z\s*<\/time>/
    assert html =~ ~r/>\s*2026-05-26T14:31:08\.254Z\s*<\/time>/
    assert html =~ ~r/>\s*2026-05-26T14:31:08\.680Z\s*<\/time>/
    assert html =~ "customer_support_ticket_reply_translations"
    assert html =~ "返送用ラベル"
    assert html =~ "Deletion recorded"
    assert html =~ "No captured field changed"
    refute html =~ "No row-level changes captured"
    assert html =~ "Transaction details unavailable"

    assert html =~
             ~s|href="/dev/storybook/user_flows/acme_4521_investigation#investigation-step-history"|
  end

  test "Phase269 shared investigation components cover navigation, filter, and drawer states" do
    breadcrumbs = ThreadlinePhoenixWeb.Storybook.Components.Page.BreadcrumbsStory.variations()
    [transaction, long_location, single_page] = breadcrumbs

    transaction_html =
      Phoenix.LiveViewTest.render_component(
        &Threadline.OperatorSurface.UI.Page.breadcrumbs/1,
        transaction.attributes
      )

    assert transaction_html =~ ~s|href="/audit/timeline?correlation_id=walk-acme-4521-close"|
    assert transaction_html =~ ~s|tl-transaction__breadcrumbs-current">Transaction</span>|
    refute transaction_html =~ ~s|aria-current="page"|
    assert length(Regex.scan(~r/<a\b/, transaction_html)) == 1

    long_html =
      Phoenix.LiveViewTest.render_component(
        &Threadline.OperatorSurface.UI.Page.breadcrumbs/1,
        long_location.attributes
      )

    assert long_html =~ "customer_support_ticket_replies_archive"
    assert length(Regex.scan(~r/<a\b/, long_html)) == 2
    assert single_page.id == :single_page

    filters = ThreadlinePhoenixWeb.Storybook.Components.Page.ActiveFiltersStory.variations()
    [combined, default_window, invalid_actor, long_request_id] = filters

    combined_html =
      Phoenix.LiveViewTest.render_component(
        &Threadline.OperatorSurface.Live.TimelineLive.Filters.active_filter_summary/1,
        combined.attributes
      )

    assert combined_html =~ "Time window"
    assert combined_html =~ "Remove request or job ID filter"
    assert combined_html =~ "Remove actor filter"
    assert combined_html =~ "ticket_replies"
    assert combined_html =~ "req_4521_reply_and_close"
    assert length(Regex.scan(~r/class="tl-filter-chip__remove"/, combined_html)) == 4

    default_html =
      Phoenix.LiveViewTest.render_component(
        &Threadline.OperatorSurface.Live.TimelineLive.Filters.active_filter_summary/1,
        default_window.attributes
      )

    assert default_html =~ "Time window"
    assert default_html =~ ~r/>\s*24h\s*</
    assert default_html =~ ~s|aria-label="Use the last 24 hours"|
    assert length(Regex.scan(~r/class="tl-filter-chip__remove"/, default_html)) == 1

    invalid_actor_html =
      Phoenix.LiveViewTest.render_component(
        &Threadline.OperatorSurface.Live.TimelineLive.Filters.active_filter_summary/1,
        invalid_actor.attributes
      )

    assert invalid_actor_html =~ "Requested filters"
    assert invalid_actor_html =~ "Not applied"
    assert invalid_actor_html =~ "Actor type"
    assert long_request_id.attributes.filters_raw["correlation_id"] =~ "req_4521"

    drawer_story = ThreadlinePhoenixWeb.Storybook.Components.Overlays.RowHistoryDrawerStory
    drawer_variations = drawer_story.variations()

    for variation <- drawer_variations do
      html =
        Phoenix.LiveViewTest.render_component(
          &Threadline.OperatorSurface.Live.RowHistoryView.drawer/1,
          variation.attributes
        )

      assert html =~ ~s|data-testid="row-history-drawer"|
    end

    [ordinary, empty_timeline, unavailable, invalid_time, deleted, long_values] =
      drawer_variations

    ordinary_html =
      Phoenix.LiveViewTest.render_component(
        &Threadline.OperatorSurface.Live.RowHistoryView.drawer/1,
        ordinary.attributes
      )

    assert ordinary_html =~ "new return label"
    assert ordinary_html =~ "Row timeline"
    assert ordinary_html =~ "[REDACTED]"
    refute ordinary_html =~ "row-history-timeline-event"
    refute ordinary_html =~ "data-tl-initial-focus"

    empty_html =
      Phoenix.LiveViewTest.render_component(
        &Threadline.OperatorSurface.Live.RowHistoryView.drawer/1,
        empty_timeline.attributes
      )

    assert empty_html =~ "No changes are recorded for this record."
    refute empty_html =~ "did not exist at the selected time"
    assert empty_html =~ "Row timeline"

    unavailable_html =
      Phoenix.LiveViewTest.render_component(
        &Threadline.OperatorSurface.Live.RowHistoryView.drawer/1,
        unavailable.attributes
      )

    assert unavailable_html =~ "tl-empty__actions"
    assert_inert_button(unavailable_html, "Retry row history")
    assert unavailable_html =~ "tl-row-history-drawer__error"
    assert unavailable_html =~ "timeline-context-loss"
    refute unavailable_html =~ "Row timeline"

    invalid_html =
      Phoenix.LiveViewTest.render_component(
        &Threadline.OperatorSurface.Live.RowHistoryView.drawer/1,
        invalid_time.attributes
      )

    assert invalid_html =~ "This snapshot time is invalid"
    assert invalid_html =~ "clear the field to view the latest snapshot"
    assert_inert_button(invalid_html, "View latest snapshot")
    refute invalid_html =~ "row-history-latest-snapshot"

    deleted_html =
      Phoenix.LiveViewTest.render_component(
        &Threadline.OperatorSurface.Live.RowHistoryView.drawer/1,
        deleted.attributes
      )

    assert deleted_html =~ "This row snapshot was deleted"
    assert deleted_html =~ "tl-row-history-drawer__snapshot-note"

    long_html =
      Phoenix.LiveViewTest.render_component(
        &Threadline.OperatorSurface.Live.RowHistoryView.drawer/1,
        long_values.attributes
      )

    assert long_html =~ "customer_support_ticket_replies_archive"
    assert long_html =~ ~s|data-tl-copy="return-label-4521-東京-warehouse-04"|
    assert long_html =~ ~s|aria-label="Copy delivery_reference"|
    refute long_html =~ ~s|aria-label="Copy internal_note_body"|
    refute long_html =~ "Show full"
    assert long_html =~ ~s|aria-label="Copy customer_support_message_body"|
    assert long_html =~ ~s|role="tooltip"|
    assert long_html =~ "requested a replacement from the carrier."
  end

  test "Phase261 Acme investigation flow shows each core step with a production screen" do
    story_path = "user_flows/acme_4521_investigation.story.exs"
    story_source = story_file!(story_path)
    browser_source = File.read!("e2e/tests/operator-storybook.spec.ts")
    story = ThreadlinePhoenixWeb.Storybook.UserFlows.Acme4521InvestigationStory
    doc = source_doc(story)

    assert doc =~ "Acme ticket #4521"
    assert doc =~ "ticket #4521"
    assert doc =~ "request or job ID"

    route_order = [
      "route.home",
      "route.timeline",
      "route.transaction",
      "route.drawer",
      "route.row"
    ]

    inventory = Jason.decode!(File.read!("e2e/support/operator-journey-inventory.json"))

    scenario =
      Enum.find(inventory["scenarios"], &(&1["id"] == "scenario.acme-4521-investigation"))

    catalog = Enum.find(inventory["resourceDispositions"], &(&1["id"] == "resource.storybook"))

    assert scenario["jobId"] == "job.acme-4521-investigation"
    assert scenario["selection"]["routeIds"] == route_order
    assert scenario["selection"]["correlation"] == "walk-acme-4521-close"

    for fixture_id <- [
          "fixture-manifest-ticket",
          "fixture-manifest-correlation",
          "fixture-seed-action"
        ] do
      assert Enum.any?(scenario["fixtureRefs"], &(&1["id"] == fixture_id))
    end

    for proof_id <- [
          "proof-4521-db",
          "proof-4521-action",
          "proof-4521-return",
          "proof-4521-correlation"
        ] do
      assert Enum.any?(scenario["proofRefs"], &(&1["id"] == proof_id))
    end

    resource_reference =
      Enum.find(catalog["sourceRefs"], &(&1["id"] == "catalog-acme-4521-investigation-flow"))

    scenario_reference =
      Enum.find(scenario["sourceRefs"], &(&1["id"] == "scenario-4521-story-flow"))

    assert resource_reference["path"] == "examples/threadline_phoenix/storybook/#{story_path}"
    assert scenario_reference["path"] == resource_reference["path"]
    assert scenario_reference["locator"] == resource_reference["locator"]
    assert story_source =~ resource_reference["locator"]

    assert browser_source =~
             ~s|[storybookRouteForSourceRef("catalog-acme-4521-investigation-flow")]: {|

    for marker <- [
          "purpose: \"Investigate Acme ticket #4521\"",
          "provenance: \"scenario.acme-4521-investigation\"",
          "limitation: \"Static screens use deterministic fixtures; they do not exercise mounted navigation, authorization, or database reads.\""
        ] do
      assert browser_source =~ marker
    end

    html = render_story(story)
    assert html =~ "walk-acme-4521-close"
    assert html =~ "closer@acme.example.com"
    assert html =~ "closing this out."
    assert html =~ "[REDACTED]"
    assert html =~ "Open transaction"

    [_, _, timeline_step, transaction_step, reply_step] =
      String.split(
        html,
        ~r/<section id="investigation-step-(?:relaydesk|timeline|transaction|history)"/
      )

    assert timeline_step =~ "Select the <strong>UPDATE</strong> on <code>tickets</code>"
    assert transaction_step =~ "Check <strong>Actor</strong>"
    assert transaction_step =~ "2 audit changes"
    assert transaction_step =~ ~s|aria-label="Copy body after value"|
    refute transaction_step =~ ~s|aria-label="Copy internal_note_body after value"|
    assert transaction_step =~ "ticket status change from <strong>open</strong>"
    assert transaction_step =~ "to <strong>closed</strong>"
    assert transaction_step =~ "Select <strong>Row history</strong>"
    assert reply_step =~ "read the <code>body</code> field"
    assert html =~ "Row history"
    # The transaction step links to the last step. The rows behind the drawer
    # there keep the same control, inert.
    assert [[step_link]] = Regex.scan(row_history_link(), transaction_step)
    refute step_link =~ ~r/\sinert(?:\s|=|>)/
    assert [[context_link]] = Regex.scan(row_history_link(), reply_step)
    assert context_link =~ ~r/\sinert(?:\s|=|>)/
    assert html =~ ~s|href="#investigation-step-transaction"|
    assert html =~ ~s|href="#investigation-step-history"|
    assert html =~ ~s|href="#investigation-step-timeline"|
    assert html =~ "Read-only support access"
    refute html =~ "Time window"
    # A static preview keeps Apply enabled-looking; only controls that are
    # genuinely disabled in that state render disabled.
    assert Regex.match?(~r/<button\b(?![^>]*\bdisabled)[^>]*>\s*Apply\s*<\/button>/s, html)
    refute html =~ "Static preview"
    assert html =~ ~s|data-threadline-static-preview="true"|

    assert html =~ ~r/<details[^>]*tl-timeline-more-filters[^>]*\bopen\b/
    refute html =~ "Apply filters"

    assert length(Regex.scan(~r/data-threadline-screen-preview=\"true\"/, html)) == 3
    ids = Regex.scan(~r/<[^>]+\bid=\"([^\"]+)\"/, html, capture: :all_but_first) |> List.flatten()
    assert length(ids) == length(Enum.uniq(ids))

    assert html =~ ~s|href="#investigation-step-relaydesk"|
    assert html =~ ~s|href="#investigation-step-timeline">Acme ticket #4521 timeline</a>|
    assert story_source =~ "RelayDesk’s demo shortcut supplies the"
    refute html =~ "Find it in the support handoff or request logs"
    refute html =~ "Dates use UTC. Without a range"
    assert story_source =~ "preview_transaction_path=\"#"
    assert story_source =~ "Select <strong>Row history</strong>"

    # The step list is generated from the step titles by the catalog, never
    # hand-written in the story.
    refute story_source =~ "psb-user-flow__steps"

    assert html =~
             ~s|class="psb-example-anchor" href="#investigation-step-timeline">Find the ticket update</a>|

    refute story_source =~ "InvestigationPreview.home"
    refute story_source =~ "investigation-step-home"
    refute Regex.match?(~r/<[^>]+\sdata-phx-main(?:\s|=|>)/, html)

    screens_index = ThreadlinePhoenixWeb.Storybook.ScreensIndex
    flows_index = ThreadlinePhoenixWeb.Storybook.UserFlowsIndex
    assert screens_index.folder_name() == "Screens"
    assert screens_index.folder_index() == 1

    assert ThreadlinePhoenixWeb.Storybook.ScreensIndex.entry("timeline") ==
             [name: "Timeline", index: 0]

    refute File.regular?(Path.join(@storybook_root, "screens/home/ordinary.story.exs"))
    refute File.regular?(Path.join(@storybook_root, "screens/home/lookup_error.story.exs"))
    refute File.regular?(Path.join(@storybook_root, "screens/home/no_tables.story.exs"))
    assert flows_index.folder_name() == "User Flows"
    assert flows_index.folder_index() == 0
    assert flows_index.folder_open?()

    assert ThreadlinePhoenixWeb.Storybook.UserFlowsIndex.entry("acme_4521_investigation") ==
             [name: "Investigate Acme ticket #4521", index: 0]
  end

  defp render_acme_4521_story(theme) do
    module = ThreadlinePhoenixWeb.Storybook.Screens.Transactions.ReplyAndCloseStory
    Code.ensure_loaded!(module)

    Phoenix.LiveViewTest.render_component(
      fn assigns -> apply(module, :render, [assigns]) end,
      %{theme: theme}
    )
  end

  test "Phase266 Redaction ordinary story renders production inspection from a deterministic fixture" do
    story_path = "screens/redaction/policy_matches.story.exs"

    assert File.regular?(Path.join(@storybook_root, story_path)),
           "expected the curated ordinary Redaction story at #{story_path}"

    story_source = story_file!(story_path)
    story = ThreadlinePhoenixWeb.Storybook.Screens.Redaction.PolicyMatchesStory
    Code.ensure_loaded!(story)

    fixture = apply(ThreadlinePhoenixWeb.Storybook.Fixtures, :redaction_inspection, [:ordinary])

    assert fixture ==
             apply(ThreadlinePhoenixWeb.Storybook.Fixtures, :redaction_inspection, [:ordinary])

    assert fixture.report.summary == %{
             drift_detected: 0,
             could_not_introspect: 0,
             config_matches_deployed: 2
           }

    assert Enum.map(fixture.report.tables, &{&1.table, &1.status}) == [
             {"delivery_attempts", :config_matches_deployed},
             {"delivery_stops", :config_matches_deployed}
           ]

    default_inspection_html =
      Phoenix.LiveViewTest.render_component(
        fn assigns ->
          apply(Threadline.OperatorSurface.Live.PolicyRedactionLive, :inspection, [assigns])
        end,
        fixture
      )

    inspection_html =
      Phoenix.LiveViewTest.render_component(
        fn assigns ->
          apply(Threadline.OperatorSurface.Live.PolicyRedactionLive, :inspection, [assigns])
        end,
        fixture
        |> Map.put(:open_policy_details, true)
        |> Map.put(:static_preview, true)
      )

    html = render_story(story)
    assert html =~ inspection_html
    assert html =~ ~s|data-threadline-screen-preview="true"|
    assert html =~ ~s|data-tl-theme="storybook"|
    open_details = assert_policy_details_open!(html)
    assert length(open_details) == 2
    refute html =~ "Apply schema"
    refute html =~ "Refresh policy inspection"
    refute html =~ ~r/<select\b[^>]*id="policy-redaction-schema"/
    assert html =~ ~s|class="tl-policy__schema-value">public<|
    refute html =~ ~s|phx-submit="select-schema"|

    assert Enum.all?(policy_detail_tags(default_inspection_html), &(!policy_detail_open?(&1)))
    assert html =~ "Config matches deployed (2)"

    assert html =~
             "This inspection compares current deployed trigger definitions only. It does not establish whether historical audit rows or downstream exports were redacted."

    assert html =~ "delivery_attempts"
    assert html =~ "delivery_stops"
    assert html =~ "recipient_email"
    assert html =~ "[REDACTED]"
    assert length(Regex.scan(~r/data-testid="policy-section"/, html)) == 1
    assert length(Regex.scan(~r/class="tl-policy__row(?:\s|--)/, html)) == 2
    assert length(Regex.scan(~r/Check coverage/, html)) == 1
    assert length(Regex.scan(~r/View activity/, html)) == 2
    refute html =~ "Storybook documentation only"

    doc = story |> source_doc() |> String.replace(~r/\s+/, " ")

    for marker <- [
          "route.redaction",
          "job.operator-redaction-inspection",
          "proof-redaction-1",
          "proof-redaction-2",
          "redaction_inspection(:ordinary)",
          "does not establish authorization",
          "does not query host data"
        ] do
      assert doc =~ marker
    end

    assert story_source =~ "PolicyRedactionLive.inspection"
    assert story_source =~ "<.operator_screen"
    assert story_source =~ "open_policy_details={true}"
    refute story_source =~ "Repo."
    refute story_source =~ "handle_event("
    refute story_source =~ "phx-click"

    inventory = Jason.decode!(File.read!(@storybook_inventory_path))
    route = Enum.find(inventory["surfaces"], &(&1["id"] == "route.redaction"))
    catalog = Enum.find(inventory["resourceDispositions"], &(&1["id"] == "resource.storybook"))
    assert route
    assert catalog

    for {id, path, locator} <- [
          {
            "source-redaction-screen-policy-matches",
            "examples/threadline_phoenix/storybook/screens/redaction/policy_matches.story.exs",
            "defmodule ThreadlinePhoenixWeb.Storybook.Screens.Redaction.PolicyMatchesStory"
          },
          {
            "source-redaction-fixture-ordinary",
            "examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/fixtures.ex",
            "def redaction_inspection(:ordinary) do"
          }
        ] do
      route_source = Enum.find(route["sourceRefs"], &(&1["id"] == id))
      catalog_source = Enum.find(catalog["sourceRefs"], &(&1["id"] == "catalog-#{id}"))
      assert route_source
      assert catalog_source
      assert route_source["path"] == path
      assert route_source["locator"] == locator
      assert catalog_source["path"] == path
      assert catalog_source["locator"] == locator
      source = File.read!(Path.expand("../../../../#{path}", __DIR__))
      assert source =~ locator
    end

    assert Enum.any?(route["proofRefs"], &(&1["id"] == "proof-redaction-1"))
    assert Enum.any?(route["proofRefs"], &(&1["id"] == "proof-redaction-2"))
    assert Enum.any?(catalog["sourceRefs"], &(&1["id"] == "storybook-coverage-section-owner"))
  end

  test "Redaction inspection groups all comparison outcomes under one section" do
    story = ThreadlinePhoenixWeb.Storybook.Sections.RedactionInspectionStory
    html = render_story(story)
    assert_storybook_root_theme!(html)

    assert html =~ "Configured policy matches deployed trigger policy"
    assert html =~ "Redaction drift detected"
    assert html =~ "Deployed policy could not be inspected"
    assert html =~ "No configured policy to compare"
    assert html =~ "Policy inspection unavailable"
    assert html =~ "Use public schema"
    refute html =~ "Config matches deployed (0)"
    refute html =~ "Could not inspect (0)"
    refute html =~ "Drift detected (0)"
    refute html =~ "Apply schema"
    refute html =~ "Refresh policy inspection"

    for scene <- ~w(ordinary drift partial no_policy unavailable invalid_schema) do
      assert html =~ ~s|id="#{scene}"|
    end

    fixture = ThreadlinePhoenixWeb.Storybook.Fixtures
    assert fixture.redaction_inspection(:ordinary).report.summary.config_matches_deployed == 2
    assert fixture.redaction_inspection(:drift).report.summary.drift_detected == 1
    assert fixture.redaction_inspection(:partial).report.summary.could_not_introspect == 1
    assert fixture.redaction_inspection(:no_policy).report.tables == []
    assert fixture.redaction_inspection(:unavailable).report == nil

    assert fixture.redaction_inspection(:invalid_schema).form_error ==
             "Choose a schema from the list."
  end

  test "Phase266 Redaction boundary rendering keeps long Unicode and markup as escaped text" do
    schema = "support_監査<record>&" <> String.duplicate("_identifier", 14)
    error = "Choose a schema from the list; <private diagnostic> & keep this text."

    html =
      Phoenix.LiveViewTest.render_component(
        fn assigns ->
          apply(Threadline.OperatorSurface.Live.PolicyRedactionLive, :inspection, [assigns])
        end,
        %{
          report: nil,
          schema: schema,
          available_schemas: ["public", schema],
          form_error: error,
          inspected_at: nil,
          base_path: "/audit",
          coverage_enabled: false,
          evidence_enabled: false
        }
      )

    assert html =~ "support_監査&lt;record&gt;&amp;"
    assert html =~ "&lt;private diagnostic&gt; &amp;"
    refute html =~ "<private diagnostic>"
    assert html =~ "id=\"policy-redaction-schema\""
  end

  test "Phase266 Redaction task guide is discoverable, read-only, and canonically owned" do
    screens_index_path = "screens/_.index.exs"
    flows_index_path = "user_flows/_.index.exs"
    guide_path = "user_flows/operator_redaction_inspection.story.exs"

    screens_index_source = story_file!(screens_index_path)
    flows_index_source = story_file!(flows_index_path)

    assert screens_index_source =~
             ~s|def entry("redaction"), do: [name: "Redaction", index: 6]|

    actor_screen_entries =
      screens_index_source
      |> String.split("\n")
      |> Enum.map(&String.trim/1)
      |> Enum.filter(&String.contains?(&1, ~s|def entry("actors")|))

    expected_actor_screen_entry = ~s|def entry("actors"), do: [name: "Actor History", index: 2]|

    assert actor_screen_entries in [
             [],
             [expected_actor_screen_entry]
           ]

    assert flows_index_source =~
             ~s|def entry("operator_redaction_inspection"), do: [name: "Check redaction is working", index: 1]|

    actor_flow_entries =
      flows_index_source
      |> String.split("\n")
      |> Enum.map(&String.trim/1)
      |> Enum.filter(&String.contains?(&1, ~s|def entry("operator_actor_inspection")|))

    expected_actor_flow_entry =
      ~s|def entry("operator_actor_inspection"), do: [name: "Investigate actor activity", index: 2]|

    assert actor_flow_entries in [
             [],
             [expected_actor_flow_entry]
           ]

    assert File.regular?(Path.join(@storybook_root, guide_path))
    guide_source = story_file!(guide_path)
    guide = ThreadlinePhoenixWeb.Storybook.UserFlows.OperatorRedactionInspectionStory
    Code.ensure_loaded!(guide)

    html = render_story(guide)
    assert html =~ "data-storybook-guide"
    refute html =~ "Refresh policy inspection"
    refute html =~ ~s|phx-click="refresh-policy-inspection"|
    assert guide_source =~ "def render(assigns)"
    assert guide_source =~ "data-storybook-guide"

    doc = guide |> source_doc() |> String.replace(~r/\s+/, " ")
    doc_lower = String.downcase(doc)

    for marker <- [
          "route.redaction",
          "job.operator-redaction-inspection",
          "proof-redaction-1",
          "proof-redaction-2",
          "authorized administrator",
          "host schema",
          "re-runs on selection",
          "refresh the page",
          "configured",
          "deployed",
          "could not inspect",
          "unavailable",
          "invalid",
          "historical audit rows",
          "downstream exports",
          "static",
          "does not"
        ] do
      assert doc_lower =~ marker, "Redaction task guide is missing #{inspect(marker)}"
    end

    for story_route <- [
          "/dev/storybook/screens/redaction/policy_matches",
          "/dev/storybook/sections/redaction_inspection#drift",
          "/dev/storybook/sections/redaction_inspection#partial",
          "/dev/storybook/sections/redaction_inspection#no_policy",
          "/dev/storybook/sections/redaction_inspection#unavailable",
          "/dev/storybook/sections/redaction_inspection#invalid_schema"
        ] do
      assert doc =~ story_route
    end

    inventory = Jason.decode!(File.read!(@storybook_inventory_path))
    route = Enum.find(inventory["surfaces"], &(&1["id"] == "route.redaction"))
    catalog = Enum.find(inventory["resourceDispositions"], &(&1["id"] == "resource.storybook"))
    assert route
    assert catalog

    for {id, story_path, locator} <- [
          {"source-redaction-screen-index", screens_index_path, ~s|entry("redaction")|},
          {"source-redaction-flow-index", flows_index_path,
           ~s|entry("operator_redaction_inspection")|},
          {
            "source-redaction-flow-guide",
            guide_path,
            "defmodule ThreadlinePhoenixWeb.Storybook.UserFlows.OperatorRedactionInspectionStory"
          }
        ] do
      path = "examples/threadline_phoenix/#{@storybook_root}/#{story_path}"
      route_ref = Enum.find(route["sourceRefs"], &(&1["id"] == id))
      catalog_ref = Enum.find(catalog["sourceRefs"], &(&1["id"] == "catalog-#{id}"))
      assert route_ref
      assert catalog_ref
      assert route_ref["path"] == path
      assert route_ref["locator"] == locator
      assert catalog_ref["path"] == path
      assert catalog_ref["locator"] == locator
      assert story_file!(story_path) =~ locator
    end
  end

  @tag :phase267
  test "Export job history uses the production section for ready, running, failed, and unavailable jobs" do
    story = ThreadlinePhoenixWeb.Storybook.Sections.ExportJobHistoryStory
    html = render_story(story)
    assert html =~ "Ready to download"
    assert html =~ "Processing"
    assert html =~ "Failed"
    assert html =~ "Completed"
    assert html =~ "File unavailable"
    assert html =~ "Search recent exports"
    refute html =~ "View in Timeline"
    assert length(Regex.scan(~r/>\s*Download export\s*</, html)) == 1
    assert html =~ ~r/<a\b[^>]*href="\/audit\/exports\/download\/[^"]+"[^>]*\binert\b/
    assert html =~ ~s(data-tl-copy-toast)
    refute html =~ "Show full actor ref"
    refute html =~ ~s(class="tl-copy tl-button)
    refute html =~ "Fixture provenance"

    source = story_file!("sections/export_job_history.story.exs")
    assert source =~ "use PhoenixStorybook.Story, :page"
    assert source =~ "<Components.job_history"
    assert source =~ ~s|theme_mode="storybook" inset|
    assert source =~ "static_preview"

    assert ThreadlinePhoenixWeb.Storybook.SectionsIndex.entry("export_job_history") ==
             [name: "Export job history", index: 2]
  end

  @tag :phase267
  test "Phase267 denied Export screen uses the production capability fallback" do
    story = ThreadlinePhoenixWeb.Storybook.Sections.Exports.DeniedStory
    html = render_story(story)
    descriptor = Threadline.OperatorSurface.Unsupported.export_denied_descriptor()
    doc = source_doc(story)
    normalized_doc = Regex.replace(~r/\s+/, doc, " ")

    assert html =~ "Export access needed"

    assert html =~
             "You don’t have access to exports. Ask your developers to give your account export access."

    refute html =~ "export_authorize_fn"
    assert html =~ descriptor.fallback_value
    refute html =~ "Back to Timeline"
    assert_storybook_root_theme!(html)
    refute html =~ "You do not have access to this audit data"
    refute html =~ ~s|data-testid="export-job"|
    refute html =~ ~s|id="export-jobs"|
    refute html =~ "Download export"
    assert doc =~ "UnsupportedView.unsupported_view/1"
    assert doc =~ "Unsupported.export_denied_descriptor/0"
    assert normalized_doc =~ "does not establish that a host request was authorized or denied"
    source = story_file!("sections/exports/denied.story.exs")
    assert source =~ ~s|theme_mode="storybook" surface="theme"|
  end

  @tag :phase267
  test "Phase267 scoped Export history state renders the shared production guidance" do
    story_path = "sections/exports/scoped_unavailable.story.exs"
    story_source = story_file!(story_path)
    story = ThreadlinePhoenixWeb.Storybook.Sections.Exports.ScopedUnavailableStory
    html = render_story(story)
    doc = Regex.replace(~r/\s+/, source_doc(story), " ")

    assert html =~ "Export job history isn’t available for this scoped view."
    assert html =~ "Download scoped data as CSV, JSON, or NDJSON from Timeline."
    assert html =~ ~r/<a\b[^>]*href="\/audit\/timeline"[^>]*\binert(?:\s|=|>)/
    assert html =~ ~s|role="status"|
    assert_storybook_root_theme!(html)
    refute html =~ "No export jobs"
    refute html =~ "Refresh export history"
    refute html =~ "Export access needed"
    refute html =~ "Download export"
    assert doc =~ "route.exports"
    assert doc =~ "job.operator-export-status"
    assert doc =~ "production `Components.scoped_history_unavailable/1` fragment"
    assert doc =~ "does not resolve host scope"
    assert doc =~ "proof-exports-scoped-general-mounted"
    assert doc =~ "proof-exports-scoped-export-mounted"
    assert story_source =~ "Components.scoped_history_unavailable"
    assert story_source =~ "static_preview={true}"
  end

  @tag :phase267
  test "Phase267 Export task guide renders a step-by-step walkthrough with production screens" do
    story_path = "user_flows/operator_export_status.story.exs"
    story_source = story_file!(story_path)
    index_source = story_file!("user_flows/_.index.exs")
    story = ThreadlinePhoenixWeb.Storybook.UserFlows.OperatorExportStatusStory
    html = render_story(story)
    doc = source_doc(story)
    normalized_doc = Regex.replace(~r/\s+/, doc, " ")

    assert html =~ "id=\"export-flow-step-review\""
    assert html =~ "id=\"export-flow-step-action\""
    refute html =~ "export-flow-alternatives"
    refute html =~ "export-flow-history-error"
    assert html =~ "data-threadline-screen-preview=\"true\""
    assert html =~ "data-tl-theme=\"storybook\""
    assert html =~ "data-testid=\"operator-header\""
    assert html =~ "aria-label=\"Audit navigation\""
    assert html =~ "class=\"psb-user-flow__step-title\""
    assert html =~ "class=\"psb-user-flow__description\""
    assert html =~ "Download export"
    assert html =~ "View in Timeline"
    assert html =~ ~r/<a\b[^>]*href="\/audit\/exports\/download\/[^"]+"[^>]*\binert\b/
    refute html =~ "View actor activity"
    refute html =~ "Requested by"
    refute html =~ "This is a preview."

    [_, open, review, retry] =
      String.split(
        html,
        ~r/<section id="export-flow-step-(?:open|review|retry)"/
      )

    for step <- [open, review, retry] do
      assert step =~ ~s|data-threadline-screen-preview="true"|
      assert step =~ ~s|class="tl-export-job"|
    end

    refute html =~ "export-flow-details"
    assert review =~ "Search recent exports"
    assert review =~ ~r/<input[^>]*type="search"[^>]*value="4521"[^>]*readonly/
    assert open =~ ~r/<input[^>]*type="search"/
    refute open =~ ~r/<input[^>]*type="search"[^>]*readonly/

    assert length(Regex.scan(~r/data-tl-export-match="[^"]*walk-acme-4521-close[^"]*"/, review)) ==
             1

    assert length(Regex.scan(~r/data-testid="export-job"/, open)) == 3
    assert length(Regex.scan(~r/data-testid="export-job"/, review)) == 1
    refute review =~ "Preparing"
    refute review =~ "Needs attention"
    assert retry =~ ~s(aria-label="Breadcrumb")
    assert review =~ ~s(<header id="export-flow-step-action">)
    assert review =~ "Download export"
    refute review =~ ~s(aria-label="Breadcrumb")
    assert retry =~ "If the export fails"
    refute List.first(String.split(html, "</nav>")) =~ "#export-flow-step-retry"
    assert open =~ "Export changes"
    assert review =~ "Ready to download"
    assert review =~ "to save the CSV for your support lead"
    assert retry =~ "ran out of space while saving the CSV"
    assert retry =~ "This restores the original filters."
    refute retry =~ ":enospc"
    assert retry =~ "Export failed."
    assert retry =~ "walk-acme-4521-close"
    refute retry =~ "Download export"

    assert story_source =~ "def render(assigns)"
    assert story_source =~ "Components.job_history"
    assert story_source =~ ".operator_screen"
    assert story_source =~ "UI.Page.page_header"
    assert story_source =~ "static_preview"
    refute story_source =~ "<div></div>"
    assert index_source =~ ~s|entry("operator_export_status")|

    assert ThreadlinePhoenixWeb.Storybook.UserFlowsIndex.entry("operator_export_status") ==
             [name: "Download an investigation export", index: 2]

    assert normalized_doc =~
             "Your support lead asked what changed when Acme ticket #4521 was closed"

    assert byte_size(normalized_doc) < 140

    inventory = Jason.decode!(File.read!(@storybook_inventory_path))
    route = Enum.find(inventory["surfaces"], &(&1["id"] == "route.exports"))
    catalog = Enum.find(inventory["resourceDispositions"], &(&1["id"] == "resource.storybook"))
    assert route["jobId"] == "job.operator-export-status"

    assert route["job"] ==
             "Review export jobs, refresh status, download completed output, and return to its search"

    assert route["access"]["authentication"] =~ "authenticated operator"
    assert route["access"]["capability"] =~ "admin-only"
    assert Enum.any?(route["states"], &(&1 =~ "Export capability denied"))
    assert Enum.any?(route["states"], &(&1 =~ "Scoped background history unavailable"))

    coverage = route["uiCoverage"]["error"]
    assert coverage["description"] =~ "distinct from Export capability denial"
    scoped_coverage = route["uiCoverage"]["scoped-unavailable"]
    assert scoped_coverage["description"] =~ "distinct from empty history and capability denial"
    assert "source-exports-scoped-unavailable" in scoped_coverage["sourceRefIds"]
    assert "source-exports-scoped-screen" in scoped_coverage["sourceRefIds"]
    assert "proof-exports-scoped-general-mounted" in scoped_coverage["proofRefIds"]
    assert "proof-exports-scoped-export-mounted" in scoped_coverage["proofRefIds"]
    assert "proof-exports-scoped-story-render" in scoped_coverage["proofRefIds"]

    for reference_id <- [
          "source-exports-denied-descriptor",
          "source-exports-denied-renderer",
          "source-exports-denied-screen-renderer",
          "source-exports-scoped-unavailable",
          "source-exports-scoped-screen",
          "source-exports-flow-guide",
          "source-exports-flow-index"
        ] do
      assert Enum.any?(route["sourceRefs"], &(&1["id"] == reference_id))
    end

    for {route_id, catalog_id, path, locator} <- [
          {
            "source-exports-flow-guide",
            "catalog-exports-flow-guide",
            "examples/threadline_phoenix/storybook/user_flows/operator_export_status.story.exs",
            "defmodule ThreadlinePhoenixWeb.Storybook.UserFlows.OperatorExportStatusStory do"
          },
          {
            "source-exports-flow-index",
            "catalog-exports-flow-index",
            "examples/threadline_phoenix/storybook/user_flows/_.index.exs",
            ~s|entry("operator_export_status")|
          },
          {
            "source-exports-denied-screen-renderer",
            "catalog-exports-denied-screen-renderer",
            "examples/threadline_phoenix/storybook/sections/exports/denied.story.exs",
            "UnsupportedView.unsupported_view"
          },
          {
            "source-exports-scoped-unavailable",
            "catalog-exports-scoped-unavailable",
            "lib/threadline/operator_surface/live/export_status_live/components.ex",
            "def scoped_history_unavailable(assigns)"
          },
          {
            "source-exports-scoped-screen",
            "catalog-exports-screen-scoped-unavailable",
            "examples/threadline_phoenix/storybook/sections/exports/scoped_unavailable.story.exs",
            "Components.scoped_history_unavailable"
          },
          {
            "source-exports-denied-descriptor",
            "catalog-exports-denied-descriptor",
            "lib/threadline/operator_surface/unsupported.ex",
            ~s|title: "Export access needed"|
          },
          {
            "source-exports-denied-renderer",
            "catalog-exports-denied-renderer",
            "lib/threadline/operator_surface/components/unsupported_view.ex",
            "def unsupported_view(assigns)"
          }
        ] do
      route_reference = Enum.find(route["sourceRefs"], &(&1["id"] == route_id))
      catalog_reference = Enum.find(catalog["sourceRefs"], &(&1["id"] == catalog_id))
      assert route_reference["path"] == path
      assert route_reference["locator"] == locator
      assert catalog_reference["path"] == path
      assert catalog_reference["locator"] == locator
      assert File.read!(Path.expand("../../#{path}", File.cwd!())) =~ locator
    end

    for {proof_id, catalog_id, path, locator} <- [
          {
            "proof-exports-denied-mounted",
            "catalog-exports-denied-mounted-owner",
            "test/threadline/operator_surface/live/export_status_live_test.exs",
            "test \"denied exports show only the Export capability fallback\""
          },
          {
            "proof-exports-scoped-general-mounted",
            "catalog-exports-scoped-general-mounted-owner",
            "test/threadline/operator_surface/live/export_status_live_test.exs",
            "test \"general scope blocks same-actor history before repository reads and refreshes\""
          },
          {
            "proof-exports-scoped-export-mounted",
            "catalog-exports-scoped-export-mounted-owner",
            "test/threadline/operator_surface/live/export_status_live_test.exs",
            "test \"export-specific false scope blocks same-actor history before repository reads\""
          },
          {
            "proof-exports-scoped-story-render",
            "catalog-exports-scoped-story-render-owner",
            "examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs",
            "Phase267 scoped Export history state renders the shared production guidance"
          },
          {
            "proof-exports-denied-story-render",
            "catalog-exports-denied-story-render-owner",
            "examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs",
            "Phase267 denied Export screen uses the production capability fallback"
          },
          {
            "proof-exports-flow-render",
            "catalog-exports-flow-render-owner",
            "examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs",
            "Phase267 Export task guide renders a step-by-step walkthrough with production screens"
          }
        ] do
      route_proof = Enum.find(route["proofRefs"], &(&1["id"] == proof_id))
      catalog_proof = Enum.find(catalog["sourceRefs"], &(&1["id"] == catalog_id))
      assert route_proof["path"] == path
      assert route_proof["locator"] == locator
      assert catalog_proof["path"] == path
      assert catalog_proof["locator"] == locator
      assert File.read!(Path.expand("../../#{path}", File.cwd!())) =~ locator
    end

    assert Enum.any?(coverage["sourceRefIds"], &(&1 == "source-exports-denied-screen-renderer"))
    assert Enum.any?(coverage["proofRefIds"], &(&1 == "proof-exports-denied-mounted"))
    assert Enum.any?(coverage["proofRefIds"], &(&1 == "proof-exports-denied-story-render"))
  end

  defp source_doc(module) do
    Code.ensure_loaded!(module)

    if function_exported?(module, :source_doc, 0),
      do: apply(module, :source_doc, []),
      else: apply(module, :doc, [])
  end

  defp render_story(module) do
    Phoenix.LiveViewTest.render_component(
      fn assigns -> apply(module, :render, [assigns]) end,
      %{}
    )
  end

  # The words on screen: no styles or tags, entities decoded, spaces collapsed.
  defp without_styles(html), do: String.replace(html, ~r/<style\b.*?<\/style>/s, "")

  defp plain_text(html) do
    html
    |> without_styles()
    |> String.replace(~r/<[^>]*>/, "")
    |> String.replace("&#39;", "'")
    |> String.replace("&quot;", ~s("))
    |> String.replace("&lt;", "<")
    |> String.replace("&gt;", ">")
    |> String.replace("&amp;", "&")
    |> String.replace(~r/\s+/, " ")
    |> String.trim()
  end

  defp policy_detail_tags(html) do
    Regex.scan(~r/<details\b(?=[^>]*tl-policy__row)[^>]*>/, html)
    |> Enum.map(&List.first/1)
  end

  defp policy_detail_open?(tag), do: Regex.match?(~r/\bopen(?:\s|=|>)/, tag)

  defp assert_policy_details_open!(html) do
    details = policy_detail_tags(html)
    assert details != []
    assert Enum.all?(details, &policy_detail_open?/1)
    details
  end

  defp assert_storybook_root_theme!(html, expected_surface \\ "theme") do
    normalized_html = Regex.replace(~r/\s+/, html, " ")

    assert html =~ ~s|data-tl-theme="storybook"|
    assert html =~ ~s|data-threadline-theme-mode="storybook"|
    assert html =~ ~s|data-threadline-preview-surface="#{expected_surface}"|

    assert normalized_html =~
             ~S|html.psb:not(.psb\:dark) .threadline-ui[data-tl-theme="storybook"]|

    assert html =~ "--tl-color-bg: #F7F9FC;"
    assert html =~ ~s|.threadline-ui[data-threadline-preview-surface="transparent"]|
  end

  defp assert_exact_story_owner(owner_index, production_function, expected_path) do
    assert exact_story_owner?(owner_index, production_function, expected_path),
           "#{production_function} must have only one exact owner at #{expected_path}"
  end

  defp exact_story_owner?(owner_index, production_function, expected_path) do
    Map.get(owner_index, production_function, []) == [expected_path]
  end

  defp assert_component_story_contract!(
         module,
         path,
         expected_module,
         expected_function,
         expected_ids,
         component_namespace \\ "Actions",
         allow_explicit_id \\ false,
         optional_ids \\ []
       ) do
    Code.ensure_loaded!(module)
    renderer = apply(module, :function, [])

    assert {:module, ^expected_module} = :erlang.fun_info(renderer, :module)
    assert {:name, ^expected_function} = :erlang.fun_info(renderer, :name)
    assert {:arity, 1} = :erlang.fun_info(renderer, :arity)

    variations = apply(module, :variations, [])
    actual_ids = Enum.map(variations, & &1.id)
    accepted_ids = expected_ids ++ optional_ids

    assert Enum.filter(actual_ids, &(&1 in expected_ids)) == expected_ids,
           "required component variations must retain their curated order"

    assert Enum.all?(actual_ids, &(&1 in accepted_ids))
    assert length(actual_ids) == length(Enum.uniq(actual_ids))
    assert length(accepted_ids) == length(Enum.uniq(accepted_ids))

    assert Enum.all?(
             variations,
             &(is_binary(&1.description) and String.trim(&1.description) != "")
           )

    assert Enum.all?(variations, &is_nil(&1.note))

    if allow_explicit_id do
      explicit_ids = Enum.map(variations, &Map.get(&1.attributes, :id))
      assert Enum.all?(explicit_ids, &is_binary/1), "every explicit component ID must be present"

      assert length(explicit_ids) == length(Enum.uniq(explicit_ids)),
             "component IDs must be unique"
    else
      refute Enum.any?(variations, &Map.has_key?(&1.attributes, :id)),
             "PhoenixStorybook generates stable per-variation component IDs"
    end

    source = story_file!(path)
    assert source =~ "use PhoenixStorybook.Story, :component"

    assert source =~
             "def function, do: &UI.#{component_namespace}.#{expected_function}/1"

    assert source =~ "def imports do"
    assert source =~ "threadline_preview"
    assert source =~ "theme=\"dark\"" or source =~ "theme_mode=\"storybook\""
    refute source =~ "preview_section"
  end

  defp story_source! do
    paths = story_paths()

    assert paths != [],
           "expected curated PhoenixStorybook files under #{@storybook_root}"

    Enum.map_join(paths, "\n", &File.read!/1)
  end

  defp story_paths do
    [
      Path.join(@storybook_root, "**/*.story.exs"),
      Path.join(@storybook_root, "**/index.exs"),
      Path.join(@storybook_root, "**/*.index.exs")
    ]
    |> Enum.flat_map(&Path.wildcard/1)
    |> Enum.filter(&File.regular?/1)
    |> Enum.uniq()
    |> Enum.sort()
  end

  defp operation_scene_story_path("exports", "partial", _level),
    do: "sections/export_job_history.story.exs"

  defp operation_scene_story_path("exports", "ordinary", _level),
    do: "screens/exports/ready_to_download.story.exs"

  defp operation_scene_story_path("retention", scene, _level) when scene in ["zero", "loading"],
    do: "screens/retention/start_cleanup/#{scene}.story.exs"

  defp operation_scene_story_path(screen_folder, scene, level),
    do: "#{level}/#{screen_folder}/#{scene}.story.exs"

  defp story_file!(relative_path) do
    path = Path.join(@storybook_root, relative_path)

    assert File.exists?(path), "expected curated PhoenixStorybook story file #{path}"
    File.read!(path)
  end

  defp catalog_source_file!(id) do
    reference = Enum.find(catalog_source_refs!(), &(&1["id"] == id))
    assert reference, "expected canonical Storybook source reference #{id}"

    path =
      Path.join(File.cwd!(), Path.relative_to(reference["path"], "examples/threadline_phoenix"))

    assert File.regular?(path), "expected canonical Storybook source #{reference["path"]}"
    source = File.read!(path)
    assert source =~ reference["locator"], "expected #{id} locator in #{reference["path"]}"
    source
  end

  defp catalog_source_refs! do
    inventory = Jason.decode!(File.read!(@storybook_inventory_path))
    catalog = Enum.find(inventory["resourceDispositions"], &(&1["id"] == "resource.storybook"))
    assert catalog, "expected the existing resource.storybook relationship owner"
    catalog["sourceRefs"]
  end

  defp catalog_story_route!(id) do
    reference = Enum.find(catalog_source_refs!(), &(&1["id"] == id))
    assert reference, "expected canonical Storybook source reference #{id}"

    source_path = reference["path"]
    prefix = "examples/threadline_phoenix/storybook/"
    assert String.starts_with?(source_path, prefix)
    assert String.ends_with?(source_path, ".story.exs")

    source_path
    |> String.replace_prefix(prefix, "")
    |> String.replace_suffix(".story.exs", "")
    |> then(&"/dev/storybook/#{&1}")
  end

  test "Audit cleanup states its retention period and shows saved results directly" do
    html = render_story(ThreadlinePhoenixWeb.Storybook.UserFlows.EvidenceFirstReviewStory)

    assert html =~ "Keeps history for"
    assert html =~ "Cleanup results"
    refute html =~ "See all cleanup evidence"
    assert html =~ ~s|data-label="Recorded"|

    [_before, saved_and_after] = String.split(html, "retention-saved-results", parts: 2)
    [saved_section | _] = String.split(saved_and_after, "</table>", parts: 2)
    refute saved_section =~ "Show full reference"
    refute saved_section =~ "Recording details"
    refute saved_section =~ "Proven"
    assert saved_section =~ "View result for"
    assert html =~ "separate from the cleanup log."
    assert html =~ "7d3f9c2a-1b4e-4c8d-9f2a-6e5b8d1c3a70"
    refute html =~ "Browse cleanup evidence"
    refute html =~ "Saved cleanup results"

    plain = ThreadlinePhoenixWeb.Storybook.Fixtures.operations_retention(:ordinary)
    assert plain.saved_results == nil
    assert plain.window_label == "30 days"

    for state <- [:empty, :error] do
      scene =
        ThreadlinePhoenixWeb.Storybook.Fixtures.operations_retention_with_saved_results(
          :ordinary,
          state
        )

      assert scene.saved_results == %{state: state, rows: [], more?: false}
    end

    more =
      ThreadlinePhoenixWeb.Storybook.Fixtures.operations_retention_with_saved_results(
        :ordinary,
        :loaded,
        more?: true
      )

    assert more.saved_results.more?
  end

  test "the health flow shows the schedule, a failure with its next step, and the off state" do
    html = render_story(ThreadlinePhoenixWeb.Storybook.UserFlows.RetentionHealthCheckStory)

    assert html =~ "Every hour"
    assert html =~ "Next cleanup"
    assert html =~ "1:00 PM UTC"
    assert html =~ "Audit history keeps growing until you turn cleanup on"
    assert html =~ "continues from here"
    assert html =~ "Run cleanup again"
  end

  test "the start flow shows the entry point and its own screen with static controls" do
    health = render_story(ThreadlinePhoenixWeb.Storybook.UserFlows.RetentionHealthCheckStory)
    start = render_story(ThreadlinePhoenixWeb.Storybook.UserFlows.RetentionStartCleanupStory)

    # Audit cleanup offers Start a cleanup; a failed row offers to run it again.
    assert health =~ "Start a cleanup"
    assert health =~ "Run cleanup again"

    # Estimating happens on open; the confirmation lives on the same screen.
    assert start =~ "Estimating deletions"
    assert start =~ "Start the cleanup"
    refute health =~ "Estimate deletions"

    # Static controls carry no handlers.
    refute start =~ "phx-click=\"preview_retention\""
    refute start =~ "phx-click=\"open_prune_modal\""
  end

  test "the retry flow keeps the failed run and adds the completed retry beside it" do
    html = render_story(ThreadlinePhoenixWeb.Storybook.UserFlows.RetentionRetryCleanupStory)

    assert html =~ "4200 before it stopped"
    assert html =~ "Completed"
    assert html =~ "Estimated audit changes to delete"

    scene = ThreadlinePhoenixWeb.Storybook.Fixtures.operations_retention_after_retry()
    assert scene.runs_count == 5
    [{_dom_id, retry} | rest] = scene.runs
    assert retry.status == "completed"
    assert retry.deleted_count == 14

    assert Enum.any?(rest, fn {_dom_id, run} ->
             run.status == "failed" and run.deleted_count == 4_200
           end)
  end

  test "the start flow queues the new cleanup above the same history" do
    html = render_story(ThreadlinePhoenixWeb.Storybook.UserFlows.RetentionStartCleanupStory)

    scene = ThreadlinePhoenixWeb.Storybook.Fixtures.operations_retention_with_queued_cleanup()
    assert scene.runs_count == 5
    [{_dom_id, queued} | rest] = scene.runs
    assert queued.status == "queued"
    assert Enum.any?(rest, fn {_dom_id, run} -> run.status == "failed" end)

    assert html =~ "4200 before it stopped"
    assert html =~ "Not started"
  end

  test "Audit cleanup flows each cover one job with static, source-bound copy" do
    flows = [
      {ThreadlinePhoenixWeb.Storybook.UserFlows.RetentionHealthCheckStory,
       "user_flows/audit_cleanup/retention_health_check.story.exs",
       ["Cleanup is working", "A cleanup failed", "Cleanup is off"],
       "a cleanup or change settings"},
      {ThreadlinePhoenixWeb.Storybook.UserFlows.RetentionMissingHistoryStory,
       "user_flows/audit_cleanup/retention_missing_history.story.exs",
       ["Check the retention period", "See when history was deleted"],
       "does not list which records"},
      {ThreadlinePhoenixWeb.Storybook.UserFlows.RetentionRetryCleanupStory,
       "user_flows/audit_cleanup/retention_retry_cleanup.story.exs",
       ["Find the failed cleanup", "Estimate what's left", "Run it again"],
       "does not estimate, confirm or delete"},
      {ThreadlinePhoenixWeb.Storybook.UserFlows.RetentionStartCleanupStory,
       "user_flows/audit_cleanup/retention_start_cleanup.story.exs",
       ["Estimate the deletion", "Start the cleanup", "Follow the cleanup"],
       "does not estimate, confirm or delete"}
    ]

    index_source = story_file!("user_flows/audit_cleanup/_.index.exs")
    references = catalog_source_refs!()

    for {module, path, steps, boundary} <- flows do
      Code.ensure_loaded!(module)
      html = render_story(module)

      for step <- steps, do: assert(html =~ step)

      assert source_doc(module) =~ "job.operator-retention-operations"
      assert source_doc(module) =~ "route.retention"
      assert source_doc(module) =~ boundary
      assert html =~ "Keeps history for"
      refute html =~ "Saved cleanup results"

      assert Enum.any?(
               references,
               &(&1["path"] == "examples/threadline_phoenix/storybook/#{path}")
             )

      key = path |> Path.basename() |> String.replace_suffix(".story.exs", "")
      assert index_source =~ ~s|entry("#{key}")|
    end
  end

  test "Evidence production presentation can be called by static previews" do
    evidence_live = Code.ensure_loaded!(Threadline.OperatorSurface.Live.EvidenceLive)
    assert function_exported?(evidence_live, :presentation, 1)
  end

  test "Results screen covers completed, running, long reference, not found, read failure and disabled" do
    fixtures = ThreadlinePhoenixWeb.Storybook.EvidenceFixtures
    preview = ThreadlinePhoenixWeb.Storybook.EvidencePreview
    evidence_live = Threadline.OperatorSurface.Live.EvidenceLive
    completed = ThreadlinePhoenixWeb.Storybook.Screens.Evidence.CleanupCompletedStory

    ordinary_fixture = fixtures.ordinary()
    ordinary_row = ordinary_fixture.groups |> hd() |> Map.fetch!(:rows) |> hd()

    assert Enum.sort(Map.keys(ordinary_row)) ==
             Enum.sort([
               :id,
               :subject,
               :subject_ref,
               :subject_ref_json,
               :summary_status,
               :proof_label,
               :recorded_at,
               :recorded_provenance,
               :verdict_status
             ])

    states = [
      {completed, ["Completed"]},
      {ThreadlinePhoenixWeb.Storybook.Screens.Evidence.StillRunningStory, ["Running"]},
      {ThreadlinePhoenixWeb.Storybook.Screens.Evidence.LongReferenceStory,
       ["north-america-warehouse"]},
      {ThreadlinePhoenixWeb.Storybook.Screens.Evidence.NotFoundStory,
       ["Cleanup result not found", "This result doesn’t exist or may have been removed."]},
      {ThreadlinePhoenixWeb.Storybook.Screens.Evidence.CouldNotLoadStory,
       ["Results unavailable"]},
      {ThreadlinePhoenixWeb.Storybook.Screens.Evidence.NotEnabledStory,
       ["Results aren’t turned on", "Your app hasn’t enabled Results."]}
    ]

    for {story, expected} <- states do
      html = render_story(story)

      for text <- expected do
        assert html =~ text, "#{inspect(story)} must render #{inspect(text)}"
      end

      assert html =~ ~s|data-threadline-screen-preview="true"|
      assert html =~ ~s|data-tl-theme="storybook"|
      refute Regex.match?(~r/<[^>]+\sdata-phx-main(?:\s|=|>)/, html)
      assert source_doc(story) =~ "EvidenceLive.presentation/1"

      ids = Regex.scan(~r/<[^>]+\bid="([^"]+)"/, html, capture: :all_but_first) |> List.flatten()
      assert length(ids) == length(Enum.uniq(ids))
    end

    html = render_story(completed)

    flow = ThreadlinePhoenixWeb.Storybook.UserFlows.EvidenceFirstReviewStory
    flow_html = render_story(flow)

    for page_html <- [html, flow_html] do
      application_links =
        Regex.scan(~r/<a\b[^>]*\bhref="\/audit[^"]*"[^>]*>/, page_html) |> Enum.map(&hd/1)

      assert Enum.all?(application_links, &Regex.match?(~r/\binert(?:\s|=|>)/, &1))
    end

    assert flow_html =~ ~s|<main id="evidence-first-select-main"|
    assert flow_html =~ ~s|class="tl-skip-link" href="#evidence-first-select-main"|

    production_html =
      Phoenix.LiveViewTest.render_component(
        fn assigns -> apply(evidence_live, :presentation, [assigns]) end,
        Map.put(ordinary_fixture, :static_preview, true)
      )

    preview_html =
      Phoenix.LiveViewTest.render_component(
        fn assigns -> apply(preview, :screen, [assigns]) end,
        %{fixture: ordinary_fixture}
      )

    assert preview_html =~ production_html
  end

  test "read error previews keep the controls their screens have" do
    retention = render_story(ThreadlinePhoenixWeb.Storybook.Screens.Retention.ErrorStory)
    assert_inert_button(retention, "Refresh cleanup history")

    for story <- [
          ThreadlinePhoenixWeb.Storybook.Screens.Transactions.TransactionUnavailableStory,
          ThreadlinePhoenixWeb.Storybook.Sections.TransactionSummaryStory,
          ThreadlinePhoenixWeb.Storybook.Sections.AuditChangesStory
        ] do
      html = render_story(story)

      assert html =~ "The transaction could not be loaded. Retry or return to Timeline.",
             inspect(story)

      assert html =~ ~r/<a\b[^>]*\sinert(?=[\s=>])[^>]*>\s*Retry\s*<\/a>/, inspect(story)
      assert html =~ ~r/<a\b[^>]*>\s*Open timeline\s*<\/a>/, inspect(story)
    end
  end

  test "no page story links into the host app or sends an event" do
    pages =
      for %{path: path} <- ThreadlinePhoenixWeb.Storybook.leaves(),
          {:ok, story} =
            ThreadlinePhoenixWeb.Storybook.load_story(String.trim_leading(path, "/")),
          story.storybook_type() == :page,
          do: {path, render_story(story)}

    assert length(pages) > 50

    offenders =
      for {path, html} <- pages,
          tag <- acting_tags(html),
          do: {path, tag}

    assert offenders == []
  end

  test "the page story sweep catches a command that reaches the server" do
    alias Phoenix.LiveView.JS

    button = fn command ->
      value = command |> Phoenix.HTML.Safe.to_iodata() |> IO.iodata_to_binary()
      ~s(<button phx-click="#{value}">Press</button>)
    end

    for command <- [
          JS.push("delete"),
          "#a" |> then(&JS.toggle(to: &1)) |> JS.push("delete"),
          JS.navigate("/audit"),
          JS.patch("/audit/timeline")
        ] do
      assert [_tag] = acting_tags(button.(command))
    end

    # A command that stays in the browser sends nothing.
    for command <- [
          JS.toggle(to: "#a"),
          JS.add_class("push", to: "#a"),
          JS.exec("data-tl-toggle", to: "#a"),
          JS.dispatch("tl:copy")
        ] do
      assert acting_tags(button.(command)) == []
    end

    held = ~s(<details data-tl-toggle="[[&quot;push&quot;,{&quot;event&quot;:&quot;a&quot;}]]">)

    assert acting_tags(held) == [held]
    assert acting_tags(~s(<a href="/audit" inert>Open</a>)) == []
    assert [_tag] = acting_tags(~s(<a href="/audit">Open</a>))
  end

  # The tags that act when pressed: a host link, an event name, a `JS` command
  # that pushes or changes the page, or a disclosure that reports its toggle.
  # `inert` is what stops one.
  defp acting_tags(html) do
    acting =
      ~r/<[^>]+\s(?:href="\/audit|phx-(?:click|submit|change)="(?:(?!\[)|[^"]*\[&quot;(?:push|navigate|patch)&quot;,\{)|data-tl-toggle=")[^>]*>/

    for [tag] <- Regex.scan(acting, html),
        not (tag =~ ~r/\sinert(?=[\s=>])/),
        do: tag
  end

  # Enabled-looking and bound to nothing, as a preview control is.
  defp assert_inert_button(html, label) do
    buttons =
      ~r/<button\b[^>]*>(?:(?!<\/button>).)*<\/button>/s
      |> Regex.scan(html)
      |> Enum.map(&hd/1)
      |> Enum.filter(&(&1 =~ label))

    assert buttons != [], "no #{label} button"

    for button <- buttons do
      [opening_tag] = Regex.run(~r/^<button\b[^>]*>/, button)
      refute opening_tag =~ ~r/\sdisabled\b|phx-click/, opening_tag
    end
  end

  defp row_history_link, do: ~r/<a\b[^>]*data-testid="row-history-link"[^>]*>/

  defp helper_sources do
    @wrapper_glob
    |> Path.wildcard()
    |> Enum.filter(&File.regular?/1)
    |> Enum.map_join("\n", &File.read!/1)
  end
end
