if Code.ensure_loaded?(Phoenix.LiveView) do
  defmodule Threadline.OperatorSurface.PolicyRedactionLiveTest.UnavailableSQL do
    def query({:unexpected, stage}, sql, params, opts) do
      case query(stage, sql, params, opts) do
        {:error, _} -> raise "private-unexpected-policy-canary-251"
        result -> result
      end
    end

    def query(stage, sql, _params, _opts) do
      cond do
        stage == :schema_list -> unavailable()
        String.contains?(sql, "pg_tables") -> {:ok, %{rows: [["public"]]}}
        stage == :schema_validation -> unavailable()
        String.contains?(sql, "pg_namespace WHERE") -> {:ok, %{rows: [[1]]}}
        true -> unavailable()
      end
    end

    defp unavailable do
      {:error, %DBConnection.ConnectionError{message: "private-policy-outage-canary-241"}}
    end
  end

  defmodule Threadline.OperatorSurface.PolicyRedactionLiveTest.Router do
    use Threadline.OperatorSurfaceTest.Router

    alias Threadline.OperatorSurface.PolicyRedactionLiveTest.Auth

    scope "/" do
      pipe_through(:browser)

      Threadline.OperatorSurface.Router.threadline_operator_surface("/audit",
        adopter_acknowledges_unauthenticated: true,
        policy_authorize_fn: &Auth.authorize/1
      )
    end
  end

  defmodule Threadline.OperatorSurface.PolicyRedactionLiveTest.Auth do
    def authorize(_mirror), do: Application.get_env(:threadline, :test_allow_policy, true)
  end

  defmodule Threadline.OperatorSurface.PolicyRedactionLiveTest.Endpoint do
    use Threadline.OperatorSurfaceTest.Endpoint,
      router: Threadline.OperatorSurface.PolicyRedactionLiveTest.Router
  end

  defmodule Threadline.OperatorSurface.PolicyRedactionLiveTest do
    use ExUnit.Case, async: false

    use Threadline.OperatorSurfaceCase,
      endpoint: Threadline.OperatorSurface.PolicyRedactionLiveTest.Endpoint

    alias Threadline.Capture.{AuditChange, AuditTransaction, TriggerSQL}
    alias Threadline.OperatorSurface.Live.PolicyRedactionLive
    alias Threadline.OperatorSurface.Presentation
    alias Threadline.Policy.RedactionPresenter
    alias Threadline.Semantics.AuditAction
    alias Threadline.StorageSchema
    alias Threadline.Test.Repo

    @alpha "threadline_policy_redaction_alpha"
    @bravo "threadline_policy_redaction_bravo"
    @charlie "threadline_policy_redaction_charlie"
    @delta "threadline_policy_redaction_delta"

    @tables [@alpha, @bravo, @charlie, @delta]

    setup_all do
      Application.put_env(:threadline, :test_allow_policy, true)

      Enum.each(@tables, fn table ->
        Repo.query!("DROP TRIGGER IF EXISTS threadline_audit_#{table} ON #{table}")
        Repo.query!(TriggerSQL.drop_function_for_table(table))
        Repo.query!("DROP TABLE IF EXISTS #{table}")
      end)

      Enum.each(@tables, &create_table!/1)

      on_exit(fn ->
        Enum.each(@tables, fn table ->
          Repo.query!("DROP TRIGGER IF EXISTS threadline_audit_#{table} ON #{table}")
          Repo.query!(TriggerSQL.drop_function_for_table(table))
          Repo.query!("DROP FUNCTION IF EXISTS threadline_capture_changes_#{table}()")
          Repo.query!("DROP TABLE IF EXISTS #{table}")
        end)
      end)

      start_endpoint!(@endpoint)
      :ok
    end

    setup do
      Repo.delete_all(AuditChange, StorageSchema.repo_opts())
      Repo.delete_all(AuditTransaction, StorageSchema.repo_opts())
      Repo.delete_all(AuditAction, StorageSchema.repo_opts())

      original = Application.get_env(:threadline, :trigger_capture)

      Application.put_env(:threadline, :trigger_capture,
        tables: %{
          @alpha => [exclude: ["password_hash"], mask: ["email"], mask_placeholder: "[MASKED]"],
          @bravo => [mask: ["email"], mask_placeholder: "[MASKED]"],
          @charlie => [mask: ["email"]],
          @delta => [mask: ["email"]]
        }
      )

      reset_table!(@alpha)
      reset_table!(@bravo)
      reset_table!(@charlie)
      reset_table!(@delta)

      install_match_trigger!(@alpha,
        exclude: ["password_hash"],
        mask: ["email"],
        mask_placeholder: "[MASKED]"
      )

      install_match_trigger!(@bravo,
        mask: ["email"],
        mask_placeholder: "[DEPLOYED]",
        store_changed_from: true
      )

      install_unintrospectable_trigger!(@charlie)

      on_exit(fn ->
        reset_table!(@alpha)
        reset_table!(@bravo)
        reset_table!(@charlie)
        reset_table!(@delta)

        if is_nil(original) do
          Application.delete_env(:threadline, :trigger_capture)
        else
          Application.put_env(:threadline, :trigger_capture, original)
        end
      end)

      {:ok, conn: build_conn()}
    end

    describe "mount /audit/policy/redaction" do
      test "deployed empty policy cannot invent selected-schema configuration", %{conn: conn} do
        prepare_support_tickets!()

        Repo.query!(
          TriggerSQL.install_function_for_table("support.tickets", store_changed_from: true)
        )

        for configured <- [%{}, %{"some_public_table" => []}] do
          Application.put_env(:threadline, :trigger_capture, tables: configured)
          presenter = RedactionPresenter.build(repo: Repo, schema: "support")
          # Positive control: the presenter's default empty deployed comparison is a match.
          assert presenter.summary.config_matches_deployed == 1
          {:ok, view, html} = live(conn, "/audit/policy/redaction?schema=support")
          assert html =~ "No configured policy to compare"
          assert count_occurrences(html, "No configured policy to compare") == 1

          assert count_occurrences(
                   html,
                   "No configured redaction policies were found for this inspection."
                 ) == 1

          assert count_occurrences(html, ~s(data-testid="policy-section")) == 0
          assert html =~ "1 deployed table has no configured policy to compare."
          refute html =~ "Configured policy matches deployed trigger policy"
          refute html =~ "Deployed matches config"
          assert :sys.get_state(view.pid).socket.assigns.report.tables == []
        end

        Application.put_env(:threadline, :trigger_capture, tables: %{"support.tickets" => []})
        {:ok, _view, configured_html} = live(conn, "/audit/policy/redaction?schema=support")
        assert configured_html =~ "Configured policy matches deployed trigger policy"
        assert configured_html =~ "support.tickets"
        assert configured_html =~ "not used"
        refute configured_html =~ "No configured policy to compare"
      end

      test "a match still says how many deployed tables have no policy to compare", %{
        conn: conn
      } do
        prepare_support_tickets!()
        on_exit(fn -> Repo.query!("DROP SCHEMA IF EXISTS support CASCADE") end)

        Repo.query!(
          TriggerSQL.install_function_for_table("support.tickets",
            exclude: ["password_hash"],
            mask: ["email"],
            mask_placeholder: "[MASKED]",
            store_changed_from: true
          )
        )

        for table <- ["support.ticket_notes", "support.ticket_tags"] do
          Repo.query!("CREATE TABLE #{table} (id uuid PRIMARY KEY)")
          Repo.query!(TriggerSQL.create_trigger(table, :default))
        end

        Application.put_env(:threadline, :trigger_capture,
          tables: %{
            "support.tickets" => [
              exclude: ["password_hash"],
              mask: ["email"],
              mask_placeholder: "[MASKED]"
            ]
          }
        )

        {:ok, _view, html} = live(conn, "/audit/policy/redaction?schema=support")

        assert html =~ "Configured policy matches deployed trigger policy"
        assert html =~ "2 deployed tables have no configured policy to compare."
      end

      test "mixed-case host schemas open; a name that fails the identifier rule is refused",
           %{conn: conn} do
        for schema <- ["PolicyMixed", "policy-dashed"] do
          quoted = ~s("#{schema}")
          Repo.query!("DROP SCHEMA IF EXISTS #{quoted} CASCADE")
          Repo.query!("CREATE SCHEMA #{quoted}")
          Repo.query!("CREATE TABLE #{quoted}.policy_orders (id integer)")
          on_exit(fn -> Repo.query!("DROP SCHEMA IF EXISTS #{quoted} CASCADE") end)
        end

        {:ok, view, _html} = live(conn, "/audit/policy/redaction?schema=PolicyMixed")
        refute has_element?(view, "[role=alert]")
        assert %DateTime{} = :sys.get_state(view.pid).socket.assigns.inspected_at

        {:ok, view, _html} = live(conn, "/audit/policy/redaction?schema=policy-dashed")
        assert has_element?(view, "[role=alert]", "Choose a schema from the list.")
        assert :sys.get_state(view.pid).socket.assigns.report == nil
      end

      test "zero configured policy uses one honest summary and records successful time",
           %{conn: conn} do
        Application.put_env(:threadline, :trigger_capture, tables: %{})
        {:ok, view, html} = live(conn, "/audit/policy/redaction?schema=threadline")
        socket = :sys.get_state(view.pid).socket
        assert %DateTime{} = socket.assigns.inspected_at
        assert html =~ "Inspected"

        assert html =~
                 Presentation.exact_time(socket.assigns.inspected_at)

        assert count_occurrences(html, "No configured policy to compare") == 1

        assert count_occurrences(
                 html,
                 "No configured redaction policies were found for this inspection."
               ) == 1

        assert count_occurrences(html, ~s(data-testid="policy-section")) == 0
        refute html =~ "No redaction drift detected."
        refute html =~ "All configured tables introspected."
        refute html =~ "No matching deployed policy rows yet."
        refute html =~ "No introspection failures."
        refute html =~ "Deployed matches config"
        refute html =~ "Deployed matches config</dt>"
      end

      test "matching tables omit empty drift and inspection groups", %{
        conn: conn
      } do
        prepare_support_tickets!()

        Application.put_env(:threadline, :trigger_capture,
          tables: %{
            "support.tickets" => [
              exclude: ["password_hash"],
              mask: ["email"],
              mask_placeholder: "[MASKED]"
            ]
          }
        )

        {:ok, _view, html} = live(conn, "/audit/policy/redaction?schema=support")
        report = RedactionPresenter.build(repo: Repo, schema: "support")

        assert Enum.map(report.tables, & &1.table) == ["support.tickets"]
        assert report.summary.drift_detected == 0
        assert report.summary.could_not_introspect == 0
        assert report.summary.config_matches_deployed == 1

        refute html =~ "Drift detected (0)"

        refute html =~ "Could not inspect (0)"

        assert html =~ "This inspection compares current deployed trigger definitions only."

        assert html =~
                 "It does not establish whether historical audit rows or downstream exports were redacted."

        refute html =~ "No configured policy to compare"
      end

      test "missing-trigger tables omit the empty matching group", %{conn: conn} do
        prepare_support_tickets!()
        Repo.query!(TriggerSQL.drop_trigger("support.tickets"))
        Application.put_env(:threadline, :trigger_capture, tables: %{"support.tickets" => []})

        {:ok, _view, html} = live(conn, "/audit/policy/redaction?schema=support")
        report = RedactionPresenter.build(repo: Repo, schema: "support")

        assert Enum.map(report.tables, & &1.table) == ["support.tickets"]
        assert report.summary.drift_detected == 1
        assert report.summary.could_not_introspect == 0
        assert report.summary.config_matches_deployed == 0

        refute html =~ "Config matches deployed (0)"

        assert html =~ "No deployed Threadline trigger found for configured table."
        refute html =~ "No configured policy to compare"
      end

      test "one trigger that can't be read leaves the schema not inspected", %{conn: conn} do
        Application.put_env(:threadline, :trigger_capture,
          tables: %{
            @alpha => [exclude: ["password_hash"], mask: ["email"], mask_placeholder: "[MASKED]"],
            @charlie => [mask: ["email"]]
          }
        )

        {:ok, _view, html} = live(conn, "/audit/policy/redaction")

        assert html =~ "Deployed policy could not be inspected"
        assert row_html(html, @charlie) =~ "Could not inspect deployed trigger SQL."
        refute html =~ "Redaction drift detected"
      end

      test "long table and column names are shown whole", %{conn: conn} do
        table = "customer_satisfaction_survey_response_attachment_archive_2019"
        masked = "respondent_personal_email_address_at_time_of_survey_submission"
        excluded = "internal_escalation_notes_visible_only_to_support_supervisors"

        Repo.query!(
          "CREATE TABLE #{table} (id uuid PRIMARY KEY, #{masked} text, #{excluded} text)"
        )

        on_exit(fn ->
          Repo.query!("DROP TABLE IF EXISTS #{table}")
          Repo.query!(TriggerSQL.drop_function_for_table(table))
        end)

        install_match_trigger!(table, exclude: [excluded], mask: [masked])

        Application.put_env(:threadline, :trigger_capture,
          tables: %{table => [exclude: [excluded], mask: [masked]]}
        )

        {:ok, view, _html} = live(conn, "/audit/policy/redaction")

        assert has_element?(
                 view,
                 ".tl-policy__table",
                 "customer_satisfaction_survey_response_attachment_archive_2019"
               )

        assert has_element?(
                 view,
                 ~s(td[data-label="Configured"]),
                 "respondent_personal_email_address_at_time_of_survey_submission"
               )

        assert has_element?(
                 view,
                 ~s(td[data-label="Configured"]),
                 "internal_escalation_notes_visible_only_to_support_supervisors"
               )
      end

      test "a configured table the database doesn't have says how to fix the settings", %{
        conn: conn
      } do
        prepare_support_tickets!()

        Application.put_env(:threadline, :trigger_capture, tables: %{"support.refunds" => []})

        {:ok, _view, html} = live(conn, "/audit/policy/redaction?schema=support")
        row = row_html(html, "support.refunds")

        assert row =~
                 "Configured redaction does not match deployed trigger SQL. This table isn’t in the database. Remove it from the redaction settings, or correct its name."

        refute row =~ "gen.triggers"
      end

      test "unexpected list validation and report errors never render diagnostics or successful time",
           %{conn: conn} do
        {:ok, view, _} = live(conn, "/audit/policy/redaction")
        initial = :sys.get_state(view.pid).socket

        for stage <- [:schema_list, :schema_validation, :catalog] do
          socket =
            Phoenix.Component.assign(
              initial,
              :threadline_repo,
              unavailable_adapter({:unexpected, stage})
            )

          assert {:noreply, failed} =
                   PolicyRedactionLive.handle_params(
                     %{"schema" => "public"},
                     "http://localhost/audit/policy/redaction",
                     socket
                   )

          assert is_nil(failed.assigns.inspected_at)
          html = failed.assigns |> PolicyRedactionLive.render() |> rendered_to_string()

          assert html =~
                   "Policy inspection is unavailable for schema public. Retry the inspection before treating policy as matched."

          assert html =~ "<h2>Policy inspection unavailable</h2>"
          refute html =~ "private-unexpected-policy-canary-251"
          refute html =~ "Inspected"
        end
      end

      test "structured schema URL and submit stay correctable without a public inspection fallback",
           %{conn: conn} do
        {:ok, view, _} = live(conn, "/audit/policy/redaction?schema[bad]=value")
        assert render(view) =~ "Choose a schema from the list"
        socket = :sys.get_state(view.pid).socket
        assert socket.assigns.report == nil

        assert {:noreply, invalid} =
                 PolicyRedactionLive.handle_event(
                   "select-schema",
                   %{"schema" => %{"bad" => "value"}},
                   socket
                 )

        assert invalid.assigns.report == nil
        assert invalid.assigns.inspected_at == nil
      end

      test "schema and catalog read failures stay unavailable and retry with the selected schema",
           %{conn: conn} do
        {:ok, view, _html} = live(conn, "/audit/policy/redaction?schema=public")
        initial = :sys.get_state(view.pid).socket

        for stage <- [:schema_list, :schema_validation, :catalog] do
          socket = Phoenix.Component.assign(initial, :threadline_repo, unavailable_adapter(stage))

          assert {:noreply, failed} =
                   PolicyRedactionLive.handle_params(
                     %{"schema" => "public"},
                     "http://localhost/audit/policy/redaction?schema=public",
                     socket
                   )

          assert_policy_unavailable(failed)

          assert {:noreply, still_failed} =
                   PolicyRedactionLive.handle_params(
                     %{"schema" => "public"},
                     "http://localhost/audit/policy/redaction?schema=public",
                     failed
                   )

          assert_policy_unavailable(still_failed)

          recovered = Phoenix.Component.assign(still_failed, :threadline_repo, Repo)

          assert {:noreply, recovered} =
                   PolicyRedactionLive.handle_params(
                     %{"schema" => "public"},
                     "http://localhost/audit/policy/redaction?schema=public",
                     recovered
                   )

          assert recovered.assigns.schema_param == "public"
          assert recovered.assigns.report.summary.config_matches_deployed > 0
        end
      end

      test "a failed reinspection clears the previous comparison rather than leaving match assurance",
           %{conn: conn} do
        {:ok, view, _html} = live(conn, "/audit/policy/redaction")
        socket = :sys.get_state(view.pid).socket
        assert socket.assigns.report.summary.config_matches_deployed > 0
        socket = Phoenix.Component.assign(socket, :threadline_repo, unavailable_adapter(:catalog))

        assert {:noreply, failed} =
                 PolicyRedactionLive.handle_params(
                   %{"schema" => "public"},
                   "http://localhost/audit/policy/redaction?schema=public",
                   socket
                 )

        assert_policy_unavailable(failed)
      end

      test "declares the host-schema picker as its form capability" do
        source = File.read!("lib/threadline/operator_surface/live/policy_redaction_live.ex")

        assert source =~
                 ~s(@ui_form_policy {:has_forms, "host-schema picker for the redaction diff view"})
      end

      test "renders unsupported state when policy access is disabled", %{conn: conn} do
        Application.put_env(:threadline, :test_allow_policy, false)
        on_exit(fn -> Application.put_env(:threadline, :test_allow_policy, true) end)

        {:ok, _view, html} = live(conn, "/audit/policy/redaction")
        assert html =~ "Audit field rules aren’t turned on"
        assert html =~ "Your app hasn’t enabled Audit field rules."
        refute html =~ "support lane"
        assert html =~ "mix threadline.policy.show"
        refute html =~ "Redaction assurance"
      end

      test "renders presenter-driven sections in locked order with safe detail copy", %{
        conn: conn
      } do
        {:ok, _view, html} = live(conn, "/audit/policy/redaction")
        report = RedactionPresenter.build(repo: Repo, schema: "public")
        configured_rows = Enum.filter(report.tables, &(&1.table in @tables))

        grouped =
          Enum.map(report.grouped, fn {status, rows} ->
            {status, Enum.filter(rows, &(&1.table in @tables))}
          end)

        report = %{
          report
          | tables: configured_rows,
            grouped: grouped,
            summary: Map.new(grouped, fn {status, rows} -> {status, length(rows)} end)
        }

        assert html =~ "Redaction policy"
        assert html =~ "Check whether installed database triggers match"
        assert html =~ ~s(class="tl-policy__controls")
        assert html =~ "This inspection compares current deployed trigger definitions only."

        assert html =~
                 "It does not establish whether historical audit rows or downstream exports were redacted."

        assert count_occurrences(html, ~s(aria-label="Redaction policy posture")) == 1
        refute html =~ ~s(class="tl-trust-rail")
        refute html =~ ~s(class="tl-summary-grid")
        assert section_titles(html) == expected_section_titles(report)

        assert section_tables(html, section_heading(report, :drift_detected)) ==
                 Enum.map(report.grouped[:drift_detected], & &1.table)

        assert section_tables(html, section_heading(report, :could_not_introspect)) ==
                 Enum.map(report.grouped[:could_not_introspect], & &1.table)

        assert section_tables(html, section_heading(report, :config_matches_deployed)) ==
                 Enum.map(report.grouped[:config_matches_deployed], & &1.table)

        assert html =~ "Drift detected"
        assert html =~ "Could not inspect (#{length(report.grouped[:could_not_introspect])})"
        assert html =~ "Could not inspect"
        refute html =~ "Could not introspect ("
        assert html =~ "Config matches deployed"
        assert html =~ "Redaction drift detected"
        refute html =~ "Run redaction"
        refute html =~ "Redact records permanently"
        refute html =~ "Destroy redacted values"

        assert html =~ "Configured redaction does not match deployed trigger SQL."
        assert html =~ "Could not inspect deployed trigger SQL."
        assert html =~ "Configured redaction matches deployed trigger redaction."
        refute html =~ "latest proof record"

        assert html =~ "No deployed Threadline trigger found for configured table."
        assert html =~ "Deployed trigger SQL did not match the expected Threadline trigger shape."

        assert html =~ ~s(<th scope="col">Configured</th>)
        assert html =~ ~s(<th scope="col">Deployed</th>)
        assert html =~ ~s(<th scope="row" data-label="Field">Replacement</th>)
        assert html =~ "[MASKED]"
        assert html =~ "[DEPLOYED]"
        assert html =~ "password_hash"
        assert html =~ "email"
        assert html =~ "not available"

        assert Enum.member?(Enum.map(report.grouped[:drift_detected], & &1.table), @bravo)
        assert Enum.member?(Enum.map(report.grouped[:drift_detected], & &1.table), @delta)

        assert Enum.member?(Enum.map(report.grouped[:could_not_introspect], & &1.table), @charlie)

        assert Enum.member?(
                 Enum.map(report.grouped[:config_matches_deployed], & &1.table),
                 @alpha
               )

        Enum.each(report.tables, fn row ->
          assert html =~ row.table
          assert html =~ row.hint

          if row.warning do
            assert html =~ row.warning
          end

          assert html =~ status_label(row.status)
        end)

        refute html =~ "alice@example.com"
        refute html =~ "super-secret"
        refute html =~ "raw-trigger-sql-canary-241"
        refute html =~ "sample-value-canary-241"
        refute html =~ "redacted-value-canary-241"
      end

      test "selects support host schema and links Timeline with table_schema", %{conn: conn} do
        prepare_support_tickets!()

        Application.put_env(:threadline, :trigger_capture,
          tables: %{
            @alpha => [mask: ["email"]],
            "support.tickets" => [
              exclude: ["password_hash"],
              mask: ["email"],
              mask_placeholder: "[MASKED]"
            ]
          }
        )

        {:ok, _view, html} = live(conn, "/audit/policy/redaction?schema=support")

        assert html =~ "Redaction policy"
        assert html =~ "Host schema"
        assert html =~ "support"
        assert html =~ "support.tickets"
        assert html =~ ~s|name="schema"|
        assert html =~ ~s|href="/audit/timeline?table_schema=support&amp;table=tickets"|
        refute html =~ @alpha
      end

      test "invalid schema param renders explicit schema error", %{conn: conn} do
        {:ok, _view, html} = live(conn, "/audit/policy/redaction?schema=Public")

        assert html =~ "Could not load redaction policy for Public"
        assert html =~ "Use public schema"
        assert html =~ ~s|href="/audit/policy/redaction?schema=public"|
        refute html =~ @alpha
      end

      test "schema picker patches to the selected host schema", %{conn: conn} do
        # A second host schema of its own: Threadline's storage schema is not
        # listed, so `public` alone offers no choice.
        prepare_support_tickets!()

        {:ok, view, html} = live(conn, "/audit/policy/redaction")

        assert html =~ ~s|id="policy-redaction-schema"|
        assert html =~ ~s|name="schema"|

        render_change(view, "select-schema", %{"schema" => "public"})

        assert_patch(view, "/audit/policy/redaction?schema=public")
      end

      test "a single listed schema other than public can still be chosen", %{conn: conn} do
        {:ok, view, _html} = live(conn, "/audit/policy/redaction")
        socket = :sys.get_state(view.pid).socket
        # What a host with no tables of its own in `public` lists.
        assigns = Map.put(socket.assigns, :available_schemas, ["support"])

        html = rendered_to_string(PolicyRedactionLive.render(assigns))

        assert html =~ ~s|id="policy-redaction-schema"|
        assert html =~ ~s|value="support"|
      end

      test "an empty configured policy with no deployed trigger is drift and can be reinspected",
           %{
             conn: conn
           } do
        Application.put_env(:threadline, :trigger_capture, tables: %{@delta => []})

        {:ok, _view, html} = live(conn, "/audit/policy/redaction")
        delta_row = row_html(html, @delta)

        assert delta_row =~ "Drift detected"
        assert delta_row =~ "No deployed Threadline trigger found for configured table."

        # A page refresh re-runs the inspection; there is no in-page refresh control.
        {:ok, _reloaded, refreshed_html} = live(conn, "/audit/policy/redaction")
        assert row_html(refreshed_html, @delta) =~ "Drift detected"
        refute refreshed_html =~ "Configured policy matches deployed trigger policy"
      end
    end

    defp unavailable_adapter(stage) do
      %{
        pid: stage,
        sql: Threadline.OperatorSurface.PolicyRedactionLiveTest.UnavailableSQL,
        telemetry: {Repo, false, [:threadline, :test]},
        opts: [],
        log_stacktrace_mfa: nil
      }
    end

    defp assert_policy_unavailable(socket) do
      assert socket.assigns.schema_param == "public"
      assert socket.assigns.form_error == nil
      assert socket.assigns.report == nil
      assert socket.assigns.sections == []
      html = socket.assigns |> PolicyRedactionLive.render() |> rendered_to_string()
      assert html =~ "Policy inspection unavailable"

      assert html =~
               "Policy inspection is unavailable for schema public. Retry the inspection before treating policy as matched."

      refute html =~ "private-policy-outage-canary-241"
      refute html =~ "No configured policy to compare"
      refute html =~ "Configured policy matches deployed trigger policy"
    end

    # -----------------------------------------------------------------------
    # DATA-01 / D-10: the redaction page stays a 2-col Configured-vs-Deployed
    # diff table (NOT converted to kv — that would destroy the comparison). The
    # field <th> rows gain scope="row" so the field name is announced as the row
    # header AND renders when the table stacks at <=480px (data-label). D-19: no
    # bulk multi-select / select-all-over-destructive control exists.
    # -----------------------------------------------------------------------
    describe "diff-table collapse + no bulk multi-select (D-10/D-19)" do
      test "field header cells carry scope=row and a stacking label", %{conn: conn} do
        {:ok, _view, html} = live(conn, "/audit/policy/redaction")

        # Three field rows (exclude / mask / mask placeholder) each get scope="row".
        scope_row_count =
          Regex.scan(~r/<th scope="row"/, html) |> length()

        assert scope_row_count >= 3,
               "each of the three field <th> rows must carry scope=\"row\" (got #{scope_row_count})"

        # The field name must render when the table stacks (data-label drives the
        # responsive ::before label), and the table stays the 2-col diff table.
        assert html =~ ~s(<th scope="row" data-label="Field">Left out</th>)
        assert html =~ ~s(<th scope="row" data-label="Field">Redacted</th>)
        assert html =~ ~s(<th scope="row" data-label="Field">Replacement</th>)
        assert html =~ "tl-table--policy"
      end

      test "no bulk multi-select / select-all-over-destructive control exists", %{conn: conn} do
        {:ok, _view, html} = live(conn, "/audit/policy/redaction")

        refute html =~ ~s(type="checkbox"),
               "no per-row/select-all checkbox over destructive actions (D-19)"

        refute html =~ "select-all"
        refute html =~ "select_all"
      end
    end

    describe "Phase 186 focused governance posture" do
      test "pins exact all-clear posture copy in the LiveView source" do
        src = File.read!("lib/threadline/operator_surface/live/policy_redaction_live.ex")

        assert src =~ "Configured policy matches deployed trigger policy"
        assert src =~ "View results"
      end

      test "hides contextual Coverage and Evidence links when those features are disabled", %{
        conn: conn
      } do
        {:ok, _view, html} = live(conn, "/audit/policy/redaction")

        refute html =~ ~s(href="/audit/coverage")
        refute html =~ ~s(href="/audit/evidence?subject=redaction_policy")
      end
    end

    defp create_table!(table) do
      Repo.query!("""
      CREATE TABLE #{table} (
        id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
        email text NOT NULL,
        password_hash text NOT NULL,
        display_name text NOT NULL DEFAULT ''
      )
      """)
    end

    defp reset_table!(table) do
      Repo.query!("DROP TRIGGER IF EXISTS threadline_audit_#{table} ON #{table}")
      Repo.query!(TriggerSQL.drop_function_for_table(table))
      Repo.query!("DROP FUNCTION IF EXISTS threadline_capture_changes_#{table}()")
    end

    defp install_match_trigger!(table, opts) do
      sql =
        TriggerSQL.install_function_for_table(table,
          exclude: Keyword.get(opts, :exclude, []),
          mask: Keyword.get(opts, :mask, []),
          mask_placeholder: Keyword.get(opts, :mask_placeholder, "[REDACTED]"),
          store_changed_from: Keyword.get(opts, :store_changed_from, true)
        )

      Repo.query!(sql)
      Repo.query!(TriggerSQL.create_trigger(table, :per_table))
    end

    defp install_unintrospectable_trigger!(table) do
      Repo.query!("""
      CREATE OR REPLACE FUNCTION threadline_capture_changes_#{table}()
      RETURNS trigger
      LANGUAGE plpgsql
      AS $$
      BEGIN
        -- raw-trigger-sql-canary-241 SELECT 'sample-value-canary-241';
        -- redacted-value-canary-241
        RETURN NEW;
      END;
      $$;
      """)

      Repo.query!("""
      CREATE TRIGGER threadline_audit_#{table}
      AFTER INSERT OR UPDATE OR DELETE ON #{table}
      FOR EACH ROW
      EXECUTE FUNCTION threadline_capture_changes_#{table}();
      """)
    end

    defp prepare_support_tickets! do
      Repo.query!("DROP SCHEMA IF EXISTS support CASCADE")
      Repo.query!("CREATE SCHEMA support")

      Repo.query!("""
      CREATE TABLE support.tickets (
        id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
        email text NOT NULL,
        password_hash text NOT NULL,
        subject text NOT NULL DEFAULT ''
      )
      """)

      Repo.query!(
        TriggerSQL.install_function_for_table("support.tickets",
          exclude: ["password_hash"],
          mask: ["email"],
          mask_placeholder: "[MASKED]",
          store_changed_from: true
        )
      )

      Repo.query!(TriggerSQL.create_trigger("support.tickets", :per_table))

      on_exit(fn ->
        Repo.query!(TriggerSQL.drop_trigger("support.tickets"))
        Repo.query!(TriggerSQL.drop_function_for_table("support.tickets"))
        Repo.query!("DROP SCHEMA IF EXISTS support CASCADE")
      end)
    end

    defp section_titles(html) do
      Regex.scan(~r/<h3 class="tl-section__title">([^<]+)<\/h3>/, html, capture: :all_but_first)
      |> List.flatten()
    end

    defp expected_section_titles(report) do
      [
        section_heading(report, :drift_detected),
        section_heading(report, :could_not_introspect),
        section_heading(report, :config_matches_deployed)
      ]
    end

    defp section_heading(report, status) do
      count = Map.fetch!(report.summary, status)
      "#{status_label(status)} (#{count})"
    end

    defp section_tables(html, heading) do
      [_, body] =
        Regex.run(
          ~r/<h3 class="tl-section__title">#{Regex.escape(heading)}<\/h3><\/div><div class="tl-policy__rows">(.+?)<\/div><\/section>/s,
          html
        )

      Regex.scan(~r/class="tl-policy__table">([^<]+)</, body, capture: :all_but_first)
      |> List.flatten()
    end

    defp row_html(html, table) do
      html
      |> then(&Regex.scan(~r/<details[^>]*>.*?<\/details>/s, &1))
      |> Enum.find(fn [row] ->
        Regex.match?(~r/class="tl-policy__table">#{Regex.escape(table)}</, row)
      end)
      |> List.first()
    end

    defp status_label(:drift_detected), do: "Drift detected"
    defp status_label(:could_not_introspect), do: "Could not inspect"
    defp status_label(:config_matches_deployed), do: "Config matches deployed"

    defp count_occurrences(html, needle) do
      html
      |> :binary.matches(needle)
      |> length()
    end
  end
end
