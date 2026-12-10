---
phase: "268"
slug: "fail-closed-scoped-background-export-history-and-downloads"
status: validated
nyquist_compliant: true
wave_0_complete: true
created: "2026-11-26"
---

# Phase 268 — Validation Strategy

> Per-phase validation contract for feedback sampling during execution.

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | ExUnit / Mix |
| **Config file** | `test/test_helper.exs` |
| **Quick run command** | `MIX_ENV=test DB_HOST=127.0.0.1 DB_PORT=5433 MIX_TEST_PARTITION=26802 mix test test/threadline/operator_surface/live/export_status_live_test.exs --only phase268` |
| **Full suite** | Not selected or authorized by this validation contract; preserve existing full-suite stops. |
| **Owner receipts** | LiveView: 13 selected tests, 0 failures (35 discovered, 22 excluded; partition 26802); controller: 18 selected tests, 0 failures (32 discovered, 14 excluded; partition 26803); guide contract: 9 tests, 0 failures (partition 26804); `mix verify.format`: passed. |
| **Runtime note** | Exact durations were not captured in the execution summary; the full suite is intentionally not required for this bounded phase. |

## Sampling Rate

- **Before each task commit:** Each task ran its focused owner; the two mounted owners selected `:phase268`, while the documentation owner ran in full.
- **After the plan wave:** Reconciled both mounted owners, scoped synchronous regressions, the documentation owner, and canonical formatting against the final task source. The SUMMARY records the final counts and receipts.
- **Before phase verification:** Complete required bounded source/security review and reconcile named receipts; do not claim the full suite.
- **Max feedback latency:** Keep each focused owner below the normal local test feedback window; investigate setup failures before rerunning.

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Threat Ref | Secure Behavior | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|------------|-----------------|-----------|-------------------|-------------|--------|
| 268-01-01 | 01 | 1 | EXP-06 | T-268-01, T-268-03, T-268-04 | Either scope blocks history before repo resolution/query, including same-ActorRef jobs and refresh; malformed Evidence JSON query shapes render invalid context instead of raising; nil-scope, actorless and scoped-enqueue contracts remain | mounted + bounded source order | `MIX_ENV=test DB_HOST=127.0.0.1 DB_PORT=5433 MIX_TEST_PARTITION=26802 mix test test/threadline/operator_surface/live/export_status_live_test.exs --only phase268` | ✅ `test/threadline/operator_surface/live/export_status_live_test.exs` — 13 selected, 0 failures (35 discovered, 22 excluded) | green |
| 268-01-02 | 01 | 1 | EXP-06 | T-268-02, T-268-03 | Scoped same-ActorRef download returns 404 before lookup/delivery; nil-scope and unscoped protections plus scoped synchronous CSV/JSON/NDJSON remain | mounted + recording storage + bounded source order | `MIX_ENV=test DB_HOST=127.0.0.1 DB_PORT=5433 MIX_TEST_PARTITION=26803 mix test test/threadline/operator_surface/controllers/export_controller_test.exs --only phase268` | ✅ `test/threadline/operator_surface/controllers/export_controller_test.exs` — 18 selected, 0 failures (32 discovered, 14 excluded) | green |
| 268-01-03 | 01 | 1 | EXP-06 | T-268-03 | Guide explains absent job scope identity, scoped denial, nil-scope compatibility and synchronous alternative | docs contract + format | `MIX_ENV=test DB_HOST=127.0.0.1 DB_PORT=5433 MIX_TEST_PARTITION=26804 mix test test/threadline/integration_contracts_doc_contract_test.exs`; `mix verify.format` | ✅ `test/threadline/integration_contracts_doc_contract_test.exs` — 9 tests, 0 failures; `mix verify.format` passed | green |

The selected owners were nonempty. The LiveView selection covers same-ActorRef denial under general and Export-specific scope on mount/refresh, pre-repository denial, hidden job metadata, polling suppression, nested/list Evidence query rejection, actorless and empty-history behavior, unscoped actor-owned history, and scoped enqueue denial. The controller selection covers the same-job nil-scope positive control, scoped 404 before lookup/storage callbacks (including malformed IDs), retained ownership/readiness/expiry/storage protections, and scope-filtered CSV, JSON, and NDJSON. The full documentation owner covers persisted-scope limitations, nil-scope behavior, and synchronous alternatives. Exact commands, selected/excluded counts, and receipts are recorded in `268-01-SUMMARY.md`; no new test file or verification owner was needed. Existing selected runs used the task-owned `127.0.0.1:5433` partitions; this audit did not run tests or probe a database.

Each runnable PLAN verify command pairs `<automated>` with an immediately following `<fails_when>`. No new infrastructure was required. The final selected-owner and formatting receipts are recorded above and in `268-01-SUMMARY.md`.

## Wave 0 Requirements

Existing ExUnit, test router, storage adapter stubs, and task-owned database partition support cover the requirement. No new infrastructure is needed.

## Manual-Only Verifications

No behavior claim is manual-only. The visual preview and browser are outside this backend access-control phase and are not represented as completed verification.

## Validation Sign-Off

- [x] All tasks have `<automated>` verify or Wave 0 dependencies
- [x] Sampling continuity: no 3 consecutive tasks without automated verify
- [x] Wave 0 covers all MISSING references (existing infrastructure; same-task cases written first)
- [x] No watch-mode flags
- [ ] Feedback latency recorded — execution durations were not captured in the summary.
- [x] `nyquist_compliant: true` set in frontmatter

**Approval:** validation complete from the final task-owner receipts. Behavior coverage is green; execution latency remains unmeasured.

## Validation Audit 2026-11-26

| Metric | Count |
|---|---|
| Gaps found | 3 |
| Resolved | 3 |
| Escalated | 0 |
