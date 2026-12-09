defmodule ThreadlinePhoenixWeb.WalkthroughEvidenceTest do
  @moduledoc """
  ConnCase automation for maintainer WALKTHROUGH §5 evidence plane exercises.
  """
  use ThreadlinePhoenixWeb.ConnCase, async: false

  import Ecto.Query
  import ThreadlinePhoenixWeb.WalkthroughCase

  alias Threadline.Capture.{AuditChange, AuditTransaction}
  alias Threadline.StorageSchema
  alias ThreadlinePhoenix.Demo.Manifest
  alias ThreadlinePhoenix.HelpDesk.{Organization, Ticket}
  alias ThreadlinePhoenix.Repo

  setup_all do
    seed_demo_fiction!()
    :ok
  end

  describe "§5 evidence plane (WALK-04-01..03)" do
    test "WALK-04-01 retention_run evidence and empty offboarded-co timeline" do
      subject_ref = retention_run_subject_ref()
      run_id = subject_ref["run_id"]

      retention_conn = admin_conn() |> get(~p"/audit/policy/retention")
      retention_html = html_response(retention_conn, 200)
      assert retention_html =~ "Saved results"
      assert retention_html =~ "See all saved results"
      assert retention_html =~ ~s|href="/audit/evidence?subject=retention_run"|
      refute retention_html =~ "subject_ref_json="

      # Retention's handoff selects the subject family only. The admin chooses the
      # seeded Offboarded Co run from the Evidence subject view by its exact reference.
      subject_evidence_conn =
        retention_conn
        |> get(~p"/audit/evidence?#{%{subject: "retention_run"}}")

      subject_evidence_html = html_response(subject_evidence_conn, 200)
      assert subject_evidence_html =~ "Audit cleanup"
      assert subject_evidence_html =~ "retention_run"

      evidence_conn =
        subject_evidence_conn
        |> get(
          ~p"/audit/evidence?#{%{subject: "retention_run", subject_ref_json: Jason.encode!(subject_ref)}}"
        )

      html = html_response(evidence_conn, 200)
      assert html =~ "retention_run"
      assert html =~ run_id
      assert html =~ "Proven"

      offboarded_timeline_conn =
        build_conn()
        |> login_demo(:support_offboarded)
        |> get(~p"/audit/timeline")
        |> follow_audit_redirect()

      timeline_html = html_response(offboarded_timeline_conn, 200)
      refute timeline_html =~ "Forbidden"
      # Positive emptiness assertion (paired with the retention_run evidence
      # assertion above): the offboarded-co timeline must actually render its
      # "no captured changes" empty state, not merely fail to error. Routed to
      # /audit/timeline (not /audit, which redirects to the generic operator
      # Home page and carries no org-scoped emptiness signal at all).
      assert timeline_html =~ "No captured changes"
      # Negative assertion (WR-10, restored): the two guard different failure
      # modes. A page could render the empty-state banner alongside a stale
      # incident link left over from another render path — that would satisfy
      # the positive assertion above while still leaking a link into a
      # supposedly-empty org-scoped timeline. Keep both.
      refute timeline_html =~ "View Incident"
    end

    test "WALK-04-02 redaction_policy evidence and #4521 row history shows [REDACTED]" do
      policy_ref = Manifest.evidence_subject_ref(:redaction_policy)

      evidence_conn =
        admin_conn()
        |> get(
          ~p"/audit/evidence?#{%{subject: "redaction_policy", subject_ref_json: Jason.encode!(policy_ref)}}"
        )

      html = html_response(evidence_conn, 200)
      assert html =~ "redaction_policy"
      assert html =~ "walk-demo-redaction-policy"
      assert html =~ "Inferred"

      policy_conn = admin_conn() |> get(~p"/audit/policy/redaction")
      policy_html = html_response(policy_conn, 200)
      assert policy_html =~ "Redaction policy"
      assert policy_html =~ "Redaction drift detected"
      assert policy_html =~ "Drift detected"

      {tx_id, reply_pk} = hero_4521_close_reply_ids!()

      history_conn =
        admin_conn()
        |> get(~p"/audit/transactions/#{tx_id}/history/ticket_replies/#{reply_pk}")

      history_html = html_response(history_conn, 200)
      assert history_html =~ "[REDACTED]"
      refute history_html =~ "synthetic-secret-canary-239-6f71"
    end

    test "WALK-04-03 trigger coverage dashboard and evidence snapshot" do
      snapshot_ref = Manifest.evidence_subject_ref(:trigger_coverage)

      coverage_conn = admin_conn() |> get(~p"/audit/coverage")
      coverage_html = html_response(coverage_conn, 200)
      refute coverage_html =~ "Coverage view unavailable"
      assert coverage_html =~ "tickets" or coverage_html =~ "ticket_replies"
      # Non-vacuous coverage snapshot (CR-02, corrected). The verdict block's
      # <dt>Covered</dt> / <dt>Needs capture</dt> labels render unconditionally
      # regardless of counts (coverage_live.ex verdict-counts block), so a bare
      # substring match on either label passes even at covered_count == 0
      # and uncovered_count == 0 — it discriminates nothing. Instead, pair each
      # <dt> label with its adjacent <dd> count and require that count be
      # strictly positive (a leading "0" digit cannot match `[1-9]`), so an
      # empty snapshot fails this assertion.
      assert coverage_html =~ ~r/<dt>Covered<\/dt>\s*<dd>[1-9]\d*<\/dd>/
      assert coverage_html =~ ~r/<dt>Needs capture<\/dt>\s*<dd>[1-9]\d*<\/dd>/

      evidence_conn =
        admin_conn()
        |> get(
          ~p"/audit/evidence?#{%{subject: "trigger_coverage", subject_ref_json: Jason.encode!(snapshot_ref)}}"
        )

      evidence_html = html_response(evidence_conn, 200)
      assert evidence_html =~ "trigger_coverage"
      assert evidence_html =~ "walk-demo-trigger-coverage"
    end
  end

  defp hero_4521_close_reply_ids! do
    Ecto.Adapters.SQL.Sandbox.unboxed_run(Repo, fn ->
      acme = Repo.get_by!(Organization, slug: "acme")
      ticket = Repo.get_by!(Ticket, organization_id: acme.id, number: 4521)

      close_tx =
        Repo.one!(
          from(at in AuditTransaction,
            join: ac in assoc(at, :changes),
            where: ac.table_name == "tickets",
            where: ac.op == "update",
            where: fragment("?->>'id' = ?", ac.table_pk, ^to_string(ticket.id)),
            where: fragment("?->>'status' = ?", ac.data_after, "closed"),
            order_by: [desc: at.occurred_at],
            limit: 1
          ),
          StorageSchema.repo_opts()
        )

      reply_change =
        Repo.one!(
          from(ac in AuditChange,
            where: ac.transaction_id == ^close_tx.id,
            where: ac.table_name == "ticket_replies",
            where: ac.op == "insert"
          ),
          StorageSchema.repo_opts()
        )

      {close_tx.id, reply_change.table_pk["id"]}
    end)
  end
end
