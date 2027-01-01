if Code.ensure_loaded?(Phoenix.LiveView) do
  defmodule Threadline.OperatorSurface.RetentionHistoryLiveTest.Router do
    use Threadline.OperatorSurfaceTest.Router

    alias Threadline.OperatorSurface.RetentionHistoryLiveTest.Auth

    scope "/" do
      pipe_through(:browser)

      Threadline.OperatorSurface.Router.threadline_operator_surface("/audit",
        adopter_acknowledges_unauthenticated: true,
        actor_fn: &Auth.actor/1,
        policy_authorize_fn: &Auth.authorize/1,
        evidence_authorize_fn: &Auth.evidence/1
      )
    end
  end

  defmodule Threadline.OperatorSurface.RetentionHistoryLiveTest.Auth do
    def actor(_conn), do: %Threadline.Semantics.ActorRef{type: :user, id: "operator-1"}
    def authorize(_mirror), do: Application.get_env(:threadline, :test_allow_policy, true)
    def evidence(_mirror), do: Application.get_env(:threadline, :test_allow_evidence, false)
  end

  defmodule Threadline.OperatorSurface.RetentionHistoryLiveTest.FailingReadRepo do
    def all(_query, _opts), do: raise("private storage detail")
  end

  defmodule Threadline.OperatorSurface.RetentionHistoryLiveTest.FailingPreviewRepo do
    alias Threadline.Test.Repo

    def all(query, opts), do: Repo.all(query, opts)
    def one(_query, _opts), do: raise("private preview database canary")
  end

  # Only the read of saved cleanup results fails; the cleanup log still reads.
  defmodule Threadline.OperatorSurface.RetentionHistoryLiveTest.FailingEvidenceRepo do
    alias Threadline.Test.Repo

    def all(%{from: %{source: {_, Threadline.Governance.EvidenceRecord}}}, _opts),
      do: raise("private evidence storage detail")

    def all(query, opts), do: Repo.all(query, opts)
  end

  defmodule Threadline.OperatorSurface.RetentionHistoryLiveTest.Endpoint do
    use Threadline.OperatorSurfaceTest.Endpoint,
      router: Threadline.OperatorSurface.RetentionHistoryLiveTest.Router
  end

  defmodule Threadline.OperatorSurface.RetentionHistoryLiveTest do
    use Threadline.DataCase, async: false
    import Ecto.Query

    use Threadline.OperatorSurfaceCase,
      endpoint: Threadline.OperatorSurface.RetentionHistoryLiveTest.Endpoint

    import Threadline.OperatorSurface.RefCopyContract

    alias Threadline.Governance.{EvidenceRecord, RetentionRun}
    alias Threadline.OperatorSurface.Live.RetentionHistoryLive
    alias Threadline.Retention.Pruner
    alias Threadline.Semantics.AuditAction
    alias Threadline.Test.Txid

    @worker_supervisor Threadline.OperatorSurface.RetentionHistoryLiveTest.WorkerSupervisor
    @pruner_lock_key :erlang.phash2("threadline_retention_pruner")
    @estimate_unavailable "The deletion estimate isn’t available. Estimate again, or contact your administrator if it keeps failing."

    defp live_retention(conn) do
      {:ok, view, _initial_html} = live(conn, "/audit/policy/retention")
      {:ok, view, render(view)}
    end

    # Estimating and confirming a cleanup happens on its own screen.
    defp live_start(conn) do
      {:ok, view, _initial_html} = live(conn, "/audit/policy/retention/new")
      {:ok, view, render(view)}
    end

    defp start_application_supervisor! do
      retention = Application.get_env(:threadline, :retention, [])

      opts =
        [repo: Threadline.Test.Repo]
        |> Keyword.merge(Keyword.take(retention, [:interval_ms, :sleep_ms]))

      start_supervised!({Task.Supervisor, name: @worker_supervisor})
      pruner = start_supervised!({Threadline.Retention.Pruner, opts})

      # Match Task.start's unlinked caller contract while giving ExUnit ownership
      # of workers that may still be purging when this test ends. The interval
      # is 24 h (setup), so no scheduled run can start before this seam is set.
      :sys.replace_state(pruner, fn state ->
        %{state | task_start: &Task.Supervisor.start_child(@worker_supervisor, &1)}
      end)

      pruner
    end

    setup_all do
      original_interval = Application.get_env(:threadline, :retention_poll_ms)
      Application.put_env(:threadline, :retention_poll_ms, 5_000)

      on_exit(fn ->
        if original_interval do
          Application.put_env(:threadline, :retention_poll_ms, original_interval)
        else
          Application.delete_env(:threadline, :retention_poll_ms)
        end
      end)

      start_endpoint!(@endpoint)
      Application.put_env(:threadline, :test_allow_policy, true)

      :ok
    end

    setup do
      stop_named_process!(Pruner)
      Repo.delete_all(RetentionRun, repo_opts())

      # on_exit runs after ExUnit has stopped the test-owned Pruner and its workers,
      # so a killed worker's queued or running run cannot outlive the test.
      on_exit(fn -> Repo.delete_all(RetentionRun, repo_opts()) end)

      original_retention = Application.get_env(:threadline, :retention)

      Application.put_env(
        :threadline,
        :retention,
        (original_retention || [])
        |> Keyword.put(:enabled, true)
        |> Keyword.put(:interval_ms, :timer.hours(24))
        |> Keyword.put(:sleep_ms, 0)
      )

      on_exit(fn ->
        if original_retention do
          Application.put_env(:threadline, :retention, original_retention)
        else
          Application.delete_env(:threadline, :retention)
        end
      end)

      start_application_supervisor!()

      {:ok, conn: build_conn()}
    end

    describe "retention history live view" do
      test "confirming while a cleanup is already running says no new one was started", %{
        conn: conn
      } do
        {:ok, view, _html} = live_start(conn)
        render_click(view, "preview_retention", %{})
        render_async(view)
        render_click(view, "open_prune_modal", %{})

        Repo.insert!(
          %RetentionRun{status: "running", started_at: DateTime.utc_now()},
          repo_opts()
        )

        {:ok, _history, html} =
          view
          |> form("form[phx-submit=prune_now]")
          |> render_submit(%{confirm: "default"})
          |> follow_redirect(conn)

        assert html =~ "A cleanup is already running, so no new one was started."
        refute html =~ "Cleanup request accepted"
        assert Repo.aggregate(RetentionRun, :count, :id, repo_opts()) == 1
      end

      test "Phase252 matching preview confirms against the same worker target", %{conn: conn} do
        {:ok, view, _html} = live_start(conn)
        actions = Repo.aggregate(AuditAction, :count, :id, repo_opts())
        render_click(view, "preview_retention", %{})
        html = render_async(view)
        assert html =~ ~s(data-testid="retention-preview")
        refute html =~ "Empty transactions"
        refute html =~ "Refresh estimate"
        assert Repo.aggregate(AuditAction, :count, :id, repo_opts()) == actions
        assert Repo.aggregate(RetentionRun, :count, :id, repo_opts()) == 0
        {:ok, target} = Pruner.target_snapshot()
        render_click(view, "open_prune_modal", %{})

        {:ok, _history, html} =
          view
          |> form("form[phx-submit=prune_now]")
          |> render_submit(%{confirm: "default"})
          |> follow_redirect(conn)

        assert html =~ "Cleanup request accepted. Follow its status here."
        assert Repo.aggregate(AuditAction, :count, :id, repo_opts()) == actions + 1
        assert_eventually(fn -> Repo.aggregate(RetentionRun, :count, :id, repo_opts()) > 0 end)
        assert {:ok, ^target} = Pruner.target_snapshot()
      end

      test "Phase252 acceptance timeout stays uncertain because the original worker may accept later",
           %{conn: conn} do
        {:ok, view, _} = live_start(conn)
        open_prune_modal(view)
        pruner = Process.whereis(Pruner)
        actions = Repo.aggregate(AuditAction, :count, :id, repo_opts())
        handler = {__MODULE__, make_ref()}

        :ok =
          :telemetry.attach(
            handler,
            Repo.config()[:telemetry_prefix] ++ [:query],
            fn _, _, metadata, {owner, pid} ->
              if String.starts_with?(metadata.query, "INSERT INTO") and
                   String.contains?(metadata.query, "audit_actions") do
                :ok = :sys.suspend(pid)
                send(owner, :phase252_acceptance_paused_after_audit)
              end
            end,
            {self(), pruner}
          )

        on_exit(fn -> :telemetry.detach(handler) end)

        try do
          html = render_submit(form(view, "form[phx-submit=prune_now]"), %{confirm: "default"})
          assert_receive :phase252_acceptance_paused_after_audit
          assert Repo.aggregate(AuditAction, :count, :id, repo_opts()) == actions + 1
          assert Repo.aggregate(RetentionRun, :count, :id, repo_opts()) == 0

          assert html =~
                   "The cleanup request couldn’t be confirmed. It may still be queued. Refresh the history before you start another."

          refute html =~ "The cleanup couldn’t be queued."
          assert html =~ "Estimate deletions"
          assert :sys.get_state(view.pid).socket.assigns.preview == nil
        after
          :telemetry.detach(handler)
          :sys.resume(pruner)
        end

        assert_eventually(fn ->
          Enum.any?(Repo.all(RetentionRun, repo_opts()), &(&1.status in ["completed", "failed"]))
        end)
      end

      test "Phase252 direct confirmation and modal events cannot establish a preview", %{
        conn: conn
      } do
        {:ok, view, _} = live_retention(conn)
        actions = Repo.aggregate(AuditAction, :count, :id, repo_opts())

        for token <- ["default", "not-default", ""] do
          html =
            render_click(view, "prune_now", %{
              "confirm" => token,
              "preview" => %{"deleted_changes" => 999}
            })

          refute html =~ "Estimated audit changes to delete"
          refute html =~ "phx-submit=\"prune_now\""
          html = render_click(view, "open_prune_modal", %{})
          refute html =~ "Estimated audit changes to delete"
          refute html =~ "phx-submit=\"prune_now\""
        end

        assert Repo.aggregate(AuditAction, :count, :id, repo_opts()) == actions
        assert Repo.aggregate(RetentionRun, :count, :id, repo_opts()) == 0
      end

      for {mode, count} <- [{:revoke, 1}, {:revoke, 2}, {:cancel, 1}, {:restart, 2}, {:policy, 1}] do
        test "Phase252 #{mode} during preview count #{count} withholds all results", %{
          conn: conn
        } do
          {:ok, view, _} = live_start(conn)
          # The start screen estimates on open; let that finish so this test
          # controls the preview it blocks below.
          render_async(view)
          actions = Repo.aggregate(AuditAction, :count, :id, repo_opts())
          handler = {__MODULE__, make_ref()}

          :ok =
            :telemetry.attach(
              handler,
              Repo.config()[:telemetry_prefix] ++ [:query],
              fn _, _, metadata, {parent, stop_at, key} ->
                if String.starts_with?(metadata.query, "SELECT count(") and
                     String.contains?(metadata.query, "audit_changes") do
                  count = Process.get(key, 0) + 1
                  Process.put(key, count)

                  if count == stop_at do
                    send(parent, {:preview_read_blocked, self()})

                    receive do
                      :continue_preview -> :ok
                    after
                      5_000 -> raise "test did not release preview query"
                    end
                  end
                end
              end,
              {self(), unquote(count), handler}
            )

          on_exit(fn ->
            :telemetry.detach(handler)
            Application.put_env(:threadline, :test_allow_policy, true)
          end)

          render_click(view, "preview_retention", %{})
          assert_receive {:preview_read_blocked, reader}, 2_000

          case unquote(mode) do
            :revoke ->
              Application.put_env(:threadline, :test_allow_policy, false)

            :cancel ->
              render_click(view, "close_prune_modal", %{})

            :restart ->
              stop_supervised!(Pruner)
              start_supervised!({Pruner, repo: Repo, interval_ms: :timer.hours(24), sleep_ms: 0})

            :policy ->
              Application.put_env(
                :threadline,
                :retention,
                Keyword.put(
                  Application.fetch_env!(:threadline, :retention),
                  :delete_empty_transactions,
                  false
                )
              )
          end

          send(reader, :continue_preview)
          html = render_async(view)

          if unquote(mode) == :cancel do
            refute html =~ "The deletion estimate isn’t available."
          else
            assert html =~ @estimate_unavailable
          end

          refute html =~ "Estimated audit changes to delete"
          refute html =~ "Preview generated at"
          refute html =~ "Start the cleanup"
          refute html =~ "phx-submit=\"prune_now\""
          assert :sys.get_state(view.pid).socket.assigns.preview == nil
          assert Repo.aggregate(AuditAction, :count, :id, repo_opts()) == actions
          assert Repo.aggregate(RetentionRun, :count, :id, repo_opts()) == 0
        end
      end

      test "Phase252 changed mounted target invalidates successful preview",
           %{conn: conn} do
        {:ok, view, _} = live_start(conn)
        render_click(view, "preview_retention", %{})
        assert render_async(view) =~ ~s(data-testid="retention-preview")

        :sys.replace_state(view.pid, fn state ->
          put_in(state.socket.assigns.threadline_repo, __MODULE__.WrongRepo)
        end)

        html = render_click(view, "open_prune_modal", %{})
        assert html =~ @estimate_unavailable
        refute html =~ "Estimated audit changes to delete"
        refute html =~ "phx-submit=\"prune_now\""
        assert Repo.aggregate(RetentionRun, :count, :id, repo_opts()) == 0
      end

      test "Phase252 cancel clears the successful zero preview and direct submit remains refused",
           %{conn: conn} do
        {:ok, view, _} = live_start(conn)
        render_click(view, "preview_retention", %{})
        html = render_async(view)
        assert html =~ ~s(data-testid="retention-preview")
        render_click(view, "open_prune_modal", %{})
        render_click(view, "close_prune_modal", %{})
        html = render_click(view, "prune_now", %{"confirm" => "default"})
        refute html =~ "Estimated audit changes to delete"
        assert :sys.get_state(view.pid).socket.assigns.preview == nil
        assert Repo.aggregate(RetentionRun, :count, :id, repo_opts()) == 0
      end

      test "Phase252 a replacement worker cannot inherit a successful preview", %{conn: conn} do
        {:ok, view, _} = live_start(conn)
        render_click(view, "preview_retention", %{})
        assert render_async(view) =~ ~s(data-testid="retention-preview")
        actions = Repo.aggregate(AuditAction, :count, :id, repo_opts())
        old = Process.whereis(Pruner)
        stop_supervised!(Pruner)

        replacement =
          start_supervised!({Pruner, repo: Repo, interval_ms: :timer.hours(24), sleep_ms: 0})

        assert replacement != old
        html = render_click(view, "prune_now", %{"confirm" => "default"})
        assert html =~ "The cleanup couldn’t be queued. Refresh the history and try again."
        refute html =~ "Estimated audit changes to delete"
        refute html =~ "phx-submit=\"prune_now\""
        assert Repo.aggregate(AuditAction, :count, :id, repo_opts()) == actions
        assert Repo.aggregate(RetentionRun, :count, :id, repo_opts()) == 0
      end

      test "Phase252 failed count reveals neither partial result nor database detail", %{
        conn: conn
      } do
        {:ok, view, _} = live_start(conn)
        repo = Threadline.OperatorSurface.RetentionHistoryLiveTest.FailingPreviewRepo
        :sys.replace_state(Process.whereis(Pruner), fn state -> %{state | repo: repo} end)

        :sys.replace_state(view.pid, fn state ->
          put_in(state.socket.assigns.threadline_repo, repo)
        end)

        render_click(view, "preview_retention", %{})
        html = render_async(view)
        assert html =~ @estimate_unavailable
        assert html =~ "The deletion estimate isn’t available."
        assert has_element?(view, "button", "Estimate deletions")
        refute html =~ "private preview database canary"
        refute html =~ "Estimated audit changes to delete"
        refute html =~ "Start the cleanup"
        assert :sys.get_state(view.pid).socket.assigns.preview == nil
        assert Repo.aggregate(RetentionRun, :count, :id, repo_opts()) == 0
      end

      test "Phase252 disabled cleanup is not presented as zero eligible transactions", %{
        conn: conn
      } do
        Application.put_env(
          :threadline,
          :retention,
          Keyword.put(
            Application.fetch_env!(:threadline, :retention),
            :delete_empty_transactions,
            false
          )
        )

        {:ok, view, _} = live_start(conn)
        render_click(view, "preview_retention", %{})
        html = render_async(view)

        refute html =~ "Empty transactions"
        assert has_element?(view, "[data-testid=retention-preview]", "Nothing to delete")
        refute has_element?(view, "button", "Start the cleanup")
        refute has_element?(view, "button", "Estimate deletions")
        refute html =~ "phx-submit=\"prune_now\""
        assert Repo.aggregate(RetentionRun, :count, :id, repo_opts()) == 0
      end

      test "Phase252 policy changes invalidate a ready preview before any audit", %{conn: conn} do
        {:ok, view, _} = live_start(conn)
        render_click(view, "preview_retention", %{})
        assert render_async(view) =~ ~s(data-testid="retention-preview")
        actions = Repo.aggregate(AuditAction, :count, :id, repo_opts())

        Application.put_env(
          :threadline,
          :retention,
          Keyword.put(
            Application.fetch_env!(:threadline, :retention),
            :delete_empty_transactions,
            false
          )
        )

        html = render_click(view, "prune_now", %{"confirm" => "default"})
        refute html =~ "Estimated audit changes to delete"
        assert :sys.get_state(view.pid).socket.assigns.preview == nil
        assert Repo.aggregate(AuditAction, :count, :id, repo_opts()) == actions
        assert Repo.aggregate(RetentionRun, :count, :id, repo_opts()) == 0
      end

      test "Phase252 missing run measurements remain distinct from recorded zero", %{conn: conn} do
        missing = Repo.insert!(%RetentionRun{status: "failed"}, repo_opts())

        {:ok, view, _} = live_retention(conn)

        zero =
          Repo.insert!(
            %RetentionRun{status: "completed", deleted_count: 0, duration_ms: 0},
            repo_opts()
          )

        render_click(view, "refresh_runs", %{})

        assert has_element?(
                 view,
                 "#runs-#{zero.id} td[data-label='Rows deleted']",
                 "0"
               )

        assert has_element?(
                 view,
                 "#runs-#{missing.id} td[data-label='Rows deleted']",
                 "Not recorded"
               )

        assert has_element?(
                 view,
                 "#runs-#{missing.id} td[data-label='Status']",
                 "Couldn’t finish: error while deleting."
               )

        refute has_element?(
                 view,
                 "#runs-#{missing.id} td[data-label='Status']",
                 "0 rows were deleted"
               )

        assert has_element?(view, "#runs-#{zero.id} td[data-label='Rows deleted']", "0")

        assert has_element?(
                 view,
                 "#runs-#{missing.id} td[data-label='Started']",
                 "No start time recorded"
               )

        assert has_element?(
                 view,
                 "#runs-#{zero.id} td[data-label='Started']",
                 "No start time recorded"
               )
      end

      test "renders unsupported state when policy access is disabled", %{conn: conn} do
        Application.put_env(:threadline, :test_allow_policy, false)
        on_exit(fn -> Application.put_env(:threadline, :test_allow_policy, true) end)

        {:ok, _view, html} = live_retention(conn)
        assert html =~ "Audit cleanup isn’t turned on"
        assert html =~ "Your app hasn’t enabled Audit cleanup"
        assert html =~ "mix threadline.retention.purge --dry-run"
        refute html =~ "Permanently delete"
      end

      test "shows empty state when no runs exist", %{conn: conn} do
        {:ok, _view, html} = live_retention(conn)
        assert html =~ "Audit cleanup"
        assert html =~ "Settings"
        assert html =~ "Keeps history for"
        assert html =~ "Automatic cleanup"
        assert html =~ "No cleanups recorded"

        assert html =~
                 "Scheduled and manually started cleanups will appear here."

        assert html =~ "Start a cleanup"
        refute html =~ "Estimate deletions"
        refute html =~ "phx-click=\"open_prune_modal\""

        # The destructive prune is now a server-enforced T3 type-to-confirm flow
        # (D-21): the client-only data-confirm is gone, and the modal form is
        # mounted only after the operator opens the destructive action.
        refute html =~ "data-confirm"
        refute html =~ "phx-submit=\"prune_now\""
      end

      test "a successful persisted read advances the mutation freshness marker", %{conn: conn} do
        {:ok, view, initial_html} = live_retention(conn)
        initial_revision = mutation_revision(initial_html)

        send(view.pid, :refresh)

        assert_eventually(fn ->
          revision = mutation_revision(render(view))
          is_binary(revision) and revision != initial_revision
        end)
      end

      test "a failed history read stays distinct from empty and offers refresh", %{conn: conn} do
        {:ok, view, _html} = live_retention(conn)

        :sys.replace_state(view.pid, fn state ->
          update_in(state.socket.assigns, fn assigns ->
            Map.put(assigns, :threadline_repo, FailingReadRepo)
          end)
        end)

        send(view.pid, :refresh)

        assert_eventually(fn ->
          html = render(view)

          html =~ "Cleanup history could not be loaded" and
            html =~ "Refresh cleanup history" and not (html =~ "No cleanups recorded")
        end)

        html = render(view)
        assert html =~ "Cleanup history could not be loaded"
        assert html =~ "Refresh cleanup history"
        assert html =~ "Refresh to try again."
        refute html =~ "Refresh to check the saved results."
      end

      test "the history says it is loading until the cleanups are read", %{conn: conn} do
        {:ok, _view, html} = live(conn, "/audit/policy/retention")

        assert html =~ "Loading cleanup history…"
        refute html =~ "No cleanups recorded"
      end

      test "the start screen says it is estimating before the count arrives", %{conn: conn} do
        {:ok, view, html} = live(conn, "/audit/policy/retention/new")

        assert html =~ "Estimating deletions…"
        assert render_async(view) =~ ~s(data-testid="retention-preview")
      end

      test "the start screen shows the count and offers to start the cleanup", %{conn: conn} do
        long_ago = ~U[2001-06-01 00:00:00.000000Z]

        transaction =
          Repo.insert!(
            %Threadline.Capture.AuditTransaction{txid: Txid.next(), occurred_at: long_ago},
            repo_opts()
          )

        Repo.insert!(
          %Threadline.Capture.AuditChange{
            transaction_id: transaction.id,
            table_schema: "public",
            table_name: "tickets",
            table_pk: %{"id" => Ecto.UUID.generate()},
            op: "insert",
            captured_at: long_ago,
            data_after: %{"n" => 1}
          },
          repo_opts()
        )

        {:ok, view, _html} = live_start(conn)
        html = render_async(view)

        assert html =~ "Estimated audit changes to delete: <strong>1</strong>"
        assert has_element?(view, "button", "Start the cleanup")
      end

      test "a failed read of saved results says so and keeps the cleanup log", %{conn: conn} do
        Application.put_env(:threadline, :test_allow_evidence, true)
        on_exit(fn -> Application.put_env(:threadline, :test_allow_evidence, false) end)

        Repo.insert!(
          %RetentionRun{status: "completed", deleted_count: 3, started_at: DateTime.utc_now()},
          repo_opts()
        )

        {:ok, view, _html} = live_retention(conn)

        :sys.replace_state(view.pid, fn state ->
          put_in(
            state.socket.assigns.threadline_repo,
            Threadline.OperatorSurface.RetentionHistoryLiveTest.FailingEvidenceRepo
          )
        end)

        html = render_click(view, "refresh_runs", %{})

        assert html =~ "Cleanup results could not be loaded"
        assert html =~ "Refresh to try again."
        assert has_element?(view, "td[data-label='Rows deleted']", "3")
        refute html =~ "private evidence storage detail"
      end

      test "the largest count and a long account ID show in full", %{conn: conn} do
        account =
          "req_4521_carrier_return_label_regenerate_fr_CA_c786935f20e84a2d8cf5bd62be498113"

        Repo.insert!(
          %RetentionRun{
            status: "completed",
            deleted_count: 2_147_483_647,
            started_at: DateTime.utc_now(),
            origin: "manual",
            actor_ref: %Threadline.Semantics.ActorRef{type: :service_account, id: account}
          },
          repo_opts()
        )

        {:ok, view, _html} = live_retention(conn)

        assert has_element?(
                 view,
                 "td[data-label='Started by']",
                 "service_account/req_4521_carrier_return_label_regenerate_fr_CA_c786935f20e84a2d8cf5bd62be498113"
               )

        assert has_element?(view, "td[data-label='Rows deleted']", "2147483647")
      end

      test "displays existing retention runs in a table", %{conn: conn} do
        # Insert a run
        now = DateTime.utc_now() |> DateTime.truncate(:second)

        %RetentionRun{}
        |> RetentionRun.changeset(%{
          status: "completed",
          deleted_count: 100,
          duration_ms: 1500,
          started_at: DateTime.add(now, -10, :second),
          completed_at: now
        })
        |> Repo.insert!(repo_opts())

        {:ok, _view, html} = live_retention(conn)

        refute html =~ "No Retention History"
        assert html =~ "completed"
        assert html =~ "100"
        # Or formatted, depending on implementation
        refute html =~ "1500ms"
      end

      test "shows cleanup outcomes without a duplicate summary",
           %{
             conn: conn
           } do
        now = DateTime.utc_now() |> DateTime.truncate(:second)

        %RetentionRun{}
        |> RetentionRun.changeset(%{
          status: "completed",
          deleted_count: 100,
          duration_ms: 1500,
          started_at: DateTime.add(now, -10, :second),
          completed_at: now
        })
        |> Repo.insert!(repo_opts())

        {:ok, _view, html} = live_retention(conn)

        assert html =~ "Recent cleanups"
        assert html =~ "Completed"
        refute html =~ ~s|aria-label="Audit cleanup summary"|
        # Density (196-06): the banner restatement of the destructive warning is gone;
        # the type-to-confirm modal owns that copy at the point of action.
        refute html =~ "Pruning permanently deletes older audit records by policy"
        refute html =~ "tl-trust-rail"
      end

      test "shows a completed cleanup in history", %{conn: conn} do
        now = DateTime.utc_now() |> DateTime.truncate(:second)

        %RetentionRun{}
        |> RetentionRun.changeset(%{
          status: "completed",
          deleted_count: 42,
          duration_ms: 500,
          started_at: DateTime.add(now, -5, :second),
          completed_at: now
        })
        |> Repo.insert!(repo_opts())

        {:ok, _view, html} = live_retention(conn)

        assert html =~ "Completed"
        refute html =~ "retention window is healthy"
        refute html =~ "Latest run succeeded"
        refute html =~ "Review the latest status and failure count"
        refute html =~ "Audit cleanup destructive action"
      end

      test "shows a failed cleanup in history", %{conn: conn} do
        now = DateTime.utc_now() |> DateTime.truncate(:second)

        %RetentionRun{}
        |> RetentionRun.changeset(%{
          status: "failed",
          started_at: DateTime.add(now, -5, :second)
        })
        |> Repo.insert!(repo_opts())

        {:ok, _view, html} = live_retention(conn)

        assert html =~ "Failed"
        refute html =~ "Review the latest status and failure count"
        refute html =~ "Latest run succeeded"
        refute html =~ "Audit cleanup destructive action"
      end

      test "Phase252 active and failed checkpoint counts are not final outcomes", %{conn: conn} do
        rows =
          for {status, count} <- [
                {"queued", 0},
                {"running", 3},
                {"failed", 0},
                {"failed", 1},
                {"failed", 7}
              ] do
            Repo.insert!(%RetentionRun{status: status, deleted_count: count}, repo_opts())
          end

        {:ok, view, _} = live_retention(conn)

        assert has_element?(
                 view,
                 "#runs-#{Enum.at(rows, 0).id} td[data-label='Rows deleted']",
                 "Not started"
               )

        assert has_element?(
                 view,
                 "#runs-#{Enum.at(rows, 1).id} td[data-label='Rows deleted']",
                 "3 recorded so far"
               )

        for {run, count} <- Enum.zip(Enum.drop(rows, 2), [0, 1, 7]) do
          assert has_element?(
                   view,
                   "#runs-#{run.id} td[data-label='Rows deleted']",
                   if(count == 0, do: "0", else: "#{count} before it stopped")
                 )

          assert has_element?(
                   view,
                   "#runs-#{run.id} td[data-label='Status']",
                   "Couldn’t finish: error while deleting."
                 )
        end
      end

      test "shows partial deletion with a safe category and never renders raw failure detail", %{
        conn: conn
      } do
        now = DateTime.utc_now() |> DateTime.truncate(:second)

        %RetentionRun{}
        |> RetentionRun.changeset(%{
          status: "failed",
          deleted_count: 1,
          duration_ms: 250,
          error_message: "injected database detail: secret host and query",
          started_at: DateTime.add(now, -5, :second),
          completed_at: now
        })
        |> Repo.insert!(repo_opts())

        {:ok, _view, html} = live_retention(conn)

        assert html =~ "Couldn’t finish: error while deleting."
        assert html =~ "1 before it stopped"

        refute html =~ "secret host"
        refute html =~ "injected database detail"
      end

      test "Permanently delete CTA triggers the supervised runtime path", %{conn: conn} do
        {:ok, view, _html} = live_start(conn)

        # The screen estimates on open; the CTA opens the T3 confirm modal and the
        # actual prune is the type-to-confirm form submission (server-enforced, D-21).
        assert render_async(view) =~ ~s(data-testid="retention-preview")

        # ensure no active runs initially
        assert Repo.aggregate(RetentionRun, :count, repo_opts()) == 0
        assert Pruner.started?()

        # Type the canonical policy name and submit the server-enforced form.
        modal_html = open_prune_modal(view)
        assert modal_html =~ "audit history across all tenants in this audit store"
        assert modal_html =~ "older than the policy cutoff"
        assert modal_html =~ "across all tenants in this audit store"

        {:ok, history, history_html} =
          view
          |> form("form[phx-submit=prune_now]")
          |> render_submit(%{confirm: "default"})
          |> follow_redirect(conn)

        assert history_html =~ "Cleanup request accepted. Follow its status here."
        view = history

        assert render(view) =~ "Cleanup request accepted. Follow its status here."

        assert_eventually(fn ->
          Repo.aggregate(RetentionRun, :count, repo_opts()) > 0
        end)
      end

      test "locks destructive flow labels, consequence copy, and modal focus affordances", %{
        conn: conn
      } do
        {:ok, view, html} = live_start(conn)

        assert html =~ "Audit cleanup"
        assert render_async(view) =~ ~s(data-testid="retention-preview")

        modal_html = open_prune_modal(view)

        assert modal_html =~ "Permanently delete old audit history?"

        assert modal_html =~
                 "It permanently deletes audit changes older than the policy cutoff"

        assert modal_html =~ "This action cannot be undone."
        assert modal_html =~ "Type the policy name “<code>default</code>” to confirm"
        assert modal_html =~ "Keep audit data"
        assert modal_html =~ "Permanently delete"
        assert modal_html =~ ~s|role="dialog"|
        assert modal_html =~ ~s|aria-modal="true"|
        assert modal_html =~ "data-tl-initial-focus"
        assert modal_html =~ "data-tl-mutating"
      end

      test "renders only the page-level destructive retention prune entry", %{conn: conn} do
        now = DateTime.utc_now() |> DateTime.truncate(:second)

        %RetentionRun{}
        |> RetentionRun.changeset(%{
          status: "completed",
          deleted_count: 3,
          duration_ms: 80,
          started_at: DateTime.add(now, -5, :second),
          completed_at: now
        })
        |> Repo.insert!(repo_opts())

        {:ok, _view, html} = live_retention(conn)
        assert occurrences(html, "Start a cleanup") == 1
        refute html =~ "Estimate deletions"

        {:ok, start_view, start_html} = live_start(conn)
        assert start_html =~ "for all tenants"
        assert render_async(start_view) =~ ~s(data-testid="retention-preview")
      end

      test "no bulk multi-select / select-all-over-destructive control exists (D-19)", %{
        conn: conn
      } do
        now = DateTime.utc_now() |> DateTime.truncate(:second)

        %RetentionRun{}
        |> RetentionRun.changeset(%{
          status: "completed",
          deleted_count: 3,
          duration_ms: 80,
          started_at: DateTime.add(now, -5, :second),
          completed_at: now
        })
        |> Repo.insert!(repo_opts())

        {:ok, _view, html} = live_retention(conn)

        refute html =~ ~s(type="checkbox"),
               "no per-row/select-all checkbox over the destructive prune (D-19)"

        refute html =~ "select-all"
        refute html =~ "select_all"
      end

      test "mount, refresh, and termination keep exactly one owned timer", %{conn: conn} do
        {:ok, view, _html} = live_retention(conn)

        mounted_socket = :sys.get_state(view.pid).socket
        mounted_ref = mounted_socket.assigns.threadline_retention_timer_ref
        assert is_reference(mounted_ref)
        assert is_integer(Process.read_timer(mounted_ref))

        send(view.pid, :refresh)

        refreshed_socket = :sys.get_state(view.pid).socket
        refreshed_ref = refreshed_socket.assigns.threadline_retention_timer_ref
        assert is_reference(refreshed_ref)
        refute refreshed_ref == mounted_ref
        assert Process.read_timer(mounted_ref) == false
        assert is_integer(Process.read_timer(refreshed_ref))

        assert render(view) =~ "Start a cleanup"

        assert :ok =
                 RetentionHistoryLive.terminate(
                   :normal,
                   refreshed_socket
                 )

        assert Process.read_timer(refreshed_ref) == false
      end

      test "history shows the completed and failed cleanups separately", %{conn: conn} do
        now = DateTime.utc_now() |> DateTime.truncate(:second)

        completed =
          %RetentionRun{}
          |> RetentionRun.changeset(%{
            status: "completed",
            deleted_count: 10,
            duration_ms: 250,
            started_at: DateTime.add(now, -120, :second),
            completed_at: DateTime.add(now, -110, :second)
          })
          |> Repo.insert!(repo_opts())

        failed =
          %RetentionRun{}
          |> RetentionRun.changeset(%{
            status: "failed",
            started_at: DateTime.add(now, -10, :second)
          })
          |> Repo.insert!(repo_opts())

        {:ok, view, html} = live_retention(conn)

        assert has_element?(view, "#runs-#{completed.id}", "Completed")
        assert has_element?(view, "#runs-#{failed.id}", "Failed")
        assert html =~ "Not recorded"
        refute html =~ "No duration recorded"
      end

      test "source contract: retention reads and destructive audit use resolved storage opts" do
        source = File.read!("lib/threadline/operator_surface/live/retention_history_live.ex")

        assert source =~ "|> repo.all(storage_opts(socket))"
        assert source =~ "order_by: [desc: r.inserted_at]"
        assert source =~ "storage_schema: StorageSchema.get()"
      end

      test "shows configured-storage retention runs and ignores default-storage sentinels", %{
        conn: conn
      } do
        ensure_storage_schema!("audit")
        now = DateTime.utc_now() |> DateTime.truncate(:second)

        with_storage_schema("audit", fn ->
          audit_run =
            %RetentionRun{}
            |> RetentionRun.changeset(%{
              status: "completed",
              deleted_count: 11,
              duration_ms: 120,
              started_at: DateTime.add(now, -5, :second),
              completed_at: now
            })
            |> Repo.insert!(repo_opts("audit"))

          threadline_run =
            %RetentionRun{}
            |> RetentionRun.changeset(%{
              status: "failed",
              deleted_count: 99,
              duration_ms: 900,
              started_at: DateTime.add(now, -1, :second),
              completed_at: now
            })
            |> Repo.insert!(repo_opts("threadline"))

          {:ok, _view, html} = live_retention(conn)

          assert html =~ "retention_run/#{audit_run.id}"
          refute html =~ "retention_run/#{threadline_run.id}"
        end)
      end
    end

    # -----------------------------------------------------------------------
    # DATA-04 / D-20/D-21. The destructive prune is the only real destructive backend
    # in the surface. These tests assert the load-bearing T3 fail-closed contract:
    # no client-only `data-confirm`, server-side type-to-confirm, event-time authz
    # re-check, scope-filtered query, and `AuditAction` recording for the destructive
    # action itself.
    # -----------------------------------------------------------------------
    describe "T3 destructive prune — server-side fail-closed enforcement" do
      defp count_audit_actions do
        Repo.aggregate(AuditAction, :count, :id, repo_opts())
      end

      test "the canonical confirmation token is never shipped to the client", %{conn: conn} do
        {:ok, view, html} = live_start(conn)

        # The client-only data-confirm string is the footgun this plan removes:
        # a real T3 modal types the policy NAME and the canonical token stays
        # server-side (re-fetched at action time, never embedded in the DOM).
        refute html =~ "data-confirm",
               "client-only data-confirm must be replaced by a server-enforced type-to-confirm modal (D-21)"

        refute html =~ "phx-submit=\"prune_now\"",
               "T3 prune form must not be mounted until the destructive action is opened"

        modal_html = open_prune_modal(view)

        assert modal_html =~ "phx-submit",
               "T3 prune must be a <form phx-submit> type-to-confirm, not a bare phx-click"

        assert modal_html =~ "Permanently delete"
      end

      test "a forged confirmation token fails closed and performs no prune", %{conn: conn} do
        {:ok, view, _html} = live_start(conn)

        before = count_audit_actions()
        open_prune_modal(view)

        # An attacker-supplied wrong token must be rejected server-side
        # (secure_compare against the DB-canonical policy name).
        render_submit(form(view, "form[phx-submit=prune_now]"), %{confirm: "not-the-policy-name"})

        assert Repo.aggregate(RetentionRun, :count, repo_opts()) == 0,
               "a forged token must not trigger a prune"

        assert count_audit_actions() == before,
               "a forged token must not produce a prune nor an audited destructive action"
      end

      test "a forged confirmation token stays in the dialog with corrective feedback", %{
        conn: conn
      } do
        {:ok, view, _html} = live_start(conn)

        open_prune_modal(view)

        html =
          render_submit(form(view, "form[phx-submit=prune_now]"), %{
            confirm: "not-the-policy-name"
          })

        assert html =~ "id=\"prune-confirm\""
        assert html =~ "The policy name did not match. Check the exact name and try again."
      end

      test "an empty confirmation stays in place and performs no prune", %{conn: conn} do
        {:ok, view, _html} = live_start(conn)

        before_actions = count_audit_actions()
        open_prune_modal(view)

        html = render_submit(form(view, "form[phx-submit=prune_now]"), %{confirm: ""})

        assert html =~ "id=\"prune-confirm\""
        assert html =~ "required"
        assert html =~ "The policy name did not match. Check the exact name and try again."
        assert Repo.aggregate(RetentionRun, :count, repo_opts()) == 0
        assert count_audit_actions() == before_actions
      end

      test "a forged phx-value scope fails closed", %{conn: conn} do
        {:ok, view, _html} = live_start(conn)
        open_prune_modal(view)

        # phx-value-id is an untrusted client claim; a forged scope must be
        # re-checked + scope-filtered server-side and fail closed.
        render_submit(form(view, "form[phx-submit=prune_now]"), %{
          confirm: "forged",
          id: "00000000-0000-0000-0000-000000000000"
        })

        assert Repo.aggregate(RetentionRun, :count, repo_opts()) == 0,
               "a forged scope must fail closed"
      end

      test "an active persisted run disables and rejects a repeated prune event", %{conn: conn} do
        now = DateTime.utc_now()
        run = Repo.insert!(%RetentionRun{status: "running", started_at: now}, repo_opts())

        {:ok, view, _html} = live_start(conn)

        assert_eventually(fn ->
          has_element?(view, "[data-testid=retention-preview]")
        end)

        open_prune_modal(view)
        assert has_element?(view, "button[data-tl-mutating][disabled]", "Permanently delete")

        before_actions = count_audit_actions()

        render_submit(form(view, "form[phx-submit=prune_now]"), %{confirm: "default"})

        assert render(view) =~
                 "A cleanup is already in progress. Follow its status here."

        assert Repo.aggregate(RetentionRun, :count, repo_opts()) == 1
        assert count_audit_actions() == before_actions
      end

      test "the start screen says why it can't start while a cleanup is queued or running", %{
        conn: conn
      } do
        long_ago = ~U[2001-06-01 00:00:00.000000Z]

        transaction =
          Repo.insert!(
            %Threadline.Capture.AuditTransaction{txid: Txid.next(), occurred_at: long_ago},
            repo_opts()
          )

        Repo.insert!(
          %Threadline.Capture.AuditChange{
            transaction_id: transaction.id,
            table_schema: "public",
            table_name: "tickets",
            table_pk: %{"id" => Ecto.UUID.generate()},
            op: "insert",
            captured_at: long_ago,
            data_after: %{"n" => 1}
          },
          repo_opts()
        )

        for status <- ["queued", "running"] do
          run =
            Repo.insert!(
              %RetentionRun{status: status, started_at: DateTime.utc_now()},
              repo_opts()
            )

          {:ok, view, _html} = live_start(conn)
          html = render_async(view)

          assert html =~
                   "A cleanup is already queued or running, so wait for it to finish before you start another."

          assert html =~ "Start the cleanup"

          assert has_element?(
                   view,
                   "#review-audit-deletion[disabled][aria-describedby=start-cleanup-blocked]"
                 )

          render_click(view, "close_prune_modal", %{})

          assert has_element?(
                   view,
                   "#estimate-deletions[disabled][aria-describedby=start-cleanup-blocked]"
                 )

          Repo.delete!(run, repo_opts())
        end

        {:ok, view, _html} = live_start(conn)
        html = render_async(view)

        refute html =~ "start-cleanup-blocked"
        refute has_element?(view, "#review-audit-deletion[disabled]")
      end

      test "prune is refused when policy authorization is absent", %{conn: conn} do
        Application.put_env(:threadline, :test_allow_policy, false)
        on_exit(fn -> Application.put_env(:threadline, :test_allow_policy, true) end)

        # With authz absent the page renders the unsupported view and exposes no
        # prune affordance at all — the default path is refusal (fail closed).
        {:ok, _view, html} = live_retention(conn)
        refute html =~ "phx-submit=\"prune_now\""
        refute html =~ "Permanently delete"
      end

      test "event-time authorization revocation prevents audit and prune", %{conn: conn} do
        Application.put_env(:threadline, :test_allow_policy, true)
        {:ok, view, _html} = live_start(conn)

        before_actions = count_audit_actions()
        policy_name = view |> open_prune_modal() |> canonical_policy_name()

        Application.put_env(:threadline, :test_allow_policy, false)
        on_exit(fn -> Application.put_env(:threadline, :test_allow_policy, true) end)

        html = render_submit(form(view, "form[phx-submit=prune_now]"), %{confirm: policy_name})

        assert html =~
                 "You don’t have permission to start this cleanup. Refresh the history or contact your administrator."

        refute html =~ "policy name did not match"
        assert count_audit_actions() == before_actions
        assert Repo.aggregate(RetentionRun, :count, repo_opts()) == 0
      end

      test "missing accountable actor prevents audit and prune", %{conn: conn} do
        {:ok, view, _html} = live_start(conn)
        before_actions = count_audit_actions()
        policy_name = view |> open_prune_modal() |> canonical_policy_name()

        :sys.replace_state(view.pid, fn state ->
          update_in(state.socket.assigns, &Map.delete(&1, :threadline_actor_ref))
        end)

        render_submit(form(view, "form[phx-submit=prune_now]"), %{confirm: policy_name})

        assert count_audit_actions() == before_actions
        assert Repo.aggregate(RetentionRun, :count, repo_opts()) == 0
      end

      test "audit persistence failure prevents the prune and returns safe feedback", %{conn: conn} do
        {:ok, view, _html} = live_start(conn)
        before_actions = count_audit_actions()

        :sys.replace_state(view.pid, fn state ->
          update_in(state.socket.assigns, fn assigns ->
            Map.put(assigns, :threadline_actor_ref, %Threadline.Semantics.ActorRef{
              type: :user,
              id: ""
            })
          end)
        end)

        open_prune_modal(view)

        render_submit(form(view, "form[phx-submit=prune_now]"), %{confirm: "default"})

        assert_eventually(fn ->
          render(view) =~ "The cleanup didn’t start because your request couldn’t be recorded."
        end)

        assert render(view) =~
                 "The cleanup didn’t start because your request couldn’t be recorded."

        assert has_element?(view, "button#estimate-deletions", "Estimate deletions")
        assert count_audit_actions() == before_actions
        assert Repo.aggregate(RetentionRun, :count, repo_opts()) == 0
      end

      test "a valid type-to-confirm prune records an AuditAction for the destructive action",
           %{conn: conn} do
        {:ok, view, _html} = live_start(conn)

        before = count_audit_actions()

        # The canonical policy name the operator must type (D-21). The handler
        # re-fetches this server-side; the test discovers it from the rendered
        # confirmation prompt rather than hardcoding a constant.
        policy_name = view |> open_prune_modal() |> canonical_policy_name()

        render_submit(form(view, "form[phx-submit=prune_now]"), %{confirm: policy_name})

        assert count_audit_actions() == before + 1,
               "an accepted prune request must be audited before the asynchronous backend starts"

        action =
          Repo.one!(
            from(a in AuditAction, order_by: [desc: a.inserted_at], limit: 1),
            repo_opts()
          )

        assert action.actor_ref == %Threadline.Semantics.ActorRef{
                 type: :user,
                 id: "operator-1"
               }

        assert_eventually(fn ->
          Repo.aggregate(RetentionRun, :count, repo_opts()) > 0
        end)

        assert count_audit_actions() == before + 1,
               "the backend run must not duplicate the operator-request audit action"
      end

      test "an accepted prune's worker is owned by this test and cannot outlive it",
           %{conn: conn} do
        {:ok, view, _html} = live_start(conn)
        policy_name = view |> open_prune_modal() |> canonical_policy_name()

        # While the pruner's advisory lock is held here, the accepted worker
        # waits for it instead of purging, so its owner can be observed. A worker
        # that outlives this test runs the orphan sweep under a later test.
        with_advisory_lock_held(Repo, @pruner_lock_key, fn ->
          render_submit(form(view, "form[phx-submit=prune_now]"), %{confirm: policy_name})

          assert_eventually(fn -> Repo.aggregate(RetentionRun, :count, repo_opts()) > 0 end)

          assert_eventually(
            fn -> Task.Supervisor.children(@worker_supervisor) != [] end,
            message: "the accepted retention worker must belong to the test supervisor"
          )
        end)
      end

      defp canonical_policy_name(html) do
        case Regex.run(~r/type the policy name [`"]?([a-z0-9_-]+)[`"]?/i, html) do
          [_, name] -> name
          _ -> "default"
        end
      end

      defp open_prune_modal(view) do
        render_click(view, "preview_retention", %{})
        assert render_async(view) =~ ~s(data-testid="retention-preview")
        html = render_click(view, "open_prune_modal", %{})

        assert html =~ "Permanently delete old audit history?"
        assert html =~ "phx-submit=\"prune_now\""

        html
      end

      defp occurrences(haystack, needle) do
        haystack
        |> String.split(needle)
        |> length()
        |> Kernel.-(1)
      end
    end

    # -----------------------------------------------------------------------
    # DATA-01 / D-02, Pitfall 4. Cross-page copy contract: the rendered copy target
    # must carry the EXACT full value, never the truncated visible text. Retention run
    # identifiers use `UI.Display.ref/1`, which binds `data-tl-copy={ref.full}`.
    # -----------------------------------------------------------------------
    describe "ref copy-equals-full contract" do
      test "rendered run reference copies the full value, not the truncated text", %{conn: conn} do
        now = DateTime.utc_now() |> DateTime.truncate(:second)

        run =
          %RetentionRun{}
          |> RetentionRun.changeset(%{
            status: "completed",
            deleted_count: 7,
            duration_ms: 100,
            started_at: DateTime.add(now, -5, :second),
            completed_at: now
          })
          |> Repo.insert!(repo_opts())

        {:ok, _view, html} = live_retention(conn)

        full = "retention_run/#{run.id}"

        assert_copy_equals_full(html, full: full)
        refute_copy_truncated(html, full: full)
      end
    end

    describe "page explanation and saved results" do
      setup do
        Application.put_env(:threadline, :test_allow_evidence, false)
        Repo.delete_all(EvidenceRecord, repo_opts())

        on_exit(fn ->
          Application.put_env(:threadline, :test_allow_evidence, false)
          Repo.delete_all(EvidenceRecord, repo_opts())
        end)

        :ok
      end

      defp save_cleanup_result!(run_id, recorded_at) do
        %EvidenceRecord{}
        |> EvidenceRecord.changeset(%{
          subject: "retention_run",
          subject_ref: %{"run_id" => run_id},
          summary_status: "completed",
          recorded_at: recorded_at,
          provenance: %{"writer" => "threadline", "entrypoint" => "record_retention_run"},
          detail: %{"deleted_count" => 2},
          schema_version: 1
        })
        |> Repo.insert!(repo_opts())
      end

      test "each run shows who started it and how far back it reached", %{conn: conn} do
        now = DateTime.utc_now()

        Repo.insert!(
          %RetentionRun{
            status: "completed",
            deleted_count: 3,
            started_at: now,
            completed_at: now,
            origin: "scheduled",
            cutoff_at: DateTime.add(now, -30, :day)
          },
          repo_opts()
        )

        Repo.insert!(
          %RetentionRun{
            status: "completed",
            deleted_count: 1,
            started_at: DateTime.add(now, -1, :hour),
            completed_at: now,
            origin: "manual",
            actor_ref: %Threadline.Semantics.ActorRef{type: :user, id: "ines.moreau"}
          },
          repo_opts()
        )

        # A manual run from a direct call has no operator to name.
        Repo.insert!(
          %RetentionRun{
            status: "completed",
            deleted_count: 4,
            started_at: DateTime.add(now, -3, :hour),
            completed_at: now,
            origin: "manual"
          },
          repo_opts()
        )

        # Recorded before provenance existed: no origin, no cutoff, and no label.
        Repo.insert!(
          %RetentionRun{
            status: "completed",
            deleted_count: 2,
            started_at: DateTime.add(now, -2, :hour)
          },
          repo_opts()
        )

        {:ok, _view, html} = live_retention(conn)

        assert html =~ "Deleted before"
        assert html =~ "Started by"
        assert html =~ "Automatic"
        assert html =~ "user/ines.moreau"
        assert html =~ "Manual"
        assert html =~ Calendar.strftime(DateTime.add(now, -30, :day), "%b %-d")
      end

      test "the lede names the configured retention window", %{conn: conn} do
        retention = Application.get_env(:threadline, :retention, [])

        Application.put_env(
          :threadline,
          :retention,
          retention |> Keyword.delete(:max_age_seconds) |> Keyword.put(:keep_days, 90)
        )

        {:ok, _view, html} = live_retention(conn)

        assert html =~ "tl-chip--success"
        assert html =~ "Keeps history for"
        assert html =~ "90 days"
        assert html =~ "Every day"
        assert html =~ "Next cleanup"
      end

      test "a hero says so, and deletion is hidden, when the cleanup job is not running", %{
        conn: conn
      } do
        stop_supervised!(Pruner)

        {:ok, _view, html} = live_retention(conn)

        assert html =~ "retention-disabled"
        assert html =~ "until your app starts the cleanup job"
        refute html =~ "Keeps history for"
        refute html =~ "Next cleanup"
        refute html =~ "Estimate deletions"
      end

      test "a failed latest cleanup says what happens next and offers to start one", %{conn: conn} do
        now = DateTime.utc_now()

        Repo.insert!(
          %RetentionRun{
            status: "completed",
            deleted_count: 5,
            started_at: DateTime.add(now, -2, :hour),
            inserted_at: DateTime.add(now, -2, :hour) |> DateTime.truncate(:second),
            origin: "scheduled"
          },
          repo_opts()
        )

        Repo.insert!(
          %RetentionRun{
            status: "failed",
            deleted_count: 4200,
            error_message: "prune_error",
            started_at: now,
            inserted_at: DateTime.truncate(now, :second),
            origin: "scheduled"
          },
          repo_opts()
        )

        {:ok, _view, html} = live_retention(conn)

        assert html =~ "continues from here"
        assert html =~ "Run cleanup again"
        assert html =~ "/policy/retention/new"
        assert html =~ "4200 before it stopped"
      end

      test "an older failure does not raise the notice once a later cleanup completed", %{
        conn: conn
      } do
        now = DateTime.utc_now()

        Repo.insert!(
          %RetentionRun{
            status: "failed",
            deleted_count: 0,
            error_message: "prune_error",
            started_at: DateTime.add(now, -2, :hour),
            inserted_at: DateTime.add(now, -2, :hour) |> DateTime.truncate(:second),
            origin: "scheduled"
          },
          repo_opts()
        )

        Repo.insert!(
          %RetentionRun{
            status: "completed",
            deleted_count: 7,
            started_at: now,
            inserted_at: DateTime.truncate(now, :second),
            origin: "scheduled"
          },
          repo_opts()
        )

        {:ok, _view, html} = live_retention(conn)

        refute html =~ "continues from here"
        refute html =~ "Start a cleanup now"
        assert html =~ "Couldn’t finish: error while deleting."
      end

      test "invalid retention settings are not fixable from the page", %{conn: conn} do
        Repo.insert!(
          %RetentionRun{
            status: "failed",
            deleted_count: 0,
            error_message: "invalid_policy",
            started_at: DateTime.utc_now(),
            origin: "scheduled"
          },
          repo_opts()
        )

        {:ok, _view, html} = live_retention(conn)

        assert html =~ "Ask your developers to fix the retention settings"
        refute html =~ "Start a cleanup now"
      end

      test "a hero says so when cleanup is turned off", %{conn: conn} do
        retention = Application.get_env(:threadline, :retention, [])
        Application.put_env(:threadline, :retention, Keyword.put(retention, :enabled, false))

        {:ok, _view, html} = live_retention(conn)

        assert html =~
                 "Audit history keeps growing until you turn cleanup on in your app configuration."

        assert html =~ "retention-disabled"

        # A setting that does nothing while cleanup is off is not shown.
        refute html =~ "Settings"
        refute html =~ "Keeps history for"

        # Nothing was ever recorded and nothing will run, so there is no log to show.
        refute html =~ "Recent cleanups"
        refute html =~ "No cleanups recorded"
        refute html =~ "Deleted before"
        refute html =~ "Estimate deletions"
      end

      test "the start screen is not offered while cleanup is turned off", %{conn: conn} do
        retention = Application.get_env(:threadline, :retention, [])
        Application.put_env(:threadline, :retention, Keyword.put(retention, :enabled, false))

        assert {:error, {:live_redirect, %{to: "/audit/policy/retention"}}} =
                 live(conn, "/audit/policy/retention/new")
      end

      test "the start screen leads back to the cleanup history", %{conn: conn} do
        {:ok, view, html} = live_start(conn)

        assert html =~ "Start a cleanup"
        assert html =~ ~s(href="/audit/policy/retention")
        assert render_async(view) =~ ~s(data-testid="retention-preview")
        refute html =~ "Recent cleanups"
      end

      test "the start screen estimates as soon as it opens", %{conn: conn} do
        {:ok, view, _html} = live_start(conn)

        html = render_async(view)
        assert html =~ ~s(data-testid="retention-preview")
        assert :sys.get_state(view.pid).socket.assigns.preview_state == :ready
      end

      test "turned off after earlier cleanups, the log of those cleanups still shows", %{
        conn: conn
      } do
        now = DateTime.utc_now()

        Repo.insert!(
          %RetentionRun{
            status: "completed",
            deleted_count: 5,
            started_at: now,
            completed_at: now,
            origin: "scheduled",
            cutoff_at: DateTime.add(now, -30, :day)
          },
          repo_opts()
        )

        retention = Application.get_env(:threadline, :retention, [])
        Application.put_env(:threadline, :retention, Keyword.put(retention, :enabled, false))

        {:ok, _view, html} = live_retention(conn)

        assert html =~ "retention-disabled"
        assert html =~ "Recent cleanups"
        assert html =~ "Automatic"
      end

      test "saved results stay hidden when the host has not enabled Evidence", %{conn: conn} do
        save_cleanup_result!("hidden-run", ~U[2026-05-26 12:00:00.000000Z])

        {:ok, _view, html} = live_retention(conn)

        refute html =~ "Cleanup results"
        refute html =~ "hidden-run"
        refute html =~ "See all cleanup results"
      end

      test "hides cleanup evidence when Evidence is enabled and nothing is recorded", %{
        conn: conn
      } do
        Application.put_env(:threadline, :test_allow_evidence, true)

        {:ok, _view, html} = live_retention(conn)

        refute html =~ "Cleanup results"
        refute html =~ "No cleanup evidence"
        refute html =~ "See all cleanup results"
      end

      test "does not offer the full list when every saved result is already shown", %{conn: conn} do
        Application.put_env(:threadline, :test_allow_evidence, true)
        save_cleanup_result!("first-run", ~U[2026-05-20 12:00:00.000000Z])
        save_cleanup_result!("second-run", ~U[2026-05-21 12:00:00.000000Z])
        save_cleanup_result!("third-run", ~U[2026-05-22 12:00:00.000000Z])

        {:ok, _view, html} = live_retention(conn)

        for run <- ~w(first-run second-run third-run), do: assert(html =~ run)
        refute html =~ "See all cleanup results"
      end

      test "lists the latest saved results first and links to the full list", %{conn: conn} do
        Application.put_env(:threadline, :test_allow_evidence, true)
        save_cleanup_result!("oldest-run", ~U[2026-05-20 12:00:00.000000Z])
        save_cleanup_result!("older-run", ~U[2026-05-21 12:00:00.000000Z])
        save_cleanup_result!("newer-run", ~U[2026-05-22 12:00:00.000000Z])
        save_cleanup_result!("newest-run", ~U[2026-05-23 12:00:00.000000Z])

        {:ok, _view, html} = live_retention(conn)

        assert html =~ "Cleanup results"
        assert html =~ "newest-run"
        assert html =~ "newer-run"
        assert html =~ "older-run"
        refute html =~ "oldest-run"
        assert html =~ "See all cleanup results"
        assert html =~ ~s|href="/audit/evidence?subject=retention_run"|
        assert html =~ "separate from the cleanup log."
        refute html =~ "Show full reference"
        refute html =~ "Recording details"
        refute html =~ "Proven"
        assert html =~ "View result for"
        assert html =~ "/audit/evidence?subject=retention_run&amp;subject_ref_json="

        [before_newest, _] = String.split(html, "newest-run", parts: 2)
        refute before_newest =~ "newer-run"
      end
    end

    defp mutation_revision(html) do
      case Regex.run(~r/data-tl-mutation-revision="([^"]+)"/, html) do
        [_, revision] -> revision
        _ -> nil
      end
    end
  end
end
