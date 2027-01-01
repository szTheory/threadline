if Code.ensure_loaded?(Phoenix.LiveView) do
  defmodule Threadline.OperatorSurface.CoverageLiveTest.Auth do
    def authorize(_), do: Application.get_env(:threadline, :test_allow_coverage, true)
  end

  defmodule Threadline.OperatorSurface.CoverageLiveTest.Router do
    use Threadline.OperatorSurfaceTest.Router

    alias Threadline.OperatorSurface.CoverageLiveTest.Auth

    scope "/" do
      pipe_through(:browser)

      Threadline.OperatorSurface.Router.threadline_operator_surface("/audit",
        adopter_acknowledges_unauthenticated: true,
        coverage_authorize_fn: &Auth.authorize/1
      )
    end
  end

  defmodule Threadline.OperatorSurface.CoverageLiveTest.Endpoint do
    use Threadline.OperatorSurfaceTest.Endpoint,
      router: Threadline.OperatorSurface.CoverageLiveTest.Router
  end

  defmodule Threadline.OperatorSurface.CoverageLiveTest do
    # async: false because Application.put_env(:threadline, :coverage_poll_ms, ...)
    # is process-shared (Pitfall 13 test seam).
    use ExUnit.Case, async: false

    use Threadline.OperatorSurfaceCase,
      endpoint: Threadline.OperatorSurface.CoverageLiveTest.Endpoint

    alias Ecto.Adapters.SQL
    alias Threadline.Capture.TriggerSQL
    alias Threadline.Health.{Finding, TriggerFindings, Verdict}
    alias Threadline.OperatorSurface.Coverage.Snapshot
    alias Threadline.OperatorSurface.Live.CoverageLive
    alias Threadline.OperatorSurface.Live.CoverageLive.Components
    alias Threadline.OperatorSurface.Presentation
    alias Threadline.Test.LegacyTriggerSQL

    @next_step "Apply each fix outside Threadline, then select Check again."

    setup_all do
      # Pitfall 13 test seam — lower the poll interval to the floor so on_mount
      # doesn't raise (the floor is 5_000 ms; below that ArgumentError).
      original_interval = Application.get_env(:threadline, :coverage_poll_ms)
      Application.put_env(:threadline, :coverage_poll_ms, 5_000)

      on_exit(fn ->
        if original_interval do
          Application.put_env(:threadline, :coverage_poll_ms, original_interval)
        else
          Application.delete_env(:threadline, :coverage_poll_ms)
        end
      end)

      start_endpoint!(@endpoint)
      :ok
    end

    setup do
      {:ok, conn: build_conn()}
    end

    describe "shared coverage verdict component" do
      test "preserves inspected empty, not-ready, tracked-ready, and ready presentation branches",
           %{conn: conn} do
        checked_at = ~U[2026-05-26 14:30:00Z]

        cases = [
          {Snapshot.from_coverage([], last_checked_at: checked_at), "public", "empty", nil,
           "No tables found"},
          {Snapshot.from_coverage([{:uncovered, "orders"}], last_checked_at: checked_at),
           "tenant_a", "not-ready", "tl-chip--danger", "Not ready"},
          {Snapshot.from_coverage(
             [{:covered, "orders"}, {:expected_uncovered, "schema_migrations"}],
             last_checked_at: checked_at
           ), "public", "tracked-ready", "tl-chip--success", "Ready"},
          {Snapshot.from_coverage([{:covered, "orders"}], last_checked_at: checked_at), "public",
           "ready", "tl-chip--success", "Ready"}
        ]

        for {snapshot, schema, status, chip, label} <- cases do
          html =
            render_component(&Components.coverage_verdict/1, %{snapshot: snapshot, schema: schema})

          assert html =~ "tl-coverage-verdict--#{status}"
          assert html =~ label

          if chip do
            assert html =~ chip
            assert html =~ "Coverage for #{schema}"
          else
            assert html =~ "Schema #{schema} has no tables to check. Choose another schema."
            refute html =~ "Coverage for #{schema}"
            refute html =~ "<dl"
          end

          if status in ["tracked-ready", "ready"],
            do: refute(html =~ "tl-coverage-verdict__next-step")
        end

        inspected_empty = Snapshot.from_coverage([], last_checked_at: checked_at)
        assert Components.empty_snapshot?(inspected_empty)
        refute Components.empty_snapshot?(Snapshot.empty(nil))
        refute Components.empty_snapshot?(Snapshot.from_coverage([], last_checked_at: nil))

        {:ok, view, mounted_html} = live(conn, "/audit/coverage?schema=public")
        assigns = :sys.get_state(view.pid).socket.assigns

        shared_html =
          render_component(&Components.coverage_verdict/1, %{
            snapshot: assigns.coverage_for_schema,
            schema: assigns.schema_param
          })

        assert coverage_verdict_region(mounted_html) == coverage_verdict_region(shared_html)
      end
    end

    describe "next step on the coverage summary" do
      test "says the same for a Needs a fix or Not covered result, and nothing for Ready" do
        for {coverage, broken, sentence} <- [
              {[{:uncovered, "orders"}], [], @next_step},
              {[{:covered, "orders"}], ["orders"], @next_step},
              {[{:covered, "orders"}, {:uncovered, "members"}], ["orders"], @next_step},
              {[{:covered, "orders"}], [], ""}
            ] do
          html =
            render_component(&Components.coverage_verdict/1, %{
              snapshot: snapshot_with_errors("tenant_a", coverage, broken),
              schema: "tenant_a"
            })

          assert text_of(html, ".tl-coverage-verdict__next-step") == sentence
        end
      end
    end

    describe "mount /audit/coverage" do
      test "declares the schema selector as its form capability" do
        source = File.read!("lib/threadline/operator_surface/live/coverage_live.ex")

        assert source =~
                 ~s(@ui_form_policy {:has_forms, "schema selector owning ?schema= URL state"})
      end

      test "renders unsupported state if coverage is disabled", %{conn: conn} do
        Application.put_env(:threadline, :test_allow_coverage, false)
        on_exit(fn -> Application.put_env(:threadline, :test_allow_coverage, true) end)
        {:ok, _view, html} = live(conn, "/audit/coverage")
        assert html =~ "Coverage isn’t turned on"
        assert html =~ "Your app hasn’t enabled Coverage."
        refute html =~ "support lane"
        assert html =~ "mix threadline.health.coverage"
      end

      test "COV-01/COV-02 renders one selected-schema readiness verdict before table triage",
           %{conn: conn} do
        {:ok, _view, html} = live(conn, "/audit/coverage")

        assert html =~ "Audit coverage"
        assert html =~ "Selected-schema audit readiness and table-level capture gaps."
        assert html =~ ~s|aria-label="Selected schema readiness"|
        assert html =~ ~s|class="tl-coverage-verdict|
        # Density (197-02): "Selected schema readiness" now lives only in the section's
        # aria-label — the visible eyebrow self-label was removed.
        assert html =~ "Selected schema readiness"
        refute html =~ ~s|class="tl-coverage-verdict__eyebrow"|
        assert html =~ "public"
        # Density (197-02): schema + last-checked live in the page-header meta only;
        # the verdict's "selected schema: … · Checked …" meta line was removed.
        assert html =~ "Schema: public"
        assert html =~ "Checked"
        refute html =~ "selected schema:"
        refute html =~ ~s|class="tl-coverage-verdict__meta"|
        assert html =~ "Covered"
        assert html =~ "Needs a fix"
        assert html =~ "Not covered"
        assert html =~ "Expected gaps"

        assert html =~ @next_step

        assert html =~ ~s|aria-label="Coverage schema"|
        assert html =~ ~s|name="schema"|
        assert html =~ "Apply schema"
        assert html =~ ~s|class="tl-button tl-button--secondary"|

        assert html =~ ~s|data-testid="coverage-table"|
        assert String.contains?(html, ~s|aria-label="Selected schema readiness"|)
        assert String.contains?(html, ~s|data-testid="coverage-table"|)

        assert :binary.match(html, ~s|aria-label="Selected schema readiness"|) <
                 :binary.match(html, ~s|data-testid="coverage-table"|)

        # The table headers (D-32d locked literals)
        assert html =~ "<th>TABLE</th>"
        assert html =~ "<th>STATUS</th>"
        assert html =~ "<th>DETAILS</th>"

        assert html =~ ">Expected gap<"
        assert html =~ ">Covered<"
        assert html =~ "schema_migrations"
        assert html =~ "Not recorded by default."
        refute html =~ "capture is complete"
        refute html =~ "complete timeline answers"
        refute html =~ "Open timeline"
        refute html =~ ~s|aria-label="Audit readiness"|
        refute html =~ ~s|aria-label="Coverage summary"|
        refute html =~ ~s|aria-label="Coverage remediation"|
      end

      test "uncovered rows render Add capture disclosure with command and verify follow-up",
           %{conn: conn} do
        {:ok, _view, html} = live(conn, "/audit/coverage")

        assert html =~ "Add capture"
        assert html =~ ~s|<details class="tl-row-action tl-row-action--capture">|
        assert html =~ ~s|<summary class="tl-row-action__summary" phx-click="toggle-fix"|
        assert html =~ ~s|class="tl-command-copy"|
        assert html =~ "mix threadline.gen.triggers --tables public."

        assert html =~ "Apply the migration, then select Check again."

        assert html =~ ~s|data-tl-copy="mix threadline.gen.triggers --tables public.|
        assert html =~ ~s|aria-label="Copy command for public.|
        refute html =~ ~s|<span class="tl-remediation__action">Add capture</span>|

        assert html =~ @next_step
        refute html =~ "mix threadline.verify_coverage"
        refute html =~ "apply the generated migration"

        row_actions =
          Regex.scan(~r/<td data-label="DETAILS" class="tl-table__actions">(.*?)<\/td>/s, html)
          |> Enum.map(fn [_, action_html] -> action_html end)

        assert row_actions != []
        refute Enum.any?(row_actions, &String.contains?(&1, "Timeline may be incomplete"))
      end

      test "expected-gap rows use expected styling and do not render Add capture", %{conn: conn} do
        {:ok, _view, html} = live(conn, "/audit/coverage")

        expected_row =
          Regex.run(~r/<tr class="tl-table__row--expected".*?<\/tr>/s, html)
          |> List.first()

        assert expected_row =~ "Expected gap"
        assert expected_row =~ "tl-chip--warning"
        refute expected_row =~ "Add capture"
        refute expected_row =~ "tl-row-action--capture"
        refute expected_row =~ "mix threadline.gen.triggers --tables"
      end

      # Density (197-02, signal-to-chrome): the verdict's visible "Selected schema
      # readiness" eyebrow self-label and its "selected schema: … · Checked …" meta
      # line were removed. The not-ready state is carried by the semantic modifier +
      # danger chip and the heading; the section name lives in the aria-label; schema
      # and last-checked live in the page-header meta.
      test "carries not-ready state in the verdict modifier and danger chip, not restated labels",
           %{conn: conn} do
        {:ok, _view, html} = live(conn, "/audit/coverage")

        # Surviving semantic carriers of the danger state.
        assert html =~ "tl-coverage-verdict--not-ready"
        assert html =~ "tl-chip--danger"
        assert html =~ "Coverage for public"
        assert html =~ "Not ready"

        # Removed restatements, and where each duty now lives:
        # - eyebrow self-label -> section aria-label
        refute html =~ ~s|class="tl-coverage-verdict__eyebrow"|
        # - verdict meta line (schema + Checked) -> page-header meta
        refute html =~ "selected schema:"
        refute html =~ ~s|class="tl-coverage-verdict__meta"|
        assert html =~ "Schema: public"
        assert html =~ "Checked"
      end

      test "expected-gap metric remains present without footer repetition", %{conn: conn} do
        {:ok, _view, html} = live(conn, "/audit/coverage")

        assert html =~ ">Expected gaps<"
        refute html =~ ~r/Coverage: \d+ covered, \d+ need capture/
      end

      test "shows the explicit Check again action", %{conn: conn} do
        {:ok, view, html} = live(conn, "/audit/coverage")

        assert has_element?(view, ~s|button[phx-click="refresh"]|, "Check again")
        refute html =~ "Refresh coverage"
      end

      test "success branch renders page_header and retires repeated readiness structures",
           %{conn: conn} do
        {:ok, _view, html} = live(conn, "/audit/coverage")

        # The hand-rolled synthetic command shell is gone — both the markup class
        # and the dead BEM children must not appear anywhere in the rendered page.
        refute html =~ "tl-coverage-command"

        # page_header emits the canonical page chrome: a single <h1 class="tl-page__title">
        # with the title, the lede, the last-checked meta line, and the Refresh action.
        assert html =~ ~s|<header class="tl-page__header">|
        assert html =~ ~s|class="tl-page__title"|
        assert html =~ "Audit coverage"
        assert html =~ ~s|class="tl-page__lede"|
        assert html =~ ~s|class="tl-page__meta"|
        assert html =~ "Selected-schema audit readiness and table-level capture gaps."

        # Exactly one <h1> on the page (no hand-rolled second heading).
        assert html |> String.split("<h1") |> length() == 2

        assert html =~ ~s|class="tl-coverage-verdict|
        refute html =~ ~s|class="tl-card--metric"|
        refute html =~ ~s|class="tl-summary-grid"|
        refute html =~ "table coverage status shows which tracked tables are covered"
        refute html =~ "complete timeline answers"
      end

      test "form-error branch renders the header via UI.Page.page_header", %{conn: conn} do
        {:ok, _view, html} = live(conn, "/audit/coverage?schema=Public")

        refute html =~ "tl-coverage-command"
        assert html =~ ~s|<header class="tl-page__header">|
        assert html =~ ~s|class="tl-page__title"|
        assert html =~ "Audit coverage"
        assert html =~ "Schema: Public"
        assert html |> String.split("<h1") |> length() == 2
      end

      test "renders the surface header above the page content", %{conn: conn} do
        {:ok, _view, html} = live(conn, "/audit/coverage")

        # Surface header is the tl-topbar element.
        assert html =~ ~s|class="tl-topbar"|

        # The badge link points to /audit/coverage
        assert html =~ ~s|href="/audit/coverage"|
      end

      test "hides the retention badge when policy access is disabled", %{conn: conn} do
        {:ok, _view, html} = live(conn, "/audit/coverage")
        refute html =~ ~s|href="/audit/policy/retention"|
      end
    end

    @tag :selected_coverage_snapshot
    test "custom-schema success and refresh share the exact header snapshot", %{conn: conn} do
      repo = Threadline.Test.Repo
      SQL.query!(repo, "CREATE SCHEMA phase251_selected_snapshot", [])
      SQL.query!(repo, "CREATE TABLE phase251_selected_snapshot.invoices (id integer)", [])
      on_exit(fn -> SQL.query!(repo, "DROP SCHEMA phase251_selected_snapshot CASCADE", []) end)
      {:ok, view, _} = live(conn, "/audit/coverage?schema=phase251_selected_snapshot")
      assigns = :sys.get_state(view.pid).socket.assigns
      assert assigns.threadline_coverage == assigns.coverage_for_schema
      assert assigns.coverage_for_schema_name == "phase251_selected_snapshot"

      assert has_element?(
               view,
               ~s([data-testid="coverage-status"]),
               "phase251_selected_snapshot: Not ready (1 table)"
             )

      assert has_element?(view, "tr.tl-table__row--uncovered", "Not covered")
      SQL.query!(repo, "CREATE TABLE phase251_selected_snapshot.payments (id integer)", [])
      render_click(view, "refresh")
      refreshed = :sys.get_state(view.pid).socket.assigns
      assert refreshed.threadline_coverage == refreshed.coverage_for_schema
      assert refreshed.coverage_for_schema.uncovered_count == 2

      assert has_element?(
               view,
               ~s([data-testid="coverage-status"]),
               "phase251_selected_snapshot: Not ready (2 tables)"
             )

      send(view.pid, :threadline_refresh_coverage)
      render(view)
      polled = :sys.get_state(view.pid).socket.assigns
      assert polled.threadline_coverage == polled.coverage_for_schema
      assert polled.coverage_for_schema_name == "phase251_selected_snapshot"
    end

    @tag :selected_coverage_snapshot
    test "successful empty selected schema keeps its explicit inspection limits", %{conn: conn} do
      SQL.query!(Threadline.Test.Repo, "CREATE SCHEMA phase251_empty_snapshot", [])

      on_exit(fn ->
        SQL.query!(Threadline.Test.Repo, "DROP SCHEMA phase251_empty_snapshot CASCADE", [])
      end)

      {:ok, view, _} = live(conn, "/audit/coverage?schema=phase251_empty_snapshot")

      assert has_element?(
               view,
               "p",
               "Schema phase251_empty_snapshot has no tables to check. Choose another schema."
             )

      assert has_element?(
               view,
               ~s([data-testid="coverage-status"]),
               "phase251_empty_snapshot: No tables found"
             )

      refute render(view) =~ "Ready<"
      refute has_element?(view, ~s([data-testid="coverage-table"]))

      refute render(view) =~ "All tables captured"
    end

    @tag :coverage_availability
    test "structured schema input renders correction without previous public facts", %{conn: conn} do
      {:ok, view, _} = live(conn, "/audit/coverage?schema%5Bpart%5D=private-251-input-canary")
      assert has_element?(view, "[role=alert]", "Choose a schema from the list.")
      assert has_element?(view, ~s([data-testid="coverage-status"]), "Coverage not inspected")
      refute has_element?(view, ~s([data-testid="coverage-table"]))
      refute render(view) =~ "private-251-input-canary"
      assert :sys.get_state(view.pid).socket.assigns.threadline_coverage.last_checked_at == nil
    end

    @tag :coverage_availability
    test "malformed schema submit does not patch to a successful public fallback", %{conn: conn} do
      {:ok, view, _} = live(conn, "/audit/coverage?schema=public")
      render_submit(view, "select-schema", %{"schema" => %{"part" => "private-251-input-canary"}})
      refute_patched(view, "/audit/coverage?schema=public")
      assert has_element?(view, "[role=alert]", "Choose a schema from the list.")
      assert has_element?(view, ~s([data-testid="coverage-status"]), "Coverage not inspected")
      refute has_element?(view, ~s([data-testid="coverage-table"]))
    end

    describe "manual refresh" do
      test "mount, refresh, and termination keep exactly one owned timer", %{conn: conn} do
        {:ok, view, _html} = live(conn, "/audit/coverage")

        mounted_socket = :sys.get_state(view.pid).socket
        mounted_ref = mounted_socket.assigns.threadline_timer_ref
        assert is_reference(mounted_ref)
        assert is_integer(Process.read_timer(mounted_ref))

        new_html = render_click(view, "refresh")

        refreshed_socket = :sys.get_state(view.pid).socket
        refreshed_ref = refreshed_socket.assigns.threadline_timer_ref
        assert is_reference(refreshed_ref)
        refute refreshed_ref == mounted_ref
        assert Process.read_timer(mounted_ref) == false
        assert is_integer(Process.read_timer(refreshed_ref))

        assert new_html =~ "Audit coverage"
        assert new_html =~ "Schema: public"

        assert :ok =
                 CoverageLive.terminate(
                   :normal,
                   refreshed_socket
                 )

        assert Process.read_timer(refreshed_ref) == false
      end
    end

    describe "selected-schema stale/error behavior" do
      test "a first failed inspection reads Couldn't check and shows no result", %{conn: conn} do
        force_coverage_read_failure!()

        {:ok, view, html} = live(conn, "/audit/coverage?schema=public")

        assert has_element?(
                 view,
                 ~s([data-testid="coverage-unavailable"] .tl-alert__title),
                 "Couldn't check public"
               )

        assert has_element?(
                 view,
                 ~s([data-testid="coverage-unavailable"]),
                 "There is no result for this schema. Select Check again to try again."
               )

        assert has_element?(view, ~s([data-testid="coverage-status"]), "public: Couldn't check")
        assert header_title(html) == "Couldn't check schema public. No result yet."
        assert has_element?(view, "#coverage-schema")
        assert has_element?(view, "button", "Check again")
        refute has_element?(view, ".tl-coverage-verdict")
        refute has_element?(view, ~s([data-testid="coverage-table"]))
        refute html =~ "Ready"
        refute html =~ "No tables found"
        refute html =~ "Enum.uniq"
      end

      test "a failed refresh keeps the same schema's rows, dated, and drops Ready",
           %{conn: conn} do
        {:ok, view, html} = live(conn, "/audit/coverage?schema=public")

        assert has_element?(view, ".tl-page__meta", "Checked")
        assert html =~ "schema_migrations"

        force_coverage_read_failure!()

        render_click(view, "refresh")

        assert_stale_public_result(view)
        assert has_element?(view, ".tl-alert--warning p", "Showing results from")
        assert has_element?(view, ".tl-alert--warning p", "Select Check again to try again.")
      end

      test "one failed load emits the error event once", %{conn: conn} do
        {:ok, view, _html} = live(conn, "/audit/coverage?schema=public")

        original = Application.get_env(:threadline, :ecto_repos)
        Application.put_env(:threadline, :ecto_repos, [Threadline.Test.UnreachableRepo])
        on_exit(fn -> Application.put_env(:threadline, :ecto_repos, original) end)

        event = [:threadline, :health, :checked, :error]
        ref = Threadline.TelemetryHelpers.attach_telemetry!([event])

        render_click(view, "refresh")

        assert_receive {^event, ^ref, _measurements, _metadata}
        refute_receive {^event, ^ref, _measurements, _metadata}, 0
      end

      test "a failed poll reads Couldn't check too", %{conn: conn} do
        {:ok, view, _html} = live(conn, "/audit/coverage?schema=public")

        force_coverage_read_failure!()

        send(view.pid, :threadline_refresh_coverage)
        render(view)

        assert_stale_public_result(view)
      end

      test "a malformed :trigger_capture reads Couldn't check without its error text",
           %{conn: conn} do
        original = Application.get_env(:threadline, :trigger_capture)

        on_exit(fn ->
          if is_nil(original),
            do: Application.delete_env(:threadline, :trigger_capture),
            else: Application.put_env(:threadline, :trigger_capture, original)
        end)

        {:ok, view, _html} = live(conn, "/audit/coverage?schema=public")

        Application.put_env(:threadline, :trigger_capture,
          tables: %{"canary_271_table" => [exclude: :canary_271_column]}
        )

        refreshed = render_click(view, "refresh")

        assert has_element?(view, ~s([data-testid="coverage-status"]), "public: Couldn't check")
        assert text_of(refreshed, ".tl-coverage-verdict__status") == "Couldn't check"
        refute refreshed =~ "canary_271"

        {:ok, view, mounted} = live(conn, "/audit/coverage?schema=public")

        assert has_element?(view, ~s([data-testid="coverage-unavailable"]))
        refute mounted =~ "canary_271"
        refute mounted =~ "Ready"
      end

      test "a failed refresh of a schema with no tables shows the alert only", %{conn: conn} do
        repo = Threadline.Test.Repo
        SQL.query!(repo, "CREATE SCHEMA coverage_stale_empty", [])
        on_exit(fn -> SQL.query!(repo, "DROP SCHEMA coverage_stale_empty CASCADE", []) end)

        {:ok, view, _html} = live(conn, "/audit/coverage?schema=coverage_stale_empty")
        assert has_element?(view, ".tl-empty__title", "No tables found")

        force_coverage_read_failure!()
        refreshed = render_click(view, "refresh")

        assert has_element?(
                 view,
                 ".tl-alert--warning .tl-alert__title",
                 "Couldn't check coverage_stale_empty"
               )

        checked_at = :sys.get_state(view.pid).socket.assigns.coverage_for_schema.last_checked_at

        # Nothing is shown below the alert, so it must not announce results.
        assert text_of(refreshed, ".tl-alert--warning p:not(.tl-alert__title)") ==
                 "No tables were found at #{Presentation.human_time(checked_at)}. " <>
                   "Select Check again to try again."

        refute has_element?(view, ".tl-coverage-verdict")
        refute has_element?(view, ~s([data-testid="coverage-table"]))
        refute refreshed =~ "No tables found"
        refute refreshed =~ "Ready"
      end

      test "changed-schema read failure keeps the validated schema and offers retry", %{
        conn: conn
      } do
        SQL.query!(Threadline.Test.Repo, "CREATE SCHEMA coverage_failed_tenant", [])

        SQL.query!(
          Threadline.Test.Repo,
          "CREATE TABLE coverage_failed_tenant.orders (id integer)",
          []
        )

        on_exit(fn ->
          SQL.query!(Threadline.Test.Repo, "DROP SCHEMA coverage_failed_tenant CASCADE", [])
        end)

        {:ok, view, html} = live(conn, "/audit/coverage?schema=public")

        assert html =~ "Schema: public"
        assert html =~ "schema_migrations"

        force_coverage_read_failure!()

        failed_html = render_patch(view, "/audit/coverage?schema=coverage_failed_tenant")

        assert failed_html =~ "Schema: coverage_failed_tenant"

        assert has_element?(
                 view,
                 ~s([data-testid="coverage-status"]),
                 "coverage_failed_tenant: Couldn't check"
               )

        assert has_element?(
                 view,
                 ~s([data-testid="coverage-unavailable"] .tl-alert__title),
                 "Couldn't check coverage_failed_tenant"
               )

        assert header_title(failed_html) ==
                 "Couldn't check schema coverage_failed_tenant. No result yet."

        assert failed_html =~ ~s|id="coverage-schema"|

        assert Regex.match?(
                 ~r/<option[^>]*value="coverage_failed_tenant"[^>]*selected/,
                 failed_html
               )

        assert failed_html =~ "Check again"
        refute failed_html =~ "All tables captured"
        refute failed_html =~ "Enum.uniq"
        refute failed_html =~ "schema_migrations"
        refute failed_html =~ ~s|data-testid="coverage-table"|

        render_click(view, "refresh")

        assert has_element?(
                 view,
                 ~s([data-testid="coverage-unavailable"] .tl-alert__title),
                 "Couldn't check coverage_failed_tenant"
               )
      end

      test "successful empty, one-table, and multi-table reads remain distinct", %{conn: conn} do
        for schema <- ~w(coverage_empty_state coverage_one_state coverage_many_state) do
          SQL.query!(Threadline.Test.Repo, "CREATE SCHEMA #{schema}", [])
        end

        SQL.query!(
          Threadline.Test.Repo,
          "CREATE TABLE coverage_one_state.orders (id integer)",
          []
        )

        SQL.query!(
          Threadline.Test.Repo,
          "CREATE TABLE coverage_many_state.orders (id integer)",
          []
        )

        SQL.query!(
          Threadline.Test.Repo,
          "CREATE TABLE coverage_many_state.members (id integer)",
          []
        )

        on_exit(fn ->
          for schema <- ~w(coverage_empty_state coverage_one_state coverage_many_state) do
            SQL.query!(Threadline.Test.Repo, "DROP SCHEMA #{schema} CASCADE", [])
          end
        end)

        {:ok, view, empty_html} = live(conn, "/audit/coverage?schema=coverage_empty_state")
        assert empty_html =~ "No tables found"

        assert empty_html =~
                 "Schema coverage_empty_state has no tables to check. Choose another schema."

        refute empty_html =~ "Couldn&#39;t check"

        one_html = render_patch(view, "/audit/coverage?schema=coverage_one_state")
        assert one_html =~ "Coverage for coverage_one_state"
        assert one_html =~ "<dd>1</dd>"
        assert one_html =~ "coverage_one_state.orders"

        many_html = render_patch(view, "/audit/coverage?schema=coverage_many_state")
        assert many_html =~ "Coverage for coverage_many_state"
        assert many_html =~ "<dd>2</dd>"
        assert many_html =~ "coverage_many_state.members"
        assert many_html =~ "coverage_many_state.orders"
      end
    end

    describe "?schema=NAME validation" do
      test "?schema=public renders coverage normally", %{conn: conn} do
        {:ok, _view, html} = live(conn, "/audit/coverage?schema=public")

        assert html =~ "Audit coverage"
        assert html =~ "Schema: public"
        refute html =~ "Schema public was not found."
      end

      test "?schema=Public is not found when only public exists (no case folding)", %{conn: conn} do
        {:ok, _view, html} = live(conn, "/audit/coverage?schema=Public")

        # Renders the error alert with locked copy (D-33a).
        assert html =~ ~s|tl-alert--error|
        assert html =~ "Schema Public was not found."
        assert html =~ "Use public schema"
        assert html =~ ~s|href="/audit/coverage?schema=public"|
        assert html =~ ~s|id="coverage-schema"|
        assert html =~ ~s|<select|
        refute html =~ ~s|data-testid="coverage-table"|
        refute html =~ "schema_migrations"
        refute html =~ ~s|aria-label="Selected schema readiness"|
      end

      test "?schema=nonexistent_xyz fails the pg_namespace lookup", %{conn: conn} do
        {:ok, _view, html} =
          live(conn, "/audit/coverage?schema=nonexistent_xyz_definitely_not_present")

        assert html =~ ~s|tl-alert--error|
        assert html =~ "Schema nonexistent_xyz_definitely_not_present was not found."
      end

      test "?schema with semicolon (SQL-injection probe) is not found", %{conn: conn} do
        {:ok, _view, html} = live(conn, "/audit/coverage?schema=public;DROP")

        assert html =~ ~s|tl-alert--error|
        # Don't assert the exact message body — the schema string with a semicolon
        # would break HTML escaping if rendered raw; the error alert must appear.
      end

      test "schema picker patches to the selected schema", %{conn: conn} do
        {:ok, view, _html} = live(conn, "/audit/coverage")

        html = render(view)
        assert html =~ ~s|<select|
        assert html =~ ~s|id="coverage-schema"|
        assert html =~ ~s|name="schema"|
        assert html =~ ~s|<option value="public" selected|
        refute html =~ ~s|list="coverage-schema-options"|
        refute html =~ ~s|<datalist id="coverage-schema-options"|

        render_submit(view, "select-schema", %{"schema" => "public"})

        assert_patch(view, "/audit/coverage?schema=public")
      end

      test "COV-03 selected-schema state lattice includes invalid, empty, expected, covered, uncovered, refresh, and links",
           %{conn: conn} do
        # D-185-24 source lattice reminder: public/default, valid non-public,
        # invalid schema, schema selection patch, selected-schema refresh,
        # stale last-good warning, all-empty schema, covered rows, uncovered rows,
        # expected-gap rows, docs, and public/non-public Timeline links.
        {:ok, _view, html} = live(conn, "/audit/coverage?schema=public")

        assert html =~ "Selected schema readiness"
        assert html =~ "Check again"
        assert html =~ "Add capture"
        assert html =~ "Does not block Ready"
        assert html =~ "View activity"
        assert html =~ ~s|tl-button tl-button--compact tl-button--ghost|
        refute html =~ "Open Timeline"
      end

      test "non-public schema row activity links include table_schema", %{conn: conn} do
        SQL.query!(
          Threadline.Test.Repo,
          "CREATE SCHEMA IF NOT EXISTS tenant_demo",
          []
        )

        SQL.query!(
          Threadline.Test.Repo,
          "CREATE TABLE IF NOT EXISTS tenant_demo.coverage_link_target (id bigint PRIMARY KEY)",
          []
        )

        SQL.query!(
          Threadline.Test.Repo,
          "CREATE TABLE IF NOT EXISTS tenant_demo.coverage_link_uncovered (id bigint PRIMARY KEY)",
          []
        )

        SQL.query!(
          Threadline.Test.Repo,
          TriggerSQL.create_trigger("tenant_demo.coverage_link_target")
        )

        on_exit(fn ->
          SQL.query!(
            Threadline.Test.Repo,
            "DROP TABLE IF EXISTS tenant_demo.coverage_link_uncovered CASCADE",
            []
          )

          SQL.query!(
            Threadline.Test.Repo,
            "DROP TABLE IF EXISTS tenant_demo.coverage_link_target CASCADE",
            []
          )

          SQL.query!(Threadline.Test.Repo, "DROP SCHEMA IF EXISTS tenant_demo", [])
        end)

        {:ok, _view, html} = live(conn, "/audit/coverage?schema=tenant_demo")

        assert html =~ "Schema: tenant_demo"
        assert html =~ "coverage_link_target"
        assert html =~ "coverage_link_uncovered"
        assert html =~ "table_schema=tenant_demo"
        assert html =~ "table=coverage_link_target"
        assert html =~ "mix threadline.gen.triggers --tables tenant_demo.coverage_link_uncovered"

        assert html =~ "Apply the migration, then select Check again."

        assert html =~
                 ~s|data-tl-copy="mix threadline.gen.triggers --tables tenant_demo.coverage_link_uncovered"|
      end
    end

    describe "what a Needs a fix row offers" do
      @rows_schema "coverage_rows"
      @rows_parent "coverage_rows_parent"
      @unsafe_note "No command is shown because this name isn't safe to paste into a shell. " <>
                     "Add capture with your own migration."

      setup do
        for schema <- [@rows_schema, @rows_parent] do
          run!("DROP SCHEMA IF EXISTS #{schema} CASCADE")
          run!("CREATE SCHEMA #{schema}")
        end

        on_exit(fn ->
          for schema <- [@rows_schema, @rows_parent],
              do: run!("DROP SCHEMA IF EXISTS #{schema} CASCADE")
        end)
      end

      test "a partition of a faulty parent names the parent and offers nothing", %{conn: conn} do
        partitioned!(@rows_schema, @rows_schema)
        disable!(@rows_schema, "events", "threadline_audit_#{@rows_schema}_events")

        {:ok, view, _html} = live(conn, coverage_url(@rows_schema))
        row = row_of(view, "events_eu")

        assert text_in(row, ".tl-coverage-pointer") ==
                 "Fix #{@rows_schema}.events. This partition uses its capture."

        assert copies(row) == []
        assert links(row) == []
      end

      test "a fault on a partition below names the partition and offers nothing", %{conn: conn} do
        partitioned!(@rows_schema, @rows_schema)
        disable!(@rows_schema, "events_eu", "threadline_audit_#{@rows_schema}_events")

        {:ok, view, _html} = live(conn, coverage_url(@rows_schema))
        row = row_of(view, "events")

        assert text_in(row, ".tl-coverage-pointer") ==
                 "Fix partition #{@rows_schema}.events_eu."

        assert copies(row) == []
        assert links(row) == []
      end

      test "a named table in another schema links to Coverage for that schema", %{conn: conn} do
        partitioned!(@rows_parent, @rows_schema)
        disable!(@rows_parent, "events", "threadline_audit_#{@rows_parent}_events")

        {:ok, view, _html} = live(conn, coverage_url(@rows_schema))
        row = row_of(view, "events_eu")

        assert text_in(row, ".tl-coverage-pointer") ==
                 "Fix #{@rows_parent}.events. This partition uses its capture."

        assert links(row) == [coverage_url(@rows_parent)]
        assert copies(row) == []
      end

      # A button's label replaces its contents, so assistive technology reads the
      # text to be copied only as the button's description.
      test "each copy button is described by the text it copies", %{conn: conn} do
        drifted!("orders")
        drifted!("invoices")

        {:ok, view, _html} = live(conn, coverage_url(@rows_schema))
        page = view |> render() |> LazyHTML.from_fragment()

        described =
          for button <- LazyHTML.query(page, ~s([data-testid="coverage-table"] [data-tl-copy])) do
            [value] = LazyHTML.attribute(button, "data-tl-copy")
            [id] = LazyHTML.attribute(button, "aria-describedby")
            assert page |> LazyHTML.query("#" <> id) |> LazyHTML.text() == value
            id
          end

        assert length(described) >= 2
        assert described == Enum.uniq(described)
      end

      test "a mixed-case table gets a command", %{conn: conn} do
        drifted!("Members")

        {:ok, view, _html} = live(conn, coverage_url(@rows_schema))

        assert copies(row_of(view, "Members")) == [
                 "mix threadline.gen.triggers --tables #{@rows_schema}.Members"
               ]
      end

      test "a name a shell would misread gets no command and says why", %{conn: conn} do
        drifted!("odd-name")

        {:ok, view, _html} = live(conn, coverage_url(@rows_schema))
        row = row_of(view, "odd-name")

        assert text_in(row, ".tl-coverage-step") == @unsafe_note
        assert copies(row) == []
      end

      test "long table names are listed whole, and an unsafe one gets no command",
           %{conn: conn} do
        for table <- [
              "customer_satisfaction_survey_response_attachment_archive_2019",
              "outbound_carrier_return_label_delivery_attempt_history",
              "legacy-helpdesk import"
            ] do
          run!(~s|CREATE TABLE #{@rows_schema}."#{table}" (id bigserial PRIMARY KEY)|)
        end

        {:ok, view, _html} = live(conn, coverage_url(@rows_schema))
        cell = ~s([data-testid="coverage-table"] td[data-label="TABLE"])

        assert has_element?(
                 view,
                 cell,
                 "customer_satisfaction_survey_response_attachment_archive_2019"
               )

        assert has_element?(view, cell, "outbound_carrier_return_label_delivery_attempt_history")

        assert text_in(row_of(view, "legacy-helpdesk import"), ".tl-coverage-step") =~
                 "No command is shown because this name isn't safe to paste into a shell."
      end

      test "a table named like a Threadline table gets no command and says why",
           %{conn: conn} do
        drifted!("audit_actions")

        {:ok, view, _html} = live(conn, coverage_url(@rows_schema))
        row = row_of(view, "audit_actions")

        assert text_in(row, ".tl-coverage-step") ==
                 "No command is shown: mix threadline.gen.triggers refuses a table named " <>
                   "like a Threadline table. Rename the table to regenerate its capture."

        assert copies(row) == []
      end

      test "an edited trigger is fixed by hand, with nothing to copy", %{conn: conn} do
        run!("CREATE TABLE #{@rows_schema}.edited (a int PRIMARY KEY)")
        name = TriggerFindings.canonical_trigger_name(@rows_schema, "edited")

        run!(
          "CREATE TRIGGER #{name} AFTER INSERT ON #{@rows_schema}.edited FOR EACH ROW " <>
            ~s|EXECUTE FUNCTION "threadline"."threadline_capture_changes"('b')|
        )

        {:ok, view, _html} = live(conn, coverage_url(@rows_schema))
        row = row_of(view, "edited")

        assert text_in(row, ".tl-coverage-step") ==
                 "Fix this by hand: #{name} differs from the trigger Threadline creates."

        assert copies(row) == []
        assert Enum.empty?(LazyHTML.query(row, ".tl-fix"))
      end

      test "a name with a control character shows SQL with no copy control", %{conn: conn} do
        table = "ctl" <> <<1>> <> "name"
        quoted = ~s|#{@rows_schema}."#{table}"|
        run!("CREATE TABLE #{quoted} (id bigserial PRIMARY KEY)")

        run!(
          "CREATE TRIGGER threadline_audit_ctl AFTER INSERT ON #{quoted} FOR EACH ROW " <>
            ~s|EXECUTE FUNCTION "threadline"."threadline_capture_changes"()|
        )

        disable!(@rows_schema, ~s|"#{table}"|, "threadline_audit_ctl")

        {:ok, view, _html} = live(conn, coverage_url(@rows_schema))
        document = view |> render() |> LazyHTML.from_fragment()
        row = LazyHTML.query(document, "tr.tl-table__row--needs-fix")

        assert text_in(row, "code.tl-remediation__command") =~ "ENABLE TRIGGER"
        assert copies(row) == []
      end

      test "a finding code this page does not know says so and names the check" do
        finding = %Finding{
          code: :added_in_a_later_release,
          severity: :error,
          schema: "public",
          table: "orders",
          message: "never read",
          details: %{}
        }

        snapshot =
          "public"
          |> Verdict.build([{:covered, "orders"}], [finding])
          |> Snapshot.from_verdict()

        html =
          render_component(&CoverageLive.coverage_table/1, %{
            coverage_for_schema: snapshot,
            schema_param: "public",
            base_path: "/audit"
          })

        assert text_of(html, ".tl-coverage-cause") == "Threadline found a capture problem."
        assert text_of(html, "code.tl-remediation__command") == "mix threadline.health.coverage"
        refute html =~ "never read"
      end

      defp partitioned!(parent_schema, partition_schema) do
        run!(
          "CREATE TABLE #{parent_schema}.events (id bigint NOT NULL, region text NOT NULL, " <>
            "PRIMARY KEY (id, region)) PARTITION BY LIST (region)"
        )

        run!(
          "CREATE TABLE #{partition_schema}.events_eu " <>
            "PARTITION OF #{parent_schema}.events FOR VALUES IN ('eu')"
        )

        run!(TriggerSQL.create_trigger("#{parent_schema}.events"))
      end

      # A trigger whose recorded key no longer matches the table's primary key.
      # The trigger carries the name and shape gen.triggers would give it.
      defp drifted!(table) do
        qualified = ~s|#{@rows_schema}."#{table}"|

        trigger =
          TriggerFindings.canonical_trigger_name(@rows_schema, table) ||
            "threadline_audit_uncanonical"

        run!("CREATE TABLE #{qualified} (a int NOT NULL, b int NOT NULL, PRIMARY KEY (a))")

        run!(
          ~s|CREATE TRIGGER "#{trigger}" | <>
            "AFTER INSERT OR UPDATE OR DELETE ON #{qualified} FOR EACH ROW " <>
            ~s|EXECUTE FUNCTION "threadline"."threadline_capture_changes"('b')|
        )
      end

      defp disable!(schema, table, trigger),
        do: run!("ALTER TABLE #{schema}.#{table} DISABLE TRIGGER #{trigger}")

      defp run!(sql), do: SQL.query!(Threadline.Test.Repo, sql, [])

      defp row_of(view, table) do
        view
        |> render()
        |> LazyHTML.from_fragment()
        |> LazyHTML.query(~s([data-testid="coverage-table"] tbody tr))
        |> Enum.find(&(text_in(&1, ~s(td[data-label="TABLE"])) == table))
      end

      defp text_in(node, selector) do
        node
        |> LazyHTML.query(selector)
        |> LazyHTML.text()
        |> String.replace(~r/\s+/, " ")
        |> String.trim()
      end

      defp copies(row),
        do: row |> LazyHTML.query("[data-tl-copy]") |> LazyHTML.attribute("data-tl-copy")

      defp links(row), do: row |> LazyHTML.query("a") |> LazyHTML.attribute("href")
    end

    describe "what a Not covered row offers" do
      @open_schema "coverage_open"
      @open_parent "coverage_open_parent"
      @opt_out "Not meant to be recorded? Add its name to expected_uncovered_tables, " <>
                 "which applies in every schema, and restart your app."

      setup do
        for schema <- [@open_schema, @open_parent] do
          run!("DROP SCHEMA IF EXISTS #{schema} CASCADE")
          run!("CREATE SCHEMA #{schema}")
        end

        health = Application.fetch_env(:threadline, :health)
        capture = Application.fetch_env(:threadline, :trigger_capture)

        on_exit(fn ->
          for schema <- [@open_schema, @open_parent],
              do: run!("DROP SCHEMA IF EXISTS #{schema} CASCADE")

          restore_env(:health, health)
          restore_env(:trigger_capture, capture)
        end)
      end

      test "names the other way out of Not covered", %{conn: conn} do
        run!("CREATE TABLE #{@open_schema}.orders (id bigserial PRIMARY KEY)")

        {:ok, view, _html} = live(conn, coverage_url(@open_schema))

        assert text_in(row_of(view, "orders"), "details .tl-row-action__body > p") == @opt_out
      end

      test "a partition of an uncaptured parent points at it", %{conn: conn} do
        uncaptured_partition!(@open_schema, @open_schema)

        {:ok, view, _html} = live(conn, coverage_url(@open_schema))
        row = row_of(view, "events_eu")

        assert text_in(row, ".tl-coverage-pointer") ==
                 "Add capture to #{@open_schema}.events to cover this partition"

        assert copies(row) == []
        assert links(row) == []
      end

      test "a parent in another schema is linked", %{conn: conn} do
        uncaptured_partition!(@open_parent, @open_schema)

        {:ok, view, _html} = live(conn, coverage_url(@open_schema))
        row = row_of(view, "events_eu")

        assert links(row) == [coverage_url(@open_parent)]
        assert copies(row) == []
      end

      test "a table named like a Threadline table gets no command and says why",
           %{conn: conn} do
        run!("CREATE TABLE #{@open_schema}.audit_actions (id bigserial PRIMARY KEY)")

        {:ok, view, _html} = live(conn, coverage_url(@open_schema))
        row = row_of(view, "audit_actions")

        assert text_in(row, ".tl-coverage-step") =~ "No command is shown: mix"
        assert text_in(row, ".tl-coverage-step") =~ "like a Threadline table"
        assert copies(row) == []
      end

      test "an unneeded primary_key: entry is removed before the command", %{conn: conn} do
        run!("CREATE TABLE #{@open_schema}.orders (id bigserial PRIMARY KEY)")

        Application.put_env(:threadline, :trigger_capture,
          tables: %{"#{@open_schema}.orders" => [primary_key: ["id"]]}
        )

        {:ok, view, _html} = live(conn, coverage_url(@open_schema))
        row = row_of(view, "orders")

        assert text_in(row, ".tl-coverage-step") ==
                 "First remove primary_key: from this table's :trigger_capture entry."

        assert text_in(row, ".tl-fix .tl-row-action__hint") ==
                 "Apply the migration, restart your app, then select Check again."
      end

      test "a Needs a fix table also listed as expected says so and keeps its fix",
           %{conn: conn} do
        run!("CREATE TABLE #{@open_schema}.orders (id bigserial PRIMARY KEY)")
        run!(TriggerSQL.create_trigger("#{@open_schema}.orders"))

        run!(
          "ALTER TABLE #{@open_schema}.orders " <>
            "DISABLE TRIGGER threadline_audit_#{@open_schema}_orders"
        )

        Application.put_env(:threadline, :health, expected_uncovered_tables: ["orders"])

        {:ok, view, _html} = live(conn, coverage_url(@open_schema))
        row = row_of(view, "orders")

        assert text_in(row, ".tl-coverage-step") ==
                 "Listed in expected_uncovered_tables, but its capture still needs a fix."

        assert [statement] = copies(row)
        assert statement =~ "ENABLE TRIGGER"
      end

      defp uncaptured_partition!(parent_schema, partition_schema) do
        run!(
          "CREATE TABLE #{parent_schema}.events (id bigint NOT NULL, region text NOT NULL, " <>
            "PRIMARY KEY (id, region)) PARTITION BY LIST (region)"
        )

        run!(
          "CREATE TABLE #{partition_schema}.events_eu " <>
            "PARTITION OF #{parent_schema}.events FOR VALUES IN ('eu')"
        )
      end

      defp restore_env(key, {:ok, value}), do: Application.put_env(:threadline, key, value)
      defp restore_env(key, :error), do: Application.delete_env(:threadline, key)
    end

    describe "an open fix keeps its place" do
      @kept_schema "coverage_kept"
      @summary ~s|summary[phx-value-table="orders"]|
      @opened ~s|details[open] > summary[phx-value-table="orders"]|

      setup do
        for schema <- [@kept_schema, "#{@kept_schema}_next"] do
          run!("DROP SCHEMA IF EXISTS #{schema} CASCADE")
          run!("CREATE SCHEMA #{schema}")
          run!("CREATE TABLE #{schema}.orders (id bigserial PRIMARY KEY)")
        end

        on_exit(fn ->
          for schema <- [@kept_schema, "#{@kept_schema}_next"],
              do: run!("DROP SCHEMA IF EXISTS #{schema} CASCADE")
        end)
      end

      test "after Check again and after the poll, until it is closed", %{conn: conn} do
        {:ok, view, _html} = live(conn, coverage_url(@kept_schema))
        refute has_element?(view, @opened)

        view |> element(@summary) |> render_click()
        assert has_element?(view, @opened)

        view |> element("button", "Check again") |> render_click()
        assert has_element?(view, @opened)

        send(view.pid, :threadline_refresh_coverage)
        render(view)
        assert has_element?(view, @opened)

        view |> element(@summary) |> render_click()
        refute has_element?(view, @opened)
      end

      test "is closed again for another schema, and unknown names are ignored",
           %{conn: conn} do
        {:ok, view, _html} = live(conn, coverage_url(@kept_schema))
        view |> element(@summary) |> render_click()

        render_hook(view, "toggle-fix", %{"table" => "no_such_table"})
        render_hook(view, "toggle-fix", %{})

        assert MapSet.to_list(:sys.get_state(view.pid).socket.assigns.open_fixes) == ["orders"]

        view
        |> form("form.tl-schema-picker", %{"schema" => "#{@kept_schema}_next"})
        |> render_submit()

        assert_patch(view, coverage_url("#{@kept_schema}_next"))
        refute has_element?(view, @opened)
      end

      test "each summary names its table", %{conn: conn} do
        {:ok, view, _html} = live(conn, coverage_url(@kept_schema))

        assert has_element?(
                 view,
                 "#{@summary} .tl-sr-only",
                 "for #{@kept_schema}.orders"
               )
      end
    end

    describe "a warned table" do
      @warned_schema "coverage_warned"
      @warning_cause "An older release installed this trigger, " <>
                       "so Threadline can't detect a key change."

      setup do
        run!("DROP SCHEMA IF EXISTS #{@warned_schema} CASCADE")
        run!("CREATE SCHEMA #{@warned_schema}")
        on_exit(fn -> run!("DROP SCHEMA IF EXISTS #{@warned_schema} CASCADE") end)
      end

      test "stays Covered, shows why, and leaves the schema Ready", %{conn: conn} do
        older!("orders")

        {:ok, view, _html} = live(conn, coverage_url(@warned_schema))
        row = row_of(view, "orders")

        assert row
               |> LazyHTML.query(~s(td[data-label="STATUS"] .tl-chip))
               |> Enum.map(&LazyHTML.text/1) == ["Covered", "Warning"]

        assert text_in(row, ".tl-coverage-cause") == @warning_cause
        assert [_activity] = links(row)

        assert text_in(row, "details summary") ==
                 "Optional fix for #{@warned_schema}.orders"

        assert copies(row) == [
                 "mix threadline.gen.triggers --tables #{@warned_schema}.orders"
               ]

        assert has_element?(
                 view,
                 ~s([data-testid="coverage-status"]),
                 "#{@warned_schema}: Ready"
               )

        assert text_of(render(view), ".tl-coverage-verdict__next-step") ==
                 "1 table has a warning. It does not block Ready."
      end

      test "the card counts several", %{conn: conn} do
        older!("orders")
        older!("members")

        {:ok, view, _html} = live(conn, coverage_url(@warned_schema))

        assert text_of(render(view), ".tl-coverage-verdict__next-step") ==
                 "2 tables have warnings. They do not block Ready."
      end

      test "sorts below Not covered and above Expected gap and Covered", %{conn: conn} do
        older!("e_warned")
        healthy!("a_covered")
        healthy!("d_broken")
        older!("f_broken_too")
        run!("CREATE TABLE #{@warned_schema}.b_uncovered (id bigserial PRIMARY KEY)")
        run!("CREATE TABLE #{@warned_schema}.schema_migrations (version bigint)")

        for {table, trigger} <- [{"d_broken", "d_broken"}, {"f_broken_too", "f_broken_too"}] do
          run!(
            "ALTER TABLE #{@warned_schema}.#{table} " <>
              "DISABLE TRIGGER threadline_audit_#{@warned_schema}_#{trigger}"
          )
        end

        {:ok, view, _html} = live(conn, coverage_url(@warned_schema))
        document = view |> render() |> LazyHTML.from_fragment()

        assert document
               |> LazyHTML.query(~s([data-testid="coverage-table"] td[data-label="TABLE"] code))
               |> Enum.map(&LazyHTML.text/1) ==
                 ~w(d_broken f_broken_too b_uncovered e_warned schema_migrations a_covered)

        # Errors come first, then warnings.
        assert row_of(view, "f_broken_too")
               |> LazyHTML.query(".tl-coverage-cause")
               |> Enum.map(&LazyHTML.text/1) == [
                 "Capture is switched off, so changes aren't recorded. " <>
                   "Changes made while it was off are not in history.",
                 @warning_cause
               ]

        # A Not ready card keeps only the fix sentence.
        assert text_of(render(view), ".tl-coverage-verdict__next-step") == @next_step
      end

      defp healthy!(table) do
        run!("CREATE TABLE #{@warned_schema}.#{table} (id bigserial PRIMARY KEY)")
        run!(TriggerSQL.create_trigger("#{@warned_schema}.#{table}"))
      end

      defp older!(table) do
        run!("CREATE TABLE #{@warned_schema}.#{table} (id bigserial PRIMARY KEY)")

        run!(
          LegacyTriggerSQL.v0_10_2_create_trigger(
            @warned_schema,
            table,
            ~s|"threadline"."threadline_capture_changes"()|
          )
        )
      end
    end

    describe "Check again feedback" do
      @announcement ~s([data-testid="coverage-announcement"])

      test "the button says it is checking", %{conn: conn} do
        {:ok, view, _html} = live(conn, "/audit/coverage")

        assert has_element?(view, ~s|button[phx-disable-with="Checking…"]|, "Check again")
      end

      test "a manual check announces the result once per check, the poll does not",
           %{conn: conn} do
        {:ok, view, _html} = live(conn, "/audit/coverage?schema=public")
        region = ~s|#{@announcement}[role="status"][aria-live="polite"].tl-sr-only|

        assert has_element?(view, region)
        assert announced(view) == {"", []}

        view |> element("button", "Check again") |> render_click()
        {text, [first]} = announced(view)
        assert text =~ ~r/\Apublic: (Ready|Not ready \(\d+ tables?\))\z/

        send(view.pid, :threadline_refresh_coverage)
        assert announced(view) == {text, [first]}

        view |> element("button", "Check again") |> render_click()
        {^text, [second]} = announced(view)
        refute second == first
      end

      test "a failed manual check announces that it could not check", %{conn: conn} do
        {:ok, view, _html} = live(conn, "/audit/coverage?schema=public")
        force_coverage_read_failure!()

        view |> element("button", "Check again") |> render_click()

        assert {"public: Couldn't check", [_]} = announced(view)
      end

      # The region's text, and the ids of the elements carrying it.
      defp announced(view) do
        region = view |> render() |> LazyHTML.from_fragment() |> LazyHTML.query(@announcement)

        {region |> LazyHTML.text() |> String.trim(),
         region |> LazyHTML.query("span") |> LazyHTML.attribute("id")}
      end
    end

    describe "where a row leads" do
      @lead_schema "coverage_lead"
      @lead_table "timeline_probe_zq"

      setup do
        drop = fn ->
          run!("DROP SCHEMA IF EXISTS #{@lead_schema} CASCADE")
          run!("DROP TABLE IF EXISTS public.#{@lead_table}")
          # Audit rows outlive their table, and Timeline would list them.
          run!("DELETE FROM threadline.audit_changes WHERE table_name = '#{@lead_table}'")
        end

        drop.()
        run!("CREATE SCHEMA #{@lead_schema}")
        on_exit(drop)
      end

      test "View activity lists only the records of that schema", %{conn: conn} do
        for schema <- ["public", @lead_schema] do
          run!("CREATE TABLE #{schema}.#{@lead_table} (id bigserial PRIMARY KEY)")
        end

        run!(TriggerSQL.create_trigger(@lead_table))
        run!(TriggerSQL.create_trigger("#{@lead_schema}.#{@lead_table}"))

        for schema <- ["public", @lead_schema],
            do: run!("INSERT INTO #{schema}.#{@lead_table} DEFAULT VALUES")

        for schema <- ["public", @lead_schema] do
          {:ok, view, _html} = live(conn, coverage_url(schema))

          [href] = links(row_of(view, @lead_table))

          {:ok, _timeline, html} =
            view |> element(~s|a[href="#{href}"]|) |> render_click() |> follow_redirect(conn)

          assert listed_transactions(html) == [transaction_of(schema)]
        end
      end

      test "a partitioned table points at its partitions, which link", %{conn: conn} do
        run!(
          "CREATE TABLE #{@lead_schema}.events (id bigint NOT NULL, region text NOT NULL, " <>
            "PRIMARY KEY (id, region)) PARTITION BY LIST (region)"
        )

        run!(
          "CREATE TABLE #{@lead_schema}.events_eu " <>
            "PARTITION OF #{@lead_schema}.events FOR VALUES IN ('eu')"
        )

        run!(TriggerSQL.create_trigger("#{@lead_schema}.events"))

        {:ok, view, _html} = live(conn, coverage_url(@lead_schema))
        parent = row_of(view, "events")

        assert links(parent) == []
        assert text_in(parent, ".tl-hint") == "Changes are listed under each partition."
        assert [partition_link] = links(row_of(view, "events_eu"))
        assert partition_link =~ "table=events_eu"
        assert has_element?(view, ".tl-coverage-verdict .tl-chip--success", "Ready")
      end

      test "loading, opening a fix and checking again only read", %{conn: conn} do
        run!("CREATE TABLE #{@lead_schema}.orders (id bigserial PRIMARY KEY)")
        run!("CREATE TABLE #{@lead_schema}.members (id bigserial PRIMARY KEY)")
        run!(TriggerSQL.create_trigger("#{@lead_schema}.members"))
        record_queries!()

        {:ok, view, _html} = live(conn, coverage_url(@lead_schema))
        view |> element(~s|summary[phx-value-table="orders"]|) |> render_click()
        view |> element("button", "Check again") |> render_click()

        queries = recorded_queries([])

        assert Enum.any?(queries, &(&1 =~ "c.relkind = 'p'"))

        for query <- queries do
          assert query =~ ~r/\A\s*(SELECT|WITH)\b/i
        end
      end

      defp transaction_of(schema) do
        %{rows: [[id]]} =
          SQL.query!(
            Threadline.Test.Repo,
            "SELECT transaction_id::text FROM threadline.audit_changes " <>
              "WHERE table_schema = $1 AND table_name = $2",
            [schema, @lead_table]
          )

        id
      end

      defp listed_transactions(html) do
        html
        |> LazyHTML.from_fragment()
        |> LazyHTML.query(~s([data-testid="transaction-link"]))
        |> LazyHTML.attribute("href")
        |> Enum.map(&(&1 |> URI.parse() |> Map.fetch!(:path) |> Path.basename()))
      end

      defp record_queries! do
        handler = "coverage-reads-#{System.unique_integer([:positive])}"
        repo = Threadline.Test.Repo
        event = repo.config()[:telemetry_prefix] ++ [:query]
        :ok = :telemetry.attach(handler, event, &__MODULE__.forward_query/4, self())
        on_exit(fn -> :telemetry.detach(handler) end)
      end

      @doc false
      def forward_query(_event, _measurements, %{query: query}, test_pid),
        do: send(test_pid, {:repo_query, query})

      defp recorded_queries(seen) do
        receive do
          {:repo_query, query} -> recorded_queries([query | seen])
        after
          50 -> Enum.reverse(seen)
        end
      end
    end

    describe "schema selection" do
      @scratch ["Mixed", "a.b", "my-schema", ~s(q";x)]
      @longest String.duplicate("z", 63)

      setup do
        for schema <- [@longest | @scratch], do: create_scratch_schema!(schema)
        :ok
      end

      test "every offered schema opens and lists its tables", %{conn: conn} do
        {:ok, _view, html} = live(conn, "/audit/coverage")
        options = option_values(html)

        for schema <- @scratch, do: assert(schema in options)

        for schema <- options do
          {:ok, view, html} = live(conn, coverage_url(schema))

          refute has_element?(view, ~s([data-testid="coverage-unavailable"]))
          refute has_element?(view, "[role=alert]"), "#{inspect(schema)} showed an alert"
          assert selected_option(html) == [schema]

          assert has_element?(view, ~s([data-testid="coverage-table"])) or
                   has_element?(view, ".tl-empty__title", "No tables found")
        end

        for schema <- @scratch do
          {:ok, view, _html} = live(conn, coverage_url(schema))

          refute has_element?(view, ~s([data-testid="coverage-unavailable"]))

          assert has_element?(
                   view,
                   "tr.tl-table__row--uncovered code",
                   "scratch_orders"
                 )
        end
      end

      test "the picker opens a mixed-case schema", %{conn: conn} do
        {:ok, view, _html} = live(conn, "/audit/coverage")

        view |> form("form.tl-schema-picker", %{"schema" => "Mixed"}) |> render_submit()

        assert_patch(view, coverage_url("Mixed"))
        assert has_element?(view, "tr.tl-table__row--uncovered code", "scratch_orders")
      end

      test "no command on the page contains an unsafe name", %{conn: conn} do
        # Mixed case means nothing to a shell, so that schema gets its command.
        {:ok, view, _html} = live(conn, coverage_url("Mixed"))

        assert has_element?(
                 view,
                 ~s|[data-tl-copy="mix threadline.gen.triggers --tables Mixed.scratch_orders"]|
               )

        for schema <- @scratch -- ["Mixed"] do
          {:ok, _view, html} = live(conn, coverage_url(schema))
          document = LazyHTML.from_fragment(html)

          commands =
            LazyHTML.attribute(LazyHTML.query(document, "[data-tl-copy]"), "data-tl-copy") ++
              [
                LazyHTML.text(
                  LazyHTML.query(
                    document,
                    "code.tl-remediation__command, .tl-coverage-verdict__next-step code"
                  )
                )
              ]

          refute Enum.any?(commands, &String.contains?(&1, schema)),
                 "a command names #{inspect(schema)}: #{inspect(commands)}"
        end
      end

      test "a value that is too long or unprintable is not found and never truncated",
           %{conn: conn} do
        for value <- [@longest <> "z", "public" <> <<0>>] do
          {:ok, view, _html} = live(conn, coverage_url(value))

          assert has_element?(view, "[role=alert] p", "That schema was not found.")
          assert has_element?(view, ".tl-page__meta", "Schema: Invalid schema")
          assert has_element?(view, ~s([data-testid="coverage-status"]), "Coverage not inspected")
          refute has_element?(view, ~s([data-testid="coverage-table"]))
          refute render(view) =~ "scratch_orders"
        end

        {:ok, view, _html} = live(conn, coverage_url(@longest))
        assert has_element?(view, "tr.tl-table__row--uncovered code", "scratch_orders")
      end

      test "a system schema is not found", %{conn: conn} do
        {:ok, view, _html} = live(conn, coverage_url("pg_catalog"))

        assert has_element?(view, "[role=alert] p", "Schema pg_catalog was not found.")
        refute has_element?(view, ~s([data-testid="coverage-table"]))
      end

      test "the selector never offers the value it rejected", %{conn: conn} do
        {:ok, view, html} = live(conn, coverage_url("Nope"))

        assert has_element?(view, "[role=alert] p", "Schema Nope was not found.")
        refute "Nope" in option_values(html)
        assert "public" in option_values(html)
        assert has_element?(view, "[role=alert] a", "Use public schema")
      end

      test "Use public schema is offered only when public exists" do
        assigns = %{form_error: "That schema was not found.", base_path: "/audit"}

        with_public =
          render_component(
            &CoverageLive.invalid_schema/1,
            Map.put(assigns, :public?, true)
          )

        without_public =
          render_component(
            &CoverageLive.invalid_schema/1,
            Map.put(assigns, :public?, false)
          )

        assert with_public =~ "Use public schema"
        assert with_public =~ "Choose a schema from the list or use public schema."
        refute without_public =~ "public schema"
        assert without_public =~ "Choose a schema from the list."
      end

      test "a schema holding only Threadline tables is not offered but opens by URL",
           %{conn: conn} do
        storage = Threadline.StorageSchema.get()
        assert storage != "public"

        {:ok, _view, html} = live(conn, "/audit/coverage")
        refute storage in option_values(html)

        {:ok, view, html} = live(conn, coverage_url(storage))
        refute has_element?(view, "[role=alert]")
        refute has_element?(view, ~s([data-testid="coverage-table"]))
        assert has_element?(view, ".tl-empty__title", "No tables found")
        assert selected_option(html) == [storage]
      end

      test "the select event keeps the value as sent and maps only an empty one to public",
           %{conn: conn} do
        {:ok, view, _html} = live(conn, "/audit/coverage")

        render_submit(view, "select-schema", %{"schema" => "public "})
        assert_patch(view, coverage_url("public "))
        assert render(view) =~ "Schema public  was not found."

        render_submit(view, "select-schema", %{"schema" => ""})
        assert_patch(view, coverage_url("public"))
        refute has_element?(view, "[role=alert]")
      end
    end

    defp assert_stale_public_result(view) do
      html = render(view)
      checked_at = :sys.get_state(view.pid).socket.assigns.coverage_for_schema.last_checked_at
      exact = Presentation.exact_time(checked_at)
      human = Presentation.human_time(checked_at)

      assert has_element?(view, ".tl-alert--warning .tl-alert__title", "Couldn't check public")

      assert has_element?(
               view,
               ~s(.tl-alert--warning time[datetime="#{exact}"][title="#{exact}"]),
               human
             )

      assert text_of(html, ".tl-alert--warning p:not(.tl-alert__title)") ==
               "Showing results from #{human}. Select Check again to try again."

      assert text_of(html, ".tl-coverage-verdict__status") == "Couldn't check"
      assert has_element?(view, ~s([data-testid="coverage-status"]), "public: Couldn't check")
      assert header_title(html) == "Couldn't check schema public. Last result: #{human}."
      assert has_element?(view, ~s([data-testid="coverage-table"] code), "schema_migrations")
      refute has_element?(view, ".tl-coverage-verdict__next-step")
      refute has_element?(view, ".tl-page__meta", "Checked")
      refute has_element?(view, ".tl-alert--error")
      # The expected-gap row hint explains a category; it is not a result.
      refute String.replace(html, "Does not block Ready", "") =~ "Ready"
    end

    defp header_title(html) do
      [title] =
        html
        |> LazyHTML.from_fragment()
        |> LazyHTML.query(~s([data-testid="coverage-status"]))
        |> LazyHTML.attribute("title")

      title
    end

    defp create_scratch_schema!(schema) do
      repo = Threadline.Test.Repo
      quoted = ~s(") <> String.replace(schema, ~s("), ~s("")) <> ~s(")

      SQL.query!(repo, "DROP SCHEMA IF EXISTS #{quoted} CASCADE", [])
      SQL.query!(repo, "CREATE SCHEMA #{quoted}", [])
      SQL.query!(repo, "CREATE TABLE #{quoted}.scratch_orders (id integer)", [])
      on_exit(fn -> SQL.query!(repo, "DROP SCHEMA IF EXISTS #{quoted} CASCADE", []) end)
    end

    defp coverage_url(schema), do: "/audit/coverage?" <> URI.encode_query(%{"schema" => schema})

    defp option_values(html) do
      html
      |> LazyHTML.from_fragment()
      |> LazyHTML.query("#coverage-schema option")
      |> LazyHTML.attribute("value")
    end

    defp selected_option(html) do
      html
      |> LazyHTML.from_fragment()
      |> LazyHTML.query("#coverage-schema option[selected]")
      |> LazyHTML.attribute("value")
    end

    defp snapshot_with_errors(schema, coverage, broken_tables) do
      findings = for table <- broken_tables, do: drift_finding(schema, table)

      schema |> Verdict.build(coverage, findings) |> Snapshot.from_verdict()
    end

    defp drift_finding(schema, table) do
      %Finding{
        code: :pk_drift,
        severity: :error,
        schema: schema,
        table: table,
        message: "drift",
        details: %{}
      }
    end

    defp text_of(html, selector) do
      html
      |> LazyHTML.from_fragment()
      |> LazyHTML.query(selector)
      |> LazyHTML.text()
      |> String.replace(~r/\s+/, " ")
      |> String.trim()
    end

    defp force_coverage_read_failure! do
      original_health = Application.get_env(:threadline, :health)
      current_health = original_health || []

      Application.put_env(
        :threadline,
        :health,
        Keyword.put(current_health, :expected_uncovered_tables, nil)
      )

      on_exit(fn ->
        if is_nil(original_health) do
          Application.delete_env(:threadline, :health)
        else
          Application.put_env(:threadline, :health, original_health)
        end
      end)
    end

    defp coverage_verdict_region(html) do
      html
      |> then(fn html ->
        Regex.run(
          ~r/<section\b(?=[^>]*class="[^"]*tl-coverage-verdict)(?=[^>]*aria-label="Selected schema readiness")[^>]*>.*?<\/section>/s,
          html
        )
      end)
      |> List.first()
      |> then(&Regex.replace(~r/>\s+</, &1, "><"))
      |> then(&Regex.replace(~r/\s+/, &1, " "))
      |> String.trim()
    end
  end
end
