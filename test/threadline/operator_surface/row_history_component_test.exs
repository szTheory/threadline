if Code.ensure_loaded?(Phoenix.LiveView) do
  defmodule Threadline.OperatorSurface.RowHistoryComponentTest.FakeUser do
    use Ecto.Schema

    @primary_key {:id, :string, autogenerate: false}
    schema "users" do
      field(:email, :string)
      field(:name, :string)
      field(:closed_at, :utc_datetime_usec)
      field(:updated_at, :utc_datetime_usec)
    end
  end

  defmodule Threadline.OperatorSurface.RowHistoryComponentTest do
    alias Threadline.Test.Txid
    use ExUnit.Case, async: false
    import Phoenix.LiveViewTest
    import Ecto.Query
    import Threadline.StorageSchemaCase

    alias Threadline.Capture.{AuditChange, AuditTransaction}
    alias Threadline.OperatorSurface.Live.RowHistoryView
    alias Threadline.OperatorSurface.RowHistoryComponentTest.FakeUser
    alias Threadline.Test.Repo

    # We test it using render_component/2

    setup_all do
      :ok
    end

    setup do
      Repo.delete_all(AuditChange, repo_opts())
      Repo.delete_all(AuditTransaction, repo_opts())
      Repo.delete_all(Threadline.Semantics.AuditAction, repo_opts())
      {:ok, %{}}
    end

    @tag :transaction_snapshot_intent
    test "invalid time keeps scoped history but skips the snapshot read, with a valid-read control" do
      at = ~U[2026-06-04 12:30:00.000000Z]
      txn = insert_transaction(%{occurred_at: at, source: "support"})

      insert_change(txn, %{
        table_pk: %{"id" => "invalid-component"},
        data_after: %{"id" => "invalid-component", "name" => "Stored snapshot"},
        captured_at: at
      })

      caller = self()

      scope_query_fn = fn query, _scope, context ->
        send(caller, {:scoped_history_read, context.surface})
        scope_operator_query(query, %{source: "support"}, context)
      end

      assigns = %{
        id: "snapshot-proof",
        table: "users",
        record_id: "invalid-component",
        base_path: "/audit",
        history_path: "/audit/rows/users/invalid-component",
        threadline_schemas: %{"users" => FakeUser},
        repo: Repo,
        as_of: nil,
        scope: %{source: "support"},
        scope_query_fn: scope_query_fn
      }

      invalid =
        render_component(
          Threadline.OperatorSurface.Live.RowHistoryComponent,
          Map.put(assigns, :snapshot_invalid?, true)
        )

      assert invalid =~ "This snapshot time is invalid."
      refute invalid =~ "Stored snapshot"
      assert_receive {:scoped_history_read, :row_history}
      refute_receive {:scoped_history_read, :row_history}, 100
      valid = render_component(Threadline.OperatorSurface.Live.RowHistoryComponent, assigns)
      assert valid =~ "Stored snapshot"
      assert_receive {:scoped_history_read, :row_history}
      assert_receive {:scoped_history_read, :row_history}
    end

    test "renders error when schema is missing" do
      html =
        render_component(Threadline.OperatorSurface.Live.RowHistoryComponent, %{
          id: "test-history",
          table: "unknown_table",
          record_id: "1",
          base_path: "/audit/transactions/123",
          threadline_schemas: %{},
          repo: Threadline.Test.Repo,
          as_of: nil
        })

      assert html =~ "Row history:"
      assert html =~ "Row history isn’t set up for unknown_table."
    end

    test "keeps the full row id copy control inside the row-history drawer" do
      record_id = "row-" <> String.duplicate("x", 180)

      html =
        render_component(Threadline.OperatorSurface.Live.RowHistoryComponent, %{
          id: "test-history",
          table: "unknown_table",
          record_id: record_id,
          base_path: "/audit/transactions/123",
          threadline_schemas: %{},
          repo: Threadline.Test.Repo,
          as_of: nil
        })

      drawer =
        html |> LazyHTML.from_fragment() |> LazyHTML.query("[data-testid=row-history-drawer]")

      assert drawer
             |> LazyHTML.query("button[aria-label='Copy row id']")
             |> LazyHTML.attribute("data-tl-copy") == [
               record_id
             ]

      assert drawer
             |> LazyHTML.query("button[aria-label='Copy row id']")
             |> LazyHTML.attribute("title") == [record_id]
    end

    test "uses explicit close and history paths when supplied" do
      captured_at = ~U[2026-06-04 12:30:00Z]
      txn = insert_transaction(%{occurred_at: captured_at})

      insert_change(txn, %{
        table_pk: %{"id" => "row-path-component"},
        data_after: %{"id" => "row-path-component", "name" => "Path Value"},
        changed_fields: ["id", "name"],
        captured_at: captured_at
      })

      html =
        render_component(Threadline.OperatorSurface.Live.RowHistoryComponent, %{
          id: "test-history",
          table: "users",
          record_id: "row-path-component",
          base_path: "/audit",
          close_path: "/audit/timeline",
          history_path: "/audit/rows/users/row-path-component",
          threadline_schemas: %{"users" => FakeUser},
          repo: Threadline.Test.Repo,
          as_of: captured_at
        })

      assert html =~ ~s|href="/audit/timeline"|
      assert html =~ ~s|href="/audit/rows/users/row-path-component?as_of=2026-06-04T12%3A30%3A00|
      assert html =~ ~s|class="tl-drawer-container|
      assert html =~ ~s|class="tl-drawer|
      assert html =~ ~s|data-testid="row-history-drawer"|
      assert html =~ ~s|phx-window-keydown=|
      assert html =~ ~s|phx-key="escape"|
      assert html =~ ~s|data-tl-initial-focus|
      assert html =~ ~r/<a[^>]*>\s*(?:.|\n)*Close(?:.|\n)*<\/a>/
      refute html =~ "/audit/history/users/row-path-component"
    end

    test "fallback history path encodes slash-containing record ids as a single route segment" do
      captured_at = ~U[2026-06-04 12:30:00Z]
      txn = insert_transaction(%{occurred_at: captured_at})

      insert_change(txn, %{
        table_pk: %{"id" => "tenant/row-component"},
        data_after: %{"id" => "tenant/row-component", "name" => "Path Value"},
        changed_fields: ["id", "name"],
        captured_at: captured_at
      })

      html =
        render_component(Threadline.OperatorSurface.Live.RowHistoryComponent, %{
          id: "test-history",
          table: "users",
          record_id: "tenant/row-component",
          base_path: "/audit/transactions/#{txn.id}",
          threadline_schemas: %{"users" => FakeUser},
          repo: Threadline.Test.Repo,
          as_of: captured_at
        })

      assert html =~
               ~s|href="/audit/transactions/#{txn.id}/history/users/tenant%2Frow-component?as_of=2026-06-04T12%3A30%3A00|

      refute html =~ "/history/users/tenant/row-component"
    end

    test "renders sorted snapshot rows with shared semantic value tokens" do
      captured_at = ~U[2026-06-04 12:30:00Z]
      txn = insert_transaction(%{occurred_at: captured_at})

      insert_change(txn, %{
        table_pk: %{"id" => "row-semantic-1"},
        data_after: %{
          "id" => "row-semantic-1",
          "closed_at" => nil,
          "email" => "[REDACTED]",
          "name" => "<script>alert(1)</script>",
          "updated_at" => "2026-06-04T12:30:00Z"
        },
        changed_fields: ["id", "closed_at", "email", "name", "updated_at"],
        captured_at: captured_at
      })

      html =
        render_component(Threadline.OperatorSurface.Live.RowHistoryComponent, %{
          id: "test-history",
          table: "users",
          record_id: "row-semantic-1",
          base_path: "/audit/transactions/#{txn.id}",
          threadline_schemas: %{"users" => FakeUser},
          repo: Threadline.Test.Repo,
          as_of: captured_at
        })

      assert html =~ ~s|class="tl-value tl-value--null"|
      assert Regex.match?(~r/>\s*null\s*</, html)
      assert html =~ ~s|class="tl-value tl-value--redacted"|
      assert html =~ "[REDACTED]"
      assert html =~ ~s|title="2026-06-04T12:30:00Z"|
      assert html =~ "12:30 PM UTC"
      assert html =~ "&lt;script&gt;alert(1)&lt;/script&gt;"
      refute html =~ "<script>alert(1)</script>"
      refute html =~ ">nil<"
      refute html =~ "&quot;2026-06-04T12:30:00Z&quot;"
      refute html =~ ~s|tl-diff__arrow|
      refute html =~ "-&gt;"

      keys =
        html
        |> LazyHTML.from_fragment()
        |> LazyHTML.query("dt.tl-kv__key")
        |> Enum.map(&LazyHTML.text/1)

      assert keys == ~w(closed_at email id name updated_at)
    end

    test "shows the full snapshot value when embedded scripts are off" do
      previous = Application.get_env(:threadline, :operator_surface_embed_scripts)
      Application.put_env(:threadline, :operator_surface_embed_scripts, false)

      on_exit(fn ->
        if is_nil(previous),
          do: Application.delete_env(:threadline, :operator_surface_embed_scripts),
          else: Application.put_env(:threadline, :operator_surface_embed_scripts, previous)
      end)

      value = "The replacement label is ready. Please use it to return the package by Friday."

      html =
        render_component(&RowHistoryView.drawer/1, %{
          id: "snapshot-without-scripts",
          table: "ticket_replies",
          record_id: "reply-4521",
          close_path: nil,
          history_path: "/audit/rows/ticket_replies/reply-4521",
          snapshot_result: {:ok, %{"body" => value}},
          as_of_dt: ~U[2026-05-26 14:30:00Z],
          static_preview: true
        })

      assert html =~ value
      refute html =~ ~s|data-tl-copy="#{value}"|
      refute html =~ ~s|role="tooltip"|
    end

    test "keeps row-history scope_query_fn applied to history and snapshot lookup" do
      scoped_time = ~U[2026-06-04 12:30:00Z]
      hidden_time = DateTime.add(scoped_time, 60, :second)
      scoped_txn = insert_transaction(%{occurred_at: scoped_time, source: "support"})
      hidden_txn = insert_transaction(%{occurred_at: hidden_time, source: "admin"})

      insert_change(scoped_txn, %{
        table_pk: %{"id" => "row-scoped-1"},
        data_after: %{"id" => "row-scoped-1", "name" => "Scoped Value"},
        changed_fields: ["id", "name"],
        captured_at: scoped_time
      })

      insert_change(hidden_txn, %{
        table_pk: %{"id" => "row-scoped-1"},
        data_after: %{"id" => "row-scoped-1", "name" => "Admin Secret"},
        changed_fields: ["name"],
        changed_from: %{"name" => "Scoped Value"},
        captured_at: hidden_time
      })

      html =
        render_component(Threadline.OperatorSurface.Live.RowHistoryComponent, %{
          id: "test-history",
          table: "users",
          record_id: "row-scoped-1",
          base_path: "/audit/transactions/#{scoped_txn.id}",
          threadline_schemas: %{"users" => FakeUser},
          repo: Threadline.Test.Repo,
          scope: %{source: "support"},
          scope_query_fn: &scope_operator_query/3,
          as_of: scoped_time
        })

      assert html =~ "Scoped Value"
      refute html =~ "Admin Secret"
    end

    test "renders all 250 change rows for a 250-change record (D-16: drawer stays unbounded)" do
      txn = insert_transaction(%{occurred_at: ~U[2026-06-04 12:30:00Z]})
      base = ~U[2026-01-01 00:00:00.000000Z]

      for i <- 1..250 do
        insert_change(txn, %{
          table_pk: %{"id" => "row-drawer-250"},
          captured_at: DateTime.add(base, i, :microsecond)
        })
      end

      html =
        render_component(Threadline.OperatorSurface.Live.RowHistoryComponent, %{
          id: "test-history",
          table: "users",
          record_id: "row-drawer-250",
          base_path: "/audit/transactions/#{txn.id}",
          threadline_schemas: %{"users" => FakeUser},
          repo: Threadline.Test.Repo,
          as_of: nil
        })

      assert html |> LazyHTML.from_fragment() |> LazyHTML.query(".tl-change__op") |> Enum.count() ==
               250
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

    defp scope_operator_query(query, %{source: source}, %{surface: :row_history}) do
      source_txn_ids =
        from(at in AuditTransaction,
          where: at.source == ^source,
          select: at.id
        )

      from(ac in query, where: ac.transaction_id in subquery(source_txn_ids))
    end

    defp scope_operator_query(query, _scope, _context), do: query
  end
end
