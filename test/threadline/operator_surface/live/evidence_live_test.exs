if Code.ensure_loaded?(Phoenix.LiveView) do
  defmodule Threadline.OperatorSurface.EvidenceLiveTest.Auth do
    def authorize(_mirror), do: Application.get_env(:threadline, :test_allow_evidence, true)

    def authorize_exports(_mirror),
      do: Application.get_env(:threadline, :test_allow_exports, true)

    # Deny by default, as a mount with no `coverage_authorize_fn` does.
    def authorize_coverage(_mirror),
      do: Application.get_env(:threadline, :test_allow_evidence_coverage, false)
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
        coverage_authorize_fn: &Auth.authorize_coverage/1,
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
        assert html =~ "Copy reference"
        assert html =~ "window.__tlCopyBound = true"
        original = Application.get_env(:threadline, :operator_surface_embed_scripts)

        on_exit(fn ->
          if is_nil(original),
            do: Application.delete_env(:threadline, :operator_surface_embed_scripts),
            else: Application.put_env(:threadline, :operator_surface_embed_scripts, original)
        end)

        Application.put_env(:threadline, :operator_surface_embed_scripts, false)
        {:ok, _view, disabled} = live(conn, "/audit/evidence")
        refute disabled =~ "Copy reference"
        refute disabled =~ "window.__tlCopyBound = true"
        assert disabled =~ "direct-copy-ref"
      end

      test "cleanup evidence sits under Audit cleanup, other evidence keeps its own place", %{
        conn: conn
      } do
        cleanup =
          URI.encode_query(%{
            "subject" => "retention_run",
            "subject_ref_json" => Jason.encode!(%{"org_slug" => "acme"})
          })

        {:ok, _view, html} = live(conn, "/audit/evidence?#{cleanup}")
        assert html =~ ~s(aria-label="Breadcrumb")
        assert html =~ ~s(href="/audit/policy/retention")
        refute html =~ "Show full reference"
        refute html =~ "Recording details"

        {:ok, _view, plain} = live(conn, "/audit/evidence")
        refute plain =~ ~s(aria-label="Breadcrumb")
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
          assert html =~ ~s(<dt>Recorded by</dt>)
          assert html =~ ~s(<dd>Threadline</dd>)
          assert html =~ "Recorded"

          refute html =~ "The caller supplies these details."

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
          refute html =~ ~s(<dd>Threadline</dd>)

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

        assert count_occurrences(
                 render(latest),
                 ~s(<article class="tl-record-card tl-evidence__record)
               ) == 1

        {:ok, history, html} = live(conn, "/audit/evidence?#{query}&mode=history")

        assert count_occurrences(
                 render(history),
                 ~s(<article class="tl-record-card tl-evidence__record)
               ) == 3

        assert html =~ "All cleanup results"
        assert html =~ "Recorded"
        refute html =~ "same-time-private-canary-251"
      end

      test "renders unsupported state when evidence access is disabled", %{conn: conn} do
        Application.put_env(:threadline, :test_allow_evidence, false)
        on_exit(fn -> Application.put_env(:threadline, :test_allow_evidence, true) end)

        {:ok, _view, html} = live(conn, "/audit/evidence")

        assert html =~ "Results aren’t turned on"
        assert html =~ "Your app hasn’t enabled Results."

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

        {:ok, view, html} = live(conn, "/audit/evidence")

        assert has_element?(view, ".tl-page__header h1", "Results")
        refute html =~ "Evidence scope"
        assert html =~ "Audit cleanup"
        refute html =~ ~s(class="tl-trust-rail")
        refute html =~ ~s(aria-label="Evidence navigation")
        refute html =~ "What can Threadline prove right now?"
        refute html =~ "Proof chain"
        refute html =~ "proof state"
        refute html =~ "Proven"
        assert html =~ "Inferred"
        assert html =~ "Unsupported"

        refute html =~ "A verdict applies to the saved snapshot."

        refute html =~ "private-detail-canary"
        refute html =~ "private-provenance-canary"

        assert html =~ "tl-secondary-ref"
        assert html =~ ~s(title="{&quot;run_id&quot;:&quot;ret-run-1&quot;}")
      end

      test "renders a failed export result as presentation-only failure context", %{conn: conn} do
        insert_evidence(
          subject: "export_delivery",
          subject_ref: %{"export_id" => "export-123"},
          summary_status: "failed",
          detail: %{"error" => "runtime unavailable"}
        )

        {:ok, view, html} = live(conn, "/audit/evidence")

        assert has_element?(view, ".tl-evidence__record-status .tl-chip", "Failed export")
        refute html =~ "Failed export evidence"
        assert html =~ "export_delivery"
        assert has_element?(view, ".tl-evidence__group-footer a", "Open exports")

        refute html =~
                 ">Unsupported</span>\n                          <span>Failed export"
      end

      test "the overview lists every kind of saved result with its next step", %{conn: conn} do
        Application.put_env(:threadline, :test_allow_evidence_coverage, true)
        on_exit(fn -> Application.delete_env(:threadline, :test_allow_evidence_coverage) end)

        records = [
          {"export_delivery", %{"export_id" => "export-123"}, "completed"},
          {"redaction_policy", %{"policy" => "default"}, "drift_detected"},
          {"retention_policy", %{"policy" => "default"}, "completed"},
          {"retention_run", %{"run_id" => "walk-retention-finished"}, "completed"},
          {"support_scope_posture", %{"scope" => "support"}, "completed"},
          {"trigger_coverage", %{"snapshot" => "public"}, "covered"}
        ]

        assert Enum.map(records, &elem(&1, 0)) |> Enum.sort() ==
                 Enum.sort(Subject.supported_subjects())

        for {subject, reference, status} <- records do
          insert_evidence(subject: subject, subject_ref: reference, summary_status: status)
        end

        {:ok, view, _html} = live(conn, "/audit/evidence")

        title = ".tl-evidence__group-title"
        assert has_element?(view, title, "Export delivery")
        assert has_element?(view, title, "Redaction rules")
        assert has_element?(view, title, "Retention policy")
        assert has_element?(view, title, "Audit cleanup")
        assert has_element?(view, title, "Support access")
        assert has_element?(view, title, "Audit coverage")

        next_step = ".tl-evidence__group-footer a"
        assert has_element?(view, next_step, "Open exports")
        assert has_element?(view, next_step, "Check redaction")
        assert has_element?(view, next_step, "Open Audit cleanup")
        assert has_element?(view, next_step, "Check coverage")

        chip = ".tl-evidence__record-status .tl-chip"
        assert has_element?(view, chip, "Inferred")
        assert has_element?(view, chip, "Drift detected")
        assert has_element?(view, chip, "Covered")

        # Six "See only" links, and a next step for four of the six kinds.
        links = render(view) |> then(&Regex.scan(~r/<footer\b.*?<\/footer>/s, &1)) |> Enum.join()
        assert length(Regex.scan(~r/<a\b/, links)) == 10
      end

      test "an unsupported result says so and hides custom recorded details", %{conn: conn} do
        insert_evidence(
          subject: "support_scope_posture",
          subject_ref: %{"scope" => "support"},
          provenance: %{
            "writer" => "private-writer-canary",
            "entrypoint" => "record_support_scope_posture"
          },
          detail: %{
            "claim_assessment" => %{
              "status" => "unsupported",
              "reason" => "host_owned_authorization"
            }
          }
        )

        {:ok, view, html} = live(conn, "/audit/evidence?subject=support_scope_posture")

        assert has_element?(view, ".tl-evidence__group-title", "Support access")
        assert has_element?(view, ".tl-evidence__record-status .tl-chip", "Unsupported")

        assert has_element?(
                 view,
                 ".tl-evidence__record dd",
                 "Custom or unrecognized recorded metadata (values hidden)."
               )

        refute html =~ "private-writer-canary"
        refute has_element?(view, ".tl-evidence__group-footer a")
      end

      test "opens support navigation from the result group footer", %{conn: conn} do
        insert_evidence(
          subject: "export_delivery",
          subject_ref: %{"export_id" => "export-123"},
          summary_status: "completed",
          detail: %{"status" => "completed"}
        )

        {:ok, view, html} = live(conn, "/audit/evidence")

        assert html =~ "Open exports"
        assert has_element?(view, ".tl-evidence__group-footer a", "See only Export delivery")
        assert has_element?(view, ".tl-evidence__group-footer a", "Open exports")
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

      test "a finished cleanup run shows its status and who recorded it", %{conn: conn} do
        insert_evidence(
          subject_ref: %{"run_id" => "walk-retention-finished"},
          summary_status: "completed",
          provenance: %{"writer" => "threadline", "entrypoint" => "record_retention_run"}
        )

        {:ok, view, _html} = live(conn, cleanup_result("walk-retention-finished"))

        assert has_element?(view, ".tl-page__header h1", "Cleanup results")
        assert has_element?(view, ".tl-evidence__record-status .tl-chip", "Completed")
        assert has_element?(view, ".tl-evidence__record dt", "Recorded by")
        assert has_element?(view, ".tl-evidence__record dd", "Threadline")
      end

      test "a cleanup run still going reads Running", %{conn: conn} do
        insert_evidence(
          subject_ref: %{"run_id" => "walk-retention-going"},
          summary_status: "running",
          detail: %{}
        )

        {:ok, view, _html} = live(conn, cleanup_result("walk-retention-going"))

        assert has_element?(view, ".tl-page__header h1", "Cleanup results")
        assert has_element?(view, ".tl-evidence__record-status .tl-chip", "Running")
      end

      test "a failed cleanup run keeps its saved result", %{conn: conn} do
        insert_evidence(
          subject_ref: %{"run_id" => "walk-retention-globex-monthly"},
          summary_status: "failed",
          detail: %{"deleted_changes" => 0}
        )

        {:ok, view, _html} = live(conn, cleanup_result("walk-retention-globex-monthly"))

        assert has_element?(view, ".tl-evidence__record-status .tl-chip", "Failed")

        assert has_element?(
                 view,
                 ".tl-evidence__record-title code",
                 "walk-retention-globex-monthly"
               )
      end

      test "a long cleanup job reference is shown whole", %{conn: conn} do
        reference = "walk-retention-" <> String.duplicate("north-america-warehouse-", 7)
        insert_evidence(subject_ref: %{"run_id" => reference})

        {:ok, view, _html} = live(conn, cleanup_result(reference))

        assert has_element?(
                 view,
                 ".tl-evidence__record-title code",
                 "walk-retention-north-america-warehouse-north-america-warehouse-"
               )

        assert has_element?(view, ".tl-evidence__record-title code", reference)
      end

      test "saved cleanup results link to the cleanups that made them", %{conn: conn} do
        insert_evidence(subject_ref: %{"run_id" => "walk-retention-weekly"})
        insert_evidence(subject_ref: %{"run_id" => "walk-retention-monthly"})

        {:ok, view, _html} = live(conn, "/audit/evidence")
        footer = ".tl-evidence__group-footer a"

        assert has_element?(view, footer, "See only Audit cleanup")
        assert has_element?(view, footer, "Open Audit cleanup")
      end

      test "an app with no saved result says where they will appear", %{conn: conn} do
        {:ok, view, _html} = live(conn, "/audit/evidence")

        assert has_element?(view, ".tl-evidence .tl-empty--flush", "No results yet")

        assert has_element?(
                 view,
                 ".tl-evidence .tl-empty--flush",
                 "Saved results will appear here when your app records them."
               )
      end

      test "an invalid link says the link is not recognized", %{conn: conn} do
        invalid = [
          "subject=retention_run&mode=history",
          "subject=nonsense",
          "subject=retention_run&subject_ref_json=not-json"
        ]

        for query <- invalid do
          {:ok, view, html} = live(conn, "/audit/evidence?#{query}")

          assert has_element?(view, ".tl-page-state h1", "Link not recognized")

          if query =~ "mode=history" do
            assert has_element?(
                     view,
                     ".tl-page-state p",
                     "This link doesn’t point to a saved result."
                   )
          end

          assert Regex.scan(~r/<h1\b/, html) |> length() == 1
          refute html =~ "No results yet"
        end
      end

      test "a result with no run, policy or organization is titled with its reference", %{
        conn: conn
      } do
        insert_evidence(
          subject: "export_delivery",
          subject_ref: %{"export_id" => "export-123"},
          summary_status: "completed",
          detail: %{"status" => "completed"}
        )

        {:ok, view, _html} = live(conn, "/audit/evidence?subject=export_delivery")

        title = ".tl-evidence__record-title code"

        assert has_element?(view, title, ~s({"export_id":"export-123"}))
        refute has_element?(view, title, "Completed")
        assert has_element?(view, ".tl-evidence__record-status .tl-chip", "Completed")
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

        assert html =~ "All cleanup results"
        assert html =~ "Back to latest results"
        # A time outside the current UTC year shows its year.
        year = if Date.utc_today().year == 2026, do: "", else: ", 2026"
        assert html =~ "May 26#{year}, 12:05 PM UTC"
        assert html =~ "May 26#{year}, 12:00 PM UTC"
        assert html =~ "2026-05-26T12:05:00.000000Z"
      end

      test "history and return to latest preserve the exact selected subject reference", %{
        conn: conn
      } do
        reference = %{"run_id" => "7d3f9c2a-1b4e-4c8d-9f2a-6e5b8d1c3a70"}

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

        {:ok, _view, latest_html} = live(conn, "/audit/evidence?#{query}")
        assert latest_html =~ "7d3f9c2a-1b4e-4c8d-9f2a-6e5b8d1c3a70"
        refute latest_html =~ "whether capture was complete, or whether other activity occurred"

        history_query =
          URI.encode_query(%{
            "subject" => "retention_run",
            "subject_ref_json" => Jason.encode!(reference),
            "mode" => "history"
          })

        {:ok, view, _history_html} = live(conn, "/audit/evidence?#{history_query}")
        assert render(view) =~ "All cleanup results"
        assert render(view) =~ "7d3f9c2a-1b4e-4c8d-9f2a-6e5b8d1c3a70"

        view
        |> element("a", "Back to latest results")
        |> render_click()

        latest_query =
          URI.encode_query(%{
            "subject" => "retention_run",
            "subject_ref_json" => Jason.encode!(reference),
            "mode" => "latest"
          })

        assert_patch(view, "/audit/evidence?#{latest_query}")
        assert render(view) =~ "7d3f9c2a-1b4e-4c8d-9f2a-6e5b8d1c3a70"
      end

      test "renders a not-found state for a selected subject reference", %{conn: conn} do
        subject_ref_json = URI.encode_www_form(~s({"run_id":"missing-evidence-123"}))

        {:ok, _view, html} =
          live(
            conn,
            "/audit/evidence?subject=retention_run&subject_ref_json=#{subject_ref_json}"
          )

        assert html =~ "Cleanup result not found"

        assert html =~ "This result doesn’t exist or may have been removed."

        refute html =~ "missing-evidence-123"
        refute html =~ "evidence-claim-boundary"
        refute html =~ "Threadline couldn’t load the saved results"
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

    describe "the Check coverage link on a saved Audit coverage result" do
      setup do
        insert_evidence(
          subject: "trigger_coverage",
          subject_ref: %{"snapshot" => "coverage-link"}
        )

        on_exit(fn -> Application.delete_env(:threadline, :test_allow_evidence_coverage) end)
        :ok
      end

      test "is hidden without coverage permission", %{conn: conn} do
        for path <- ["/audit/evidence", "/audit/evidence?subject=trigger_coverage"] do
          {:ok, view, html} = live(conn, path)

          assert html =~ "coverage-link", path
          refute html =~ "Check coverage", path
          refute has_element?(view, ~s(a[href="/audit/coverage"])), path
        end
      end

      test "is shown with coverage permission", %{conn: conn} do
        Application.put_env(:threadline, :test_allow_evidence_coverage, true)

        {:ok, view, _html} = live(conn, "/audit/evidence?subject=trigger_coverage")

        assert has_element?(view, ~s(a[href="/audit/coverage"]), "Check coverage")
      end
    end

    defp cleanup_result(run_id) do
      "/audit/evidence?" <>
        URI.encode_query(%{
          "subject" => "retention_run",
          "subject_ref_json" => Jason.encode!(%{"run_id" => run_id})
        })
    end

    defp count_occurrences(html, needle) do
      html
      |> :binary.matches(needle)
      |> length()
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

    test "retries a failed read without implying no match", %{conn: conn} do
      subject_ref_json = URI.encode_www_form(~s({"run_id":"read-failure-123"}))

      {:ok, view, html} =
        live(
          conn,
          "/audit-unavailable/evidence?subject=retention_run&subject_ref_json=#{subject_ref_json}"
        )

      assert html =~ "Results unavailable"
      assert html =~ "Threadline couldn’t load the saved results. Try again."

      assert html =~ "Retry"
      refute html =~ "Cleanup result not found"
      refute html =~ "This result doesn’t exist or may have been removed."
      refute html =~ "synthetic evidence read outage"

      html = view |> element("button[phx-click=retry]") |> render_click()

      assert html =~ "Results unavailable"
      assert html =~ "Threadline couldn’t load the saved results. Try again."
      refute html =~ "synthetic evidence read outage"
    end
  end
end
