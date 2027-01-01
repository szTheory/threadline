if Code.ensure_loaded?(Phoenix.LiveView) do
  defmodule Threadline.OperatorSurface.TimelineLiveTest.Router do
    use Threadline.OperatorSurfaceTest.Router

    scope "/" do
      pipe_through(:browser)

      Threadline.OperatorSurface.Router.threadline_operator_surface("/audit",
        adopter_acknowledges_unauthenticated: true,
        coverage_authorize_fn: &__MODULE__.coverage_auth/1
      )
    end

    # Deny by default, as a mount with no `coverage_authorize_fn` does.
    def coverage_auth(_mirror),
      do: Application.get_env(:threadline, :test_timeline_coverage_auth, :deny)
  end

  defmodule Threadline.OperatorSurface.TimelineLiveTest.RouteableRow do
    use Ecto.Schema

    @primary_key {:id, :string, autogenerate: false}
    schema "routeable_rows" do
      field(:title, :string)
    end
  end

  defmodule Threadline.OperatorSurface.TimelineLiveTest.SupportTicket do
    use Ecto.Schema

    @primary_key {:id, :string, autogenerate: false}
    @schema_prefix "support"
    schema "tickets" do
      field(:title, :string)
    end
  end

  defmodule Threadline.OperatorSurface.TimelineLiveTest.SchemaRouter do
    use Threadline.OperatorSurfaceTest.Router

    scope "/" do
      pipe_through(:browser)

      Threadline.OperatorSurface.Router.threadline_operator_surface("/audit_schema",
        adopter_acknowledges_unauthenticated: true,
        schemas: %{
          "routeable_rows" => Threadline.OperatorSurface.TimelineLiveTest.RouteableRow,
          "support.tickets" => Threadline.OperatorSurface.TimelineLiveTest.SupportTicket
        }
      )
    end
  end

  defmodule Threadline.OperatorSurface.TimelineLiveTest.ActorRouter do
    use Threadline.OperatorSurfaceTest.Router, browser_plugs: [:put_test_actor]

    alias Threadline.Semantics.ActorRef

    scope "/" do
      pipe_through(:browser)

      Threadline.OperatorSurface.Router.threadline_operator_surface("/audit_actor",
        actor_fn: &__MODULE__.actor_fn/1,
        authorize_fn: &__MODULE__.auth/1,
        export_authorize_fn: &__MODULE__.export_auth/1
      )
    end

    def put_test_actor(conn, _opts) do
      Plug.Conn.assign(conn, :current_user, %{id: "actor-1", role: :admin})
    end

    def actor_fn(conn) do
      case conn.assigns[:current_user] do
        %{id: id} -> %ActorRef{type: :user, id: to_string(id)}
        _ -> nil
      end
    end

    def auth(_socket), do: :ok

    def export_auth(_socket) do
      Application.get_env(:threadline, :test_timeline_export_auth, :ok)
    end
  end

  defmodule Threadline.OperatorSurface.TimelineLiveTest.Endpoint do
    use Threadline.OperatorSurfaceTest.Endpoint,
      router: Threadline.OperatorSurface.TimelineLiveTest.Router
  end

  defmodule Threadline.OperatorSurface.TimelineLiveTest.SchemaEndpoint do
    use Threadline.OperatorSurfaceTest.Endpoint,
      router: Threadline.OperatorSurface.TimelineLiveTest.SchemaRouter
  end

  # Router/endpoint for the D-20 fail-closed matrix (233-04 Task 2) — the
  # authorize_fn returns a non-nil scope but the mount configures no
  # scope_query_fn at all, so the first scoped read must raise instead of
  # silently reading unscoped.
  defmodule Threadline.OperatorSurface.TimelineLiveTest.ScopeNoFnRouter do
    use Threadline.OperatorSurfaceTest.Router

    scope "/" do
      pipe_through(:browser)

      Threadline.OperatorSurface.Router.threadline_operator_surface("/audit_scope_no_fn",
        authorize_fn: &__MODULE__.auth/1
      )
    end

    def auth(_socket), do: {:ok, %{organization_id: "org_123"}}
  end

  defmodule Threadline.OperatorSurface.TimelineLiveTest.ScopeNoFnEndpoint do
    use Threadline.OperatorSurfaceTest.Endpoint,
      router: Threadline.OperatorSurface.TimelineLiveTest.ScopeNoFnRouter
  end

  defmodule Threadline.OperatorSurface.TimelineLiveTest.TransitionRouter do
    use Threadline.OperatorSurfaceTest.Router

    import Ecto.Query

    scope "/" do
      pipe_through(:browser)

      Threadline.OperatorSurface.Router.threadline_operator_surface("/audit_transition",
        authorize_fn: &__MODULE__.auth/1,
        scope_query_fn: &__MODULE__.scope_operator_query/3
      )
    end

    def auth(_socket) do
      case Application.get_env(:threadline, :test_timeline_transition_auth, :allow) do
        :allow -> {:ok, %{organization_id: "org-239-transition"}}
        :deny -> {:error, :unauthorized}
      end
    end

    def scope_operator_query(query, %{organization_id: organization_id}, %{
          surface: :timeline,
          params: %{filters: filters}
        }) do
      failed_correlation =
        Application.get_env(:threadline, :test_timeline_transition_failure)

      if is_binary(failed_correlation) and failed_correlation == Keyword.get(filters, :table) do
        raise "test-only Timeline query failure"
      end

      where(
        query,
        [_change, txn],
        fragment("?->>'organization_id' = ?", txn.meta, ^organization_id)
      )
    end
  end

  defmodule Threadline.OperatorSurface.TimelineLiveTest.TransitionEndpoint do
    use Threadline.OperatorSurfaceTest.Endpoint,
      router: Threadline.OperatorSurface.TimelineLiveTest.TransitionRouter
  end

  # Router/endpoint for the D-20 nil-scope matrix (233-04 Task 2) — the
  # authorize_fn returns :ok (admin, unscoped) but a scope_query_fn is still
  # configured at mount. The nil scope stays unscoped and the fn is never
  # called (it would reject everything if it were).
  defmodule Threadline.OperatorSurface.TimelineLiveTest.NilScopeWithFnRouter do
    use Threadline.OperatorSurfaceTest.Router

    scope "/" do
      pipe_through(:browser)

      Threadline.OperatorSurface.Router.threadline_operator_surface("/audit_nil_scope_with_fn",
        authorize_fn: &__MODULE__.auth/1,
        scope_query_fn: &__MODULE__.deny_all/3
      )
    end

    def auth(_socket), do: :ok

    # Would deny everything if ever called — proves the nil-scope path never
    # calls the fn.
    def deny_all(query, _scope, _context) do
      import Ecto.Query
      where(query, [_ac, _at], false)
    end
  end

  defmodule Threadline.OperatorSurface.TimelineLiveTest.NilScopeWithFnEndpoint do
    use Threadline.OperatorSurfaceTest.Endpoint,
      router: Threadline.OperatorSurface.TimelineLiveTest.NilScopeWithFnRouter
  end

  # Scoped endpoint/router for Case 10 — mounts the surface with an authorize_fn
  # that returns {:ok, %{tenant: "t1"}} so :threadline_scope is populated on the socket.
  defmodule Threadline.OperatorSurface.TimelineLiveTest.ScopedRouter do
    use Threadline.OperatorSurfaceTest.Router

    import Ecto.Query

    scope "/" do
      pipe_through(:browser)

      Threadline.OperatorSurface.Router.threadline_operator_surface("/audit_scoped",
        authorize_fn: &__MODULE__.auth/1,
        scope_query_fn: &__MODULE__.scope_operator_query/3
      )
    end

    def auth(_socket), do: {:ok, %{source: "support", user_id: "op1"}}

    def scope_operator_query(query, %{source: source}, %{surface: :timeline}) do
      where(query, [_ac, at], at.source == ^source)
    end

    def scope_operator_query(query, _scope, _context), do: query
  end

  defmodule Threadline.OperatorSurface.TimelineLiveTest.SupportScopedRouter do
    use Threadline.OperatorSurfaceTest.Router

    import Ecto.Query

    scope "/" do
      pipe_through(:browser)

      Threadline.OperatorSurface.Router.threadline_operator_surface("/audit_support",
        authorize_fn: &__MODULE__.auth/1,
        export_authorize_fn: &__MODULE__.export_auth/1,
        scope_query_fn: &__MODULE__.scope_operator_query/3
      )
    end

    def auth(_socket), do: {:ok, %{access: :support_read_only, organization_id: "org_123"}}

    def export_auth(_mirror) do
      case Application.get_env(:threadline, :test_support_export_auth, :deny) do
        :raise -> raise "authorization backend unavailable"
        :allow -> :ok
        :deny -> {:error, :unauthorized}
      end
    end

    def scope_operator_query(query, %{organization_id: org_id}, %{surface: :timeline}) do
      where(query, [_ac, at], fragment("?->>'organization_id' = ?", at.meta, ^org_id))
    end

    def scope_operator_query(query, _scope, _context), do: query
  end

  defmodule Threadline.OperatorSurface.TimelineLiveTest.ScopedEndpoint do
    use Threadline.OperatorSurfaceTest.Endpoint,
      router: Threadline.OperatorSurface.TimelineLiveTest.ScopedRouter
  end

  defmodule Threadline.OperatorSurface.TimelineLiveTest.SupportScopedEndpoint do
    use Threadline.OperatorSurfaceTest.Endpoint,
      router: Threadline.OperatorSurface.TimelineLiveTest.SupportScopedRouter
  end

  defmodule Threadline.OperatorSurface.TimelineLiveTest.ActorEndpoint do
    use Threadline.OperatorSurfaceTest.Endpoint,
      router: Threadline.OperatorSurface.TimelineLiveTest.ActorRouter
  end

  defmodule Threadline.OperatorSurface.TimelineLiveTest.FailingQueueAdapter do
    @behaviour Threadline.ExportQueue

    @impl true
    def init(_opts), do: :ok

    @impl true
    def enqueue(_job_id, _opts \\ []), do: {:error, :supervisor_not_started}
  end

  defmodule Threadline.OperatorSurface.TimelineLiveTest.SuccessfulQueueAdapter do
    @behaviour Threadline.ExportQueue

    @impl true
    def init(_opts), do: :ok

    @impl true
    def enqueue(_job_id, _opts \\ []), do: :ok
  end

  defmodule Threadline.OperatorSurface.TimelineLiveTest.CapturingQueueAdapter do
    @behaviour Threadline.ExportQueue

    @impl true
    def init(_opts), do: :ok

    @impl true
    def enqueue(job_id, opts \\ []) do
      if pid = Application.get_env(:threadline, :test_queue_notify_pid) do
        send(pid, {:threadline_export_enqueued, job_id, opts})
      end

      :ok
    end
  end

  defmodule Threadline.OperatorSurface.TimelineLiveTest.BulkSeed do
    # Bulk seed via Repo.insert_all/3 — much faster than 5_001+ single inserts.
    # Use a unique table name so the rows do NOT pollute other tests' windows.
    alias Threadline.Capture.{AuditChange, AuditTransaction}
    alias Threadline.Test.{Repo, Txid}

    def insert!(n, opts) when n > 0 and is_list(opts) do
      table = Keyword.fetch!(opts, :table)

      storage_opts =
        Threadline.StorageSchema.repo_opts(
          storage_schema: Keyword.get(opts, :storage_schema, "threadline")
        )

      txn =
        Repo.insert!(
          AuditTransaction.changeset(%{txid: Txid.next(), occurred_at: DateTime.utc_now()}),
          storage_opts
        )

      now = DateTime.utc_now() |> DateTime.truncate(:microsecond)

      changes =
        for i <- 1..n do
          %{
            id: Ecto.UUID.generate(),
            transaction_id: txn.id,
            table_schema: "public",
            table_name: table,
            table_pk: %{"id" => "#{i}"},
            op: "insert",
            data_after: %{"i" => i},
            captured_at: now
          }
        end

      # Insert in batches of 1_000 to stay under PG's bind-parameter limit.
      changes
      |> Enum.chunk_every(1_000)
      |> Enum.each(&Repo.insert_all(AuditChange, &1, storage_opts))
    end
  end

  defmodule Threadline.OperatorSurface.Live.TimelineLiveTest do
    alias Threadline.OperatorSurface.TimelineLiveTest.BulkSeed
    alias Threadline.Test.Txid
    use Threadline.DataCase, async: false

    use Threadline.OperatorSurfaceCase,
      endpoint: Threadline.OperatorSurface.TimelineLiveTest.Endpoint

    alias Threadline.Capture.TriggerSQL
    alias Threadline.OperatorSurface.Presentation
    alias Threadline.Semantics.ActorRef
    alias Threadline.Semantics.AuditAction

    setup_all do
      start_endpoint!(@endpoint)

      start_endpoint!(Threadline.OperatorSurface.TimelineLiveTest.SupportScopedEndpoint)
      :ok
    end

    setup do
      {:ok, conn: Phoenix.ConnTest.build_conn()}
    end

    # -------------------------------------------------------------------
    # Helpers
    # -------------------------------------------------------------------

    # Mount /audit, transparently following the default-window canonicalization
    # push_patch the LV emits when params == %{} (BROWSE-01 default-24h contract).
    defp mount_audit(conn, path \\ "/audit/timeline") do
      case live(conn, path) do
        {:ok, _lv, _html} = ok -> ok
        {:error, {:live_redirect, %{to: redirect_path}}} -> live(conn, redirect_path)
      end
    end

    defp seed_change!(opts) do
      repo = Threadline.Test.Repo
      storage_schema = Keyword.get(opts, :storage_schema, "threadline")
      storage_opts = repo_opts(storage_schema)
      occurred_at = Keyword.get(opts, :occurred_at, DateTime.utc_now())
      actor_ref = Keyword.get(opts, :actor_ref, %{"type" => "user", "id" => "u1"})
      correlation_id = Keyword.get(opts, :correlation_id)
      table_schema = Keyword.get(opts, :table_schema, "public")

      action =
        if correlation_id do
          repo.insert!(
            AuditAction.changeset(%{
              name: "timeline.test",
              actor_ref: actor_ref,
              status: "ok",
              correlation_id: correlation_id
            }),
            storage_opts
          )
        end

      txn =
        repo.insert!(
          AuditTransaction.changeset(%{
            txid: Txid.next(),
            occurred_at: occurred_at,
            actor_ref: actor_ref,
            source: Keyword.get(opts, :source, "support"),
            action_id: action && action.id
          }),
          storage_opts
        )

      repo.insert!(
        AuditChange.changeset(%{
          transaction_id: txn.id,
          table_schema: table_schema,
          table_name: Keyword.get(opts, :table, "posts"),
          table_pk: Keyword.get(opts, :table_pk, %{"id" => "1"}),
          op: Keyword.get(opts, :op, "insert"),
          data_after: %{"title" => "x"},
          changed_fields: nil,
          captured_at: occurred_at
        }),
        storage_opts
      )
    end

    # Seed N rows in a single helper for cursor-pagination tests (Case 9).
    defp seed_changes!(n, opts) when is_integer(n) and n > 0 do
      for _ <- 1..n, do: seed_change!(opts)
    end

    defp bulk_seed_changes!(n, opts), do: BulkSeed.insert!(n, opts)

    # The words the Timeline screen stories show, on the mounted page.
    @everything "from=2020-01-01T00:00&to=2099-01-01T00:00"

    test "a busy shift lists every change, job and system actors too", %{conn: conn} do
      table = "busy_shift_#{System.unique_integer([:positive])}"
      seed_changes!(48, table: table)

      for actor <- [
            %{"type" => "job", "id" => "staged-attachment-retention"},
            %{"type" => "system", "id" => "ticket-sla-clock"}
          ] do
        seed_change!(table: table, actor_ref: actor)
      end

      {:ok, _lv, html} = live(conn, "/audit/timeline?#{@everything}&table=#{table}")

      assert html =~ "Showing 50 of 50 matching changes"
      assert html =~ "staged-attachment-retention"
      assert html =~ "ticket-sla-clock"
    end

    test "a reply that closes a ticket lists both changes and who made them", %{conn: conn} do
      actor = %{"type" => "user", "id" => "closer@acme.example.com"}

      for {table, op} <- [{"ticket_replies", "insert"}, {"tickets", "update"}] do
        seed_change!(
          table: table,
          op: op,
          actor_ref: actor,
          correlation_id: "walk-acme-4521-close"
        )
      end

      {:ok, _lv, html} = live(conn, "/audit/timeline?correlation_id=walk-acme-4521-close")

      assert html =~ "Showing 2 of 2 matching changes"
      assert html =~ "closer@acme.example.com"
      assert html =~ "walk-acme-4521-close"
    end

    test "a long table name and service account are cut in the middle", %{conn: conn} do
      table = "customer_support_ticket_reply_translations"

      seed_change!(
        table: table,
        actor_ref: %{
          "type" => "service_account",
          "id" => "enterprise-support-translation-sync@integrations.acme.example.com"
        }
      )

      {:ok, _lv, html} = live(conn, "/audit/timeline?#{@everything}&table=#{table}")

      assert html =~ "customer_supp..._translations"
      assert html =~ "enterprise-supp...cme.example.com"
      assert html =~ "Showing 1 of 1 matching changes"
    end

    # -------------------------------------------------------------------
    # Case 1 — default_window
    # -------------------------------------------------------------------

    test "Case 1: First mount with no params defaults to last-24h window in URL", %{conn: conn} do
      assert {:error, {:live_redirect, %{to: redirect_path}}} = live(conn, "/audit/timeline")
      # URL was replace-patched to include from/to (24h default)
      assert redirect_path =~ ~r{^/audit/timeline\?from=.+&to=.+$}

      assert {:ok, _lv, html} = live(conn, redirect_path)
      # Form is present with all seven filter keys
      assert html =~ ~s|name="filter[from]"|
      assert html =~ ~s|name="filter[to]"|
      assert html =~ ~s|name="filter[table_schema]"|
      assert html =~ ~s|name="filter[table]"|
      assert html =~ ~s|name="filter[actor_kind]"|
      assert html =~ ~s|name="filter[actor_id]"|
      assert html =~ ~s|name="filter[correlation_id]"|
    end

    # -------------------------------------------------------------------
    # Case 2 — filter_parity (BROWSE-02)
    # -------------------------------------------------------------------

    test "Case 2: Submitting the form push_patches to a canonical URL with all five filter keys",
         %{conn: conn} do
      {:ok, lv, _html} = mount_audit(conn)

      html =
        lv
        |> form("#timeline-filters",
          filter: %{
            from: "2026-05-01T00:00",
            to: "2026-05-06T23:59",
            table: "posts",
            actor_kind: "user",
            actor_id: "42",
            correlation_id: "req_abc123"
          }
        )
        |> render_submit()

      patched_path = assert_patch(lv)

      assert patched_path =~
               ~r{/audit/timeline\?from=2026-05-01T00%3A00&to=2026-05-06T23%3A59&table=posts&actor_kind=user&actor_id=42&correlation_id=req_abc123}

      _ = html
    end

    # -------------------------------------------------------------------
    # Case 3 — url_round_trip (BROWSE-03)
    # -------------------------------------------------------------------

    test "Case 3: Pasting a URL into a fresh session reproduces the result set", %{conn: conn} do
      seed_change!(table: "posts", actor_ref: %{"type" => "user", "id" => "42"})

      from =
        DateTime.utc_now()
        |> DateTime.add(-1, :hour)
        |> DateTime.to_iso8601()
        |> String.slice(0..15)

      to =
        DateTime.utc_now()
        |> DateTime.add(1, :hour)
        |> DateTime.to_iso8601()
        |> String.slice(0..15)

      assert {:ok, _lv, html} = live(conn, "/audit/timeline?from=#{from}&to=#{to}&table=posts")
      assert html =~ "posts"
      # phx-update="stream" container always renders (Plan 01 BLOCKER 2 fix);
      # phx-viewport-bottom only present when @cursor != nil (i.e. when more pages exist).
      assert html =~ ~s|phx-update="stream"|
    end

    # -------------------------------------------------------------------
    # Case 4 — anonymous (BROWSE-02 + D-07)
    # -------------------------------------------------------------------

    test "Case 4: actor_kind=anonymous strips actor_id on submit", %{conn: conn} do
      {:ok, lv, _html} = mount_audit(conn)

      lv
      |> form("#timeline-filters",
        filter: %{
          from: "",
          to: "",
          table: "",
          actor_kind: "anonymous",
          actor_id: "42",
          correlation_id: ""
        }
      )
      |> render_submit()

      # assert_patch/1 returns the URL string directly in LV ~> 1.0 (not a tuple).
      patched_path = assert_patch(lv)
      refute patched_path =~ "actor_id="
      assert patched_path =~ "actor_kind=anonymous"
    end

    test "Actor fields are available in the primary form, including after an anonymous search", %{
      conn: conn
    } do
      assert {:ok, lv, _html} =
               live(conn, "/audit/timeline?actor_kind=anonymous&actor_id=ignored")

      assert has_element?(lv, "#timeline-filters #filter-actor-kind")
      assert has_element?(lv, "#timeline-filters #filter-actor-id:not([disabled])")

      assert has_element?(
               lv,
               "#timeline-filters .tl-timeline-more-filters #filter-correlation-id"
             )

      refute has_element?(lv, "#timeline-filters-drawer #filter-correlation-id")
    end

    # -------------------------------------------------------------------
    # Case 5 — correlation_id_too_long
    # -------------------------------------------------------------------

    test "An exact request ID finds old matches without adding a date filter", %{conn: conn} do
      matching =
        seed_change!(
          table: "old_ticket_reply",
          correlation_id: "request-only-search",
          occurred_at: ~U[2020-01-01 14:30:00Z]
        )

      other = seed_change!(table: "unrelated_ticket_reply", correlation_id: "other-request")

      assert {:ok, lv, _html} = live(conn, "/audit/timeline?correlation_id=request-only-search")
      assert has_element?(lv, "#change-#{matching.id}")
      refute has_element?(lv, "#change-#{other.id}")
      assert has_element?(lv, ".tl-filter-chip__value", "request-only-search")
      refute has_element?(lv, ".tl-filter-chip__label", "Time window")
      refute has_element?(lv, ".tl-filter-summary__default-window")
    end

    test "Case 5: request or job ID >256 bytes triggers form error", %{conn: conn} do
      long_id = String.duplicate("a", 257)
      assert {:ok, _lv, html} = live(conn, "/audit/timeline?correlation_id=#{long_id}")

      assert html =~
               "Timeline filters could not be applied. Fix the request or job ID filter, then apply filters again."

      assert html =~ "256 UTF-8 bytes"
    end

    # -------------------------------------------------------------------
    # Case 6 — datetime_normalization
    # -------------------------------------------------------------------

    test "Case 6: 16-char datetime-local pads to :00Z and parses as UTC", %{conn: conn} do
      assert {:ok, _lv, html} =
               live(conn, "/audit/timeline?from=2026-05-01T00:00&to=2026-05-06T23:59")

      # No error alert rendered (means the lib accepted the parsed DateTime)
      refute html =~ ~s|id="timeline-filter-error"|
    end

    # -------------------------------------------------------------------
    # Case 7 — unknown_table_hint
    # -------------------------------------------------------------------

    test "Case 7: Unknown table renders the known-tables hint", %{conn: conn} do
      permit_coverage!()

      assert {:ok, _lv, html} = live(conn, "/audit/timeline?table=does_not_exist_xyz")

      assert html =~
               "No audited table named “does_not_exist_xyz” in the public schema. Select an audited table or clear the table filter."

      refute html =~ "No rows found for this table."
    end

    # -------------------------------------------------------------------
    # Case 8 — phx_change_prohibition (D-04 / F-6)
    # -------------------------------------------------------------------

    test "Case 8: Filter form renders no phx-change attribute (D-04 explicit Apply only)", %{
      conn: conn
    } do
      assert {:ok, _lv, html} = mount_audit(conn)
      refute html =~ ~s|phx-change=|
    end

    # -------------------------------------------------------------------
    # Case 9 — viewport_bottom_present (BROWSE-01 + D-11)
    # -------------------------------------------------------------------

    test "Case 9: Stream container exposes phx-viewport-bottom and phx-update=stream when cursor exists",
         %{conn: conn} do
      # Seed page_size + 1 = 51 rows so timeline_page returns a non-nil next_cursor.
      # Smallest setup that triggers @cursor != nil so phx-viewport-bottom renders.
      seed_changes!(51, table: "posts")

      # Use a wide window that includes all seeded rows.
      from =
        DateTime.utc_now()
        |> DateTime.add(-1, :hour)
        |> DateTime.to_iso8601()
        |> String.slice(0..15)

      to =
        DateTime.utc_now()
        |> DateTime.add(1, :hour)
        |> DateTime.to_iso8601()
        |> String.slice(0..15)

      assert {:ok, _lv, html} = live(conn, "/audit/timeline?from=#{from}&to=#{to}")
      assert html =~ ~s|phx-update="stream"|

      # With a non-nil cursor, the conditional binding {@cursor && "next-page"} resolves to "next-page".
      assert html =~ "phx-viewport-bottom"
      assert html =~ "next-page"
    end

    # -------------------------------------------------------------------
    # Case 11 — url_paste_echoes_form_fields (WARNING 1 fix — BROWSE-03)
    # -------------------------------------------------------------------

    test "Case 11: Pasting a URL populates form fields verbatim (filters_raw hydrated from URL)",
         %{conn: conn} do
      assert {:ok, _lv, html} =
               live(
                 conn,
                 "/audit/timeline?from=2026-05-01T00:00&to=2026-05-06T23:59&table=posts&actor_kind=user&actor_id=42&correlation_id=req_abc"
               )

      # Each filter value appears as a form `value=` attribute, echoing the URL verbatim.
      assert html =~ ~s(value="2026-05-01T00:00")
      assert html =~ ~s(value="2026-05-06T23:59")
      assert html =~ ~s(value="posts")
      assert html =~ ~s(value="42")
      assert html =~ ~s(value="req_abc")
      # actor_kind=user means the <option value="user" selected> is rendered.
      assert html =~ ~s(selected)
    end

    test "actor kind without actor id renders an error and no unfiltered rows", %{conn: conn} do
      seed_changes!(1, table: "must-not-render")

      assert {:ok, lv, html} = live(conn, "/audit/timeline?actor_kind=user")

      assert has_element?(
               lv,
               ~s|[aria-label="Timeline results"] #timeline-filter-error[role=alert]|,
               "Enter an actor ID to apply this filter."
             )

      assert html =~ "Not applied"
      refute html =~ "Fix the time window filter"
      refute html =~ "must-not-render"
      refute html =~ "Export changes"
    end

    test "actor id without actor kind renders an error and no unfiltered rows", %{conn: conn} do
      seed_changes!(1, table: "must-not-render")

      assert {:ok, _lv, html} = live(conn, "/audit/timeline?actor_id=42")

      assert html =~ "Choose an actor kind to apply this filter."
      refute html =~ "must-not-render"
      refute html =~ "Export changes"
      refute html =~ ~r{href="/audit/exports/changes\.(csv|json|ndjson)\?}
    end

    # -------------------------------------------------------------------
    @tag :timeline_selection
    test "unsupported-only Timeline input is rejected before any audit read", %{conn: conn} do
      handler = "phase251-unknown-only-#{System.unique_integer([:positive])}"
      event = Repo.config()[:telemetry_prefix] ++ [:query]

      :ok =
        :telemetry.attach(
          handler,
          event,
          fn _event, _measurements, metadata, owner ->
            if Regex.match?(~r/FROM (?:"[^"]+"\.)?"audit_changes"/, metadata.query) do
              send(owner, :phase251_audit_read)
            end
          end,
          self()
        )

      on_exit(fn -> :telemetry.detach(handler) end)

      {:ok, lv, _html} = mount_audit(conn, "/audit/timeline?unsupported_only=private-value")

      assert has_element?(
               lv,
               "[role=alert]",
               "These Timeline filters are not supported. Update the filters before applying them."
             )

      refute has_element?(lv, "#changes-list [id^=change-]")
      refute has_element?(lv, "[role=status]", "No captured changes")
      assert has_element?(lv, ".tl-filter-summary", "Not applied")
      refute_receive :phase251_audit_read, 100

      # A real supported read is the positive control for the query observer.
      {:ok, _valid, _html} = mount_audit(conn, "/audit/timeline?from=")
      assert_receive :phase251_audit_read, 1000
    end

    @tag :timeline_selection
    test "non-scalar supported URL filters show correction without crashing", %{conn: conn} do
      {:ok, lv, html} = mount_audit(conn, "/audit/timeline?correlation_id[]=private-value")

      assert has_element?(
               lv,
               "[role=alert]",
               "These Timeline filters are not supported. Update the filters before applying them."
             )

      refute html =~ "private-value"
    end

    # Case 12 — unknown_param_dropped (BROWSE-02 — allowlist enforcement)
    # -------------------------------------------------------------------

    test "Case 12: Unknown URL filter key is silently dropped (allowlist enforced)", %{
      conn: conn
    } do
      # Mount with an unknown param + valid window. Should not crash.
      # URL has params (not bare /audit), so no auto-patch from default-window logic.
      assert {:ok, lv, _html} =
               live(conn, "/audit/timeline?from=2026-05-01T00:00&to=2026-05-06T23:59&foo=bar")

      # Submit the form (re-emits the canonical URL via push_patch).
      lv
      |> form("#timeline-filters",
        filter: %{
          from: "2026-05-01T00:00",
          to: "2026-05-06T23:59",
          table: "",
          actor_kind: "",
          actor_id: "",
          correlation_id: ""
        }
      )
      |> render_submit()

      # assert_patch/1 returns the URL string directly in LV ~> 1.0.
      patched_path = assert_patch(lv)
      refute patched_path =~ "foo="
    end

    # -------------------------------------------------------------------
    # Case 13 — apply_one_history_entry (BROWSE-03 — one Apply == one push_patch)
    # -------------------------------------------------------------------

    test "Case 13: One Apply submit produces exactly one push_patch (one history entry)", %{
      conn: conn
    } do
      {:ok, lv, _html} = mount_audit(conn)

      # Now submit the form once.
      lv
      |> form("#timeline-filters",
        filter: %{
          from: "",
          to: "",
          table: "posts",
          actor_kind: "",
          actor_id: "",
          correlation_id: ""
        }
      )
      |> render_submit()

      # Exactly one push_patch from the submit.
      patched_once = assert_patch(lv)
      assert patched_once =~ "table=posts"

      # Guard: no *second* patch follows. Use a window wide enough that a stray
      # late patch on a loaded CI runner is reliably caught (50ms was too short
      # to be a meaningful negative assertion).
      refute_receive {:phoenix, :patch, _}, 300
    end

    # -------------------------------------------------------------------
    # Case 14 — history_round_trip (BROWSE-03 — back-button equivalent)
    # -------------------------------------------------------------------
    # Browser back-button == GET to a previously-visited URL. In a connected LV,
    # that is `render_patch(lv, prior_url)` — same path the browser would take
    # when popping its history stack and re-issuing the prior URL.
    #
    # Test: A → B → re-patch to A → assert form fields + URL state restored.

    test "Case 14: Re-patching to a prior URL restores prior filter state (back-button equivalent)",
         %{conn: conn} do
      # Mount with filter A (table=posts).
      {:ok, lv, html_a} = live(conn, "/audit/timeline?table=posts")
      assert html_a =~ ~s(value="posts")

      # Apply filter B (table=users) via form submit — adds a history entry.
      lv
      |> form("#timeline-filters",
        filter: %{
          from: "",
          to: "",
          table: "users",
          actor_kind: "",
          actor_id: "",
          correlation_id: ""
        }
      )
      |> render_submit()

      patched_b = assert_patch(lv)
      assert patched_b =~ "table=users"

      # Simulate browser back to filter A by patching to A's URL.
      html_after_back = render_patch(lv, "/audit/timeline?table=posts")

      # Form repopulates with filter A; B's value is gone.
      assert html_after_back =~ ~s(value="posts")
      refute html_after_back =~ ~s(value="users")

      # Result set re-queried with filter A (no error rendered).
      refute html_after_back =~ ~s|id="timeline-filter-error"|
    end

    test "a changed applied query resets streamed rows and the older-page cursor", %{conn: conn} do
      posts_table = "query_reset_posts_#{System.unique_integer([:positive])}"
      users_table = "query_reset_users_#{System.unique_integer([:positive])}"
      seed_changes!(51, table: posts_table)
      seed_change!(table: users_table)

      {:ok, lv, first_page} =
        live(
          conn,
          "/audit/timeline?from=2020-01-01T00:00&to=2099-01-01T00:00&table=#{posts_table}"
        )

      assert first_page =~ "Showing 50 of 51 matching changes"
      assert has_element?(lv, "button[phx-click=next-page]:not([disabled])")
      assert length(Regex.scan(~r/data-testid="timeline-row"/, first_page)) == 50

      html_after_change =
        render_patch(
          lv,
          "/audit/timeline?from=2020-01-01T00:00&to=2099-01-01T00:00&table=#{users_table}"
        )

      assert html_after_change =~ "Showing 1 of 1 matching changes"
      refute has_element?(lv, "button[phx-click=next-page]")
      assert length(Regex.scan(~r/data-testid="timeline-row"/, html_after_change)) == 1
      refute html_after_change =~ posts_table
      assert html_after_change =~ users_table
    end

    # -------------------------------------------------------------------
    # Case 15 — three download anchors render (EXPO-03)
    # Plan-supplied numbering 12-15; renumbered to 15-18 because Cases 12,
    # 13, 14 are already taken by Phase 64's BROWSE tests in this file.
    # -------------------------------------------------------------------

    test "Case 15: Three download anchors render with canonical hrefs reflecting current filter state",
         %{conn: conn} do
      {:ok, _lv, html} =
        live(conn, "/audit/timeline?from=2026-05-01T00:00&to=2026-05-06T23:59&table=posts")

      # All three compact labels present (D-22, Plan 04 doc-contract pinned)
      assert html =~ "CSV"
      assert html =~ "JSON"
      assert html =~ "NDJSON"

      # All three hrefs include the canonical filter querystring; HEEx
      # escapes & to &amp; in attribute values, so match the prefix only.
      assert html =~ ~s|href="/audit/exports/changes.csv?|
      assert html =~ ~s|href="/audit/exports/changes.json?|
      assert html =~ ~s|href="/audit/exports/changes.ndjson?|

      # Filter params present in the canonicalized querystring
      assert html =~ "from=2026-05-01T00%3A00"
      assert html =~ "table=posts"

      # `download` attribute present on each anchor (PR #2611 — keeps LV
      # socket alive on click).
      download_anchors =
        Regex.scan(
          ~r{<a [^>]*href="/audit/exports/changes\.(csv|json|ndjson)\?[^"]*"[^>]*\bdownload\b[^>]*>}s,
          html
        )

      assert length(download_anchors) == 3

      Enum.each(download_anchors, fn [anchor, _format] ->
        refute anchor =~ ~s|aria-disabled="true"|
        refute anchor =~ ~s|tabindex="-1"|
        refute anchor =~ "data-tl-mutating"
      end)
    end

    test "invalid Timeline filters carry the rejected query but do not expose export downloads or queue",
         %{conn: conn} do
      assert {:ok, lv, html} = live(conn, "/audit/timeline?from=not-a-date&table=posts")

      assert html =~ "invalid datetime: not-a-date"
      assert html =~ ~s|href="/audit/exports?from=not-a-date&amp;table=posts"|
      assert has_element?(lv, ~s|button[aria-label="Copy search URL"][disabled]|)
      assert html =~ "Fix the Timeline filters before sharing this search."
      refute html =~ "Export changes"
      refute html =~ ~r{href="/audit/exports/changes\.(csv|json|ndjson)\?}

      render_click(lv, "request_background_export", %{})

      assert Repo.all(Threadline.Governance.ExportJob, repo_opts()) == []
    end

    test "actorless Timeline mounts hide and reject background export actions", %{conn: conn} do
      {:ok, lv, html} = live(conn, "/audit/timeline?table=posts")

      refute html =~ "Export changes"
      assert html =~ ~s|href="/audit/exports/changes.csv?|

      render_click(lv, "request_background_export", %{})

      assert Repo.all(Threadline.Governance.ExportJob, repo_opts()) == []
    end

    test "independent anonymous sessions cannot queue background exports" do
      anonymous_actor = %Threadline.Semantics.ActorRef{type: :anonymous, id: nil}
      serialized_actor = Jason.encode!(ActorRef.to_map(anonymous_actor))

      conn_a =
        build_conn()
        |> Plug.Test.init_test_session(threadline_actor_ref: serialized_actor)

      conn_b =
        build_conn()
        |> Plug.Test.init_test_session(threadline_actor_ref: serialized_actor)

      {:ok, view_a, html_a} = live(conn_a, "/audit/timeline?table=posts")
      {:ok, view_b, html_b} = live(conn_b, "/audit/timeline?table=posts")

      refute html_a =~ "Export changes"
      refute html_b =~ "Export changes"

      render_click(view_a, "request_background_export", %{})
      render_click(view_b, "request_background_export", %{})

      assert Repo.all(Threadline.Governance.ExportJob, repo_opts()) == []
    end

    test "independent anonymous sessions cannot create, list, apply, or delete saved views" do
      anonymous_actor = %Threadline.Semantics.ActorRef{type: :anonymous, id: nil}
      serialized_actor = Jason.encode!(ActorRef.to_map(anonymous_actor))

      legacy_view =
        Repo.insert!(
          %Threadline.Governance.SavedView{
            name: "private anonymous filters",
            actor_ref: anonymous_actor,
            filters: %{"table" => "private_rows"}
          },
          repo_opts()
        )

      conn_a =
        build_conn()
        |> Plug.Test.init_test_session(threadline_actor_ref: serialized_actor)

      conn_b =
        build_conn()
        |> Plug.Test.init_test_session(threadline_actor_ref: serialized_actor)

      {:ok, view_a, html_a} = live(conn_a, "/audit/timeline?table=posts")
      {:ok, view_b, html_b} = live(conn_b, "/audit/timeline?table=posts")

      refute html_a =~ "save-view-form"
      refute html_b =~ "save-view-form"
      refute html_a =~ "private anonymous filters"
      refute html_b =~ "private anonymous filters"

      render_submit(view_a, "save-view", %{"name" => "session a filters"})
      render_submit(view_b, "save-view", %{"name" => "session b filters"})
      render_click(view_a, "apply-view", %{"id" => legacy_view.id})
      render_click(view_b, "delete-view", %{"id" => legacy_view.id})

      assert Repo.get!(
               Threadline.Governance.SavedView,
               legacy_view.id,
               repo_opts()
             )

      assert Repo.all(Threadline.Governance.SavedView, repo_opts()) == [
               legacy_view
             ]
    end

    test "filtered Timeline carries allowed context to Exports", %{conn: conn} do
      {:ok, lv, html} =
        live(
          conn,
          "/audit/timeline?from=2026-05-01T00:00&to=2026-05-06T23:59&table=ticket_replies&correlation_id=req_ef3"
        )

      query =
        "from=2026-05-01T00%3A00&to=2026-05-06T23%3A59&table=ticket_replies&correlation_id=req_ef3"

      assert has_element?(
               lv,
               ~s|a[href="/audit/exports?#{query}"]|,
               "Carry to Exports"
             )

      assert has_element?(lv, ~s|a[href="/audit/exports/changes.csv?#{query}"]|, "CSV")

      assert has_element?(
               lv,
               ~s|a[href="/audit/exports/changes.json?#{query}"]|,
               "JSON"
             )

      assert has_element?(
               lv,
               ~s|a[href="/audit/exports/changes.ndjson?#{query}"]|,
               "NDJSON"
             )

      refute has_element?(lv, "[data-earned-flow]")
      refute has_element?(lv, "[data-persona]")
      refute has_element?(lv, "[data-jtbd]")
      refute html =~ "subject_ref_json"
    end

    # -------------------------------------------------------------------
    # Case 16 — command status renders (EXPO-04 / D-17)
    # -------------------------------------------------------------------

    test "Case 16: Timeline shows the count next to results",
         %{conn: conn} do
      table = "posts_count_status_#{System.unique_integer([:positive])}"
      for _ <- 1..7, do: seed_change!(table: table)

      {:ok, view, html} =
        live(conn, "/audit/timeline?from=2020-01-01T00:00&to=2099-01-01T00:00&table=#{table}")

      assert html =~ "tl-timeline-command"
      refute has_element?(view, ".tl-timeline-command__facts")
      assert has_element?(view, ".tl-pager__range", "Showing 7 of 7 matching changes")
      assert html =~ "2020-01-01 00:00 UTC to 2099-01-01 00:00 UTC"
      refute html =~ "tl-timeline-command__status"
      refute html =~ "current filter window"
      refute html =~ "Current window"
      refute html =~ "24h window"
    end

    test "Timeline date controls show the applied bounds and unused advanced filters stay collapsed",
         %{conn: conn} do
      {:ok, view, html} =
        live(conn, "/audit/timeline?from=2026-06-06T20:07&to=2026-06-07T20:07")

      assert html =~ ~s|class="tl-toolbar tl-timeline-command"|
      assert html =~ ~s|aria-controls="timeline-filters-drawer"|
      assert html =~ ~s|id="timeline-filters-drawer"|
      assert html =~ ~s|phx-window-keydown=|
      assert html =~ ~s|phx-key="escape"|
      assert html =~ "Time window"
      assert html =~ "24h"
      assert html =~ "2026-06-06 20:07 UTC to 2026-06-07 20:07 UTC"
      assert html =~ "Reset to last 24h"
      assert has_element?(view, ~s|#filter-from[max="2026-06-07T20:07"]|)
      assert has_element?(view, ~s|#filter-to[min="2026-06-06T20:07"]|)
      assert has_element?(view, ".tl-timeline-more-filters:not([open])")
      refute html =~ ~s|class="tl-filter-disclosure"|
    end

    test "an inverted time window in a bookmarked URL asks the operator to correct it", %{
      conn: conn
    } do
      {:ok, view, _html} = live(conn, "/audit/timeline?from=2026-06-07T20:07&to=2026-06-06T20:07")

      assert has_element?(view, "[role=alert]", "Choose an end time on or after the start time.")
      refute has_element?(view, ".tl-pager__range")
    end

    test "Timeline reveals applied advanced filters inline and closes after clearing them",
         %{conn: conn} do
      {:ok, lv, html} =
        live(
          conn,
          "/audit/timeline?from=2026-06-06T20:07&to=2026-06-07T20:07&table_schema=public&actor_kind=user&actor_id=42"
        )

      assert html =~ ~s|aria-controls="timeline-filters-drawer"|

      assert has_element?(
               lv,
               ~s|#timeline-filters .tl-timeline-more-filters[open] #filter-table-schema[value="public"]|
             )

      assert html =~ ~s|aria-label="Remove schema filter"|
      assert html =~ ~s|aria-label="Remove actor filter"|
      assert html =~ "Schema"
      assert html =~ "user"
      assert html =~ "42"

      render_patch(lv, "/audit/timeline?correlation_id=request-4521")

      assert has_element?(
               lv,
               ~s|.tl-timeline-more-filters[open] #filter-correlation-id[value="request-4521"]|
             )

      render_patch(lv, "/audit/timeline?actor_kind=user&actor_id=42")
      assert has_element?(lv, ".tl-timeline-more-filters:not([open])")
    end

    test "Timeline preserves non-public host schema in filters and export links", %{conn: conn} do
      seed_change!(
        table_schema: "support",
        table: "tickets",
        actor_ref: %{"type" => "user", "id" => "support-agent"}
      )

      seed_change!(
        table_schema: "public",
        table: "tickets",
        actor_ref: %{"type" => "user", "id" => "public-agent"}
      )

      assert {:ok, lv, html} =
               live(
                 conn,
                 "/audit/timeline?from=2020-01-01T00:00&to=2099-01-01T00:00&table_schema=support&table=tickets"
               )

      assert html =~ "tickets"
      assert html =~ "user/support-agent"
      refute html =~ "user/public-agent"
      assert html =~ ~s|aria-label="Remove schema filter"|
      assert html =~ "Schema"
      assert html =~ "support"
      assert has_element?(lv, ".tl-timeline-row dt", "User")
      assert html =~ ~s|href="/audit/exports?|
      assert html =~ ~s|href="/audit/exports/changes.csv?|
      assert html =~ "table_schema=support&amp;table=tickets"
    end

    # -------------------------------------------------------------------
    # Case 17 — informational truncation banner at counts in (5_000, 10_001)
    # (EXPO-04 / D-18 band 1)
    # -------------------------------------------------------------------

    @tag :slow
    test "Case 17: Informational truncation banner renders when count > 5,000 and < 10,001",
         %{conn: conn} do
      table = "bulk_band_info_#{System.unique_integer([:positive])}"
      bulk_seed_changes!(5_001, table: table)

      {:ok, _lv, html} =
        live(conn, "/audit/timeline?from=2020-01-01T00:00&to=2099-01-01T00:00&table=#{table}")

      assert html =~ "Large export — will stream in chunks."
      refute html =~ "downloads stop at 10,000 rows"
      assert html =~ "tl-alert--info"
    end

    # -------------------------------------------------------------------
    # Case 18 — warning truncation banner at counts >= 10_001
    # (EXPO-04 / D-18 band 2; "10,000+" approximation in count line)
    # -------------------------------------------------------------------

    @tag :slow
    test "Case 18: Warning truncation banner renders at counts >= 10,001 with '10,000+' approximation",
         %{conn: conn} do
      table = "bulk_band_warn_#{System.unique_integer([:positive])}"
      # Seed exactly the cap value so count_matching's :cap clamps at 10_001.
      bulk_seed_changes!(10_001, table: table)

      {:ok, _lv, html} =
        live(conn, "/audit/timeline?from=2020-01-01T00:00&to=2099-01-01T00:00&table=#{table}")

      assert html =~
               "CSV, JSON and NDJSON downloads stop at 10,000 rows. Narrow the filters to include everything."

      refute html =~ "mix threadline.export --max-rows"
      # Status line shows the cap approximation (not the literal integer).
      assert html =~ "10,000+"
      assert html =~ "tl-alert--warning"
      # Bands are mutually exclusive — band 1 must NOT render at the cap.
      refute html =~ "Large export — will stream in chunks."
    end

    @tag :slow
    test "exactly 10,000 matches all fit in a download, so there is no warning", %{conn: conn} do
      table = "bulk_band_exact_#{System.unique_integer([:positive])}"
      bulk_seed_changes!(10_000, table: table)

      {:ok, _lv, html} =
        live(conn, "/audit/timeline?from=2020-01-01T00:00&to=2099-01-01T00:00&table=#{table}")

      assert html =~ "Large export — will stream in chunks."
      refute html =~ "downloads stop at 10,000 rows"
    end

    test "filtered empty Timeline uses the approved recovery copy", %{conn: conn} do
      table = "empty_timeline_#{System.unique_integer([:positive])}"

      assert {:ok, lv, html} =
               live(
                 conn,
                 "/audit/timeline?from=2020-01-01T00:00&to=2020-01-02T00:00&table=#{table}"
               )

      assert html =~ "No changes match these filters"
      assert html =~ "Try a wider date range or adjust the filters, then apply again."
      assert has_element?(lv, ~s|a[href="/audit/timeline"]|, "Clear filters")
    end

    test "submitting empty filters queries without a date window or invented actor context", %{
      conn: conn
    } do
      table = "unfiltered_timeline_#{System.unique_integer([:positive])}"
      occurred_at = ~U[2020-05-01 12:00:00Z]
      change = seed_change!(table: table, actor_ref: nil, occurred_at: occurred_at)

      {:ok, lv, _html} =
        live(
          conn,
          "/audit/timeline?from=2020-01-01T00:00&to=2020-12-31T23:59&table=#{table}"
        )

      assert has_element?(lv, "#change-#{change.id}")

      lv
      |> form("#timeline-filters",
        filter: %{
          from: "",
          to: "",
          table_schema: "",
          table: "",
          actor_kind: "",
          actor_id: "",
          correlation_id: ""
        }
      )
      |> render_submit()

      path = assert_patch(lv)
      assert URI.parse(path).path == "/audit/timeline"

      html = render(lv)

      assert has_element?(lv, "#change-#{change.id}")
      assert html =~ "Showing 1 of 1 matching changes"
      assert html =~ "value=\"\""
      assert has_element?(lv, "#change-#{change.id} .tl-timeline-row__actor dd", "Unknown")
      refute has_element?(lv, "#change-#{change.id} a[title='View actor activity']")
      refute has_element?(lv, "#change-#{change.id}", "Correlation")

      {:ok, reopened_lv, reopened_html} = live(conn, path)

      assert has_element?(reopened_lv, "#change-#{change.id}")
      assert URI.parse(path).query == "from="
      refute has_element?(reopened_lv, ".tl-filter-chip__label", "Time window")
      assert reopened_html =~ "All dates"
      assert reopened_html =~ "Showing 1 of 1 matching changes"
      assert reopened_html =~ "value=\"\""

      assert has_element?(
               reopened_lv,
               "#change-#{change.id} .tl-timeline-row__actor dd",
               "Unknown"
             )

      refute has_element?(reopened_lv, "#change-#{change.id} a[title='View actor activity']")
      refute has_element?(reopened_lv, "#change-#{change.id}", "Correlation")
    end

    test "TIME-02: first-run empty and filtered no-data states keep distinct meanings",
         %{conn: conn} do
      clear_audit_rows!()

      assert {:ok, _lv, first_run_html} =
               live(
                 conn,
                 "/audit/timeline?from=2020-01-01T00:00&to=2020-01-02T00:00"
               )

      assert first_run_html =~ ~s|tl-empty--never|
      assert first_run_html =~ "No captured changes in this window"
      assert first_run_html =~ "Reset to last 24h"
      refute first_run_html =~ "No captured changes match this window"

      table = "filtered_no_data_#{System.unique_integer([:positive])}"

      assert {:ok, _lv, filtered_html} =
               live(
                 conn,
                 "/audit/timeline?from=2020-01-01T00:00&to=2020-01-02T00:00&table=#{table}"
               )

      assert filtered_html =~ ~s|tl-empty--no_data|
      assert filtered_html =~ "No changes match these filters"
      assert filtered_html =~ "Try a wider date range or adjust the filters, then apply again."

      refute filtered_html =~ "No captured changes in this window"
    end

    test "F-402: future-window empty state explains data exists outside the selected window",
         %{conn: conn} do
      table = "future_window_#{System.unique_integer([:positive])}"
      seed_change!(table: table, occurred_at: DateTime.utc_now() |> DateTime.add(-60, :second))

      assert {:ok, _lv, html} =
               live(
                 conn,
                 "/audit/timeline?from=2099-01-01T00:00&to=2099-01-02T00:00&table=#{table}"
               )

      assert html =~ "No captured changes in this time window"

      assert html =~
               "This window has no matching changes, but Threadline has audit data outside it. Move the window back toward recent activity or clear filters."
    end

    test "F-401: filtered empty state uses the canonical heading and body", %{conn: conn} do
      table = "scoped_empty_#{System.unique_integer([:positive])}"

      assert {:ok, _lv, html} =
               live(
                 conn,
                 "/audit/timeline?from=2020-01-01T00:00&to=2020-01-02T00:00&table=#{table}"
               )

      assert html =~ "No changes match these filters"
      assert html =~ "Try a wider date range or adjust the filters, then apply again."
    end

    test "F-403: dense Timeline renders filter summary and rows without a visible journey legend",
         %{conn: conn} do
      table = "dense_order_#{System.unique_integer([:positive])}"
      seed_change!(table: table)

      assert {:ok, _lv, html} =
               live(
                 conn,
                 "/audit/timeline?from=2020-01-01T00:00&to=2099-01-01T00:00&table=#{table}"
               )

      assert html =~ ~s|class="tl-filter-summary"|
      assert html =~ ~s|data-testid="timeline-row"|
      refute html =~ ~s|class="tl-journey--legend"|

      refute html =~
               "Filter the timeline, open transactions or row history, then export the current view when you need a handoff."

      {form_index, _} = :binary.match(html, ~s|id="timeline-filters"|)
      {summary_index, _} = :binary.match(html, ~s|class="tl-filter-summary"|)
      {row_index, _} = :binary.match(html, ~s|data-testid="timeline-row"|)
      {utilities_index, _} = :binary.match(html, ~s|class="tl-timeline-command__utilities"|)

      assert form_index < summary_index
      assert summary_index < row_index
      assert row_index < utilities_index

      refute html =~ "FIND"
      refute html =~ "EXPLAIN"
      refute html =~ "PACKAGE"
    end

    test "F-405: Timeline truncates the table label and leaves request evidence to Transaction",
         %{conn: conn} do
      table = "threadline_extremely_long_schema_table_name_for_mobile_pressure_checks"
      correlation_id = "corr_" <> String.duplicate("abcdef1234567890", 8)
      seed_change!(table: table, correlation_id: correlation_id)

      assert {:ok, _lv, html} =
               live(
                 conn,
                 "/audit/timeline?from=2020-01-01T00:00&to=2099-01-01T00:00&table=#{table}"
               )

      table_ref = Presentation.secondary_ref(table, 30)

      assert html =~ ~s|title="#{table}"|
      assert html =~ table_ref.visible
      refute html =~ correlation_id
      refute html =~ ~s|aria-label="Copy request or job ID"|
    end

    test "TIME-02: Timeline copies table and actor values and Transaction copies exact evidence",
         %{conn: conn} do
      clear_audit_rows!()

      table = "threadline_extremely_long_table_name_for_full_value_copy_contracts"
      actor_id = "service-" <> String.duplicate("actor-copy-", 8) <> "tail"
      actor_ref = "service_account/#{actor_id}"
      correlation_id = "corr_" <> String.duplicate("1234567890abcdef", 8)
      row_id = "row-" <> String.duplicate("identity-", 8) <> "tail"

      change =
        seed_change!(
          table: table,
          table_pk: %{"id" => row_id},
          actor_ref: %{"type" => "service_account", "id" => actor_id},
          correlation_id: correlation_id
        )

      assert {:ok, _lv, html} =
               live(
                 conn,
                 "/audit/timeline?from=2020-01-01T00:00&to=2099-01-01T00:00&table=#{table}"
               )

      assert html =~ ~s|title="#{table}"|
      assert html =~ ~s|data-tl-copy="#{table}"|
      assert html =~ ~s|title="#{actor_ref}"|
      assert html =~ ~s|data-tl-copy="#{actor_ref}"|
      assert html =~ ~s|aria-label="Copy actor ref"|
      refute html =~ correlation_id
      refute html =~ row_id
      refute html =~ "Show IDs and links"

      assert {:ok, _, detail} = live(conn, "/audit/transactions/#{change.transaction_id}")
      assert detail =~ ~s|data-tl-copy="#{actor_ref}"|
      assert detail =~ ~s|data-tl-copy="#{correlation_id}"|
      # A change with a Row history link does not repeat its record ID; the link owns it.
      assert detail =~ "Row history"
      refute detail =~ ~s|aria-label="Copy record ID"|
    end

    test "TIME-01: default no-schema Timeline mount keeps routeable rows on transaction only",
         %{conn: conn} do
      clear_audit_rows!()

      table = "routeable_rows_#{System.unique_integer([:positive])}"
      row_id = "row/with space"
      correlation_id = "corr_" <> Ecto.UUID.generate()

      change =
        seed_change!(table: table, table_pk: %{"id" => row_id}, correlation_id: correlation_id)

      assert {:ok, _lv, html} =
               live(
                 conn,
                 "/audit/timeline?from=2020-01-01T00:00&to=2099-01-01T00:00&table=#{table}"
               )

      assert html =~ ~s|data-testid="timeline-row"|
      assert html =~ "INSERT"
      assert html =~ table
      assert html =~ "Actor"
      assert html =~ "user/u1"
      refute html =~ ~s|data-tl-copy="#{correlation_id}"|
      assert html =~ ~s|data-testid="transaction-link"|
      assert html =~ "/audit/transactions/#{change.transaction_id}"
      refute html =~ ~s|data-testid="timeline-row-history-link"|
    end

    test "TIME-01: unsafe Timeline row identities keep only the transaction pivot", %{conn: conn} do
      unsafe_cases = [
        {"missing primary key", "missing_pk", %{"id" => nil}},
        {"empty primary key map", "empty_pk", %{}},
        {"composite primary key map", "composite_pk", %{"id" => "1", "tenant_id" => "t1"}},
        {"nested primary key value", "nested_pk", %{"id" => %{"nested" => "1"}}},
        {"list primary key value", "list_pk", %{"id" => ["1"]}},
        {"blank primary key value", "blank_pk", %{"id" => "   "}}
      ]

      for {label, suffix, table_pk} <- unsafe_cases do
        clear_audit_rows!()

        table = "unsafe_rows_#{suffix}_#{System.unique_integer([:positive])}"

        seed_change!(table: table, table_pk: table_pk)

        path = "/audit/timeline?from=2020-01-01T00:00&to=2099-01-01T00:00&table=#{table}"

        assert {:ok, _lv, html} = live(conn, path), "expected render for #{label}"

        assert html =~ ~s|data-testid="transaction-link"|,
               "transaction pivot missing for #{label}"

        refute html =~ ~s|data-testid="timeline-row-history-link"|,
               "unsafe #{label} must not render a direct row-history link"
      end
    end

    test "standard mount without actor_fn does not expose actor-owned saved views", %{conn: conn} do
      {:ok, _lv, html} = mount_audit(conn, "/audit/timeline?table=posts")

      refute html =~ "save-view-form"
      refute html =~ "Saved Views:"
    end

    test "source contract: visible Timeline preloads pass selected storage opts" do
      source = File.read!("lib/threadline/operator_surface/live/timeline_live.ex")

      assert source =~ "preload_visible_context(socket.assigns.repo, scope_aware_opts(socket))"
      assert source =~ "defp preload_visible_context(%{entries: entries} = page, repo, opts)"

      assert source =~ "repo.preload([:transaction], StorageSchema.repo_opts(opts))"
      assert source =~ "Threadline.Query.hydrate_actions(repo, opts)"
    end

    test "configured storage Timeline rows preload actor context and ignore default sentinels", %{
      conn: conn
    } do
      ensure_storage_schema!("audit")
      now = DateTime.utc_now() |> DateTime.truncate(:second)

      with_storage_schema("audit", fn ->
        seed_change!(
          storage_schema: "audit",
          table: "audit_timeline_rows",
          actor_ref: %{"type" => "user", "id" => "audit-operator"},
          occurred_at: now
        )

        seed_change!(
          storage_schema: "threadline",
          table: "threadline_timeline_rows",
          actor_ref: %{"type" => "user", "id" => "threadline-operator"},
          occurred_at: now
        )

        {:ok, _lv, html} =
          live(
            conn,
            "/audit/timeline?from=2020-01-01T00:00&to=2099-01-01T00:00&table=audit_timeline_rows"
          )

        assert html =~ "audit_timeline_rows"
        assert html =~ "user/audit-operator"
        refute html =~ "threadline_timeline_rows"
        refute html =~ "threadline-operator"
      end)
    end

    defp clear_audit_rows! do
      Repo.delete_all(Threadline.Capture.AuditChange, repo_opts())
      Repo.delete_all(Threadline.Capture.AuditTransaction, repo_opts())

      if Code.ensure_loaded?(Threadline.Semantics.AuditAction) do
        Repo.delete_all(Threadline.Semantics.AuditAction, repo_opts())
      end
    end

    # -------------------------------------------------------------------
    # surface header (Phase 66)
    # -------------------------------------------------------------------

    describe "surface header (Phase 66)" do
      test "does not render the surface badge linking to /audit/coverage when coverage is disabled",
           %{
             conn: conn
           } do
        {:ok, _view, html} = mount_audit(conn)

        assert html =~ ~s|class="tl-topbar"|
        refute html =~ ~s|href="/audit/coverage"|
      end

      test "without coverage permission the datalist names no table", %{conn: conn} do
        {:ok, view, _html} = mount_audit(conn)

        assert has_element?(view, "datalist#audited-tables")
        refute has_element?(view, "datalist#audited-tables option")
      end
    end

    # -------------------------------------------------------------------
    # table suggestions and coverage permission (COV-08)
    # -------------------------------------------------------------------

    describe "table suggestions come from the permitted coverage check" do
      @not_audited "No audited table named"

      test "lists the public tables whose trigger still records", %{conn: conn} do
        permit_coverage!()
        duplicate_trigger_table!("timeline_suggest_fix")
        audited_table!("timeline_suggest_off")
        Repo.query!("ALTER TABLE public.timeline_suggest_off DISABLE TRIGGER USER")

        {:ok, view, _html} = mount_audit(conn)

        assert suggestion?(view, "threadline_ci_coverage_canary")
        # Needs a fix, but still records.
        assert suggestion?(view, "timeline_suggest_fix")
        # A disabled trigger, Not covered and Expected gap record nothing.
        refute suggestion?(view, "timeline_suggest_off")
        refute suggestion?(view, "threadline_verify_cov_uncovered")
        refute suggestion?(view, "schema_migrations")
      end

      test "a table that needs a fix but records is not called unaudited", %{conn: conn} do
        permit_coverage!()
        duplicate_trigger_table!("timeline_suggest_fix")

        {:ok, view, _html} = live(conn, "/audit/timeline?table=timeline_suggest_fix")

        refute render(view) =~ @not_audited
      end

      test "a table whose trigger is disabled is called unaudited", %{conn: conn} do
        permit_coverage!()
        audited_table!("timeline_suggest_off")
        Repo.query!("ALTER TABLE public.timeline_suggest_off DISABLE TRIGGER USER")

        {:ok, view, _html} = live(conn, "/audit/timeline?table=timeline_suggest_off")

        assert render(view) =~ @not_audited
      end

      test "names an unknown table when the schema filter is blank or public", %{conn: conn} do
        permit_coverage!()

        for query <- ["table=does_not_exist_xyz", "table_schema=public&table=does_not_exist_xyz"] do
          {:ok, view, _html} = live(conn, "/audit/timeline?#{query}")
          html = render(view)

          assert html =~ "#{@not_audited} “does_not_exist_xyz” in the public schema.", query
          assert html =~ "Audited tables: ", query
        end
      end

      # A blank Table schema queries every schema, but only `public` was checked.
      test "claims only that public has no such audited table", %{conn: conn} do
        permit_coverage!()
        Repo.query!("DROP SCHEMA IF EXISTS timeline_elsewhere CASCADE")
        on_exit(fn -> Repo.query!("DROP SCHEMA IF EXISTS timeline_elsewhere CASCADE") end)
        Repo.query!("CREATE SCHEMA timeline_elsewhere")
        Repo.query!("CREATE TABLE timeline_elsewhere.elsewhere_logs (id bigserial PRIMARY KEY)")
        Repo.query!(TriggerSQL.create_trigger("timeline_elsewhere.elsewhere_logs"))

        {:ok, view, _html} = live(conn, "/audit/timeline?table=elsewhere_logs")
        html = render(view)

        assert html =~ "#{@not_audited} “elsewhere_logs” in the public schema."
        refute html =~ "is not audited"
      end

      test "makes no claim about a table in another schema", %{conn: conn} do
        permit_coverage!()

        {:ok, view, _html} =
          live(conn, "/audit/timeline?table_schema=support&table=does_not_exist_xyz")

        refute render(view) =~ @not_audited
        assert suggestion?(view, "threadline_ci_coverage_canary")
      end

      test "denied: no suggestion, no claim, and free text still returns rows", %{conn: conn} do
        change = seed_change!(table: "timeline_free_text")

        {:ok, view, _html} = live(conn, "/audit/timeline?table=timeline_free_text")

        assert has_element?(view, "#change-#{change.id}")
        refute has_element?(view, "datalist#audited-tables option")

        {:ok, empty, _html} = live(conn, "/audit/timeline?table=does_not_exist_xyz")

        refute render(empty) =~ @not_audited
      end

      test "a failed check gives no suggestion and no claim", %{conn: conn} do
        permit_coverage!()
        change = seed_change!(table: "timeline_free_text")
        break_coverage_check!()

        {:ok, view, _html} = live(conn, "/audit/timeline?table=timeline_free_text")

        assert has_element?(view, "#change-#{change.id}")
        refute has_element?(view, "datalist#audited-tables option")

        {:ok, empty, _html} = live(conn, "/audit/timeline?table=does_not_exist_xyz")

        refute render(empty) =~ @not_audited
      end

      test "a poll that fails after load removes the suggestions and the claim", %{conn: conn} do
        permit_coverage!()

        {:ok, view, _html} = live(conn, "/audit/timeline?table=does_not_exist_xyz")

        assert render(view) =~ @not_audited
        assert suggestion?(view, "threadline_ci_coverage_canary")

        break_coverage_check!()
        poll!(view)

        refute render(view) =~ @not_audited
        refute has_element?(view, "datalist#audited-tables option")
      end

      test "a later poll that finds the table audited removes the claim", %{conn: conn} do
        permit_coverage!()

        {:ok, view, _html} = live(conn, "/audit/timeline?table=timeline_suggest_late")

        assert render(view) =~ @not_audited

        audited_table!("timeline_suggest_late")
        poll!(view)

        assert suggestion?(view, "timeline_suggest_late")
        refute render(view) =~ @not_audited
      end

      test "a poll never puts the claim above rows that are shown", %{conn: conn} do
        permit_coverage!()
        change = seed_change!(table: "timeline_dropped_table")

        {:ok, view, _html} = live(conn, "/audit/timeline?table=timeline_dropped_table")

        assert has_element?(view, "#change-#{change.id}")
        refute render(view) =~ @not_audited

        audited_table!("timeline_suggest_late")
        poll!(view)

        assert has_element?(view, "#change-#{change.id}")
        refute render(view) =~ @not_audited
      end
    end

    defp permit_coverage! do
      Application.put_env(:threadline, :test_timeline_coverage_auth, :ok)
      on_exit(fn -> Application.delete_env(:threadline, :test_timeline_coverage_auth) end)
    end

    defp break_coverage_check! do
      original = Application.fetch_env(:threadline, :health)
      Application.put_env(:threadline, :health, expected_uncovered_tables: :not_a_list)

      on_exit(fn ->
        case original do
          {:ok, value} -> Application.put_env(:threadline, :health, value)
          :error -> Application.delete_env(:threadline, :health)
        end
      end)
    end

    defp audited_table!(table) do
      drop = "DROP TABLE IF EXISTS public.#{table} CASCADE"
      Repo.query!(drop)
      on_exit(fn -> Repo.query!(drop) end)

      Repo.query!("CREATE TABLE public.#{table} (id bigserial PRIMARY KEY)")
      Repo.query!(TriggerSQL.create_trigger(table))
    end

    # Two triggers record every write twice: Needs a fix, still recording.
    defp duplicate_trigger_table!(table) do
      audited_table!(table)

      Repo.query!(
        "CREATE TRIGGER audit_copy AFTER INSERT OR UPDATE OR DELETE ON public.#{table} " <>
          ~s|FOR EACH ROW EXECUTE FUNCTION "threadline"."threadline_capture_changes"()|
      )
    end

    defp poll!(view) do
      send(view.pid, :threadline_refresh_coverage)
      render(view)
    end

    defp suggestion?(view, table),
      do: has_element?(view, ~s(datalist#audited-tables option[value="#{table}"]))
  end

  defmodule Threadline.OperatorSurface.Live.TimelineLiveSchemaBackedTest do
    alias Threadline.Test.Txid
    use Threadline.DataCase, async: false

    use Threadline.OperatorSurfaceCase,
      endpoint: Threadline.OperatorSurface.TimelineLiveTest.SchemaEndpoint

    alias Threadline.Semantics.AuditAction

    setup_all do
      start_endpoint!(@endpoint)
      :ok
    end

    setup do
      clear_audit_rows!()
      {:ok, conn: Phoenix.ConnTest.build_conn()}
    end

    test "schema-backed Timeline offers transaction navigation and explicit record lookup",
         %{conn: conn} do
      row_id = "row/with space"
      correlation_id = "corr_" <> Ecto.UUID.generate()

      change =
        seed_change!(
          table: "routeable_rows",
          table_pk: %{"id" => row_id},
          correlation_id: correlation_id
        )

      assert {:ok, lv, html} =
               live(
                 conn,
                 "/audit_schema/timeline?from=2020-01-01T00:00&to=2099-01-01T00:00&table=routeable_rows"
               )

      assert html =~ ~s|data-testid="timeline-row"|
      assert html =~ ~s|data-testid="transaction-link"|
      assert html =~ "/audit_schema/transactions/#{change.transaction_id}"
      refute html =~ ~s|data-testid="timeline-row-history-link"|

      assert_lookup_navigation(
        lv,
        "routeable_rows",
        row_id,
        "/audit_schema/rows/routeable_rows/row%2Fwith%20space?origin=timeline&from=2020-01-01T00%3A00&to=2099-01-01T00%3A00&table=routeable_rows"
      )
    end

    test "record lookup uses the schema-qualified key for a non-public duplicate table",
         %{conn: conn} do
      row_id = "ticket/with space"

      seed_change!(
        table_schema: "support",
        table: "tickets",
        table_pk: %{"id" => row_id}
      )

      assert {:ok, lv, html} =
               live(
                 conn,
                 "/audit_schema/timeline?from=2020-01-01T00:00&to=2099-01-01T00:00&table_schema=support&table=tickets"
               )

      refute html =~ ~s|data-testid="timeline-row-history-link"|

      assert_lookup_navigation(
        lv,
        "support.tickets",
        row_id,
        "/audit_schema/rows/support.tickets/ticket%2Fwith%20space?origin=timeline&from=2020-01-01T00%3A00&to=2099-01-01T00%3A00&table_schema=support&table=tickets"
      )
    end

    test "explicit empty from marker follows transaction and record lookup", %{conn: conn} do
      change =
        seed_change!(
          table_schema: "support",
          table: "tickets",
          table_pk: %{"id" => "ticket-blank-marker"}
        )

      assert {:ok, lv, html} = live(conn, "/audit_schema/timeline?from=")

      assert html =~
               ~s|href="/audit_schema/transactions/#{change.transaction_id}?origin=timeline&amp;from="|

      assert_lookup_navigation(
        lv,
        "support.tickets",
        "ticket-blank-marker",
        "/audit_schema/rows/support.tickets/ticket-blank-marker?origin=timeline&from="
      )
    end

    defp assert_lookup_navigation(lv, table, id, path) do
      assert {:error, {:live_redirect, %{to: ^path}}} =
               render_submit(lv, "open-row-history", %{
                 "record_lookup" => %{"table" => table, "record_id" => id}
               })
    end

    defp clear_audit_rows! do
      Repo.delete_all(Threadline.Capture.AuditChange, repo_opts())
      Repo.delete_all(Threadline.Capture.AuditTransaction, repo_opts())

      if Code.ensure_loaded?(Threadline.Semantics.AuditAction) do
        Repo.delete_all(Threadline.Semantics.AuditAction, repo_opts())
      end
    end

    defp seed_change!(opts) do
      repo = Threadline.Test.Repo
      storage_opts = repo_opts()
      occurred_at = Keyword.get(opts, :occurred_at, DateTime.utc_now())
      actor_ref = Keyword.get(opts, :actor_ref, %{"type" => "user", "id" => "u1"})
      correlation_id = Keyword.get(opts, :correlation_id)
      table_schema = Keyword.get(opts, :table_schema, "public")

      action =
        if correlation_id do
          repo.insert!(
            AuditAction.changeset(%{
              name: "timeline.test",
              actor_ref: actor_ref,
              status: "ok",
              correlation_id: correlation_id
            }),
            storage_opts
          )
        end

      txn =
        repo.insert!(
          AuditTransaction.changeset(%{
            txid: Txid.next(),
            occurred_at: occurred_at,
            actor_ref: actor_ref,
            source: Keyword.get(opts, :source, "support"),
            action_id: action && action.id
          }),
          storage_opts
        )

      repo.insert!(
        AuditChange.changeset(%{
          transaction_id: txn.id,
          table_schema: table_schema,
          table_name: Keyword.fetch!(opts, :table),
          table_pk: Keyword.fetch!(opts, :table_pk),
          op: Keyword.get(opts, :op, "insert"),
          data_after: %{"title" => "x"},
          changed_fields: nil,
          captured_at: occurred_at
        }),
        storage_opts
      )
    end
  end

  defmodule Threadline.OperatorSurface.Live.TimelineLiveActorBackedTest do
    alias Threadline.OperatorSurface.TimelineLiveTest.BulkSeed
    use Threadline.DataCase, async: false

    use Threadline.OperatorSurfaceCase,
      endpoint: Threadline.OperatorSurface.TimelineLiveTest.ActorEndpoint

    setup_all do
      start_endpoint!(@endpoint)
      :ok
    end

    setup do
      {:ok, conn: Phoenix.ConnTest.build_conn()}
    end

    defp mount_actor_audit(conn, path) do
      case live(conn, path) do
        {:ok, _lv, _html} = ok -> ok
        {:error, {:live_redirect, %{to: redirect_path}}} -> live(conn, redirect_path)
      end
    end

    test "default actor_fn mount path exposes actor-owned saved views", %{conn: conn} do
      {:ok, lv, _html} = mount_actor_audit(conn, "/audit_actor/timeline?table=posts")

      assert render(lv) =~ "Save search"

      lv
      |> form("#save-view-form", %{name: "Actor View"})
      |> render_submit()

      assert render(lv) =~ "Actor View"

      view =
        Repo.get_by!(
          Threadline.Governance.SavedView,
          [name: "Actor View"],
          repo_opts()
        )

      assert view.name == "Actor View"
      assert view.filters["table"] == "posts"
      assert view.actor_ref == %Threadline.Semantics.ActorRef{type: :user, id: "actor-1"}
    end

    test "saved searches show the approved empty copy and share only canonical applied filters",
         %{conn: conn} do
      {:ok, lv, html} =
        mount_actor_audit(
          conn,
          "/audit_actor/timeline?table=posts&correlation_id=committed-42&scope=tenant-secret&cursor=next&saved_id=other&draft=ignored"
        )

      assert html =~ "No saved searches"
      assert has_element?(lv, ".tl-saved-search-empty h3", "No saved searches")
      assert html =~ "Save the applied Timeline filters to return to this search."
      assert html =~ "Copy search URL"

      assert html =~
               "This URL shares the applied filters. Results and access are determined by the receiving host."

      assert html =~
               ~s|data-tl-copy="/audit_actor/timeline?table=posts&amp;correlation_id=committed-42"|

      lv
      |> form("#save-view-form", %{name: "Committed filters"})
      |> render_submit()

      view =
        Repo.get_by!(
          Threadline.Governance.SavedView,
          [name: "Committed filters"],
          repo_opts()
        )

      assert view.filters == %{"table" => "posts", "correlation_id" => "committed-42"}
      assert render(lv) =~ "Committed filters"
    end

    test "keeping a saved search after a failed delete leaves no error in Search tools", %{
      conn: conn
    } do
      {:ok, lv, _html} = mount_actor_audit(conn, "/audit_actor/timeline?table=posts")

      lv
      |> form("#save-view-form", %{name: "Gone before delete"})
      |> render_submit()

      view =
        Repo.get_by!(
          Threadline.Governance.SavedView,
          [name: "Gone before delete"],
          repo_opts()
        )

      render_click(lv, "delete-view", %{"id" => view.id})
      Repo.delete!(view, repo_opts())
      render_click(lv, "confirm-delete-view", %{})

      assert has_element?(
               lv,
               "#saved-search-delete-confirm [role=alert]",
               "This saved search is no longer available."
             )

      lv |> element("button", "Keep saved search") |> render_click()

      refute render(lv) =~ "This saved search is no longer available."
      refute has_element?(lv, "#timeline-filters-drawer .tl-alert--error")
    end

    test "a save error stays in Search tools when no delete dialog is closing", %{conn: conn} do
      {:ok, lv, _html} = mount_actor_audit(conn, "/audit_actor/timeline?table=posts")

      render_submit(lv, "save-view", %{"name" => ""})
      render_click(lv, "close-delete-view", %{})

      assert has_element?(
               lv,
               "#timeline-filters-drawer .tl-alert--error",
               "Enter a name for this saved search."
             )
    end

    test "the download warning is not shown when exports are turned off", %{conn: conn} do
      original = Application.get_env(:threadline, :test_timeline_export_auth)
      Application.put_env(:threadline, :test_timeline_export_auth, {:error, :unauthorized})

      on_exit(fn ->
        if is_nil(original),
          do: Application.delete_env(:threadline, :test_timeline_export_auth),
          else: Application.put_env(:threadline, :test_timeline_export_auth, original)
      end)

      table = "bulk_exports_off_#{System.unique_integer([:positive])}"
      BulkSeed.insert!(10_001, table: table)

      {:ok, _lv, html} =
        mount_actor_audit(
          conn,
          "/audit_actor/timeline?from=2020-01-01T00:00&to=2099-01-01T00:00&table=#{table}"
        )

      assert html =~ "10,000+"
      refute html =~ "downloads stop at 10,000 rows"
    end

    test "saved searches are actor-isolated and blank names produce actionable feedback", %{
      conn: conn
    } do
      other_actor_view =
        Repo.insert!(
          %Threadline.Governance.SavedView{
            name: "Another actor's private search",
            actor_ref: %Threadline.Semantics.ActorRef{type: :user, id: "actor-2"},
            filters: %{"table" => "secret_rows"}
          },
          repo_opts()
        )

      {:ok, lv, html} = mount_actor_audit(conn, "/audit_actor/timeline?table=posts")

      refute html =~ "Another actor's private search"

      render_submit(lv, "save-view", %{"name" => ""})
      assert render(lv) =~ "Enter a name for this saved search."
      refute Repo.get_by(Threadline.Governance.SavedView, [name: ""], repo_opts())

      render_click(lv, "delete-view", %{"id" => other_actor_view.id})
      refute render(lv) =~ "Delete saved search"
      assert Repo.get!(Threadline.Governance.SavedView, other_actor_view.id, repo_opts())
    end

    test "saved searches persist only committed filters and revalidate stored filters on apply",
         %{conn: conn} do
      legacy_search =
        Repo.insert!(
          %Threadline.Governance.SavedView{
            name: "Legacy search",
            actor_ref: %Threadline.Semantics.ActorRef{type: :user, id: "actor-1"},
            filters: %{
              "table" => "restored_posts",
              "correlation_id" => "restored-7",
              "scope" => "tenant-secret",
              "cursor" => "page-2",
              "saved_id" => "record-id"
            }
          },
          repo_opts()
        )

      {:ok, lv, _html} =
        mount_actor_audit(
          conn,
          "/audit_actor/timeline?table=committed_posts&correlation_id=committed-42"
        )

      lv
      |> form("#save-view-form", %{name: "Committed only"})
      |> render_submit()

      view =
        Repo.get_by!(Threadline.Governance.SavedView, [name: "Committed only"], repo_opts())

      assert view.filters == %{"table" => "committed_posts", "correlation_id" => "committed-42"}

      render_click(lv, "apply-view", %{"id" => legacy_search.id})

      assert_patch(lv, "/audit_actor/timeline?table=restored_posts&correlation_id=restored-7")
    end

    @tag :timeline_selection
    test "unsupported or malformed submitted filters do not broaden a committed selection", %{
      conn: conn
    } do
      for input <- [
            %{"filter" => %{"unsupported_only" => "private-value"}},
            %{"filter" => ["private-value"]},
            %{}
          ] do
        {:ok, lv, _html} =
          mount_actor_audit(conn, "/audit_actor/timeline?correlation_id=committed")

        render_submit(lv, "apply", input)

        assert has_element?(
                 lv,
                 "[role=alert]",
                 "These Timeline filters are not supported. Update the filters before applying them."
               )

        refute_patched(lv)
      end
    end

    @tag :timeline_selection
    test "malformed saved filters never replace the current selection with a broader read", %{
      conn: conn
    } do
      for filters <- [
            %{"unsupported_only" => "secret"},
            %{"from" => "invalid"},
            %{"correlation_id" => ["secret"]},
            %{"actor_kind" => "user"}
          ] do
        saved =
          Repo.insert!(
            %Threadline.Governance.SavedView{
              name: "Malformed saved selection",
              actor_ref: %Threadline.Semantics.ActorRef{type: :user, id: "actor-1"},
              filters: filters
            },
            repo_opts()
          )

        {:ok, lv, _html} =
          mount_actor_audit(conn, "/audit_actor/timeline?correlation_id=committed")

        render_click(lv, "apply-view", %{"id" => saved.id})

        assert has_element?(
                 lv,
                 "#timeline-filters-drawer [role=alert]",
                 "These Timeline filters are not supported. Update the filters before applying them."
               )

        refute_patched(lv)
      end
    end

    @tag :timeline_selection
    test "empty saved filters and newly saved unconstrained intent use explicit from", %{
      conn: conn
    } do
      saved =
        Repo.insert!(
          %Threadline.Governance.SavedView{
            name: "All captured time",
            actor_ref: %Threadline.Semantics.ActorRef{type: :user, id: "actor-1"},
            filters: %{}
          },
          repo_opts()
        )

      {:ok, lv, _html} = mount_actor_audit(conn, "/audit_actor/timeline?correlation_id=committed")
      render_click(lv, "apply-view", %{"id" => saved.id})
      assert_patch(lv, "/audit_actor/timeline?from=")
      lv |> form("#save-view-form", %{name: "Explicit all time"}) |> render_submit()

      assert Repo.get_by!(
               Threadline.Governance.SavedView,
               [name: "Explicit all time"],
               repo_opts()
             ).filters == %{"from" => ""}
    end

    test "an invalid committed Timeline query cannot be saved as a search", %{conn: conn} do
      {:ok, lv, html} =
        mount_actor_audit(conn, "/audit_actor/timeline?from=not-a-date&table=posts")

      assert html =~ "Timeline filters could not be applied"

      render_submit(lv, "save-view", %{"name" => "Invalid query"})

      assert render(lv) =~ "Fix Timeline filters before saving this search."
      refute Repo.get_by(Threadline.Governance.SavedView, [name: "Invalid query"], repo_opts())
    end

    test "export-specific scope hides and rejects background exports", %{conn: conn} do
      Application.put_env(
        :threadline,
        :test_timeline_export_auth,
        {:ok, %{tenant_id: "tenant-export-scope"}}
      )

      on_exit(fn -> Application.delete_env(:threadline, :test_timeline_export_auth) end)

      {:ok, lv, html} = mount_actor_audit(conn, "/audit_actor/timeline?table=posts")

      refute html =~ "Export changes"
      assert html =~ ~s|href="/audit_actor/exports/changes.csv?|

      render_click(lv, "request_background_export", %{})

      assert Repo.all(Threadline.Governance.ExportJob, repo_opts()) == []
    end
  end

  # -------------------------------------------------------------------
  # Case 10 — scope_thread (BROWSE-01 — divergence-from-analogs guard)
  # Separate ExUnit module so @endpoint can point to the scoped endpoint
  # that mounts the surface with authorize_fn returning {:ok, %{tenant: "t1"}}.
  # -------------------------------------------------------------------

  defmodule Threadline.OperatorSurface.Live.TimelineLiveScopedTest do
    alias Threadline.Test.Txid
    use Threadline.DataCase, async: false

    use Threadline.OperatorSurfaceCase,
      endpoint: Threadline.OperatorSurface.TimelineLiveTest.ScopedEndpoint

    alias Threadline.Semantics.AuditAction

    setup_all do
      start_endpoint!(@endpoint)
      :ok
    end

    setup do
      {:ok, conn: Phoenix.ConnTest.build_conn()}
    end

    defp seed_change!(opts) do
      repo = Threadline.Test.Repo
      storage_opts = repo_opts()
      occurred_at = Keyword.get(opts, :occurred_at, DateTime.utc_now())
      actor_ref = Keyword.get(opts, :actor_ref, %{"type" => "user", "id" => "u1"})
      correlation_id = Keyword.get(opts, :correlation_id)

      action =
        if correlation_id do
          repo.insert!(
            AuditAction.changeset(%{
              name: "timeline.test",
              actor_ref: actor_ref,
              status: "ok",
              correlation_id: correlation_id
            }),
            storage_opts
          )
        end

      txn =
        repo.insert!(
          AuditTransaction.changeset(%{
            txid: Txid.next(),
            occurred_at: occurred_at,
            actor_ref: actor_ref,
            action_id: action && action.id,
            source: Keyword.get(opts, :source, "support")
          }),
          storage_opts
        )

      repo.insert!(
        AuditChange.changeset(%{
          transaction_id: txn.id,
          table_schema: "public",
          table_name: Keyword.get(opts, :table, "posts"),
          table_pk: %{"id" => "1"},
          op: "insert",
          data_after: %{"title" => "x"},
          changed_fields: nil,
          captured_at: occurred_at
        }),
        storage_opts
      )
    end

    test "Case 10: Scoped mount only renders rows allowed by scope_query_fn", %{conn: conn} do
      occurred_at = DateTime.utc_now() |> DateTime.add(-60, :second)
      seed_change!(table: "support_posts", source: "support", occurred_at: occurred_at)
      seed_change!(table: "admin_posts", source: "admin", occurred_at: occurred_at)

      {:ok, _lv, html} =
        case live(conn, "/audit_scoped/timeline?table=support_posts") do
          {:ok, _, _} = ok -> ok
          {:error, {:live_redirect, %{to: path}}} -> live(conn, path)
        end

      assert html =~ "support_posts"
      refute html =~ "admin_posts"
    end

    test "forged URL scope parameters cannot widen the server-owned tenant scope", %{conn: conn} do
      seed_change!(
        table: "tenant_scope_posts",
        source: "support",
        actor_ref: %{"type" => "user", "id" => "support-agent"}
      )

      seed_change!(
        table: "tenant_scope_posts",
        source: "admin",
        op: "delete",
        actor_ref: %{"type" => "user", "id" => "admin-agent"}
      )

      {:ok, _lv, html} =
        live(
          conn,
          "/audit_scoped/timeline?from=2020-01-01T00:00&to=2099-01-01T00:00&scope=admin"
        )

      assert length(Regex.scan(~r/data-testid="timeline-row"/, html)) == 1
      assert html =~ "INSERT"
      refute html =~ "DELETE"
    end

    test "Case 11: Operator can save, apply, and delete a view", %{conn: conn} do
      {:ok, lv, _html} =
        case live(conn, "/audit_scoped/timeline?table=support_posts") do
          {:ok, _, _} = ok -> ok
          {:error, {:live_redirect, %{to: path}}} -> live(conn, path)
        end

      # Submit the save form
      lv
      |> form("#save-view-form", %{name: "My Support View"})
      |> render_submit()

      # View appears in the list
      assert render(lv) =~ "My Support View"

      # Apply view
      # Since we don't have a specific ID, let's pull it from the DB
      view =
        Repo.get_by!(
          Threadline.Governance.SavedView,
          [name: "My Support View"],
          repo_opts()
        )

      assert view.name == "My Support View"
      assert view.filters["table"] == "support_posts"

      # Click apply
      lv |> element("button[phx-click=\"apply-view\"]") |> render_click()

      # Ensure it's active
      assert render(lv) =~ "support_posts"

      # Requesting deletion opens an explicit confirmation; it does not mutate yet.
      lv |> element("button[phx-click=\"delete-view\"]") |> render_click()

      assert render(lv) =~
               "Delete saved search “My Support View”? This removes it from your saved searches."

      assert render(lv) =~ "Keep saved search"
      assert render(lv) =~ "Delete search"
      assert Repo.get_by!(Threadline.Governance.SavedView, [name: "My Support View"], repo_opts())

      render_click(lv, "close-delete-view", %{})
      refute render(lv) =~ "Delete saved search “My Support View”?"

      lv |> element("button[phx-click=\"delete-view\"]") |> render_click()
      render_click(lv, "confirm-delete-view", %{})

      # Ensure it's deleted
      refute render(lv) =~ "My Support View"

      refute Repo.get_by(
               Threadline.Governance.SavedView,
               [name: "My Support View"],
               repo_opts()
             )
    end

    test "Transaction actor and correlation pivots keep supported routes and Timeline filters", %{
      conn: conn
    } do
      change =
        seed_change!(
          table: "pivot_posts",
          actor_ref: %{"type" => "user", "id" => "pivot-actor"},
          correlation_id: "request-pivot-42"
        )

      {:ok, _lv, html} =
        live(
          conn,
          "/audit_scoped/timeline?from=2020-01-01T00:00&to=2099-01-01T00:00&table=pivot_posts"
        )

      refute html =~ ~s|href="/audit_scoped/actors/user/pivot-actor"|
      refute html =~ "request-pivot-42"

      transaction_path =
        "/audit_scoped/transactions/#{change.transaction_id}?origin=timeline&from=2020-01-01T00%3A00&to=2099-01-01T00%3A00&table=pivot_posts"

      assert {:ok, detail, html} = live(conn, transaction_path)
      assert html =~ ~s|href="/audit_scoped/actors/user/pivot-actor"|

      related_path =
        detail
        |> element(~s(a[title="View changes with this request or job ID in Timeline"]))
        |> render()

      assert related_path =~ "/audit_scoped/timeline?"
      assert related_path =~ "correlation_id=request-pivot-42"
      assert related_path =~ "table=pivot_posts"
      refute html =~ "incident/request-pivot-42"
    end

    test "Case 12: scoped Timeline refuses background export and keeps scoped downloads", %{
      conn: conn
    } do
      original_adapter = Application.get_env(:threadline, :export_queue_adapter)

      Application.put_env(
        :threadline,
        :export_queue_adapter,
        Threadline.OperatorSurface.TimelineLiveTest.CapturingQueueAdapter
      )

      Application.put_env(:threadline, :test_queue_notify_pid, self())

      on_exit(fn ->
        if original_adapter do
          Application.put_env(:threadline, :export_queue_adapter, original_adapter)
        else
          Application.delete_env(:threadline, :export_queue_adapter)
        end

        Application.delete_env(:threadline, :test_queue_notify_pid)
      end)

      {:ok, lv, _html} =
        case live(conn, "/audit_scoped/timeline?table_schema=support&table=support_posts") do
          {:ok, _, _} = ok -> ok
          {:error, {:live_redirect, %{to: path}}} -> live(conn, path)
        end

      # Initial state
      initial_jobs = Repo.all(Threadline.Governance.ExportJob, repo_opts())

      html = render(lv)
      refute html =~ "Export changes"
      assert html =~ ~s|href="/audit_scoped/exports/changes.csv?|

      # A forged event must also fail closed without inserting or enqueueing a job.
      render_click(lv, "request_background_export", %{})

      jobs = Repo.all(Threadline.Governance.ExportJob, repo_opts())
      assert jobs == initial_jobs
      refute_receive {:threadline_export_enqueued, _, _}
    end

    test "background export failure preserves the row and surfaces the error", %{conn: conn} do
      original_adapter = Application.get_env(:threadline, :export_queue_adapter)

      Application.put_env(
        :threadline,
        :export_queue_adapter,
        Threadline.OperatorSurface.TimelineLiveTest.FailingQueueAdapter
      )

      on_exit(fn ->
        if original_adapter do
          Application.put_env(:threadline, :export_queue_adapter, original_adapter)
        else
          Application.delete_env(:threadline, :export_queue_adapter)
        end
      end)

      {:ok, lv, _html} =
        case live(conn, "/audit_scoped/timeline?table=support_posts") do
          {:ok, _, _} = ok -> ok
          {:error, {:live_redirect, %{to: path}}} -> live(conn, path)
        end

      render_click(lv, "request_background_export", %{})

      assert Repo.all(Threadline.Governance.ExportJob, repo_opts()) == []
      assert render(lv) =~ "support_posts"
    end
  end
end

if Code.ensure_loaded?(Phoenix.LiveView) do
  defmodule Threadline.OperatorSurface.Live.TimelineLiveExportVisibilityTest do
    use Threadline.DataCase, async: false

    use Threadline.OperatorSurfaceCase,
      endpoint: Threadline.OperatorSurface.TimelineLiveTest.SupportScopedEndpoint

    alias Threadline.Capture.{AuditChange, AuditTransaction}
    alias Threadline.Test.{Repo, Txid}

    setup_all do
      start_endpoint!(@endpoint)
      :ok
    end

    setup do
      {:ok, conn: Phoenix.ConnTest.build_conn()}
    end

    # The words the support view screen stories show, on the mounted pages.
    defp support_change!(table, organization_id, actor_id) do
      transaction =
        Repo.insert!(
          AuditTransaction.changeset(%{
            txid: Txid.next(),
            occurred_at: DateTime.utc_now(),
            actor_ref: %{"type" => "user", "id" => actor_id},
            meta: %{"organization_id" => organization_id}
          }),
          repo_opts()
        )

      Repo.insert!(
        AuditChange.changeset(%{
          transaction_id: transaction.id,
          table_schema: "public",
          table_name: table,
          table_pk: %{"id" => "4521"},
          op: "insert",
          data_after: %{"title" => "x"},
          captured_at: DateTime.utc_now()
        }),
        repo_opts()
      )

      transaction
    end

    test "a support-scoped Timeline says what the account can see", %{conn: conn} do
      table = "support_view_#{System.unique_integer([:positive])}"
      support_change!(table, "org_123", "closer@acme.example.com")
      support_change!(table, "org_other", "outsider@other.example.com")

      {:ok, _lv, html} =
        live(
          conn,
          "/audit_support/timeline?from=2020-01-01T00:00&to=2099-01-01T00:00&table=#{table}"
        )

      assert html =~ "Read-only support access"
      assert html =~ "closer@acme.example.com"
      refute html =~ "outsider@other.example.com"
    end

    test "a support-scoped Transaction says the account only reads", %{conn: conn} do
      transaction = support_change!("tickets", "org_123", "closer@acme.example.com")

      {:ok, _lv, html} = live(conn, "/audit_support/transactions/#{transaction.id}")

      assert html =~ "Read-only support access"
      assert html =~ "closer@acme.example.com"
    end

    test "support-scoped mounts hide export affordances when export auth denies access", %{
      conn: conn
    } do
      {:ok, _lv, html} =
        case live(conn, "/audit_support/timeline?table=support_posts") do
          {:ok, _, _} = ok -> ok
          {:error, {:live_redirect, %{to: path}}} -> live(conn, path)
        end

      refute html =~ "Export changes"
      refute html =~ ">CSV<"
      refute html =~ ">JSON<"
      refute html =~ ">NDJSON<"
      refute html =~ "Carry to Exports"
    end

    test "support-scoped mounts ignore forged export queue events when export auth denies access",
         %{conn: conn} do
      {:ok, lv, _html} =
        case live(conn, "/audit_support/timeline?table=support_posts") do
          {:ok, _, _} = ok -> ok
          {:error, {:live_redirect, %{to: path}}} -> live(conn, path)
        end

      render_click(lv, "request_background_export", %{})

      assert Repo.all(Threadline.Governance.ExportJob, repo_opts()) == []
    end

    test "export authorization exceptions hide exports and forged queue events create no job", %{
      conn: conn
    } do
      Application.put_env(:threadline, :test_support_export_auth, :raise)
      on_exit(fn -> Application.delete_env(:threadline, :test_support_export_auth) end)

      {:ok, lv, html} =
        case live(conn, "/audit_support/timeline?table=support_posts") do
          {:ok, _, _} = ok -> ok
          {:error, {:live_redirect, %{to: path}}} -> live(conn, path)
        end

      refute html =~ "Queue export"
      refute html =~ ">CSV<"

      render_click(lv, "request_background_export", %{})
      assert Repo.all(Threadline.Governance.ExportJob, repo_opts()) == []
    end
  end
end

if Code.ensure_loaded?(Phoenix.LiveView) do
  defmodule Threadline.OperatorSurface.Live.TimelineLiveTransitionTest do
    alias Threadline.Test.Txid
    use Threadline.DataCase, async: false

    use Threadline.OperatorSurfaceCase,
      endpoint: Threadline.OperatorSurface.TimelineLiveTest.TransitionEndpoint

    alias Threadline.Capture.{AuditChange, AuditTransaction}
    alias Threadline.Test.Repo

    setup_all do
      start_endpoint!(@endpoint)
      :ok
    end

    setup do
      Application.put_env(:threadline, :test_timeline_transition_auth, :allow)
      Application.delete_env(:threadline, :test_timeline_transition_failure)

      on_exit(fn ->
        Application.delete_env(:threadline, :test_timeline_transition_auth)
        Application.delete_env(:threadline, :test_timeline_transition_failure)
      end)

      {:ok, conn: Phoenix.ConnTest.build_conn()}
    end

    defp seed_transition_change!(table, organization_id) do
      repo = Repo
      storage_opts = repo_opts()
      actor_ref = %{"type" => "user", "id" => "operator-239"}

      transaction =
        repo.insert!(
          AuditTransaction.changeset(%{
            txid: Txid.next(),
            occurred_at: DateTime.utc_now(),
            actor_ref: actor_ref,
            source: "plan-239-04-mounted-test",
            meta: %{"organization_id" => organization_id}
          }),
          storage_opts
        )

      repo.insert!(
        AuditChange.changeset(%{
          transaction_id: transaction.id,
          table_schema: "public",
          table_name: table,
          table_pk: %{"id" => "transition-#{System.unique_integer([:positive])}"},
          op: "insert",
          data_after: %{"title" => "synthetic transition fixture"},
          changed_fields: nil,
          captured_at: DateTime.utc_now()
        }),
        storage_opts
      )
    end

    test "query B failure clears A, retry succeeds under the same scope, and host denial stops before mount",
         %{
           conn: conn
         } do
      change_a = seed_transition_change!("transition_query_a", "org-239-transition")
      change_b = seed_transition_change!("transition_query_b", "org-239-transition")
      other_tenant_b = seed_transition_change!("transition_query_b", "org-other-239")

      query = fn table ->
        URI.encode_query([
          {"from", "2020-01-01T00:00"},
          {"to", "2099-01-01T00:00"},
          {"table", table}
        ])
      end

      path_a = "/audit_transition/timeline?#{query.("transition_query_a")}"
      path_b = "/audit_transition/timeline?#{query.("transition_query_b")}"

      assert {:ok, lv, html_a} = live(conn, path_a)
      assert html_a =~ "transition_query_a"
      refute html_a =~ "transition_query_b"
      assert has_element?(lv, "#change-#{change_a.id}")
      refute has_element?(lv, "#change-#{change_b.id}")
      refute has_element?(lv, "#change-#{other_tenant_b.id}")

      Application.put_env(:threadline, :test_timeline_transition_failure, "transition_query_b")

      lv
      |> form("#timeline-filters",
        filter: %{
          from: "2020-01-01T00:00",
          to: "2099-01-01T00:00",
          table: "transition_query_b"
        }
      )
      |> render_submit()

      assert_patch(lv, path_b)
      html_failed = render_patch(lv, path_b)

      assert html_failed =~
               "Couldn’t load changes"

      assert html_failed =~ "Your filters are still applied."
      refute has_element?(lv, ".tl-pager__range")
      refute has_element?(lv, "[data-testid=timeline-row]")
      assert html_failed =~ "value=\"transition_query_b\""
      assert has_element?(lv, ~s|a[href="#{path_b}"]|, "Retry search")

      Application.delete_env(:threadline, :test_timeline_transition_failure)
      html_recovered = render_patch(lv, path_b)

      assert html_recovered =~ "transition_query_b"
      assert has_element?(lv, ".tl-pager__range", "Showing 1 of 1 matching changes")
      refute html_recovered =~ "transition_query_a"
      assert has_element?(lv, "#change-#{change_b.id}")
      refute has_element?(lv, "#change-#{change_a.id}")
      refute has_element?(lv, "#change-#{other_tenant_b.id}")

      Application.put_env(:threadline, :test_timeline_transition_auth, :deny)

      assert {:error, {:redirect, %{to: "/"}}} = live(conn, path_b)

      Application.put_env(:threadline, :test_timeline_transition_auth, :allow)
      assert {:ok, recovered_lv, recovered_after_denial} = live(conn, path_b)
      assert recovered_after_denial =~ "transition_query_b"
      assert has_element?(recovered_lv, "#change-#{change_b.id}")
      refute has_element?(recovered_lv, "#change-#{other_tenant_b.id}")
    end
  end

  defmodule Threadline.OperatorSurface.Live.TimelineLiveScopeFailClosedTest do
    @moduledoc """
    D-20 fail-closed matrix (233-04 Task 2): a mount whose authorize_fn
    returns a non-nil scope but has no scope_query_fn configured must fail
    the first scoped read rather than silently rendering unscoped rows.
    """

    use Threadline.DataCase, async: false

    use Threadline.OperatorSurfaceCase,
      endpoint: Threadline.OperatorSurface.TimelineLiveTest.ScopeNoFnEndpoint

    setup_all do
      start_endpoint!(@endpoint)
      :ok
    end

    setup do
      {:ok, conn: Phoenix.ConnTest.build_conn()}
    end

    test "a scope query failure renders a retryable error instead of reading unscoped", %{
      conn: conn
    } do
      path = "/audit_scope_no_fn/timeline?table=scope_failure_probe"
      assert {:ok, lv, html} = live(conn, path)

      assert html =~ "Couldn’t load changes"
      assert html =~ ~s|href="/audit_scope_no_fn/timeline?table=scope_failure_probe"|
      refute has_element?(lv, "[data-testid=timeline-row]")
      refute html =~ "No changes match these filters"
    end
  end

  defmodule Threadline.OperatorSurface.Live.TimelineLiveNilScopeWithFnTest do
    alias Threadline.Test.Txid

    @moduledoc """
    D-20 (233-04 Task 2): authorize_fn returning `:ok` keeps the scope nil
    even when a `scope_query_fn` is configured at mount — the nil scope
    reads unscoped and the fn (which would deny everything) is never
    called.
    """

    use Threadline.DataCase, async: false

    use Threadline.OperatorSurfaceCase,
      endpoint: Threadline.OperatorSurface.TimelineLiveTest.NilScopeWithFnEndpoint

    setup_all do
      start_endpoint!(@endpoint)
      :ok
    end

    setup do
      {:ok, conn: Phoenix.ConnTest.build_conn()}
    end

    test "authorize_fn :ok with a scope_query_fn configured renders unscoped rows", %{
      conn: conn
    } do
      repo = Threadline.Test.Repo
      storage_opts = repo_opts()

      txn =
        repo.insert!(
          AuditTransaction.changeset(%{
            txid: Txid.next(),
            occurred_at: DateTime.utc_now(),
            source: "support"
          }),
          storage_opts
        )

      repo.insert!(
        AuditChange.changeset(%{
          transaction_id: txn.id,
          table_schema: "public",
          table_name: "nil_scope_posts",
          table_pk: %{"id" => "1"},
          op: "insert",
          data_after: %{"title" => "x"},
          changed_fields: nil,
          captured_at: DateTime.utc_now()
        }),
        storage_opts
      )

      {:ok, _lv, html} =
        case live(conn, "/audit_nil_scope_with_fn/timeline?table=nil_scope_posts") do
          {:ok, _, _} = ok -> ok
          {:error, {:live_redirect, %{to: path}}} -> live(conn, path)
        end

      assert html =~ "nil_scope_posts"
    end
  end
end
