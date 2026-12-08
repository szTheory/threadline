---
phase: "270"
slug: "review-one-evidence-snapshot-and-its-proof-history"
status: validated
nyquist_compliant: true
wave_0_complete: true
created: "2026-12-07"
---

# Phase 270 — Validation Strategy

> Scoped validation contract for the Evidence review task. It preserves the approved single-browser-attempt limit and excludes broad suites.

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Frameworks** | ExUnit, Node `node:test` through `tsx`, Playwright |
| **Config files** | `config/test.exs`; `examples/threadline_phoenix/config/test.exs`; `examples/threadline_phoenix/e2e/playwright.config.ts` |
| **Quick run command** | `cd examples/threadline_phoenix/e2e && ./node_modules/.bin/tsx --test support/operator-route-evidence.test.ts` |
| **Full suite command** | Not authorized for this phase. Run only the selected owners below. |
| **Runtime** | Capture actual runtime and exit status for each managed invocation; no full-suite estimate is needed. |

## Sampling Rate

- **After each implementation task:** Run that task's selected owner(s) and inspect the exact staged path/hunk list.
- **After the plan wave:** Reuse passing targeted owners whose relevant source did not change; run the named format check.
- **Before phase verification:** All selected mounted, Storybook, source-contract, format, and one browser owner must pass.
- **Max feedback latency:** Keep feedback bounded to selected owner files; stop on setup failure or the single browser failure without expanding the run.

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Threat Ref | Secure Behavior | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|------------|-----------------|-----------|-------------------|-------------|--------|
| 270-01-01a | 01 | 1 | EVID-02, EVID-03, EVID-05 | T-270-01/02 | Claim limits stay explicit and mounted query/navigation behavior keeps exact reference | ExUnit | `DB_PORT=5433 MIX_TEST_PARTITION=operator_phase270_evidence mix test test/threadline/operator_surface/live/evidence_live_test.exs` | ✅ | PASS — 19 tests, 0 failures |
| 270-01-01b | 01 | 1 | EVID-01, EVID-03 | T-270-01 | Retention handoff scopes only `retention_run`; reviewer selects the exact seeded reference | ExUnit | `cd examples/threadline_phoenix && DB_PORT=5433 MIX_TEST_PARTITION=operator_phase270_walkthrough mix test test/threadline_phoenix_web/walkthrough_evidence_test.exs` | ✅ | PASS — focused WALK-04-01; 1 executed, 0 failures, 2 excluded |
| 270-01-02a | 01 | 1 | EVID-03, EVID-05 | T-270-01/02 | Mounted query/navigation and separate outcomes remain covered after shared presentation extraction | ExUnit | `DB_PORT=5433 MIX_TEST_PARTITION=operator_phase270_evidence mix test test/threadline/operator_surface/live/evidence_live_test.exs` | ✅ | PASS — 19 tests, 0 failures |
| 270-01-02b | 01 | 1 | EVID-04, EVID-05 | T-270-02/03 | Static screens reuse production projection and do not simulate authorization, reads, or Retry | ExUnit | `cd examples/threadline_phoenix && DB_PORT=5433 mix test test/threadline_phoenix_web/storybook_stories_test.exs:3637` | ✅ | REPORTED PASS — focused Evidence renderer; raw log not retained |
| 270-01-02f | 01 | 1 | EVID-01–05 | — | Owned Elixir formatting is valid; unrelated dirty files are not changed | Format | `mix verify.format` | ✅ | PASS — retained Plan 01/02 receipts and scoped review-fix report |
| 270-02-01a | 02 | 2 | EVID-04 | T-270-03 | Story/source links match the canonical inventory; static limits stay explicit | Node source contract | `cd examples/threadline_phoenix/e2e && ./node_modules/.bin/tsx --test support/operator-route-evidence.test.ts` | ✅ | PASS — named Evidence contract; 1/1 after exact proof-locator update |
| 270-02-01f | 02 | 2 | EVID-01, EVID-04 | — | Story and index Elixir formatting is valid | Format | `mix verify.format` | ✅ | PASS — retained Plan 02 receipt |
| 270-03-01 | 03 | 3 | EVID-03, EVID-06 | T-270-01/03 | Mounted keyboard navigation, visible focus, exact-reference return, both themes, and 320px reflow | Playwright, one bounded invocation | `cd examples/threadline_phoenix/e2e && THREADLINE_E2E_EVIDENCE=1 E2E_BASE_URL=http://127.0.0.1:4100 ./node_modules/.bin/playwright test tests/operator-route-states.spec.ts --grep "Evidence review stays keyboard-operable at 320 CSS pixels in both themes" --project=desktop-chromium --retries=0` | ✅ | PASS — 1 test, 0 failures, 0 retries; final authorized run |

## Wave 0 Requirements

- [x] Existing ExUnit, Storybook, Node, and Playwright infrastructure covers the phase owners.
- [x] Existing Evidence route, mounted tests, Storybook host, canonical inventory, and seeded preview database were inspected.
- [x] No dependency, framework, database reset, or new test runner is required.

## Manual-Only Verifications

None. EVID-06 is covered by the single automated browser owner; static stories establish presentation only.

## Validation Sign-Off

- [x] Every requirement maps to a planned automated owner.
- [x] No three consecutive implementation tasks lack automated verification.
- [x] Wave 0 contains no missing infrastructure or owner.
- [x] No watch-mode flags are used.
- [x] `nyquist_compliant: true` — every requirement maps to a requirement-specific automated owner with a recorded passing result. Broad owner failures and missing raw logs remain separately disclosed and do not establish a failure in the Evidence-owned cases.

**Automation scope:** No manual-only verification remains. This scoped coverage does not claim full owner/suite, hosted CI, production, or comprehensive accessibility results.

## Validation Audit 2026-12-08

| Metric | Count |
|---|---|
| Gaps found | 0 |
| Resolved | 0 |
| Escalated | 0 |
