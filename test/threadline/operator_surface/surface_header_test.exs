if Code.ensure_loaded?(Phoenix.LiveView) do
  defmodule Threadline.OperatorSurface.SurfaceHeaderTest do
    use ExUnit.Case, async: true
    import Phoenix.LiveViewTest

    alias Threadline.OperatorSurface.Components.SurfaceHeader

    @coverage Threadline.OperatorSurface.Coverage.Snapshot.from_coverage([{:covered, "orders"}],
                last_checked_at: ~U[2026-06-04 00:00:00Z]
              )
    @root Path.expand("../../..", __DIR__)

    test "empty and expected-only inspections never imply global capture completeness" do
      alias Threadline.OperatorSurface.Coverage.Snapshot

      for {snapshot, label, chip} <- [
            {Snapshot.from_coverage([]), "tenant_scope: No tables found", "tl-chip--warning"},
            {Snapshot.from_coverage([{:expected_uncovered, "schema_migrations"}]),
             "tenant_scope: Ready", "tl-chip--muted"},
            {Snapshot.from_coverage([{:uncovered, "orders"}]),
             "tenant_scope: Not ready (1 table)", "tl-chip--warning"},
            {Snapshot.from_coverage([{:uncovered, "orders"}, {:uncovered, "members"}]),
             "tenant_scope: Not ready (2 tables)", "tl-chip--warning"}
          ] do
        html = render_header(%{coverage: snapshot, coverage_schema: "tenant_scope"})
        status = tag_by_test_id!(html, "coverage-status")

        assert chip_text(html) == label
        assert status =~ chip
        assert status =~ "Other schemas were not checked."
        refute html =~ "All tables captured"
      end

      not_inspected = render_header(%{coverage: Snapshot.empty(nil), coverage_schema: nil})
      assert not_inspected =~ "Coverage not inspected"
      refute not_inspected =~ ": Ready"
    end

    test "the chip title states what was checked and when, in UTC" do
      alias Threadline.OperatorSurface.Coverage.Snapshot
      alias Threadline.OperatorSurface.Presentation

      checked_at = @coverage.last_checked_at
      time = Presentation.human_time(checked_at)
      assert time =~ "UTC"

      for {attrs, title} <- [
            {%{coverage: @coverage},
             "Schema tenant_scope, checked #{time}. Other schemas were not checked."},
            {%{coverage: %{@coverage | error: "boom"}, error: "boom"},
             "Couldn't check schema tenant_scope. Last result: #{time}."},
            {%{coverage: %{Snapshot.empty(nil) | error: "boom"}, error: "boom"},
             "Couldn't check schema tenant_scope. No result yet."},
            {%{coverage: Snapshot.empty(nil)}, "No schema has been checked."}
          ] do
        html = render_header(Map.put(attrs, :coverage_schema, "tenant_scope"))

        assert chip_attribute(html, "title") == [title]
        refute html =~ "stale (last checked"
      end
    end

    test "only the schema span can truncate; the result is its own span" do
      html = render_header(%{coverage: @coverage, coverage_schema: "tenant_scope"})
      document = LazyHTML.from_fragment(html)

      assert LazyHTML.text(LazyHTML.query(document, ".tl-topbar__coverage-schema")) ==
               "tenant_scope"

      assert LazyHTML.text(LazyHTML.query(document, ".tl-topbar__coverage-result")) == ": Ready"
      assert chip_text(html) == "tenant_scope: Ready"
      assert chip_attribute(html, "data-coverage-schema") == ["tenant_scope"]
    end

    test "a coverage value without a status never reads Ready" do
      html = render_header(%{coverage: %{last_checked_at: ~U[2026-06-04 00:00:00Z]}})

      assert html =~ "Coverage not inspected"
      refute html =~ ": Ready"
    end

    test "unavailable and stale badges retain scope without rendering backend diagnostics" do
      alias Threadline.OperatorSurface.Coverage.Snapshot
      canary = "SELECT hidden FROM private_table -- private-251-backend-canary"

      for checked_at <- [nil, ~U[2026-06-04 00:00:00Z]] do
        snapshot = %{Snapshot.empty(checked_at) | error: canary}

        html =
          render_header(%{coverage: snapshot, error: canary, coverage_schema: "tenant_scope"})

        assert chip_text(html) == "tenant_scope: Couldn't check"
        assert html =~ "coverage?schema=tenant_scope"
        refute html =~ canary
        refute html =~ "private-251-backend-canary"
        refute html =~ "All tables captured"
      end
    end

    test "renders grouped rail IA and preserved header affordances" do
      html = render_header()

      assert nav_root_count(html) == 1
      assert html =~ ~s|href="/audit/timeline"|
      assert html =~ ~s|class="tl-topbar__brand"|
      assert html =~ ~s|aria-label="Threadline Admin home"|
      assert Regex.scan(~r/aria-label="Threadline Admin home"/, html) |> length() == 1
      assert_supplied_logo_pair(html)
      assert html =~ ~s|href="#tl-main"|
      assert html =~ ~s|data-testid="operator-nav-shell"|
      assert html =~ ~s|aria-label="Audit navigation"|

      assert html =~
               ~s|<details id="tl-shell-nav-disclosure-page" class="tl-shell-nav__disclosure" phx-update="ignore">|

      assert html =~ ~s|class="tl-shell-nav__toggle"|
      assert html =~ ~s|aria-controls="tl-shell-nav-panel"|
      assert html =~ ">Audit navigation</summary>"
      assert html =~ ~s|id="tl-shell-nav-panel"|
      refute html =~ ~s|class="tl-shell-nav__overview"|
      refute html =~ ~s|data-testid="operator-nav-overview"|
      assert html =~ ~s|data-testid="operator-scope"|
      assert html =~ "Scoped access"
      assert chip_text(html) == "public: Ready"

      for {id, label} <- [
            {"tl-shell-nav-find", "Investigate"},
            {"tl-shell-nav-verify", "Audit readiness"},
            {"tl-shell-nav-prove", "Results & exports"}
          ] do
        assert html =~ ~s|id="#{id}"|
        assert html =~ ">#{html_label(label)}</h2>"
      end

      for old_label <- ["Find", "Verify", "Prove"] do
        refute html =~ ">#{old_label}</h2>"
      end

      assert_nav_href(html, :timeline, "/audit/timeline")
      assert_nav_href(html, :coverage, "/audit/coverage")
      assert_nav_href(html, :evidence, "/audit/evidence")
      assert_nav_href(html, :policy, "/audit/policy/redaction")
      assert_nav_href(html, :retention, "/audit/policy/retention")
      assert_nav_href(html, :exports, "/audit/exports")

      for page <- [:timeline, :coverage, :evidence, :policy, :retention, :exports] do
        assert html =~ ~s|data-testid="operator-nav-#{page}"|
      end
    end

    test "support scope explains the read-only organization view and hidden admin areas" do
      html =
        render_header(%{
          scope: %{access: :support_read_only},
          coverage_enabled: false,
          policy_enabled: false,
          evidence_enabled: false,
          exports_enabled: false
        })

      assert html =~ "Read-only support access"
      assert html =~ "records in your organization"
      assert html =~ "Coverage, Results, Redaction, Retention, and Exports"
      refute html =~ ~s|data-testid="operator-nav-coverage"|
      refute html =~ ~s|data-testid="operator-nav-exports"|
    end

    test "supplied lockups preserve source geometry and colors without duplicate names" do
      html = render_header()

      for {variant, filename} <- [
            {"dark", "threadline-lockup-dark.svg"},
            {"light", "threadline-lockup-light.svg"}
          ] do
        source = File.read!(Path.join([@root, "brand", "assets", "logo", filename]))
        rendered = rendered_logo!(html, variant)

        assert rendered["attributes"] =~ ~s|aria-hidden="true"|
        assert rendered["attributes"] =~ ~s|focusable="false"|
        refute rendered["attributes"] =~ ~s|role="img"|
        refute rendered["body"] =~ "<title>"
        assert source_view_box(source) == rendered_view_box(rendered["attributes"])
        assert source_paths(source) == rendered_paths(rendered["body"])
        assert length(rendered_paths(rendered["body"])) == 3
      end
    end

    test "renders immediate native POST display preferences with stable CSRF and pressed state" do
      html = render_header(%{theme: "system", time: "local"})

      assert html =~ ~s|action="/audit/theme"|
      assert html =~ ~s|method="post"|
      assert html =~ ~s|name="_csrf_token"|
      assert html =~ ~s|id="tl-shell-nav-display" class="tl-shell-nav__label">Display</h2>|
      assert html =~ ~s|class="tl-theme-picker__selected"|
      refute html =~ "✓"

      theme_buttons =
        Regex.scan(~r/<button\b[^>]*name="theme"[^>]*>.*?<\/button>/s, html)
        |> Enum.map(&List.first/1)

      assert length(theme_buttons) == 3

      for {value, label} <- [{"system", "System"}, {"light", "Light"}, {"dark", "Dark"}] do
        [button] = Enum.filter(theme_buttons, &String.contains?(&1, ~s|value="#{value}"|))

        assert button =~ ~s|type="submit"|
        assert button =~ ~r/aria-pressed="(?:true|false)"/
        assert button =~ ~s|aria-label="#{label}"|
        assert button =~ ~s|class="tl-icon tl-theme-picker__icon"|
      end

      assert Enum.count(theme_buttons, &String.contains?(&1, ~s|aria-pressed="true"|)) == 1

      assert Enum.any?(theme_buttons, fn button ->
               String.contains?(button, ~s|value="system"|) and
                 String.contains?(button, ~s|aria-pressed="true"|)
             end)

      time_buttons =
        Regex.scan(~r/<button\b[^>]*name="time"[^>]*>.*?<\/button>/s, html)
        |> Enum.map(&List.first/1)

      assert length(time_buttons) == 2
      assert Enum.count(time_buttons, &String.contains?(&1, ~s|aria-pressed="true"|)) == 1

      assert Enum.any?(time_buttons, fn button ->
               String.contains?(button, ~s|value="local"|) and
                 String.contains?(button, ~s|aria-pressed="true"|)
             end)

      refute html =~ ~s|Apply theme|
      refute html =~ ~s|type="radio"|
      refute html =~ ~s|onclick=|
      refute html =~ ~s|localStorage|
    end

    test "uses current atom as the single aria-current source" do
      for page <- [:timeline, :coverage, :evidence, :policy, :retention, :exports] do
        html = render_header(%{current: page})
        tag = nav_tag!(html, page)

        assert aria_current_count(html) == 1
        assert tag =~ ~s|aria-current="page"|
        assert tag =~ "tl-shell-nav__item--active"
      end
    end

    test "Timeline current marks the landing active and keeps the brand on Timeline" do
      html = render_header(%{current: :timeline})
      tag = nav_tag!(html, :timeline)

      assert html =~ ~s|class="tl-topbar__brand" href="/audit/timeline"|
      assert aria_current_count(html) == 1
      assert tag =~ ~s|aria-current="page"|
      assert tag =~ "tl-shell-nav__item--active"

      for page <- [:coverage, :evidence, :policy, :retention, :exports] do
        refute nav_tag!(html, page) =~ "tl-shell-nav__item--active"
      end
    end

    test "keeps Exports as a normal Results & exports destination" do
      html = render_header()

      refute html =~ ~s|class="tl-topbar__nav-handoff"|
      assert html =~ ~s|data-testid="operator-nav-exports"|
      assert_nav_href(html, :exports, "/audit/exports")
    end

    test "feature flags remove only governed destinations and preserve header affordances" do
      html = render_header(%{coverage_enabled: false})

      refute html =~ ~s|data-testid="operator-nav-coverage"|
      refute html =~ ~s|data-testid="operator-nav-group-readiness"|
      refute html =~ ">Audit readiness</h2>"
      refute html =~ "All tables captured"
      refute html =~ ~s|data-testid="operator-nav-overview"|
      assert html =~ ">Investigate</h2>"
      assert html =~ ">Results & exports</h2>"
      assert html =~ ~s|data-testid="operator-nav-exports"|
      assert_preserved_affordances(html)

      html = render_header(%{evidence_enabled: false})

      refute html =~ ~s|data-testid="operator-nav-evidence"|
      refute html =~ ~s|data-testid="operator-nav-overview"|
      assert html =~ ~s|data-testid="operator-nav-policy"|
      assert html =~ ~s|data-testid="operator-nav-retention"|
      assert html =~ ~s|data-testid="operator-nav-exports"|
      assert_preserved_affordances(html)

      html = render_header(%{policy_enabled: false})

      refute html =~ ~s|data-testid="operator-nav-policy"|
      refute html =~ ~s|data-testid="operator-nav-retention"|
      refute html =~ ~s|data-testid="operator-nav-overview"|
      assert html =~ ~s|data-testid="operator-nav-evidence"|
      assert html =~ ~s|data-testid="operator-nav-exports"|
      assert_preserved_affordances(html)

      html = render_header(%{exports_enabled: false})

      refute html =~ ~s|data-testid="operator-nav-exports"|
      refute html =~ ~s|data-testid="operator-nav-overview"|
      assert html =~ ~s|data-testid="operator-nav-evidence"|
      assert html =~ ~s|data-testid="operator-nav-policy"|
      assert html =~ ~s|data-testid="operator-nav-retention"|
      assert_preserved_affordances(html)
    end

    test "feature-gated navigation groups expose stable source IDs" do
      html = render_header()

      assert html =~ ~s|data-testid="operator-nav-group-investigate"|
      assert html =~ ~s|data-testid="operator-nav-group-readiness"|
      assert html =~ ~s|data-testid="operator-nav-group-evidence"|
      assert html =~ ~s|data-testid="operator-nav-group-display"|

      html = render_header(%{coverage_enabled: false})

      assert html =~ ~s|data-testid="operator-nav-group-investigate"|
      refute html =~ ~s|data-testid="operator-nav-group-readiness"|
      assert html =~ ~s|data-testid="operator-nav-group-evidence"|
      assert html =~ ~s|data-testid="operator-nav-group-display"|

      html =
        render_header(%{
          evidence_enabled: false,
          policy_enabled: false,
          exports_enabled: false
        })

      assert html =~ ~s|data-testid="operator-nav-group-investigate"|
      assert html =~ ~s|data-testid="operator-nav-group-readiness"|
      refute html =~ ~s|data-testid="operator-nav-group-evidence"|
      refute html =~ ">Results &amp; exports</h2>"
      assert html =~ ~s|data-testid="operator-nav-group-display"|
    end

    defp render_header(overrides \\ %{}) do
      assigns =
        Map.merge(
          %{
            coverage: @coverage,
            base_path: "/audit",
            coverage_enabled: true,
            policy_enabled: true,
            evidence_enabled: true,
            exports_enabled: true,
            current: nil,
            scoped: true
          },
          overrides
        )

      render_component(&SurfaceHeader.surface_header/1, assigns)
    end

    defp chip_text(html) do
      html
      |> LazyHTML.from_fragment()
      |> LazyHTML.query(~s([data-testid="coverage-status"]))
      |> LazyHTML.text()
      |> String.trim()
    end

    defp chip_attribute(html, name) do
      html
      |> LazyHTML.from_fragment()
      |> LazyHTML.query(~s([data-testid="coverage-status"]))
      |> LazyHTML.attribute(name)
    end

    defp nav_tag!(html, page) do
      tag_by_test_id!(html, "operator-nav-#{page}")
    end

    defp tag_by_test_id!(html, test_id) do
      pattern = ~r/<a[^>]*data-testid="#{test_id}"[^>]*>/

      case Regex.run(pattern, html) do
        [tag] -> tag
        nil -> flunk("expected #{test_id} link in:\n#{html}")
      end
    end

    defp aria_current_count(html) do
      ~r/aria-current="page"/
      |> Regex.scan(html)
      |> length()
    end

    defp nav_root_count(html) do
      ~r/<nav[^>]*data-testid="operator-nav-shell"[^>]*aria-label="Audit navigation"[^>]*>/
      |> Regex.scan(html)
      |> length()
    end

    defp assert_nav_href(html, page, href) do
      assert nav_tag!(html, page) =~ ~s|href="#{href}"|
    end

    defp html_label(label) do
      label
    end

    defp assert_preserved_affordances(html) do
      assert html =~ ~s|class="tl-topbar__brand" href="/audit/timeline"|
      assert html =~ ~s|aria-label="Threadline Admin home"|
      assert html =~ ~s|href="#tl-main"|
      assert html =~ ~s|data-testid="operator-nav-timeline"|
      refute html =~ ~s|data-testid="operator-nav-overview"|
      assert html =~ ~s|data-testid="operator-scope"|
    end

    defp assert_supplied_logo_pair(html) do
      assert length(
               Regex.scan(
                 ~r/<svg class="tl-topbar__brand-logo tl-topbar__brand-logo--dark"/,
                 html
               )
             ) == 1

      assert length(
               Regex.scan(
                 ~r/<svg class="tl-topbar__brand-logo tl-topbar__brand-logo--light"/,
                 html
               )
             ) == 1

      assert html =~ ~s|class="tl-topbar__brand-lockups"|
    end

    defp rendered_logo!(html, variant) do
      pattern =
        ~r/<svg class="tl-topbar__brand-logo tl-topbar__brand-logo--#{variant}"(?<attributes>[^>]*)>(?<body>.*?)<\/svg>/s

      case Regex.named_captures(pattern, html) do
        %{"attributes" => attributes, "body" => body} ->
          %{"attributes" => attributes, "body" => body}

        nil ->
          flunk("expected rendered #{variant} lockup in:\n#{html}")
      end
    end

    defp source_view_box(source) do
      Regex.run(~r/<svg[^>]*viewBox="([^"]+)"/, source, capture: :all_but_first)
      |> List.first()
    end

    defp rendered_view_box(attributes) do
      Regex.run(~r/\bviewBox="([^"]+)"/, attributes, capture: :all_but_first)
      |> List.first()
    end

    defp source_paths(source),
      do: Regex.scan(~r/<path\b[^>]*\/>/, source, capture: :first) |> List.flatten()

    defp rendered_paths(body),
      do: Regex.scan(~r/<path\b[^>]*\/>/, body, capture: :first) |> List.flatten()
  end
end
