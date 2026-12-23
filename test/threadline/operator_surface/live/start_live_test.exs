if Code.ensure_loaded?(Phoenix.LiveView) do
  defmodule Threadline.OperatorSurface.StartLiveTest.Auth do
    def authorize(_), do: true

    def coverage_authorize(_),
      do: Application.get_env(:threadline, :test_start_live_coverage, true)

    def scoped_authorize(_), do: {:ok, %{tenant_id: "support"}}
  end

  defmodule Threadline.OperatorSurface.StartLiveTest.FakeUser do
    use Ecto.Schema

    @primary_key {:id, :string, autogenerate: false}
    schema "users" do
      field(:name, :string)
    end
  end

  defmodule Threadline.OperatorSurface.StartLiveTest.FakeTicketReply do
    use Ecto.Schema

    @primary_key {:id, :string, autogenerate: false}
    schema "ticket_replies" do
      field(:body, :string)
    end
  end

  defmodule Threadline.OperatorSurface.StartLiveTest.Router do
    use Threadline.OperatorSurfaceTest.Router

    alias Threadline.OperatorSurface.StartLiveTest.Auth

    scope "/" do
      pipe_through(:browser)

      Threadline.OperatorSurface.Router.threadline_operator_surface("/audit",
        adopter_acknowledges_unauthenticated: true,
        repo: Threadline.Test.Repo,
        schemas: %{
          "ticket_replies" => Threadline.OperatorSurface.StartLiveTest.FakeTicketReply,
          "users" => Threadline.OperatorSurface.StartLiveTest.FakeUser
        },
        coverage_authorize_fn: &Auth.coverage_authorize/1,
        policy_authorize_fn: &Auth.authorize/1,
        evidence_authorize_fn: &Auth.authorize/1,
        export_authorize_fn: &Auth.authorize/1
      )
    end
  end

  defmodule Threadline.OperatorSurface.StartLiveTest.ScopedRouter do
    use Threadline.OperatorSurfaceTest.Router

    alias Threadline.OperatorSurface.StartLiveTest.Auth

    scope "/" do
      pipe_through(:browser)

      Threadline.OperatorSurface.Router.threadline_operator_surface("/audit_scoped",
        repo: Threadline.Test.Repo,
        schemas: %{
          "ticket_replies" => Threadline.OperatorSurface.StartLiveTest.FakeTicketReply,
          "users" => Threadline.OperatorSurface.StartLiveTest.FakeUser
        },
        authorize_fn: &Auth.scoped_authorize/1,
        coverage_authorize_fn: &Auth.coverage_authorize/1,
        policy_authorize_fn: &Auth.authorize/1,
        evidence_authorize_fn: &Auth.authorize/1,
        export_authorize_fn: &Auth.authorize/1
      )
    end
  end

  defmodule Threadline.OperatorSurface.StartLiveTest.SystemRouter do
    use Threadline.OperatorSurfaceTest.Router

    alias Threadline.OperatorSurface.StartLiveTest.Auth

    scope "/" do
      pipe_through(:browser)

      Threadline.OperatorSurface.Router.threadline_operator_surface("/audit_system",
        adopter_acknowledges_unauthenticated: true,
        repo: Threadline.Test.Repo,
        schemas: %{
          "ticket_replies" => Threadline.OperatorSurface.StartLiveTest.FakeTicketReply,
          "users" => Threadline.OperatorSurface.StartLiveTest.FakeUser
        },
        theme: :system,
        coverage_authorize_fn: &Auth.coverage_authorize/1,
        policy_authorize_fn: &Auth.authorize/1,
        evidence_authorize_fn: &Auth.authorize/1,
        export_authorize_fn: &Auth.authorize/1
      )
    end
  end

  defmodule Threadline.OperatorSurface.StartLiveTest.DynamicMountRouter do
    use Threadline.OperatorSurfaceTest.Router

    alias Threadline.OperatorSurface.StartLiveTest.Auth

    scope "/accounts/:account_id/audit" do
      pipe_through(:browser)

      Threadline.OperatorSurface.Router.threadline_operator_surface("/",
        authorize_fn: &Auth.scoped_authorize/1,
        repo: Threadline.Test.Repo,
        coverage_authorize_fn: &Auth.coverage_authorize/1
      )
    end
  end

  defmodule Threadline.OperatorSurface.StartLiveTest.Endpoint do
    use Threadline.OperatorSurfaceTest.Endpoint,
      router: Threadline.OperatorSurface.StartLiveTest.Router
  end

  defmodule Threadline.OperatorSurface.StartLiveTest.ScopedEndpoint do
    use Threadline.OperatorSurfaceTest.Endpoint,
      router: Threadline.OperatorSurface.StartLiveTest.ScopedRouter
  end

  defmodule Threadline.OperatorSurface.StartLiveTest.SystemEndpoint do
    use Threadline.OperatorSurfaceTest.Endpoint,
      router: Threadline.OperatorSurface.StartLiveTest.SystemRouter
  end

  defmodule Threadline.OperatorSurface.StartLiveTest.DynamicMountEndpoint do
    use Threadline.OperatorSurfaceTest.Endpoint,
      router: Threadline.OperatorSurface.StartLiveTest.DynamicMountRouter
  end

  defmodule Threadline.OperatorSurface.Live.StartLiveTest do
    use Threadline.DataCase, async: false

    use Threadline.OperatorSurfaceCase,
      endpoint: Threadline.OperatorSurface.StartLiveTest.Endpoint

    alias Threadline.Governance.SavedView
    alias Threadline.Semantics.ActorRef

    setup_all do
      original_interval = Application.get_env(:threadline, :coverage_poll_ms)
      original_start_live_coverage = Application.get_env(:threadline, :test_start_live_coverage)
      Application.put_env(:threadline, :coverage_poll_ms, 5_000)
      Application.put_env(:threadline, :test_start_live_coverage, true)

      on_exit(fn ->
        if original_interval do
          Application.put_env(:threadline, :coverage_poll_ms, original_interval)
        else
          Application.delete_env(:threadline, :coverage_poll_ms)
        end

        if is_nil(original_start_live_coverage) do
          Application.delete_env(:threadline, :test_start_live_coverage)
        else
          Application.put_env(
            :threadline,
            :test_start_live_coverage,
            original_start_live_coverage
          )
        end
      end)

      start_endpoint!(@endpoint)
      :ok
    end

    setup do
      Repo.delete_all(SavedView, repo_opts())

      {:ok, actor_ref} = ActorRef.new(:user, "home-operator")

      conn =
        build_conn()
        |> Plug.Test.init_test_session(
          threadline_actor_ref: Jason.encode!(ActorRef.to_map(actor_ref))
        )

      {:ok, conn: conn, actor_ref: actor_ref}
    end

    test "surface root redirects to Timeline and preserves filter query", %{conn: conn} do
      path =
        "/audit?from=2026-06-01T00%3A00&to=2026-06-02T23%3A59&table=ticket_replies&correlation_id=case%2F42"

      response = get(conn, path)

      assert redirected_to(response) ==
               "/audit/timeline?from=2026-06-01T00%3A00&to=2026-06-02T23%3A59&table=ticket_replies&correlation_id=case%2F42"
    end

    test "Timeline is the active shell landing", %{conn: conn} do
      {:ok, view, html} = live_timeline(conn, "/audit/timeline")

      assert html =~ ~s|class="tl-timeline-command__title">Timeline</h1>|
      assert has_element?(view, ~s|a[data-testid="operator-nav-timeline"][aria-current="page"]|)
      assert html =~ ~s|class="tl-topbar__brand" href="/audit/timeline"|
      refute html =~ "Audit overview"
      refute html =~ ~s|data-testid="operator-nav-overview"|
      refute has_element?(view, ".tl-home")
    end

    test "surface root redirect preserves configured theme on Timeline", %{conn: conn} do
      root_response = get(conn, "/audit")
      assert redirected_to(root_response) == "/audit/timeline"

      {:ok, _view, html} = live_timeline(recycle(root_response), "/audit/timeline")

      assert html =~ ~s|data-tl-theme="dark"|
    end

    test "renders actor-owned saved view resume links with canonical timeline URLs", %{
      conn: conn,
      actor_ref: actor_ref
    } do
      {:ok, other_actor} = ActorRef.new(:user, "other-operator")

      insert_view!(actor_ref, "Recent deletes", %{
        "table" => "posts",
        "actor_kind" => "",
        "actor_id" => ""
      })

      insert_view!(actor_ref, "Closed this week", %{
        "table" => "tickets",
        "from" => "2026-06-01T00:00",
        "to" => "2026-06-07T23:59"
      })

      insert_view!(other_actor, "Other actor scope", %{"table" => "secrets"})

      {:ok, view, html} =
        live_timeline(
          conn,
          "/audit/timeline?from=2026-06-01T00%3A00&to=2026-06-07T23%3A59"
        )

      assert html =~ "Saved searches"
      assert html =~ "Recent deletes"
      assert has_element?(view, ~s|button[aria-label="Apply saved search Recent deletes"]|)
      assert html =~ "Closed this week"

      assert has_element?(
               view,
               ~s|button[aria-label="Apply saved search Closed this week"]|
             )

      refute html =~ "Other actor scope"
      refute html =~ "secrets"
    end

    test "Timeline exposes record lookup and correlation filters without planning provenance",
         %{
           conn: conn
         } do
      {:ok, view, html} =
        live_timeline(
          conn,
          "/audit/timeline?from=2026-06-01T00%3A00&to=2026-06-02T23%3A59&table=ticket_replies"
        )

      assert has_element?(view, "#tl-record-lookup", "Open record history")
      assert has_element?(view, ~s|#tl-record-lookup [name="record_lookup[table]"]|)
      assert has_element?(view, ~s|#tl-record-lookup [name="record_lookup[record_id]"]|)

      assert has_element?(
               view,
               ~s|#timeline-filters [name="filter[correlation_id]"]|
             )

      assert has_element?(
               view,
               ~s|select[name="record_lookup[table]"] option[value="ticket_replies"]|
             )

      assert has_element?(view, ~s|select[name="record_lookup[table]"] option[value="users"]|)

      record_form = form_html(html, "open-row-history")

      for forbidden <- [
            ~s|name="filter[from]"|,
            ~s|name="filter[to]"|,
            ~s|name="filter[actor_kind]"|,
            ~s|name="filter[actor_id]"|,
            "query_dsl",
            "saved_search_builder"
          ] do
        refute record_form =~ forbidden
      end

      for planning_attribute <- ~w(data-earned-flow data-persona data-jtbd) do
        refute html =~ planning_attribute
      end
    end

    test "Timeline record lookup keeps its active filters and origin in row history", %{
      conn: conn
    } do
      {:ok, view, _html} =
        live_timeline(
          conn,
          "/audit/timeline?from=2026-06-01T00%3A00&to=2026-06-02T23%3A59&table=ticket_replies&correlation_id=case-42"
        )

      view
      |> form("#tl-record-lookup", %{
        "record_lookup" => %{"table" => "ticket_replies", "record_id" => " reply-123 "}
      })
      |> render_submit()

      assert_redirect(
        view,
        "/audit/rows/ticket_replies/reply-123?origin=timeline&from=2026-06-01T00%3A00&to=2026-06-02T23%3A59&table=ticket_replies&correlation_id=case-42"
      )
    end

    test "Timeline lookup preserves a long encoded record id and its return context", %{
      conn: conn
    } do
      record_id = "support/" <> String.duplicate("r", 180)

      {:ok, row_lookup, _} =
        live_timeline(
          conn,
          "/audit/timeline?from=2026-06-01T00%3A00&to=2026-06-02T23%3A59&table=ticket_replies"
        )

      row_lookup
      |> form("#tl-record-lookup", %{
        "record_lookup" => %{"table" => "ticket_replies", "record_id" => record_id}
      })
      |> render_submit()

      assert_redirect(
        row_lookup,
        "/audit/rows/ticket_replies/" <>
          URI.encode(record_id, &URI.char_unreserved?/1) <>
          "?origin=timeline&from=2026-06-01T00%3A00&to=2026-06-02T23%3A59&table=ticket_replies"
      )
    end

    test "record-first lookup validates blank and unmapped input without navigating", %{
      conn: conn
    } do
      {:ok, view, _html} =
        live_timeline(
          conn,
          "/audit/timeline?from=2026-06-01T00%3A00&to=2026-06-02T23%3A59"
        )

      assert view
             |> form("#tl-record-lookup", %{
               "record_lookup" => %{"table" => "", "record_id" => "row-1"}
             })
             |> render_submit()
             |> alert_contains?("Choose a table to open record history.")

      assert render_submit(view, "open-row-history", %{
               "record_lookup" => %{"table" => "secrets", "record_id" => "row-1"}
             })
             |> alert_contains?("Choose a table from the list.")

      assert view
             |> form("#tl-record-lookup", %{
               "record_lookup" => %{"table" => "ticket_replies", "record_id" => "   "}
             })
             |> render_submit()
             |> alert_contains?("Enter a record id.")

      assert has_element?(
               view,
               ~s|select[name="record_lookup[table]"] option[selected][value="ticket_replies"]|
             )
    end

    test "omits saved searches when the actor has no saved views", %{conn: conn} do
      {:ok, _view, html} =
        live_timeline(
          conn,
          "/audit/timeline?from=2026-06-01T00%3A00&to=2026-06-02T23%3A59"
        )

      assert html =~ "No saved searches"
      refute html =~ ~s|aria-label="Apply saved search|
      refute html =~ ~s|class="tl-home"|
    end

    defp insert_view!(actor_ref, name, filters, storage_schema \\ "threadline") do
      %SavedView{}
      |> SavedView.changeset(%{
        name: name,
        actor_ref: actor_ref,
        filters: filters
      })
      |> Repo.insert!(repo_opts(storage_schema))
    end

    defp live_timeline(conn, path) do
      case live(conn, path) do
        {:ok, _view, _html} = result -> result
        {:error, {:live_redirect, %{to: redirect_path}}} -> live_timeline(conn, redirect_path)
      end
    end

    defp form_html(html, event) do
      Regex.run(~r/<form[^>]*phx-submit="#{event}".*?<\/form>/s, html)
      |> List.first()
    end

    defp alert_contains?(html, text) do
      Regex.match?(~r/<div[^>]*role="alert"[^>]*>.*?#{Regex.escape(text)}.*?<\/div>/s, html)
    end
  end

  defmodule Threadline.OperatorSurface.Live.StartLiveDynamicMountTest do
    use Threadline.DataCase, async: false

    use Threadline.OperatorSurfaceCase,
      endpoint: Threadline.OperatorSurface.StartLiveTest.DynamicMountEndpoint

    setup_all do
      start_endpoint!(@endpoint)
      :ok
    end

    test "root redirect uses the runtime path under a dynamic host scope" do
      response =
        build_conn()
        |> get("/accounts/acme/audit?table=tickets&correlation_id=case-42")

      assert redirected_to(response) ==
               "/accounts/acme/audit/timeline?table=tickets&correlation_id=case-42"
    end
  end

  defmodule Threadline.OperatorSurface.Live.StartLiveScopedTest do
    use Threadline.DataCase, async: false

    use Threadline.OperatorSurfaceCase,
      endpoint: Threadline.OperatorSurface.StartLiveTest.ScopedEndpoint

    alias Threadline.Semantics.ActorRef

    setup_all do
      start_endpoint!(@endpoint)
      :ok
    end

    setup do
      {:ok, actor_ref} = ActorRef.new(:user, "home-operator")

      conn =
        build_conn()
        |> Plug.Test.init_test_session(
          threadline_actor_ref: Jason.encode!(ActorRef.to_map(actor_ref))
        )

      {:ok, conn: conn}
    end

    test "root redirect preserves the operator scope on Timeline", %{conn: conn} do
      response = get(conn, "/audit_scoped")
      assert redirected_to(response) == "/audit_scoped/timeline"

      {:ok, view, html} = live_timeline(recycle(response), "/audit_scoped/timeline")

      assert html =~ "Scoped access"
      assert has_element?(view, ~s|[data-testid="operator-scope"]|, "Scoped access")
      assert has_element?(view, ~s|a[href="/audit_scoped/timeline"]|, "Timeline")
      assert has_element?(view, ~s|a[href="/audit_scoped/coverage"]|)
    end

    defp live_timeline(conn, path) do
      case live(conn, path) do
        {:ok, _view, _html} = result -> result
        {:error, {:live_redirect, %{to: redirect_path}}} -> live_timeline(conn, redirect_path)
      end
    end
  end

  defmodule Threadline.OperatorSurface.Live.StartLiveThemeTest do
    use Threadline.DataCase, async: false

    use Threadline.OperatorSurfaceCase,
      endpoint: Threadline.OperatorSurface.StartLiveTest.SystemEndpoint

    alias Threadline.Semantics.ActorRef

    setup_all do
      start_endpoint!(@endpoint)
      :ok
    end

    setup do
      {:ok, actor_ref} = ActorRef.new(:user, "home-operator")

      conn =
        build_conn()
        |> Plug.Test.init_test_session(
          threadline_actor_ref: Jason.encode!(ActorRef.to_map(actor_ref))
        )

      {:ok, conn: conn}
    end

    test "root alias carries router theme to Timeline", %{conn: conn} do
      response = get(conn, "/audit_system")
      assert redirected_to(response) == "/audit_system/timeline"

      {:ok, _view, html} = live_timeline(recycle(response), "/audit_system/timeline")

      assert html =~ ~s|data-tl-theme="system"|
    end

    test "posted runtime theme values drive subsequent LiveView mounts", %{conn: conn} do
      for theme <- ~w(light dark system) do
        posted_conn =
          conn
          |> Plug.Conn.put_req_header("referer", "/audit_system")
          |> post("/audit_system/theme", %{"theme" => theme})

        assert redirected_to(posted_conn) == "/audit_system"
        assert posted_conn.resp_cookies["tl_theme"].value == theme

        {:ok, _view, html} =
          live_timeline(posted_conn |> recycle(), "/audit_system/timeline")

        assert html =~ ~s|data-tl-theme="#{theme}"|

        selected =
          html
          |> LazyHTML.from_fragment()
          |> LazyHTML.query("button[name='theme'][aria-pressed='true']")

        assert LazyHTML.attribute(selected, "value") == [theme]
      end
    end

    test "posted time display values drive subsequent LiveView mounts", %{conn: conn} do
      for time <- ~w(local utc) do
        posted_conn =
          conn
          |> Plug.Conn.put_req_header("referer", "/audit_system")
          |> post("/audit_system/theme", %{"time" => time})

        assert redirected_to(posted_conn) == "/audit_system"
        assert posted_conn.resp_cookies["tl_time"].value == time

        {:ok, _view, html} =
          live_timeline(posted_conn |> recycle(), "/audit_system/timeline")

        assert html =~ ~s|data-tl-time="#{time}"|

        selected =
          html
          |> LazyHTML.from_fragment()
          |> LazyHTML.query("button[name='time'][aria-pressed='true']")

        assert LazyHTML.attribute(selected, "value") == [time]
      end
    end

    test "an invalid time display value does not persist", %{conn: conn} do
      posted_conn =
        conn
        |> Plug.Conn.put_req_header("referer", "/audit_system/timeline")
        |> post("/audit_system/theme", %{"time" => "sidereal"})

      assert redirected_to(posted_conn) == "/audit_system/timeline"
      refute Map.has_key?(posted_conn.resp_cookies, "tl_time")
    end

    test "runtime theme redirect ignores off-surface referers", %{conn: conn} do
      posted_conn =
        conn
        |> Plug.Conn.put_req_header("referer", "https://evil.example/audit_system/timeline")
        |> post("/audit_system/theme", %{"theme" => "light"})

      assert redirected_to(posted_conn) == "/audit_system"
      assert posted_conn.resp_cookies["tl_theme"].value == "light"
    end

    test "runtime theme redirect falls back for Phoenix-unsafe local referers", %{conn: conn} do
      for referer <- ["/audit_system/%09x", "/audit_system\\x", "/audit_system?next=/%09x"] do
        posted_conn =
          conn
          |> Plug.Conn.put_req_header("referer", referer)
          |> post("/audit_system/theme", %{"theme" => "light"})

        assert redirected_to(posted_conn) == "/audit_system"
        assert posted_conn.resp_cookies["tl_theme"].value == "light"
      end
    end

    test "invalid runtime theme does not persist or report a saved preference", %{conn: conn} do
      posted_conn =
        conn
        |> Plug.Conn.put_req_header("referer", "/audit_system/timeline")
        |> post("/audit_system/theme", %{"theme" => "sepia"})

      redirect = redirected_to(posted_conn)
      assert redirect == "/audit_system/timeline"
      refute Map.has_key?(posted_conn.resp_cookies, "tl_theme")

      {:error, {:live_redirect, %{to: live_path}}} =
        posted_conn |> recycle() |> live(redirect)

      {:ok, _view, html} = live(posted_conn |> recycle(), live_path)

      assert html =~ ~s|data-tl-theme="system"|

      selected =
        html
        |> LazyHTML.from_fragment()
        |> LazyHTML.query("button[name='theme'][aria-pressed='true']")

      assert LazyHTML.attribute(selected, "value") == ["system"]
      refute html =~ ~r/name="theme" value="sepia"/
    end

    defp live_timeline(conn, path) do
      case live(conn, path) do
        {:ok, _view, _html} = result -> result
        {:error, {:live_redirect, %{to: redirect_path}}} -> live_timeline(conn, redirect_path)
      end
    end
  end
end
