---
phase: "268"
slug: "fail-closed-scoped-background-export-history-and-downloads"
status: draft
nyquist_compliant: false
wave_0_complete: false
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
| **Full suite command** | `MIX_ENV=test DB_HOST=127.0.0.1 DB_PORT=5433 mix test` |
| **Estimated runtime** | Focused owners: seconds to low minutes; full suite is intentionally not required for this bounded phase. |

## Sampling Rate

- **After every task commit:** Run the task's focused `:phase268` test owner.
- **After every plan wave:** Run both mounted owners and the scoped synchronous-export regression.
- **Before phase verification:** Run affected named owners and formatting/source checks; do not claim the full suite.
- **Max feedback latency:** Keep each focused owner below the normal local test feedback window; investigate setup failures before rerunning.

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Threat Ref | Secure Behavior | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|------------|-----------------|-----------|-------------------|-------------|--------|
| 268-01-01 | 01 | 1 | EXP-06 | — | Scoped history does not reach the repo query and renders no job details | mounted | `MIX_ENV=test DB_HOST=127.0.0.1 DB_PORT=5433 MIX_TEST_PARTITION=26802 mix test test/threadline/operator_surface/live/export_status_live_test.exs --only phase268` | ✅ | ⬜ pending |
| 268-01-02 | 01 | 1 | EXP-06 | — | Scoped background download returns 404 before job lookup/storage delivery | mounted | `MIX_ENV=test DB_HOST=127.0.0.1 DB_PORT=5433 MIX_TEST_PARTITION=26803 mix test test/threadline/operator_surface/controllers/export_controller_test.exs --only phase268` | ✅ | ⬜ pending |

The final phase run also retains an unscoped completed-download case and the existing scoped synchronous-export owner (`test/threadline/operator_surface/controllers/export_controller_test.exs`, test beginning at the current line 874). Re-resolve exact selectors after edits. Run only against the task-owned 5433 database; never use a bare PostgreSQL readiness command or port 5432.

## Wave 0 Requirements

Existing ExUnit, test router, storage adapter stubs, and task-owned database partition support cover the requirement. No new infrastructure is needed.

## Manual-Only Verifications

All behavior claims have automated mounted coverage. The visual preview is not part of this backend access-control phase.

## Validation Sign-Off

- [ ] All tasks have `<automated>` verify or Wave 0 dependencies
- [ ] Sampling continuity: no 3 consecutive tasks without automated verify
- [ ] Wave 0 covers all MISSING references
- [ ] No watch-mode flags
- [ ] Feedback latency recorded from managed test receipts
- [ ] `nyquist_compliant: true` set in frontmatter

**Approval:** pending plan and execution
