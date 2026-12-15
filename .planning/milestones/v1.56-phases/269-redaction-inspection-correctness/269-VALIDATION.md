---
phase: "269"
slug: "redaction-inspection-correctness"
status: validated
nyquist_compliant: true
wave_0_complete: true
created: "2026-12-05"
---

# Phase 269 — Validation Strategy

> Per-phase validation contract and execution record. The scoped generated-body owner and named formatting gate passed.

## Test Infrastructure

| Property | Value |
| --- | --- |
| **Framework** | Existing ExUnit, bundled with the project's Elixir runtime; research observed Elixir/Mix 1.17.3 on OTP 27 |
| **Config file** | Existing presenter test module; start ExUnit directly. Do not load `test/test_helper.exs`, which opens and migrates PostgreSQL. |
| **Quick run command** | `MIX_ENV=test mix run --no-start -e 'ExUnit.start(); Code.require_file("test/threadline/policy/redaction_presenter_test.exs")'` |
| **Formatting command** | `mix verify.format` |
| **Full suite command** | Out of scope. The canonical `mix verify.test` loads database-dependent root setup and is not authorized for this phase. |
| **Observed runtime** | Focused command: about 0.5 seconds wall time (0.1 seconds reported by ExUnit); `mix verify.format`: about 0.46 seconds. These are local command timings, not a CI performance claim. |

The implementation owners are `lib/threadline/policy/redaction_presenter.ex` and `test/threadline/policy/redaction_presenter_test.exs`. The trigger generator is read-only fixture source. Use the pure `build_report/2` boundary with actual generated PL/pgSQL bodies shaped like production `pg_proc.prosrc`; do not query the catalog or execute triggers.

## Sampling Rate

- **Test-first tracer:** Add generated-body match and equal-count branch-disagreement assertions before production edits. Run the quick command, retain attributable RED output, then correct the presenter and retain GREEN output. Do not label setup or fixture failures as regression proof.
- **After each task's relevant source/test changes:** Run the quick command in a managed background session, retaining output and real exit status. Require a nonzero executed count and confirm the selected owner contains the new cases.
- **After every task commit:** Use the quick-command receipt from that unchanged source/test state; rerun after any relevant change. The deliberate RED test commit retains its failing receipt until the GREEN correction.
- **After the plan wave:** Require the focused owner and `mix verify.format` to pass on final relevant source. No full-suite invocation is authorized.
- **Before phase verification:** Review the generated matrix, real drift, unreadable controls, exact warning and non-disclosure assertions, final scoped receipts, and owned-file diff. Full-suite validation remains outside scope.
- **Feedback latency:** Unmeasured. Use the focused owner after each relevant change; a timeout is a failed or incomplete receipt to diagnose within existing limits, not authorization to widen verification.

Run from the repository root. Verify the owner path and setup before launch. Do not start the application, load the root test helper, access PostgreSQL or port 5432, launch browsers, run root tests or hosted CI, or install packages. Do not alter STATE/ROADMAP, generator code, unrelated edits, or `.playwright-mcp/`. Preserve necessary proof in a durable ignored project-local location, remove only owned disposable output, and confirm owned test processes have exited before handoff.

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Threat Ref | Secure Behavior | Test Type | Automated Command | File Exists | Status |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 269-01-01 | 01 | 1 | RED-INSPECT-01, RED-INSPECT-03 | T-269-01 | Real generated two-exclusion body matches configuration and returns the complete normalized deployed list | Unit through pure report boundary | `MIX_ENV=test mix run --no-start -e 'ExUnit.start(); Code.require_file("test/threadline/policy/redaction_presenter_test.exs")'` | Existing owner; generated-body helper and assertions complete | Pass |
| 269-01-01 | 01 | 1 | RED-INSPECT-02, RED-INSPECT-03 | T-269-01 | INSERT [A,A] versus UPDATE [B,B] is unreadable despite two statements per arm and two whole-body occurrences of each field; original generated seed proves a match | Unit, generated-body negative control | `MIX_ENV=test mix run --no-start -e 'ExUnit.start(); Code.require_file("test/threadline/policy/redaction_presenter_test.exs")'` | Existing owner; equal-count disagreement regression complete | Pass |
| 269-01-02 | 01 | 1 | RED-INSPECT-01, RED-INSPECT-03 | T-269-01 | Global and per-table zero/one/multiple exclusion bodies match, preserving full lists; supported per-table prior-value modes are covered | Unit matrix | `MIX_ENV=test mix run --no-start -e 'ExUnit.start(); Code.require_file("test/threadline/policy/redaction_presenter_test.exs")'` | Existing owner; supported generated-body matrix complete | Pass |
| 269-01-02 | 01 | 1 | RED-INSPECT-02, RED-INSPECT-03 | T-269-02 | True generated deployed/configured differences retain precise bidirectional drift; malformed, unsupported, and disagreeing definitions retain unreadable outcomes and exact warnings | Unit, drift and fail-closed controls | `MIX_ENV=test mix run --no-start -e 'ExUnit.start(); Code.require_file("test/threadline/policy/redaction_presenter_test.exs")'` | Existing drift and guard controls; generated-body extensions complete | Pass |
| 269-01-01, 269-01-02 | 01 | 1 | RED-INSPECT-02, RED-INSPECT-03 | T-269-03 | Reports retain safe normalized metadata without raw source or sample values; existing schema/order controls remain intact | Unit regression | `MIX_ENV=test mix run --no-start -e 'ExUnit.start(); Code.require_file("test/threadline/policy/redaction_presenter_test.exs")'` | Existing controls retained and executed in focused owner | Pass |
| 269-01-01, 269-01-02 | 01 | 1 | RED-INSPECT-01, RED-INSPECT-02, RED-INSPECT-03 | — | Source/test formatting meets the named project gate; unrelated formatting failures do not authorize edits outside ownership | Formatting | `mix verify.format` | Existing alias | Pass |

