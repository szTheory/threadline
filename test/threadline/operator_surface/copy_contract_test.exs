if Code.ensure_loaded?(Phoenix.LiveView) do
  defmodule Threadline.OperatorSurface.CopyContractTest.Auth do
    def authorize(_), do: true
  end

  defmodule Threadline.OperatorSurface.CopyContractTest.FakeUser do
    use Ecto.Schema

    @primary_key {:id, :string, autogenerate: false}
    schema "users" do
      field(:name, :string)
    end
  end

  defmodule Threadline.OperatorSurface.CopyContractTest.FakeTicketReply do
    use Ecto.Schema

    @primary_key {:id, :string, autogenerate: false}
    schema "ticket_replies" do
      field(:body, :string)
    end
  end

  defmodule Threadline.OperatorSurface.CopyContractTest.Router do
    use Threadline.OperatorSurfaceTest.Router

    alias Threadline.OperatorSurface.CopyContractTest.Auth

    scope "/" do
      pipe_through(:browser)

      Threadline.OperatorSurface.Router.threadline_operator_surface("/audit",
        adopter_acknowledges_unauthenticated: true,
        repo: Threadline.Test.Repo,
        schemas: %{
          "ticket_replies" => Threadline.OperatorSurface.CopyContractTest.FakeTicketReply,
          "users" => Threadline.OperatorSurface.CopyContractTest.FakeUser
        },
        coverage_authorize_fn: &Auth.authorize/1,
        policy_authorize_fn: &Auth.authorize/1,
        evidence_authorize_fn: &Auth.authorize/1,
        export_authorize_fn: &Auth.authorize/1
      )
    end
  end

  defmodule Threadline.OperatorSurface.CopyContractTest.Endpoint do
    use Threadline.OperatorSurfaceTest.Endpoint,
      router: Threadline.OperatorSurface.CopyContractTest.Router
  end

  defmodule Threadline.OperatorSurface.CopyContractTest do
    alias Threadline.Test.Txid
    use Threadline.DataCase, async: false
    import Phoenix.Component

    use Threadline.OperatorSurfaceCase,
      endpoint: Threadline.OperatorSurface.CopyContractTest.Endpoint

    alias Threadline.Capture.AuditChange
    alias Threadline.Capture.AuditTransaction
    alias Threadline.Governance.{ExportJob, RetentionRun, SavedView}
    alias Threadline.OperatorSurface.Components.SurfaceHeader
    alias Threadline.OperatorSurface.Components.UnsupportedView
    alias Threadline.OperatorSurface.Presentation
    alias Threadline.OperatorSurface.UI
    alias Threadline.OperatorSurface.Unsupported
    alias Threadline.Semantics.ActorRef
    alias Threadline.Test.Repo
    alias Threadline.Test.SourceFamily

    @coverage Threadline.OperatorSurface.Coverage.Snapshot.from_coverage([{:covered, "orders"}],
                last_checked_at: ~U[2026-06-04 00:00:00Z]
              )
    @expected_shell_groups ["Investigate", "Audit readiness", "Results & exports", "Display"]
    @allowed_evidence_verdict_terms ["Inferred", "Unsupported"]
    @allowed_proof_contexts []
    @allowed_code_contexts ["code", "advanced details", "error details", "tooltips"]
    @camel_case_model_names ~w(AuditTransaction AuditChange AuditAction ActorRef)
    @title_case_state_leaks [
      "Invalid Actor Reference",
      "Action Denied",
      "Unsupported View",
      "Transaction Not Found"
    ]
    @long_correlation_id "corr_00000000-0000-4000-8000-000000000179-threadline-copy-contract"
    @transaction_live_path "lib/threadline/operator_surface/live/transaction_live.ex"
    @row_history_live_path "lib/threadline/operator_surface/live/row_history_live.ex"
    @row_history_view_path "lib/threadline/operator_surface/live/row_history_view.ex"
    @actor_live_path "lib/threadline/operator_surface/live/actor_live.ex"
    @evidence_live_path "lib/threadline/operator_surface/live/evidence_live.ex"
    @export_status_live_path "lib/threadline/operator_surface/live/export_status_live.ex"
    @presentation_path "lib/threadline/operator_surface/presentation.ex"
    @policy_redaction_live_path "lib/threadline/operator_surface/live/policy_redaction_live.ex"
    @retention_live_path "lib/threadline/operator_surface/live/retention_history_live.ex"

    setup_all do
      original_interval = Application.get_env(:threadline, :coverage_poll_ms)
      Application.put_env(:threadline, :coverage_poll_ms, 5_000)

      on_exit(fn ->
        if original_interval do
          Application.put_env(:threadline, :coverage_poll_ms, original_interval)
        else
          Application.delete_env(:threadline, :coverage_poll_ms)
        end
      end)

      start_endpoint!(@endpoint)
      :ok
    end

    setup do
      Repo.delete_all(SavedView, repo_opts())
      Repo.delete_all(ExportJob, repo_opts())
      Repo.delete_all(RetentionRun, repo_opts())

      {:ok, actor_ref} = ActorRef.new(:user, "copy-contract-operator")

      conn =
        build_conn()
        |> Plug.Test.init_test_session(
          threadline_actor_ref: Jason.encode!(ActorRef.to_map(actor_ref))
        )

      {:ok, conn: conn}
    end

    test "shell nav exposes only the D-01 visible group labels" do
      html = render_shell()

      assert shell_group_labels(html) == @expected_shell_groups
      assert shell_theme_labels(html) == ["System", "Light", "Dark", "Local", "UTC"]
      assert html =~ ~s|href="/audit/timeline"|
      refute html =~ ~s|data-testid="operator-nav-overview"|
      assert html =~ ~s|data-testid="operator-nav-timeline"|
      assert html =~ ~s|data-testid="operator-nav-coverage"|
      assert html =~ ~s|data-testid="operator-nav-evidence"|
      assert html =~ ~s|data-testid="operator-nav-policy"|
      assert html =~ ~s|data-testid="operator-nav-retention"|
      assert html =~ ~s|data-testid="operator-nav-exports"|
    end

    test "Timeline is the investigation landing with no separate Overview presentation", %{
      conn: conn
    } do
      html = render_timeline(conn)

      assert html =~ ~s|class="tl-timeline-command__title">Timeline</h1>|
      assert html =~ ~s|href="/audit/timeline"|
      assert html =~ ~s|aria-current="page"|
      refute html =~ "Audit overview"
      refute Regex.match?(~r/class="[^"]*\btl-home\b/, html)
    end

    test "primary shell and Timeline copy avoid unsafe vocabulary while keeping allowed contexts documented",
         %{conn: conn} do
      text =
        Enum.map_join([render_shell(), render_timeline(conn)], "\n", &visible_text/1)

      assert @allowed_evidence_verdict_terms == ["Inferred", "Unsupported"]
      assert @allowed_proof_contexts == []
      assert "advanced details" in @allowed_code_contexts

      refute text =~ "!"

      for leak <- @title_case_state_leaks do
        refute text =~ leak
      end

      for model <- @camel_case_model_names do
        refute text =~ model
      end

      refute text =~ ~r/\b(Prove|proofs?|Proof)\b/
    end

    test "primary Timeline copy keeps incident-pressure vocabulary calm and domain-specific",
         %{conn: conn} do
      seed_timeline_change!()
      html = render_timeline(conn)
      text = visible_text(html)

      assert html =~ ~s(aria-label="Open transaction")

      for expected <- [
            "Timeline",
            "matching changes",
            "Carry to Exports",
            "Export changes"
          ] do
        assert text =~ expected
      end

      refute text =~ "!"

      for unsafe <- [
            "robust",
            "seamless",
            "powerful",
            "SIEM",
            "immutable ledger",
            "compliance suite",
            "event sourcing",
            "raw storage",
            "trigger function",
            "query engine"
          ] do
        refute String.contains?(String.downcase(text), String.downcase(unsafe)),
               "Timeline primary copy leaked unsafe framing: #{unsafe}"
      end
    end

    test "primary Coverage copy answers readiness without generic Timeline or completion overclaims",
         %{conn: conn} do
      text = conn |> render_coverage() |> visible_text()

      for expected <- [
            "Audit coverage",
            # 197-02 density edit: the verdict panel's "Selected schema readiness"
            # eyebrow and "selected schema: …" meta line were removed; readiness
            # naming lives in the page subtitle and the header's "Schema:" meta.
            "Selected-schema audit readiness",
            "Schema:",
            "Needs a fix",
            "Not covered",
            "Expected gap",
            "Add capture",
            "View activity"
          ] do
        assert text =~ expected
      end

      for unsafe <- [
            "capture is complete",
            "complete timeline answers",
            "Open Timeline",
            "Timeline can answer from every tracked table",
            "Timeline results may be incomplete for these tables",
            "rerun the timeline search"
          ] do
        refute String.contains?(String.downcase(text), String.downcase(unsafe)),
               "Coverage primary copy leaked retired readiness framing: #{unsafe}"
      end
    end

    test "copy affordances bind every visible short ref to the full forensic value" do
      assigns = %{value: @long_correlation_id}

      html =
        rendered_to_string(~H"""
        <UI.Display.ref value={@value} kind="correlation" copy_label="Copy request or job ID" />
        """)

      visible =
        Presentation.ref(@long_correlation_id, kind: :correlation).visible

      copy_targets = extract_copy_targets(html)

      assert visible != @long_correlation_id
      assert html =~ visible
      assert copy_targets != []
      assert Enum.all?(copy_targets, &(&1 == @long_correlation_id))
      refute Enum.member?(copy_targets, visible)
    end

    test "shared unsupported descriptors use sentence-case unavailable and permission copy" do
      descriptor_expectations = [
        {:coverage_unavailable, "Coverage isn’t turned on", "Your app hasn’t enabled Coverage."},
        {:policy_redaction_unavailable, "Audit field rules aren’t turned on",
         "Your app hasn’t enabled Audit field rules."},
        {:evidence_unavailable, "Results aren’t turned on", "Your app hasn’t enabled Results."},
        {:retention_unavailable, "Audit cleanup isn’t turned on",
         "Your app hasn’t enabled Audit cleanup"}
      ]

      for {key, title, body} <- descriptor_expectations do
        descriptor = Unsupported.descriptor(key)
        html = render_component(&UnsupportedView.unsupported_view/1, %{descriptor: descriptor})

        assert descriptor.title == title
        assert html =~ title
        assert html =~ body
        # Every unavailable screen says in plain words that the app hasn't turned it on.
        refute html =~ "support lane"
        refute html =~ "This is not a permissions issue."
        refute html =~ "Unsupported View"
      end

      denied = Unsupported.export_denied_descriptor()
      denied_html = render_component(&UnsupportedView.unsupported_view/1, %{descriptor: denied})

      assert denied.title == "Export access needed"

      assert denied_html =~
               "You don’t have access to exports. Ask your developers to give your account export access."

      refute denied_html =~ "export_authorize_fn"
      refute denied_html =~ "export surface"
      refute denied_html =~ "Action Denied"
    end

    test "Retention source locks the current destructive-flow labels and state copy" do
      source = retention_source()

      for expected <- [
            ~s(open_label: "Permanently delete"),
            ~s(title: "Permanently delete old audit history?"),
            ~s(cancel_label: "Keep audit data"),
            ~s(submit_label: "Permanently delete"),
            "Recent cleanups",
            # The next two answer pruner replies this page cannot be made to
            # receive, so no mounted test reaches them.
            "Audit cleanup isn’t running right now. Refresh and try again.",
            "The cleanup couldn’t start. Refresh the history and try again.",
            "Cleanup history could not be loaded",
            "Refresh cleanup history",
            "No cleanups recorded",
            "Scheduled and manually started cleanups will appear here."
          ] do
        assert source =~ expected
      end

      for retired <- [
            "Retention runtime is unavailable",
            "A retention prune is already",
            "The prune request",
            "The prune could not",
            "Prune could not",
            "Prune request accepted",
            "start this retention prune",
            "Deletion estimate is unavailable",
            "check the saved results"
          ] do
        refute source =~ retired
      end

      refute source =~ "Could not prune — confirmation did not match."
      refute source =~ ">Cancel<"
      refute source =~ "data-confirm"
    end

    test "Retention source keeps one policy-level destructive action path" do
      source = retention_source()

      [before_table, table_and_after] =
        String.split(source, ~s(data-testid="retention-runs-table"), parts: 2)

      assert occurrences(source, ~s(open_label: "Permanently delete")) == 1
      assert occurrences(source, ~s(submit_label: "Permanently delete")) == 1
      assert occurrences(source, ~s(phx-submit="prune_now")) == 1

      assert occurrences(source, "See all cleanup results") == 1
      assert occurrences(source, ">Cleanup results<") == 1
      refute source =~ "Saved cleanup results"
      refute source =~ "Saved results"
      refute table_and_after =~ "<:action"
      refute table_and_after =~ "open_prune_modal"
      refute table_and_after =~ "tl-button--danger"
      assert source =~ ~s(data-testid="retention-runs-table")
      assert source =~ ~s(data-testid="retention-runs-table-el")

      for forbidden <- ["@tailwind", "shadcn", "Heroicons", ~s(phx-value-id=)] do
        refute source =~ forbidden
      end
    end

    test "Phase 186 detail source locks H1/detail title distinctions and actor atom safety" do
      transaction = source(@transaction_live_path)
      row_route = source(@row_history_live_path)
      row_drawer = source(@row_history_view_path)
      actor = source(@actor_live_path)

      assert transaction =~ ~s(title="Transaction")
      assert transaction =~ ~s|aria-label="Transaction summary"|
      assert transaction =~ ~s|key="Transaction id"|

      assert row_route =~ ~s(title="Row history")

      assert row_route =~
               ~S|<UI.Page.detail_header title={row_history_detail_title(@table, @record_id)}>|

      assert row_route =~ ~S|defp row_history_detail_title(table, record_id) do|
      assert row_route =~ ~S|"#{table} / #{Presentation.short_id(record_id, 14)}"|

      assert row_drawer =~ ~s(data-testid="row-history-drawer")

      assert row_drawer =~
               ~S|Row history: {@table}|

      assert actor =~ ~s(title="Actor activity")
      assert actor =~ ~S|<UI.Page.detail_header title={actor_detail_title(@actor_ref)}>|
      assert actor =~ ~S|defp safe_actor_kind(kind) when is_binary(kind) do|
      assert actor =~ ~S|Enum.find(@actor_kinds, &(Atom.to_string(&1) == kind))|
      refute actor =~ "String.to_atom("
    end

    test "Phase 186 governance source locks focused copy and redaction remains non-destructive" do
      evidence = source(@evidence_live_path)
      redaction = source(@policy_redaction_live_path)
      retention = retention_source()

      assert evidence =~ "Cleanup result not found"
      assert evidence =~ "Result not found"
      assert evidence =~ "No results yet"
      assert evidence =~ "This result doesn’t exist or may have been removed."
      assert evidence =~ "Saved results will appear here when your app records them."

      assert evidence =~ ~s(aria-label="Results actions")
      assert evidence =~ "Carry to Exports"

      assert redaction =~ ~s(aria-label="Redaction policy posture")

      assert redaction =~ "Configured policy matches deployed trigger policy"
      assert redaction =~ "Tables with drift"

      assert redaction =~
               "does not establish whether historical audit rows or downstream exports were redacted"

      for forbidden <- [
            "Prune records permanently",
            "Run retention prune",
            "Apply redaction",
            "Preview redaction",
            "Test redaction"
          ] do
        refute redaction =~ forbidden
      end

      refute retention =~ "mismatch_flash"
    end

    test "Phase 186 export source locks real completed downloads and non-ready status text" do
      source = SourceFamily.read!(@export_status_live_path)
      presentation_source = source(@presentation_path)
      download_attrs = export_download_attrs_block(source)
      status_label_block = export_status_label_block(presentation_source)

      assert download_attrs =~ ~s(href: "\#{base_path}/exports/download/\#{job.id}")
      assert download_attrs =~ ~s(class: "tl-button tl-button--primary tl-button--compact")
      refute download_attrs =~ "aria-disabled"
      refute download_attrs =~ "tabindex"
      refute download_attrs =~ "data-tl-mutating"

      assert source =~ "readiness = Presentation.export_readiness(assigns.job)"
      assert source =~ ~s|:if={@readiness == :ready}|
      assert source =~ "Download export"
      assert source =~ "Presentation.export_status_label(assigns.job)"
      assert source =~ ~s|<UI.Display.badge variant={@badge_variant} role="status">|

      for label <- ["Queued", "Processing", "Failed", "Export expired", "File unavailable"] do
        assert status_label_block =~ label
      end
    end

    test "presentation status labels keep evidence verdicts but use sentence-case fallback" do
      assert Presentation.status_label(:proven) == "Proven"
      assert Presentation.status_label(:inferred_posture) == "Inferred"
      assert Presentation.status_label(:unsupported) == "Unsupported"
      assert Presentation.status_label(:custom_review_state) == "Custom review state"
    end

    test "host-recorded coverage statuses use the Coverage words" do
      assert Presentation.status_label("covered") == "Covered"
      assert Presentation.status_label("uncovered") == "Not covered"
    end

    defp render_shell do
      render_component(&SurfaceHeader.surface_header/1, %{
        coverage: @coverage,
        base_path: "/audit",
        coverage_enabled: true,
        policy_enabled: true,
        evidence_enabled: true,
        exports_enabled: true,
        current: nil,
        scoped: true
      })
    end

    defp render_timeline(conn) do
      path = "/audit/timeline?from=2020-01-01T00:00&to=2020-01-02T00:00&table=ticket_replies"

      case live(conn, path) do
        {:ok, _view, html} -> html
        {:error, {:live_redirect, %{to: redirect_path}}} -> conn |> live(redirect_path) |> elem(2)
      end
    end

    defp render_coverage(conn) do
      {:ok, _view, html} = live(conn, "/audit/coverage")
      html
    end

    defp retention_source do
      source(@retention_live_path) <>
        "\n" <> source(Path.rootname(@retention_live_path) <> "/components.ex")
    end

    defp source(path), do: File.read!(path)

    defp occurrences(haystack, needle) do
      haystack
      |> String.split(needle)
      |> length()
      |> Kernel.-(1)
    end

    defp export_download_attrs_block(source) do
      source
      |> String.split("defp download_link_attrs", parts: 2)
      |> List.last()
      |> String.split("defp group_jobs", parts: 2)
      |> List.first()
    end

    defp export_status_label_block(presentation_source) do
      presentation_source
      |> String.split("def export_status_label", parts: 2)
      |> List.last()
      |> String.split("@spec secondary_ref", parts: 2)
      |> List.first()
    end

    defp seed_timeline_change! do
      occurred_at = ~U[2020-01-01 12:00:00Z]

      txn =
        Repo.insert!(
          AuditTransaction.changeset(%{
            txid: Txid.next(),
            occurred_at: occurred_at,
            actor_ref: %{"type" => "user", "id" => "copy-contract-operator"},
            source: "support"
          }),
          repo_opts()
        )

      Repo.insert!(
        AuditChange.changeset(%{
          transaction_id: txn.id,
          table_schema: "public",
          table_name: "ticket_replies",
          table_pk: %{"id" => "copy-contract-row"},
          op: "insert",
          data_after: %{"body" => "copy contract row"},
          changed_fields: nil,
          captured_at: occurred_at
        }),
        repo_opts()
      )
    end

    defp shell_group_labels(html) do
      ~r/<section[^>]*class="[^"]*\btl-shell-nav__group\b(?![^"]*\btl-theme-picker\b)[^"]*"[^>]*>.*?<h2[^>]*class="[^"]*\btl-shell-nav__label\b[^"]*"[^>]*>(.*?)<\/h2>/s
      |> Regex.scan(html)
      |> Enum.map(fn [_, label] -> normalize_text(label) end)
    end

    defp shell_theme_labels(html) do
      ~r/<button[^>]*class="[^"]*\btl-theme-picker__option\b[^"]*"[^>]*>(.*?)<\/button>/s
      |> Regex.scan(html)
      |> Enum.map(fn [_, body] -> body |> String.replace(~r/<[^>]+>/, " ") |> normalize_text() end)
    end

    defp visible_text(html) do
      html
      |> String.replace(~r/<script.*?<\/script>/s, " ")
      |> String.replace(~r/<style.*?<\/style>/s, " ")
      |> String.replace(~r/<[^>]+>/, " ")
      |> normalize_text()
    end

    defp normalize_text(value) do
      value
      |> html_unescape()
      |> String.replace(~r/\s+/, " ")
      |> String.trim()
    end

    defp extract_copy_targets(html) do
      Regex.scan(~r/data-tl-copy="([^"]*)"/, html)
      |> Enum.map(fn [_, value] -> html_unescape(value) end)
    end

    defp html_unescape(value) do
      value
      |> String.replace("&amp;", "&")
      |> String.replace("&lt;", "<")
      |> String.replace("&gt;", ">")
      |> String.replace("&quot;", "\"")
      |> String.replace("&#39;", "'")
    end
  end
end
