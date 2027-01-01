if Code.ensure_loaded?(Phoenix.LiveView) do
  defmodule Threadline.OperatorSurface.ActorLiveTest.Router do
    use Threadline.OperatorSurfaceTest.Router

    scope "/" do
      pipe_through(:browser)

      Threadline.OperatorSurface.Router.threadline_operator_surface("/audit",
        adopter_acknowledges_unauthenticated: true
      )
    end
  end

  defmodule Threadline.OperatorSurface.ActorLiveTest.ScopedRouter do
    use Threadline.OperatorSurfaceTest.Router
    import Ecto.Query

    scope "/" do
      pipe_through(:browser)

      Threadline.OperatorSurface.Router.threadline_operator_surface("/audit_scoped",
        authorize_fn: &__MODULE__.auth/1,
        scope_query_fn: &__MODULE__.scope_operator_query/3
      )
    end

    def auth(_socket), do: {:ok, %{source: "support", access: :support_read_only}}

    def scope_operator_query(query, %{source: source}, %{surface: :actor_history}) do
      where(query, [at], at.source == ^source)
    end

    def scope_operator_query(query, _scope, _context), do: query
  end

  defmodule Threadline.OperatorSurface.ActorLiveTest.Endpoint do
    use Threadline.OperatorSurfaceTest.Endpoint,
      router: Threadline.OperatorSurface.ActorLiveTest.Router
  end

  defmodule Threadline.OperatorSurface.ActorLiveTest.ScopedEndpoint do
    use Threadline.OperatorSurfaceTest.Endpoint,
      router: Threadline.OperatorSurface.ActorLiveTest.ScopedRouter
  end

  defmodule Threadline.OperatorSurface.ActorLiveTest.FlakyRepo do
    # Reads the test database until a test switches it to fail, so one mounted
    # page can fail and then recover. The failure text must never be rendered.
    alias Threadline.Test.Repo

    @outage "synthetic actor read outage"

    def all(query, opts) do
      case Application.get_env(:threadline, :test_actor_read_failure) do
        nil -> Repo.all(query, opts)
        :raise -> raise @outage
        :exit -> exit({:shutdown, @outage})
      end
    end
  end

  defmodule Threadline.OperatorSurface.ActorLiveTest.FlakyRouter do
    use Threadline.OperatorSurfaceTest.Router

    scope "/" do
      pipe_through(:browser)

      Threadline.OperatorSurface.Router.threadline_operator_surface("/audit_flaky",
        adopter_acknowledges_unauthenticated: true,
        repo: Threadline.OperatorSurface.ActorLiveTest.FlakyRepo
      )
    end
  end

  defmodule Threadline.OperatorSurface.ActorLiveTest.FlakyEndpoint do
    use Threadline.OperatorSurfaceTest.Endpoint,
      router: Threadline.OperatorSurface.ActorLiveTest.FlakyRouter
  end

  defmodule Threadline.OperatorSurface.Live.ActorLiveTest do
    alias Threadline.Test.Txid
    use Threadline.DataCase, async: false

    use Threadline.OperatorSurfaceCase,
      endpoint: Threadline.OperatorSurface.ActorLiveTest.Endpoint

    alias Threadline.Capture.{AuditChange, AuditTransaction}

    setup_all do
      start_endpoint!(@endpoint)
      :ok
    end

    setup do
      {:ok, conn: Phoenix.ConnTest.build_conn()}
    end

    defp assert_single_h1(html, text) do
      assert Regex.scan(~r/<h1\b[^>]*>\s*#{Regex.escape(text)}\s*<\/h1>/, html) |> length() == 1
      assert Regex.scan(~r/<h1\b/, html) |> length() == 1
    end

    defp insert_transaction(attrs, storage_schema \\ "threadline") do
      defaults = %{
        txid: Txid.next(),
        occurred_at: DateTime.utc_now()
      }

      Repo.insert!(
        AuditTransaction.changeset(Map.merge(defaults, attrs)),
        repo_opts(storage_schema)
      )
    end

    defp insert_change(transaction, attrs, storage_schema \\ "threadline") do
      defaults = %{
        transaction_id: transaction.id,
        table_schema: "public",
        table_name: "tickets",
        table_pk: %{"id" => Ecto.UUID.generate()},
        op: "update",
        data_after: %{"id" => "ticket-1", "status" => "open"},
        changed_fields: ["status"],
        changed_from: %{"status" => "closed"},
        captured_at: transaction.occurred_at || DateTime.utc_now()
      }

      Repo.insert!(
        AuditChange.changeset(Map.merge(defaults, attrs)),
        repo_opts(storage_schema)
      )
    end

    test "Case 1: renders invalid actor reference with next action", %{conn: conn} do
      assert {:ok, _lv, html} = live(conn, "/audit/actors/non_existent_kind_xyz/123")
      assert_single_h1(html, "Actor activity")
      assert html =~ "Invalid actor reference"

      assert html =~
               "This actor kind and id could not be parsed as a Threadline actor reference."

      assert html =~ "Return to Timeline and check the actor reference."
      assert html =~ ~r/<a[^>]*>\s*(?:.|\n)*Open timeline(?:.|\n)*<\/a>/
      refute html =~ "Invalid Actor Reference"
    end

    test "invalid actor kind route does not create atoms from untrusted input", %{conn: conn} do
      kind = "untrusted_kind_#{System.unique_integer([:positive])}"

      assert_raise ArgumentError, fn -> String.to_existing_atom(kind) end
      assert {:ok, _lv, html} = live(conn, "/audit/actors/#{kind}/123")
      assert html =~ "Invalid actor reference"
      assert_raise ArgumentError, fn -> String.to_existing_atom(kind) end

      source = File.read!("lib/threadline/operator_surface/live/actor_live.ex")
      refute source =~ "String.to_atom("
    end

    test "Case 2: Renders distinct empty state if actor has NEVER recorded an event", %{
      conn: conn
    } do
      assert {:ok, _lv, html} = live(conn, "/audit/actors/user/no_events_ever")
      assert html =~ "No transactions or actions are linked to this actor yet."
      assert html =~ "Run an audited transaction or record a semantic action for this actor"
    end

    test "Case 3: Renders window empty state if actor has events but none in window", %{
      conn: conn
    } do
      repo = Threadline.Test.Repo

      # Insert an event older than 24h (the default window)
      repo.insert!(
        AuditTransaction.changeset(%{
          txid: Txid.next(),
          occurred_at: DateTime.utc_now() |> DateTime.add(-48, :hour),
          actor_ref: %{"type" => "user", "id" => "window_test"}
        }),
        repo_opts()
      )

      assert {:ok, _lv, html} = live(conn, "/audit/actors/user/window_test")
      assert html =~ "No actor activity in this window"

      assert html =~
               "No transactions or actions are linked to this actor in the selected time window."

      assert html =~ "Widen the time window or open Timeline to adjust actor filters."
      assert html =~ "This actor was last active"
      assert html =~ "Widen to 30 days"
      refute html =~ "No events found in the selected time window."
    end

    test "an empty 30-day window does not offer a wider window", %{conn: conn} do
      insert_transaction(%{
        occurred_at: DateTime.utc_now() |> DateTime.add(-40 * 24, :hour),
        actor_ref: %{"type" => "user", "id" => "quiet_for_a_month"}
      })

      {:ok, lv, html} = live(conn, "/audit/actors/user/quiet_for_a_month")
      assert html =~ "Widen the time window or open Timeline to adjust actor filters."

      html = render_click(lv, "set-window", %{"hours" => "720"})
      assert html =~ "No actor activity in this window"
      assert html =~ "Open Timeline to look further back."
      refute html =~ "Widen the time window"
      refute html =~ "Widen to 30 days"
    end

    test "two tables read as one more table", %{conn: conn} do
      txn =
        insert_transaction(%{
          actor_ref: %{"type" => "user", "id" => "two_tables"},
          occurred_at: DateTime.utc_now()
        })

      insert_change(txn, %{table_name: "tickets", changed_fields: ["status"]})
      insert_change(txn, %{table_name: "ticket_replies", changed_fields: ["body"]})

      {:ok, _lv, html} = live(conn, "/audit/actors/user/two_tables")

      assert html =~ "UPDATE tickets + 1 table - 2 changes"
      refute html =~ "+ 1 tables"
    end

    test "one person's transactions list what each one changed", %{conn: conn} do
      actor = %{"type" => "user", "id" => "closer@acme.example.com"}
      now = DateTime.utc_now()

      closing = insert_transaction(%{actor_ref: actor, occurred_at: now})
      insert_change(closing, %{table_name: "tickets", changed_fields: ["status"]})

      insert_change(closing, %{
        table_name: "ticket_replies",
        op: "insert",
        changed_fields: nil,
        changed_from: nil
      })

      reply =
        insert_transaction(%{actor_ref: actor, occurred_at: DateTime.add(now, -60, :second)})

      insert_change(reply, %{
        table_name: "ticket_replies",
        op: "insert",
        changed_fields: nil,
        changed_from: nil
      })

      {:ok, _lv, html} = live(conn, "/audit/actors/user/closer%40acme.example.com")

      assert html =~ "user actor"
      assert html =~ "All visible activity"
      assert html =~ "UPDATE tickets + 1 table - 1 change"
      assert html =~ "INSERT ticket_replies"
      assert html =~ "Open transaction"
    end

    test "a long service account id is cut in the middle and kept whole for copying", %{
      conn: conn
    } do
      id = "enterprise-support-translation-sync@integrations.acme.example.com"

      txn =
        insert_transaction(%{
          actor_ref: %{"type" => "service_account", "id" => id},
          occurred_at: DateTime.utc_now()
        })

      insert_change(txn, %{
        table_name: "customer_support_ticket_reply_translations",
        changed_fields: ["body"]
      })

      {:ok, lv, html} =
        live(conn, "/audit/actors/service_account/#{URI.encode_www_form(id)}")

      assert html =~ "service_account actor"
      assert html =~ "UPDATE customer_support_ticket_reply_translations - 1 change"
      assert has_element?(lv, ~s([data-tl-copy="#{id}"]))
    end

    test "Case 4: Renders actor-linked transactions and their investigation links", %{conn: conn} do
      repo = Threadline.Test.Repo

      txn =
        repo.insert!(
          AuditTransaction.changeset(%{
            txid: Txid.next(),
            occurred_at: DateTime.utc_now(),
            actor_ref: %{"type" => "user", "id" => "tx_test"}
          }),
          repo_opts()
        )

      assert {:ok, lv, html} = live(conn, "/audit/actors/user/tx_test")
      assert_single_h1(html, "Actor activity")
      assert html =~ ~s|class="tl-detail-header|
      assert html =~ "user actor"
      assert html =~ "tx_test"
      assert html =~ ~s|data-tl-copy="tx_test"|
      assert html =~ "phx-viewport-top"
      assert html =~ "phx-viewport-bottom"
      assert html =~ txn.id
      assert html =~ "/audit/transactions/#{txn.id}"

      # Test time window change
      html_7d = render_click(lv, "set-window", %{"hours" => "168"})
      assert html =~ ~s|phx-value-hours="24"|
      assert html =~ ~s|class="tl-segment tl-segment--active"|
      assert html =~ ~s|aria-pressed="true"|
      refute html =~ "tl-segmented__item"
      assert html_7d =~ ~s|phx-value-hours="168"|
      assert html_7d =~ ~s|class="tl-segment tl-segment--active"|
      assert html_7d =~ ~s|aria-pressed="true"|
      refute html_7d =~ "tl-segmented__item"

      # Verify dummy event handlers for pagination
      render_hook(lv, "prev-page", %{})
      render_hook(lv, "next-page", %{})
    end

    test "nonhuman actors sharing an id retain kind-specific history and exact pivots", %{
      conn: conn
    } do
      id = "integration-" <> String.duplicate("x", 160)
      kinds = ~w(service_account job system)

      transactions =
        for kind <- kinds, _ <- 1..2 do
          {kind,
           insert_transaction(%{
             occurred_at: DateTime.utc_now(),
             actor_ref: %{"type" => kind, "id" => id}
           })}
        end

      for kind <- kinds do
        {:ok, lv, _} = live(conn, "/audit/actors/#{kind}/#{id}")
        assert has_element?(lv, ".tl-detail-header__title", "#{kind} actor")
        assert has_element?(lv, ~s(button[aria-label="Copy actor id"][data-tl-copy="#{id}"]))

        assert has_element?(
                 lv,
                 ~s(a[href="/audit/timeline?actor_kind=#{kind}&actor_id=#{id}"]),
                 "Open timeline"
               )

        for {owner_kind, txn} <- transactions do
          if owner_kind == kind do
            assert has_element?(
                     lv,
                     ~s(a[href="/audit/transactions/#{txn.id}"]),
                     "Open transaction"
                   )
          else
            refute has_element?(lv, ~s(a[href="/audit/transactions/#{txn.id}"]))
          end
        end
      end
    end

    test "actor evidence opens Timeline with only the supported actor filters", %{conn: conn} do
      txn =
        insert_transaction(%{
          occurred_at: DateTime.utc_now(),
          actor_ref: %{"type" => "user", "id" => "pivot-user-42"}
        })

      insert_change(txn, %{table_schema: "public", table_name: "tickets"})

      {:ok, lv, _html} = live(conn, "/audit/actors/user/pivot-user-42")

      assert has_element?(
               lv,
               ~s|a[href="/audit/timeline?actor_kind=user&actor_id=pivot-user-42"]|,
               "Open timeline"
             )
    end

    test "Case 5: next-page loads the older page on canonical options with no deprecation warning",
         %{conn: conn} do
      actor_map = %{"type" => "user", "id" => "paging_51"}
      base_time = DateTime.utc_now()

      for i <- 1..51 do
        insert_transaction(%{
          occurred_at: DateTime.add(base_time, -i, :second),
          actor_ref: actor_map
        })
      end

      assert {:ok, lv, html} = live(conn, "/audit/actors/user/paging_51")
      assert count_transaction_rows(html) == 50
      assert html =~ "50 transactions"
      assert html =~ "Showing 50 matching changes"

      ref = make_ref()

      stderr =
        ExUnit.CaptureIO.capture_io(:stderr, fn ->
          send(self(), {ref, render_hook(lv, "next-page", %{})})
        end)

      assert_receive {^ref, html_after_next}
      assert count_transaction_rows(html_after_next) == 51
      assert stderr == ""
    end

    defp count_transaction_rows(html) do
      Regex.scan(~r/data-testid="actor-transaction-row"/, html) |> length()
    end

    defp newer_button_disabled?(html) do
      [tag] = Regex.run(~r/<button[^>]*phx-click="prev-page"[^>]*>/, html)
      tag =~ "disabled"
    end

    test "Case 6: next-page never makes the Newer control reachable, and a stale prev-page is a no-op (CR-01 regression)",
         %{conn: conn} do
      actor_map = %{"type" => "user", "id" => "paging_110"}
      base_time = DateTime.utc_now()

      for i <- 1..110 do
        insert_transaction(%{
          occurred_at: DateTime.add(base_time, -i, :second),
          actor_ref: actor_map
        })
      end

      assert {:ok, lv, html} = live(conn, "/audit/actors/user/paging_110")
      assert count_transaction_rows(html) == 50
      assert newer_button_disabled?(html)

      html_after_first_next = render_hook(lv, "next-page", %{})
      assert count_transaction_rows(html_after_first_next) == 100
      assert newer_button_disabled?(html_after_first_next)

      html_after_second_next = render_hook(lv, "next-page", %{})
      assert count_transaction_rows(html_after_second_next) == 110
      assert newer_button_disabled?(html_after_second_next)

      # prev_cursor must still be nil, so "prev-page" is a no-op: no rows are
      # re-fetched/re-prepended and the row count stays exactly the same.
      html_after_prev = render_hook(lv, "prev-page", %{})
      assert count_transaction_rows(html_after_prev) == 110
      assert newer_button_disabled?(html_after_prev)
    end

    test "forged actor-window values are rejected without terminating the LiveView", %{conn: conn} do
      assert {:ok, lv, _html} = live(conn, "/audit/actors/user/window-validation")

      render_click(lv, "set-window", %{"hours" => "168"})
      assert has_element?(lv, ~s|[phx-value-hours="168"][aria-pressed="true"]|)

      for value <- ["abc", "-1", "999999999999999999999999", "24hours", 24, nil, [], %{}] do
        render_click(lv, "set-window", %{"hours" => value})
        assert has_element?(lv, ~s|[phx-value-hours="168"][aria-pressed="true"]|)
      end

      render_click(lv, "set-window", %{})
      assert has_element?(lv, ~s|[phx-value-hours="168"][aria-pressed="true"]|)
      assert Process.alive?(lv.pid)
    end

    test "unscoped actor rows render blast-radius summaries and copyable transaction refs", %{
      conn: conn
    } do
      tx_id = "actor_summary_#{System.unique_integer([:positive])}"

      txn =
        insert_transaction(%{
          actor_ref: %{"type" => "user", "id" => tx_id},
          occurred_at: DateTime.utc_now()
        })

      insert_change(txn, %{op: "update", table_name: "tickets", changed_fields: ["status"]})

      insert_change(txn, %{
        op: "update",
        table_name: "tickets",
        changed_fields: ["priority", "assignee_id"]
      })

      {:ok, _lv, html} = live(conn, "/audit/actors/user/#{tx_id}")

      assert html =~ "UPDATE tickets - 3 changes"
      assert html =~ "Transaction"
      assert html =~ ~s|title="#{txn.id}"|
      assert html =~ ~s|data-tl-copy="#{txn.id}"|
      assert html =~ "Open transaction"
    end

    test "unscoped mixed-table actor rows summarize additional tables and total changes", %{
      conn: conn
    } do
      tx_id = "actor_mixed_#{System.unique_integer([:positive])}"

      txn =
        insert_transaction(%{
          actor_ref: %{"type" => "user", "id" => tx_id},
          occurred_at: DateTime.utc_now()
        })

      insert_change(txn, %{
        op: "update",
        table_name: "tickets",
        changed_fields: ["status", "priority", "assignee_id"]
      })

      insert_change(txn, %{
        op: "update",
        table_name: "ticket_replies",
        changed_fields: ["body", "internal_note_body"]
      })

      insert_change(txn, %{
        op: "update",
        table_name: "org_memberships",
        changed_fields: ["role", "updated_at"]
      })

      {:ok, _lv, html} = live(conn, "/audit/actors/user/#{tx_id}")

      assert html =~ "UPDATE tickets + 2 tables - 7 changes"
      assert html =~ "Open transaction"
    end

    test "source contract: actor history and summaries use resolved storage opts" do
      source = File.read!("lib/threadline/operator_surface/live/actor_live.ex")

      assert source =~ "@ui_form_policy :formless"
      assert source =~ "defp storage_schema_opts(_socket)"
      assert source =~ "storage_schema: StorageSchema.get()"
      assert source =~ "StorageSchema.repo_opts(storage_schema_opts)"
    end

    test "shows configured-storage actor rows and ignores default-storage sentinels", %{
      conn: conn
    } do
      ensure_storage_schema!("audit")
      actor_id = "schema_actor_#{System.unique_integer([:positive])}"
      now = DateTime.utc_now()

      with_storage_schema("audit", fn ->
        audit_txn =
          insert_transaction(
            %{
              actor_ref: %{"type" => "user", "id" => actor_id},
              occurred_at: now
            },
            "audit"
          )

        insert_change(audit_txn, %{table_name: "audit_actor_rows"}, "audit")

        threadline_txn =
          insert_transaction(
            %{
              actor_ref: %{"type" => "user", "id" => actor_id},
              occurred_at: DateTime.add(now, -1, :second)
            },
            "threadline"
          )

        insert_change(threadline_txn, %{table_name: "threadline_actor_rows"}, "threadline")

        {:ok, _lv, html} = live(conn, "/audit/actors/user/#{actor_id}")

        assert html =~ "audit_actor_rows"
        refute html =~ "threadline_actor_rows"
      end)
    end

    describe "surface header (Phase 66)" do
      test "does not render the surface badge linking to /audit/coverage when coverage is disabled",
           %{
             conn: conn
           } do
        {:ok, _lv, html} = live(conn, "/audit/actors/user/surface_header_test")

        # Surface header tl-topbar (BEM operator surface component)
        assert html =~ ~s|class="tl-topbar"|

        # Badge link to /audit/coverage (D-31d) should be hidden
        refute html =~ ~s|href="/audit/coverage"|
      end
    end
  end

  defmodule Threadline.OperatorSurface.Live.ActorLiveReadFailureTest do
    alias Threadline.Test.Txid
    use Threadline.DataCase, async: false

    use Threadline.OperatorSurfaceCase,
      endpoint: Threadline.OperatorSurface.ActorLiveTest.FlakyEndpoint

    import ExUnit.CaptureLog

    alias Threadline.Capture.AuditTransaction

    # Every test here fails a read on purpose; keep its log line out of the run.
    @moduletag :capture_log

    @unavailable_body "Threadline couldn’t load this actor’s activity. Try again."

    setup_all do
      start_endpoint!(@endpoint)
      :ok
    end

    setup do
      Application.delete_env(:threadline, :test_actor_read_failure)
      on_exit(fn -> Application.delete_env(:threadline, :test_actor_read_failure) end)

      {:ok, conn: Phoenix.ConnTest.build_conn()}
    end

    defp fail_reads(mode \\ :raise),
      do: Application.put_env(:threadline, :test_actor_read_failure, mode)

    defp restore_reads, do: Application.delete_env(:threadline, :test_actor_read_failure)

    defp insert_transactions(actor_id, count) do
      base_time = DateTime.utc_now()

      for i <- 1..count do
        Repo.insert!(
          AuditTransaction.changeset(%{
            txid: Txid.next(),
            occurred_at: DateTime.add(base_time, -i, :second),
            actor_ref: %{"type" => "user", "id" => actor_id}
          }),
          repo_opts()
        )
      end
    end

    defp row_count(html),
      do: Regex.scan(~r/data-testid="actor-transaction-row"/, html) |> length()

    defp assert_unavailable(lv, actor_id) do
      html = render(lv)

      assert has_element?(lv, ~s(.tl-page-state[role="alert"] h1), "Actor activity unavailable")
      assert Regex.scan(~r/<h1\b/, html) |> length() == 1
      assert html =~ @unavailable_body
      assert has_element?(lv, ~s(button[phx-click="retry"]), "Retry")

      assert has_element?(
               lv,
               ~s(.tl-page-state a[href="/audit_flaky/timeline?actor_kind=user&actor_id=#{actor_id}"]),
               "Open timeline"
             )

      assert has_element?(
               lv,
               ~s(nav[aria-label="Breadcrumb"] a[href="/audit_flaky/timeline"]),
               "Timeline"
             )

      assert has_element?(lv, ~s(nav[aria-label="Breadcrumb"] span), "Actor - user/#{actor_id}")

      refute html =~ "synthetic actor read outage"
      refute has_element?(lv, ".tl-detail-header")
      refute has_element?(lv, ~s([aria-label="Actor activity window"]))
      refute has_element?(lv, ~s([data-testid="actor-transaction-row"]))
      refute html =~ "No actor activity"
    end

    test "a failed read on open shows the unavailable state and Retry reads again", %{conn: conn} do
      insert_transactions("fails_on_open", 2)
      fail_reads()

      {:ok, lv, html} = live(conn, "/audit_flaky/actors/user/fails_on_open")
      assert_unavailable(lv, "fails_on_open")
      assert html =~ "Actor activity unavailable"
      assert html =~ "Threadline couldn’t load this actor’s activity. Try again."

      lv |> element("button", "Retry") |> render_click()
      assert_unavailable(lv, "fails_on_open")

      restore_reads()
      html = lv |> element("button", "Retry") |> render_click()

      assert row_count(html) == 2
      assert html =~ "2 transactions"
      refute html =~ "Actor activity unavailable"
    end

    test "a read that exits is a failed read too", %{conn: conn} do
      fail_reads(:exit)

      log =
        capture_log(fn ->
          {:ok, lv, _html} = live(conn, "/audit_flaky/actors/user/exits_on_open")
          assert_unavailable(lv, "exits_on_open")
        end)

      assert log =~ "threadline actor activity read failed: exit"
      refute log =~ "synthetic actor read outage"
      refute log =~ "exits_on_open"
    end

    test "a failed read is logged with its kind and nothing from the request", %{conn: conn} do
      fail_reads()

      log =
        capture_log(fn ->
          {:ok, lv, _html} = live(conn, "/audit_flaky/actors/user/logged_on_open")
          assert_unavailable(lv, "logged_on_open")
        end)

      assert log =~ "threadline actor activity read failed: RuntimeError"
      refute log =~ "synthetic actor read outage"
      refute log =~ "logged_on_open"
    end

    test "a failed window change shows the unavailable state and Retry keeps the window", %{
      conn: conn
    } do
      insert_transactions("fails_on_window", 2)
      {:ok, lv, _html} = live(conn, "/audit_flaky/actors/user/fails_on_window")

      fail_reads()
      render_click(lv, "set-window", %{"hours" => "168"})
      assert_unavailable(lv, "fails_on_window")

      restore_reads()
      html = lv |> element("button", "Retry") |> render_click()

      assert row_count(html) == 2
      assert has_element?(lv, ~s([phx-value-hours="168"][aria-pressed="true"]))
    end

    test "a failed older page shows the unavailable state and Retry starts the window again", %{
      conn: conn
    } do
      insert_transactions("fails_on_page", 51)
      {:ok, lv, html} = live(conn, "/audit_flaky/actors/user/fails_on_page")
      assert row_count(html) == 50

      fail_reads()
      render_hook(lv, "next-page", %{})
      assert_unavailable(lv, "fails_on_page")

      # A second request from a stale page must not read or crash.
      render_hook(lv, "next-page", %{})
      render_hook(lv, "prev-page", %{})
      assert_unavailable(lv, "fails_on_page")

      restore_reads()
      html = lv |> element("button", "Retry") |> render_click()

      assert row_count(html) == 50
      assert html =~ "50 transactions"
    end

    test "a forged retry is ignored on a loaded page and on an invalid reference", %{conn: conn} do
      insert_transactions("forged_retry", 1)
      {:ok, lv, _html} = live(conn, "/audit_flaky/actors/user/forged_retry")
      assert render_hook(lv, "retry", %{}) =~ "1 transaction"

      {:ok, invalid, _html} = live(conn, "/audit_flaky/actors/not_a_kind/123")
      assert render_hook(invalid, "retry", %{}) =~ "Invalid actor reference"
    end
  end

  defmodule Threadline.OperatorSurface.Live.ActorLiveScopedTest do
    alias Threadline.Test.Txid
    use Threadline.DataCase, async: false

    use Threadline.OperatorSurfaceCase,
      endpoint: Threadline.OperatorSurface.ActorLiveTest.ScopedEndpoint

    alias Threadline.Capture.{AuditChange, AuditTransaction}

    setup_all do
      start_endpoint!(@endpoint)
      :ok
    end

    setup do
      {:ok, conn: Phoenix.ConnTest.build_conn()}
    end

    defp insert_transaction(attrs, storage_schema \\ "threadline") do
      defaults = %{
        txid: Txid.next(),
        occurred_at: DateTime.utc_now()
      }

      Repo.insert!(
        AuditTransaction.changeset(Map.merge(defaults, attrs)),
        repo_opts(storage_schema)
      )
    end

    defp insert_change(transaction, attrs, storage_schema \\ "threadline") do
      defaults = %{
        transaction_id: transaction.id,
        table_schema: "public",
        table_name: "support_visible",
        table_pk: %{"id" => Ecto.UUID.generate()},
        op: "update",
        data_after: %{"id" => "support-row", "status" => "open"},
        changed_fields: ["status"],
        changed_from: %{"status" => "closed"},
        captured_at: transaction.occurred_at || DateTime.utc_now()
      }

      Repo.insert!(
        AuditChange.changeset(Map.merge(defaults, attrs)),
        repo_opts(storage_schema)
      )
    end

    test "scoped actor history hides out-of-scope actor events", %{conn: conn} do
      repo = Threadline.Test.Repo

      repo.insert!(
        AuditTransaction.changeset(%{
          txid: Txid.next(),
          occurred_at: DateTime.utc_now(),
          actor_ref: %{"type" => "user", "id" => "scoped_actor"},
          source: "admin"
        }),
        repo_opts()
      )

      assert {:ok, _lv, html} = live(conn, "/audit_scoped/actors/user/scoped_actor")
      assert html =~ "No transactions or actions are linked to this actor yet."
      refute html =~ "View Incident"
    end

    test "a support-scoped account sees scoped activity without change labels", %{conn: conn} do
      actor_id = "support_view_#{System.unique_integer([:positive])}"

      txn =
        insert_transaction(%{
          actor_ref: %{"type" => "user", "id" => actor_id},
          source: "support"
        })

      insert_change(txn, %{table_name: "tickets"})

      {:ok, _lv, html} = live(conn, "/audit_scoped/actors/user/#{actor_id}")

      assert html =~ "Read-only support access"
      assert html =~ "Scoped activity"
      assert html =~ "Changes unavailable"
      refute html =~ "UPDATE tickets"
    end

    test "scoped actor rows use honest fallback without leaking table/change labels", %{
      conn: conn
    } do
      tx_id = "scoped_visible_#{System.unique_integer([:positive])}"

      txn =
        insert_transaction(%{
          actor_ref: %{"type" => "user", "id" => tx_id},
          occurred_at: DateTime.utc_now(),
          source: "support"
        })

      insert_change(txn, %{
        table_name: "sensitive_admin_table",
        changed_fields: ["classified_label", "escalation_reason"]
      })

      {:ok, _lv, html} = live(conn, "/audit_scoped/actors/user/#{tx_id}")

      assert html =~ "Changes unavailable"
      assert html =~ "Open transaction"
      refute html =~ "sensitive_admin_table"
      refute html =~ "classified_label"
      refute html =~ "escalation_reason"
    end
  end
end
