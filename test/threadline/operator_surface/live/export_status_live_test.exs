if Code.ensure_loaded?(Phoenix.LiveView) do
  defmodule Threadline.OperatorSurface.ExportStatusLiveTest.Router do
    use Threadline.OperatorSurfaceTest.Router

    alias Threadline.OperatorSurface.ExportStatusLiveTest.Auth

    scope "/" do
      pipe_through(:browser)

      Threadline.OperatorSurface.Router.threadline_operator_surface("/audit",
        authorize_fn: &Auth.scope_authorize/1,
        export_authorize_fn: &Auth.authorize/1,
        scope_query_fn: &Auth.scope_operator_query/3
      )
    end
  end

  defmodule Threadline.OperatorSurface.ExportStatusLiveTest.Auth do
    def authorize(_mirror), do: Application.get_env(:threadline, :test_allow_exports, true)

    def scope_authorize(_mirror) do
      Application.get_env(:threadline, :test_operator_scope, true)
    end

    def scope_operator_query(_query, _scope, _context) do
      raise "scope_query_fn must not be called for nil-scope export history"
    end
  end

  defmodule Threadline.OperatorSurface.ExportStatusLiveTest.SuccessfulQueueAdapter do
    @behaviour Threadline.ExportQueue

    @impl true
    def init(_opts), do: :ok

    @impl true
    def enqueue(_job_id, _opts \\ []), do: :ok
  end

  defmodule Threadline.OperatorSurface.ExportStatusLiveTest.CapturingQueueAdapter do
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

  defmodule Threadline.OperatorSurface.ExportStatusLiveTest.RefusingQueueAdapter do
    @behaviour Threadline.ExportQueue

    @impl true
    def init(_opts), do: :ok

    @impl true
    def enqueue(_job_id, _opts \\ []), do: {:error, :queue_unavailable}
  end

  defmodule Threadline.OperatorSurface.ExportStatusLiveTest.FailingRepo do
    def all(_query, _opts) do
      if pid = Application.get_env(:threadline, :test_export_jobs_repo_notify_pid) do
        send(pid, :phase268_export_jobs_read)
      end

      raise "database unavailable"
    end
  end

  defmodule Threadline.OperatorSurface.ExportStatusLiveTest.Endpoint do
    use Threadline.OperatorSurfaceTest.Endpoint,
      router: Threadline.OperatorSurface.ExportStatusLiveTest.Router
  end

  defmodule Threadline.OperatorSurface.ExportStatusLiveTest do
    use Threadline.DataCase, async: false

    use Threadline.OperatorSurfaceCase,
      endpoint: Threadline.OperatorSurface.ExportStatusLiveTest.Endpoint

    alias Threadline.Governance.ExportJob
    alias Threadline.OperatorSurface.ExportStatusLiveTest.FailingRepo
    alias Threadline.OperatorSurface.Live.ExportStatusLive
    alias Threadline.Semantics.ActorRef

    @actor_unknown "Export history isn’t available because Threadline can’t tell who you are. Ask your developers to identify signed-in users."

    # The context cards are the whole explanation; no second card repeats them.
    defp assert_no_workflow_summary(view, html) do
      refute has_element?(view, ~s|[aria-label="Export workflow summary"]|)
      refute html =~ "Export workflow"
      refute html =~ "Ready to queue"
      refute html =~ "Timeline search ready to queue"
      refute html =~ "Timeline context needs attention"
      refute html =~ "Results filters ready"
    end

    setup_all do
      original_interval = Application.get_env(:threadline, :export_status_poll_ms)
      original_allow_exports = Application.get_env(:threadline, :test_allow_exports)
      original_operator_scope = Application.get_env(:threadline, :test_operator_scope)
      Application.put_env(:threadline, :export_status_poll_ms, 5_000)
      Application.put_env(:threadline, :test_allow_exports, true)
      Application.put_env(:threadline, :test_operator_scope, true)

      on_exit(fn ->
        if original_interval do
          Application.put_env(:threadline, :export_status_poll_ms, original_interval)
        else
          Application.delete_env(:threadline, :export_status_poll_ms)
        end

        if is_nil(original_allow_exports) do
          Application.delete_env(:threadline, :test_allow_exports)
        else
          Application.put_env(:threadline, :test_allow_exports, original_allow_exports)
        end

        if is_nil(original_operator_scope) do
          Application.delete_env(:threadline, :test_operator_scope)
        else
          Application.put_env(:threadline, :test_operator_scope, original_operator_scope)
        end
      end)

      start_endpoint!(@endpoint)
      :ok
    end

    setup do
      Repo.delete_all(ExportJob, repo_opts())

      {:ok, actor_ref} = ActorRef.new(:user, "123")
      session_actor = Jason.encode!(ActorRef.to_map(actor_ref))

      conn = build_conn() |> Plug.Test.init_test_session(threadline_actor_ref: session_actor)

      {:ok, conn: conn, actor_ref: actor_ref}
    end

    describe "export status live view" do
      test "operator-created export jobs require actor ownership" do
        changeset =
          ExportJob.operator_changeset(%{
            status: "pending",
            query_params: %{"table" => "ticket_replies"}
          })

        refute changeset.valid?
        assert {"can't be blank", _metadata} = changeset.errors[:actor_ref]
      end

      test "operator-created export jobs reject anonymous ownership" do
        changeset =
          ExportJob.operator_changeset(%{
            status: "pending",
            query_params: %{"table" => "ticket_replies"},
            actor_ref: %ActorRef{type: :anonymous, id: nil}
          })

        refute changeset.valid?
        assert {"must identify a non-anonymous actor", _metadata} = changeset.errors[:actor_ref]
      end

      @tag :phase268
      test "mount, refresh, and termination keep exactly one owned timer", %{conn: conn} do
        {:ok, view, _html} = live(conn, "/audit/exports")

        mounted_socket = :sys.get_state(view.pid).socket
        mounted_ref = mounted_socket.assigns.threadline_export_status_timer_ref
        assert is_reference(mounted_ref)
        assert is_integer(Process.read_timer(mounted_ref))

        send(view.pid, :refresh)
        refreshed_socket = :sys.get_state(view.pid).socket
        refreshed_ref = refreshed_socket.assigns.threadline_export_status_timer_ref

        assert is_reference(refreshed_ref)
        refute refreshed_ref == mounted_ref
        assert Process.read_timer(mounted_ref) == false
        assert is_integer(Process.read_timer(refreshed_ref))

        assert :ok =
                 ExportStatusLive.terminate(
                   :normal,
                   refreshed_socket
                 )

        assert Process.read_timer(refreshed_ref) == false
      end

      test "a successful persisted read advances the mutation freshness marker", %{conn: conn} do
        {:ok, view, initial_html} = live(conn, "/audit/exports")
        initial_revision = mutation_revision(initial_html)

        send(view.pid, :refresh)

        assert_eventually(fn ->
          revision = mutation_revision(render(view))
          is_binary(revision) and revision != initial_revision
        end)
      end

      @tag :phase267
      test "denied exports show only the Export capability fallback", %{
        conn: conn
      } do
        Application.put_env(:threadline, :test_allow_exports, false)
        on_exit(fn -> Application.put_env(:threadline, :test_allow_exports, true) end)

        {:ok, view, html} = live(conn, "/audit/exports?table=posts&actor_kind=user&actor_id=42")
        assert html =~ "Export access needed"
        refute has_element?(view, "h1", "Exports")

        assert html =~
                 "You don’t have access to exports. Ask your developers to give your account export access."

        refute html =~ "export_authorize_fn"
        refute html =~ "export surface"
        assert html =~ "mix threadline.export --dry-run"
        refute html =~ "--actor_id"
        refute html =~ "--table 'posts'"
        refute html =~ "--table posts"
        refute html =~ "No Export Jobs"
        refute html =~ ~s|aria-label="Export workflow summary"|
        refute html =~ "No downloads ready"
        refute html =~ "Download export"
        refute html =~ ~s|id="export-jobs"|
      end

      test "renders an exact denied fallback when table and range filters are safely representable",
           %{conn: conn} do
        Application.put_env(:threadline, :test_allow_exports, false)
        on_exit(fn -> Application.put_env(:threadline, :test_allow_exports, true) end)

        {:ok, _view, html} =
          live(
            conn,
            "/audit/exports?table=posts&from=2026-05-01T00:00:00Z&to=2026-05-06T23:59:00Z"
          )

        assert html =~ "Export access needed"
        assert html =~ "mix threadline.export --dry-run"
        assert html =~ "--table &#39;posts&#39;"
        assert html =~ "--from &#39;2026-05-01T00:00:00Z&#39;"
        assert html =~ "--to &#39;2026-05-06T23:59:00Z&#39;"
        refute html =~ "No Export Jobs"
      end

      @tag :phase267
      @tag :phase268
      test "empty history shows its guidance without a second job summary", %{conn: conn} do
        {:ok, _view, html} = live(conn, "/audit/exports")
        assert html =~ "Exports"
        refute html =~ ~s|aria-label="Export workflow summary"|
        refute html =~ "No downloads ready"
        refute html =~ "tl-trust-rail"
        refute html =~ "What&#39;s ready to hand off?"
        assert html =~ "No export jobs"
        assert html =~ "Start an export from Timeline to see its status here."
        assert html =~ "Open Timeline"
      end

      @tag :phase268
      test "a failed actor-owned history read is not presented as empty", %{conn: conn} do
        original_repos = Application.get_env(:threadline, :ecto_repos)
        Application.put_env(:threadline, :ecto_repos, [FailingRepo])

        on_exit(fn ->
          if original_repos do
            Application.put_env(:threadline, :ecto_repos, original_repos)
          else
            Application.delete_env(:threadline, :ecto_repos)
          end
        end)

        {:ok, view, html} = live(conn, "/audit/exports")

        refute html =~ "Export history is unavailable"
        assert html =~ "Export history could not be loaded"
        refute html =~ ~s|aria-label="Export workflow summary"|
        refute html =~ "No export jobs</h2>"
        assert has_element?(view, "button", "Refresh export history")

        render_click(view, "refresh_jobs", %{})
        refreshed_html = render(view)
        assert refreshed_html =~ "Export history could not be loaded"
        refute refreshed_html =~ "Export history is unavailable"
      end

      test "unfiltered jobs retain a local Timeline return and ignore forged saved fields", %{
        conn: conn,
        actor_ref: actor_ref
      } do
        now = DateTime.utc_now() |> DateTime.truncate(:second)

        job =
          %ExportJob{}
          |> ExportJob.changeset(%{
            status: "pending",
            query_params: %{
              "return_url" => "https://evil.example/steal",
              "tenant_id" => "tenant-secret",
              "scope" => "all",
              "cursor" => "forged-cursor"
            },
            actor_ref: actor_ref,
            started_at: now
          })
          |> Repo.insert!(repo_opts())

        {:ok, _view, html} = live(conn, "/audit/exports")

        assert html =~ ~s|href="/audit/timeline"|
        refute html =~ "evil.example"
        refute html =~ "tenant-secret"
        refute html =~ "forged-cursor"
        assert html =~ "export-job-#{job.id}"
      end

      test "source Timeline return keeps only valid supported saved filters", %{
        conn: conn,
        actor_ref: actor_ref
      } do
        now = DateTime.utc_now() |> DateTime.truncate(:second)

        job =
          %ExportJob{}
          |> ExportJob.changeset(%{
            status: "pending",
            query_params: %{
              "table" => "ticket_replies",
              "correlation_id" => "request-42",
              "tenant_id" => "tenant-secret",
              "scope" => "all",
              "cursor" => "forged-cursor",
              "return_url" => "https://evil.example/steal"
            },
            actor_ref: actor_ref,
            started_at: now
          })
          |> Repo.insert!(repo_opts())

        {:ok, _view, html} = live(conn, "/audit/exports?job=#{job.id}")

        assert html =~
                 ~s|href="/audit/timeline?table=ticket_replies&amp;correlation_id=request-42"|

        refute html =~ "evil.example"
        refute html =~ "tenant-secret"
        refute html =~ "forged-cursor"
      end

      test "renders carried Timeline export context with canonical allowed filters", %{conn: conn} do
        {:ok, view, html} =
          live(
            conn,
            "/audit/exports?table=ticket_replies&correlation_id=req_ef3&from=2026-05-01T00:00&to=2026-05-06T23:59&unknown=drop_me"
          )

        assert has_element?(
                 view,
                 ~s|[data-testid="timeline-export-context"]|,
                 "Timeline handoff"
               )

        assert has_element?(
                 view,
                 ~s|[data-testid="timeline-export-context"] button|,
                 "Queue Timeline export"
               )

        for planning_attribute <- ~w(data-earned-flow data-persona data-jtbd) do
          refute has_element?(
                   view,
                   ~s|[data-testid="timeline-export-context"][#{planning_attribute}]|
                 )
        end

        assert html =~ "table"
        assert html =~ "ticket_replies"
        assert html =~ "correlation_id"
        assert html =~ "req_ef3"
        assert html =~ "from"
        assert html =~ "2026-05-01T00:00"
        assert html =~ "to"
        assert html =~ "2026-05-06T23:59"
        assert html =~ "Queue Timeline export"
        refute html =~ "unknown"
        refute html =~ "drop_me"
        refute html =~ "subject_ref_json"
        assert_no_workflow_summary(view, html)
      end

      test "invalid carried Timeline context is visible and cannot queue a job", %{conn: conn} do
        {:ok, view, html} = live(conn, "/audit/exports?from=not-a-date")

        assert html =~ "Timeline export context"
        assert html =~ "Timeline export context could not be applied"
        assert html =~ "Fix the Timeline filters, then carry them to Exports again."
        refute html =~ "Queue Timeline export"
        assert_no_workflow_summary(view, html)

        assert_raise ArgumentError, fn ->
          view |> element("button", "Queue Timeline export") |> render_click()
        end

        assert Repo.all(ExportJob, repo_opts()) == []
      end

      test "denied exports ignore forged Timeline context queue events", %{conn: conn} do
        Application.put_env(:threadline, :test_allow_exports, false)
        on_exit(fn -> Application.put_env(:threadline, :test_allow_exports, true) end)

        {:ok, view, html} =
          live(conn, "/audit/exports?table=ticket_replies&correlation_id=req_ef3")

        assert html =~ "Export access needed"
        refute html =~ "Queue Timeline export"

        render_click(view, "queue_timeline_export_context", %{})

        assert Repo.all(ExportJob, repo_opts()) == []
      end

      @tag :phase268
      test "actorless mounts hide and reject Timeline context queue actions" do
        conn = build_conn()

        {:ok, view, html} = live(conn, "/audit/exports?table=ticket_replies")

        assert html =~ @actor_unknown
        assert html =~ "Threadline can’t tell who you are"
        assert html =~ "Ask your developers to identify signed-in users."
        refute html =~ "identifiable actor"
        refute has_element?(view, "button", "Refresh export history")

        refute html =~ "Queue Timeline export"

        render_click(view, "queue_timeline_export_context", %{})

        assert Repo.all(ExportJob, repo_opts()) == []
      end

      @tag :phase268
      test "independent anonymous sessions cannot queue or list anonymous-owned jobs" do
        anonymous_actor = %ActorRef{type: :anonymous, id: nil}
        serialized_actor = Jason.encode!(ActorRef.to_map(anonymous_actor))

        legacy_job =
          Repo.insert!(
            %ExportJob{
              status: "pending",
              query_params: %{"table" => "private-anonymous-export"},
              actor_ref: anonymous_actor
            },
            repo_opts()
          )

        conn_a =
          build_conn()
          |> Plug.Test.init_test_session(threadline_actor_ref: serialized_actor)

        conn_b =
          build_conn()
          |> Plug.Test.init_test_session(threadline_actor_ref: serialized_actor)

        {:ok, view_a, html_a} = live(conn_a, "/audit/exports?table=ticket_replies")
        {:ok, view_b, html_b} = live(conn_b, "/audit/exports?table=ticket_replies")

        refute html_a =~ "Queue Timeline export"
        refute html_b =~ "Queue Timeline export"
        refute html_a =~ "private-anonymous-export"
        refute html_b =~ "private-anonymous-export"

        assert html_a =~ @actor_unknown
        assert html_b =~ @actor_unknown
        refute has_element?(view_a, "button", "Refresh export history")
        refute has_element?(view_b, "button", "Refresh export history")

        render_click(view_a, "queue_timeline_export_context", %{})
        render_click(view_b, "queue_timeline_export_context", %{})

        assert Enum.map(Repo.all(ExportJob, repo_opts()), & &1.id) == [legacy_job.id]
      end

      test "renders carried Evidence export context separately from Timeline exports", %{
        conn: conn
      } do
        subject_ref_json = URI.encode_www_form(~s({"export_id":"export-123"}))

        {:ok, view, html} =
          live(
            conn,
            "/audit/exports?source=evidence&subject=export_delivery&mode=history&subject_ref_json=#{subject_ref_json}"
          )

        assert has_element?(
                 view,
                 ~s|[data-testid="evidence-export-context"]|,
                 "Results filters"
               )

        assert has_element?(
                 view,
                 ~s|[data-testid="evidence-export-context"] .tl-chip|,
                 "From Results"
               )

        assert has_element?(
                 view,
                 ~s|[data-testid="evidence-export-context"] a[href^="/audit/evidence?"]|,
                 "View these results"
               )

        assert_no_workflow_summary(view, html)

        for planning_attribute <- ~w(data-earned-flow data-persona data-jtbd) do
          refute has_element?(
                   view,
                   ~s|[data-testid="evidence-export-context"][#{planning_attribute}]|
                 )
        end

        assert html =~ "Filled in from the Results view you came from."
        assert html =~ "export_delivery"
        assert html =~ "history"
        assert html =~ "export-123"
        assert html =~ ~s|href="/audit/evidence?|
        assert html =~ "subject=export_delivery"
        assert html =~ "subject_ref_json="
        assert html =~ "mode=history"
        assert html =~ ~s|aria-label="Results filters"|
        assert html =~ "View these results"
        refute html =~ "Evidence handoff"
        refute html =~ "Reopen Evidence"
        refute html =~ "Evidence proof context"
        refute html =~ "Proof handoff"
        refute html =~ "Reopen Evidence proof"
        refute html =~ "Queue Timeline export"
        refute html =~ ~s|data-testid="timeline-export-context"|
      end

      @tag :phase268
      test "rejects invalid Evidence context without creating ExportJobs", %{conn: conn} do
        for {query, message} <- [
              {"source=evidence&subject=not_supported", "Unsupported results subject"},
              {"source=evidence&subject=export_delivery&mode=archive",
               "Unsupported results mode"},
              {"source=evidence&subject_ref_json=%7Bbad", "Invalid subject_ref_json"},
              {"source=evidence&subject_ref_json=%7B%22export_id%22%3A%22123%22%7D",
               "subject_ref_json requires a subject filter"},
              {"source=evidence&subject=export_delivery&mode=history",
               "History drill-down requires subject_ref_json"},
              {"source=evidence&subject=export_delivery&subject_ref_json%5Bx%5D=y",
               "subject_ref_json must be a JSON object encoded as a string"},
              {"source=evidence&subject=export_delivery&subject_ref_json%5B%5D=y",
               "subject_ref_json must be a JSON object encoded as a string"},
              {"source=evidence&subject=export_delivery&unexpected=param",
               "Unsupported results filter"}
            ] do
          {:ok, _view, html} = live(conn, "/audit/exports?#{query}")

          assert html =~ "Results filters couldn’t be applied."
          assert html =~ "Go to Results and open Exports from there again."
          assert html =~ message
          refute html =~ "Evidence proof context could not be applied"
          refute html =~ "Reopen Evidence proof"
          refute html =~ "Queue Timeline export"
        end

        {:ok, _view, html} = live(conn, "/audit/exports?source=evidence&subject=not_supported")
        assert html =~ "Unsupported results subject: &quot;not_supported&quot;"

        assert Repo.all(ExportJob, repo_opts()) == []
      end

      test "does not pass Evidence context params into Timeline file export hrefs", %{conn: conn} do
        subject_ref_json = URI.encode_www_form(~s({"export_id":"export-123"}))

        {:ok, _view, html} =
          live(
            conn,
            "/audit/exports?source=evidence&subject=export_delivery&mode=history&subject_ref_json=#{subject_ref_json}"
          )

        refute html =~ "/exports/changes.csv"
        refute html =~ "/exports/changes.json"
        refute html =~ "/exports/changes.ndjson"
        refute html =~ "/exports/changes.csv?subject_ref_json"
        refute html =~ "/exports/changes.json?subject_ref_json"
        refute html =~ "/exports/changes.ndjson?subject_ref_json"
      end

      test "queueing carried Timeline context creates an actor-owned canonical ExportJob", %{
        conn: conn,
        actor_ref: actor_ref
      } do
        original_adapter = Application.get_env(:threadline, :export_queue_adapter)

        Application.put_env(
          :threadline,
          :export_queue_adapter,
          Threadline.OperatorSurface.ExportStatusLiveTest.CapturingQueueAdapter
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

        {:ok, view, _html} =
          live(
            conn,
            "/audit/exports?table=ticket_replies&correlation_id=req_ef3&from=2026-05-01T00:00&to=2026-05-06T23:59&unknown=drop_me"
          )

        view |> element("button", "Queue Timeline export") |> render_click()

        assert_redirect(view, "/audit/exports")

        [job] = Repo.all(ExportJob, repo_opts())
        assert job.status == "pending"
        assert job.actor_ref == actor_ref
        job_id = job.id
        assert_receive {:threadline_export_enqueued, ^job_id, enqueue_opts}
        assert enqueue_opts[:storage_schema] == "threadline"

        assert job.query_params == %{
                 "from" => "2026-05-01T00:00",
                 "to" => "2026-05-06T23:59",
                 "table" => "ticket_replies",
                 "correlation_id" => "req_ef3"
               }
      end

      test "a queued Timeline export lands on the history with what happened", %{conn: conn} do
        with_test_env(
          :export_queue_adapter,
          Threadline.OperatorSurface.ExportStatusLiveTest.SuccessfulQueueAdapter
        )

        {:ok, view, _html} = live(conn, "/audit/exports?table=ticket_replies")

        {:ok, _view, html} =
          view
          |> element("button", "Queue Timeline export")
          |> render_click()
          |> follow_redirect(conn, "/audit/exports")

        assert html =~ "Export queued. You can follow its status here."
        assert html =~ "Queued"
        refute html =~ "Timeline handoff"
      end

      test "an export that cannot be queued says so and is listed as failed", %{conn: conn} do
        with_test_env(
          :export_queue_adapter,
          Threadline.OperatorSurface.ExportStatusLiveTest.RefusingQueueAdapter
        )

        {:ok, view, _html} = live(conn, "/audit/exports?table=ticket_replies")

        clicked = view |> element("button", "Queue Timeline export") |> render_click()

        assert clicked =~
                 "Export could not be queued. Check the export status, then try again from Timeline."

        assert clicked =~ "Queue Timeline export"

        send(view.pid, :refresh)
        _refreshed_state = :sys.get_state(view.pid)
        html = render(view)

        assert html =~ "Needs attention"
        assert html =~ "Failed"
        refute html =~ "Download export"

        assert [%{status: "failed", started_at: nil, completed_at: nil} = job] =
                 Repo.all(ExportJob, repo_opts())

        assert %DateTime{} = job.expires_at
      end

      @tag :phase268
      test "scoped carried Timeline context cannot create an unscoped background job", %{
        conn: conn
      } do
        Application.put_env(
          :threadline,
          :test_operator_scope,
          {:ok, %{tenant_id: "tenant-b"}}
        )

        on_exit(fn -> Application.put_env(:threadline, :test_operator_scope, true) end)

        {:ok, view, html} = live(conn, "/audit/exports?table=tenant_rows")

        refute html =~ "Queue Timeline export"
        refute html =~ "Timeline search ready to queue"
        refute html =~ "Queue this Timeline search here"
        refute html =~ "Ready to queue"
        assert html =~ "Use scoped download"

        render_click(view, "queue_timeline_export_context", %{})
        assert Repo.all(ExportJob, repo_opts()) == []
      end

      @tag :phase268
      test "export-specific scope cannot create an unscoped background job", %{conn: conn} do
        Application.put_env(
          :threadline,
          :test_allow_exports,
          {:ok, %{tenant_id: "tenant-export-scope"}}
        )

        on_exit(fn -> Application.put_env(:threadline, :test_allow_exports, true) end)

        {:ok, view, html} = live(conn, "/audit/exports?table=tenant_rows")

        refute html =~ "Queue Timeline export"
        refute html =~ "Timeline search ready to queue"
        refute html =~ "Queue this Timeline search here"
        refute html =~ "Ready to queue"
        assert html =~ "Use scoped download"

        render_click(view, "queue_timeline_export_context", %{})
        assert Repo.all(ExportJob, repo_opts()) == []
      end

      @tag :phase268
      test "displays existing jobs for the actor", %{conn: conn, actor_ref: actor_ref} do
        now = DateTime.utc_now() |> DateTime.truncate(:second)

        %ExportJob{}
        |> ExportJob.changeset(%{
          status: "pending",
          query_params: %{"table" => "users"},
          actor_ref: actor_ref,
          started_at: now
        })
        |> Repo.insert!(repo_opts())

        {:ok, _view, html} = live(conn, "/audit/exports")

        refute html =~ "No export jobs</h2>"
        assert html =~ "Queued"
        assert html =~ "users"
        refute html =~ "Preparing download"
      end

      @tag :phase268
      test "does not display jobs for other actors", %{conn: conn} do
        now = DateTime.utc_now() |> DateTime.truncate(:second)

        {:ok, other_actor} = ActorRef.new(:user, "456")

        %ExportJob{}
        |> ExportJob.changeset(%{
          status: "pending",
          query_params: %{"table" => "users"},
          actor_ref: other_actor,
          started_at: now
        })
        |> Repo.insert!(repo_opts())

        {:ok, _view, html} = live(conn, "/audit/exports")

        assert html =~ "No export jobs"
      end

      @tag :phase268
      test "general scope blocks same-actor history before repository reads and refreshes", %{
        conn: conn,
        actor_ref: actor_ref
      } do
        %ExportJob{}
        |> ExportJob.changeset(%{
          status: "pending",
          query_params: %{"table" => "phase268-private-general-scope"},
          actor_ref: actor_ref
        })
        |> Repo.insert!(repo_opts())

        with_test_env(:test_operator_scope, {:ok, false})
        with_test_env(:ecto_repos, [FailingRepo])
        with_test_env(:test_export_jobs_repo_notify_pid, self())

        {:ok, view, html} = live(conn, "/audit/exports")

        assert_scoped_history_unavailable(html)
        refute_receive :phase268_export_jobs_read, 0
        socket = :sys.get_state(view.pid).socket
        refute is_reference(socket.assigns[:threadline_export_status_timer_ref])

        render_click(view, "refresh_jobs", %{})
        send(view.pid, :refresh)
        _refreshed_state = :sys.get_state(view.pid)
        assert_scoped_history_unavailable(render(view))
        refute_receive :phase268_export_jobs_read, 0
      end

      @tag :phase268
      test "export-specific false scope blocks same-actor history before repository reads", %{
        conn: conn,
        actor_ref: actor_ref
      } do
        %ExportJob{}
        |> ExportJob.changeset(%{
          status: "pending",
          query_params: %{"table" => "phase268-private-export-scope"},
          actor_ref: actor_ref
        })
        |> Repo.insert!(repo_opts())

        with_test_env(:test_allow_exports, {:ok, false})
        with_test_env(:ecto_repos, [FailingRepo])
        with_test_env(:test_export_jobs_repo_notify_pid, self())

        {:ok, view, html} = live(conn, "/audit/exports")

        assert_scoped_history_unavailable(html)
        refute_receive :phase268_export_jobs_read, 0

        render_click(view, "refresh_jobs", %{})
        send(view.pid, :refresh)
        _refreshed_state = :sys.get_state(view.pid)
        assert_scoped_history_unavailable(render(view))
        refute_receive :phase268_export_jobs_read, 0
      end

      @tag :phase268
      test "source contract checks scope before repository resolution and history query" do
        source = File.read!("lib/threadline/operator_surface/live/export_status_live.ex")

        [_, tail] = String.split(source, "defp fetch_jobs(socket) do", parts: 2)
        [fetch_jobs, _] = String.split(tail, "\n    defp schedule_refresh", parts: 2)

        scope_position = source_position(fetch_jobs, "scoped_session?(socket)")
        repo_position = source_position(fetch_jobs, "resolve_repo(socket)")
        query_position = source_position(fetch_jobs, "repo.all(storage_opts(socket))")

        assert is_integer(scope_position)
        assert is_integer(repo_position)
        assert is_integer(query_position)
        assert scope_position < repo_position
        assert scope_position < query_position
      end

      @tag :phase267
      test "ready history keeps its download without a repeated global summary", %{
        conn: conn,
        actor_ref: actor_ref
      } do
        now = DateTime.utc_now() |> DateTime.truncate(:second)

        job =
          %ExportJob{}
          |> ExportJob.changeset(%{
            status: "completed",
            query_params: %{"table" => "users"},
            actor_ref: actor_ref,
            started_at: now,
            completed_at: now,
            file_path: "users-export.csv",
            expires_at: DateTime.add(now, 600, :second)
          })
          |> Repo.insert!(repo_opts())

        {:ok, _view, html} = live(conn, "/audit/exports")

        assert html =~ "Completed"
        assert html =~ "Ready to download"
        assert html =~ "Download export"
        refute html =~ ~s|aria-label="Export workflow summary"|
        refute html =~ "Completed exports are ready"
        refute html =~ "No downloads ready"
        assert html =~ "Requested"
        assert html =~ "Search recent exports"
        assert html =~ "/audit/exports?job=#{job.id}"
        refute html =~ "View in Timeline"
        assert html =~ "datetime="
        assert html =~ "/audit/exports/download/#{job.id}"

        {:ok, _detail, detail} = live(conn, "/audit/exports?job=#{job.id}")
        assert detail =~ ~s(aria-label="Breadcrumb")
        assert detail =~ ~s(href="/audit/exports")
        assert detail =~ "Timeline export for users"
        assert detail =~ "Export details"
        assert detail =~ "Download export"
        assert detail =~ "Expires"
        assert detail =~ "View in Timeline"

        {:ok, other_actor} = ActorRef.new(:user, "another-export-owner")

        foreign_job =
          %ExportJob{}
          |> ExportJob.changeset(%{
            status: "pending",
            actor_ref: other_actor,
            query_params: %{"table" => "private_table"}
          })
          |> Repo.insert!(repo_opts())

        for id <- [foreign_job.id, "invalid-id"] do
          {:ok, _missing, unavailable} = live(conn, "/audit/exports?job=#{id}")
          assert unavailable =~ "Export unavailable"
          assert unavailable =~ "Choose another export from the list."
          refute unavailable =~ "private_table"
          refute unavailable =~ "Download export"
        end

        assert [download_link] =
                 Regex.run(
                   ~r/<a\b[^>]*href="\/audit\/exports\/download\/#{job.id}"[^>]*>.*?Download export.*?<\/a>/s,
                   html
                 )

        assert download_link =~ ~s|target="_blank"|
        assert download_link =~ ~s|rel="noopener"|
        refute download_link =~ ~r/\binert(?:\s|=|>)/i
        refute download_link =~ "aria-disabled"
        refute download_link =~ ~s(tabindex="-1")
        refute download_link =~ "data-tl-mutating"
      end

      @tag :phase267
      test "completed export without a file stays unavailable without a global summary", %{
        conn: conn,
        actor_ref: actor_ref
      } do
        now = DateTime.utc_now() |> DateTime.truncate(:second)

        %ExportJob{}
        |> ExportJob.changeset(%{
          status: "completed",
          query_params: %{"table" => "missing_file_users"},
          actor_ref: actor_ref,
          started_at: now,
          completed_at: now
        })
        |> Repo.insert!(repo_opts())

        {:ok, _view, html} = live(conn, "/audit/exports")

        assert html =~ "Completed"
        assert html =~ "Unavailable"
        assert html =~ "File unavailable"
        refute html =~ "Download export"
        refute html =~ ~s|aria-label="Export workflow summary"|
        refute html =~ "No downloads ready"
      end

      test "shows status text instead of fake download links for non-ready exports", %{
        conn: conn,
        actor_ref: actor_ref
      } do
        now = DateTime.utc_now() |> DateTime.truncate(:second)

        jobs =
          [
            %{
              status: "pending",
              query_params: %{"table" => "queued_users"},
              actor_ref: actor_ref,
              started_at: now
            },
            %{
              status: "running",
              query_params: %{"table" => "processing_users"},
              actor_ref: actor_ref,
              started_at: now
            },
            %{
              status: "completed",
              query_params: %{"table" => "expired_users"},
              actor_ref: actor_ref,
              started_at: now,
              completed_at: now,
              file_path: "expired-export.csv",
              expires_at: DateTime.add(now, -60, :second)
            },
            %{
              status: "failed",
              query_params: %{"table" => "failed_users"},
              actor_ref: actor_ref,
              started_at: now,
              error_message: "runtime unavailable"
            }
          ]
          |> Enum.map(fn attrs ->
            %ExportJob{}
            |> ExportJob.changeset(attrs)
            |> Repo.insert!(repo_opts())
          end)

        {:ok, _view, html} = live(conn, "/audit/exports")

        assert html =~ "Queued"
        assert html =~ "Processing"
        assert html =~ "Export expired"
        assert html =~ "Failed"
        refute html =~ "Download export"

        for job <- jobs do
          refute html =~ "/audit/exports/download/#{job.id}"
        end
      end

      test "hides the download action for expired completed exports", %{
        conn: conn,
        actor_ref: actor_ref
      } do
        now = DateTime.utc_now() |> DateTime.truncate(:second)

        %ExportJob{}
        |> ExportJob.changeset(%{
          status: "completed",
          query_params: %{"table" => "users"},
          actor_ref: actor_ref,
          started_at: now,
          completed_at: now,
          file_path: "expired-export.csv",
          expires_at: DateTime.add(now, -60, :second)
        })
        |> Repo.insert!(repo_opts())

        {:ok, view, html} = live(conn, "/audit/exports")

        refute html =~ "Download export"
        assert html =~ "Export expired"
        assert has_element?(view, ".tl-job-group__title", "Unavailable")
      end

      test "shows safe failure copy for failed jobs", %{
        conn: conn,
        actor_ref: actor_ref
      } do
        now = DateTime.utc_now() |> DateTime.truncate(:second)

        job =
          %ExportJob{}
          |> ExportJob.changeset(%{
            status: "failed",
            query_params: %{"table" => "users"},
            actor_ref: actor_ref,
            started_at: now,
            error_message:
              "Background export could not start because the built-in export runtime is unavailable."
          })
          |> Repo.insert!(repo_opts())

        {:ok, _view, html} = live(conn, "/audit/exports?job=#{job.id}")

        assert html =~ "Failed"
        assert html =~ "Export details"
        {:ok, _list, list} = live(conn, "/audit/exports")
        assert list =~ "Needs attention"
        refute list =~ "View in Timeline"
        assert html =~ "Export failed."
        assert html =~ "View in Timeline"
        assert html =~ "Return to Timeline to try again with the same filters."
        refute html =~ "built-in export runtime is unavailable"
      end

      test "the details of an export still being prepared offer no download", %{
        conn: conn,
        actor_ref: actor_ref
      } do
        job =
          %ExportJob{}
          |> ExportJob.changeset(%{
            status: "running",
            query_params: %{"table" => "ticket_replies"},
            actor_ref: actor_ref,
            started_at: DateTime.utc_now()
          })
          |> Repo.insert!(repo_opts())

        {:ok, _view, html} = live(conn, "/audit/exports?job=#{job.id}")

        assert html =~ "Export details"
        assert html =~ "Processing"
        refute html =~ "Download export"
        refute html =~ "Expires"
      end

      test "the details of a finished export without its file say so", %{
        conn: conn,
        actor_ref: actor_ref
      } do
        now = DateTime.utc_now()

        job =
          %ExportJob{}
          |> ExportJob.changeset(%{
            status: "completed",
            query_params: %{"table" => "ticket_replies"},
            actor_ref: actor_ref,
            started_at: now,
            completed_at: now,
            expires_at: DateTime.add(now, 7, :day)
          })
          |> Repo.insert!(repo_opts())

        {:ok, _view, html} = live(conn, "/audit/exports?job=#{job.id}")

        assert html =~ "Export details"
        assert html =~ "File unavailable"
        assert html =~ "Expires"
        refute html =~ "Download export"
      end

      test "a support-scoped account is told why Exports has no history", %{conn: conn} do
        with_test_env(:test_operator_scope, {:ok, %{access: :support_read_only}})

        {:ok, _view, html} = live(conn, "/audit/exports")

        assert html =~ "Export job history isn’t available for this scoped view."
        refute html =~ "No export jobs"
        refute html =~ "Download export"
      end

      test "a long correlation id is cut in the middle and kept whole for copying", %{
        conn: conn,
        actor_ref: actor_ref
      } do
        correlation =
          "The first return label expired before the customer could print it. " <>
            "Maya Chen reopened ticket #4521 and requested a replacement from the carrier."

        %ExportJob{}
        |> ExportJob.changeset(%{
          status: "failed",
          query_params: %{"correlation_id" => correlation},
          actor_ref: actor_ref,
          started_at: DateTime.utc_now(),
          error_message: "runtime unavailable"
        })
        |> Repo.insert!(repo_opts())

        {:ok, _view, html} = live(conn, "/audit/exports")

        assert html =~ "Request or job ID"
        assert html =~ "The first retur...om the carrier."
        assert html =~ ~s(data-tl-copy="#{Plug.HTML.html_escape(correlation)}")
      end

      test "failed jobs keep safe recovery copy and reject invalid saved return filters", %{
        conn: conn,
        actor_ref: actor_ref
      } do
        now = DateTime.utc_now() |> DateTime.truncate(:second)

        job =
          %ExportJob{}
          |> ExportJob.changeset(%{
            status: "failed",
            query_params: %{"from" => "not-a-date"},
            actor_ref: actor_ref,
            started_at: now,
            error_message: "invalid datetime: not-a-date"
          })
          |> Repo.insert!(repo_opts())

        {:ok, _view, html} = live(conn, "/audit/exports?job=#{job.id}")

        assert html =~ "Export failed."
        assert html =~ "View in Timeline"
        refute html =~ "invalid datetime: not-a-date"
        assert html =~ ~s|href="/audit/timeline"|
        assert html =~ "View in Timeline"
      end

      @tag :phase267
      test "groups readiness without repeating row recovery guidance in a global summary", %{
        conn: conn,
        actor_ref: actor_ref
      } do
        now = DateTime.utc_now() |> DateTime.truncate(:second)
        long_correlation = "corr-" <> String.duplicate("abc123", 8)

        [
          %{
            status: "completed",
            query_params: %{"table" => "users", "correlation_id" => long_correlation},
            file_path: "ready.csv",
            expires_at: DateTime.add(now, 600, :second),
            started_at: DateTime.add(now, -10, :second),
            completed_at: DateTime.add(now, -5, :second)
          },
          %{
            status: "running",
            query_params: %{"table" => "users"},
            started_at: DateTime.add(now, -20, :second)
          },
          %{
            status: "failed",
            query_params: %{"table" => "users"},
            started_at: DateTime.add(now, -30, :second),
            error_message: "runtime unavailable"
          },
          %{
            status: "completed",
            query_params: %{"table" => "users"},
            file_path: "expired.csv",
            expires_at: DateTime.add(now, -60, :second),
            started_at: DateTime.add(now, -40, :second),
            completed_at: DateTime.add(now, -35, :second)
          },
          %{
            status: "completed",
            query_params: %{"table" => "users"},
            started_at: DateTime.add(now, -50, :second),
            completed_at: DateTime.add(now, -45, :second)
          }
        ]
        |> Enum.each(fn attrs ->
          %ExportJob{}
          |> ExportJob.changeset(Map.put(attrs, :actor_ref, actor_ref))
          |> Repo.insert!(repo_opts())
        end)

        {:ok, _view, html} = live(conn, "/audit/exports")

        assert html =~ "Ready to download"
        assert html =~ "Preparing"
        assert html =~ "Needs attention"
        assert html =~ "Unavailable"
        assert html =~ "Download export"
        assert html =~ "Processing"
        assert html =~ "Export expired"
        assert html =~ "File unavailable"
        refute html =~ ~s|aria-label="Export workflow summary"|
        refute html =~ "Exports are processing"
        refute html =~ "View in Timeline"
        assert html =~ "tl-secondary-ref"
        assert html =~ long_correlation

        # Export filters now render as a kv <dl>: the key is the <dt> and the full
        # value is recoverable via UI.Display.ref (title + data-tl-copy bind the FULL value).
        assert html =~ ~s(aria-label="Export filters")
        refute html =~ "Requested by"
        refute html =~ "View actor activity"
        assert html =~ ~s(Request or job ID</dt>)
        assert html =~ ~s(title="#{long_correlation}")
        assert html =~ ~s(data-tl-copy="#{long_correlation}")

        assert String.contains?(html, "Ready to download") and
                 String.contains?(html, "Preparing") and
                 String.contains?(html, "Needs attention") and
                 String.contains?(html, "Unavailable")
      end

      test "source contract: export status reads and queued writes use resolved storage opts" do
        source = File.read!("lib/threadline/operator_surface/live/export_status_live.ex")

        assert source =~ "@ui_form_policy :formless"
        assert source =~ "defp storage_opts(_socket)"
        assert source =~ "|> repo.all(storage_opts(socket))"
        assert source =~ "storage_schema = StorageSchema.get()"

        assert source =~
                 "|> repo.insert!(StorageSchema.repo_opts(storage_schema: storage_schema))"

        assert source =~ "adapter.enqueue(job.id, storage_schema: storage_schema)"
        assert source =~ "|> repo.update!(storage_opts(socket))"
      end

      test "shows configured-storage jobs and ignores default-storage sentinels", %{
        conn: conn,
        actor_ref: actor_ref
      } do
        ensure_storage_schema!("audit")
        now = DateTime.utc_now() |> DateTime.truncate(:second)

        with_storage_schema("audit", fn ->
          %ExportJob{}
          |> ExportJob.changeset(%{
            status: "completed",
            query_params: %{"table" => "audit_jobs"},
            actor_ref: actor_ref,
            started_at: now,
            completed_at: now,
            file_path: "audit-jobs.csv",
            expires_at: DateTime.add(now, 600, :second)
          })
          |> Repo.insert!(repo_opts("audit"))

          %ExportJob{}
          |> ExportJob.changeset(%{
            status: "completed",
            query_params: %{"table" => "threadline_jobs"},
            actor_ref: actor_ref,
            started_at: now,
            completed_at: now,
            file_path: "threadline-jobs.csv",
            expires_at: DateTime.add(now, 600, :second)
          })
          |> Repo.insert!(repo_opts("threadline"))

          {:ok, _view, html} = live(conn, "/audit/exports")

          assert html =~ "audit_jobs"
          refute html =~ "threadline_jobs"
        end)
      end
    end

    defp mutation_revision(html) do
      case Regex.run(~r/data-tl-mutation-revision="([^"]+)"/, html) do
        [_, revision] -> revision
        _ -> nil
      end
    end

    defp with_test_env(key, value) do
      previous = Application.get_env(:threadline, key)
      Application.put_env(:threadline, key, value)
      on_exit(fn -> restore_test_env(key, previous) end)
    end

    defp restore_test_env(key, nil), do: Application.delete_env(:threadline, key)
    defp restore_test_env(key, value), do: Application.put_env(:threadline, key, value)

    defp assert_scoped_history_unavailable(html) do
      assert html =~ "Export job history isn’t available for this scoped view."
      assert html =~ "Return to Timeline"
      assert html =~ "Download scoped data as CSV, JSON, or NDJSON from Timeline."
      refute html =~ "No export jobs"
      refute html =~ "Refresh export history"
      refute html =~ "Export history could not be loaded"
      refute html =~ "Background export history is unavailable in scoped sessions."
      refute html =~ "phase268-private"
      refute html =~ "Export download"
    end

    defp source_position(source, needle) do
      case :binary.match(source, needle) do
        {position, _length} -> position
        :nomatch -> nil
      end
    end
  end
end
