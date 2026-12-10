---
phase: 256-review-the-mounted-investigation-journey
plan: "02"
subsystem: ui
tags: [phoenix-liveview, mounted-evidence, visual-review, investigation]
requires:
  - phase: 256-review-the-mounted-investigation-journey
    provides: Immutable mounted baseline, selected Acme #4521 journey, capture contracts and scoped UI design contract
provides:
  - Correlation-first Transaction metadata hierarchy supported by mounted before/after evidence
  - Final-source matched capture pair with independent source/security and whole-task visual reviews
  - Deferred carry items with consequences and next owners
affects: [phase-256-verification, rolling-ui-program, persistence-connection-triage]
actuals:
  tokens: 20570
  tasks: 3
  commits: 5
  plan_head_before: 23426ded29b008406d2e7f2e541d3919ab046ace
  plan_head_after: 8e6f3a2c742d39ca8261050dd63ff1bda2826100
tech-stack:
  added: []
  patterns: [Source-bound matched mounted captures, immutable independent-review custody]
key-files:
  created:
    - .planning/phases/256-review-the-mounted-investigation-journey/256-EVIDENCE.md
    - .planning/phases/256-review-the-mounted-investigation-journey/256-REVIEW.md
    - .planning/phases/256-review-the-mounted-investigation-journey/256-UI-REVIEW.md
    - .planning/phases/256-review-the-mounted-investigation-journey/deferred-items.md
  modified:
    - lib/threadline/operator_surface/live/transaction_live.ex
    - lib/threadline/operator_surface/style/08_overlays_motion.css
    - examples/threadline_phoenix/e2e/support/operator-investigation-pair.ts
    - examples/threadline_phoenix/e2e/support/operator-investigation-pair-restart-compatibility.test.ts
    - .planning/phases/256-review-the-mounted-investigation-journey/256-02-PLAN.md
    - .planning/phases/256-review-the-mounted-investigation-journey/256-VALIDATION.md
key-decisions:
  - "Show the existing correlation immediately below the Transaction heading and keep the teal emphasis scoped to that value."
  - "Compare stable loopback app/DB identity across the required restart while keeping PID, listener, checkout and source validation per capture half."
  - "Accept the capture's lower-card visual limit explicitly and carry unrelated UI and shutdown observations to their named follow-up owners."
patterns-established:
  - "Bind mounted before/after screenshots, observations and review artifacts to exact half, source and artifact hashes."
requirements-completed: [VERIFY-01, EVIDENCE-01]
coverage:
  - id: D1
    description: "The ordinary Acme #4521 mounted investigation keeps its supported route/query/return and focused drawer behavior after the Transaction hierarchy correction."
    requirement: VERIFY-01
    verification:
      - kind: e2e
        ref: "examples/threadline_phoenix/e2e/tests/operator-earned-flows.spec.ts — Acme 4521 whole investigation"
        status: pass
      - kind: e2e
        ref: "examples/threadline_phoenix/e2e/tests/operator-accessibility.spec.ts — row-history drawer dialog and visible focus"
        status: pass
    human_judgment: false
  - id: D2
    description: "Matched desktop captures, independent reviews and review custody bind to the final source and preserve explicit visual proof limits."
    requirement: EVIDENCE-01
    verification:
      - kind: other
        ref: "256-VALIDATION.md — strict pair and review-custody checks"
        status: pass
      - kind: other
        ref: "256-REVIEW.md and 256-UI-REVIEW.md — independent source/security and matched-image reviews"
        status: pass
    human_judgment: false
duration: 83min
completed: 2026-11-15
status: complete
---

# Phase 256 Plan 02: Review the Mounted Investigation Journey Summary

**Matched mounted evidence confirms a clearer correlation-first Transaction view while preserving the ordinary Acme #4521 journey and its source-bound review record.**

## Performance

- **Duration:** 83 minutes
- **Started:** 2026-11-15T19:18:58-05:00
- **Completed:** 2026-11-15T20:42:09-05:00
- **Tasks:** 3
- **Files modified:** 14

## Accomplishments

- Moved the existing correlation to the first Transaction metadata row below the heading and scoped the approved signal accent to that value. The original Timeline link, exact copied value, field wording, actor link, row changes and route/query behavior remain intact.
- Captured a fresh final-source after half in `final-256-r2`, preserving the original before candidate and the first after attempt. Strict pair validation matched routes, selected seed/history, browser conditions and all unrelated instrumentation/fixture identities.
- Completed independent source/copy/security and matched-image whole-task reviews. The pair review-custody check bound both artifacts to the final source revision and before/after half hashes.
- Recorded the visual proof limit, Home health-count copy follow-up and non-blocking app-shutdown observation with explicit next owners. Stopped only the task-owned Phoenix app and isolated PostgreSQL service; preserved the database files and evidence captures.

## Task Commits

