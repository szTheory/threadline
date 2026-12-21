defmodule ThreadlinePhoenixWeb.OperatorSurfaceTest do
  use ThreadlinePhoenixWeb.ConnCase, async: false

  import Ecto.Query
  import ThreadlinePhoenix.AccountsFixtures
  import ThreadlinePhoenix.HelpDeskFixtures

  alias Threadline.Capture.AuditChange
  alias Threadline.Semantics.{ActorRef, AuditContext}
  alias Threadline.StorageSchema
  alias ThreadlinePhoenix.Blog
  alias ThreadlinePhoenix.Demo.Tables
  alias ThreadlinePhoenix.HelpDesk
  alias ThreadlinePhoenix.Repo

  test "anonymous request is rejected", %{conn: conn} do
    conn = get(conn, "/audit/transactions/123")
    assert redirected_to(conn) == "/users/log_in"
    assert get_session(conn, :user_return_to) == "/audit/transactions/123"
  end

  test "threadline admin favicon asset is served", %{conn: conn} do
    conn = get(conn, "/images/threadline-admin-favicon.svg")
    body = response(conn, 200)
    source = File.read!(Path.expand("../../../../brand/assets/icon/favicon.svg", __DIR__))

    assert body == source
    assert body =~ ~s|viewBox="-30.740 -11.993 62.850 62.850"|
    assert body =~ ~s|<title>Threadline</title>|
    assert body =~ "#4781E6"
    assert body =~ "#0F1728"
    assert body =~ "#D7DEEA"
    assert body =~ "@media (prefers-color-scheme:dark)"
    assert get_resp_header(conn, "content-type") == ["image/svg+xml"]
  end

  test "demo home and login retain the shared favicon while Admin uses its own", %{conn: conn} do
    for path <- ["/", "/users/log_in"] do
      html = conn |> get(path) |> html_response(200)

      assert html =~ ~s|href="/favicon.ico"|
      refute html =~ ~s|href="/images/threadline-admin-favicon.svg"|
    end

    user = user_fixture(email: "admin@example.com")

    landing =
      conn
      |> login_via_sigra(user)
      |> get("/audit?from=")

    assert redirected_to(landing) == "/audit/timeline?from="

    admin_html =
      landing
      |> recycle()
      |> get(redirected_to(landing))
      |> html_response(200)

    assert admin_html =~ ~s|href="/images/threadline-admin-favicon.svg"|
    refute admin_html =~ ~s|href="/favicon.ico"|

    favicon_path =
      Path.expand("../../../../examples/threadline_phoenix/priv/static/favicon.ico", __DIR__)

    favicon_conn = get(conn, "/favicon.ico")
    assert response(favicon_conn, 200) == File.read!(favicon_path)
    assert get_resp_header(favicon_conn, "content-type") == ["image/vnd.microsoft.icon"]
  end

  test "authenticated admin request reaches the surface", %{conn: conn} do
    user = user_fixture(email: "admin@example.com")
    org = organization_fixture()
    membership_fixture(org, user_id: to_string(user.id), role: "agent")

    conn =
      conn
      |> login_via_sigra(user)
      |> get("/audit/transactions/00000000-0000-0000-0000-000000000000")

    assert html_response(conn, 200) =~ "Transaction not found"
  end

  test "RelayDesk's Acme ticket shortcut opens Timeline with only the seeded request ID", %{
    conn: conn
  } do
    user = user_fixture(email: "admin@example.com")
    authenticated_conn = login_via_sigra(conn, user)
    home = authenticated_conn |> get("/") |> html_response(200)

    path = "/audit/timeline?correlation_id=walk-acme-4521-close"
    assert home =~ "Acme ticket #4521 timeline"
    assert home =~ ~s(href="#{path}")

    timeline = authenticated_conn |> get(path) |> html_response(200)
    assert timeline =~ "walk-acme-4521-close"
    refute timeline =~ "Time window"
  end

  test "theme choices submit immediately and retain the filtered local return", %{conn: conn} do
    user = user_fixture(email: "admin@example.com")
    org = organization_fixture()
    membership_fixture(org, user_id: to_string(user.id), role: "agent")

    authenticated_conn = login_via_sigra(conn, user)
    to = DateTime.utc_now() |> DateTime.truncate(:second)
    from = DateTime.add(to, -3600, :second)

    path =
      "/audit/timeline?" <>
        URI.encode_query([
          {"from", from |> DateTime.to_iso8601() |> String.slice(0..15)},
          {"to", to |> DateTime.to_iso8601() |> String.slice(0..15)}
        ])

    initial_conn = get(authenticated_conn, path)
    initial_html = html_response(initial_conn, 200)

    assert initial_html =~ ~s|data-tl-theme="dark"|

    conn =
      Enum.reduce(~w(system light dark), initial_conn, fn theme, current_conn ->
        csrf = csrf_token!(html_response(current_conn, 200))

        posted_conn =
          current_conn
          |> recycle()
          |> put_private(:plug_skip_csrf_protection, false)
          |> put_req_header("referer", "http://www.example.com#{path}")
          |> post("/audit/theme", %{"_csrf_token" => csrf, "theme" => theme})

        assert redirected_to(posted_conn) == path
        assert get_session(posted_conn, :tl_theme) == theme
        assert %{value: ^theme} = posted_conn.resp_cookies["tl_theme"]

        persisted_conn = posted_conn |> recycle() |> get(path)
        persisted_html = html_response(persisted_conn, 200)
        assert persisted_html =~ ~s|data-tl-theme="#{theme}"|
        persisted_conn
      end)

    assert html_response(conn, 200) =~ ~s|aria-pressed="true"|
  end

  test "invalid themes are ignored and unsafe return targets are constrained", %{conn: conn} do
    user = user_fixture(email: "admin@example.com")
    org = organization_fixture()
    membership_fixture(org, user_id: to_string(user.id), role: "agent")

    authenticated_conn = login_via_sigra(conn, user)
    form_conn = get(authenticated_conn, "/audit/timeline?from=")
    csrf = csrf_token!(html_response(form_conn, 200))

    invalid_conn =
      form_conn
      |> recycle()
      |> put_private(:plug_skip_csrf_protection, false)
      |> put_req_header("referer", "/audit/timeline")
      |> post("/audit/theme", %{"_csrf_token" => csrf, "theme" => "sepia"})

    assert redirected_to(invalid_conn) == "/audit/timeline"
    refute Map.has_key?(invalid_conn.resp_cookies, "tl_theme")
    assert get_session(invalid_conn, :tl_theme) == nil

    unsafe_conn =
      form_conn
      |> recycle()
      |> put_private(:plug_skip_csrf_protection, false)
      |> put_req_header("referer", "https://attacker.example/audit/timeline?from=private")
      |> post("/audit/theme", %{"_csrf_token" => csrf, "theme" => "light"})

    assert redirected_to(unsafe_conn) == "/audit"
    assert get_session(unsafe_conn, :tl_theme) == "light"
    assert %{value: "light"} = unsafe_conn.resp_cookies["tl_theme"]
  end

  test "invalid CSRF token is rejected before theme persistence", %{conn: conn} do
    user = user_fixture(email: "admin@example.com")
    org = organization_fixture()
    membership_fixture(org, user_id: to_string(user.id), role: "agent")

    authenticated_conn = login_via_sigra(conn, user)
    form_conn = get(authenticated_conn, "/audit/timeline?from=")
    _csrf = csrf_token!(html_response(form_conn, 200))

    assert_raise Plug.CSRFProtection.InvalidCSRFTokenError, fn ->
      form_conn
      |> recycle()
      |> put_private(:plug_skip_csrf_protection, false)
      |> put_req_header("referer", "/audit/timeline")
      |> post("/audit/theme", %{"_csrf_token" => "invalid", "theme" => "light"})
    end
  end

  test "support user only sees transactions scoped to their organization", %{conn: conn} do
    user = user_fixture(email: "support@example.com")
    org1 = organization_fixture()
    org2 = organization_fixture()
    membership_fixture(org1, user_id: to_string(user.id), role: "support")

    {:ok, visible_tx} = create_post_for_org(to_string(org1.id), "support-visible")
    {:ok, hidden_tx} = create_post_for_org(to_string(org2.id), "support-hidden")

    conn = login_via_sigra(conn, user)

    visible_conn = get(conn, "/audit/transactions/#{visible_tx}")
    visible_html = html_response(visible_conn, 200)
    refute visible_html =~ "Transaction not found"
    assert visible_html =~ "posts"

    hidden_conn = get(conn, "/audit/transactions/#{hidden_tx}")
    assert html_response(hidden_conn, 200) =~ "Transaction not found"
  end

  test "admin user can reach evidence surface", %{conn: conn} do
    user = user_fixture(email: "admin@example.com")
    org = organization_fixture()
    membership_fixture(org, user_id: to_string(user.id), role: "agent")

    conn =
      conn
      |> login_via_sigra(user)
      |> get("/audit/evidence")

    html = html_response(conn, 200)
    refute html =~ "Results aren’t turned on"
  end

  test "support user sees unsupported evidence view", %{conn: conn} do
    user = user_fixture(email: "support@example.com")
    org = organization_fixture()
    membership_fixture(org, user_id: to_string(user.id), role: "support")

    conn =
      conn
      |> login_via_sigra(user)
      |> get("/audit/evidence")

    assert html_response(conn, 200) =~ "Results aren’t turned on"
  end

  test "support user cannot export from the shared operator surface", %{conn: conn} do
    user = user_fixture(email: "support@example.com")
    org = organization_fixture()
    membership_fixture(org, user_id: to_string(user.id), role: "support")

    conn =
      conn
      |> login_via_sigra(user)
      |> get("/audit/exports/changes.csv?from=2020-01-01T00:00&to=2099-01-01T00:00")

    assert response(conn, 403) == "forbidden"
  end

  test "admin reaches ticket_replies row history via :schemas mount", %{conn: conn} do
    Ecto.Adapters.SQL.Sandbox.unboxed_run(Repo, fn ->
      org = organization_fixture()
      agent = agent_fixture(org, %{user_id: "history-admin"})
      ticket = ticket_fixture(org, agent)
      ctx = audit_context_for_user("history-admin")

      assert {:ok, result} =
               HelpDesk.ticket_replied_and_closed(
                 ctx,
                 org,
                 ticket,
                 %{body: "public reply", internal_note_body: nil},
                 %{status: "closed", closed_at: DateTime.utc_now(:second)},
                 []
               )

      reply_change =
        Repo.one!(
          from(ac in AuditChange,
            where: ac.transaction_id == ^result.audit_transaction_id,
            where: ac.table_name == "ticket_replies",
            where: ac.op == "insert"
          ),
          StorageSchema.repo_opts()
        )

      reply_pk = reply_change.table_pk["id"]
      tx_id = result.audit_transaction_id

      user = user_fixture(email: "admin@example.com")
      membership_fixture(org, user_id: to_string(user.id), role: "agent")

      conn =
        conn
        |> login_via_sigra(user)
        |> get("/audit/transactions/#{tx_id}/history/ticket_replies/#{reply_pk}")

      html = html_response(conn, 200)
      assert html =~ "Row history: ticket_replies"
      assert html =~ ~s|data-tl-copy="#{reply_pk}"|
      refute html =~ "not mapped to an Ecto schema"

      Repo.query!(Tables.truncate_sql(), [])
    end)
  end

  test "agent membership without admin email receives 403 on audit", %{conn: conn} do
    user = user_fixture(email: "agent-only@example.com")
    org = organization_fixture()
    membership_fixture(org, user_id: to_string(user.id), role: "agent")

    conn =
      conn
      |> login_via_sigra(user)
      |> get("/audit")

    html = html_response(conn, 403)
    assert html =~ "Operator access required"
    refute html == "Forbidden"
  end

  defp create_post_for_org(org_id, slug) do
    unique_slug = "#{slug}-#{System.unique_integer([:positive])}"

    Ecto.Adapters.SQL.Sandbox.unboxed_run(Repo, fn ->
      {:ok, actor_ref} = ActorRef.new(:user, "support-#{org_id}")

      audit_context = %AuditContext{
        actor_ref: actor_ref,
        request_id: "req-#{unique_slug}",
        correlation_id: "corr-#{unique_slug}"
      }

      with {:ok, %{audit_transaction_id: tx_id}} <-
             Blog.create_post(audit_context, %{title: unique_slug, slug: unique_slug},
               organization_id: org_id
             ),
           true <- is_binary(tx_id) do
        {:ok, tx_id}
      else
        _ -> {:error, :missing_audit_transaction_id}
      end
    end)
  end

  defp csrf_token!(html) do
    case Regex.run(~r/<input[^>]*name="_csrf_token"[^>]*value="([^"]+)"/, html) do
      [_, token] -> token
      _ -> flunk("expected the mounted theme form to render a CSRF token")
    end
  end
end
