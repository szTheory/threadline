---
phase: "268"
slug: "fail-closed-scoped-background-export-history-and-downloads"
status: ready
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
| **Estimated runtime** | Focused owners: seconds to low minutes; full suite is intentionally not required for this bounded phase. |

## Sampling Rate

- **Before each task commit:** Run its focused owner; the two mounted owners select `:phase268`, while the documentation owner runs in full.
- **After the plan wave:** Reconcile both mounted owners, selected synchronous regressions and the docs/format receipts. Reuse passing unchanged-source proof; rerun affected owners after changes or failures.
- **Before phase verification:** Complete required bounded source/security review and reconcile named receipts; do not claim the full suite.
- **Max feedback latency:** Keep each focused owner below the normal local test feedback window; investigate setup failures before rerunning.

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Threat Ref | Secure Behavior | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|------------|-----------------|-----------|-------------------|-------------|--------|
| 268-01-01 | 01 | 1 | EXP-06 | T-268-01, T-268-03 | Either scope blocks history before repo resolution/query, including same-ActorRef jobs and refresh; nil-scope, actorless and scoped-enqueue contracts remain | mounted + bounded source order | `MIX_ENV=test DB_HOST=127.0.0.1 DB_PORT=5433 MIX_TEST_PARTITION=26802 mix test test/threadline/operator_surface/live/export_status_live_test.exs --only phase268` | ✅ owner; new cases pending | ⬜ pending |
| 268-01-02 | 01 | 1 | EXP-06 | T-268-02, T-268-03 | Scoped same-ActorRef download returns 404 before lookup/delivery; nil-scope and unscoped protections plus scoped synchronous CSV/JSON/NDJSON remain | mounted + recording storage + bounded source order | `MIX_ENV=test DB_HOST=127.0.0.1 DB_PORT=5433 MIX_TEST_PARTITION=26803 mix test test/threadline/operator_surface/controllers/export_controller_test.exs --only phase268` | ✅ owner; new cases pending | ⬜ pending |
| 268-01-03 | 01 | 1 | EXP-06 | T-268-03 | Guide explains absent job scope identity, scoped denial, nil-scope compatibility and synchronous alternative | docs contract + format | `MIX_ENV=test DB_HOST=127.0.0.1 DB_PORT=5433 MIX_TEST_PARTITION=26804 mix test test/threadline/integration_contracts_doc_contract_test.exs`; `mix verify.format` | ✅ | ⬜ pending |

The tagged selection must explicitly include unscoped same-ActorRef history/download success, other/missing/non-identifiable actor denial, nil scope with a configured uncalled callback, scoped enqueue denial, retained readiness/expiry/storage protections, and the synchronous scope-filtering cases for all three formats. Add the tags to the relevant existing cases and new cases; record exact executed names and nonzero selection. The prior Phase 267 mounted command supplies the established owner/env; partition 26802 and `--only phase268` separate current evidence from the older receipt. Run only against the task-owned 5433 database; never use a bare PostgreSQL readiness command or port 5432. No test/app/browser/preview or DB probe ran during planning.

Each runnable PLAN verify command pairs `<automated>` with an immediately following `<fails_when>`. No new infrastructure is required. Existing source owners will receive the missing behavior tests in the same task before implementation. The flags above describe plan coverage, not a passing execution result.

## Wave 0 Requirements

Existing ExUnit, test router, storage adapter stubs, and task-owned database partition support cover the requirement. No new infrastructure is needed.

## Manual-Only Verifications

All behavior claims have automated mounted coverage. The visual preview is not part of this backend access-control phase.

## Validation Sign-Off

- [x] All tasks have `<automated>` verify or Wave 0 dependencies
- [x] Sampling continuity: no 3 consecutive tasks without automated verify
- [x] Wave 0 covers all MISSING references (existing infrastructure; same-task cases written first)
- [x] No watch-mode flags
- [ ] Feedback latency recorded from managed test receipts
- [x] `nyquist_compliant: true` set in frontmatter

**Approval:** plan contract ready; all execution receipts and latency evidence pending
