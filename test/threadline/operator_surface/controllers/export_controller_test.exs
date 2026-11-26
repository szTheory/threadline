if Code.ensure_loaded?(Phoenix.Controller) do
  defmodule Threadline.OperatorSurface.ExportControllerTest.Router do
    # NOTE: extends Phase 64's `["html"]` to include csv + json formats so
    # response_content_type/2 lookups for :csv / :json succeed.
    use Threadline.OperatorSurfaceTest.Router, accepts: ["html", "csv", "json"]

    scope "/" do
      pipe_through(:browser)

      Threadline.OperatorSurface.Router.threadline_operator_surface("/audit",
        adopter_acknowledges_unauthenticated: true
      )
    end
  end

  defmodule Threadline.OperatorSurface.ExportControllerTest.ScopedRouter do
    use Threadline.OperatorSurfaceTest.Router, accepts: ["html", "csv", "json", "ndjson"]

    import Ecto.Query

    scope "/" do
      pipe_through(:browser)

      Threadline.OperatorSurface.Router.threadline_operator_surface("/audit_scoped",
        authorize_fn: &__MODULE__.auth/1,
        scope_query_fn: &__MODULE__.scope_operator_query/3
      )
    end

    def auth(_mirror), do: {:ok, %{source: "support"}}

    def scope_operator_query(query, %{source: source}, %{surface: :export}) do
      where(query, [_ac, at], at.source == ^source)
    end

    def scope_operator_query(query, _scope, _context), do: query
  end

  # D-20 fail-closed matrix (233-04 Task 2): a non-nil scope with no
  # scope_query_fn configured at all — the export controller must not
  # stream unscoped rows.
  defmodule Threadline.OperatorSurface.ExportControllerTest.ScopeNoFnRouter do
    use Threadline.OperatorSurfaceTest.Router, accepts: ["html", "csv", "json"]

    scope "/" do
      pipe_through(:browser)

      Threadline.OperatorSurface.Router.threadline_operator_surface("/audit_export_scope_no_fn",
        authorize_fn: &__MODULE__.auth/1
      )
    end

    def auth(_mirror), do: {:ok, %{source: "support"}}
  end

  defmodule Threadline.OperatorSurface.ExportControllerTest.ScopeNoFnEndpoint do
    use Threadline.OperatorSurfaceTest.Endpoint,
      router: Threadline.OperatorSurface.ExportControllerTest.ScopeNoFnRouter,
      parsers: [:urlencoded, :json],
      json_decoder: Jason
  end

  defmodule Threadline.OperatorSurface.ExportControllerTest.DeniedRouter do
    use Threadline.OperatorSurfaceTest.Router, accepts: ["html", "csv", "json"]

    scope "/" do
      pipe_through(:browser)

      Threadline.OperatorSurface.Router.threadline_operator_surface("/audit_denied",
        adopter_acknowledges_unauthenticated: true,
        export_authorize_fn: &__MODULE__.export_auth/1
      )
    end

    def export_auth(_mirror), do: {:error, :unauthorized}
  end

  defmodule Threadline.OperatorSurface.ExportControllerTest.Endpoint do
    use Threadline.OperatorSurfaceTest.Endpoint,
      router: Threadline.OperatorSurface.ExportControllerTest.Router,
      parsers: [:urlencoded, :json],
      json_decoder: Jason
  end

  defmodule Threadline.OperatorSurface.ExportControllerTest.ScopedEndpoint do
    use Threadline.OperatorSurfaceTest.Endpoint,
      router: Threadline.OperatorSurface.ExportControllerTest.ScopedRouter,
      parsers: [:urlencoded, :json],
      json_decoder: Jason
  end

  defmodule Threadline.OperatorSurface.ExportControllerTest.LookupTripwireRepo do
    def get(schema, id, opts) do
      if pid = Application.get_env(:threadline, :phase268_lookup_notify_pid) do
        send(pid, {:phase268_job_lookup, id})
      end

      Threadline.Test.Repo.get(schema, id, opts)
    end
  end

  defmodule Threadline.OperatorSurface.ExportControllerTest.RecordingStorageStub do
    @behaviour Threadline.Storage

    @impl true
    def init(_opts), do: :ok

    @impl true
    def put(_content, _opts), do: {:error, :unsupported}

    @impl true
    def get(_file_id), do: {:error, :unsupported}

    @impl true
    def path(file_path) do
      notify({:phase268_storage_path, file_path})
      {:error, :not_local}
    end

    @impl true
    def download_url(file_path, _opts) do
      notify({:phase268_storage_download_url, file_path})
      {:ok, "https://downloads.example.test/phase268/#{file_path}"}
    end

    @impl true
    def delete(_file_id), do: :ok

    defp notify(message) do
      if pid = Application.get_env(:threadline, :phase268_storage_notify_pid) do
        send(pid, message)
      end
    end
  end

  defmodule Threadline.OperatorSurface.ExportControllerTest.LookupTripwireRouter do
    use Threadline.OperatorSurfaceTest.Router, accepts: ["html", "csv", "json", "ndjson"]

    scope "/" do
      pipe_through(:browser)

      Threadline.OperatorSurface.Router.threadline_operator_surface("/audit_lookup_tripwire",
        authorize_fn: &__MODULE__.authorize/1,
        scope_query_fn: &__MODULE__.scope_tripwire/3,
        repo: Threadline.OperatorSurface.ExportControllerTest.LookupTripwireRepo
      )
    end

    def authorize(_mirror), do: Application.get_env(:threadline, :phase268_lookup_scope, :ok)

    def scope_tripwire(_query, _scope, _context) do
      raise "scope_query_fn must not run when the request scope is nil"
    end
  end

  defmodule Threadline.OperatorSurface.ExportControllerTest.LookupTripwireEndpoint do
    use Threadline.OperatorSurfaceTest.Endpoint,
      router: Threadline.OperatorSurface.ExportControllerTest.LookupTripwireRouter,
      parsers: [:urlencoded, :json],
      json_decoder: Jason
  end

  defmodule Threadline.OperatorSurface.ExportControllerTest.DeniedEndpoint do
    use Threadline.OperatorSurfaceTest.Endpoint,
      router: Threadline.OperatorSurface.ExportControllerTest.DeniedRouter,
      parsers: [:urlencoded, :json],
      json_decoder: Jason
  end

  defmodule Threadline.OperatorSurface.ExportControllerTest.ActorRouter do
    use Threadline.OperatorSurfaceTest.Router, accepts: ["html", "csv", "json"]

    scope "/" do
      pipe_through(:browser)

      Threadline.OperatorSurface.Router.threadline_operator_surface("/audit_actor",
        adopter_acknowledges_unauthenticated: true,
        actor_fn: &__MODULE__.actor_from_header/1
      )
    end

    def actor_from_header(conn) do
      case Plug.Conn.get_req_header(conn, "x-test-actor-id") do
        ["anonymous"] -> %Threadline.Semantics.ActorRef{type: :anonymous, id: nil}
        [id] when id != "" -> %Threadline.Semantics.ActorRef{type: :user, id: id}
        _ -> nil
      end
    end
  end

  defmodule Threadline.OperatorSurface.ExportControllerTest.ActorEndpoint do
    use Threadline.OperatorSurfaceTest.Endpoint,
      router: Threadline.OperatorSurface.ExportControllerTest.ActorRouter,
      parsers: [:urlencoded, :json],
      json_decoder: Jason
  end

  defmodule Threadline.OperatorSurface.ExportControllerTest do
    @moduledoc false
    # async: false — Threadline does NOT use SQL Sandbox; tests share a real DB
    # and clean up between cases (test/support/data_case.ex documents the why).
    use ExUnit.Case, async: false

    import Phoenix.ConnTest
    import Threadline.OperatorSurfaceCase, only: [start_endpoint!: 1]
    import Plug.Conn, only: [get_resp_header: 2, assign: 3]
    import Threadline.StorageSchemaCase

    alias Threadline.Capture.{AuditChange, AuditTransaction}
    alias Threadline.Governance.ExportJob
    alias Threadline.Query.FilterParams

    @endpoint Threadline.OperatorSurface.ExportControllerTest.Endpoint
    @repo Threadline.Test.Repo

    defmodule RemoteStorageStub do
      @behaviour Threadline.Storage

      @impl true
      def init(_opts), do: :ok

      @impl true
      def put(_content, _opts), do: {:error, :unsupported}

      @impl true
      def get(_file_id), do: {:error, :unsupported}

      @impl true
      def path(_file_id), do: {:error, :not_local}

      @impl true
      def download_url(file_id, opts \\ []) do
        case Keyword.get(opts, :test_download_result, :ok) do
          :ok -> {:ok, "https://downloads.example.test/#{file_id}"}
          :error -> {:error, :presign_failed}
        end
      end

      @impl true
      def delete(_file_id), do: :ok
    end

    defmodule NoPathStorageStub do
      @behaviour Threadline.Storage

      @impl true
      def init(_opts), do: :ok

      @impl true
      def put(_content, _opts), do: {:error, :unsupported}

      @impl true
      def get(_file_id), do: {:error, :unsupported}

      @impl true
      def download_url(file_id, opts) do
        token = Keyword.fetch!(opts, :test_token)
        expires_in = Keyword.fetch!(opts, :expires_in)

        {:ok,
         "https://downloads.example.test/no-path/#{file_id}?token=#{token}&expires_in=#{expires_in}"}
      end

      @impl true
      def delete(_file_id), do: :ok
    end

    setup_all do
      start_endpoint!(@endpoint)
      :ok
    end

    setup do
      previous_storage_schema = Application.get_env(:threadline, :storage_schema)

      on_exit(fn ->
        restore_env(:storage_schema, previous_storage_schema)
      end)

      clean_storage_schemas!()

      {:ok, conn: build_conn()}
    end

    # ---- Iodata path: count <= 5_000 ----

    test "GET /audit/exports/changes.csv with small window returns 200 + CSV iodata", %{
      conn: conn
    } do
      seed_changes!(10, table: "posts")

      from = "2020-01-01T00:00"
      to = "2099-01-01T00:00"

      conn = get(conn, "/audit/exports/changes.csv?from=#{from}&to=#{to}&table=posts")

      assert conn.status == 200
      assert response_content_type(conn, :csv) =~ "text/csv"

      [disposition] = get_resp_header(conn, "content-disposition")
      assert disposition =~ ~r/attachment; filename="threadline-changes-/
      assert disposition =~ ~r/filename\*=UTF-8''/

      [cache_control] = get_resp_header(conn, "cache-control")
      assert cache_control == "no-store"

      body = response(conn, 200)
      # RFC 4180: header row + 10 data rows; no BOM.
      refute String.starts_with?(body, "\xEF\xBB\xBF")
      lines = String.split(body, "\r\n", trim: true)
      assert length(lines) == 11
    end

    test "GET /audit/exports/changes.json with small window returns 200 + parseable JSON",
         %{conn: conn} do
      seed_changes!(5, table: "posts")

      from = "2020-01-01T00:00"
      to = "2099-01-01T00:00"

      conn = get(conn, "/audit/exports/changes.json?from=#{from}&to=#{to}&table=posts")

      assert conn.status == 200
      [content_type] = get_resp_header(conn, "content-type")
      assert content_type == "application/json; charset=utf-8"

      body = response(conn, 200)
      assert {:ok, decoded} = Jason.decode(body)
      assert is_map(decoded)
      assert is_list(decoded["changes"])
      assert length(decoded["changes"]) == 5
    end

    test "GET /audit/exports/changes.ndjson with small window returns 200 + per-line JSON",
         %{conn: conn} do
      seed_changes!(3, table: "posts")

      from = "2020-01-01T00:00"
      to = "2099-01-01T00:00"

      conn = get(conn, "/audit/exports/changes.ndjson?from=#{from}&to=#{to}&table=posts")

      assert conn.status == 200
      [content_type] = get_resp_header(conn, "content-type")
      assert content_type == "application/x-ndjson; charset=utf-8"

      body = response(conn, 200)

      lines = body |> String.split("\n", trim: true)
      assert length(lines) == 3

      for line <- lines do
        assert {:ok, _} = Jason.decode(line)
      end
    end

    # ---- Chunked path (D-27, EXPO-05 — load-bearing) ----

    @tag :slow
    test "GET /audit/exports/changes.csv with >5,000 rows returns 200 + chunked transfer state",
         %{conn: conn} do
      # D-27 mandates >5,000 rows for chunked-path coverage. 5,001 keeps test under ~250ms locally.
      bulk_seed_changes!(5_001, table: "posts")

      from = "2020-01-01T00:00"
      to = "2099-01-01T00:00"

      conn = get(conn, "/audit/exports/changes.csv?from=#{from}&to=#{to}&table=posts")

      assert conn.status == 200
      assert response_content_type(conn, :csv) =~ "text/csv"

      # Plug.Test stitches chunks into a single binary response in conn.resp_body.
      # The transport-state assertion proves the controller chose the chunked branch.
      assert conn.state == :chunked

      body = conn.resp_body
      lines = String.split(body, "\r\n", trim: true)
      # 1 header + 5,001 data rows
      assert length(lines) >= 5_001
    end

    # ---- 422 on invalid filter (EXPO-03 re-validation contract) ----

    test "GET with invalid datetime filter returns 422 plain text", %{conn: conn} do
      conn = get(conn, "/audit/exports/changes.csv?from=not-a-date")

      assert conn.status == 422
      [content_type] = get_resp_header(conn, "content-type")
      assert content_type =~ "text/plain"
      assert response(conn, 422) =~ "invalid"
    end

    test "GET JSON and NDJSON with invalid datetime filters also return 422", %{conn: conn} do
      json_conn = get(conn, "/audit/exports/changes.json?from=not-a-date")
      ndjson_conn = get(conn, "/audit/exports/changes.ndjson?to=not-a-date")

      assert json_conn.status == 422
      assert response(json_conn, 422) =~ "invalid filter"

      assert ndjson_conn.status == 422
      assert response(ndjson_conn, 422) =~ "invalid filter"
    end

    test "GET with actor kind but no actor id returns 422 instead of widening the export", %{
      conn: conn
    } do
      seed_changes!(1, table: "must-not-export")

      conn = get(conn, "/audit/exports/changes.csv?actor_kind=user")

      assert conn.status == 422
      assert response(conn, 422) =~ "actor id is required for non-anonymous actors"
      refute response(conn, 422) =~ "must-not-export"
    end

    test "GET with actor id but no actor kind returns 422 instead of widening the export", %{
      conn: conn
    } do
      seed_changes!(1, table: "must-not-export")

      conn = get(conn, "/audit/exports/changes.csv?actor_id=42")

      assert conn.status == 422
      assert response(conn, 422) =~ "actor kind is required when actor id is present"
      refute response(conn, 422) =~ "must-not-export"
    end

    # ---- Empty window — header-only CSV (RFC 4180 valid) ----

    test "GET with no matching rows returns 200 + header-only CSV (RFC 4180 valid)", %{conn: conn} do
      from = "2020-01-01T00:00"
      to = "2020-01-02T00:00"

      conn = get(conn, "/audit/exports/changes.csv?from=#{from}&to=#{to}&table=does_not_exist")

      assert conn.status == 200
      body = response(conn, 200)
      lines = String.split(body, "\r\n", trim: true)
      # Header only — no data rows
      assert length(lines) == 1
    end

    test "direct CSV JSON and NDJSON downloads honor the canonical Timeline filter query" do
      keep_table = "direct_keep_#{System.unique_integer([:positive])}"
      drop_table = "direct_drop_#{System.unique_integer([:positive])}"

      seed_changes!(1, table: keep_table)
      seed_changes!(1, table: drop_table)

      query =
        FilterParams.canonical_query(%{
          "from" => "2020-01-01T00:00",
          "to" => "2099-01-01T00:00",
          "table" => keep_table
        })

      for ext <- ~w(csv json ndjson) do
        conn = build_conn() |> get("/audit/exports/changes.#{ext}?#{query}")
        assert conn.status == 200

        body =
          if conn.state == :chunked do
            conn.resp_body
          else
            response(conn, 200)
          end

        assert body =~ keep_table
        refute body =~ drop_table
      end
    end

    # ---- Helpers ----

    defp seed_changes!(n, opts) when n > 0 do
      table = Keyword.fetch!(opts, :table)

      txn =
        @repo.insert!(
          AuditTransaction.changeset(%{
            txid: :rand.uniform(1_000_000_000),
            occurred_at: DateTime.utc_now()
          }),
          repo_opts()
        )

      now = DateTime.utc_now() |> DateTime.truncate(:microsecond)

      for i <- 1..n do
        @repo.insert!(
          AuditChange.changeset(%{
            transaction_id: txn.id,
            table_schema: "public",
            table_name: table,
            table_pk: %{"id" => "#{i}"},
            op: "insert",
            data_after: %{"i" => i},
            captured_at: now
          }),
          repo_opts()
        )
      end
    end

    defp bulk_seed_changes!(n, opts) when n > 0 do
      # Bulk insert via Repo.insert_all/3 — much faster than n individual changesets.
      # Pattern source: timeline_live_test.exs `bulk_seed_changes!/2` (Plan 03).
      # Batches at 1_000 rows per call to stay under PG's 65_535 bind-parameter limit.
      table = Keyword.fetch!(opts, :table)

      txn =
        @repo.insert!(
          AuditTransaction.changeset(%{
            txid: :rand.uniform(1_000_000_000),
            occurred_at: DateTime.utc_now()
          }),
          repo_opts()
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

      changes
      |> Enum.chunk_every(1_000)
      |> Enum.each(fn chunk -> @repo.insert_all(AuditChange, chunk, repo_opts()) end)
    end

    defp restore_env(key, nil), do: Application.delete_env(:threadline, key)
    defp restore_env(key, value), do: Application.put_env(:threadline, key, value)

    # ---- Download path ----

    describe "GET /audit/exports/download/:job_id" do
      setup do
        @repo.delete_all(ExportJob, repo_opts())
        previous_storage_adapter = Application.get_env(:threadline, :storage_adapter)
        previous_remote_opts = Application.get_env(:threadline, RemoteStorageStub)
        previous_no_path_opts = Application.get_env(:threadline, NoPathStorageStub)

        Application.put_env(:threadline, :storage_adapter, Threadline.Storage.Local)
        Application.delete_env(:threadline, RemoteStorageStub)
        Application.delete_env(:threadline, NoPathStorageStub)

        on_exit(fn ->
          if previous_storage_adapter do
            Application.put_env(:threadline, :storage_adapter, previous_storage_adapter)
          else
            Application.delete_env(:threadline, :storage_adapter)
          end

          if previous_remote_opts do
            Application.put_env(:threadline, RemoteStorageStub, previous_remote_opts)
          else
            Application.delete_env(:threadline, RemoteStorageStub)
          end

          if previous_no_path_opts do
            Application.put_env(:threadline, NoPathStorageStub, previous_no_path_opts)
          else
            Application.delete_env(:threadline, NoPathStorageStub)
          end
        end)

        # Ensure priv/threadline_exports directory exists for Local storage
        priv_dir = :code.priv_dir(:threadline) || "priv"
        export_dir = Path.join([to_string(priv_dir), "threadline_exports"])
        File.mkdir_p!(export_dir)

        {:ok, export_dir: export_dir}
      end

      @tag :phase268
      test "download lookup source resolves storage schema before fetching export jobs" do
        source = File.read!("lib/threadline/operator_surface/controllers/export_controller.ex")

        assert source =~ "storage_schema = StorageSchema.get()"
        assert source =~ "fetch_export_job(repo, uuid, storage_schema)"
      end

      @tag :phase268
      test "returns 200 and serves the file if valid and authorized", %{
        conn: conn,
        export_dir: export_dir
      } do
        job_id = Ecto.UUID.generate()
        file_name = "#{job_id}.csv"
        file_path = Path.join(export_dir, file_name)
        File.write!(file_path, "col1,col2\n1,2")

        job =
          insert_export_job!(%{
            id: job_id,
            status: "completed",
            query_params: %{"format" => "csv"},
            file_path: file_name,
            actor_ref: %Threadline.Semantics.ActorRef{type: :user, id: "123"}
          })

        conn =
          conn
          |> assign(:threadline_actor_ref, %Threadline.Semantics.ActorRef{type: :user, id: "123"})
          |> get("/audit/exports/download/#{job.id}")

        assert conn.status == 200
        assert response(conn, 200) == "col1,col2\n1,2"
        [disposition] = get_resp_header(conn, "content-disposition")
        assert disposition =~ ~s|filename="#{file_name}"|
      end

      @tag :phase268
      test "returns a backend-native redirect for configured remote storage", %{conn: conn} do
        Application.put_env(:threadline, :storage_adapter, RemoteStorageStub)

        job =
          insert_export_job!(%{
            status: "completed",
            query_params: %{"format" => "csv"},
            file_path: "remote-export.csv",
            actor_ref: %Threadline.Semantics.ActorRef{type: :user, id: "123"},
            expires_at:
              DateTime.utc_now() |> DateTime.add(600, :second) |> DateTime.truncate(:microsecond)
          })

        conn =
          conn
          |> assign(:threadline_actor_ref, %Threadline.Semantics.ActorRef{type: :user, id: "123"})
          |> get("/audit/exports/download/#{job.id}")

        assert conn.status == 302

        assert get_resp_header(conn, "location") == [
                 "https://downloads.example.test/remote-export.csv"
               ]
      end

      @tag :phase268
      test "delivers remotely when a conforming storage adapter omits optional path/1", %{
        conn: conn
      } do
        Application.put_env(:threadline, :storage_adapter, NoPathStorageStub)
        Application.put_env(:threadline, NoPathStorageStub, test_token: "adapter-option")

        job =
          insert_export_job!(%{
            status: "completed",
            query_params: %{"format" => "csv"},
            file_path: "portable-export.csv",
            actor_ref: %Threadline.Semantics.ActorRef{type: :user, id: "123"},
            expires_at:
              DateTime.utc_now() |> DateTime.add(600, :second) |> DateTime.truncate(:microsecond)
          })

        result =
          try do
            response =
              conn
              |> assign(:threadline_actor_ref, %Threadline.Semantics.ActorRef{
                type: :user,
                id: "123"
              })
              |> get("/audit/exports/download/#{job.id}")

            {:response, response}
          rescue
            error in UndefinedFunctionError -> {:missing_optional_callback, error}
          end

        assert {:response, response} = result
        assert response.status == 302

        [location] = get_resp_header(response, "location")

        assert [expires_in] =
                 Regex.run(
                   ~r{^https://downloads\.example\.test/no-path/portable-export\.csv\?token=adapter-option&expires_in=(\d+)$},
                   location,
                   capture: :all_but_first
                 )

        assert String.to_integer(expires_in) in 590..600
      end

      @tag :phase268
      test "returns 404 if actor_ref does not match (IDOR protection)", %{
        conn: conn,
        export_dir: export_dir
      } do
        job_id = Ecto.UUID.generate()
        file_name = "#{job_id}.csv"
        file_path = Path.join(export_dir, file_name)
        File.write!(file_path, "col1,col2\n1,2")

        job =
          insert_export_job!(%{
            id: job_id,
            status: "completed",
            query_params: %{"format" => "csv"},
            file_path: file_name,
            actor_ref: %Threadline.Semantics.ActorRef{type: :user, id: "123"}
          })

        conn =
          conn
          |> assign(:threadline_actor_ref, %Threadline.Semantics.ActorRef{type: :user, id: "456"})
          |> get("/audit/exports/download/#{job.id}")

        assert conn.status == 404
        assert response(conn, 404) =~ "Export not found"
      end

      @tag :phase268
      test "returns 404 when no actor_ref is assigned for a completed job", %{
        conn: conn,
        export_dir: export_dir
      } do
        job_id = Ecto.UUID.generate()
        file_name = "#{job_id}.csv"
        file_path = Path.join(export_dir, file_name)
        File.write!(file_path, "col1,col2\n1,2")

        job =
          insert_export_job!(%{
            id: job_id,
            status: "completed",
            query_params: %{"format" => "csv"},
            file_path: file_name,
            actor_ref: %Threadline.Semantics.ActorRef{type: :user, id: "123"}
          })

        conn = get(conn, "/audit/exports/download/#{job.id}")

        assert conn.status == 404
        assert response(conn, 404) =~ "Export not found"
      end

      @tag :phase268
      test "returns 422 if job is not completed", %{conn: conn} do
        job =
          insert_export_job!(%{
            status: "processing",
            query_params: %{"format" => "csv"},
            actor_ref: %Threadline.Semantics.ActorRef{type: :user, id: "123"}
          })

        conn =
          conn
          |> assign(:threadline_actor_ref, %Threadline.Semantics.ActorRef{type: :user, id: "123"})
          |> get("/audit/exports/download/#{job.id}")

        assert conn.status == 422
        assert response(conn, 422) =~ "Export not ready or failed"
      end

      @tag :phase268
      test "returns 404 if file does not exist locally", %{conn: conn} do
        job =
          insert_export_job!(%{
            status: "completed",
            query_params: %{"format" => "csv"},
            file_path: "non_existent.csv",
            actor_ref: %Threadline.Semantics.ActorRef{type: :user, id: "123"}
          })

        conn =
          conn
          |> assign(:threadline_actor_ref, %Threadline.Semantics.ActorRef{type: :user, id: "123"})
          |> get("/audit/exports/download/#{job.id}")

        assert conn.status == 404
        assert response(conn, 404) =~ "Export download is not available"
      end

      @tag :phase268
      test "returns 404 when remote download URL generation fails", %{conn: conn} do
        Application.put_env(:threadline, :storage_adapter, RemoteStorageStub)
        Application.put_env(:threadline, RemoteStorageStub, test_download_result: :error)

        job =
          insert_export_job!(%{
            status: "completed",
            query_params: %{"format" => "csv"},
            file_path: "remote-export.csv",
            actor_ref: %Threadline.Semantics.ActorRef{type: :user, id: "123"},
            expires_at:
              DateTime.utc_now() |> DateTime.add(600, :second) |> DateTime.truncate(:microsecond)
          })

        conn =
          conn
          |> assign(:threadline_actor_ref, %Threadline.Semantics.ActorRef{type: :user, id: "123"})
          |> get("/audit/exports/download/#{job.id}")

        assert conn.status == 404
        assert response(conn, 404) =~ "Export download is not available"
      end

      @tag :phase268
      test "returns 400 if job_id is invalid", %{conn: conn} do
        conn =
          conn
          |> assign(:threadline_actor_ref, %Threadline.Semantics.ActorRef{type: :user, id: "123"})
          |> get("/audit/exports/download/not-a-uuid")

        assert conn.status == 400
        assert response(conn, 400) =~ "Invalid job ID"
      end

      @tag :phase268
      test "returns 410 when a completed export has expired", %{conn: conn} do
        job =
          insert_export_job!(%{
            status: "completed",
            query_params: %{"format" => "csv"},
            file_path: "expired.csv",
            actor_ref: %Threadline.Semantics.ActorRef{type: :user, id: "123"},
            expires_at:
              DateTime.utc_now() |> DateTime.add(-60, :second) |> DateTime.truncate(:microsecond)
          })

        conn =
          conn
          |> assign(:threadline_actor_ref, %Threadline.Semantics.ActorRef{type: :user, id: "123"})
          |> get("/audit/exports/download/#{job.id}")

        assert conn.status == 410
        assert response(conn, 410) =~ "no longer available"
      end

      @tag :phase268
      test "serves the configured storage export and ignores a default-schema sentinel", %{
        conn: conn,
        export_dir: export_dir
      } do
        ensure_storage_schema!("audit")
        Application.put_env(:threadline, :storage_schema, "audit")

        job_id = Ecto.UUID.generate()
        audit_file = "#{job_id}-audit.csv"
        default_file = "#{job_id}-default.csv"
        File.write!(Path.join(export_dir, audit_file), "schema,row\naudit,1")
        File.write!(Path.join(export_dir, default_file), "schema,row\nthreadline,1")

        insert_export_job!(
          %{
            id: job_id,
            status: "completed",
            query_params: %{"format" => "csv"},
            file_path: default_file,
            actor_ref: %Threadline.Semantics.ActorRef{type: :user, id: "123"}
          },
          "threadline"
        )

        insert_export_job!(
          %{
            id: job_id,
            status: "completed",
            query_params: %{"format" => "csv"},
            file_path: audit_file,
            actor_ref: %Threadline.Semantics.ActorRef{type: :user, id: "123"}
          },
          "audit"
        )

        conn =
          conn
          |> assign(:threadline_actor_ref, %Threadline.Semantics.ActorRef{type: :user, id: "123"})
          |> get("/audit/exports/download/#{job_id}")

        assert conn.status == 200
        assert response(conn, 200) == "schema,row\naudit,1"
      end

      @tag :phase268
      test "wrong actor remains denied when a default-schema sentinel would match", %{conn: conn} do
        ensure_storage_schema!("audit")
        Application.put_env(:threadline, :storage_schema, "audit")

        job_id = Ecto.UUID.generate()

        insert_export_job!(
          %{
            id: job_id,
            status: "completed",
            query_params: %{"format" => "csv"},
            file_path: "default-visible.csv",
            actor_ref: %Threadline.Semantics.ActorRef{type: :user, id: "123"}
          },
          "threadline"
        )

        insert_export_job!(
          %{
            id: job_id,
            status: "completed",
            query_params: %{"format" => "csv"},
            file_path: "audit-hidden.csv",
            actor_ref: %Threadline.Semantics.ActorRef{type: :user, id: "999"}
          },
          "audit"
        )

        conn =
          conn
          |> assign(:threadline_actor_ref, %Threadline.Semantics.ActorRef{type: :user, id: "123"})
          |> get("/audit/exports/download/#{job_id}")

        assert conn.status == 404
        assert response(conn, 404) =~ "Export not found"
      end
    end

    defp insert_export_job!(attrs, storage_schema \\ "threadline") do
      @repo.insert!(
        struct(ExportJob, attrs),
        repo_opts(storage_schema)
      )
    end
  end

  defmodule Threadline.OperatorSurface.ExportControllerScopedBoundaryTest do
    @moduledoc false
    use ExUnit.Case, async: false

    import Phoenix.ConnTest
    import Threadline.OperatorSurfaceCase, only: [start_endpoint!: 1]
    import Plug.Conn, only: [assign: 3, get_resp_header: 2]
    import Threadline.StorageSchemaCase

    alias Threadline.Governance.ExportJob
    alias Threadline.OperatorSurface.ExportControllerTest.LookupTripwireEndpoint
    alias Threadline.OperatorSurface.ExportControllerTest.RecordingStorageStub
    alias Threadline.Semantics.ActorRef
    alias Threadline.Test.Repo

    @endpoint LookupTripwireEndpoint

    setup_all do
      start_endpoint!(@endpoint)
      :ok
    end

    setup do
      clean_storage_schemas!()
      previous_storage_schema = Application.get_env(:threadline, :storage_schema)
      previous_storage_adapter = Application.get_env(:threadline, :storage_adapter)

      on_exit(fn ->
        restore_env(:storage_schema, previous_storage_schema)
        restore_env(:storage_adapter, previous_storage_adapter)
      end)

      Application.put_env(:threadline, :storage_adapter, RecordingStorageStub)
      with_test_env(:phase268_lookup_scope, :ok)
      with_test_env(:phase268_lookup_notify_pid, self())
      with_test_env(:phase268_storage_notify_pid, self())

      {:ok, conn: build_conn()}
    end

    @tag :phase268
    test "nil scope with a tripwire callback still looks up and delivers an actor-owned job", %{
      conn: conn
    } do
      actor = %ActorRef{type: :user, id: "phase268-actor"}
      job = insert_export_job!(actor)

      conn =
        conn
        |> assign(:threadline_actor_ref, actor)
        |> get("/audit_lookup_tripwire/exports/download/#{job.id}")

      assert conn.status == 302

      assert get_resp_header(conn, "location") == [
               "https://downloads.example.test/phase268/phase268-export.csv"
             ]

      assert_receive {:phase268_job_lookup, job_id}
      assert job_id == job.id
      assert_receive {:phase268_storage_path, "phase268-export.csv"}
      assert_receive {:phase268_storage_download_url, "phase268-export.csv"}
    end

    @tag :phase268
    test "scoped matching-actor download returns opaque not-found before lookup or storage", %{
      conn: conn
    } do
      actor = %ActorRef{type: :user, id: "phase268-actor"}
      job = insert_export_job!(actor)
      Application.put_env(:threadline, :phase268_lookup_scope, {:ok, false})

      conn =
        conn
        |> assign(:threadline_actor_ref, actor)
        |> get("/audit_lookup_tripwire/exports/download/#{job.id}")

      assert conn.status == 404
      assert response(conn, 404) == "Export not found"
      assert get_resp_header(conn, "content-disposition") == []
      assert get_resp_header(conn, "location") == []
      refute_receive {:phase268_job_lookup, _job_id}, 0
      refute_receive {:phase268_storage_path, _file_path}, 0
      refute_receive {:phase268_storage_download_url, _file_path}, 0
    end

    @tag :phase268
    test "scoped malformed job identifiers remain opaque before UUID parsing", %{conn: conn} do
      Application.put_env(:threadline, :phase268_lookup_scope, {:ok, %{source: "support"}})

      conn =
        conn
        |> assign(:threadline_actor_ref, %ActorRef{type: :user, id: "phase268-actor"})
        |> get("/audit_lookup_tripwire/exports/download/not-a-uuid")

      assert conn.status == 404
      assert response(conn, 404) == "Export not found"
      refute_receive {:phase268_job_lookup, _job_id}, 0
      refute_receive {:phase268_storage_path, _file_path}, 0
      refute_receive {:phase268_storage_download_url, _file_path}, 0
    end

    @tag :phase268
    test "source contract checks scoped denial before job lookup and storage delivery" do
      source = File.read!("lib/threadline/operator_surface/controllers/export_controller.ex")

      [_, tail] =
        String.split(
          source,
          ~S|def download(conn, %{"job_id" => job_id}) do|,
          parts: 2
        )

      [download, _] = String.split(tail, "\n    defp owned_by_requester?", parts: 2)

      scope_position = source_position(download, "conn.assigns[:threadline_scope]")
      lookup_position = source_position(download, "fetch_export_job(repo, uuid, storage_schema)")
      delivery_position = source_position(download, "deliver_export(conn, job)")

      assert is_integer(scope_position)
      assert is_integer(lookup_position)
      assert is_integer(delivery_position)
      assert scope_position < lookup_position
      assert scope_position < delivery_position
    end

    defp insert_export_job!(actor) do
      Repo.insert!(
        %ExportJob{
          status: "completed",
          query_params: %{"format" => "csv"},
          file_path: "phase268-export.csv",
          actor_ref: actor
        },
        repo_opts()
      )
    end

    defp with_test_env(key, value) do
      previous = Application.get_env(:threadline, key)
      Application.put_env(:threadline, key, value)
      on_exit(fn -> restore_env(key, previous) end)
    end

    defp restore_env(key, nil), do: Application.delete_env(:threadline, key)
    defp restore_env(key, value), do: Application.put_env(:threadline, key, value)

    defp source_position(source, needle) do
      case :binary.match(source, needle) do
        {position, _length} -> position
        :nomatch -> nil
      end
    end
  end

  defmodule Threadline.OperatorSurface.ExportControllerScopedTest do
    @moduledoc false
    use ExUnit.Case, async: false

    import Phoenix.ConnTest
    import Threadline.OperatorSurfaceCase, only: [start_endpoint!: 1]
    import Threadline.StorageSchemaCase

    alias Threadline.Capture.{AuditChange, AuditTransaction}

    @endpoint Threadline.OperatorSurface.ExportControllerTest.ScopedEndpoint
    @repo Threadline.Test.Repo

    setup_all do
      start_endpoint!(@endpoint)
      :ok
    end

    setup do
      clean_storage_schemas!()
      {:ok, conn: build_conn()}
    end

    @tag :phase268
    test "scoped CSV JSON and NDJSON exports only return rows allowed by scope_query_fn", %{
      conn: conn
    } do
      seed_changes!(1, table: "support_posts", source: "support")
      seed_changes!(1, table: "admin_posts", source: "admin")

      for format <- ~w(csv json ndjson) do
        scoped_conn =
          get(
            conn,
            "/audit_scoped/exports/changes.#{format}?from=2020-01-01T00:00&to=2099-01-01T00:00"
          )

        body = response(scoped_conn, 200)

        assert body =~ "support_posts"
        refute body =~ "admin_posts"
      end
    end

    defp seed_changes!(n, opts) when n > 0 do
      table = Keyword.fetch!(opts, :table)
      source = Keyword.get(opts, :source, "support")

      txn =
        @repo.insert!(
          AuditTransaction.changeset(%{
            txid: :rand.uniform(1_000_000_000),
            occurred_at: DateTime.utc_now(),
            source: source
          }),
          repo_opts()
        )

      now = DateTime.utc_now() |> DateTime.truncate(:microsecond)

      for i <- 1..n do
        @repo.insert!(
          AuditChange.changeset(%{
            transaction_id: txn.id,
            table_schema: "public",
            table_name: table,
            table_pk: %{"id" => "#{i}"},
            op: "insert",
            data_after: %{"i" => i},
            captured_at: now
          }),
          repo_opts()
        )
      end
    end
  end

  defmodule Threadline.OperatorSurface.ExportControllerScopeNoFnTest do
    @moduledoc """
    D-20 fail-closed matrix (233-04 Task 2): an export mount whose
    authorize_fn returns a non-nil scope with no scope_query_fn configured
    must never stream unscoped rows — it raises instead of returning 200.
    """

    use ExUnit.Case, async: false

    import Phoenix.ConnTest
    import Threadline.OperatorSurfaceCase, only: [start_endpoint!: 1]
    import Threadline.StorageSchemaCase

    alias Threadline.Capture.{AuditChange, AuditTransaction}

    @endpoint Threadline.OperatorSurface.ExportControllerTest.ScopeNoFnEndpoint
    @repo Threadline.Test.Repo

    setup_all do
      start_endpoint!(@endpoint)
      :ok
    end

    setup do
      clean_storage_schemas!()
      {:ok, conn: build_conn()}
    end

    test "a scope without a scope_query_fn raises instead of streaming unscoped rows", %{
      conn: conn
    } do
      txn =
        @repo.insert!(
          AuditTransaction.changeset(%{
            txid: :rand.uniform(1_000_000_000),
            occurred_at: DateTime.utc_now(),
            source: "support"
          }),
          repo_opts()
        )

      @repo.insert!(
        AuditChange.changeset(%{
          transaction_id: txn.id,
          table_schema: "public",
          table_name: "support_posts",
          table_pk: %{"id" => "1"},
          op: "insert",
          data_after: %{"i" => 1},
          captured_at: DateTime.utc_now()
        }),
        repo_opts()
      )

      assert_raise ArgumentError, ~r/:scope_query_fn/, fn ->
        get(
          conn,
          "/audit_export_scope_no_fn/exports/changes.csv?from=2020-01-01T00:00&to=2099-01-01T00:00"
        )
      end
    end
  end

  defmodule Threadline.OperatorSurface.ExportControllerDeniedTest do
    @moduledoc false
    use ExUnit.Case, async: false

    import Phoenix.ConnTest
    import Threadline.OperatorSurfaceCase, only: [start_endpoint!: 1]

    @endpoint Threadline.OperatorSurface.ExportControllerTest.DeniedEndpoint

    setup_all do
      start_endpoint!(@endpoint)
      :ok
    end

    test "direct export denial returns a plain-text 403 forbidden response", %{conn: conn} do
      conn =
        get(
          conn,
          "/audit_denied/exports/changes.csv?from=2020-01-01T00:00&to=2099-01-01T00:00&table=posts"
        )

      assert conn.status == 403
      assert response(conn, 403) == "forbidden"
    end

    test "direct JSON and NDJSON exports are also guarded by ExportAuthPlug", %{conn: conn} do
      json_conn = get(conn, "/audit_denied/exports/changes.json?table=posts")
      ndjson_conn = get(conn, "/audit_denied/exports/changes.ndjson?table=posts")

      assert json_conn.status == 403
      assert response(json_conn, 403) == "forbidden"

      assert ndjson_conn.status == 403
      assert response(ndjson_conn, 403) == "forbidden"
    end

    setup do
      {:ok, conn: build_conn()}
    end
  end

  defmodule Threadline.OperatorSurface.ExportControllerActorBridgeTest do
    @moduledoc false
    use ExUnit.Case, async: false

    import Phoenix.ConnTest
    import Threadline.OperatorSurfaceCase, only: [start_endpoint!: 1]
    import Plug.Conn
    import Threadline.StorageSchemaCase

    alias Threadline.Governance.ExportJob
    alias Threadline.Semantics.ActorRef
    alias Threadline.Storage.Local
    alias Threadline.Test.Repo

    @endpoint Threadline.OperatorSurface.ExportControllerTest.ActorEndpoint

    setup_all do
      start_endpoint!(@endpoint)
      :ok
    end

    setup do
      clean_storage_schemas!()
      Application.put_env(:threadline, :storage_adapter, Threadline.Storage.Local)
      {:ok, conn: build_conn()}
    end

    test "documented actor_fn owns completed downloads and denies other or missing actors", %{
      conn: conn
    } do
      actor = %ActorRef{type: :user, id: "actor-a"}
      {:ok, file_id} = Local.put("actor-owned export")

      job =
        Repo.insert!(
          %ExportJob{
            status: "completed",
            query_params: %{},
            file_path: file_id,
            actor_ref: actor
          },
          repo_opts()
        )

      owner_conn =
        conn
        |> put_req_header("x-test-actor-id", "actor-a")
        |> get("/audit_actor/exports/download/#{job.id}")

      assert owner_conn.status == 200
      assert response(owner_conn, 200) == "actor-owned export"

      other_conn =
        build_conn()
        |> put_req_header("x-test-actor-id", "actor-b")
        |> get("/audit_actor/exports/download/#{job.id}")

      assert other_conn.status == 404

      missing_conn = get(build_conn(), "/audit_actor/exports/download/#{job.id}")
      assert missing_conn.status == 404
    end

    test "anonymous requests cannot download legacy anonymous-owned exports", %{conn: conn} do
      anonymous_actor = %ActorRef{type: :anonymous, id: nil}
      {:ok, file_id} = Local.put("anonymous-owned export")
      on_exit(fn -> Local.delete(file_id) end)

      job =
        Repo.insert!(
          %ExportJob{
            status: "completed",
            query_params: %{},
            file_path: file_id,
            actor_ref: anonymous_actor
          },
          repo_opts()
        )

      anonymous_conn =
        conn
        |> put_req_header("x-test-actor-id", "anonymous")
        |> get("/audit_actor/exports/download/#{job.id}")

      assert anonymous_conn.status == 404
      assert response(anonymous_conn, 404) == "Export not found"
    end
  end
end