1. **Task 1: Correct only a mounted-confirmed hierarchy, exact-value or clipping mismatch** — `cd68c50e` (test/red) and `c8c90ba6` (fix).
2. **Task 2: Establish final-source mounted, accessibility, responsive and matched evidence** — `0e0a5ba7` (authorized pair-validator correction and compatibility controls).
3. **Task 3: Independently review the whole task and finalize evidence acceptance** — `01d3e52e` and `8e6f3a2c` (review/evidence records and deferred dispositions).

The five commits measured for this plan are the only commits in `23426ded..8e6f3a2c`; the per-task ledger is `.git/gsd-plan-head-before-256-02`.

## Verification

- `mix verify.format` passed after source changes.
- Root Transaction/style byte-lock tests passed (42); example Storybook fixture/inventory tests passed (14); pair/CI/route Node contracts, including the three restart-compatibility controls, passed (60); nested example precommit passed (152).
- The selected Storybook breakpoint check, ordinary full investigation browser journey, focused drawer dialog/focus browser check and final mounted capture each passed exactly once with retries 0 and workers 1.
- Final strict pair comparison and `pair --require-review` passed against the immutable before candidate and final-source after half. The pair-custody command verifies identity and finding dispositions, not review judgment quality.
- Goal-verification gaps were closed with selected C5 passes covering mounted 320px content and computed contrast across explicit dark/light plus system-dark/system-light states. An initial receipt-path error was corrected. Independent review then caught rounding before the threshold assertion; the probe now compares full precision, and its final raw ratios are 11.45241:1 and 4.88418:1 for the 13px correlation text. The final receipt binds the current CSS and test hashes, and the independent review confirmed the fix. Production CSS and immutable captures did not change.
- `git diff --check` and the plan-structure verifier passed. Exact invocations, setup failures, logs and results are in [256-VALIDATION.md](256-VALIDATION.md).

## Decisions Made

- Correlation is the most useful first scan value on the Transaction view, so it now sits directly under the title. Emphasis stays specific to the correlation rather than changing every reference value or link.
- A restarted final-source app is expected to have a new PID and checkout/cwd. The pair compares stable loopback URL/port and DB host/port/system identifier between halves; each half still proves its own actual PID/listener/source. Only the pinned pair-helper hash transition may differ in captured instrumentation.
- The visual reviewer accepted the viewport image ending partway through the second change card as an explicit evidence boundary. A future visual change involving those lower fields should add a matched scrolled capture.

## Deviations from Plan

### Authorized evidence-contract correction

The first C16 comparison rejected the required final-source app restart because the existing comparator required the complete app receipt, including PID and checkout/cwd, to match across halves. The parent authorized the narrow correction in the plan: compare stable loopback app/DB identity across halves, keep actual PID/listener/checkout/source checks per half, pin the immutable before helper to SHA-256 `b0ce55edc6e47cd0521b86d1734b55746269e39e356da4a29efe96aa5c590aa1` (142890 bytes), and accept only its exact helper path changing. The existing captured pair test and all other instrumentation/fixture hashes stayed byte-identical. A separate compatibility test proves both the allowed restart and negative controls. The original before and first after capture were not overwritten; the final capture used a new root.

### Bounded setup failures

The first C7 invocation used the example cwd where the root Mix alias is absent; the corrected root invocation then required elevated access to the already cached Chromium lock. C15's first Chromium launch failed before test body under sandbox Mach-port restrictions; one parent-authorized retest passed. Two C17 invocations also stopped during setup because the owned DB/app receipt environment was incomplete; the exact receipt values were supplied and C17 passed. Every failure and result is recorded, with no browser download or expanded retry/selector scope.

## Deferred Issues

- App shutdown logged `Threadline.Export.CleanupTask` holding a Postgrex connection beyond the 60-second ownership timeout. The app shut down, pair rows/history and evidence hashes remained unchanged, and no selected check failed. This observation does not prove a material connection-safety failure; reproduce it in a separately scoped persistence/connection check before reprioritizing work.
- The Home badge `public: 8 not audited` needs a count unit or nearby explanation when that health surface next enters UI scope.
- The selected desktop Transaction capture does not show the tail of its second change card. Do not claim those unseen fields were visually reviewed; add a matched scrolled image if a later change makes them relevant.

## Auth Gates

None. The one read-only PostgreSQL preflight authentication failure was resolved by using the configured test role and did not block an approved check.

## Threat Surface Scan

No new endpoint, authorization path, file-access pattern or schema boundary was introduced. The pair-validator correction narrows and tests an existing evidence-custody boundary.

## Handoff

Phase 256 passed bounded goal verification at 13/13 truths and all v1.49 phases and requirements are complete. The next actor is the maintainer for review and feedback on this UI slice. Keep v1.49 active at that review boundary: do not archive it or select a successor before feedback. After feedback, complete bounded `$gsd-quick` cleanup tasks where appropriate, then scope the next UI milestone. v1.48 remains closed and the multi-milestone UI program continues.

## Self-Check: PASSED

The summary, evidence index, both independent review records, validation map and deferred-items ledger exist. All five task commits are ancestors of the measured plan head `8e6f3a2c742d39ca8261050dd63ff1bda2826100`.
