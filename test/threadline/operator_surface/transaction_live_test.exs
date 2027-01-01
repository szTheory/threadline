if Code.ensure_loaded?(Phoenix.LiveView) do
  defmodule Threadline.OperatorSurface.TransactionLiveTest.FakeUser do
    use Ecto.Schema

    @primary_key {:id, :string, autogenerate: false}
    schema "users" do
      field(:name, :string)
    end
  end

  defmodule Threadline.OperatorSurface.TransactionLiveTest.Router do
    use Threadline.OperatorSurfaceTest.Router

    scope "/" do
      pipe_through(:browser)

      Threadline.OperatorSurface.Router.threadline_operator_surface("/audit",
        adopter_acknowledges_unauthenticated: true
      )
    end
  end

  defmodule Threadline.OperatorSurface.TransactionLiveTest.ScopedRouter do
    use Threadline.OperatorSurfaceTest.Router

    import Ecto.Query

    scope "/" do
      pipe_through(:browser)

      Threadline.OperatorSurface.Router.threadline_operator_surface("/audit_scoped",
        authorize_fn: &__MODULE__.auth/1,
        scope_query_fn: &__MODULE__.scope_operator_query/3,
        schemas: %{"users" => Threadline.OperatorSurface.TransactionLiveTest.FakeUser}
      )
    end

    def auth(_socket), do: {:ok, %{source: "support"}}

    def scope_operator_query(query, %{source: source}, %{surface: :transaction_header}) do
      from(at in query, where: at.source == ^source)
    end

    def scope_operator_query(query, %{source: source}, %{surface: :transaction}) do
      where(query, [_ac, at], at.source == ^source)
    end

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

  defmodule Threadline.OperatorSurface.TransactionLiveTest.Endpoint do
    use Threadline.OperatorSurfaceTest.Endpoint,
      router: Threadline.OperatorSurface.TransactionLiveTest.Router
  end

  defmodule Threadline.OperatorSurface.TransactionLiveTest.FailedRouter do
    use Threadline.OperatorSurfaceTest.Router

    scope "/" do
      pipe_through(:browser)

      Threadline.OperatorSurface.Router.threadline_operator_surface("/audit_failed",
        authorize_fn: &__MODULE__.auth/1,
        scope_query_fn: &__MODULE__.fail_scope/3,
        schemas: %{"users" => Threadline.OperatorSurface.TransactionLiveTest.FakeUser}
      )
    end

    def auth(_socket), do: {:ok, %{source: "test"}}

    def fail_scope(_query, _scope, context) do
      if pid = Process.whereis(:threadline_scope_probe),
        do: send(pid, {:scope_called, context.surface})

      raise DBConnection.ConnectionError, "synthetic transaction read failure"
    end
  end

  defmodule Threadline.OperatorSurface.TransactionLiveTest.FailedEndpoint do
    use Threadline.OperatorSurfaceTest.Endpoint,
      router: Threadline.OperatorSurface.TransactionLiveTest.FailedRouter
  end

  defmodule Threadline.OperatorSurface.TransactionLiveTest.FailedHistoryRouter do
    use Threadline.OperatorSurfaceTest.Router

    scope "/" do
      pipe_through(:browser)

      Threadline.OperatorSurface.Router.threadline_operator_surface("/audit_failed_history",
        authorize_fn: &__MODULE__.auth/1,
        scope_query_fn: &__MODULE__.fail_history/3,
        schemas: %{"users" => Threadline.OperatorSurface.TransactionLiveTest.FakeUser}
      )
    end

    def auth(_socket), do: {:ok, %{source: "test"}}

    def fail_history(_query, _scope, %{surface: :row_history}),
      do: raise(DBConnection.ConnectionError, "synthetic row history read failure")

    def fail_history(query, _scope, _context), do: query
  end

  defmodule Threadline.OperatorSurface.TransactionLiveTest.FailedHistoryEndpoint do
    use Threadline.OperatorSurfaceTest.Endpoint,
      router: Threadline.OperatorSurface.TransactionLiveTest.FailedHistoryRouter
  end

  defmodule Threadline.OperatorSurface.TransactionLiveTest.ScopedEndpoint do
    use Threadline.OperatorSurfaceTest.Endpoint,
      router: Threadline.OperatorSurface.TransactionLiveTest.ScopedRouter
  end

  defmodule Threadline.OperatorSurface.TransactionLiveTest do
    alias Threadline.Test.Txid
    use ExUnit.Case, async: false

    use Threadline.OperatorSurfaceCase,
      endpoint: Threadline.OperatorSurface.TransactionLiveTest.Endpoint

    import Threadline.StorageSchemaCase
    import Ecto.Query, only: [from: 2]

    alias Threadline.Capture.{AuditChange, AuditTransaction, TriggerSQL}
    alias Threadline.Semantics.AuditAction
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

    defp assert_single_h1(html, text) do
      assert Regex.scan(~r/<h1\b[^>]*>\s*#{Regex.escape(text)}\s*<\/h1>/, html) |> length() == 1
      assert Regex.scan(~r/<h1\b/, html) |> length() == 1
    end

    # The words the Transaction screen stories show, on the mounted page.
    defp recorded!(attrs, changes) do
      txn =
        Repo.insert!(
          AuditTransaction.changeset(
            Map.merge(%{txid: Txid.next(), occurred_at: DateTime.utc_now()}, attrs)
          ),
          repo_opts()
        )

      for change <- changes do
        defaults = %{
          transaction_id: txn.id,
          table_schema: "public",
          table_name: "tickets",
          table_pk: %{"id" => "4521"},
          op: "update",
          captured_at: DateTime.utc_now()
        }

        Repo.insert!(AuditChange.changeset(Map.merge(defaults, change)), repo_opts())
      end

      txn
    end

    defp action!(name, correlation_id, actor) do
      Repo.insert!(
        AuditAction.changeset(%{
          name: name,
          actor_ref: actor,
          status: :ok,
          correlation_id: correlation_id
        }),
        repo_opts()
      )
    end

    test "a reply that closes a ticket shows its action and both changes", %{conn: conn} do
      actor = %{"type" => "user", "id" => "closer@acme.example.com"}
      action = action!("ticket_replied_and_closed", "walk-acme-4521-close", actor)

      txn =
        recorded!(%{actor_ref: actor, action_id: action.id}, [
          %{
            table_name: "ticket_replies",
            op: "insert",
            data_after: %{"body" => "Thanks", "internal_note_body" => "[REDACTED]"}
          },
          %{
            data_after: %{"status" => "closed"},
            changed_fields: ["status"],
            changed_from: %{"status" => "open"}
          }
        ])

      assert {:ok, _lv, html} = live(conn, "/audit/transactions/#{txn.id}")
      assert_single_h1(html, "Transaction")
      assert html =~ "ticket_replied_and_closed"
      assert html =~ "closer@acme.example.com"
      assert html =~ "walk-acme-4521-close"
      assert html =~ "2 audit changes"
    end

    test "a change with no actor or action shows an unknown actor only", %{conn: conn} do
      txn =
        recorded!(%{}, [
          %{
            data_after: %{"delivery_status" => "in_transit"},
            changed_fields: ["delivery_status"],
            changed_from: %{"delivery_status" => "label_created"}
          }
        ])

      assert {:ok, lv, html} = live(conn, "/audit/transactions/#{txn.id}")
      assert html =~ "Unknown"
      assert html =~ "in_transit"
      assert html =~ "1 audit change"
      refute has_element?(lv, ~s(a[href^="/audit/actors/"]))
      refute html =~ "Audit action"
    end

    test "an integer user id is shown as it was recorded", %{conn: conn} do
      txn = recorded!(%{actor_ref: %{"type" => "user", "id" => "8431905117"}}, [])

      assert {:ok, _lv, html} = live(conn, "/audit/transactions/#{txn.id}")
      assert html =~ "user/8431905117"
    end

    test "a redacted field shows the marker in place of its value", %{conn: conn} do
      actor = %{"type" => "user", "id" => "maya.chen@replydock.example"}
      action = action!("ticket_replied_and_closed", "req_4521_reply_and_close", actor)

      txn =
        recorded!(%{actor_ref: actor, action_id: action.id}, [
          %{
            table_name: "ticket_replies",
            op: "insert",
            data_after: %{"internal_note_body" => "[REDACTED]"}
          }
        ])

      assert {:ok, _lv, html} = live(conn, "/audit/transactions/#{txn.id}")
      assert html =~ "[REDACTED]"
      assert html =~ "maya.chen@replydock.example"
      assert html =~ "req_4521_reply_and_close"
    end

    test "a long table name and a two-part key are shown in full", %{conn: conn} do
      txn =
        recorded!(%{}, [
          %{
            table_name: "customer_support_ticket_reply_translations",
            table_pk: %{"reply_id" => 260_491, "locale" => "ja-JP"},
            data_after: %{"body" => "x"},
            changed_fields: ["body"],
            changed_from: %{"body" => "y"}
          }
        ])

      assert {:ok, _lv, html} = live(conn, "/audit/transactions/#{txn.id}")
      assert html =~ "customer_support_ticket_reply_translations"
      assert html =~ "locale=ja-JP, reply_id=260491"
    end

    test "Case 1: renders explicit not-found state for missing transaction ID", %{conn: conn} do
      uuid = Ecto.UUID.generate()
      assert {:ok, _lv, html} = live(conn, "/audit/transactions/#{uuid}")

      assert_single_h1(html, "Transaction")
      assert html =~ "Transaction not found"

      assert html =~
               "No transaction is available at this ID. It may not exist or may be outside the records available to your current scope."

      assert html =~ "Return to Timeline and check the transaction id."
      assert html =~ ~s|href="/audit/timeline"|
      assert html =~ ~r/<a[^>]*>\s*(?:.|\n)*Open timeline(?:.|\n)*<\/a>/
      refute html =~ "Transaction Not Found"
    end

    test "lost retained context is disclosed on a loaded transaction but direct defaults remain quiet",
         %{conn: conn} do
      txn =
        Repo.insert!(
          AuditTransaction.changeset(%{
            txid: Txid.next(),
            occurred_at: DateTime.utc_now()
          }),
          repo_opts()
        )

      for query <- [
            "origin=timeline&unsupported_only=private-value",
            "origin=unknown&correlation_id=private-value"
          ] do
        {:ok, lv, _html} = live(conn, "/audit/transactions/#{txn.id}?#{query}")

        assert has_element?(
                 lv,
                 "[role=status]",
                 "Some Timeline filters could not be restored. Return to Timeline to choose filters before continuing."
               )

        assert has_element?(lv, ~s(a[href="/audit/timeline"]))
      end

      for query <- ["", "?origin=timeline&from="] do
        {:ok, lv, _html} = live(conn, "/audit/transactions/#{txn.id}#{query}")

        refute has_element?(
                 lv,
                 "[role=status]",
                 "Some Timeline filters could not be restored. Return to Timeline to choose filters before continuing."
               )
      end
    end

    test "rejects malformed Timeline return context on a missing transaction", %{conn: conn} do
      uuid = Ecto.UUID.generate()

      assert {:ok, lv, html} =
               live(
                 conn,
                 "/audit/transactions/#{uuid}?origin=timeline&actor_kind=service&actor_id=sync-42&private_scope=secret"
               )

      assert html =~ ~s|href="/audit/timeline"|
      refute html =~ "actor_kind"
      refute html =~ "service"
      refute html =~ "private_scope"

      assert has_element?(
               lv,
               "[role=status]",
               "Some Timeline filters could not be restored. Return to Timeline to choose filters before continuing."
             )
    end

    test "renders the not-found state for a malformed transaction id", %{conn: conn} do
      assert {:ok, _lv, html} = live(conn, "/audit/transactions/not-a-uuid")

      assert_single_h1(html, "Transaction")
      assert html =~ "Transaction not found"
    end

    test "Case 2: Renders bundle header details (actor, action) for valid transaction ID", %{
      conn: conn
    } do
      # Insert dummy data to satisfy `Threadline.incident_bundle`
      repo = Threadline.Test.Repo

      txn =
        repo.insert!(
          AuditTransaction.changeset(%{
            txid: Txid.next(),
            occurred_at: DateTime.utc_now()
          }),
          repo_opts()
        )

      # For now just checking if the header renders, we can test more specifically when we add actor/action data.
      assert {:ok, _lv, html} = live(conn, "/audit/transactions/#{txn.id}")
      assert_single_h1(html, "Transaction")
      assert html =~ ~s|aria-label="Transaction summary"|
      assert html =~ ~s|title="#{txn.id}"|
      assert html =~ ~s|data-tl-copy="#{txn.id}"|
    end

    test "absent and explicit anonymous actors never create a person activity link", %{conn: conn} do
      for actor <- [nil, %{"type" => "anonymous"}] do
        txn =
          Repo.insert!(
            AuditTransaction.changeset(%{
              txid: Txid.next(),
              occurred_at: DateTime.utc_now(),
              actor_ref: actor
            }),
            repo_opts()
          )

        {:ok, lv, _} = live(conn, "/audit/transactions/#{txn.id}")
        assert has_element?(lv, "h1", "Transaction")

        assert has_element?(
                 lv,
                 ~s(button[aria-label="Copy transaction id"][data-tl-copy="#{txn.id}"])
               )

        refute has_element?(lv, ~s(a[href^="/audit/actors/"]))
      end
    end

    test "keeps transaction and linked action actors and recorded context distinct", %{conn: conn} do
      transaction_actor = %{"type" => "admin", "id" => "transaction-admin-42"}
      action_actor = %{"type" => "user", "id" => "action-user-19"}

      action =
        Repo.insert!(
          AuditAction.changeset(%{
            name: "ticket.status_changed",
            actor_ref: action_actor,
            status: :ok,
            request_id: "request-context-239",
            job_id: "job-context-239",
            correlation_id: "investigation-correlation-239"
          }),
          repo_opts()
        )

      txn =
        Repo.insert!(
          AuditTransaction.changeset(%{
            txid: Txid.next(),
            occurred_at: DateTime.utc_now(),
            actor_ref: transaction_actor,
            action_id: action.id
          }),
          repo_opts()
        )

      assert {:ok, _lv, html} = live(conn, "/audit/transactions/#{txn.id}")

      assert html =~ "Actor"
      assert html =~ "admin/transaction-admin-42"
      assert html =~ "Action"
      assert html =~ "ticket.status_changed"
      assert html =~ "Action actor"
      assert html =~ "user/action-user-19"
      assert html =~ "Request ID"
      assert html =~ "request-context-239"
      assert html =~ "Job ID"
      assert html =~ "job-context-239"
      assert html =~ "investigation-correlation-239"
      assert html =~ ~s|aria-label="Transaction summary"|
      assert html =~ ~s|class="tl-ref__inline tl-transaction__correlation"|

      {correlation_position, _} =
        :binary.match(html, "<dt>Request or job ID</dt>")

      {actor_position, _} = :binary.match(html, "<dt>Actor</dt>")
      assert actor_position < correlation_position

      refute html =~ "admin/action-user-19"
      refute html =~ "user/transaction-admin-42"
    end

    test "labels the before and after sides of each field change", %{conn: conn} do
      txn =
        Repo.insert!(
          AuditTransaction.changeset(%{
            txid: Txid.next(),
            occurred_at: DateTime.utc_now()
          }),
          repo_opts()
        )

      Repo.insert!(
        AuditChange.changeset(%{
          transaction_id: txn.id,
          table_schema: "public",
          table_name: "users",
          table_pk: %{"id" => "labelled-row"},
          op: "update",
          data_after: %{"email" => "new@example.com"},
          changed_fields: ["email"],
          changed_from: %{"email" => "old@example.com"},
          captured_at: DateTime.utc_now()
        }),
        repo_opts()
      )

      assert {:ok, _lv, html} = live(conn, "/audit/transactions/#{txn.id}")
      assert html =~ "Before"
      assert html =~ "After"
      assert html =~ "old@example.com"
      assert html =~ "new@example.com"
      assert html =~ "users"
      assert html =~ "labelled-row"
    end

    test "Case 3: renders no-row-change state when bundle.changes is empty", %{
      conn: conn
    } do
      repo = Threadline.Test.Repo

      txn =
        repo.insert!(
          AuditTransaction.changeset(%{
            txid: Txid.next(),
            occurred_at: DateTime.utc_now()
          }),
          repo_opts()
        )

      assert {:ok, _lv, html} = live(conn, "/audit/transactions/#{txn.id}")
      assert_single_h1(html, "Transaction")
      assert html =~ ~s|aria-label="Transaction summary"|
      assert html =~ ~s|data-tl-copy="#{txn.id}"|
      assert html =~ "No row-level changes captured"
      refute html =~ "0 audit changes"

      assert html =~
               "A database transaction was found, but row-level changes were not captured."

      assert html =~ "Check audit readiness for this table, then return to Timeline."
    end

    test "reports shared actions while keeping each transaction's changes separate", %{conn: conn} do
      action =
        Repo.insert!(
          AuditAction.changeset(%{
            name: "member.role_changed",
            actor_ref: %{"type" => "admin", "id" => "shared-action-admin"},
            status: :ok,
            request_id: "shared-action-request"
          }),
          repo_opts()
        )

      first =
        Repo.insert!(
          AuditTransaction.changeset(%{
            txid: Txid.next(),
            occurred_at: DateTime.utc_now(),
            action_id: action.id
          }),
          repo_opts()
        )

      second =
        Repo.insert!(
          AuditTransaction.changeset(%{
            txid: Txid.next(),
            occurred_at: DateTime.utc_now(),
            action_id: action.id
          }),
          repo_opts()
        )

      for {transaction, row_id, name, before} <- [
            {first, "member-one", "First member", "Before first"},
            {second, "member-two", "Second member", "Before second"}
          ] do
        Repo.insert!(
          AuditChange.changeset(%{
            transaction_id: transaction.id,
            table_schema: "public",
            table_name: "members",
            table_pk: %{"id" => row_id},
            op: "update",
            data_after: %{"name" => name},
            changed_fields: ["name"],
            changed_from: %{"name" => before},
            captured_at: DateTime.utc_now()
          }),
          repo_opts()
        )
      end

      Repo.insert!(
        AuditChange.changeset(%{
          transaction_id: first.id,
          table_schema: "public",
          table_name: "members",
          table_pk: %{"id" => "member-three"},
          op: "update",
          data_after: %{"name" => "Another first member"},
          changed_fields: ["name"],
          changed_from: %{"name" => "Before another first"},
          captured_at: DateTime.utc_now()
        }),
        repo_opts()
      )

      assert {:ok, _first_lv, first_html} = live(conn, "/audit/transactions/#{first.id}")
      assert first_html =~ "member.role_changed"
      assert first_html =~ "admin/shared-action-admin"
      assert first_html =~ "shared-action-request"
      assert first_html =~ "2 audit changes"
      assert first_html =~ "member-one"
      assert first_html =~ "First member"
      assert first_html =~ "member-three"
      assert first_html =~ "Another first member"
      refute first_html =~ "member-two"
      refute first_html =~ "Second member"

      assert {:ok, _second_lv, second_html} = live(conn, "/audit/transactions/#{second.id}")
      assert second_html =~ "member.role_changed"
      assert second_html =~ "admin/shared-action-admin"
      assert second_html =~ "shared-action-request"
      assert second_html =~ "1 audit change"
      assert second_html =~ "member-two"
      assert second_html =~ "Second member"
      refute second_html =~ "member-one"
      refute second_html =~ "First member"
    end

    test "Case 4: Renders change row with DOM virtualization", %{conn: conn} do
      repo = Threadline.Test.Repo

      txn =
        repo.insert!(
          AuditTransaction.changeset(%{
            txid: Txid.next(),
            occurred_at: DateTime.utc_now()
          }),
          repo_opts()
        )

      _change =
        repo.insert!(
          AuditChange.changeset(%{
            transaction_id: txn.id,
            table_schema: "public",
            table_name: "users",
            table_pk: %{"id" => 1},
            op: "update",
            data_after: %{"id" => 1, "email" => "test@example.com"},
            changed_fields: ["email"],
            changed_from: %{"email" => "old@example.com"},
            captured_at: DateTime.utc_now()
          }),
          repo_opts()
        )

      assert {:ok, lv, html} = live(conn, "/audit/transactions/#{txn.id}")
      assert html =~ ~s|Updated <span class="tl-change__table">|
      assert html =~ "users"
      assert html =~ "test@example.com"
      assert html =~ "old@example.com"

      # Verify dummy event handlers
      render_hook(lv, "prev-page", %{})
      render_hook(lv, "next-page", %{})
    end

    test "transaction row-history links encode slash-containing record ids", %{conn: conn} do
      repo = Threadline.Test.Repo

      txn =
        repo.insert!(
          AuditTransaction.changeset(%{
            txid: Txid.next(),
            occurred_at: DateTime.utc_now()
          }),
          repo_opts()
        )

      repo.insert!(
        AuditChange.changeset(%{
          transaction_id: txn.id,
          table_schema: "public",
          table_name: "users",
          table_pk: %{"id" => "tenant/row-transaction"},
          op: "update",
          data_after: %{"id" => "tenant/row-transaction", "email" => "test@example.com"},
          changed_fields: ["id", "email"],
          changed_from: %{"email" => "old@example.com"},
          captured_at: DateTime.utc_now()
        }),
        repo_opts()
      )

      assert {:ok, _lv, html} = live(conn, "/audit/transactions/#{txn.id}")

      assert html =~
               ~s|href="/audit/transactions/#{txn.id}/history/users/tenant%2Frow-transaction?as_of=|

      refute html =~ "/history/users/tenant/row-transaction"
    end

    test "Timeline-origin transaction preserves validated filters on return and history links", %{
      conn: conn
    } do
      captured_at = ~U[2026-05-26 14:30:00Z]

      txn =
        Repo.insert!(
          AuditTransaction.changeset(%{
            txid: Txid.next(),
            occurred_at: ~U[2026-05-26 14:30:17Z],
            correlation_id: "timeline-return"
          }),
          repo_opts()
        )

      Repo.insert!(
        AuditChange.changeset(%{
          transaction_id: txn.id,
          table_schema: "support",
          table_name: "ticket_replies",
          table_pk: %{"id" => "reply/1"},
          op: "update",
          data_after: %{"id" => "reply/1", "body" => "Thanks — we're closing this out."},
          changed_fields: ["body"],
          changed_from: %{"body" => "Earlier reply"},
          captured_at: captured_at
        }),
        repo_opts()
      )

      query =
        "origin=timeline&from=2020-01-01T00%3A00%3A00&to=2099-01-01T00%3A00%3A00" <>
          "&table_schema=support&table=tickets&actor_kind=service_account&actor_id=sync-42" <>
          "&correlation_id=timeline-return&private_scope=secret"

      assert {:ok, _lv, html} = live(conn, "/audit/transactions/#{txn.id}?#{query}")

      encoded_filters =
        "from=2020-01-01T00%3A00%3A00&amp;to=2099-01-01T00%3A00%3A00" <>
          "&amp;table_schema=support&amp;table=tickets&amp;actor_kind=service_account" <>
          "&amp;actor_id=sync-42&amp;correlation_id=timeline-return"

      assert html =~ ~s|href="/audit/timeline?#{encoded_filters}"|

      assert html =~
               ~s|href="/audit/transactions/#{txn.id}/history/ticket_replies/reply%2F1?origin=timeline&amp;#{encoded_filters}&amp;as_of=2026-05-26T14%3A30%3A00.000000Z"|

      refute html =~ "private_scope"
    end

    test "renders a row-history link only for the single-key change (READ-04)", %{conn: conn} do
      repo = Threadline.Test.Repo

      txn =
        repo.insert!(
          AuditTransaction.changeset(%{
            txid: Txid.next(),
            occurred_at: DateTime.utc_now()
          }),
          repo_opts()
        )

      for table_pk <- [
            %{"id" => "row-one"},
            %{"tenant_id" => "1", "id" => "5"},
            %{},
            %{"id" => nil}
          ] do
        repo.insert!(
          AuditChange.changeset(%{
            transaction_id: txn.id,
            table_schema: "public",
            table_name: "users",
            table_pk: table_pk,
            op: "update",
            data_after: %{"email" => "test@example.com"},
            changed_fields: ["email"],
            changed_from: %{"email" => "old@example.com"},
            captured_at: DateTime.utc_now()
          }),
          repo_opts()
        )
      end

      assert {:ok, lv, html} = live(conn, "/audit/transactions/#{txn.id}")

      assert Regex.scan(~r/data-testid="row-history-link"/, html) |> length() == 1
      # A patch link. A plain href beside phx-click also loads the whole page.
      assert has_element?(lv, ~s|a[data-testid="row-history-link"][data-phx-link="patch"]|)
      assert html =~ ~s|href="/audit/transactions/#{txn.id}/history/users/row-one|
      assert html =~ ~s|data-tl-copy="row-one"|
      assert html =~ ~s|data-tl-copy="id=5, tenant_id=1"|
      refute html =~ "/history/users/5"
      refute html =~ "/history/users/1"
    end

    test "renders INSERT data_after fields when field_changes is empty", %{conn: conn} do
      repo = Threadline.Test.Repo
      captured_at = ~U[2026-06-04 12:30:00Z]

      txn =
        repo.insert!(
          AuditTransaction.changeset(%{
            txid: Txid.next(),
            occurred_at: captured_at
          }),
          repo_opts()
        )

      repo.insert!(
        AuditChange.changeset(%{
          transaction_id: txn.id,
          table_schema: "public",
          table_name: "users",
          table_pk: %{"id" => "user-insert-1"},
          op: "insert",
          data_after: %{
            "id" => "user-insert-1",
            "email" => "test@example.com",
            "name" => "Test User"
          },
          changed_fields: nil,
          changed_from: nil,
          captured_at: captured_at
        }),
        repo_opts()
      )

      assert {:ok, _lv, html} = live(conn, "/audit/transactions/#{txn.id}")

      assert html =~ "email"
      assert html =~ "test@example.com"
      assert html =~ "name"
      assert html =~ "Test User"
      refute html =~ "No row-level changes recorded"
    end

    test "renders UPDATE values with semantic before and after tokens", %{conn: conn} do
      repo = Threadline.Test.Repo
      captured_at = ~U[2026-06-04 12:30:00Z]

      txn =
        repo.insert!(
          AuditTransaction.changeset(%{
            txid: Txid.next(),
            occurred_at: captured_at
          }),
          repo_opts()
        )

      repo.insert!(
        AuditChange.changeset(%{
          transaction_id: txn.id,
          table_schema: "public",
          table_name: "users",
          table_pk: %{"id" => "user-update-1"},
          op: "update",
          data_after: %{
            "id" => "user-update-1",
            "closed_at" => nil,
            "email" => "[REDACTED]",
            "updated_at" => "2026-06-04T12:30:00Z",
            "after_only" => "now present"
          },
          changed_fields: ["closed_at", "email", "updated_at", "before_only", "after_only"],
          changed_from: %{
            "closed_at" => "2026-06-03T12:30:00Z",
            "email" => "person@example.com",
            "updated_at" => "2026-06-03T12:30:00Z",
            "before_only" => "was present"
          },
          captured_at: captured_at
        }),
        repo_opts()
      )

      assert {:ok, _lv, html} = live(conn, "/audit/transactions/#{txn.id}")

      assert html =~ ~s|class="tl-diff__axis-label">Before</span>|
      assert html =~ ~s|class="tl-diff__axis-label">After</span>|
      assert html =~ ~s|class="tl-value tl-value--null"|
      assert html =~ "null"
      assert html =~ ~s|class="tl-value tl-value--redacted"|
      assert html =~ "[REDACTED]"
      refute html =~ ~s|data-tl-copy="[REDACTED]"|
      assert html =~ "(omitted)"
      assert html =~ "(absent)"
      assert html =~ ~s|title="2026-06-04T12:30:00Z"|
      assert html =~ "12:30 PM UTC"
      refute html =~ ">nil<"
      refute html =~ "&quot;2026-06-04T12:30:00Z&quot;"
    end

    test "renders diagnostic empty copy when row-level fields are unavailable", %{conn: conn} do
      repo = Threadline.Test.Repo

      txn =
        repo.insert!(
          AuditTransaction.changeset(%{
            txid: Txid.next(),
            occurred_at: DateTime.utc_now()
          }),
          repo_opts()
        )

      repo.insert!(
        AuditChange.changeset(%{
          transaction_id: txn.id,
          table_schema: "public",
          table_name: "users",
          table_pk: %{"id" => "user-insert-1"},
          op: "insert",
          data_after: nil,
          changed_fields: nil,
          changed_from: nil,
          captured_at: DateTime.utc_now()
        }),
        repo_opts()
      )

      assert {:ok, _lv, html} = live(conn, "/audit/transactions/#{txn.id}")

      assert html =~ "No row-level changes captured"

      assert html =~
               "A database transaction was found, but row-level changes were not captured."

      assert html =~ "Check audit readiness for this table, then return to Timeline."
    end

    describe "a change with no field values to show" do
      @captured_table "threadline_tx_live_captured"

      setup do
        drop = "DROP TABLE IF EXISTS public.#{@captured_table}"
        Repo.query!(drop)
        Repo.query!("CREATE TABLE public.#{@captured_table} (id text PRIMARY KEY, body text)")
        Repo.query!(TriggerSQL.create_trigger(@captured_table))
        on_exit(fn -> Repo.query!(drop) end)

        Repo.query!("INSERT INTO public.#{@captured_table} VALUES ('reply-1', 'Sent')")
        :ok
      end

      test "a captured delete says the deletion was recorded, not that capture failed",
           %{conn: conn} do
        Repo.query!("DELETE FROM public.#{@captured_table} WHERE id = 'reply-1'")

        assert {:ok, lv, html} =
                 live(conn, "/audit/transactions/#{captured_transaction_id("delete")}")

        assert html =~ "1 audit change"
        assert html =~ "Deletion recorded"
        assert html =~ "Any earlier values of this record are in Row history."
        assert has_element?(lv, ~s|a[data-testid="row-history-link"]|)
        refute html =~ "No row-level changes captured"
        refute html =~ "Check audit readiness"
      end

      test "a captured update that changed nothing says no captured field changed",
           %{conn: conn} do
        Repo.query!("UPDATE public.#{@captured_table} SET body = body WHERE id = 'reply-1'")

        assert {:ok, _lv, html} =
                 live(conn, "/audit/transactions/#{captured_transaction_id("update")}")

        assert html =~ "No captured field changed"
        assert html =~ "The update was recorded."
        refute html =~ "No row-level changes captured"
        refute html =~ "Check audit readiness"
      end

      test "a delete with no row history link does not send the operator to one", %{conn: conn} do
        txn =
          Repo.insert!(
            AuditTransaction.changeset(%{txid: Txid.next(), occurred_at: DateTime.utc_now()}),
            repo_opts()
          )

        Repo.insert!(
          AuditChange.changeset(%{
            transaction_id: txn.id,
            table_schema: "public",
            table_name: "memberships",
            table_pk: %{"tenant_id" => "1", "user_id" => "5"},
            op: "delete",
            captured_at: DateTime.utc_now()
          }),
          repo_opts()
        )

        assert {:ok, lv, html} = live(conn, "/audit/transactions/#{txn.id}")

        assert html =~ "Deletion recorded"
        assert html =~ "A deletion stores no field values."
        refute html =~ "are in Row history"
        refute has_element?(lv, ~s|a[data-testid="row-history-link"]|)
      end

      defp captured_transaction_id(op) do
        Repo.one!(
          from(change in AuditChange,
            where: change.table_name == ^@captured_table and change.op == ^op,
            select: change.transaction_id
          ),
          repo_opts()
        )
      end
    end

    test "renders verifiable secondary refs and enabled copy affordances", %{conn: conn} do
      repo = Threadline.Test.Repo
      correlation_id = "request-" <> String.duplicate("abcdef", 10)

      action =
        repo.insert!(
          AuditAction.changeset(%{
            name: "support.reply",
            actor_ref: %{"type" => "user", "id" => "agent-1"},
            status: :ok,
            correlation_id: correlation_id,
            occurred_at: DateTime.utc_now()
          }),
          repo_opts()
        )

      txn =
        repo.insert!(
          AuditTransaction.changeset(%{
            txid: Txid.next(),
            occurred_at: DateTime.utc_now(),
            action_id: action.id
          }),
          repo_opts()
        )

      repo.insert!(
        AuditChange.changeset(%{
          transaction_id: txn.id,
          table_schema: "public",
          table_name: "users",
          table_pk: %{"id" => "user-ref-1"},
          op: "update",
          data_after: %{"id" => "user-ref-1", "email" => "new@example.com"},
          changed_fields: ["email"],
          changed_from: %{"email" => "old@example.com"},
          captured_at: DateTime.utc_now()
        }),
        repo_opts()
      )

      assert {:ok, _lv, html} = live(conn, "/audit/transactions/#{txn.id}")

      alias Threadline.OperatorSurface.Presentation

      txn_visible = Presentation.ref(txn.id, kind: :uuid).visible
      correlation_visible = Presentation.ref(correlation_id, kind: :correlation).visible

      assert html =~ ~s|aria-label="Transaction summary"|
      # UI.Display.ref binds the FULL value to BOTH the <code> title/data-tl-copy and the
      # gated copy button — never the truncated/visible/title face (D-02 footgun fix).
      assert html =~ ~s|title="#{txn.id}"|
      assert html =~ txn_visible
      assert html =~ ~s|data-tl-copy="#{txn.id}"|
      assert html =~ ~r/class="[^"]*\btl-copy\b[^"]*"/
      assert html =~ "data-tl-copy-status"
      assert html =~ ~s|data-tl-copy-toast-template="success"|
      assert html =~ ~s|title="#{correlation_id}"|
      assert html =~ correlation_visible
      assert html =~ ~s|data-tl-copy="#{correlation_id}"|
      refute html =~ String.slice(txn.id, 0, 14) <> "</code>"
      refute html =~ "tl-copy tl-button--disabled"
    end

    test "transaction copy targets bind the FULL value, never the truncated visible (D-02)", %{
      conn: conn
    } do
      import Threadline.OperatorSurface.RefCopyContract

      repo = Threadline.Test.Repo
      # A long (>40-char) request or job ID whose visible truncation != full value.
      correlation_id = "req_" <> String.duplicate("abcdef0123456789", 4)

      action =
        repo.insert!(
          AuditAction.changeset(%{
            name: "support.reply",
            actor_ref: %{"type" => "user", "id" => "agent-1"},
            status: :ok,
            correlation_id: correlation_id,
            occurred_at: DateTime.utc_now()
          }),
          repo_opts()
        )

      txn =
        repo.insert!(
          AuditTransaction.changeset(%{
            txid: Txid.next(),
            occurred_at: DateTime.utc_now(),
            action_id: action.id
          }),
          repo_opts()
        )

      assert {:ok, _lv, html} = live(conn, "/audit/transactions/#{txn.id}")

      alias Threadline.OperatorSurface.Presentation

      # The transaction id and request or job ID both copy the EXACT full value.
      assert_copy_equals_full(html, full: txn.id)
      assert_copy_equals_full(html, full: correlation_id)
      refute_copy_truncated(html, full: correlation_id)

      # The visible (truncated) face is NOT what gets copied.
      correlation_visible = Presentation.ref(correlation_id, kind: :correlation).visible
      assert correlation_visible != correlation_id
      refute html =~ ~s|data-tl-copy="#{correlation_visible}"|

      # Metadata renders as a description list (kv), not the retired tl-param-list.
      assert html =~ ~s|aria-label="Transaction references"|
      refute html =~ ~s|class="tl-param-list"|
    end

    test "diff cells truncate long values and expose a gated copy bound to the full value (D-04)",
         %{conn: conn} do
      import Threadline.OperatorSurface.RefCopyContract

      repo = Threadline.Test.Repo
      # A long machine value (>56 chars) that value_token/1 must middle-truncate.
      long_before = "token_" <> String.duplicate("abcdef0123456789", 5)
      long_after = "token_" <> String.duplicate("fedcba9876543210", 5)

      txn =
        repo.insert!(
          AuditTransaction.changeset(%{
            txid: Txid.next(),
            occurred_at: DateTime.utc_now()
          }),
          repo_opts()
        )

      repo.insert!(
        AuditChange.changeset(%{
          transaction_id: txn.id,
          table_schema: "public",
          table_name: "users",
          table_pk: %{"id" => "user-diff-1"},
          op: "update",
          data_after: %{"id" => "user-diff-1", "token" => long_after},
          changed_fields: ["token"],
          changed_from: %{"token" => long_before},
          captured_at: DateTime.utc_now()
        }),
        repo_opts()
      )

      assert {:ok, _lv, html} = live(conn, "/audit/transactions/#{txn.id}")

      alias Threadline.OperatorSurface.Presentation

      # Visible diff text is truncated (max ~56), but the full value is recoverable.
      before_token = Presentation.value_token(long_before)
      after_token = Presentation.value_token(long_after)

      assert before_token.text != long_before
      assert html =~ before_token.text
      assert html =~ after_token.text
      assert html =~ "<span>Show full token before value</span>"
      assert html =~ "<span>Show full token after value</span>"
      assert html =~ ~s|<code class="tl-value__full">#{long_before}</code>|
      assert html =~ ~s|<code class="tl-value__full">#{long_after}</code>|

      # The diff cell exposes a gated copy affordance bound to the FULL value.
      assert_copy_equals_full(html, full: long_before)
      assert_copy_equals_full(html, full: long_after)
      assert html =~ ~s|aria-label="Copy token before value"|
      assert html =~ ~s|aria-label="Copy token after value"|
    end

    describe "surface header (Phase 66)" do
      test "does not render the surface badge linking to /audit/coverage when coverage is disabled",
           %{
             conn: conn
           } do
        repo = Threadline.Test.Repo

        txn =
          repo.insert!(
            AuditTransaction.changeset(%{
              txid: Txid.next(),
              occurred_at: DateTime.utc_now()
            }),
            repo_opts()
          )

        {:ok, _lv, html} = live(conn, "/audit/transactions/#{txn.id}")

        assert html =~ ~s|class="tl-topbar"|
        refute html =~ ~s|href="/audit/coverage"|
      end
    end
  end

  defmodule Threadline.OperatorSurface.TransactionLiveFailureTest do
    use ExUnit.Case, async: false

    use Threadline.OperatorSurfaceCase,
      endpoint: Threadline.OperatorSurface.TransactionLiveTest.FailedEndpoint

    setup_all do
      start_endpoint!(@endpoint)
      :ok
    end

    test "renders a recoverable unavailable state when transaction reads fail" do
      uuid = Ecto.UUID.generate()
      conn = Phoenix.ConnTest.build_conn()

      assert {:ok, _lv, html} = live(conn, "/audit_failed/transactions/#{uuid}")
      assert html =~ "Transaction details unavailable"
      assert html =~ "The transaction could not be loaded. Retry or return to Timeline."
      assert html =~ ~s|href="/audit_failed/transactions/#{uuid}"|
      assert html =~ ~s|href="/audit_failed/timeline"|
      refute html =~ "Transaction not found"
      refute html =~ "pruned by the retention policy"
    end

    test "unavailable transaction parent does not read or render child row history" do
      uuid = Ecto.UUID.generate()
      Process.register(self(), :threadline_scope_probe)

      try do
        assert {:ok, _lv, html} =
                 live(
                   Phoenix.ConnTest.build_conn(),
                   "/audit_failed/transactions/#{uuid}/history/users/row-1"
                 )

        assert html =~ "Transaction details unavailable"
        refute html =~ ~s|data-testid="row-history-drawer"|
        refute html =~ "Row history is unavailable"
        refute_receive {:scope_called, :row_history}, 100
      after
        Process.unregister(:threadline_scope_probe)
      end
    end

    test "direct row-history connection failure offers retry and a safe Timeline return" do
      Process.register(self(), :threadline_scope_probe)

      try do
        assert {:ok, lv, html} =
                 live(
                   Phoenix.ConnTest.build_conn(),
                   "/audit_failed/rows/users/row-outage"
                 )

        assert html =~ "Row history is unavailable. Retry row history or return to Timeline."
        assert html =~ ~s|href="/audit_failed/timeline"|
        assert html =~ ~s|phx-click="retry"|

        assert has_element?(
                 lv,
                 ".tl-row-history-drawer__error .tl-empty__actions button",
                 "Retry row history"
               )

        refute html =~ "synthetic transaction read failure"

        assert render_click(element(lv, "button[phx-click='retry']")) =~
                 "Row history is unavailable. Retry row history or return to Timeline."
      after
        Process.unregister(:threadline_scope_probe)
      end
    end
  end

  defmodule Threadline.OperatorSurface.TransactionLiveScopedTest do
    alias Threadline.Test.Txid
    use ExUnit.Case, async: false

    use Threadline.OperatorSurfaceCase,
      endpoint: Threadline.OperatorSurface.TransactionLiveTest.ScopedEndpoint

    import Threadline.StorageSchemaCase

    alias Threadline.Capture.{AuditChange, AuditTransaction}
    alias Threadline.Test.Repo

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
        table_pk: %{"id" => "user-1"},
        op: "update",
        data_after: %{"id" => "user-1", "name" => "Scoped Alpha"},
        changed_fields: ["name"],
        changed_from: %{"name" => "Older"},
        captured_at: DateTime.utc_now()
      }

      Repo.insert!(AuditChange.changeset(Map.merge(defaults, attrs)), repo_opts())
    end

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

    test "scoped transaction view returns not found for out-of-scope transaction", %{conn: conn} do
      txn = insert_transaction(%{source: "admin"})

      assert {:ok, _lv, html} = live(conn, "/audit_scoped/transactions/#{txn.id}")
      assert html =~ "Transaction not found"
    end

    @tag :transaction_snapshot_intent
    test "row history opens over its transaction", %{conn: conn} do
      at = ~U[2026-10-03 12:00:00.000000Z]
      txn = insert_transaction(%{occurred_at: at, source: "support"})

      insert_change(txn, %{
        table_pk: %{"id" => "row-under-transaction"},
        data_after: %{"id" => "row-under-transaction", "name" => "Stored name"},
        captured_at: at
      })

      assert {:ok, lv, _html} =
               live(
                 conn,
                 "/audit_scoped/transactions/#{txn.id}/history/users/row-under-transaction"
               )

      assert has_element?(lv, "h1", "Transaction")

      assert has_element?(lv, ~s([data-testid="row-history-drawer"]), "Row history: users")
      assert has_element?(lv, ".tl-subview__panel", "Row timeline")
      assert has_element?(lv, "#row-history-as-of-form", "View snapshot at")
    end

    test "scoped transaction history rejects malformed explicit time and clears without losing context",
         %{conn: conn} do
      at = ~U[2026-10-03 12:00:00.000000Z]
      txn = insert_transaction(%{occurred_at: at, source: "support"})

      insert_change(txn, %{
        table_pk: %{"id" => "transaction-snapshot"},
        data_after: %{"id" => "transaction-snapshot", "name" => "Scoped current value"},
        captured_at: at
      })

      path = "/audit_scoped/transactions/#{txn.id}/history/users/transaction-snapshot"

      for invalid <- ["as_of=not-a-date", "as_of%5Bpart%5D=not-a-date"] do
        assert {:ok, lv, _} = live(conn, path <> "?origin=timeline&from=&table=users&" <> invalid)
        assert has_element?(lv, "[role=alert]", "This snapshot time is invalid.")
        refute has_element?(lv, "h4", "Snapshot as of")
        refute has_element?(lv, ".tl-subview__panel", "Scoped current value")
      end

      assert {:ok, lv, _} =
               live(
                 conn,
                 path <>
                   "?origin=timeline&from=&table=users&as_of=2026-10-03T14%3A00%3A00%2B02%3A00"
               )

      assert has_element?(lv, ".tl-subview__panel", "Scoped current value")
      lv |> element("#row-history-as-of-form") |> render_change(%{"as_of" => ""})
      assert_patch(lv, path <> "?origin=timeline&from=&table=users")

      assert has_element?(
               lv,
               ~s(a[href="/audit_scoped/transactions/#{txn.id}?origin=timeline&from=&table=users"]),
               "Close"
             )
    end

    test "scoped transaction history route hides out-of-scope row history", %{conn: conn} do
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
        "/audit_scoped/transactions/#{support_txn.id}/history/users/row-scoped-live?as_of=#{DateTime.to_iso8601(admin_time)}"

      assert {:ok, lv, html} = live(conn, path)

      assert has_element?(lv, ~s|[data-testid="row-history-drawer"] h3|, "Row history: users")
      assert html =~ "Scoped Alpha"
      refute html =~ "Admin Secret"
    end
  end

  defmodule Threadline.OperatorSurface.TransactionLiveFailedHistoryTest do
    alias Threadline.Test.Txid
    use ExUnit.Case, async: false

    use Threadline.OperatorSurfaceCase,
      endpoint: Threadline.OperatorSurface.TransactionLiveTest.FailedHistoryEndpoint

    import Threadline.StorageSchemaCase

    alias Threadline.Capture.AuditTransaction
    alias Threadline.Test.Repo

    setup_all do
      start_endpoint!(@endpoint)
      :ok
    end

    test "a failed row history read under a transaction offers retry" do
      txn =
        Repo.insert!(
          AuditTransaction.changeset(%{txid: Txid.next(), occurred_at: DateTime.utc_now()}),
          repo_opts()
        )

      assert {:ok, lv, html} =
               live(
                 Phoenix.ConnTest.build_conn(),
                 "/audit_failed_history/transactions/#{txn.id}/history/users/row-1"
               )

      assert html =~ "Row history is unavailable. Retry row history or return to the transaction."
      assert has_element?(lv, ".tl-row-history-drawer__error button", "Retry row history")
      assert has_element?(lv, "h1", "Transaction")
      refute html =~ "synthetic row history read failure"
    end
  end
end
