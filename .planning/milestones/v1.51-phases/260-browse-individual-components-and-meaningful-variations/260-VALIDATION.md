---
phase: "260"
slug: "browse-individual-components-and-meaningful-variations"
status: validated
nyquist_compliant: true
wave_0_complete: true
created: "2026-11-18"
---

# Phase 260 — Validation Strategy

> Phase-specific automated checks for the catalog component and variation migration. This strategy uses existing ExUnit and Playwright owners; no new CI lane or dependency is planned.

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | ExUnit / Phoenix.LiveViewTest; Playwright 1.60.0 |
| **Config file** | `examples/threadline_phoenix/test/test_helper.exs`; `examples/threadline_phoenix/e2e/playwright.config.ts` |
| **Quick run command** | `cd examples/threadline_phoenix && DB_HOST=127.0.0.1 DB_PORT=5433 MIX_ENV=test mix test test/threadline_phoenix_web/storybook_stories_test.exs` |
| **Phase acceptance command** | Focused Storybook story + route contracts, E2E helper checks, and source-bound Playwright cases for every changed story family at 320px, 375px, and 1280px. The planner assigns exact per-task commands. |
| **Estimated runtime** | Not established; measure from managed focused runs rather than infer from the full suite. |

## Sampling Rate

- **After each task commit:** Run the smallest changed-story contract and formatting check.
- **After each plan wave:** Run the Storybook story and route contracts plus affected Playwright story routes.
- **Before phase acceptance:** Run the complete phase-focused contract, inventory, helper, and changed-story browser checks. Do not run the historical root suite as a substitute.
- **Max feedback latency:** Keep test and browser commands scoped to one story family or plan wave; record actual managed-run duration.

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Threat Ref | Secure Behavior | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|------------|-----------------|-----------|-------------------|-------------|--------|
| 260-01 through 260-09 source-owner tasks | 260-01..260-09 | Waves 1..9 | CAT-02 | T-260-SC | Static authored examples use known fixtures and existing production renderers; no host-controlled behavior is simulated. | ExUnit contract | `cd examples/threadline_phoenix && DB_HOST=127.0.0.1 DB_PORT=5433 MIX_ENV=test MIX_TEST_PARTITION="${THREADLINE_PHASE260_PARTITION:?set a fresh numeric test partition}" mix test test/threadline_phoenix_web/storybook_stories_test.exs test/threadline_phoenix_web/storybook_route_test.exs` | ✅ Existing; plans migrate assertions to actual focused owners | ✅ passed; 41 tests, 0 failures, partition 2026111914 |
| 260-01 through 260-09 browser tasks | 260-01..260-09 | Waves 1..9 | CAT-02 | T-260-SC | Variations are inert, faithful renderings with native IDs and anchors; no mounted behavior is simulated. | Playwright | `DB_HOST=127.0.0.1 DB_PORT=5433 MIX_ENV=test MIX_TEST_PARTITION="${THREADLINE_PHASE260_PARTITION:?set a fresh numeric test partition}" THREADLINE_E2E_PORT=4231 mix verify.example_browser --project=desktop-chromium operator-storybook.spec.ts --grep 'Phase260 focused component' --retries=0` | ✅ Existing; each plan names its exact story grep and source-bound viewport assertions | ✅ passed; 57/57, retries disabled, port 4231 |
| 260-09 whole-family source/inventory reconciliation | 260-09 | Wave 9 | CAT-02 | T-260-SC | No parallel component/job/state registry is introduced; each production component family has an owner or source-backed rationale. | ExUnit + E2E helper | `cd examples/threadline_phoenix/e2e && ./node_modules/.bin/tsx --test support/operator-route-evidence.test.ts` | ✅ Existing; current proof owners only | ✅ passed; 17 tests |

## Wave 0 Requirements

Existing story tests, route tests, journey inventory validation, E2E helpers, and Playwright infrastructure cover the phase. No framework or dependency installation is required. Verify PostgreSQL test database identity and capacity before each test run; only use `127.0.0.1:5433` with a fresh numeric partition. Never connect to `:5432` or the user's Storybook process on `:4100`; use a verified free app port such as `4231`.

## Manual-Only Verifications

All functional and layout claims have automated or independent-agent evidence. Browser zoom is not observable in the managed headless browser; record CSS viewport, device scale, theme, source revision, and the zoom limitation with captures. No user UAT is required.

## Validation Sign-Off

- [x] Every plan task has an automated verification or explicit Wave 0 dependency.
- [x] No three consecutive tasks lack an automated check.
- [x] Existing infrastructure covers all phase requirements.
- [x] No watch-mode flags are used.
- [x] Set `nyquist_compliant: true`; independent plan review confirmed every task has focused automated verification and the existing infrastructure covers the phase.

**Approval:** The executable map was approved before implementation; runtime acceptance and the final browser-owner follow-up are recorded above.

## Validation Audit 2026-11-19

| Metric | Count |
|---|---|
| Gaps found | 0 |
| Resolved | 0 |
| Escalated | 0 |

## Closeout Reliability Retest 2026-11-19

- `mix verify.format`, `git diff --check`, and Playwright collection passed; collection resolved the exact five selected desktop cases: the Phase 260 Foundation page and four Phase 260/261 guide owners.
- The first ordinary sandboxed invocation selected all five cases but Chromium failed before any test body ran because macOS denied its MachPort bootstrap. The invocation and output are retained at `artifacts/diagnostics/v151-closeout-guide-retest.log`; the wrapper also exposed zsh's read-only `status` variable while recording its exit.
- Re-running the same selection with the approved browser launch access passed all five cases in 17.6 seconds. The E2E helper unit suite passed 41/41. It used fresh partition `operator_v151_closeout_guides`, PostgreSQL `localhost:5433`, and app port `4231`; capture variables were unset, so guide artifacts used Playwright's local output directory. See `artifacts/diagnostics/v151-closeout/guide-retest-r2-escalated.log`.
- The explicit Phase 260 Foundation after-capture then passed on fresh partition `operator_v151_closeout_foundations`, using PostgreSQL `localhost:5433` and app port `4231`. Its serving identity records committed revision `1181e41f`, `dirtyPaths: []`, and the Phase 260 after-artifact destination; see `artifacts/diagnostics/v151-closeout/foundation-capture-r1.log` and `artifacts/after/p260-closeout-foundations-20261119-r1-foundation-page-serving-identity-json`.
- These runs confirm ordinary guide selection, the awaited Foundation documentation assertion, and explicit Phase 260 capture custody. The full browser matrix and historical full repository suite were not rerun.