Planning-time `bash -n` established shell syntax only. Execution evidence is in the ignored [run index](../../../evidence/phase269-redaction-inspection-correctness/run-index.log) and its linked receipts. The original plan's raw receipts are absent from this checkout; the run index preserves that limit and records the current review-fix RED/GREEN and format outputs.

## Wave 0 Requirements

- [x] Add the private test-only generated-DDL body extractor in the existing presenter test owner; assert the dollar-delimiter extraction succeeds and the fixture has the production body shape.
- [x] Add Task 1's multi-exclusion match and equal-count branch-disagreement regressions before production edits, with independent mutation/count premises and an unmodified seed match.
- [x] Complete Task 2's supported generated-body matrix and genuine generated-policy drift case; preserve exact-warning parser guards and non-disclosure controls.
- [x] Retain current review-fix RED/GREEN and final focused-owner/formatting receipts and record command runtimes in the run index.

Existing ExUnit infrastructure and the existing owner file are sufficient. No new test framework, dependency, standalone fixture, database setup, or package install is required. These fixture/assertion gaps are delivered within the plan's two tasks; `wave_0_complete` stays false until implementation and evidence establish completion.

The supported matrix includes legacy empty global, masked zero-exclusion global, and one/multiple-exclusion global bodies. Per-table cases include zero/one/multiple exclusions with `store_changed_from: true`, one/multiple with false, zero with false and a nonempty mask, and masked multiple exclusions in both modes. Global generation has no supported prior-value mode to invent. Include unsorted multi-field input and assert the complete sorted deployed list and exact empty differences for matches.

## Manual-Only Verifications

None. All phase behaviors have automated verification through the focused ExUnit owner and the named formatting gate. Source review supplements these checks; no manual-only or maintainer UAT gate is added.

## Validation Sign-Off

- [x] Final scoped focused-owner and formatting receipts are available for the implemented source.
- [x] Every task's automated checks ran with attributable output and real exit status.
- [x] Test-first evidence distinguishes the outer-boundary assertion failure from setup or invalid-fixture failures.
- [x] Generated bodies, supported configurations, full exclusion lists, actual drift, and equal-count branch disagreement are covered.
- [x] All prior parser guards, warnings, schema/order behavior, and non-disclosure assertions retain their behavior.
- [x] Wave 0 fixture/assertion gaps are implemented; no framework or database setup was introduced.
- [x] No watch-mode flags, app startup, database/browser access, root/full-suite execution, or out-of-owner edits occurred.
- [x] Focused-run latency and task-owned process/output cleanup are recorded.
- [x] Independent code review confirms the corrected source; current evidence and review disposition are recorded.

**Validation:** Nyquist coverage is complete for the scoped generated-body requirements. The phase verifier passed all four must-haves. This does not claim a full-suite, PostgreSQL, browser, hosted-CI, or production result.

## Validation Audit 2026-12-06

| Metric | Count |
|---|---|
| Gaps found | 0 |
| Resolved | 0 |
| Escalated | 0 |
