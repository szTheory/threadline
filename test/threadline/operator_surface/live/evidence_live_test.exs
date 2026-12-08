if Code.ensure_loaded?(Phoenix.LiveView) do
  defmodule Threadline.OperatorSurface.EvidenceLiveTest.Auth do
    def authorize(_mirror), do: Application.get_env(:threadline, :test_allow_evidence, true)

    def authorize_exports(_mirror),
      do: Application.get_env(:threadline, :test_allow_exports, true)
  end

  defmodule Threadline.OperatorSurface.EvidenceLiveTest.UnavailableRepo do
    def all(_query, _opts \\ []),
      do: raise(DBConnection.ConnectionError, message: "synthetic evidence read outage")

    def one(_query, _opts \\ []),
      do: raise(DBConnection.ConnectionError, message: "synthetic evidence read outage")
  end

  defmodule Threadline.OperatorSurface.EvidenceLiveTest.Router do
    use Threadline.OperatorSurfaceTest.Router

    alias Threadline.OperatorSurface.EvidenceLiveTest.Auth

    scope "/" do
      pipe_through(:browser)

      Threadline.OperatorSurface.Router.threadline_operator_surface("/audit",
        adopter_acknowledges_unauthenticated: true,
        evidence_authorize_fn: &Auth.authorize/1,
        export_authorize_fn: &Auth.authorize_exports/1,
        repo: Threadline.Test.Repo
      )
    end
  end

  defmodule Threadline.OperatorSurface.EvidenceLiveTest.Endpoint do
    use Threadline.OperatorSurfaceTest.Endpoint,
      router: Threadline.OperatorSurface.EvidenceLiveTest.Router
  end

  defmodule Threadline.OperatorSurface.EvidenceLiveTest.UnavailableRouter do
    use Threadline.OperatorSurfaceTest.Router

    alias Threadline.OperatorSurface.EvidenceLiveTest.Auth
    alias Threadline.OperatorSurface.EvidenceLiveTest.UnavailableRepo

    scope "/" do
      pipe_through(:browser)

      Threadline.OperatorSurface.Router.threadline_operator_surface("/audit-unavailable",
        adopter_acknowledges_unauthenticated: true,
        evidence_authorize_fn: &Auth.authorize/1,
        export_authorize_fn: &Auth.authorize_exports/1,
        repo: UnavailableRepo
      )
    end
  end

  defmodule Threadline.OperatorSurface.EvidenceLiveTest.UnavailableEndpoint do
    use Threadline.OperatorSurfaceTest.Endpoint,
      router: Threadline.OperatorSurface.EvidenceLiveTest.UnavailableRouter
  end

  defmodule Threadline.OperatorSurface.EvidenceLiveTest do
    use Threadline.DataCase, async: false

    use Threadline.OperatorSurfaceCase,
      endpoint: Threadline.OperatorSurface.EvidenceLiveTest.Endpoint

    alias Threadline.Evidence.Subject
    alias Threadline.Governance.EvidenceRecord

    setup_all do
      Application.put_env(:threadline, :test_allow_evidence, true)
      Application.put_env(:threadline, :test_allow_exports, true)

      start_endpoint!(@endpoint)
      :ok
    end

    setup do
      Repo.delete_all(EvidenceRecord, repo_opts())
      {:ok, conn: build_conn()}
    end

    defp insert_evidence(attrs) do
      storage_schema = Keyword.get(attrs, :storage_schema, "threadline")
      attrs = Keyword.delete(attrs, :storage_schema)

      defaults = %{
        subject: "retention_run",
        subject_ref: %{"run_id" => Ecto.UUID.generate()},
        summary_status: "completed",
        recorded_at: ~U[2026-05-26 12:00:00.000000Z],
        provenance: %{"writer" => "threadline", "entrypoint" => "test"},
        detail: %{"deleted_count" => 2},
        schema_version: 1
      }

      %EvidenceRecord{}
      |> EvidenceRecord.changeset(Map.merge(defaults, Map.new(attrs)))
      |> Repo.insert!(repo_opts(storage_schema))
    end

    describe "mount /audit/evidence" do
      test "direct Evidence entry binds enabled copy controls and respects disabled embedded scripts",
           %{conn: conn} do
        insert_evidence(subject_ref: %{"run_id" => "direct-copy-ref"})
        {:ok, _view, html} = live(conn, "/audit/evidence")
        assert html =~ "Copy subject ref"
        assert html =~ "window.__tlCopyBound = true"
        original = Application.get_env(:threadline, :operator_surface_embed_scripts)

        on_exit(fn ->
          if is_nil(original),
            do: Application.delete_env(:threadline, :operator_surface_embed_scripts),
            else: Application.put_env(:threadline, :operator_surface_embed_scripts, original)
        end)

        Application.put_env(:threadline, :operator_surface_embed_scripts, false)
        {:ok, _view, disabled} = live(conn, "/audit/evidence")
        refute disabled =~ "Copy subject ref"
        refute disabled =~ "window.__tlCopyBound = true"
        assert disabled =~ "direct-copy-ref"
      end

      test "every supported exact recorded writer pair is bounded by its subject", %{conn: conn} do
        subjects =
          ~w(redaction_policy trigger_coverage retention_run retention_policy export_delivery support_scope_posture)

        assert Subject.supported_subjects() == subjects

        for subject <- subjects do
          reference = %{"probe" => "known-#{subject}"}

          insert_evidence(
            subject: subject,
            subject_ref: reference,
            provenance: %{
              "writer" => "threadline",
              "entrypoint" => "record_#{subject}",
              "secret" => "private-provenance-canary-251"
            }
          )

          query =
            URI.encode_query(%{
              "subject" => subject,
              "subject_ref_json" => Jason.encode!(reference)
            })

          {:ok, _view, html} = live(conn, "/audit/evidence?#{query}")
          assert html =~ "Recorded provenance"
          assert html =~ "Threadline writer via record_#{subject}"
          assert html =~ "Snapshot recorded at"

          assert html =~
                   "caller-overridable recorded metadata, not verified or authenticated identity"

          assert html =~ "2026-05-26T12:00:00.000000Z"
          refute html =~ "private-provenance-canary-251"
        end
      end

      test "custom partial mismatched and absent provenance never exposes values", %{conn: conn} do
        samples = [
          {%{}, "No recorded provenance metadata."},
          {%{"writer" => "threadline"},
           "Custom or unrecognized recorded metadata (values hidden)."},
          {%{"entrypoint" => "record_retention_run"},
           "Custom or unrecognized recorded metadata (values hidden)."},
          {%{"writer" => "threadline", "entrypoint" => "record_export_delivery"},
           "Custom or unrecognized recorded metadata (values hidden)."},
          {%{
             "writer" => "private-writer-canary-251",
             "entrypoint" => String.duplicate("private-entrypoint-canary-251", 30)
           }, "Custom or unrecognized recorded metadata (values hidden)."},
          {%{"other" => %{"secret" => "private-map-canary-251"}},
           "Custom or unrecognized recorded metadata (values hidden)."}
        ]

        for {{provenance, expected}, index} <- Enum.with_index(samples) do
          reference = %{"probe" => "custom-#{index}"}

          insert_evidence(
            subject_ref: reference,
            provenance: provenance,
            actor_ref: %{"type" => "service_account", "id" => "private-actor-canary-251"},
            detail: %{"secret" => "private-detail-canary-251"}
          )

          query =
            URI.encode_query(%{
              "subject" => "retention_run",
              "subject_ref_json" => Jason.encode!(reference)
            })

          {:ok, _view, html} = live(conn, "/audit/evidence?#{query}")
          assert html =~ expected
          refute html =~ "Threadline writer via"

          for canary <-
                ~w(private-writer-canary-251 private-entrypoint-canary-251 private-map-canary-251 private-actor-canary-251 private-detail-canary-251),
              do: refute(html =~ canary)
        end
      end

      test "equal recorded times preserve latest and append-only history without leaking arbitrary detail",
           %{conn: conn} do
        reference = %{"run_id" => "same-time-boundary"}

        for status <- ["queued", "running", "completed"] do
          insert_evidence(
            subject_ref: reference,
            summary_status: status,
            detail: %{"secret" => "same-time-private-canary-251"}
          )
        end

        query =
          URI.encode_query(%{
            "subject" => "retention_run",
            "subject_ref_json" => Jason.encode!(reference)
          })

        {:ok, latest, _} = live(conn, "/audit/evidence?#{query}")
        assert count_occurrences(render(latest), ~s(<article class="tl-record-card)) == 1
        {:ok, history, html} = live(conn, "/audit/evidence?#{query}&mode=history")
        assert count_occurrences(render(history), ~s(<article class="tl-record-card)) == 3
        assert html =~ "Append-only history"
        assert html =~ "Snapshot recorded at"
        refute html =~ "same-time-private-canary-251"
      end

      test "renders unsupported state when evidence access is disabled", %{conn: conn} do
        Application.put_env(:threadline, :test_allow_evidence, false)
        on_exit(fn -> Application.put_env(:threadline, :test_allow_evidence, true) end)

        {:ok, _view, html} = live(conn, "/audit/evidence")

        assert html =~ "Evidence unavailable"
        assert html =~ "Evidence is unavailable in this support lane"
        assert html =~ "This is not a permissions issue."
        assert html =~ "mix threadline.evidence.show"
        refute html =~ "What can Threadline prove right now?"
      end

      test "renders the overview-first landing page with shared verdict labels", %{conn: conn} do
        insert_evidence(
          subject: "retention_run",
          subject_ref: %{"run_id" => "ret-run-1"},
          recorded_at: ~U[2026-05-26 12:00:00.000000Z],
          summary_status: "completed",
          detail: %{"deleted_count" => 2, "sensitive_canary" => "private-detail-canary"},
          provenance: %{
            "writer" => "threadline",
            "sensitive_canary" => "private-provenance-canary"
          }
        )

        insert_evidence(
          subject: "redaction_policy",
          subject_ref: %{"policy" => "default"},
          recorded_at: ~U[2026-05-26 12:01:00.000000Z],
          summary_status: "configured",
          detail: %{"policy_status" => "configured"}
        )

        insert_evidence(
          subject: "support_scope_posture",
          subject_ref: %{"scope" => "support"},
          recorded_at: ~U[2026-05-26 12:02:00.000000Z],
          summary_status: "unsupported",
          detail: %{
            "claim_assessment" => %{
              "status" => "unsupported",
              "reason" => "host_owned_authorization"
            }
          }
        )

        {:ok, _view, html} = live(conn, "/audit/evidence")

        assert html =~ "Evidence"
        # Density (196-06): the latest-mode lede prose is gone — the "Latest projection"
        # Mode chip in the Evidence scope card carries the projection semantics instead.
        refute html =~ "Latest evidence is a projection over append-only evidence history"
        assert count_occurrences(html, ~s(aria-label="Evidence workflow summary")) == 1

        assert byte_index(html, ~s(class="tl-page__header")) <
                 byte_index(html, ~s(aria-label="Evidence workflow summary"))

        assert html =~ ~s|href="/audit/evidence"|
        assert html =~ "Evidence scope"
        assert html =~ "Latest projection"
        assert html =~ "All evidence subjects"
        refute html =~ ~s(class="tl-trust-rail")
        refute html =~ ~s(aria-label="Evidence navigation")
        refute html =~ "What can Threadline prove right now?"
        refute html =~ "Proof chain"
        refute html =~ "proof state"
        assert html =~ "View proof history"
        assert html =~ "Proven"
        assert html =~ "Inferred"
        assert html =~ "Unsupported"

        assert html =~
                 "Latest projection and append-only history describe recorded Threadline evidence"

        refute html =~ "private-detail-canary"
        refute html =~ "private-provenance-canary"

        assert html =~ "tl-secondary-ref"
        assert html =~ ~s(title="{&quot;run_id&quot;:&quot;ret-run-1&quot;}")
      end

      test "renders failed export evidence as presentation-only failure context", %{conn: conn} do
        insert_evidence(
          subject: "export_delivery",
          subject_ref: %{"export_id" => "export-123"},
          summary_status: "failed",
          detail: %{"error" => "runtime unavailable"}
        )

        {:ok, _view, html} = live(conn, "/audit/evidence")

        assert html =~ "Failed export evidence"
        assert html =~ "export_delivery"
        assert html =~ "View proof history"

        refute html =~
                 ">Unsupported</span>\n                          <span>Failed export evidence"
      end

      test "opens proof history before support navigation", %{conn: conn} do
        insert_evidence(
          subject: "export_delivery",
          subject_ref: %{"export_id" => "export-123"},
          summary_status: "completed",
          detail: %{"status" => "completed"}
        )

        {:ok, view, html} = live(conn, "/audit/evidence")

        assert html =~ "View proof history"
        assert html =~ "Open exports"
        assert has_element?(view, ".tl-evidence__group-footer a", "Filter to subject")
        assert has_element?(view, ".tl-evidence__group-footer a", "Open exports")

        [card_support_position | _] =
          html
          |> :binary.matches("Open exports")
          |> Enum.reverse()

        assert :binary.match(html, "View proof history") < card_support_position
      end

      test "renders carry-to-exports link for the current proof history context", %{conn: conn} do
        insert_evidence(
          subject: "export_delivery",
          subject_ref: %{"export_id" => "export-123"},
          summary_status: "completed",
          detail: %{"status" => "completed"}
        )

        subject_ref_json = URI.encode_www_form(~s({"export_id":"export-123"}))

        {:ok, view, html} =
          live(
            conn,
            "/audit/evidence?subject=export_delivery&subject_ref_json=#{subject_ref_json}&mode=history"
          )

        assert has_element?(
                 view,
                 ~s|a[href^="/audit/exports?"]|,
                 "Carry to Exports"
               )

        for planning_attribute <- ~w(data-earned-flow data-persona data-jtbd) do
          refute has_element?(
                   view,
                   ~s|a[#{planning_attribute}]|,
                   "Carry to Exports"
                 )
        end

        assert html =~ ~s|href="/audit/exports?|
        assert html =~ "source=evidence"
        assert html =~ "subject=export_delivery"
        assert html =~ "mode=history"
        assert html =~ "subject_ref_json="
        refute html =~ "unknown="
        refute html =~ "from="
        refute html =~ "to="
        refute html =~ "table="
        refute html =~ "correlation_id="
      end

      test "carries only available evidence-context keys from subject-only Evidence filters", %{
        conn: conn
      } do
        insert_evidence(
          subject: "retention_run",
          subject_ref: %{"run_id" => "ret-run-1"},
          detail: %{"deleted_count" => 2}
        )

        {:ok, _view, html} = live(conn, "/audit/evidence?subject=retention_run")

        assert html =~ "Carry to Exports"
        assert html =~ "source=evidence"
        assert html =~ "subject=retention_run"
        assert html =~ ~r|href="/audit/exports\?[^"]*source=evidence[^"]*subject=retention_run|
        refute html =~ ~r|href="/audit/exports\?[^"]*subject_ref_json=|
        refute html =~ ~r|href="/audit/exports\?[^"]*mode=|
      end

      test "hides carry-to-exports when export access is disabled", %{conn: conn} do
        Application.put_env(:threadline, :test_allow_exports, false)
        on_exit(fn -> Application.put_env(:threadline, :test_allow_exports, true) end)

        insert_evidence(
          subject: "export_delivery",
          subject_ref: %{"export_id" => "export-123"},
          summary_status: "completed",
          detail: %{"status" => "completed"}
        )

        {:ok, _view, html} = live(conn, "/audit/evidence?subject=export_delivery")

        refute html =~ "Carry to Exports"
        refute html =~ "source=evidence"
        refute html =~ ~s|href="/audit/exports?|
      end

      test "hides carry-to-exports for invalid evidence context", %{conn: conn} do
        insert_evidence(
          subject: "export_delivery",
          subject_ref: %{"export_id" => "export-123"},
          summary_status: "completed",
          detail: %{"status" => "completed"}
        )

        subject_ref_json = URI.encode_www_form(~s({"export_id":"export-123"}))

        {:ok, _view, html} = live(conn, "/audit/evidence?subject_ref_json=#{subject_ref_json}")

        assert html =~ "subject_ref_json requires a subject filter."
        refute html =~ "Carry to Exports"
        refute html =~ ~s|href="/audit/exports?|
      end

      test "subject query param narrows to one subject family", %{conn: conn} do
        insert_evidence(
          subject: "retention_run",
          subject_ref: %{"run_id" => "ret-run-1"},
          detail: %{"deleted_count" => 2}
        )

        insert_evidence(
          subject: "redaction_policy",
          subject_ref: %{"policy" => "default"},
          detail: %{"policy_status" => "configured"}
        )

        {:ok, _view, html} = live(conn, "/audit/evidence?subject=retention_run")

        assert html =~ "retention_run"
        refute html =~ "Back to latest for retention_run"
        refute html =~ "redaction_policy"
      end

      test "history drill-down stays on the mounted route and renders append-only history", %{
        conn: conn
      } do
        insert_evidence(
          subject: "retention_run",
          subject_ref: %{"run_id" => "ret-run-1"},
          recorded_at: ~U[2026-05-26 12:00:00.000000Z],
          summary_status: "completed",
          detail: %{"deleted_count" => 1}
        )

        insert_evidence(
          subject: "retention_run",
          subject_ref: %{"run_id" => "ret-run-1"},
          recorded_at: ~U[2026-05-26 12:05:00.000000Z],
          summary_status: "completed",
          detail: %{"deleted_count" => 2}
        )

        subject_ref_json = URI.encode_www_form(~s({"run_id":"ret-run-1"}))

        {:ok, _view, html} =
          live(
            conn,
            "/audit/evidence?subject=retention_run&subject_ref_json=#{subject_ref_json}&mode=history"
          )

        assert html =~ "Viewing append-only proof history for one evidence subject reference."
        assert html =~ "Back to latest for Retention run"
        assert html =~ "May 26, 12:05 PM UTC"
        assert html =~ "May 26, 12:00 PM UTC"
        assert html =~ "2026-05-26T12:05:00.000000Z"
      end

      test "history and return to latest preserve the exact selected subject reference", %{
        conn: conn
      } do
        reference = %{"run_id" => "walk-retention-offboarded-co"}

        insert_evidence(
          subject_ref: reference,
          recorded_at: ~U[2026-05-26 12:00:00.000000Z],
          summary_status: "completed"
        )

        insert_evidence(
          subject_ref: reference,
          recorded_at: ~U[2026-05-26 12:05:00.000000Z],
          summary_status: "completed"
        )

        query =
          URI.encode_query(%{
            "subject" => "retention_run",
            "subject_ref_json" => Jason.encode!(reference)
          })

        {:ok, view, latest_html} = live(conn, "/audit/evidence?#{query}")
        assert latest_html =~ "walk-retention-offboarded-co"
        assert latest_html =~ "purge completion, complete capture, or absence of other activity"

        view
        |> element("a", "View proof history")
        |> render_click()

        history_query =
          URI.encode_query(%{
            "subject" => "retention_run",
            "subject_ref_json" => Jason.encode!(reference),
            "mode" => "history"
          })

        assert_patch(view, "/audit/evidence?#{history_query}")
        assert render(view) =~ "Append-only history"
        assert render(view) =~ "walk-retention-offboarded-co"

        view
        |> element("a", "Back to latest for Retention run")
        |> render_click()

        latest_query =
          URI.encode_query(%{
            "subject" => "retention_run",
            "subject_ref_json" => Jason.encode!(reference),
            "mode" => "latest"
          })

        assert_patch(view, "/audit/evidence?#{latest_query}")
        assert render(view) =~ "Latest projection"
        assert render(view) =~ "walk-retention-offboarded-co"
      end

      test "scopes a successful no-match to the selected subject reference", %{conn: conn} do
        subject_ref_json = URI.encode_www_form(~s({"run_id":"missing-evidence-123"}))

        {:ok, _view, html} =
          live(
            conn,
            "/audit/evidence?subject=retention_run&subject_ref_json=#{subject_ref_json}"
          )

        assert html =~ "No Threadline evidence for this selection"

        assert html =~
                 "No evidence was recorded for this subject and reference. This does not establish whether other activity occurred."

        assert html =~ "retention_run"
        assert html =~ "missing-evidence-123"
        assert html =~ "evidence-claim-boundary"
        refute html =~ "Evidence is unavailable for this selection"
      end

      test "source contract: Evidence reads pass resolved storage schema opts" do
        source = File.read!("lib/threadline/operator_surface/live/evidence_live.ex")

        assert source =~ "@ui_form_policy :formless"

        assert source =~
                 "read_records(request, resolve_repo(socket), storage_schema_opts(socket))"

        assert source =~ "Evidence.list_overview([], evidence_opts(repo, storage_schema_opts))"

        assert source =~
                 "Evidence.list_latest_subject_refs(subject, evidence_opts(repo, storage_schema_opts))"

        assert source =~ "Evidence.get_latest_subject_ref("
        assert source =~ "Evidence.list_subject_ref_history("
        assert source =~ "evidence_opts(repo, storage_schema_opts)"
      end

      test "shows configured-storage evidence and ignores default-storage sentinels", %{
        conn: conn
      } do
        ensure_storage_schema!("audit")

        with_storage_schema("audit", fn ->
          insert_evidence(
            storage_schema: "audit",
            subject: "retention_run",
            subject_ref: %{"run_id" => "audit-evidence"},
            summary_status: "completed",
            detail: %{"deleted_count" => 2}
          )

          insert_evidence(
            storage_schema: "threadline",
            subject: "retention_run",
            subject_ref: %{"run_id" => "threadline-evidence"},
            summary_status: "failed",
            detail: %{"deleted_count" => 99}
          )

          {:ok, _view, html} = live(conn, "/audit/evidence")

          assert html =~ "audit-evidence"
          refute html =~ "threadline-evidence"
        end)
      end
    end

    defp count_occurrences(html, needle) do
      html
      |> :binary.matches(needle)
      |> length()
    end

    defp byte_index(html, needle) do
      case :binary.match(html, needle) do
        {index, _length} -> index
        :nomatch -> flunk("expected #{inspect(needle)} in rendered HTML")
      end
    end
  end

  defmodule Threadline.OperatorSurface.EvidenceUnavailableLiveTest do
    use Threadline.DataCase, async: false

    use Threadline.OperatorSurfaceCase,
      endpoint: Threadline.OperatorSurface.EvidenceLiveTest.UnavailableEndpoint

    setup_all do
      Application.put_env(:threadline, :test_allow_evidence, true)
      Application.put_env(:threadline, :test_allow_exports, true)
      start_endpoint!(@endpoint)
      :ok
    end

    setup do
      {:ok, conn: build_conn()}
    end

    test "keeps a selected reference visible and retries a failed read without implying no match",
         %{
           conn: conn
         } do
      subject_ref_json = URI.encode_www_form(~s({"run_id":"read-failure-123"}))

      {:ok, view, html} =
        live(
          conn,
          "/audit-unavailable/evidence?subject=retention_run&subject_ref_json=#{subject_ref_json}"
        )

      assert html =~
               "Evidence is unavailable for this selection. Retry the read; no empty result is implied."

      assert html =~ "Retry"
      assert html =~ "retention_run"
      assert html =~ "read-failure-123"
      refute html =~ "No Threadline evidence for this selection"
      refute html =~ "No evidence was recorded for this subject and reference."
      refute html =~ "synthetic evidence read outage"

      html = view |> element("button[phx-click=retry]") |> render_click()

      assert html =~
               "Evidence is unavailable for this selection. Retry the read; no empty result is implied."

      assert html =~ "read-failure-123"
      refute html =~ "synthetic evidence read outage"
    end
  end
end
