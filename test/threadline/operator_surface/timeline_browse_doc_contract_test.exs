defmodule Threadline.OperatorSurface.TimelineBrowseDocContractTest do
  @moduledoc false
  use ExUnit.Case, async: true

  alias Threadline.Query.OptionKeys
  alias Threadline.Test.SourceFamily

  @router_path "lib/threadline/operator_surface/router.ex"
  @lv_path "lib/threadline/operator_surface/live/timeline_live.ex"
  @transaction_lv_path "lib/threadline/operator_surface/live/transaction_live.ex"
  @actor_lv_path "lib/threadline/operator_surface/live/actor_live.ex"

  # --- BROWSE-04: route literals ---
  # The Operator Home (StartLive) is the surface root; the timeline browse view
  # moved to "<surface>/timeline" so the default landing orients the operator
  # (GDS task launcher) instead of assuming every visitor wants the timeline.

  test "router declares the Operator Home at the surface root" do
    router_src = File.read!(@router_path)

    assert String.contains?(router_src, ~s|live("/", StartLive, :index)|),
           "expected #{@router_path} to declare `live(\"/\", StartLive, :index)` inside the live_session :threadline scope"
  end

  test "router declares the timeline browse live route at /timeline" do
    router_src = File.read!(@router_path)

    assert String.contains?(router_src, ~s|live("/timeline", TimelineLive, :index)|),
           "expected #{@router_path} to declare `live(\"/timeline\", TimelineLive, :index)` inside the live_session :threadline scope"
  end

  # --- BROWSE-04: ARIA labels ---

  test "timeline live form exposes ARIA labels for every filter input" do
    live_src = SourceFamily.read!(@lv_path)

    # Each label asserted individually so CI output pinpoints which label regressed
    # Replaced naked aria-label asserts with label attribute assertions since UI.Form.field renders native `<label>` wrapping.
    assert String.contains?(live_src, ~s|label="From (UTC)"|),
           "missing label for filter input 'from'"

    assert String.contains?(live_src, ~s|label="To (UTC)"|),
           "missing label for filter input 'to'"

    assert String.contains?(live_src, ~s|label="Table"|),
           "missing label for filter input 'table'"

    assert String.contains?(live_src, ~s|label="Actor kind"|),
           "missing label for filter input 'actor kind'"

    assert String.contains?(live_src, ~s|label="Actor ID"|),
           "missing label for filter input 'actor id'"

    assert String.contains?(live_src, ~s|label="Request or job ID"|),
           "missing label for filter input 'request or job ID'"
  end

  # --- BROWSE-04: filter-key parity (LOAD-BEARING) ---

  test "filter form key list matches Threadline.Query allowlist exactly (BROWSE-04 parity guarantee)" do
    live_src = SourceFamily.read!(@lv_path)

    lib_keys =
      OptionKeys.filters(:timeline)
      |> Enum.map(&Atom.to_string/1)
      |> MapSet.new()
      # :repo is socket-injected, not URL-supplied
      |> MapSet.delete("repo")

    # Extract form filter keys from LV source
    form_keys =
      Regex.scan(~r/name="filter\[(\w+)\]"/, live_src)
      |> Enum.map(fn [_, k] -> k end)
      |> MapSet.new()

    # Collapse actor_kind + actor_id → actor_ref for parity
    form_keys_collapsed =
      form_keys
      |> MapSet.delete("actor_kind")
      |> MapSet.delete("actor_id")
      |> MapSet.put("actor_ref")

    assert form_keys_collapsed == lib_keys,
           """
           Filter form keys diverged from Threadline.Query allowlist.
           Form (after actor_kind+actor_id→actor_ref collapse): #{inspect(MapSet.to_list(form_keys_collapsed) |> Enum.sort())}
           Lib  (allowlist minus :repo):                        #{inspect(MapSet.to_list(lib_keys) |> Enum.sort())}
           Update the canonical Threadline.Query.OptionKeys filter list or the
           form's name="filter[…]" inputs so they agree.
           """

    # Belt + braces: assert the explicit six raw form keys are present
    for key <- ~w(from to table_schema table actor_kind actor_id correlation_id) do
      assert String.contains?(live_src, ~s|name="filter[#{key}]"|),
             "missing filter input name=\"filter[#{key}]\""
    end
  end

  # --- BROWSE-04: file-scope Code.ensure_loaded? gate ---

  test "timeline live module is wrapped in file-scope Code.ensure_loaded? gate" do
    live_src = File.read!(@lv_path)
    first_line = live_src |> String.split("\n") |> hd()

    assert first_line == "if Code.ensure_loaded?(Phoenix.LiveView) do",
           "expected line 1 of #{@lv_path} to be the Sentry-idiom file-scope gate, got: #{inspect(first_line)}"
  end

  # --- BROWSE-04: native widgets (no custom date-pickers, no custom selects) ---

  test "timeline live uses native datetime-local input for from/to and native select for actor_kind" do
    live_src = SourceFamily.read!(@lv_path)

    assert String.contains?(live_src, ~s|type="datetime-local"|),
           "expected LV to use native <input type=\"datetime-local\"> per D-09 / BROWSE-03 (no custom date pickers)"

    assert String.contains?(live_src, ~s|name="filter[actor_kind]"|) and
             String.contains?(live_src, ~s|type="select"|),
           "expected LV to use native <select> for actor_kind per D-09 / BROWSE-03 (no custom dropdown widgets)"
  end

  test "timeline command puts advanced filters in a disclosure inside the search form" do
    live_src = SourceFamily.read!(@lv_path)

    [form_src] =
      Regex.run(~r/<form id=\{@form_id\}.*?<\/form>/s, live_src) ||
        flunk("could not find timeline-filters form in #{@lv_path}")

    assert Regex.scan(~r/name="filter\[([^\]]+)\]"/, form_src, capture: :all_but_first)
           |> List.flatten() == ~w(table actor_kind actor_id from to)

    assert form_src =~ ~s(class="tl-filter-disclosure tl-timeline-more-filters")
    assert form_src =~ "open={@open?}"
    # The LiveView holds the state. Without it, an active advanced filter opens it.
    assert live_src =~ "do: Helpers.advanced_filter_count(assigns.filters_raw) > 0"
    assert form_src =~ "<.advanced_filters"

    for key <- ~w(table_schema correlation_id) do
      refute String.contains?(form_src, ~s|name="filter[#{key}]"|),
             "advanced filter #{key} must stay out of the first-viewport form"

      assert field_src = field_source(live_src, key),
             "expected advanced filter #{key} to exist in the inline disclosure"

      refute String.contains?(field_src, "form={@form_id}")
    end

    assert String.contains?(live_src, ~s|attr(:form_id, :string, default: "timeline-filters")|)
  end

  defp field_source(src, key) do
    pattern =
      ~r/<UI\.Form\.field\b(?=[^>]*\bname="filter\[#{Regex.escape(key)}\]")[^>]*\/>/s

    case Regex.run(pattern, src) do
      [field] -> field
      _ -> nil
    end
  end

  test "Timeline opens known record keys through record lookup without route churn" do
    live_src = SourceFamily.read!(@lv_path)

    assert String.contains?(live_src, "String.trim(table)"),
           "record lookup must trim the selected table"

    assert String.contains?(live_src, "encode_segment"),
           "row-history route segments must be encoded before entering /rows/:table/:record_id"

    assert String.contains?(
             live_src,
             ~s|phx-submit={if !@editable_preview, do: "open-row-history"}|
           )

    assert String.contains?(
             live_src,
             "Helpers.row_history_path(base_path, table, record_id, filters,"
           )

    refute String.contains?(live_src, ~s|data-testid="timeline-row-history-link"|)

    router_src = File.read!(@router_path)

    assert String.contains?(
             router_src,
             ~s|live("/rows/:table/:record_id", RowHistoryLive, :show)|
           )

    assert String.contains?(router_src, ~s|live("/transactions/:id", TransactionLive, :show)|)
  end

  # --- BROWSE-04: phx-change prohibition (D-04 / F-6 / Pitfall 3) ---

  test "timeline live form contains no phx-change attribute (D-04 explicit Apply only)" do
    live_src = SourceFamily.read!(@lv_path)

    refute String.contains?(live_src, "phx-change="),
           """
           Filter form must use phx-submit only (per CONTEXT.md D-04 + RESEARCH Pitfall 3).
           Per-keystroke push_patch inflates browser history, breaking BROWSE-03 back/forward semantics.
           If you genuinely need a UI-only toggle (e.g. disable actor_id when actor_kind=anonymous),
           do it via render-time conditional `disabled={...}` — not via phx-change.
           """
  end

  # --- BROWSE-03: replace-style default-window canonicalization (no extra history entry) ---

  test "default-window canonicalization push_patches with replace: true (no extra history entry on bare /audit)" do
    live_src = SourceFamily.read!(@lv_path)

    # The bare /audit → /audit?from=...&to=... patch must use replace: true so the
    # browser back button returns to the page before /audit, not to a bare /audit step.
    # LiveViewTest cannot observe the browser history stack directly; this source-level
    # assertion locks the LV contract that delivers correct history behavior.
    assert String.contains?(live_src, "replace: true"),
           """
           Expected #{@lv_path} default-window push_patch to include `replace: true`.
           Without it, opening /audit creates an extra history entry, breaking BROWSE-03's
           back-button contract (back from canonicalized /audit?from=...&to=... should
           return to the page BEFORE /audit, not to bare /audit).
           """
  end

  # --- D-02/D-13: Timeline back-link present on sibling LVs ---
  #
  # Phase 175-03 (NAV-01/D-13) replaced the bespoke "← Timeline" back-link inside the
  # "Investigation path" landmark with a location-based breadcrumb whose root link is
  # labelled "Timeline" (no arrow glyph) and rendered through UI.Page.page_header. The
  # contract intent — a Timeline escape hatch rooted in the page header — is unchanged;
  # the literal is now the breadcrumb root crumb threaded into page_header.

  test "TransactionLive header contains Timeline breadcrumb root link" do
    src = File.read!(@transaction_lv_path)

    assert src =~ "Helpers.retained_timeline_context"
    assert src =~ "timeline_return_path(surface_root(base_path), timeline_context_query)"

    assert String.contains?(
             src,
             ~S|%{label: "Timeline", href: @timeline_return_path}|
           ),
           "expected #{@transaction_lv_path} to root its page_header breadcrumb at Timeline (D-13)"
  end

  test "ActorLive header contains Timeline breadcrumb root link" do
    src = File.read!(@actor_lv_path)

    assert String.contains?(src, ~S|%{label: "Timeline", href: "#{@base_path}/timeline"}|),
           "expected #{@actor_lv_path} to root its page_header breadcrumb at Timeline (D-13)"
  end

  test "ActorLive not_found branch contains Timeline button escape hatch" do
    src = File.read!(@actor_lv_path)

    assert String.contains?(src, ~S|navigate={"#{@base_path}/timeline"}|)
    assert String.contains?(src, ~s|name={:arrow_left} class="tl-button__icon"|)
  end
end
