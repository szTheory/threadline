if Code.ensure_loaded?(Phoenix.LiveView) do
  defmodule Threadline.OperatorSurface.RowHistoryLiveTest.FakeUser do
    use Ecto.Schema

    @primary_key {:id, :string, autogenerate: false}
    schema "users" do
      field(:name, :string)
    end
  end

  defmodule Threadline.OperatorSurface.RowHistoryLiveTest.FakeTicketReply do
    use Ecto.Schema

    @primary_key {:id, :string, autogenerate: false}
    schema "ticket_replies" do
      field(:body, :string)
    end
  end

  defmodule Threadline.OperatorSurface.RowHistoryLiveTest.FakeTicketTag do
    use Ecto.Schema

    @primary_key false
    schema "ticket_tags" do
      field(:ticket_id, :string, primary_key: true)
      field(:tag_id, :string, primary_key: true)
    end
  end

  defmodule Threadline.OperatorSurface.RowHistoryLiveTest.Router do
    use Threadline.OperatorSurfaceTest.Router

    scope "/" do
      pipe_through(:browser)

      Threadline.OperatorSurface.Router.threadline_operator_surface("/audit",
        adopter_acknowledges_unauthenticated: true,
        schemas: %{
          "ticket_replies" => Threadline.OperatorSurface.RowHistoryLiveTest.FakeTicketReply,
          "ticket_tags" => Threadline.OperatorSurface.RowHistoryLiveTest.FakeTicketTag,
          "users" => Threadline.OperatorSurface.RowHistoryLiveTest.FakeUser
        }
      )
    end
  end

  defmodule Threadline.OperatorSurface.RowHistoryLiveTest.ScopedRouter do
    use Threadline.OperatorSurfaceTest.Router

    import Ecto.Query

    scope "/" do
      pipe_through(:browser)

      Threadline.OperatorSurface.Router.threadline_operator_surface("/audit_scoped",
        authorize_fn: &__MODULE__.auth/1,
        scope_query_fn: &__MODULE__.scope_operator_query/3,
        schemas: %{"users" => Threadline.OperatorSurface.RowHistoryLiveTest.FakeUser}
      )
    end

    def auth(_socket), do: {:ok, %{source: "support", access: :support_read_only}}

    def scope_operator_query(query, %{source: source}, %{surface: :row_history}) do
      source_txn_ids =
        from(at in Threadline.Capture.AuditTransaction,
          where: at.source == ^source,
          select: at.id
        )

      from(ac in query, where: ac.transaction_id in subquery(source_txn_ids))
    end

    def scope_operator_query(query, _scope, _context), do: query
  end

  defmodule Threadline.OperatorSurface.RowHistoryLiveTest.Endpoint do
    use Threadline.OperatorSurfaceTest.Endpoint,
      router: Threadline.OperatorSurface.RowHistoryLiveTest.Router
  end

  defmodule Threadline.OperatorSurface.RowHistoryLiveTest.ScopedEndpoint do
    use Threadline.OperatorSurfaceTest.Endpoint,
      router: Threadline.OperatorSurface.RowHistoryLiveTest.ScopedRouter
  end

  defmodule Threadline.OperatorSurface.RowHistoryLiveTest do
    alias Threadline.Test.Txid
    use ExUnit.Case, async: false

    use Threadline.OperatorSurfaceCase,
      endpoint: Threadline.OperatorSurface.RowHistoryLiveTest.Endpoint

    import Threadline.StorageSchemaCase

    alias Threadline.Capture.{AuditChange, AuditTransaction}
    alias Threadline.Test.Repo

    setup_all do
      start_endpoint!(@endpoint)
      start_endpoint!(Threadline.OperatorSurface.RowHistoryLiveTest.ScopedEndpoint)
      :ok
    end

    setup do
      Repo.delete_all(AuditChange, repo_opts())
      Repo.delete_all(AuditTransaction, repo_opts())
      Repo.delete_all(Threadline.Semantics.AuditAction, repo_opts())
      {:ok, conn: Phoenix.ConnTest.build_conn()}
    end

    defp assert_single_h1(html, text) do
      assert Regex.scan(~r/<h1\b[^>]*>\s*#{Regex.escape(text)}\s*<\/h1>/, html) |> length() == 1
      assert Regex.scan(~r/<h1\b/, html) |> length() == 1
    end

    @tag :snapshot_intent
    test "invalid explicit snapshot time is visible and never queries a substituted latest snapshot",
         %{conn: conn} do
      at = ~U[2026-10-03 12:00:00.000000Z]
      txn = insert_transaction(%{occurred_at: at})

      insert_change(txn, %{
        table_pk: %{"id" => "snapshot-intent"},
        data_after: %{"id" => "snapshot-intent", "name" => "Latest must not be substituted"},
        captured_at: at
      })

      handler = {__MODULE__, make_ref()}
      event = Repo.config()[:telemetry_prefix] ++ [:query]
      :ok = :telemetry.attach(handler, event, &__MODULE__.observe_snapshot_query/4, self())
      on_exit(fn -> :telemetry.detach(handler) end)

      assert {:ok, lv, _html} = live(conn, "/audit/rows/users/snapshot-intent?as_of=not-a-date")
      assert has_element?(lv, "[role=alert]", "This snapshot time is invalid.")
      assert has_element?(lv, "[role=alert] a", "View latest snapshot")
      refute has_element?(lv, "h4", "Snapshot as of")
      refute has_element?(lv, ".tl-subview__panel", "Latest must not be substituted")
      refute_receive {:snapshot_query, _}, 100

      # Positive control: the same observer must see the actual supported read.
      assert {:ok, valid, _} =
               live(conn, "/audit/rows/users/snapshot-intent?as_of=2026-10-03T12%3A00%3A00Z")

      assert has_element?(valid, ".tl-subview__panel", "Latest must not be substituted")
      assert_receive {:snapshot_query, _}, 1000
    end

    @tag :snapshot_intent
    test "clearing an explicit time keeps blank intent and retained filters", %{conn: conn} do
      at = ~U[2026-10-03 12:00:00.000000Z]
      txn = insert_transaction(%{occurred_at: at})

      insert_change(txn, %{
        table_pk: %{"id" => "snapshot-clear"},
        data_after: %{"id" => "snapshot-clear", "name" => "Current captured value"},
        captured_at: at
      })

      assert {:ok, lv, _} =
               live(
                 conn,
                 "/audit/rows/users/snapshot-clear?origin=timeline&from=&table=users&as_of=2026-10-03T14%3A00%3A00%2B02%3A00"
               )

      assert has_element?(lv, ".tl-subview__panel", "Current captured value")
      lv |> element("#row-history-as-of-form") |> render_change(%{"as_of" => ""})
      assert_patch(lv, "/audit/rows/users/snapshot-clear?origin=timeline&from=&table=users")
      refute has_element?(lv, "[role=alert]", "This snapshot time is invalid.")
    end

    def observe_snapshot_query(_event, _measurements, metadata, pid) do
      if is_binary(metadata[:query]) and String.contains?(metadata.query, ~s("captured_at" <=)) do
        send(pid, {:snapshot_query, metadata.query})
      end
    end

    test "first-class row-history route renders its semantic shell without a transaction id", %{
      conn: conn
    } do
      captured_at = ~U[2026-10-03 12:00:00.000000Z]
      txn = insert_transaction(%{occurred_at: captured_at})

      insert_change(txn, %{
        table_name: "ticket_replies",
        table_pk: %{"id" => "reply-1"},
        data_after: %{"id" => "reply-1", "body" => "Customer-visible answer"},
        changed_fields: ["id", "body"],
        captured_at: captured_at
      })

      assert {:ok, lv, html} = live(conn, "/audit/rows/ticket_replies/reply-1")

      assert_single_h1(html, "Row history")
      assert html =~ ~s|class="tl-detail-header|
      assert html =~ "ticket_replies / reply-1"
      assert has_element?(lv, ".threadline-ui #tl-main")
      assert has_element?(lv, "h1", "Row history")
      assert has_element?(lv, ~s|a[href="/audit/timeline"]|, "Timeline")

      assert has_element?(
               lv,
               ~s|[data-testid="row-history-drawer"]|,
               "Row history: ticket_replies"
             )

      refute has_element?(lv, "[data-earned-flow]")
      refute has_element?(lv, "[data-persona]")
      refute has_element?(lv, "[data-jtbd]")
      assert html =~ "tl-row-history-drawer__snapshot-time"
      assert html =~ "Customer-visible answer"
      refute html =~ "/transactions/"
    end

    test "snapshot before audit horizon names the row snapshot and next action", %{conn: conn} do
      captured_at = ~U[2026-10-03 12:00:00.000000Z]
      before_horizon = DateTime.add(captured_at, -60, :second)
      txn = insert_transaction(%{occurred_at: captured_at})

      insert_change(txn, %{
        table_name: "users",
        table_pk: %{"id" => "row-before-horizon"},
        data_after: %{"id" => "row-before-horizon", "name" => "Later Value"},
        changed_fields: ["id", "name"],
        captured_at: captured_at
      })

      assert {:ok, _lv, html} =
               live(
                 conn,
                 "/audit/rows/users/row-before-horizon?as_of=#{DateTime.to_iso8601(before_horizon)}"
               )

      assert html =~ "tl-row-history-drawer__snapshot-time"
      assert html =~ "This row snapshot did not exist at the selected time."
      assert html =~ "Choose a later point in row history."
      refute html =~ "Record did not exist at this time."
    end

    test "a record with no history says that none is recorded", %{conn: conn} do
      for path <- [
            "/audit/rows/users/never-written",
            "/audit/rows/users/never-written?as_of=2026-10-03T12:00:00Z"
          ] do
        assert {:ok, lv, html} = live(conn, path)

        assert has_element?(
                 lv,
                 ".tl-row-history-drawer__snapshot-note",
                 "No changes are recorded for this record."
               )

        refute html =~ "did not exist at the selected time"
        refute html =~ "Choose a later point in row history."
      end
    end

    test "deleted snapshot state names the row snapshot and next action", %{conn: conn} do
      created_at = ~U[2026-10-03 12:00:00.000000Z]
      deleted_at = DateTime.add(created_at, 60, :second)
      created_txn = insert_transaction(%{occurred_at: created_at})
      deleted_txn = insert_transaction(%{occurred_at: deleted_at})

      insert_change(created_txn, %{
        table_name: "users",
        table_pk: %{"id" => "row-deleted-state"},
        data_after: %{"id" => "row-deleted-state", "name" => "Before Delete"},
        changed_fields: ["id", "name"],
        captured_at: created_at
      })

      insert_change(deleted_txn, %{
        table_name: "users",
        table_pk: %{"id" => "row-deleted-state"},
        op: "delete",
        data_after: nil,
        changed_fields: nil,
        changed_from: nil,
        captured_at: deleted_at
      })

      assert {:ok, _lv, html} =
               live(
                 conn,
                 "/audit/rows/users/row-deleted-state?as_of=#{DateTime.to_iso8601(deleted_at)}"
               )

      assert html =~ "tl-row-history-drawer__snapshot-time"
      assert html =~ "This row snapshot was deleted at the selected time."
      assert html =~ "Choose an earlier point in row history."
      refute html =~ "Record was deleted at this time."
    end

    test "a reply's row history shows its snapshot and timeline", %{conn: conn} do
      at = ~U[2026-10-03 12:00:00.000000Z]
      txn = insert_transaction(%{occurred_at: at})

      insert_change(txn, %{
        table_name: "ticket_replies",
        table_pk: %{"id" => "reply-snapshot"},
        op: "insert",
        data_after: %{
          "id" => "reply-snapshot",
          "body" => "Thanks — we're closing this out.",
          "internal_note_body" => "[REDACTED]"
        },
        changed_fields: nil,
        captured_at: at
      })

      assert {:ok, lv, html} = live(conn, "/audit/rows/ticket_replies/reply-snapshot")

      assert html =~ "Row history: ticket_replies"

      assert has_element?(
               lv,
               ".tl-row-history-drawer__snapshot",
               "Thanks — we're closing this out."
             )

      assert has_element?(lv, ".tl-row-history-drawer__snapshot", "[REDACTED]")
      assert has_element?(lv, ".tl-subview__panel", "Row timeline")
      assert has_element?(lv, "#row-history-as-of-form", "View snapshot at")
    end

    test "a key with two parts cannot be read by one value", %{conn: conn} do
      assert {:ok, lv, _html} = live(conn, "/audit/rows/ticket_tags/4521")

      assert has_element?(lv, "[role=alert]", "Row history could not be loaded for this key:")

      assert has_element?(
               lv,
               "[role=alert]",
               "got a single value; pass a map or keyword list with every key field"
             )

      refute has_element?(lv, "button", "Retry row history")
    end

    test "a long record id is shortened in the title and kept whole for copying", %{conn: conn} do
      record_id = "enterprise-apac-import-2026-05-26-ja-JP-reply-260491"

      assert {:ok, lv, html} = live(conn, "/audit/rows/users/#{record_id}")

      assert html =~ "users / enterprise-apa"
      assert has_element?(lv, ~s([data-tl-copy="#{record_id}"]))
    end

    test "unmapped table renders mapped-schema error without raising", %{conn: conn} do
      assert {:ok, _lv, html} = live(conn, "/audit/rows/not_mapped/row-1")

      assert html =~
               "Row history isn’t set up for not_mapped. Ask your developers to add it to the operator surface’s schemas option."

      refute html =~ "auth plug"
    end

    test "row-history component does not create atoms from untrusted route input" do
      source = File.read!("lib/threadline/operator_surface/live/row_history_component.ex")

      refute source =~ "String.to_atom("
      refute source =~ "String.to_existing_atom(assigns.table)"
      refute source =~ "String.to_existing_atom(table)"
    end

    test "first-class as_of changes patch under /rows and close returns to timeline", %{
      conn: conn
    } do
      captured_at = ~U[2026-10-03 12:00:00.000000Z]
      txn = insert_transaction(%{occurred_at: captured_at})

      insert_change(txn, %{
        table_name: "users",
        table_pk: %{"id" => "row-path-1"},
        data_after: %{"id" => "row-path-1", "name" => "Path Value"},
        changed_fields: ["id", "name"],
        captured_at: captured_at
      })

      assert {:ok, lv, html} = live(conn, "/audit/rows/users/row-path-1")
      assert html =~ ~s|href="/audit/timeline"|

      render_change(element(lv, "form[phx-change='update-as-of']"), %{
        "as_of" => "2026-10-03T12:00"
      })

      assert_patch(lv, "/audit/rows/users/row-path-1?as_of=2026-10-03T12%3A00%3A00Z")
    end

    test "timeline origin preserves validated filters separately from row identity", %{
      conn: conn
    } do
      captured_at = ~U[2026-10-03 12:00:00.000000Z]
      txn = insert_transaction(%{occurred_at: captured_at})

      insert_change(txn, %{
        table_name: "ticket_replies",
        table_pk: %{"id" => "row-context"},
        data_after: %{"id" => "row-context", "name" => "Context Value"},
        changed_fields: ["id", "name"],
        captured_at: captured_at
      })

      path =
        "/audit/rows/ticket_replies/row-context?origin=timeline&from=2020-01-01T00:00:00" <>
          "&to=2099-01-01T00:00:00&table_schema=support&table=tickets" <>
          "&actor_kind=service_account&actor_id=sync-42&correlation_id=rel-42&private_scope=secret"

      assert {:ok, lv, html} = live(conn, path)

      assert html =~
               ~s|href="/audit/timeline?from=2020-01-01T00%3A00%3A00&amp;to=2099-01-01T00%3A00%3A00&amp;table_schema=support&amp;table=tickets&amp;actor_kind=service_account&amp;actor_id=sync-42&amp;correlation_id=rel-42"|

      assert html =~
               ~s|href="/audit/rows/ticket_replies/row-context?origin=timeline&amp;from=2020-01-01T00%3A00%3A00&amp;to=2099-01-01T00%3A00%3A00&amp;table_schema=support&amp;table=tickets&amp;actor_kind=service_account&amp;actor_id=sync-42&amp;correlation_id=rel-42&amp;as_of=2026-10-03T12%3A00%3A00.000000Z"|

      assert html =~ "Row history - ticket_replies"
      refute html =~ "Row history - tickets"

      refute html =~ "private_scope"

      render_change(element(lv, "form[phx-change='update-as-of']"), %{
        "as_of" => "2026-10-03T12:00"
      })

      assert_patch(
        lv,
        "/audit/rows/ticket_replies/row-context?origin=timeline&from=2020-01-01T00%3A00%3A00&to=2099-01-01T00%3A00%3A00&table_schema=support&table=tickets&actor_kind=service_account&actor_id=sync-42&correlation_id=rel-42&as_of=2026-10-03T12%3A00%3A00Z"
      )
    end

    test "unsupported retained row-history intent is disclosed without inventing a direct-entry warning",
         %{conn: conn} do
      for query <- [
            "origin=timeline&unsupported_only=private-value",
            "origin=unknown&correlation_id=private-value"
          ] do
        {:ok, lv, _html} = live(conn, "/audit/rows/users/context-row?#{query}")

        assert has_element?(
                 lv,
                 "[role=status]",
                 "Some Timeline filters could not be restored. Return to Timeline to choose filters before continuing."
               )

        assert has_element?(lv, ~s(a[href="/audit/timeline"]))
      end

      for query <- ["", "?origin=timeline&from="] do
        {:ok, lv, _html} = live(conn, "/audit/rows/users/context-row#{query}")

        refute has_element?(
                 lv,
                 "[role=status]",
                 "Some Timeline filters could not be restored. Return to Timeline to choose filters before continuing."
               )
      end
    end

    test "invalid timeline filters discard the entire retained context", %{conn: conn} do
      captured_at = ~U[2026-10-03 12:00:00.000000Z]
      txn = insert_transaction(%{occurred_at: captured_at})

      insert_change(txn, %{
        table_name: "users",
        table_pk: %{"id" => "row-invalid-context"},
        data_after: %{"id" => "row-invalid-context", "name" => "Context Value"},
        changed_fields: ["id", "name"],
        captured_at: captured_at
      })

      assert {:ok, lv, html} =
               live(
                 conn,
                 "/audit/rows/users/row-invalid-context?origin=timeline&table=users&actor_kind=service&actor_id=sync-42&private_scope=secret"
               )

      assert html =~ ~s|href="/audit/timeline"|
      assert html =~ ~s|href="/audit/rows/users/row-invalid-context?as_of=|
      refute html =~ "actor_kind"
      refute html =~ "private_scope"

      assert has_element?(
               lv,
               "[role=status]",
               "Some Timeline filters could not be restored. Return to Timeline to choose filters before continuing."
             )
    end

    test "explicit empty from marker survives row-history as-of changes", %{conn: conn} do
      captured_at = ~U[2026-10-03 12:00:00.000000Z]
      txn = insert_transaction(%{occurred_at: captured_at})

      insert_change(txn, %{
        table_name: "ticket_replies",
        table_pk: %{"id" => "reply-blank"},
        data_after: %{"id" => "reply-blank", "body" => "Blank marker"},
        changed_fields: ["id", "body"],
        captured_at: captured_at
      })

      assert {:ok, lv, html} =
               live(conn, "/audit/rows/ticket_replies/reply-blank?origin=timeline&from=")

      assert html =~ ~s|href="/audit/timeline?from="|

      assert html =~
               ~s|href="/audit/rows/ticket_replies/reply-blank?origin=timeline&amp;from=&amp;as_of=2026-10-03T12%3A00%3A00.000000Z"|

      render_change(element(lv, "form[phx-change='update-as-of']"), %{
        "as_of" => "2026-10-03T12:00"
      })

      assert_patch(
        lv,
        "/audit/rows/ticket_replies/reply-blank?origin=timeline&from=&as_of=2026-10-03T12%3A00%3A00Z"
      )
    end

    test "unknown row-history origin discards supplied return state", %{conn: conn} do
      assert {:ok, _lv, html} =
               live(
                 conn,
                 "/audit/rows/users/row-unknown?origin=https%3A%2F%2Fevil.example&table=users&private_scope=secret"
               )

      assert html =~ ~s|href="/audit/timeline"|
      refute html =~ "evil.example"
      refute html =~ "private_scope"
    end

    test "first-class row-history path preserves slash-containing record ids", %{conn: conn} do
      captured_at = ~U[2026-10-03 12:00:00.000000Z]
      txn = insert_transaction(%{occurred_at: captured_at})

      insert_change(txn, %{
        table_name: "users",
        table_pk: %{"id" => "tenant/row-1"},
        data_after: %{"id" => "tenant/row-1", "name" => "Segment Value"},
        changed_fields: ["id", "name"],
        captured_at: captured_at
      })

      assert {:ok, lv, html} = live(conn, "/audit/rows/users/tenant%2Frow-1")
      assert html =~ "Segment Value"
      assert html =~ ~s|href="/audit/rows/users/tenant%2Frow-1?as_of=2026-10-03T12%3A00%3A00|

      render_change(element(lv, "form[phx-change='update-as-of']"), %{
        "as_of" => "2026-10-03T12:00"
      })

      assert_patch(lv, "/audit/rows/users/tenant%2Frow-1?as_of=2026-10-03T12%3A00%3A00Z")
    end

    defp insert_transaction(attrs) do
      defaults = %{txid: Txid.next(), occurred_at: DateTime.utc_now()}

      Repo.insert!(
        AuditTransaction.changeset(Map.merge(defaults, attrs)),
        repo_opts()
      )
    end

    defp insert_change(transaction, attrs) do
      defaults = %{
        transaction_id: transaction.id,
        table_schema: "public",
        table_name: "users",
        table_pk: %{"id" => "row-1"},
        op: "update",
        data_after: %{"id" => "row-1", "name" => "Value"},
        changed_fields: ["name"],
        changed_from: %{"name" => "Old Value"},
        captured_at: DateTime.utc_now()
      }

      Repo.insert!(AuditChange.changeset(Map.merge(defaults, attrs)), repo_opts())
    end
  end

  defmodule Threadline.OperatorSurface.RowHistoryLiveScopedTest do
    alias Threadline.Test.Txid
    use ExUnit.Case, async: false

    use Threadline.OperatorSurfaceCase,
      endpoint: Threadline.OperatorSurface.RowHistoryLiveTest.ScopedEndpoint

    import Threadline.StorageSchemaCase

    alias Threadline.Capture.{AuditChange, AuditTransaction}
    alias Threadline.Test.Repo

    setup_all do
      start_endpoint!(@endpoint)
      :ok
    end

    setup do
      Repo.delete_all(AuditChange, repo_opts())
      Repo.delete_all(AuditTransaction, repo_opts())
      Repo.delete_all(Threadline.Semantics.AuditAction, repo_opts())
      {:ok, conn: Phoenix.ConnTest.build_conn()}
    end

    test "scoped first-class row history hides out-of-scope changes", %{conn: conn} do
      support_time = ~U[2026-10-03 12:00:00.000000Z]
      admin_time = DateTime.add(support_time, 60, :second)

      support_txn = insert_transaction(%{occurred_at: support_time, source: "support"})
      admin_txn = insert_transaction(%{occurred_at: admin_time, source: "admin"})

      insert_change(support_txn, %{
        table_pk: %{"id" => "row-scoped-live"},
        data_after: %{"id" => "row-scoped-live", "name" => "Scoped Alpha"},
        changed_fields: ["id", "name"],
        captured_at: support_time
      })

      insert_change(admin_txn, %{
        table_pk: %{"id" => "row-scoped-live"},
        data_after: %{"id" => "row-scoped-live", "name" => "Admin Secret"},
        changed_fields: ["name"],
        changed_from: %{"name" => "Scoped Alpha"},
        captured_at: admin_time
      })

      path =
        "/audit_scoped/rows/users/row-scoped-live?as_of=#{DateTime.to_iso8601(admin_time)}"

      assert {:ok, _lv, html} = live(conn, path)

      assert html =~ "Row history: users"
      assert html =~ "Scoped Alpha"
      refute html =~ "Admin Secret"
    end

    test "a support-scoped row history says the account only reads", %{conn: conn} do
      at = ~U[2026-10-03 12:00:00.000000Z]
      txn = insert_transaction(%{occurred_at: at, source: "support"})

      insert_change(txn, %{
        table_pk: %{"id" => "row-support-view"},
        data_after: %{"id" => "row-support-view", "name" => "Scoped Alpha"},
        captured_at: at
      })

      assert {:ok, lv, html} = live(conn, "/audit_scoped/rows/users/row-support-view")

      assert html =~ "Read-only support access"
      assert has_element?(lv, ".tl-subview__panel", "Row timeline")
      assert has_element?(lv, "#row-history-as-of-form", "View snapshot at")
    end

    # A scope can hide every change to a record, so an empty read does not show
    # that none exist. The drawer must also not differ between the two cases, or
    # it would tell this reader that there is something they cannot see.
    test "a scoped reader sees the same words for a hidden history and no history", %{conn: conn} do
      at = ~U[2026-10-03 12:00:00.000000Z]
      admin_txn = insert_transaction(%{occurred_at: at, source: "admin"})

      insert_change(admin_txn, %{
        table_pk: %{"id" => "row-hidden-live"},
        data_after: %{"id" => "row-hidden-live", "name" => "Admin Secret"},
        changed_fields: ["id", "name"],
        captured_at: at
      })

      for query <- ["", "?as_of=2026-10-03T12:00:00Z"],
          record_id <- ["row-hidden-live", "row-never-written"] do
        assert {:ok, lv, html} = live(conn, "/audit_scoped/rows/users/#{record_id}#{query}")

        assert has_element?(
                 lv,
                 ".tl-row-history-drawer__snapshot-note",
                 "No changes for this record are available in your current scope."
               )

        refute html =~ "No changes are recorded for this record."
        refute html =~ "did not exist at the selected time"
        refute html =~ "Admin Secret"
      end

      [hidden, absent] =
        for record_id <- ["row-hidden-live", "row-never-written"] do
          path = "/audit_scoped/rows/users/#{record_id}?as_of=2026-10-03T12:00:00Z"
          assert {:ok, lv, _html} = live(conn, path)

          lv
          |> element(~s([data-testid="row-history-drawer"]))
          |> render()
          |> String.replace(record_id, "RECORD")
        end

      assert hidden == absent
    end

    test "a scoped reader who picks a time before their first change is not told it did not exist",
         %{conn: conn} do
      admin_time = ~U[2026-10-03 12:00:00.000000Z]
      support_time = DateTime.add(admin_time, 60, :second)
      admin_txn = insert_transaction(%{occurred_at: admin_time, source: "admin"})
      support_txn = insert_transaction(%{occurred_at: support_time, source: "support"})

      insert_change(admin_txn, %{
        table_pk: %{"id" => "row-hidden-start"},
        data_after: %{"id" => "row-hidden-start", "name" => "Admin Secret"},
        changed_fields: ["id", "name"],
        captured_at: admin_time
      })

      for record_id <- ["row-hidden-start", "row-late-start"] do
        insert_change(support_txn, %{
          table_pk: %{"id" => record_id},
          data_after: %{"id" => record_id, "name" => "Scoped Alpha"},
          changed_fields: ["name"],
          captured_at: support_time
        })

        path = "/audit_scoped/rows/users/#{record_id}?as_of=2026-10-03T12:00:30Z"
        assert {:ok, lv, html} = live(conn, path)

        note = ".tl-row-history-drawer__snapshot-note"

        assert has_element?(
                 lv,
                 note,
                 "No changes up to the selected time are available in your current scope."
               )

        assert has_element?(lv, note, "Choose a later point in row history.")
        refute html =~ "did not exist at the selected time"
        refute html =~ "Admin Secret"
      end
    end

    defp insert_transaction(attrs) do
      defaults = %{txid: Txid.next(), occurred_at: DateTime.utc_now()}

      Repo.insert!(
        AuditTransaction.changeset(Map.merge(defaults, attrs)),
        repo_opts()
      )
    end

    defp insert_change(transaction, attrs) do
      defaults = %{
        transaction_id: transaction.id,
        table_schema: "public",
        table_name: "users",
        table_pk: %{"id" => "row-1"},
        op: "update",
        data_after: %{"id" => "row-1", "name" => "Value"},
        changed_fields: ["name"],
        changed_from: %{"name" => "Old Value"},
        captured_at: DateTime.utc_now()
      }

      Repo.insert!(AuditChange.changeset(Map.merge(defaults, attrs)), repo_opts())
    end
  end
end
