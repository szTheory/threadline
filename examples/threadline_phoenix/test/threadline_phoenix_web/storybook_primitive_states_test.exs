defmodule ThreadlinePhoenixWeb.StorybookPrimitiveStatesTest do
  @moduledoc """
  The states of each shared primitive that `storybook_coverage_test.exs` cannot
  see. It reads `values:` attributes only and counts a default as covered; this
  file lists the rest: names, reasons, booleans, `nil` cases and slots. Where
  the library holds the list, it is read from the source, so a new entry fails.
  No browser, no database.

  ## States not shown, on purpose

    * Page shell `theme_mode="fixed"` - a fixed preview is pinned to one theme,
      which the render check rejects, and Storybook's theme switch covers both.
    * Drawer `static_preview` - a switch for preview harnesses, not a state an
      operator meets. The same holds for `static_preview` and `script` on the
      page shell and its header: previews stay inert, and `script` draws nothing.
    * Toast with an `id`, a title or the `info` and `warning` kinds - the product
      raises only the two clipboard toasts, which have none of them.
    * Copy-script-off fallbacks of `ref`, `inline_copy`, `value` and `tabs` -
      that is a setting for the whole app, not a state of one preview.
    * `Script.js`, `Style.css` and `clipboard_toast_templates` - they draw no
      visible component. Their reasons are in `StorybookCoverageManifest`.
  """
  use ExUnit.Case, async: true

  alias PhoenixStorybook.Rendering.{ComponentRenderer, RenderingContext}
  alias PhoenixStorybook.Stories.VariationGroup
  alias Threadline.OperatorSurface.{Presentation, UI, Unsupported}
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias ThreadlinePhoenixWeb.StorybookCoverageManifest, as: Manifest

  @surface Path.expand("../../../../lib/threadline/operator_surface", __DIR__)
  @copy_button ~r/<button\b[^>]*\sdata-tl-copy=/
  @header "components/page/surface_header"
  @shell "components/page/shell"
  @storybook Path.expand("../../storybook", __DIR__)
  # Declared defaults no preview draws; the reason is in the moduledoc.
  @defaults_not_shown [{UI.Page, :shell, :theme_mode}, {UI.Overlay, :toast, :kind}]

  describe "Components.Icon" do
    test "every icon name has a variation" do
      shown = values(variations("components/display/icon"), :name)

      assert icon_names() -- shown == [], "icon names with no variation"
    end

    test "each icon's name is written beside its glyph" do
      unnamed =
        for %VariationGroup{template: template, variations: grouped} <-
              story("components/display/icon").variations(),
            %{attributes: %{name: name}} <- grouped,
            not String.contains?(template, "<code>#{name}</code>"),
            do: name

      assert unnamed == []
    end
  end

  describe "Components.Logo" do
    test "the lockup has one variation" do
      assert [_] = variations("components/display/logo")
    end
  end

  describe "UI.Display.inline_copy" do
    test "short, long and hinted values are shown" do
      shown = variations("components/display/inline_copy")
      values = values(shown, :value)

      assert Enum.any?(values, &(&1 != "" and String.length(&1) <= 20)), "no short value"
      assert Enum.any?(values, &(String.length(&1) > 56)), "no long value"
      assert Enum.any?(shown, & &1.attributes[:hint]), "no hint"
      assert Enum.all?(shown, &slot?(&1, :inner_block))
    end

    test "an empty value is plain text with nothing to copy" do
      path = "components/display/inline_copy"
      {empty, filled} = Enum.split_with(variations(path), &(&1.attributes.value == ""))

      assert empty != [], "no empty value"

      for %{slots: [text]} = variation <- empty do
        html = markup(path, variation)
        assert html =~ text
        refute html =~ @copy_button
      end

      for variation <- filled, do: assert(markup(path, variation) =~ @copy_button)
    end
  end

  describe "UI.Display.value" do
    test "every kind of value has a variation" do
      shown = variations("components/display/value")
      modifiers = Enum.map(values(shown, :token), & &1.modifier)

      assert value_modifiers() -- modifiers == [], "value kinds with no variation"
    end

    test "a long value, a time and a tooltip are shown" do
      path = "components/display/value"
      shown = variations(path)

      long =
        Enum.find(shown, fn %{attributes: %{token: token}} ->
          token.modifier == "tl-value--string" and Map.has_key?(token, :title)
        end)

      assert long, "no long string"
      assert markup(path, long) =~ "tl-full-value"

      time = Enum.find(shown, &(&1.attributes.token.modifier == "tl-value--time"))
      assert time && markup(path, time) =~ "tl-full-value"

      tooltip = Enum.find(shown, & &1.attributes[:tooltip_id])
      assert tooltip && markup(path, tooltip) =~ "tl-value-tooltip"
    end

    test "a redacted value offers neither a copy nor the full value" do
      path = "components/display/value"

      redacted =
        Enum.filter(variations(path), &(&1.attributes.token.modifier == "tl-value--redacted"))

      assert redacted != []

      for variation <- redacted do
        html = markup(path, variation)
        assert html =~ variation.attributes.token.text
        refute html =~ @copy_button
        refute html =~ "tl-full-value"
      end
    end
  end

  describe "UI.Data.empty_state" do
    test "every declared variant, and none, has a variation" do
      shown = values(variations("components/data/empty_state"), :variant)
      declared = declared_values(UI.Data, :empty_state, :variant)

      assert nil in declared
      assert declared -- shown == [], "variants with no variation"
    end

    test "is shown with and without a title, actions and an icon" do
      shown = variations("components/data/empty_state")

      for slot <- [:title, :actions] do
        assert Enum.any?(shown, &slot?(&1, slot)), "none with #{slot}"
        assert Enum.any?(shown, &(not slot?(&1, slot))), "none without #{slot}"
      end

      assert Enum.any?(values(shown, :icon), &(&1 != nil))
      assert nil in values(shown, :icon)
    end

    test "one variation moves focus to its heading" do
      assert true in values(variations("components/data/empty_state"), :focus_heading)
    end
  end

  describe "UI.Data.error_state" do
    test "shows the default title, a given title and an action" do
      shown = variations("components/data/error_state")

      assert Enum.any?(shown, &(not slot?(&1, :title))), "no default title"
      assert Enum.any?(shown, &slot?(&1, :title)), "no given title"
      assert Enum.any?(shown, &slot?(&1, :actions)), "no action"
    end
  end

  describe "UI.Data.loading_state" do
    test "shows the default text and a given text" do
      shown = variations("components/data/loading_state")

      assert Enum.any?(shown, &(not slot?(&1, :inner_block))), "no default text"
      assert Enum.any?(shown, &slot?(&1, :inner_block)), "no given text"
    end
  end

  describe "UI.Data.data_state" do
    test "every reason has a variation" do
      shown = values(variations("components/data/data_state"), :reason)

      assert data_state_reasons() -- shown == [], "reasons with no variation"
    end

    test "a reason with no clause falls back to the error state" do
      path = "components/data/data_state"
      reasons = data_state_reasons()
      unknown = Enum.reject(variations(path), &(&1.attributes.reason in reasons))

      assert unknown != []
      for variation <- unknown, do: assert(markup(path, variation) =~ "tl-empty--error")
    end

    test "pruned data is shown with and without the date" do
      dates =
        for %{attributes: %{reason: :pruned} = attributes} <-
              variations("components/data/data_state"),
            do: attributes[:as_of]

      assert nil in dates
      assert Enum.any?(dates, & &1)
    end
  end

  describe "UI.Form.input" do
    test "every input type, and a plain text input, has a variation" do
      shown = values(variations("components/forms/input_control"), :type)

      assert input_types() -- shown == [], "input types with no variation"
      assert Enum.any?(shown, &(&1 in [nil, "text"])), "no plain text input"
    end

    test "a checkbox is shown checked and unchecked" do
      checked =
        for %{attributes: %{type: "checkbox"} = attributes} = variation <-
              variations("components/forms/input_control") do
          markup("components/forms/input_control", variation) =~ ~r/<input\b[^>]*\schecked[\s>\/]/ and
            attributes.value == true
        end

      assert true in checked, "no checked checkbox"
      assert false in checked, "no unchecked checkbox"
    end

    test "a disabled and an invalid control are shown" do
      path = "components/forms/input_control"
      shown = variations(path)

      disabled = Enum.find(shown, & &1.attributes[:disabled])
      assert disabled && markup(path, disabled) =~ ~r/<input\b[^>]*\sdisabled[\s>\/]/

      invalid = Enum.find(shown, &(&1.attributes[:"aria-invalid"] == "true"))
      assert invalid && markup(path, invalid) =~ ~s(aria-invalid="true")
    end

    test "every control has an accessible name, since it draws no label" do
      path = "components/forms/input_control"
      shown = variations(path)
      assert shown != []

      for variation <- shown do
        name = variation.attributes[:"aria-label"]
        assert is_binary(name) and name != "", "#{variation.id} has no accessible name"
        assert markup(path, variation) =~ ~s(aria-label="#{name}")
      end
    end
  end

  describe "Components.UnsupportedView" do
    test "every unavailable descriptor has a variation" do
      shown = values(variations("components/page/unsupported_view"), :descriptor)

      missing = Enum.reject(descriptor_keys(), &(Unsupported.descriptor(&1) in shown))
      assert missing == [], "descriptors with no variation"
    end

    test "export access is shown with and without the current filters in the command" do
      kinds =
        for %{attributes: %{descriptor: %{title: "Export access needed"} = descriptor}} <-
              variations("components/page/unsupported_view"),
            do: descriptor.fallback_kind

      assert :generic in kinds, "none with the plain command"
      assert :exact in kinds, "none with the filters in the command"
    end

    test "the plain default is shown with no command" do
      path = "components/page/unsupported_view"

      plain =
        Enum.find(variations(path), fn %{attributes: attributes} ->
          is_nil(attributes[:descriptor]) and is_nil(attributes[:fallback_value])
        end)

      assert plain, "no plain default"
      refute markup(path, plain) =~ "tl-page-state__fallback"
    end

    test "is shown with its icon and without one" do
      path = "components/page/unsupported_view"
      drawn = Enum.map(variations(path), &(markup(path, &1) =~ "tl-page-state__icon"))

      assert true in drawn, "none with an icon"
      assert false in drawn, "none without an icon"
    end
  end

  describe "Components.SurfaceHeader" do
    test "every coverage result has a variation" do
      # The words each `coverage_result/2` clause puts after the schema name.
      words = %{
        "not_inspected" => "Coverage not inspected",
        "failed" => ": Couldn't check",
        "empty" => ": No tables found",
        "ready" => ": Ready",
        "not_ready" => ": Not ready ("
      }

      assert coverage_results() -- Map.keys(words) == [], "coverage results with no words here"

      chips =
        Enum.flat_map(variations(@header), fn variation ->
          @header
          |> markup(variation)
          |> scan(~r/<span class="tl-topbar__coverage-result">([^<]*)</)
          |> Enum.map(&String.replace(&1, "&#39;", "'"))
        end)

      for {result, text} <- words do
        assert Enum.any?(chips, &String.contains?(&1, text)), "no variation shows #{result}"
      end

      assert Enum.any?(chips, &(&1 =~ "(1 table)")), "no single table"
      assert Enum.any?(chips, &(&1 =~ ~r/\((?!1 )\d+ tables\)/)), "no several tables"

      schemas = values(variations(@header), :coverage_schema)

      assert Enum.any?(schemas, &(is_binary(&1) and String.length(&1) > 24)),
             "no long schema name"
    end

    test "each permission shape of the navigation is shown" do
      areas = ~w(coverage_enabled policy_enabled evidence_enabled exports_enabled)a
      open = fn attributes -> Enum.count(areas, &attributes[&1]) end
      shown = Enum.map(variations(@header), &{&1.attributes, page(@header, &1)})

      assert Enum.any?(shown, fn {attributes, _} -> open.(attributes) == 4 end), "no full access"

      assert Enum.any?(shown, fn {attributes, html} ->
               open.(attributes) == 0 and not String.contains?(html, "operator-scope")
             end),
             "no Timeline only"

      for label <- ["Read-only support access", "Scoped access"] do
        assert Enum.any?(shown, fn {_, html} -> html =~ ">#{label}</span>" end), "no #{label}"
      end

      assert Enum.any?(shown, fn {_, html} ->
               not String.contains?(html, "operator-nav-group-display")
             end),
             "none with display preferences off"
    end

    test "every theme and time choice is shown selected" do
      pressed =
        Enum.flat_map(variations(@header), fn variation ->
          scan(page(@header, variation), ~r/value="([\w-]+)"[^>]*\saria-pressed="true"/)
        end)

      assert display_choices() -- pressed == [], "choices no variation selects"
    end
  end

  describe "the coverage manifest" do
    test "lists no shared primitive or primitive variant as pending" do
      entries = Manifest.entries()
      assert Enum.any?(entries, fn {subject, _} -> primitive?(subject) end)

      pending =
        for {subject, {:pending, phase}} <- entries,
            phase == 274 or primitive?(subject),
            do: subject

      assert pending == []
    end
  end

  describe "declared defaults" do
    test "each default of a shared primitive is drawn by a variation of its story" do
      stories = component_stories()

      undrawn =
        for module <- [UI.Actions, UI.Data, UI.Display, UI.Form, UI.Overlay, UI.Page],
            {name, %{kind: :def, attrs: attrs}} <- module.__components__(),
            %{name: attr, opts: opts} <- attrs,
            Keyword.has_key?(opts, :values) and Keyword.has_key?(opts, :default),
            {module, name, attr} not in @defaults_not_shown,
            default = opts[:default],
            shown = Enum.flat_map(Map.get(stories, {module, name}, []), &variations/1),
            not Enum.any?(shown, &(Map.get(&1.attributes, attr, default) == default)),
            do: {module, name, attr, default}

      assert undrawn == []
    end
  end

  describe "UI.Actions.button" do
    test "every declared variant has a variation, the default included" do
      shown = values(variations("components/actions/button"), :variant)

      assert declared_values(UI.Actions, :button, :variant) -- shown == [],
             "button variants with no variation"
    end

    test "the compact size is shown" do
      assert true in values(variations("components/actions/button"), :compact)
    end

    test "an icon-only button draws a glyph and has an accessible name" do
      path = "components/actions/button"
      icon_only = Enum.filter(variations(path), &(&1.attributes[:variant] == "icon"))

      assert icon_only != [], "no icon-only button"

      for variation <- icon_only do
        name = variation.attributes[:"aria-label"]
        html = markup(path, variation)

        assert is_binary(name) and name != "", "#{variation.id} has no accessible name"
        assert html =~ ~s(aria-label="#{name}")
        assert html =~ "<svg"
      end
    end
  end

  describe "UI.Actions.link" do
    test "every declared variant is drawn, the default included" do
      path = "components/actions/link"
      html = Enum.map_join(variations(path), &markup(path, &1))

      for variant <- declared_values(UI.Actions, :link, :variant) do
        assert html =~ "tl-link--#{variant}", "no #{variant} link"
      end
    end
  end

  describe "UI.Display.badge" do
    test "every declared variant has a variation, the default included" do
      shown = values(variations("components/display/badge"), :variant)

      assert declared_values(UI.Display, :badge, :variant) -- shown == [],
             "badge variants with no variation"
    end
  end

  describe "UI.Display.card" do
    test "is shown with and without each optional slot, and with the body alone" do
      shown = variations("components/display/card")
      optional = [:title, :meta, :actions]

      for slot <- optional do
        assert Enum.any?(shown, &slot?(&1, slot)), "none with #{slot}"
        assert Enum.any?(shown, &(not slot?(&1, slot))), "none without #{slot}"
      end

      assert Enum.any?(shown, fn variation ->
               not Enum.any?(optional, &slot?(variation, &1))
             end),
             "no body on its own"
    end
  end

  describe "UI.Display.stat_tile" do
    test "every declared status, and none, has a variation" do
      shown = values(variations("components/display/stat_tile"), :status)
      declared = declared_values(UI.Display, :stat_tile, :status)

      assert nil in declared
      assert declared -- shown == [], "statuses with no variation"
    end

    test "supporting content, a linked value and the number style are shown" do
      shown = variations("components/display/stat_tile")

      assert Enum.any?(shown, &slot?(&1, :inner_block)), "no supporting content"
      assert Enum.any?(shown, &slot?(&1, :value_content)), "no value content"
      assert Enum.any?(shown, & &1.attributes[:numeric]), "no linked value set as a number"
    end

    test "the detail sentence accounts for every cleanup behind the total" do
      path = "components/display/stat_tile"
      detail = Enum.find(variations(path), &slot?(&1, :inner_block))
      runs = Enum.map(Fixtures.operations_retention(:many).runs, &elem(&1, 1))

      counted =
        Enum.filter(runs, &(&1.status in ~w(completed failed) and is_integer(&1.deleted_count)))

      %{"completed" => completed, "failed" => failed} = Enum.frequencies_by(counted, & &1.status)

      assert detail.attributes.value == counted |> Enum.map(& &1.deleted_count) |> Enum.sum()

      assert markup(path, detail) =~
               "From #{completed} completed cleanups and #{failed} that failed."
    end
  end

  describe "UI.Display.ref" do
    test "every kind has a variation with its Copy button" do
      path = "components/display/ref"
      block = block_refs()
      kinds = Enum.map(Presentation.kinds(), &Atom.to_string/1)

      assert kinds -- values(block, :kind) == [], "reference kinds with no variation"

      for variation <- block do
        html = markup(path, variation)

        assert html =~ @copy_button, "#{variation.id} has no Copy button"
        assert html =~ ~s(data-tl-copy="#{variation.attributes.value}")
        assert html =~ ~s(aria-label="#{variation.attributes.copy_label}")
      end
    end

    test "a reference is shown short, and truncated with the full value to open" do
      path = "components/display/ref"
      disclosed = Enum.map(block_refs(), &(markup(path, &1) =~ "tl-full-value"))

      assert true in disclosed, "no truncated reference"
      assert false in disclosed, "no short reference"
    end

    test "an inline reference can carry a shorter label" do
      assert Enum.any?(variations("components/display/ref"), fn %{attributes: attributes} ->
               attributes[:inline] == true and is_binary(attributes[:display_value])
             end)
    end

    test "invented addresses use reserved example domains" do
      for %{attributes: %{value: value}} <- variations("components/display/ref"),
          is_binary(value) and value =~ ~r{@|://} do
        assert value =~ ~r{\.example(/|$)}, value
      end
    end
  end

  describe "UI.Data.stale_banner" do
    test "is shown with and without the time and the object" do
      shown = variations("components/data/stale_banner")

      for attr <- [:as_of, :object_label] do
        given = values(shown, attr)

        assert nil in given, "none without #{attr}"
        assert Enum.any?(given, & &1), "none with #{attr}"
      end
    end
  end

  describe "UI.Data.data_table" do
    test "is shown with and without a row action column" do
      path = "components/data/data_table"
      {with_action, without} = Enum.split_with(variations(path), &slot?(&1, :action))

      assert with_action != [], "no row action column"
      assert without != []

      for variation <- with_action do
        html = markup(path, variation)

        assert html =~ "tl-table__actions"
        assert html =~ ~r/<a\b[^>]*\saria-label="/
      end
    end

    test "is shown compact and at its default density" do
      classes = values(variations("components/data/data_table"), :class)

      assert "tl-table--compact" in classes, "none compact"
      assert nil in classes, "none at the default density"
    end
  end

  describe "UI.Page.page_header" do
    test "every declared variant has a variation" do
      shown =
        Enum.map(
          variations("components/page/page_header"),
          &Map.get(&1.attributes, :variant, "heading")
        )

      assert declared_values(UI.Page, :page_header, :variant) -- shown == [],
             "page header variants with no variation"
    end

    test "is shown with breadcrumbs, each slot and a heading of its own" do
      path = "components/page/page_header"
      shown = variations(path)

      assert Enum.any?(shown, &(&1.attributes[:breadcrumbs] not in [nil, []])), "no breadcrumbs"

      for slot <- [:heading, :lede, :meta, :actions] do
        assert Enum.any?(shown, &slot?(&1, slot)), "none with #{slot}"
        assert Enum.any?(shown, &(not slot?(&1, slot))), "none without #{slot}"
      end

      assert Enum.any?(shown, &slot?(&1, :inner_block)), "no extra content"

      for variation <- Enum.filter(shown, &slot?(&1, :heading)) do
        assert [_] = Regex.scan(~r/<h1\b/, markup(path, variation))
      end
    end
  end

  describe "UI.Page.pager" do
    test "is shown with a total, without one, and with nothing to page" do
      path = "components/page/pager"
      shown = variations(path)
      totals = values(shown, :match_count)

      assert 0 in totals, "no empty result"
      assert Enum.any?(totals, &(is_integer(&1) and &1 > 0)), "no total"

      unknown = Enum.find(shown, &(Map.fetch(&1.attributes, :match_count) == {:ok, nil}))
      assert unknown, "no unknown total"

      html = markup(path, unknown)
      assert html =~ ~r/Showing \d+ matching changes/
      refute html =~ ~r/Showing \d+ of /
    end
  end

  describe "UI.Page.toolbar" do
    test "is shown with and without actions" do
      path = "components/page/toolbar"
      {with_actions, without} = Enum.split_with(variations(path), &slot?(&1, :actions))

      assert with_actions != [], "none with actions"
      assert without != [], "none without actions"
      for variation <- without, do: refute(markup(path, variation) =~ "tl-toolbar__actions")
    end
  end

  describe "UI.Overlay.toast" do
    test "is shown as the product raises it: after a copy, with no title or Close button" do
      path = "components/overlays/toast"
      script = File.read!("../../lib/threadline/operator_surface/interactions.js")

      assert Enum.map(variations(path), & &1.attributes.kind) == ["success", "error"]

      for %{slots: [message]} = variation <- variations(path) do
        assert script =~ ~s("#{message}")

        # The story's template is what takes Storybook's id away.
        html = templated_page(path, variation)
        assert html =~ "tl-copy-toast"
        refute html =~ "tl-toast__title"
        refute html =~ "tl-toast__close"
      end
    end
  end

  describe "UI.Page.detail_header" do
    test "is shown with a title, and with its metadata alone" do
      path = "components/page/detail_header"
      {titled, untitled} = Enum.split_with(variations(path), & &1.attributes[:title])

      assert titled != []
      assert untitled != [], "none without a title"

      for variation <- untitled do
        assert slot?(variation, :metadata)

        html = markup(path, variation)
        assert html =~ "tl-detail-header__meta"
        refute html =~ "tl-detail-header__top"
      end
    end
  end

  describe "UI.Form.error_summary" do
    test "is shown with the default title and with a title of its own" do
      path = "components/forms/error_summary"
      {titled, plain} = Enum.split_with(variations(path), &slot?(&1, :title))

      assert titled != [], "no title of its own"
      assert plain != [], "no default title"
      for variation <- plain, do: assert(markup(path, variation) =~ "There is a problem")
    end
  end

  describe "UI.Overlay.drawer" do
    test "every declared motion has a variation that opens from its own trigger" do
      shown = variations("components/overlays/drawer")
      motions = Enum.map(shown, &Map.get(&1.attributes, :motion, :standard))

      assert declared_values(UI.Overlay, :drawer, :motion) -- motions == [],
             "drawer motions with no variation"

      for variation <- shown do
        assert variation.attributes.show == false
        assert variation.template =~ "variation_id: :#{variation.id}, show: true"
      end
    end
  end

  # `theme_mode="fixed"` is not shown: a fixed preview is pinned to one theme,
  # which the render check rejects, and Storybook's theme switch covers both.
  describe "UI.Page.shell" do
    test "is shown with its navigation, and without a base path" do
      shown = Enum.map(variations(@shell), &page(@shell, &1))

      assert Enum.any?(shown, &(&1 =~ ~s(data-testid="operator-header")))
      assert Enum.any?(shown, &(not (&1 =~ ~s(data-testid="operator-header"))))
    end

    test "is shown with read-only support access, and with each time" do
      shown = Enum.map(variations(@shell), &page(@shell, &1))

      assert Enum.any?(shown, &(&1 =~ "Read-only support access"))
      assert Enum.any?(shown, &(&1 =~ ~s(data-tl-time="local")))
      assert Enum.any?(shown, &(&1 =~ ~s(data-tl-time="utc")))
    end

    test "every preview follows Storybook's theme, with the dark choice in the header" do
      shown = variations(@shell)
      assert shown != []

      for variation <- shown do
        assert %{theme: "storybook", header_theme: "dark", theme_mode: "storybook"} =
                 variation.attributes

        assert page(@shell, variation) =~ ~s(data-tl-theme="storybook")
      end
    end
  end

  test "header and shell previews are inert and keep their own ids" do
    for path <- [@header, @shell] do
      shown = variations(path)
      prefixes = values(shown, :id_prefix)

      assert Enum.all?(shown, &(&1.attributes[:static_preview] == true)), "#{path} acts"
      assert Enum.all?(prefixes, &is_binary/1) and prefixes == Enum.uniq(prefixes), path
    end
  end

  # A manifest subject that lives under `UI.*` or `Components.*`.
  defp primitive?(subject) do
    match?(
      ["Threadline", "OperatorSurface", kind | _] when kind in ["UI", "Components"],
      Module.split(elem(subject, 1))
    )
  end

  # Story paths under `components/`, by the production function they render.
  defp component_stories do
    Path.join(@storybook, "components/**/*.story.exs")
    |> Path.wildcard()
    |> Enum.map(&(&1 |> Path.relative_to(@storybook) |> String.replace_suffix(".story.exs", "")))
    |> Enum.filter(&(story(&1).storybook_type() == :component))
    |> Enum.group_by(&rendered_function(story(&1).function()))
  end

  # The Link story renders through an adapter.
  defp rendered_function(function) do
    case {Function.info(function, :module), Function.info(function, :name)} do
      {{:module, ThreadlinePhoenixWeb.Storybook.Components.LinkAdapter}, _} -> {UI.Actions, :link}
      {{:module, module}, {:name, name}} -> {module, name}
    end
  end

  # The references drawn with their own Copy button.
  defp block_refs,
    do: Enum.reject(variations("components/display/ref"), & &1.attributes[:inline])

  # Every `paths/1` clause but the catch-all names its icon literally.
  defp icon_names do
    source = File.read!(Path.join(@surface, "components/icon.ex"))
    names = scan(source, ~r/defp paths\(:(\w+)\)/)

    assert length(names) == length(Regex.scan(~r/defp paths\(/, source)) - 1,
           "a paths/1 clause in icon.ex names its icon in a way this test does not read"

    Enum.map(names, &String.to_atom/1)
  end

  # Every `data_state/1` clause but the fallback names its reason literally.
  defp data_state_reasons do
    source = File.read!(Path.join(@surface, "ui/data.ex"))
    reasons = scan(source, ~r/def data_state\(%\{reason: :(\w+)\}/)

    assert length(reasons) == length(Regex.scan(~r/def data_state\(/, source)) - 1,
           "a data_state/1 clause names its reason in a way this test does not read"

    Enum.map(reasons, &String.to_atom/1)
  end

  # Every `input/1` clause but the catch-all names its type literally.
  defp input_types do
    source = File.read!(Path.join(@surface, "ui/form.ex"))
    types = scan(source, ~r/def input\(%\{type: "([\w-]+)"\}/)

    assert length(types) == length(Regex.scan(~r/def input\(/, source)) - 1,
           "an input/1 clause in form.ex names its type in a way this test does not read"

    types
  end

  # The keys of the `@descriptors` map.
  defp descriptor_keys do
    source = File.read!(Path.join(@surface, "unsupported.ex"))

    {_ast, keys} =
      source
      |> Code.string_to_quoted!()
      |> Macro.prewalk([], fn
        {:@, _, [{:descriptors, _, [{:%{}, _, pairs}]}]} = node, _ -> {node, Keyword.keys(pairs)}
        node, keys -> {node, keys}
      end)

    assert keys != [], "unsupported.ex holds no @descriptors map this test can read"
    keys
  end

  # Every `coverage_result/2` clause names its result literally.
  defp coverage_results do
    source = File.read!(Path.join(@surface, "components/surface_header.ex"))
    results = scan(source, ~r/defp coverage_result\(:(\w+),/)

    assert results != [] and
             length(results) == length(Regex.scan(~r/defp coverage_result\(/, source)),
           "a coverage_result/2 clause names its result in a way this test does not read"

    results
  end

  # The values of the theme and time buttons.
  defp display_choices do
    source = File.read!(Path.join(@surface, "components/surface_header.ex"))
    choices = scan(source, ~r/\{"([\w-]+)", "[^"]+", :\w+\}/)

    assert choices != [], "surface_header.ex lists no display choice this test can read"
    choices
  end

  # The classes `Presentation.value_token/1` and `change_value_token/2` give.
  defp value_modifiers do
    source = File.read!(Path.join(@surface, "presentation.ex"))
    modifiers = source |> scan(~r/"(tl-value--[\w-]+)"/) |> Enum.uniq()

    assert modifiers != [], "presentation.ex names no value class"
    modifiers
  end

  defp declared_values(module, component, attr) do
    %{opts: opts} = Enum.find(module.__components__()[component].attrs, &(&1.name == attr))
    Keyword.fetch!(opts, :values)
  end

  defp scan(source, pattern),
    do: pattern |> Regex.scan(source, capture: :all_but_first) |> List.flatten()

  defp story(path) do
    loaded = ThreadlinePhoenixWeb.Storybook.load_story(path)
    assert match?({:ok, _}, loaded), "there is no story at #{path}"
    elem(loaded, 1)
  end

  # A story's variations, with variation groups opened.
  defp variations(path) do
    Enum.flat_map(story(path).variations(), fn
      %VariationGroup{variations: grouped} -> grouped
      variation -> [variation]
    end)
  end

  # What the variations set `attr` to. A variation that leaves it out gives nil.
  defp values(variations, attr), do: Enum.map(variations, &Map.get(&1.attributes, attr))

  # Whether a variation passes the slot. Content that is not a named slot is the
  # inner block.
  defp slot?(variation, :inner_block),
    do: Enum.any?(variation.slots, &(not String.starts_with?(&1, "<:")))

  defp slot?(variation, name),
    do: Enum.any?(variation.slots, &String.starts_with?(&1, ["<:#{name}>", "<:#{name} "]))

  # The markup without the embedded stylesheet, whose selectors name the same
  # attributes.
  defp page(path, variation),
    do: String.replace(markup(path, variation), ~r/<style\b.*?<\/style>/s, "")

  # What a variation draws inside its story's template, as the story page shows it.
  defp templated_page(path, variation) do
    html =
      ThreadlinePhoenixWeb.Storybook
      |> RenderingContext.build(story(path), variation, %{})
      |> ComponentRenderer.render()
      |> Phoenix.HTML.Safe.to_iodata()
      |> IO.iodata_to_binary()

    String.replace(html, ~r/<style\b.*?<\/style>/s, "")
  end

  # What a variation draws, by Storybook's renderer, without the preview frame.
  defp markup(path, variation) do
    ThreadlinePhoenixWeb.Storybook
    |> RenderingContext.build(story(path), %{variation | template: false}, %{})
    |> ComponentRenderer.render()
    |> Phoenix.HTML.Safe.to_iodata()
    |> IO.iodata_to_binary()
  end
end
