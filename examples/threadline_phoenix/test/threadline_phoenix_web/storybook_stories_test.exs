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
    {"Foundations", "foundations"},
    {"Components", "components"},
    {"States", "states"},
    {"Groups", "groups"},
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
    {"accordion", "components/overlays/accordion.story.exs", "UI.Overlay.accordion/1"}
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

  @group_story_ids [
    "group.toolbar.current",
    "group.data-panel.current",
    "group.detail-header.current",
    "group.modal-destructive.current",
    "group.offline.current",
    "group.permission-denied.current"
  ]

  @focused_group_contracts [
    {
      "toolbar",
      "group.toolbar.current",
      "group.toolbar.current",
      "groups/toolbar.story.exs",
      "/dev/storybook/groups/toolbar",
      ThreadlinePhoenixWeb.Storybook.Groups.ToolbarStory,
      "UI.Page.toolbar",
      "Apply filters"
    },
    {
      "detail_header",
      "group.detail-header.current",
      "group.detail_header.current",
      "groups/detail_header.story.exs",
      "/dev/storybook/groups/detail_header",
      ThreadlinePhoenixWeb.Storybook.Groups.DetailHeaderStory,
      "UI.Page.detail_header",
      "Transaction detail group"
    },
    {
      "data_panel",
      "group.data-panel.current",
      "group.data_panel.current",
      "groups/data_panel.story.exs",
      "/dev/storybook/groups/data_panel",
      ThreadlinePhoenixWeb.Storybook.Groups.DataPanelStory,
      "UI.Data.data_panel",
      "ticket:4521"
    },
    {
      "modal_destructive",
      "group.modal-destructive.current",
      "group.modal_destructive.current",
      "groups/modal_destructive.story.exs",
      "/dev/storybook/groups/modal_destructive",
      ThreadlinePhoenixWeb.Storybook.Groups.ModalDestructiveStory,
      "UI.Overlay.modal",
      "Prune records permanently"
    },
    {
      "offline",
      "group.offline.current",
      "group.offline.current",
      "groups/offline.story.exs",
      "/dev/storybook/groups/offline",
      ThreadlinePhoenixWeb.Storybook.Groups.OfflineStory,
      "UI.Overlay.reconnect_banner",
      "Retry while reconnecting"
    },
    {
      "permission_denied",
      "group.permission-denied.current",
      "group.permission_denied.current",
      "groups/permission_denied.story.exs",
      "/dev/storybook/groups/permission_denied",
      ThreadlinePhoenixWeb.Storybook.Groups.PermissionDeniedStory,
      "UI.Data.data_state",
      "You do not have access to this audit data"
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
      assert source =~ "def doc do", "#{path} must keep native Storybook documentation"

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

    assert Enum.map(Enum.sort_by(root.entries, & &1.index), &{&1.name, &1.path, &1.index}) == [
             {"Foundations", "/foundations", 0},
             {"Components", "/components", 1},
             {"States", "/states", 2},
             {"Groups", "/groups", 3},
             {"Screens", "/screens", 4},
             {"User Flows", "/user_flows", 5}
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
          {"components/_.index.exs", "/components", "Components", 1},
          {"components/actions/_.index.exs", "/components/actions", "Actions", 0},
          {"components/display/_.index.exs", "/components/display", "Display", 1},
          {"components/forms/_.index.exs", "/components/forms", "Forms", 2},
          {"components/data/_.index.exs", "/components/data", "Data", 3},
          {"components/page/_.index.exs", "/components/page", "Page", 4},
          {"components/overlays/_.index.exs", "/components/overlays", "Overlays", 5},
          {"groups/_.index.exs", "/groups", "Groups", 3},
          {"foundations/_.index.exs", "/foundations", "Foundations", 0},
          {"states/_.index.exs", "/states", "States", 2}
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
  end

  test "Phase260 Button story owns its production renderer and linkable variations" do
    assert_component_story_contract!(
      ThreadlinePhoenixWeb.Storybook.Components.Actions.ButtonStory,
      "components/actions/button.story.exs",
      Threadline.OperatorSurface.UI.Actions,
      :button,
      ~w(primary secondary quiet_primary danger ghost icon compact disabled long_label)a
    )

    assert_component_story_contract!(
      ThreadlinePhoenixWeb.Storybook.Components.Actions.IconButtonStory,
      "components/actions/icon_button.story.exs",
      Threadline.OperatorSurface.UI.Actions,
      :icon_button,
      ~w(default disabled long_label)a
    )

    link_story = ThreadlinePhoenixWeb.Storybook.Components.Actions.LinkStory
    Code.ensure_loaded!(link_story)
    link_renderer = apply(link_story, :function, [])

    assert {:module, ThreadlinePhoenixWeb.Storybook.Components.LinkAdapter} =
             :erlang.fun_info(link_renderer, :module)

    assert {:name, :threadline_link} = :erlang.fun_info(link_renderer, :name)
    assert {:arity, 1} = :erlang.fun_info(link_renderer, :arity)

    link_variations = apply(link_story, :variations, [])
    assert Enum.map(link_variations, & &1.id) == ~w(deep back long_reference)a

    assert Enum.all?(
             link_variations,
             &(is_binary(&1.description) and String.trim(&1.description) != "")
           )

    assert Enum.all?(link_variations, &(is_binary(&1.note) and String.trim(&1.note) != ""))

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
    assert root_index =~ ~s|entry("components"), do: [name: "Components"|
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
           ~w(info warning danger success accent muted neutral long_text)a},
          {ThreadlinePhoenixWeb.Storybook.Components.Display.AlertStory,
           "components/display/alert.story.exs", :alert,
           ~w(info warning success error long_text)a},
          {ThreadlinePhoenixWeb.Storybook.Components.Display.DividerStory,
           "components/display/divider.story.exs", :divider, ~w(default labeled_context)a},
          {ThreadlinePhoenixWeb.Storybook.Components.Display.SpinnerStory,
           "components/display/spinner.story.exs", :spinner, ~w(default status_context)a},
          {ThreadlinePhoenixWeb.Storybook.Components.Display.AvatarStory,
           "components/display/avatar.story.exs", :avatar, ~w(default descriptive_alt)a},
          {ThreadlinePhoenixWeb.Storybook.Components.Display.CardStory,
           "components/display/card.story.exs", :card, ~w(title_body with_actions warning)a},
          {ThreadlinePhoenixWeb.Storybook.Components.Display.StackStory,
           "components/display/stack.story.exs", :stack, ~w(stack section inline tight)a},
          {ThreadlinePhoenixWeb.Storybook.Components.Display.ClusterStory,
           "components/display/cluster.story.exs", :cluster,
           ~w(start between end wrapping_long_content)a},
          {ThreadlinePhoenixWeb.Storybook.Components.Display.StatTileStory,
           "components/display/stat_tile.story.exs", :stat_tile, ~w(zero one many long_label)a},
          {ThreadlinePhoenixWeb.Storybook.Components.Display.RefStory,
           "components/display/ref.story.exs", :ref, ~w(ordinary long_id non_ascii null_value)a},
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
          {"kv", "Key Value", 10},
          {"code_block", "Code Block", 11}
        ] do
      assert display_index =~ "entry(\"#{slug}\"), do: [name: \"#{label}\", index: #{index}]"
    end

    badge_source = story_file!("components/display/badge.story.exs")
    assert badge_source =~ "Fixtures.sample(\"long_string\")"
    assert badge_source =~ "Fixtures.sample(\"non_ascii\")"

    alert_source = story_file!("components/display/alert.story.exs")
    assert alert_source =~ "role=alert"
    assert alert_source =~ "Fixtures.sample(\"long_string\")"
    assert alert_source =~ "Fixtures.sample(\"non_ascii\")"

    display_component_source =
      File.read!("../../lib/threadline/operator_surface/ui/display.ex")

    assert display_component_source =~ ~s|role="alert"|

    spinner_source = story_file!("components/display/spinner.story.exs")
    assert spinner_source =~ ~s|role="status" aria-live="polite"|
    assert spinner_source =~ "Loading audit changes"
    assert spinner_source =~ ~s|"aria-hidden": "true"|

    avatar_source = story_file!("components/display/avatar.story.exs")
    assert avatar_source =~ "data:image/svg+xml,%3Csvg"
    assert avatar_source =~ "Support operator avatar placeholder"

    display_styles =
      File.read!("../../lib/threadline/operator_surface/style/06_layout_primitives.css")

    assert display_styles =~ ".tl-spinner"
    assert display_styles =~ "width: var(--tl-space-4)"
    assert display_styles =~ ".tl-avatar"
    assert display_styles =~ "width: var(--tl-space-10)"

    card_source = story_file!("components/display/card.story.exs")

    for slot <- ~w(title meta actions) do
      assert card_source =~ "<:#{slot}>"
    end

    assert card_source =~ "Threadline.OperatorSurface.UI.Actions.button"

    stat_tile_source = story_file!("components/display/stat_tile.story.exs")
    assert stat_tile_source =~ "Fixtures.sample(\"zero_count\").count"
    assert stat_tile_source =~ "Fixtures.operations_exports(:ordinary).jobs_count"
    assert stat_tile_source =~ "Fixtures.operations_exports(:many).jobs_count"
    assert stat_tile_source =~ "Fixtures.sample(\"long_string\")"
    assert stat_tile_source =~ "they do not read the host database"

    ref_source = story_file!("components/display/ref.story.exs")
    assert ref_source =~ "Fixtures.sample(\"long_id\")"
    assert ref_source =~ "Fixtures.sample(\"non_ascii\")"
    assert ref_source =~ "null_fields.previous"
    assert ref_source =~ "Copy long Audit Change reference"

    kv_source = story_file!("components/display/kv.story.exs")
    assert kv_source =~ "null_fields.current"
    assert kv_source =~ "Captured at (UTC)"
    assert kv_source =~ "timezone.local"
    assert kv_source =~ "Fixtures.sample(\"long_string\")"
    assert kv_source =~ "Fixtures.sample(\"non_ascii\")"
    assert kv_source =~ "they do not read host records"

    code_block_source = story_file!("components/display/code_block.story.exs")
    assert code_block_source =~ "Fixtures.sample(\"long_string\")"
    assert code_block_source =~ "Fixtures.sample(\"non_ascii\")"
    assert code_block_source =~ "null_fields.current"
    assert code_block_source =~ "&#123;\\\"audit_action\\\""
    assert code_block_source =~ "&#123;\\\"previous\\\":null"
    assert code_block_source =~ "It does not execute or fetch the represented data"
  end

  test "Phase260 Page component stories own their production renderers and variations" do
    for {story, path, function, variation_ids} <- [
          {ThreadlinePhoenixWeb.Storybook.Components.Page.PageHeaderStory,
           "components/page/page_header.story.exs", :page_header,
           ~w(title_only with_actions long_title)a},
          {ThreadlinePhoenixWeb.Storybook.Components.Page.PagerStory,
           "components/page/pager.story.exs", :pager,
           ~w(zero one many older_boundary newer_boundary)a},
          {ThreadlinePhoenixWeb.Storybook.Components.Page.ToolbarStory,
           "components/page/toolbar.story.exs", :toolbar, ~w(ordinary disabled long_content)a},
          {ThreadlinePhoenixWeb.Storybook.Components.Page.DetailHeaderStory,
           "components/page/detail_header.story.exs", :detail_header,
           ~w(ordinary metadata with_actions long_reference)a},
          {ThreadlinePhoenixWeb.Storybook.Components.Page.TabsStory,
           "components/page/tabs.story.exs", :tabs, ~w(default alternate_selected long_labels)a},
          {ThreadlinePhoenixWeb.Storybook.Components.Page.SegmentedControlStory,
           "components/page/segmented_control.story.exs", :segmented_control,
           ~w(default alternate_selected long_labels)a}
        ] do
      optional_variations =
        case function do
          :pager -> ~w(actor_single_page)a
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
          {"pager", "Pager", 1},
          {"toolbar", "Toolbar", 2},
          {"detail_header", "Detail Header", 3},
          {"tabs", "Tabs", 4},
          {"segmented_control", "Segmented Control", 5}
        ] do
      assert page_index =~ "entry(\"#{slug}\"), do: [name: \"#{label}\", index: #{index}]"
    end

    page_header_source = story_file!("components/page/page_header.story.exs")
    assert page_header_source =~ "Fixtures.sample(\"long_string\")"
    assert page_header_source =~ "Threadline.OperatorSurface.UI.Actions.button"

    pager_source = story_file!("components/page/pager.story.exs")
    assert pager_source =~ "Fixtures.sample(\"zero_count\")"
    assert pager_source =~ "Fixtures.sample(\"pagination_boundary\")"
    assert pager_source =~ "Fixtures.acme_4521_transaction().changes"
    assert pager_source =~ "older_boundary"
    assert pager_source =~ "newer_boundary"
    normalized_pager_source = Regex.replace(~r/\s+/, pager_source, " ")
    assert normalized_pager_source =~ "do not update a mounted query"

    toolbar_source = story_file!("components/page/toolbar.story.exs")
    assert toolbar_source =~ "Fixtures.sample(\"disabled\")"
    assert toolbar_source =~ "Fixtures.sample(\"long_string\")"
    assert toolbar_source =~ "disabled>Apply filters"
    assert toolbar_source =~ "static toolbar does not submit filters or query host records"

    detail_header_source = story_file!("components/page/detail_header.story.exs")
    assert detail_header_source =~ "Fixtures.sample(\"long_id\")"
    assert detail_header_source =~ "Copy Audit Transaction reference"
    assert detail_header_source =~ "metadata"
    normalized_detail_header_source = Regex.replace(~r/\s+/, detail_header_source, " ")
    assert normalized_detail_header_source =~ "clipboard content from a mounted record"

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
    assert segmented_source =~ "Dark"
    assert segmented_source =~ "Light"
    assert segmented_source =~ "System"
    assert segmented_source =~ "Follow the system setting"
    refute segmented_source =~ "phx-click=\""

    for {source, expected_ids} <- [
          {tabs_source,
           ~w(storybook-tab-action storybook-tab-change storybook-tab-actor storybook-tab-action-alternate storybook-tab-change-alternate storybook-tab-actor-alternate storybook-tab-action-long storybook-tab-change-long storybook-tab-actor-long)},
          {segmented_source,
           ~w(Theme support Use a dark theme Use a light theme Follow the system setting)}
        ] do
      assert Enum.all?(expected_ids, &String.contains?(source, &1))
    end
  end

  test "Phase260 Form Label and Help stories own their renderers and native relationships" do
    for {story, path, function, variation_ids} <- [
          {ThreadlinePhoenixWeb.Storybook.Components.Forms.LabelStory,
           "components/forms/label.story.exs", :label, ~w(ordinary long_text non_ascii)a},
          {ThreadlinePhoenixWeb.Storybook.Components.Forms.HelpStory,
           "components/forms/help.story.exs", :help, ~w(ordinary long_text non_ascii)a}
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
    assert label_source =~ "Fixtures.sample(\"long_string\")"
    assert label_source =~ "Fixtures.sample(\"non_ascii\")"

    help_source = story_file!("components/forms/help.story.exs")
    assert help_source =~ "aria-describedby="
    assert help_source =~ "help-story-single-ordinary"
    assert help_source =~ "Fixtures.sample(\"long_string\")"
    assert help_source =~ "Fixtures.sample(\"non_ascii\")"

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
           "components/forms/error.story.exs", :error, ~w(ordinary long_error)a},
          {ThreadlinePhoenixWeb.Storybook.Components.Forms.InputStory,
           "components/forms/input.story.exs", :input,
           ~w(text checkbox select textarea disabled long_value)a},
          {ThreadlinePhoenixWeb.Storybook.Components.Forms.FieldStory,
           "components/forms/field.story.exs", :field,
           ~w(ordinary with_help invalid disabled empty_value)a}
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
    assert forms_index =~ "entry(\"input\"), do: [name: \"Input\", index: 3]"
    assert forms_index =~ "entry(\"field\"), do: [name: \"Field\", index: 4]"

    error_source = story_file!("components/forms/error.story.exs")
    assert error_source =~ "Fixtures.component_assigns(\"forms\").error"
    assert error_source =~ "Fixtures.sample(\"long_string\")"

    input_source = story_file!("components/forms/input.story.exs")

    for fixture <- ~w(field checkbox select textarea disabled long_string) do
      assert input_source =~ fixture
    end

    field_source = story_file!("components/forms/field.story.exs")

    for fixture <- ~w(field help error disabled empty_value aria-describedby) do
      assert field_source =~ fixture
    end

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
    assert error_summary =~ "Fixtures.sample(\"long_string\")"

    field_group = story_file!("components/forms/field_group.story.exs")
    assert field_group =~ "Fixtures.component_assigns(\"forms\").checkbox"
    assert field_group =~ "Fixtures.sample(\"long_string\")"

    radio = story_file!("components/forms/radio.story.exs")
    assert radio =~ "disabled: true"
    assert radio =~ "Fixtures.sample(\"non_ascii\")"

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
    [doc] = Regex.run(~r/def doc do\s+"""(.*?)"""/s, source, capture: :all_but_first)

    links =
      Regex.scan(~r/\]\((\/dev\/storybook\/components\/(?:actions|display|page)\/[^)]+)\)/, doc)
      |> Enum.map(&List.last/1)
      |> Enum.sort()

    expected_links =
      for category <- ~w(actions display page),
          story <- Path.wildcard(Path.join("storybook/components/#{category}", "*.story.exs")) do
        story
        |> String.replace_prefix("storybook", "/dev/storybook")
        |> String.replace_suffix(".story.exs", "")
      end
      |> Enum.sort()

    assert links == expected_links
    assert length(links) == 21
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

  test "Foundation and form stories keep notes in native docs and real samples in previews" do
    stories = [
      {"foundations/index.story.exs", "Foundation rules",
       ["<UI.Page.page_header", "<UI.Display.alert"]}
    ]

    for {path, purpose, samples} <- stories do
      source = story_file!(path)
      [doc] = Regex.run(~r/def doc do\s+"""(.*?)"""\s+end/s, source, capture: :all_but_first)
      [template] = Regex.run(~r/~H"""(.*?)"""/s, source, capture: :all_but_first)

      assert doc =~ purpose,
             "#{path} must place its section purpose in native Storybook documentation"

      assert doc =~ "fixture provenance"
      assert doc =~ "static examples"
      assert source =~ "threadline_preview"

      refute template =~ "preview_section",
             "#{path} must not render Storybook notes as product UI"

      for sample <- samples do
        assert template =~ sample, "#{path} must retain the actual production sample #{sample}"
      end
    end

    form_guide = story_file!("components/guides/forms.story.exs")

    [form_doc] =
      Regex.run(~r/def doc do\s+"""(.*?)"""\s+end/s, form_guide, capture: :all_but_first)

    assert form_doc =~ "Form component guide"
    assert form_doc =~ "Storybook documentation only."
    assert form_doc =~ "fixture provenance"
    assert form_doc =~ "static component examples do not submit or validate host form data"

    for component <-
          ~w(label help error input field error_summary field_group radio switch combobox) do
      assert form_doc =~ "/dev/storybook/components/forms/#{component}"
    end

    assert form_guide =~ ~s|~H"<div></div>"|
    refute form_guide =~ "threadline_preview"
    refute form_guide =~ "<UI.Form."
    refute form_guide =~ "preview_section"
  end

  test "Foundations links focused owners and explains internal helpers in native documentation" do
    source = story_file!("foundations/index.story.exs")
    [doc] = Regex.run(~r/def doc do\s+"""(.*?)"""\s+end/s, source, capture: :all_but_first)
    [template] = Regex.run(~r/~H"""(.*?)"""/s, source, capture: :all_but_first)

    for href <- [
          "/dev/storybook/components/display/badge",
          "/dev/storybook/components/display/alert",
          "/dev/storybook/components/display/ref",
          "/dev/storybook/components/display/kv",
          "/dev/storybook/components/display/code_block"
        ] do
      assert doc =~ href, "Foundation guidance must link directly to #{href}"
    end

    assert doc =~ "UI.Display.full_value/1"
    assert doc =~ "UI.Display.value/1"
    assert doc =~ "UI.Page.shell/1"
    assert doc =~ "does not read active host settings"
    assert template =~ "theme=\"dark\""
    assert template =~ "theme=\"light\""
    assert template =~ "foundation-body-sample"
    assert template =~ "Threadline.OperatorSurface.UI.Display.badge/1"
    refute template =~ "UI.Display.full_value"
    refute template =~ "UI.Display.value"
  end

  test "Disclosures is native overlay guidance with one focused owner per link" do
    source = story_file!("components/guides/overlays.story.exs")
    doc = ThreadlinePhoenixWeb.Storybook.Components.Guides.OverlaysStory.doc()
    [template] = Regex.run(~r/~H"""(.*?)"""/s, source, capture: :all_but_first)

    assert doc =~ "Overlay component directory"
    assert doc =~ "Storybook documentation only."
    assert doc =~ "deterministic Storybook content"
    assert doc =~ "do not establish"
    assert template =~ "<div></div>"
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
        |> Enum.map(fn [function] -> {function <> "/1", path} end)
      end)
      |> Enum.group_by(&elem(&1, 0), &elem(&1, 1))

    for {function, caller} <- calls do
      case function do
        "UI.Display.value/1" ->
          assert caller == "storybook/screens/transactions/acme_4521_excerpt.story.exs"
          assert story_sources[caller] =~ "<UI.Display.value"

        _ ->
          owners = Map.get(owner_index, function, [])

          assert owners != [],
                 "#{function} rendered by #{caller} needs a focused component story owner"

          if function == "UI.Data.data_state/1" do
            assert length(owners) == 7,
                   "each production reason for #{function} must have its own state story"
          else
            assert length(owners) == 1,
                   "#{function} must have exactly one focused component owner, got #{inspect(owners)}"
          end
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

  test "Phase260 semantic state entries are independent and the state page is native guidance" do
    for {story, path, ids} <- [
          {ThreadlinePhoenixWeb.Storybook.States.LoadingStory, "states/loading.story.exs",
           ~w(loading)a},
          {ThreadlinePhoenixWeb.Storybook.States.FallbackStory, "states/fallback.story.exs",
           ~w(unknown_reason)a}
        ] do
      assert_component_story_contract!(
        story,
        path,
        Threadline.OperatorSurface.UI.Data,
        :data_state,
        ids,
        "Data",
        true
      )
    end

    states_index = story_file!("states/_.index.exs")

    for {slug, label} <- [
          {"loading", "Loading"},
          {"no_data", "No Data"},
          {"permission", "Permission"},
          {"unavailable", "Unavailable"},
          {"redacted", "Redacted"},
          {"pruned", "Pruned"},
          {"fallback", "Fallback Error"}
        ] do
      assert states_index =~ "entry(\"#{slug}\"), do: [name: \"#{label}\""
    end

    guide = story_file!("states/data_state.story.exs")
    refute guide =~ "threadline_preview"
    refute guide =~ "<UI."
    assert guide =~ "UI.Data.data_state/1"

    for owner <- [
          "/dev/storybook/states/loading",
          "/dev/storybook/states/no_data",
          "/dev/storybook/states/permission",
          "/dev/storybook/states/unavailable",
          "/dev/storybook/states/redacted",
          "/dev/storybook/states/pruned",
          "/dev/storybook/states/fallback",
          "/dev/storybook/components/data/empty_state",
          "/dev/storybook/components/data/error_state",
          "/dev/storybook/components/data/stale_banner",
          "/dev/storybook/components/display/kv",
          "/dev/storybook/components/page/pager",
          "/dev/storybook/components/data/data_table"
        ] do
      assert guide =~ owner, "state guide must link the independent owner #{owner}"
    end

    loading = apply(ThreadlinePhoenixWeb.Storybook.States.LoadingStory, :variations, [])
    assert hd(loading).attributes.id == "loading-story-single-loading"
    assert hd(loading).attributes.reason == :loading

    fallback = apply(ThreadlinePhoenixWeb.Storybook.States.FallbackStory, :variations, [])
    assert hd(fallback).attributes.id == "fallback-story-single-unknown-reason"
    assert hd(fallback).attributes.reason == :unknown

    browser_owner = File.read!(Path.expand("../../e2e/tests/operator-storybook.spec.ts", __DIR__))
    assert browser_owner =~ "/dev/storybook/states/loading"
    assert browser_owner =~ "/dev/storybook/states/fallback"
    assert browser_owner =~ "loading-story-single-loading"
    assert browser_owner =~ "fallback-story-single-unknown-reason"

    focused_paths = browser_owner

    [receipt_sources] =
      Regex.run(~r/const phase260SourcePaths = \[(.*?)\];/s, browser_owner,
        capture: :all_but_first
      )

    for route <- [
          "/dev/storybook/states/data_state",
          "/dev/storybook/states/loading",
          "/dev/storybook/states/fallback"
        ] do
      assert focused_paths =~ route
    end

    assert receipt_sources =~ "storybookContentSourcePaths"
  end

  test "Phase260 Toast and Reconnect Banner stories own their production renderers" do
    assert_component_story_contract!(
      ThreadlinePhoenixWeb.Storybook.Components.Overlays.ToastStory,
      "components/overlays/toast.story.exs",
      Threadline.OperatorSurface.UI.Overlay,
      :toast,
      ~w(info warning error long_message)a,
      "Overlay",
      true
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
    assert toast =~ "Fixtures.sample(\"stale\")"
    assert toast =~ "Fixtures.sample(\"long_string\")"

    assert toast =~
             "transform: translateZ(0); min-height: 20rem; width: min(360px, calc(100vw - var(--tl-space-8)));"

    assert toast =~ "max-width: min(360px, calc(100% - var(--tl-space-8)));"
    assert toast =~ "production viewport rule intact"
    assert toast =~ "local preview"

    reconnect = story_file!("components/overlays/reconnect_banner.story.exs")
    assert reconnect =~ "data-phx-main"
    assert reconnect =~ "phx-error"
    assert reconnect =~ "phx-loading"
    assert reconnect =~ "represent a LiveView socket state"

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
           ~w(closed open_preview long_content)a},
          {ThreadlinePhoenixWeb.Storybook.Components.Overlays.PopoverStory,
           "components/overlays/popover.story.exs", :popover,
           ~w(closed open_preview long_content)a},
          {ThreadlinePhoenixWeb.Storybook.Components.Overlays.DropdownStory,
           "components/overlays/dropdown.story.exs", :dropdown,
           ~w(closed open_preview long_content)a},
          {ThreadlinePhoenixWeb.Storybook.Components.Overlays.AccordionStory,
           "components/overlays/accordion.story.exs", :accordion,
           ~w(collapsed expanded long_title)a}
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
    assert tooltip =~ "always emits its tooltip node"
    assert tooltip =~ "Fixtures.sample(\"long_string\")"
    assert tooltip =~ "Fixtures.sample(\"non_ascii\")"

    popover = story_file!("components/overlays/popover.story.exs")
    assert popover =~ "starts closed"
    assert popover =~ "Fixtures.sample(\"long_string\")"
    assert popover =~ "Fixtures.sample(\"non_ascii\")"

    overlay_renderer =
      File.read!(
        Path.expand("../../../../lib/threadline/operator_surface/ui/overlay.ex", __DIR__)
      )

    assert overlay_renderer =~ "aria-controls={@id}"
    assert overlay_renderer =~ "aria-haspopup=\"dialog\""

    dropdown = story_file!("components/overlays/dropdown.story.exs")
    assert dropdown =~ "mounted Timeline"
    assert dropdown =~ ~s|role=\\"menuitem\\" aria-disabled=\\"true\\"|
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
      ~w(zero one many repeated_labels long_values mixed_severity)a,
      "Data",
      true
    )

    assert_component_story_contract!(
      ThreadlinePhoenixWeb.Storybook.Components.Data.DataPanelStory,
      "components/data/data_panel.story.exs",
      Threadline.OperatorSurface.UI.Data,
      :data_panel,
      ~w(populated loading empty error stale)a,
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

    assert table =~ ~s|def container, do: {:div, class: "tl-table-wrap"}|
    assert table =~ ~r/<.threadline_preview theme="dark">\s*<.psb-variation/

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
    assert Enum.map(repeated_rows, & &1.action) == List.duplicate("insert", 25)
    assert repeated_rows |> Enum.map(& &1.id) |> Enum.uniq() |> length() == 25

    assert Enum.all?(
             repeated_rows,
             &(&1.previous == "not supplied" and &1.current == "not supplied")
           )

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
      ~w(ordinary long_object_label)a,
      "Data",
      true
    )

    stale_banner = story_file!("components/data/stale_banner.story.exs")
    assert stale_banner =~ "Fixtures.sample(\"stale\")"
    assert stale_banner =~ "Fixtures.sample(\"long_string\")"
    assert stale_banner =~ "stale-banner-story-single-long-object-label"

    coverage_module = ThreadlinePhoenixWeb.Storybook.Components.Data.CoverageVerdictStory
    Code.ensure_loaded!(coverage_module)
    renderer = apply(coverage_module, :function, [])

    assert {:module, Threadline.OperatorSurface.Live.CoverageLive.Components} =
             :erlang.fun_info(renderer, :module)

    assert {:name, :coverage_verdict} = :erlang.fun_info(renderer, :name)
    assert {:arity, 1} = :erlang.fun_info(renderer, :arity)

    [variation] = apply(coverage_module, :variations, [])
    assert variation.id == :tracked_ready
    assert variation.description != ""
    assert variation.note != ""
    assert variation.attributes.schema == "public"
    assert variation.attributes.snapshot.covered_count == 3
    assert variation.attributes.snapshot.uncovered_count == 0
    assert variation.attributes.snapshot.expected_uncovered_count == 1

    coverage_verdict = story_file!("components/data/coverage_verdict.story.exs")
    assert coverage_verdict =~ "def function, do: &Components.coverage_verdict/1"
    assert coverage_verdict =~ "fixture.coverage-readiness-ordinary"
    assert coverage_verdict =~ "3 covered tables, 0 needing capture, and 1 expected gap"
    assert coverage_verdict =~ "threadline_preview theme=\"dark\""
    assert coverage_verdict =~ "PhoenixStorybook provides the"
    refute coverage_verdict =~ "route.coverage"

    data_index =
      catalog_source_file!(
        "catalog-path-examples-threadline-phoenix-storybook-components-data-index-exs"
      )

    assert data_index =~ ~s|entry("stale_banner"), do: [name: "Stale Banner"|
    assert data_index =~ ~s|entry("coverage_verdict"), do: [name: "Coverage Verdict"|
  end

  test "Empty, Error, and Loading State own direct Data component stories" do
    for {module, path, function, ids} <- [
          {
            ThreadlinePhoenixWeb.Storybook.Components.Data.EmptyStateStory,
            "components/data/empty_state.story.exs",
            :empty_state,
            ~w(empty_history filtered_results)a
          },
          {
            ThreadlinePhoenixWeb.Storybook.Components.Data.ErrorStateStory,
            "components/data/error_state.story.exs",
            :error_state,
            ~w(generic_error long_error)a
          },
          {
            ThreadlinePhoenixWeb.Storybook.Components.Data.LoadingStateStory,
            "components/data/loading_state.story.exs",
            :loading_state,
            ~w(ordinary long_label)a
          }
        ] do
      optional_variations =
        case function do
          :empty_state -> ~w(visible_scope outside_window)a
          :error_state -> ~w(invalid_actor_reference)a
          _ -> []
        end

      assert_component_story_contract!(
        module,
        path,
        Threadline.OperatorSurface.UI.Data,
        function,
        ids,
        "Data",
        true,
        optional_variations
      )
    end

    empty_state_variations =
      ThreadlinePhoenixWeb.Storybook.Components.Data.EmptyStateStory.variations()
      |> Map.new(&{&1.id, &1})

    empty_history = Map.fetch!(empty_state_variations, :empty_history)
    filtered_results = Map.fetch!(empty_state_variations, :filtered_results)

    assert empty_history.attributes.role == "status"
    assert Enum.any?(empty_history.slots, &String.contains?(&1, "No audit changes yet"))

    assert Enum.any?(
             filtered_results.slots,
             &String.contains?(&1, "No changes match these filters")
           )

    error_state_variations =
      ThreadlinePhoenixWeb.Storybook.Components.Data.ErrorStateStory.variations()
      |> Map.new(&{&1.id, &1})

    generic_error = Map.fetch!(error_state_variations, :generic_error)
    long_error = Map.fetch!(error_state_variations, :long_error)

    assert generic_error.slots |> Enum.join(" ") =~ "operator logs"

    assert long_error.slots |> Enum.join(" ") =~
             ThreadlinePhoenixWeb.Storybook.Fixtures.sample("long_string")

    [ordinary_loading, long_loading] =
      ThreadlinePhoenixWeb.Storybook.Components.Data.LoadingStateStory.variations()

    assert ordinary_loading.slots == []

    assert long_loading.slots |> Enum.join(" ") =~
             ThreadlinePhoenixWeb.Storybook.Fixtures.sample("long_string")

    data_index =
      catalog_source_file!(
        "catalog-path-examples-threadline-phoenix-storybook-components-data-index-exs"
      )

    assert data_index =~ ~s|entry("empty_state"), do: [name: "Empty State"|
    assert data_index =~ ~s|entry("error_state"), do: [name: "Error State"|
    assert data_index =~ ~s|entry("loading_state"), do: [name: "Loading State"|
  end

  test "No Data and Permission own focused typed-reason state stories" do
    assert_component_story_contract!(
      ThreadlinePhoenixWeb.Storybook.States.NoDataStory,
      "states/no_data.story.exs",
      Threadline.OperatorSurface.UI.Data,
      :data_state,
      ~w(filtered_results)a,
      "Data",
      true
    )

    [no_data] = ThreadlinePhoenixWeb.Storybook.States.NoDataStory.variations()
    assert no_data.attributes.reason == :no_data

    no_data_source = story_file!("states/no_data.story.exs")
    assert no_data_source =~ "reason: :no_data"
    assert no_data_source =~ "fixed no-data copy"
    refute no_data_source =~ "attributes: %{text:"

    assert_component_story_contract!(
      ThreadlinePhoenixWeb.Storybook.States.PermissionStory,
      "states/permission.story.exs",
      Threadline.OperatorSurface.UI.Data,
      :data_state,
      ~w(audit_read_required long_capability)a,
      "Data",
      true
    )

    [audit_read_required, long_capability] =
      ThreadlinePhoenixWeb.Storybook.States.PermissionStory.variations()

    assert audit_read_required.attributes.reason == :unauthorized
    assert audit_read_required.attributes.capability == "audit:read"
    assert long_capability.attributes.reason == :unauthorized
    assert String.length(long_capability.attributes.capability) > 24

    states_index = story_file!("states/_.index.exs")
    assert states_index =~ ~s|entry("no_data"), do: [name: "No Data"|
    assert states_index =~ ~s|entry("permission"), do: [name: "Permission"|
  end

  test "Unavailable, Redacted, and Pruned own distinct typed-reason stories" do
    for {module, path, ids} <- [
          {
            ThreadlinePhoenixWeb.Storybook.States.UnavailableStory,
            "states/unavailable.story.exs",
            ~w(source_down long_logs_label)a
          },
          {
            ThreadlinePhoenixWeb.Storybook.States.RedactedStory,
            "states/redacted.story.exs",
            ~w(redacted)a
          },
          {
            ThreadlinePhoenixWeb.Storybook.States.PrunedStory,
            "states/pruned.story.exs",
            ~w(pruned as_of_boundary)a
          }
        ] do
      assert_component_story_contract!(
        module,
        path,
        Threadline.OperatorSurface.UI.Data,
        :data_state,
        ids,
        "Data",
        true
      )
    end

    [source_down, long_logs_label] =
      ThreadlinePhoenixWeb.Storybook.States.UnavailableStory.variations()

    assert source_down.attributes.reason == :source_down
    assert source_down.attributes.logs_label == "operator logs"
    assert long_logs_label.attributes.reason == :source_down

    assert long_logs_label.attributes.logs_label =~
             ThreadlinePhoenixWeb.Storybook.Fixtures.sample("long_string")

    [redacted] = ThreadlinePhoenixWeb.Storybook.States.RedactedStory.variations()
    assert redacted.attributes.reason == :redacted

    [pruned, as_of_boundary] = ThreadlinePhoenixWeb.Storybook.States.PrunedStory.variations()
    assert pruned.attributes.reason == :pruned
    refute Map.has_key?(pruned.attributes, :as_of)
    assert as_of_boundary.attributes.as_of == "2026-06-01"

    production_data =
      File.read!(Path.expand("../../lib/threadline/operator_surface/ui/data.ex", File.cwd!()))

    for production_contract <- [
          "def data_state(%{reason: :no_data} = assigns)",
          "icon={:funnel}",
          "def data_state(%{reason: :unauthorized} = assigns)",
          "icon={:lock}",
          "def data_state(%{reason: :source_down} = assigns)",
          "icon={:cloud_off}",
          "def data_state(%{reason: :redacted} = assigns)",
          "icon={:eye_off}",
          "def data_state(%{reason: :pruned} = assigns)",
          "icon={:archive}"
        ] do
      assert production_data =~ production_contract
    end

    states_index = story_file!("states/_.index.exs")
    assert states_index =~ ~s|entry("unavailable"), do: [name: "Unavailable"|
    assert states_index =~ ~s|entry("redacted"), do: [name: "Redacted"|
    assert states_index =~ ~s|entry("pruned"), do: [name: "Pruned"|
  end

  test "Modal and Drawer keep Storybook documentation outside product compositions" do
    overlay_stories = [
      {
        ThreadlinePhoenixWeb.Storybook.Components.Overlays.ModalStory,
        :modal,
        "Destructive retention confirmation",
        "long_id audit reference from the Threadline sample fixtures",
        "The mounted retention route owns authorization and deletion.",
        "Review prune confirmation",
        [
          {:default, "modal-story-single-default-title", "modal-story-single-default-description",
           "storybook-prune-confirm",
           "Permanently remove audit records older than the configured retention window."},
          {:long_content, "modal-story-single-long-content-title",
           "modal-story-single-long-content-description", "storybook-prune-confirm-long",
           "Audit Transaction retained 147 Audit Changes"}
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
           "Audit Transaction retained 147 Audit Changes"}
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

      doc = apply(module, :doc, [])
      assert %PhoenixStorybook.Stories.Doc{} = doc
      assert doc.header =~ purpose
      assert doc.body =~ provenance
      assert doc.body =~ limitation

      template = apply(module, :template, [])
      assert template =~ "threadline_preview"
      assert template =~ trigger
      refute template =~ "preview_section"
      refute template =~ "focus"

      variations = apply(module, :variations, [])
      assert Enum.map(variations, & &1.id) == [:default, :long_content]

      all_slot_ids =
        for {variation, {variation_id, title_id, description_id, control_id, content}} <-
              Enum.zip(variations, variation_expectations),
            into: [] do
          assert variation.id == variation_id
          assert variation.description =~ if(variation_id == :default, do: "Open", else: "long")
          assert variation.note =~ "preview"
          assert variation.note =~ "mounted"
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
    assert modal_source =~ "keyboard"
    assert modal_source =~ "inert destructive"
    refute modal_source =~ "phx-submit"

    assert modal_source =~ "modal_template(:default, \"Review prune confirmation\")"

    assert String.contains?(
             modal_source,
             "JS.push(\"psb-assign\", value: %{variation_id: :" <>
               <<35>> <>
               "{variation_id}, show: true})"
           )

    assert length(Regex.scan(~r/JS\.push\(/, modal_source)) == 4

    assert length(
             Regex.scan(
               ~r/JS\.push\("psb-assign", value: %\{variation_id: :default, show: false\}\)/,
               modal_source
             )
           ) == 1

    assert modal_source =~ "variation_id: :long_content, show: false"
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
    [doc] = Regex.run(~r/def doc do\s+"""(.*?)"""\s+end/s, source, capture: :all_but_first)
    [render] = Regex.run(~r/~H"""(.*?)"""/s, source, capture: :all_but_first)

    assert doc =~ "Data Display component guide"

    assert doc =~
             "Fixture provenance: individual component stories use deterministic Storybook fixtures."

    assert doc =~ "Storybook documentation only."
    refute render =~ "threadline_preview"
    assert String.trim(render) == "<div></div>"
    refute render =~ "href=\"/dev/storybook/components/"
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
          String.ends_with?(reference["path"], ".story.exs")
      end)

    assert Enum.map(focused_references, & &1["path"]) |> Enum.sort() == focused_paths

    focused_story_ids = Enum.map(@focused_group_contracts, &elem(&1, 1))
    assert Enum.sort(focused_story_ids) == Enum.sort(@group_story_ids)

    registered_group_stories =
      Path.wildcard(Path.join(@storybook_root, "groups/*.story.exs"))
      |> Enum.sort()

    assert registered_group_stories ==
             Enum.map(@focused_group_contracts, fn {_, _, _, path, _, _, _, _} ->
               Path.join(@storybook_root, path)
             end)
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
      doc = apply(module, :doc, [])
      html = render_story(module)
      normalized_doc = Regex.replace(~r/\s+/, doc, " ")

      assert doc =~ "Fixture identity: `#{story_id}`"
      assert doc =~ "fixture key: `#{fixture_key}`"
      assert normalized_doc =~ "previously shown in both the Groups and Patterns"
      assert doc =~ "No mounted product route or operator job is claimed."
      assert html =~ preview_marker
      assert html =~ ~s|class="threadline-ui"|
      refute html =~ story_id
      refute html =~ "No mounted product route"
    end
  end

  test "Acme transaction excerpt keeps native documentation outside the product composition" do
    stories = [
      {
        ThreadlinePhoenixWeb.Storybook.Screens.Transactions.Acme4521ExcerptStory,
        "screens/transactions/acme_4521_excerpt.story.exs",
        "Acme #4521 transaction excerpt",
        ["route.transaction", "job.acme-4521-investigation", "fixture-manifest-ticket"],
        ["Transaction · populated ordinary fixture", "route.transaction", "proof-4521-db"],
        ["Acme #4521 Support investigation", "Audit Transaction", "walk-acme-4521-close"],
        []
      }
    ]

    for {module, path, purpose, documentation_markers, preview_annotations, product_markers,
         forbidden_preview_copy} <-
          stories do
      Code.ensure_loaded!(module)
      doc = apply(module, :doc, [])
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

  test "Phase261 Exports expose ordinary, empty, and loading as focused scene pages" do
    stories = [
      {
        "ordinary",
        ThreadlinePhoenixWeb.Storybook.Screens.Exports.OrdinaryStory,
        "ExportStatusLive.Components.job_history",
        ["scenario.acme-4521-investigation", "completed-job projection"],
        ["data-testid=\"export-jobs\"", "Completed"]
      },
      {
        "empty",
        ThreadlinePhoenixWeb.Storybook.Screens.Exports.EmptyStory,
        "UI.Data.empty_state",
        ["production empty-state renderer", "does not read host data"],
        ["No export jobs", "Start an export from Timeline"]
      },
      {
        "loading",
        ThreadlinePhoenixWeb.Storybook.Screens.Exports.LoadingStory,
        "UI.Data.data_state",
        ["production loading renderer", "does not issue a live query"],
        ["role=\"status\"", "Loading"]
      },
      {
        "error",
        ThreadlinePhoenixWeb.Storybook.Screens.Exports.ErrorStory,
        "UI.Data.error_state",
        ["does not indicate a live retry", "seeded failed-job record"],
        ["role=\"alert\"", "Export history could not be loaded"]
      },
      {
        "denied",
        ThreadlinePhoenixWeb.Storybook.Screens.Exports.DeniedStory,
        "UnsupportedView.unsupported_view",
        [
          "Unsupported.export_denied_descriptor/0",
          "does not establish that a host request was authorized or denied"
        ],
        ["Export access needed", "export_authorize_fn"]
      },
      {
        "partial",
        ThreadlinePhoenixWeb.Storybook.Screens.Exports.PartialStory,
        "ExportStatusLive.Components.job_history",
        ["file path and start time absent", "does not claim file availability"],
        ["data-testid=\"export-jobs\"", "Completed"]
      },
      {
        "zero",
        ThreadlinePhoenixWeb.Storybook.Screens.Exports.ZeroStory,
        "UI.Data.empty_state",
        ["separate zero-count review route", "production empty state"],
        ["No export jobs", "Start an export from Timeline"]
      },
      {
        "many",
        ThreadlinePhoenixWeb.Storybook.Screens.Exports.ManyStory,
        "ExportStatusLive.Components.job_history",
        ["five jobs across its existing readiness groups", "does not create export jobs"],
        ["Showing the most recent 5 export jobs", "Completed", "Queued", "Running", "Failed"]
      },
      {
        "long_text",
        ThreadlinePhoenixWeb.Storybook.Screens.Exports.LongTextStory,
        "ExportStatusLive.Components.job_history",
        ["shared `long_id` and `long_string` samples", "complete fixture values"],
        ["second reviewer."]
      }
    ]

    scenes = Enum.map(stories, &elem(&1, 0))

    operation_cases =
      Enum.map(ThreadlinePhoenixWeb.Storybook.Fixtures.operation_cases(), &Atom.to_string/1)

    assert scenes == operation_cases, "Exports must own every operation scene exactly once"

    for {scene, module, renderer, documentation_markers, content_markers} <- stories do
      source = story_file!("screens/exports/#{scene}.story.exs")
      assert source =~ "Fixtures.operations_exports(:#{scene})"
      assert source =~ renderer
      refute source =~ "Demo.Seed"
      refute source =~ "Repo."

      Code.ensure_loaded!(module)
      doc = apply(module, :doc, [])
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
        assert is_nil(job.started_at)
      end

      if scene == "zero" do
        assert fixture.jobs_count == 0
        assert fixture.job_groups == []
      end

      if scene == "many" do
        jobs = Enum.flat_map(fixture.job_groups, & &1.jobs)
        assert fixture.jobs_count == 5

        assert Enum.sort(Enum.map(jobs, & &1.status)) == [
                 "completed",
                 "failed",
                 "pending",
                 "queued",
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
        ["Retention preview", "Estimated AuditChange candidates", "Completed"],
        ["completed-small14-row record", "14-AuditChange preview projection"]
      },
      {
        "empty",
        ThreadlinePhoenixWeb.Storybook.Screens.Retention.EmptyStory,
        ["No retention runs"],
        ["no runs", "not a recorded run"]
      },
      {
        "loading",
        ThreadlinePhoenixWeb.Storybook.Screens.Retention.LoadingStory,
        ["Previewing retention estimates…", "role=\"status\""],
        ["loading state", "not a live request"]
      },
      {
        "error",
        ThreadlinePhoenixWeb.Storybook.Screens.Retention.ErrorStory,
        ["Retention preview is unavailable", "Retention history could not be loaded"],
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
        ["You do not have access to this audit data"],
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
          "No duration recorded",
          "No start time recorded",
          "No additional outcome details",
          "No completed run yet",
          "Not recorded",
          "Empty-transaction cleanup is disabled"
        ],
        [
          "one pending row",
          "no deletion count, duration, start time, or completion time recorded",
          "pending status and missing metadata visible",
          "no completed run yet",
          "static estimate",
          "not a partial SQL query result",
          "not a recorded outcome",
          "no SQL query, prune, schedule, refresh, or mutation"
        ]
      },
      {
        "zero",
        ThreadlinePhoenixWeb.Storybook.Screens.Retention.ZeroStory,
        ["Retention preview", "Estimated AuditChange candidates", "0", "No retention runs"],
        ["separate review route", "zero-count fixture", "zero preview candidates"]
      },
      {
        "many",
        ThreadlinePhoenixWeb.Storybook.Screens.Retention.ManyStory,
        ["Completed", "Failed", "18356", "1 run has no deletion count"],
        ["three history rows", "two completed runs", "one failed run"]
      },
      {
        "long_text",
        ThreadlinePhoenixWeb.Storybook.Screens.Retention.LongTextStory,
        ["Retention preview", "Estimated AuditChange candidates", "9999999999", long_id],
        ["complete", "long_id", "without abbreviation"]
      }
    ]

    scenes = Enum.map(stories, &elem(&1, 0))

    operation_cases =
      Enum.map(ThreadlinePhoenixWeb.Storybook.Fixtures.operation_cases(), &Atom.to_string/1)

    assert scenes == operation_cases, "Retention must own every operation scene exactly once"

    for {scene, module, content_markers, documentation_markers} <- stories do
      source = story_file!("screens/retention/#{scene}.story.exs")
      assert source =~ "Fixtures.operations_retention(:#{scene})"
      assert source =~ "Components.retention_preview"
      assert source =~ "Components.run_history"

      for field <-
            ~w(preview preview_state runs runs_count default_limit retention_summary retention_actions streamed table_id) do
        assert source =~ "@scene.#{field}"
      end

      refute source =~ "Repo."
      refute source =~ "Demo.Seed"
      refute source =~ "Pruner.trigger_if_target"

      Code.ensure_loaded!(module)
      doc = apply(module, :doc, [])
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

      assert html =~ ~s|class="threadline-ui"|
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
    assert partial.retention_summary.latest_completed == "No completed run yet"
    assert is_nil(partial.retention_summary.total_deleted)
    assert partial.preview.result.deleted_changes == 14
    assert partial.preview.policy.delete_empty_transactions == false
    [{_dom_id, partial_run}] = partial.runs
    assert partial_run.status == "pending"
    assert is_nil(partial_run.deleted_count)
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
    assert many.runs_count == 3
    assert many.retention_summary.total_deleted == 18_356
    assert many.retention_summary.missing_deletion_counts == 1
    assert many.retention_summary.failure_count == 1
    assert Enum.count(many.runs, fn {_dom_id, run} -> run.status == "completed" end) == 2
    assert Enum.count(many.runs, fn {_dom_id, run} -> run.status == "failed" end) == 1
    assert many.preview_state == :idle
    assert is_nil(many.preview)

    long_text = ThreadlinePhoenixWeb.Storybook.Fixtures.operations_retention(:long_text)
    assert long_text.runs_count == 1
    [{_dom_id, long_text_run}] = long_text.runs
    assert long_text_run.id == long_id
    assert long_text_run.deleted_count == 9_999_999_999
    assert long_text.retention_summary.total_deleted == 9_999_999_999
    assert long_text.preview.result.deleted_changes == 14
  end

  test "Phase261 Acme #4521 transaction excerpt preserves its seeded fixture and shared renderers" do
    fixture = ThreadlinePhoenixWeb.Storybook.Fixtures.acme_4521_transaction()

    assert fixture == %{
             ticket: "Acme #4521",
             audit_action: "ticket_replied_and_closed",
             actor: "closer@acme.example.com",
             correlation: "walk-acme-4521-close",
             changes: [
               %{
                 table: "ticket_replies",
                 operation: :insert,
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

    assert fixture == ThreadlinePhoenixWeb.Storybook.Fixtures.acme_4521_transaction()
    assert length(fixture.changes) == 2
    assert Enum.map(fixture.changes, & &1.operation) == [:insert, :update]
    assert Enum.flat_map(fixture.changes, & &1.fields) |> length() == 3

    default_theme_html = render_acme_4521_story(nil)
    assert default_theme_html =~ ~s|data-tl-theme="dark"|

    for theme <- ~w(dark light) do
      html = render_acme_4521_story(theme)
      assert html =~ ~s|data-tl-theme="#{theme}"|
      assert html =~ "Acme #4521 Support investigation"

      assert ThreadlinePhoenixWeb.Storybook.Screens.Transactions.Acme4521ExcerptStory.doc() =~
               "Fixture state: one populated ordinary excerpt"

      refute html =~ "populated ordinary fixture"
      assert html =~ "Audit Transaction"
      assert html =~ "Ticket"
      assert html =~ "Acme #4521"
      assert html =~ "Audit Action"
      assert html =~ "ticket_replied_and_closed"
      assert html =~ "Actor"
      assert html =~ "closer@acme.example.com"
      assert html =~ "Correlation"
      assert html =~ "walk-acme-4521-close"
      assert html =~ "Audit Changes"
      assert html =~ "INSERT"
      assert html =~ "UPDATE"
      assert html =~ "ticket_replies"
      assert html =~ "tickets"

      for value <- [
            "body",
            "internal_note_body",
            "status",
            "(absent)",
            "[REDACTED]",
            "open",
            "closed"
          ] do
        assert html =~ value, "missing selected ordinary value #{value} in #{theme} theme"
      end

      reply =
        Phoenix.HTML.safe_to_string(Phoenix.HTML.html_escape("Thanks — we're closing this out."))

      assert html =~ reply

      assert length(Regex.scan(~r/>Before</, html)) == 3
      assert length(Regex.scan(~r/>After</, html)) == 3
      assert html =~ "tl-change__op--insert"
      assert html =~ "tl-change__op--update"
      assert html =~ "tl-value--redacted"

      redacted_token =
        Regex.run(~r/<span class="tl-value tl-value--redacted"([^>]*)>\[REDACTED\]<\/span>/, html)

      assert redacted_token
      refute Enum.at(redacted_token, 1) =~ "title="
      refute html =~ "<details"

      ids = Regex.scan(~r/<[^>]+\bid="([^"]+)"/, html, capture: :all_but_first) |> List.flatten()

      assert length(ids) == length(Enum.uniq(ids)),
             "static compositions must retain unique document IDs"

      refute Regex.match?(~r/<form\b/i, html)
      refute Regex.match?(~r/<[^>]*\sphx-(?:submit|click)=/i, html)
      refute Regex.match?(~r/<a\b[^>]*\s(?:href|navigate|patch)=/i, html)
      refute html =~ "Copied"

      copy_values =
        Regex.scan(~r/\bdata-tl-copy="([^"]+)"/, html, capture: :all_but_first) |> List.flatten()

      assert copy_values != []
      assert Enum.all?(copy_values, &(&1 == "walk-acme-4521-close"))
    end

    story_source = story_file!("screens/transactions/acme_4521_excerpt.story.exs")
    assert story_source =~ ~s|copy_label="Copy correlation id"|

    for marker <- [
          "job.acme-4521-investigation",
          "scenario.acme-4521-investigation",
          "route.transaction",
          "fixture-manifest-ticket",
          "fixture-manifest-correlation",
          "fixture-seed-action",
          "proof-4521-db",
          "proof-4521-action",
          "source-transaction-4",
          "source-txn-state-populated",
          "proof-txn-state-populated",
          "source-txn-state-identity",
          "proof-txn-state-identity",
          "Transaction and reply IDs are resolved at runtime and are omitted here; the canonical correlation is the stable reference shown.",
          "no route, authorization, query, database, clipboard,",
          "focus or mutation behavior, and no human comprehension",
          "Audience:",
          "authenticated, read-only, organization-scoped support"
        ] do
      assert story_source =~ marker,
             "missing required static Storybook documentation marker #{marker}"
    end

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

      scene_names =
        Enum.map(ThreadlinePhoenixWeb.Storybook.Fixtures.operation_cases(), &Atom.to_string/1)

      assert length(scene_names) == 9

      for scene <- scene_names do
        scene_key = String.replace(scene, "_", "-")
        story_path = "screens/#{screen_folder}/#{scene}.story.exs"
        expected_locator = "Fixtures.#{fixture_function}(:#{scene})"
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
          String.starts_with?(
            reference["path"],
            "examples/threadline_phoenix/storybook/screens/#{screen_folder}/"
          ) and String.ends_with?(reference["path"], ".story.exs")
        end)
        |> Enum.map(& &1["path"])
        |> Enum.uniq()

      assert length(screen_story_paths) == 9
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

    story_path = "screens/transactions/acme_4521_excerpt.story.exs"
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
    assert story_source =~ surface["routeId"]
    assert story_source =~ surface["jobId"]
    assert surface["jobId"] == "job.acme-4521-investigation"
    assert surface["journeyOrder"] == 2
    assert Enum.any?(surface["sourceRefs"], &(&1["path"] == resource_reference["path"]))

    scenario =
      Enum.find(inventory["scenarios"], &(&1["id"] == "scenario.acme-4521-investigation"))

    assert scenario["jobId"] == surface["jobId"]
    assert scenario["selection"]["routeIds"] |> Enum.at(2) == surface["routeId"]
    assert story_source =~ scenario["id"]

    scenario_story_reference =
      Enum.find(scenario["sourceRefs"], &(&1["id"] == "scenario-4521-story-excerpt"))

    assert scenario_story_reference["path"] == resource_reference["path"]
    assert scenario_story_reference["locator"] == resource_reference["locator"]

    for proof <- surface["uiCoverage"]["populated"]["proofRefIds"],
        do: assert(story_source =~ proof)
  end

  test "Phase261 Coverage tracked-ready screen keeps notes native and the preview product-only" do
    story_path = "screens/coverage/tracked_ready.story.exs"
    story_source = story_file!(story_path)
    fixture_source = File.read!("lib/threadline_phoenix_web/storybook/fixtures.ex")

    component_source =
      File.read!("../../lib/threadline/operator_surface/live/coverage_live/components.ex")

    live_source = File.read!("../../lib/threadline/operator_surface/live/coverage_live.ex")

    assert story_source =~ "Components.coverage_verdict"
    assert live_source =~ "Components.coverage_verdict"
    assert live_source =~ "Components.empty_snapshot?"
    assert component_source =~ "def coverage_verdict(assigns)"
    assert component_source =~ "def empty_snapshot?(%Snapshot{"
    assert fixture_source =~ "def operations_coverage_readiness do"
    assert fixture_source =~ "fixture.coverage-readiness-ordinary"
    assert fixture_source =~ "represented_state: \"tracked-ready\""

    for marker <- [
          "route.coverage",
          "job.operator-coverage-readiness",
          "tl-coverage-readiness-story",
          "schema selection",
          "authorization",
          "database reads",
          "refresh",
          "remediation",
          "schema_migrations",
          "database migration history"
        ] do
      assert story_source =~ marker,
             "missing Coverage story boundary or identity marker #{marker}"
    end

    refute story_source =~ "Repo."
    refute story_source =~ "Threadline.Health.trigger_coverage"

    module = ThreadlinePhoenixWeb.Storybook.Screens.Coverage.TrackedReadyStory
    Code.ensure_loaded!(module)

    doc = apply(module, :doc, []) |> String.trim()

    summary =
      "Review audit readiness for `/coverage` (`route.coverage`) / `job.operator-coverage-readiness` with `fixture.coverage-readiness-ordinary`; this is static, not a host DB read."

    assert String.starts_with?(doc, summary)

    for marker <- [
          "tracked-ready",
          "three covered tables",
          "schema_migrations",
          "database migration history",
          "The mounted `/coverage` route owns schema selection, authorization, database reads, refresh and remediation."
        ] do
      assert doc =~ marker, "missing native Coverage documentation marker #{marker}"
    end

    html =
      Phoenix.LiveViewTest.render_component(
        fn assigns -> apply(module, :render, [assigns]) end,
        %{}
      )

    refute html =~ summary
    refute html =~ "Static table audit readiness example"
    refute html =~ "Audit readiness for public tables"
    refute html =~ "See which tables record changes and what needs attention."
    refute html =~ "Route and job references"
    refute html =~ "Example fixture and state"
    refute html =~ "The one expected gap here is"
    refute html =~ "This supplied static fixture is not evidence that the reviewed host is ready."
    assert html =~ "mix threadline.verify_coverage"

    story_markup = Regex.replace(~r/<style\b[^>]*>.*?<\/style>/s, html, "")
    assert length(Regex.scan(~r/<h2\b/, story_markup)) == 1

    refute Regex.match?(
             ~r/<(?:form|button|a|input|select|textarea)\b|\sphx-(?:submit|click|change|blur|focus|hook)=/i,
             story_markup
           )

    verdict_regex =
      ~r/<section\b(?=[^>]*class="[^"]*tl-coverage-verdict)(?=[^>]*aria-label="Selected schema readiness")[^>]*>.*?<\/section>/s

    assert length(Regex.scan(verdict_regex, html)) == 1
    [verdict] = Regex.run(verdict_regex, html)
    assert verdict =~ "tl-coverage-verdict--tracked-ready"
    assert verdict =~ "Ready for tracked tables in public: 3 covered, 1 expected gaps excluded."

    for {label, count} <- [{"Covered", 3}, {"Needs capture", 0}, {"Expected gaps", 1}] do
      assert verdict =~ "<dt>#{label}</dt>"
      assert verdict =~ "<dd>#{count}</dd>"
    end

    refute Regex.match?(
             ~r/<(?:form|button|a|input|select|textarea)\b|\sphx-(?:submit|click|change|blur|focus|hook)=/i,
             verdict
           )

    static_verdict_is_valid? = fn content ->
      String.contains?(
        content,
        "Ready for tracked tables in public: 3 covered, 1 expected gaps excluded."
      ) and
        String.contains?(content, "<dt>Covered</dt>") and
        String.contains?(content, "<dd>3</dd>") and
        String.contains?(content, "<dt>Needs capture</dt>") and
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

  test "Phase261 Acme investigation flow documents canonical owners without simulating mounted behavior" do
    story_path = "user_flows/acme_4521_investigation.story.exs"
    story_source = story_file!(story_path)
    browser_source = File.read!("e2e/tests/operator-storybook.spec.ts")
    story = ThreadlinePhoenixWeb.Storybook.UserFlows.Acme4521InvestigationStory
    doc = story.doc()

    assert doc =~ "Storybook documentation only."

    assert doc =~
             "Audience: authenticated, read-only, organization-scoped Acme support investigator"

    assert doc =~ "closer@acme.example.com"
    assert doc =~ "walk-acme-4521-close"
    assert doc =~ "/dev/storybook/screens/transactions/acme_4521_excerpt"

    [transaction_link_target] =
      Regex.run(
        ~r/\[Acme #4521 transaction\s+excerpt\]\(([^)]+)\)/,
        doc,
        capture: :all_but_first
      )

    assert transaction_link_target ==
             catalog_story_route!("catalog-transaction-screen-acme-4521-excerpt")

    route_order = [
      "route.home",
      "route.timeline",
      "route.transaction",
      "route.drawer",
      "route.row"
    ]

    assert Enum.map(route_order, &(:binary.match(doc, &1) |> elem(0))) ==
             Enum.sort(Enum.map(route_order, &(:binary.match(doc, &1) |> elem(0))))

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
      assert doc =~ fixture_id
    end

    for proof_id <- [
          "proof-4521-db",
          "proof-4521-action",
          "proof-4521-return",
          "proof-4521-correlation"
        ] do
      assert Enum.any?(scenario["proofRefs"], &(&1["id"] == proof_id))
      assert doc =~ proof_id
    end

    resource_reference =
      Enum.find(catalog["sourceRefs"], &(&1["id"] == "catalog-acme-4521-investigation-flow"))

    scenario_reference =
      Enum.find(scenario["sourceRefs"], &(&1["id"] == "scenario-4521-story-flow"))

    assert resource_reference["path"] == "examples/threadline_phoenix/storybook/#{story_path}"
    assert scenario_reference["path"] == resource_reference["path"]
    assert scenario_reference["locator"] == resource_reference["locator"]
    assert story_source =~ resource_reference["locator"]
    assert doc =~ "Home, Timeline, the History drawer, and Row history are mounted-only"
    assert doc =~ "not new test or capture receipts"

    assert browser_source =~
             ~s|[storybookRouteForSourceRef("catalog-acme-4521-investigation-flow")]: {|

    for marker <- [
          "purpose: \"Acme #4521 Support Investigation\"",
          "provenance: \"scenario.acme-4521-investigation\"",
          "limitation: \"This static story performs no navigation, authorization, database read, refresh, download, focus management, or mutation.\""
        ] do
      assert browser_source =~ marker
    end

    html = render_story(story)
    refute html =~ "threadline-preview"
    refute html =~ "tl-"

    screens_index = ThreadlinePhoenixWeb.Storybook.ScreensIndex
    flows_index = ThreadlinePhoenixWeb.Storybook.UserFlowsIndex
    assert screens_index.folder_name() == "Screens"
    assert screens_index.folder_index() == 4
    assert flows_index.folder_name() == "User Flows"
    assert flows_index.folder_index() == 5
    assert flows_index.folder_open?()
  end

  defp render_acme_4521_story(theme) do
    module = ThreadlinePhoenixWeb.Storybook.Screens.Transactions.Acme4521ExcerptStory
    Code.ensure_loaded!(module)

    Phoenix.LiveViewTest.render_component(
      fn assigns -> apply(module, :render, [assigns]) end,
      %{theme: theme}
    )
  end

  test "Phase266 Redaction ordinary story renders production inspection from a deterministic fixture" do
    story_path = "screens/redaction/ordinary.story.exs"

    assert File.regular?(Path.join(@storybook_root, story_path)),
           "expected the curated ordinary Redaction story at #{story_path}"

    story_source = story_file!(story_path)
    story = ThreadlinePhoenixWeb.Storybook.Screens.Redaction.OrdinaryStory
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
    assert_storybook_root_theme!(html)
    open_details = assert_policy_details_open!(html)
    assert length(open_details) == 2
    assert_static_preview_controls_neutralized!(html, 4)

    assert Enum.all?(policy_detail_tags(default_inspection_html), &(!policy_detail_open?(&1)))
    assert html =~ "Drift detected (0)"
    assert html =~ "No redaction drift detected."
    assert html =~ "Could not inspect (0)"
    assert html =~ "All configured tables introspected."
    assert html =~ "Config matches deployed (2)"

    assert html =~
             "Configured: host application policy. Deployed: current database trigger definition."

    assert html =~
             "This inspection compares current deployed trigger definitions only. It does not establish whether historical audit rows or downstream exports were redacted."

    assert html =~ "delivery_attempts"
    assert html =~ "delivery_stops"
    assert html =~ "recipient_email"
    assert html =~ "[REDACTED]"
    assert length(Regex.scan(~r/data-testid="policy-section"/, html)) == 3
    assert length(Regex.scan(~r/class="tl-policy__row(?:\s|--)/, html)) == 2
    assert length(Regex.scan(~r/Check coverage/, html)) == 1
    assert length(Regex.scan(~r/View activity/, html)) == 2
    refute html =~ "Storybook documentation only"

    doc = story |> apply(:doc, []) |> String.replace(~r/\s+/, " ")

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
    assert story_source =~ "theme_mode=\"storybook\""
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
            "source-redaction-screen-ordinary",
            "examples/threadline_phoenix/storybook/screens/redaction/ordinary.story.exs",
            "defmodule ThreadlinePhoenixWeb.Storybook.Screens.Redaction.OrdinaryStory"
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
    assert Enum.any?(catalog["sourceRefs"], &(&1["id"] == "storybook-coverage-screen-owner"))
  end

  test "Phase266 Redaction drift and partial stories keep their meanings distinct" do
    stories = [
      {
        :drift,
        ThreadlinePhoenixWeb.Storybook.Screens.Redaction.DriftStory,
        "screens/redaction/drift.story.exs",
        "source-redaction-screen-drift",
        "defmodule ThreadlinePhoenixWeb.Storybook.Screens.Redaction.DriftStory"
      },
      {
        :partial,
        ThreadlinePhoenixWeb.Storybook.Screens.Redaction.PartialStory,
        "screens/redaction/partial.story.exs",
        "source-redaction-screen-partial",
        "defmodule ThreadlinePhoenixWeb.Storybook.Screens.Redaction.PartialStory"
      }
    ]

    inventory = Jason.decode!(File.read!(@storybook_inventory_path))
    route = Enum.find(inventory["surfaces"], &(&1["id"] == "route.redaction"))
    catalog = Enum.find(inventory["resourceDispositions"], &(&1["id"] == "resource.storybook"))
    assert route
    assert catalog

    for {scene, story, story_path, source_id, locator} <- stories do
      assert File.regular?(Path.join(@storybook_root, story_path)),
             "expected the native Redaction #{scene} story at #{story_path}"

      source = story_file!(story_path)
      Code.ensure_loaded!(story)
      fixture = ThreadlinePhoenixWeb.Storybook.Fixtures.redaction_inspection(scene)

      assert fixture == ThreadlinePhoenixWeb.Storybook.Fixtures.redaction_inspection(scene)

      rendered = render_story(story)
      assert_storybook_root_theme!(rendered)

      assert rendered =~
               Phoenix.LiveViewTest.render_component(
                 fn assigns ->
                   apply(Threadline.OperatorSurface.Live.PolicyRedactionLive, :inspection, [
                     assigns
                   ])
                 end,
                 fixture
                 |> Map.put(:open_policy_details, true)
                 |> Map.put(:static_preview, true)
               )

      route_ref = Enum.find(route["sourceRefs"], &(&1["id"] == source_id))
      catalog_ref = Enum.find(catalog["sourceRefs"], &(&1["id"] == "catalog-#{source_id}"))
      assert route_ref
      assert catalog_ref
      assert route_ref["path"] == "examples/threadline_phoenix/#{@storybook_root}/#{story_path}"
      assert catalog_ref["path"] == route_ref["path"]
      assert route_ref["locator"] == locator
      assert catalog_ref["locator"] == locator
      assert source =~ locator
      assert source =~ "theme_mode=\"storybook\""
      assert source =~ "surface=\"theme\""
      assert source =~ "open_policy_details={true}"
      assert_policy_details_open!(rendered)
      assert_static_preview_controls_neutralized!(rendered, if(scene == :drift, do: 3, else: 4))
      refute source =~ "Repo."
      refute source =~ "phx-click"

      doc = story |> apply(:doc, []) |> String.replace(~r/\s+/, " ")

      for marker <- [
            "route.redaction",
            "job.operator-redaction-inspection",
            "proof-redaction-1",
            "proof-redaction-2",
            "Fixture: `redaction_inspection(:#{scene})`",
            "static"
          ] do
        assert doc =~ marker
      end
    end

    drift = ThreadlinePhoenixWeb.Storybook.Fixtures.redaction_inspection(:drift)

    assert drift.report.summary == %{
             drift_detected: 1,
             could_not_introspect: 0,
             config_matches_deployed: 0
           }

    drift_html = render_story(ThreadlinePhoenixWeb.Storybook.Screens.Redaction.DriftStory)
    assert drift_html =~ "Redaction drift detected"
    assert drift_html =~ "No deployed Threadline trigger found for configured table."
    assert drift_html =~ "No matching deployed policy rows yet."

    drift_sections =
      Regex.scan(
        ~r/<section\b(?=[^>]*data-testid=\"policy-section\")[^>]*>.*?<\/section>/s,
        drift_html
      )

    assert Enum.any?(drift_sections, fn [section] ->
             section =~ "Drift detected (1)" and
               section =~ "No deployed Threadline trigger found for configured table."
           end)

    assert Enum.any?(drift_sections, fn [section] ->
             section =~ "Config matches deployed (0)" and
               section =~ "No matching deployed policy rows yet."
           end)

    partial = ThreadlinePhoenixWeb.Storybook.Fixtures.redaction_inspection(:partial)

    assert partial.report.summary == %{
             drift_detected: 0,
             could_not_introspect: 1,
             config_matches_deployed: 1
           }

    partial_html = render_story(ThreadlinePhoenixWeb.Storybook.Screens.Redaction.PartialStory)
    assert partial_html =~ "Deployed policy could not be inspected"
    assert partial_html =~ "Could not inspect (1)"
    assert partial_html =~ "Config matches deployed (1)"
    refute partial_html =~ "Configured policy matches deployed trigger policy"
    refute partial_html =~ "private function source sentinel"
  end

  test "Phase266 Redaction no-policy, unavailable and invalid-schema stories stay distinct" do
    stories = [
      {
        :no_policy,
        ThreadlinePhoenixWeb.Storybook.Screens.Redaction.NoPolicyStory,
        "screens/redaction/no_policy.story.exs",
        "source-redaction-screen-no-policy",
        "defmodule ThreadlinePhoenixWeb.Storybook.Screens.Redaction.NoPolicyStory",
        2,
        1
      },
      {
        :unavailable,
        ThreadlinePhoenixWeb.Storybook.Screens.Redaction.UnavailableStory,
        "screens/redaction/unavailable.story.exs",
        "source-redaction-screen-unavailable",
        "defmodule ThreadlinePhoenixWeb.Storybook.Screens.Redaction.UnavailableStory",
        0,
        1
      },
      {
        :invalid_schema,
        ThreadlinePhoenixWeb.Storybook.Screens.Redaction.InvalidSchemaStory,
        "screens/redaction/invalid_schema.story.exs",
        "source-redaction-screen-invalid-schema",
        "defmodule ThreadlinePhoenixWeb.Storybook.Screens.Redaction.InvalidSchemaStory",
        1,
        0
      }
    ]

    inventory = Jason.decode!(File.read!(@storybook_inventory_path))
    route = Enum.find(inventory["surfaces"], &(&1["id"] == "route.redaction"))
    catalog = Enum.find(inventory["resourceDispositions"], &(&1["id"] == "resource.storybook"))
    assert route
    assert catalog

    for {scene, story, story_path, source_id, locator, inert_links, inert_buttons} <- stories do
      assert File.regular?(Path.join(@storybook_root, story_path)),
             "expected the native Redaction #{scene} story at #{story_path}"

      source = story_file!(story_path)
      Code.ensure_loaded!(story)
      fixture = ThreadlinePhoenixWeb.Storybook.Fixtures.redaction_inspection(scene)

      assert fixture == ThreadlinePhoenixWeb.Storybook.Fixtures.redaction_inspection(scene)

      rendered = render_story(story)
      assert_storybook_root_theme!(rendered)

      assert rendered =~
               Phoenix.LiveViewTest.render_component(
                 fn assigns ->
                   apply(Threadline.OperatorSurface.Live.PolicyRedactionLive, :inspection, [
                     assigns
                   ])
                 end,
                 fixture |> Map.put(:static_preview, true)
               )

      route_ref = Enum.find(route["sourceRefs"], &(&1["id"] == source_id))
      catalog_ref = Enum.find(catalog["sourceRefs"], &(&1["id"] == "catalog-#{source_id}"))
      assert route_ref
      assert catalog_ref
      assert route_ref["path"] == "examples/threadline_phoenix/#{@storybook_root}/#{story_path}"
      assert catalog_ref["path"] == route_ref["path"]
      assert route_ref["locator"] == locator
      assert catalog_ref["locator"] == locator
      assert source =~ locator
      assert source =~ "theme_mode=\"storybook\""
      assert source =~ "surface=\"theme\""
      assert source =~ "static_preview={true}"
      assert_static_preview_controls_neutralized!(rendered, inert_links, inert_buttons)
      refute source =~ "Repo."
      refute source =~ "phx-click"

      doc = story |> apply(:doc, []) |> String.replace(~r/\s+/, " ")

      for marker <- [
            "route.redaction",
            "job.operator-redaction-inspection",
            "proof-redaction-1",
            "proof-redaction-2",
            "Fixture: `redaction_inspection(:#{scene})`",
            "static"
          ] do
        assert doc =~ marker
      end
    end

    no_policy = ThreadlinePhoenixWeb.Storybook.Fixtures.redaction_inspection(:no_policy)
    assert no_policy.report.tables == []

    no_policy_html = render_story(ThreadlinePhoenixWeb.Storybook.Screens.Redaction.NoPolicyStory)
    assert no_policy_html =~ "No configured policy to compare"
    assert no_policy_html =~ "No configured redaction policies were found for this inspection."
    assert length(Regex.scan(~r/No configured policy to compare/, no_policy_html)) == 1

    assert length(
             Regex.scan(
               ~r/No configured redaction policies were found for this inspection\./,
               no_policy_html
             )
           ) == 1

    assert length(Regex.scan(~r/data-testid="policy-section"/, no_policy_html)) == 0
    refute no_policy_html =~ "No matching deployed policy rows yet."
    refute no_policy_html =~ "All configured tables introspected."
    refute no_policy_html =~ "No redaction drift detected."
    refute no_policy_html =~ "Configured policy matches deployed trigger policy"

    unavailable = ThreadlinePhoenixWeb.Storybook.Fixtures.redaction_inspection(:unavailable)
    assert unavailable.report == nil
    assert unavailable.form_error == nil

    unavailable_html =
      render_story(ThreadlinePhoenixWeb.Storybook.Screens.Redaction.UnavailableStory)

    assert unavailable_html =~ "role=\"alert\" aria-label=\"Policy inspection unavailable\""
    assert unavailable_html =~ "Policy inspection unavailable"
    assert unavailable_html =~ "Retry the inspection before treating policy as matched."
    refute unavailable_html =~ "Configured policy matches deployed trigger policy"
    assert unavailable_html =~ "Refresh policy inspection"

    invalid = ThreadlinePhoenixWeb.Storybook.Fixtures.redaction_inspection(:invalid_schema)
    assert invalid.report == nil
    assert invalid.form_error == "Choose a schema from the list."

    invalid_html =
      render_story(ThreadlinePhoenixWeb.Storybook.Screens.Redaction.InvalidSchemaStory)

    assert invalid_html =~
             "Could not load redaction policy for missing: Choose a schema from the list."

    assert invalid_html =~ "Choose a schema from the list or use public schema."
    assert invalid_html =~ "Use public schema"
    assert invalid_html =~ "aria-label=\"Redaction host schema\""
    assert invalid_html =~ "Apply schema"
    refute invalid_html =~ "Refresh policy inspection"

    boundary_html =
      Phoenix.LiveViewTest.render_component(
        fn assigns ->
          apply(Threadline.OperatorSurface.Live.PolicyRedactionLive, :inspection, [assigns])
        end,
        invalid
        |> Map.put(:schema, "support_監査<schema>&")
        |> Map.put(:form_error, "Choose a schema; <private diagnostic> & retain this text.")
      )

    assert boundary_html =~ "Could not load redaction policy for support_監査&lt;schema&gt;&amp;"
    assert boundary_html =~ "&lt;private diagnostic&gt; &amp; retain this text."
    refute boundary_html =~ "<private diagnostic>"

    ordinary_html = render_story(ThreadlinePhoenixWeb.Storybook.Screens.Redaction.OrdinaryStory)
    assert ordinary_html =~ "phx-disable-with=\"Inspecting policy…\""
    assert ordinary_html =~ "Drift detected (0)"
    assert ordinary_html =~ "Config matches deployed (2)"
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
             ~s|def entry("redaction"), do: [name: "Redaction", index: 3]|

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
             ~s|def entry("operator_redaction_inspection"), do: [name: "Inspect redaction policy", index: 3]|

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
    assert String.trim(html) == "<div></div>"
    refute html =~ "Refresh policy inspection"
    assert guide_source =~ "def render(assigns)"
    assert guide_source =~ "<div></div>"

    doc = guide |> apply(:doc, []) |> String.replace(~r/\s+/, " ")
    doc_lower = String.downcase(doc)

    for marker <- [
          "route.redaction",
          "job.operator-redaction-inspection",
          "proof-redaction-1",
          "proof-redaction-2",
          "authorized administrator",
          "host schema",
          "apply schema",
          "refresh policy inspection",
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
          "/dev/storybook/screens/redaction/ordinary",
          "/dev/storybook/screens/redaction/drift",
          "/dev/storybook/screens/redaction/partial",
          "/dev/storybook/screens/redaction/no_policy",
          "/dev/storybook/screens/redaction/unavailable",
          "/dev/storybook/screens/redaction/invalid_schema"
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
  test "Phase267 Export job history component story renders its production component" do
    story = ThreadlinePhoenixWeb.Storybook.Components.Data.ExportJobHistoryStory

    assert_component_story_contract!(
      story,
      "components/data/export_job_history.story.exs",
      Threadline.OperatorSurface.Live.ExportStatusLive.Components,
      :job_history,
      ~w(ready unavailable)a,
      "Live.ExportStatusLive.Components",
      true
    )

    ready = Enum.find(story.variations(), &(&1.id == :ready))
    assert ready
    assert ready.attributes.static_preview

    html = Phoenix.LiveViewTest.render_component(story.function(), ready.attributes)
    assert html =~ "Completed"
    assert html =~ "Ready to hand off"
    assert html =~ "Download export"
    refute html =~ "Fixture provenance"
    assert length(Regex.scan(~r/<a\b[^>]*\binert(?:\s|=|>)/i, html)) == 3

    unavailable = Enum.find(story.variations(), &(&1.id == :unavailable))
    assert unavailable
    assert unavailable.attributes.static_preview

    unavailable_html =
      Phoenix.LiveViewTest.render_component(story.function(), unavailable.attributes)

    assert unavailable_html =~ "Completed"
    assert unavailable_html =~ "Unavailable"
    assert unavailable_html =~ "File unavailable"
    refute unavailable_html =~ "Download export"
    refute unavailable_html =~ "Export workflow summary"
    assert length(Regex.scan(~r/<a\b[^>]*\binert(?:\s|=|>)/i, unavailable_html)) == 2

    doc = story.doc()
    documentation = doc.body
    assert documentation =~ "operations_exports(:ordinary)"
    assert documentation =~ "operations_exports(:partial)"
    assert documentation =~ "readiness group"
    assert documentation =~ "File unavailable"
    assert documentation =~ "does not read"

    source = story_file!("components/data/export_job_history.story.exs")
    assert source =~ ~s|theme_mode="storybook" surface="transparent"|
    assert source =~ "static_preview: true"

    assert ThreadlinePhoenixWeb.Storybook.Components.DataIndex.entry("export_job_history") ==
             [name: "Export job history", index: 7]
  end

  @tag :phase267
  test "Phase267 denied Export screen uses the production capability fallback" do
    story = ThreadlinePhoenixWeb.Storybook.Screens.Exports.DeniedStory
    html = render_story(story)
    descriptor = Threadline.OperatorSurface.Unsupported.export_denied_descriptor()
    doc = story.doc()
    normalized_doc = Regex.replace(~r/\s+/, doc, " ")

    assert html =~ "Export access needed"
    assert html =~ "You do not have access to exports."
    assert html =~ "export_authorize_fn"
    assert html =~ descriptor.fallback_value
    assert html =~ "Back to Timeline"
    assert_storybook_root_theme!(html)
    refute html =~ "You do not have access to this audit data"
    refute html =~ ~s|data-testid="export-job"|
    refute html =~ ~s|id="export-jobs"|
    refute html =~ "Download export"
    assert doc =~ "UnsupportedView.unsupported_view/1"
    assert doc =~ "Unsupported.export_denied_descriptor/0"
    assert normalized_doc =~ "does not establish that a host request was authorized or denied"
    source = story_file!("screens/exports/denied.story.exs")
    assert source =~ ~s|theme_mode="storybook" surface="theme"|
  end

  @tag :phase267
  test "Phase267 scoped Export history state renders the shared production guidance" do
    story_path = "screens/exports/scoped_unavailable.story.exs"
    story_source = story_file!(story_path)
    story = ThreadlinePhoenixWeb.Storybook.Screens.Exports.ScopedUnavailableStory
    html = render_story(story)
    doc = Regex.replace(~r/\s+/, story.doc(), " ")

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
  test "Phase267 Export task guide documents the current task without simulated controls" do
    story_path = "user_flows/operator_export_status.story.exs"
    story_source = story_file!(story_path)
    index_source = story_file!("user_flows/_.index.exs")
    story = ThreadlinePhoenixWeb.Storybook.UserFlows.OperatorExportStatusStory
    html = render_story(story)
    doc = story.doc()
    normalized_doc = Regex.replace(~r/\s+/, doc, " ")

    assert String.trim(html) == "<div></div>"
    refute html =~ "Refresh export history"
    refute html =~ "Download export"
    assert story_source =~ "def render(assigns)"
    assert story_source =~ "<div></div>"
    assert index_source =~ ~s|entry("operator_export_status")|

    assert ThreadlinePhoenixWeb.Storybook.UserFlowsIndex.entry("operator_export_status") ==
             [name: "Review export status", index: 4]

    for marker <- [
          "Review export status",
          "job.operator-export-status",
          "route.exports",
          "/audit/exports",
          "authenticated operator",
          "admin-only",
          "adopters define their own",
          "ActorRef",
          "not the operator using this page",
          "reads the current operator's jobs on mount",
          "five seconds by default",
          "Refresh export history",
          "Completed",
          "records the job lifecycle",
          "Ready to hand off",
          "Download export",
          "Unavailable",
          "File unavailable",
          "no download action",
          "Reopen source search",
          "start an export from Timeline",
          "Open timeline",
          "operations_exports(:ordinary)",
          "operations_exports(:partial)",
          "operations_exports(:denied)",
          "Unsupported.export_denied_descriptor/0",
          "UnsupportedView.unsupported_view/1",
          "Scoped session without background job history",
          "scoped session cannot inspect background job history",
          "scope-aware CSV, JSON, or NDJSON downloads",
          "neither an empty history nor Export capability denial",
          "no job rows",
          "not an unavailable job group",
          "does not perform navigation"
        ] do
      assert normalized_doc =~ marker,
             "Export task guide is missing #{inspect(marker)}"
    end

    static_limits =
      normalized_doc
      |> String.split("This page is documentation only. ")
      |> List.last()

    assert static_limits =~ "does not perform navigation"

    for limitation <- [
          "authorization",
          "database reads",
          "refresh",
          "downloads",
          "focus management",
          "mutation"
        ] do
      assert static_limits =~ limitation
    end

    component_route = catalog_story_route!("catalog-exports-component-history")

    for {label, variation} <- [
          {"Ready export variation", "ready"},
          {"Unavailable export variation", "unavailable"}
        ] do
      assert normalized_doc =~
               "#{label}](#{component_route}##{variation})"
    end

    for {scene, reference_id} <- [
          {"ordinary", "catalog-export-screen-ordinary"},
          {"partial", "catalog-export-screen-partial"},
          {"scoped_unavailable", "catalog-exports-screen-scoped-unavailable"},
          {"denied", "catalog-export-screen-denied"}
        ] do
      route = catalog_story_route!(reference_id)
      assert normalized_doc =~ "](" <> route <> ")"
      assert normalized_doc =~ "exports/#{scene}"
    end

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
            "examples/threadline_phoenix/storybook/screens/exports/denied.story.exs",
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
            "examples/threadline_phoenix/storybook/screens/exports/scoped_unavailable.story.exs",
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
            "Phase267 Export task guide documents the current task without simulated controls"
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

  defp render_story(module) do
    Phoenix.LiveViewTest.render_component(
      fn assigns -> apply(module, :render, [assigns]) end,
      %{}
    )
  end

  defp policy_detail_tags(html) do
    Regex.scan(~r/<details\b[^>]*>/, html)
    |> Enum.map(&List.first/1)
  end

  defp policy_detail_open?(tag), do: Regex.match?(~r/\bopen(?:\s|=|>)/, tag)

  defp assert_policy_details_open!(html) do
    details = policy_detail_tags(html)
    assert details != []
    assert Enum.all?(details, &policy_detail_open?/1)
    details
  end

  defp assert_static_preview_controls_neutralized!(
         html,
         expected_inert_links,
         expected_inert_buttons \\ 1
       ) do
    refute html =~ ~r/<(?:div|main|section)\b[^>]*\binert(?:\s|=|>)/i,
           "static stories must leave policy content in the accessibility tree"

    assert html =~ ~r/<form\b[^>]*\binert(?:\s|=|>)/i,
           "schema submission must stay inert in static stories"

    assert length(Regex.scan(~r/<button\b[^>]*\binert(?:\s|=|>)/i, html)) ==
             expected_inert_buttons,
           "only static refresh controls must stay inert"

    assert length(Regex.scan(~r/<a\b[^>]*\binert(?:\s|=|>)/i, html)) == expected_inert_links,
           "static story links must not navigate from the story"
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

    assert Enum.all?(variations, &(is_binary(&1.note) and String.trim(&1.note) != ""))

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

  defp helper_sources do
    @wrapper_glob
    |> Path.wildcard()
    |> Enum.filter(&File.regular?/1)
    |> Enum.map_join("\n", &File.read!/1)
  end
end
