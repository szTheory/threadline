if Code.ensure_loaded?(Phoenix.LiveView) do
  defmodule Threadline.OperatorSurface.Coverage.DeniedAccessTest.Auth do
    def coverage(_mirror),
      do: Application.get_env(:threadline, :test_denied_access_coverage, false)

    def allow(_mirror), do: true
  end

  defmodule Threadline.OperatorSurface.Coverage.DeniedAccessTest.HistoryRow do
    use Ecto.Schema

    @primary_key {:id, :string, autogenerate: false}
    schema "denied_probe_history" do
      field(:title, :string)
    end
  end

  # Every other permission is granted, so each route renders its own page and
  # only coverage is denied.
  defmodule Threadline.OperatorSurface.Coverage.DeniedAccessTest.Router do
    use Threadline.OperatorSurfaceTest.Router

    alias Threadline.OperatorSurface.Coverage.DeniedAccessTest.Auth

    scope "/" do
      pipe_through(:browser)

      Threadline.OperatorSurface.Router.threadline_operator_surface("/audit",
        adopter_acknowledges_unauthenticated: true,
        coverage_authorize_fn: &Auth.coverage/1,
        evidence_authorize_fn: &Auth.allow/1,
        policy_authorize_fn: &Auth.allow/1,
        export_authorize_fn: &Auth.allow/1,
        repo: Threadline.Test.Repo,
        schemas: %{
          "denied_probe_history" =>
            Threadline.OperatorSurface.Coverage.DeniedAccessTest.HistoryRow
        }
      )
    end
  end

  defmodule Threadline.OperatorSurface.Coverage.DeniedAccessTest.Endpoint do
    use Threadline.OperatorSurfaceTest.Endpoint,
      router: Threadline.OperatorSurface.Coverage.DeniedAccessTest.Router
  end

  defmodule Threadline.OperatorSurface.Coverage.DeniedAccessTest do
    @moduledoc """
    A user without coverage permission runs no coverage catalog query and sees
    no table name or coverage state on any mounted route (COV-08).

    Redaction is not probed: it reads the catalog under its own permission.
    """

    # async: false: the probe is a VM-wide telemetry handler, so it also catches
    # a query run by a process that does not list this test in `$callers`.
    use Threadline.DataCase, async: false

    use Threadline.OperatorSurfaceCase,
      endpoint: Threadline.OperatorSurface.Coverage.DeniedAccessTest.Endpoint

    alias Threadline.Capture.TriggerSQL
    alias Threadline.Governance.EvidenceRecord
    alias Threadline.Test.Txid

    @catalog ~r/\b(pg_trigger|pg_tables|pg_namespace|pg_partition_ancestors|pg_class)\b/
    @health_events [
      [:threadline, :health, :checked],
      [:threadline, :health, :checked, :error],
      [:threadline, :health, :findings_checked]
    ]

    # Scratch tables with no audit rows, so only a coverage read can name them.
    @tracked "denied_probe_tracked_zq"
    @untracked "denied_probe_untracked_zq"

    setup_all do
      start_endpoint!(@endpoint)
      :ok
    end

    setup do
      for table <- [@tracked, @untracked] do
        drop = "DROP TABLE IF EXISTS public.#{table} CASCADE"
        Repo.query!(drop)
        on_exit(fn -> Repo.query!(drop) end)
        Repo.query!("CREATE TABLE public.#{table} (id bigserial PRIMARY KEY)")
      end

      Repo.query!(TriggerSQL.create_trigger(@tracked))

      on_exit(fn -> Application.delete_env(:threadline, :test_denied_access_coverage) end)

      transaction = seed_history!()
      seed_coverage_result!()
      attach_probe!()

      {:ok, conn: Phoenix.ConnTest.build_conn(), transaction_id: transaction.id}
    end

    test "a denied user runs no coverage query and sees no table name on any route", %{
      conn: conn,
      transaction_id: transaction_id
    } do
      start_cleanup_job!()

      # {path, text that proves the route rendered what it is allowed to show}
      routes = [
        {"/audit/timeline?table=does_not_exist_xyz", "Timeline"},
        {"/audit/coverage", "Coverage isn’t turned on"},
        {"/audit/coverage?schema=public", "Coverage isn’t turned on"},
        {"/audit/coverage?schema=threadline", "Coverage isn’t turned on"},
        {"/audit/evidence", "Audit coverage"},
        {"/audit/evidence?subject=trigger_coverage", "Audit coverage"},
        {"/audit/transactions/#{transaction_id}", "denied_probe_history"},
        {"/audit/transactions/#{transaction_id}/history/denied_probe_history/row-1",
         "denied_probe_history"},
        {"/audit/rows/denied_probe_history/row-1", "Row history"},
        {"/audit/actors/user/probe-user", "probe-user"},
        {"/audit/exports", "Exports"},
        {"/audit/policy/retention", "Audit cleanup"},
        {"/audit/policy/retention/new", "Start a cleanup"}
      ]

      for {path, rendered} <- routes do
        {_view, pages} = visit(conn, path)

        for html <- pages do
          assert html =~ rendered, path
          assert_no_coverage_in(html, path)
        end

        assert_no_coverage_read(path)
      end
    end

    test "forced events and a forced poll on Coverage read nothing for a denied user", %{
      conn: conn
    } do
      {view, _pages} = visit(conn, "/audit/coverage?schema=public")

      render_hook(view, "refresh", %{})
      assert_no_coverage_read("refresh")

      render_hook(view, "toggle-fix", %{"table" => @untracked})
      assert_no_coverage_in(render(view), "toggle-fix")
      assert_no_coverage_read("toggle-fix")

      render_hook(view, "select-schema", %{"schema" => "threadline"})
      assert_patch(view, "/audit/coverage?schema=threadline")
      assert_no_coverage_read("select-schema")

      render_hook(view, "select-schema", %{})
      assert_no_coverage_read("select-schema without a schema")

      send(view.pid, :threadline_refresh_coverage)
      assert_no_coverage_in(render(view), "poll")
      assert_no_coverage_read("poll")
    end

    test "positive control: the same probe records a permitted user's coverage read", %{
      conn: conn
    } do
      Application.put_env(:threadline, :test_denied_access_coverage, true)

      {view, [_static, connected]} = visit(conn, "/audit/coverage?schema=public")

      assert connected =~ @tracked
      assert connected =~ @untracked
      assert connected =~ ~s|data-testid="coverage-status"|
      # The table facts query is among what the probe sees for a permitted user.
      assert Enum.any?(drain(:catalog_query), &(&1 =~ "c.relkind = 'p'"))
      health = drain(:health_event)
      assert [:threadline, :health, :checked] in health
      assert [:threadline, :health, :findings_checked] in health

      # Both of these run in the LiveView process, not in this test's process.
      render_hook(view, "refresh", %{})
      assert drain(:catalog_query) != []

      send(view.pid, :threadline_refresh_coverage)
      render(view)
      assert drain(:catalog_query) != []

      {_view, [_, timeline]} = visit(conn, "/audit/timeline?table=does_not_exist_xyz")
      assert timeline =~ ~s|<option value="#{@tracked}"|

      {_view, [_, results]} = visit(conn, "/audit/evidence?subject=trigger_coverage")
      assert results =~ "Check coverage"
    end

    # The first (static) and connected renders of `path`.
    defp visit(conn, path) do
      conn = get(conn, path)
      static = html_response(conn, 200)
      {:ok, view, _html} = live(conn)

      {view, [static, render_async(view)]}
    end

    # Start a cleanup only renders while a cleanup job is running.
    defp start_cleanup_job! do
      original = Application.get_env(:threadline, :retention, [])
      job = [enabled: true, interval_ms: :timer.hours(24), sleep_ms: 0]
      Application.put_env(:threadline, :retention, Keyword.merge(original, job))
      on_exit(fn -> Application.put_env(:threadline, :retention, original) end)

      start_supervised!(
        {Threadline.Retention.Pruner, [repo: Repo] ++ Keyword.delete(job, :enabled)}
      )
    end

    defp assert_no_coverage_in(html, context) do
      refute html =~ @tracked, "#{context}: names the tracked table"
      refute html =~ @untracked, "#{context}: names the untracked table"
      refute html =~ ~s|data-testid="coverage-status"|, "#{context}: shows coverage state"
      refute html =~ "Check coverage", "#{context}: links to Coverage"
    end

    defp assert_no_coverage_read(context) do
      assert drain(:catalog_query) == [], context
      assert drain(:health_event) == [], context
    end

    defp drain(tag, seen \\ []) do
      receive do
        {^tag, value} -> drain(tag, [value | seen])
      after
        50 -> Enum.reverse(seen)
      end
    end

    defp attach_probe! do
      handler = "denied-access-#{System.unique_integer([:positive])}"
      query_event = Repo.config()[:telemetry_prefix] ++ [:query]

      :ok =
        :telemetry.attach_many(
          handler,
          [query_event | @health_events],
          &__MODULE__.probe/4,
          self()
        )

      on_exit(fn -> :telemetry.detach(handler) end)
    end

    @doc false
    def probe(event, _measurements, metadata, test_pid) do
      cond do
        event in @health_events -> send(test_pid, {:health_event, event})
        metadata.query =~ @catalog -> send(test_pid, {:catalog_query, metadata.query})
        true -> :ok
      end
    end

    defp seed_history! do
      storage = repo_opts("threadline")

      transaction =
        Repo.insert!(
          AuditTransaction.changeset(%{
            txid: Txid.next(),
            occurred_at: DateTime.utc_now(),
            actor_ref: %{"type" => "user", "id" => "probe-user"}
          }),
          storage
        )

      Repo.insert!(
        AuditChange.changeset(%{
          transaction_id: transaction.id,
          table_schema: "public",
          table_name: "denied_probe_history",
          table_pk: %{"id" => "row-1"},
          op: "insert",
          data_after: %{"title" => "x"},
          captured_at: DateTime.utc_now()
        }),
        storage
      )

      transaction
    end

    # A saved "Audit coverage" result is a record the host wrote. Reading it
    # needs only the Results permission.
    defp seed_coverage_result! do
      %EvidenceRecord{}
      |> EvidenceRecord.changeset(%{
        subject: "trigger_coverage",
        subject_ref: %{"snapshot" => "denied-access"},
        summary_status: "completed",
        recorded_at: ~U[2026-05-26 12:00:00.000000Z],
        provenance: %{"writer" => "threadline", "entrypoint" => "record_trigger_coverage"},
        detail: %{},
        schema_version: 1
      })
      |> Repo.insert!(repo_opts("threadline"))
    end
  end
end
