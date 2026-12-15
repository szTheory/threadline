---
phase: 256-review-the-mounted-investigation-journey
plan: "01"
subsystem: browser-evidence
tags: [playwright, phoenix-liveview, screenshot-custody, browser-zoom, operator-ui]

requires:
  - phase: 255-storybook-the-core-investigation
    provides: Approved Acme #4521 Storybook content and existing operator journey owners
provides:
  - One ordinary seeded Home-to-row-history mounted journey with route, query, identity, focus and return assertions
  - Current mounted-256 immutable before-candidate contract with measured per-tab zoom, regions, source and database custody
affects: [256-02, mounted-investigation-evidence]

actuals:
  tokens: 31894
  tasks: 2
  commits: 3
  plan_head_before: 2fec482beb063aa054d2e7b9992846d892e0753a
  plan_head_after: 412f7fb5e62af040ab42284c71e3ee91a38d05a2

tech-stack:
  added: []
  patterns:
    - Mounted-256 evidence is an explicit current contract alongside retained historical receipts
    - Every current screenshot binds the actual isolated loopback-tab zoom readback and measured shell/content regions

key-files:
  created: []
  modified:
    - examples/threadline_phoenix/e2e/tests/operator-earned-flows.spec.ts
    - examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts
    - examples/threadline_phoenix/e2e/support/operator-investigation-pair.ts
    - examples/threadline_phoenix/e2e/support/operator-investigation-pair.test.ts
    - examples/threadline_phoenix/e2e/support/operator-route-evidence.test.ts
    - examples/threadline_phoenix/e2e/support/operator-tab-zoom.ts

key-decisions:
  - Preserve historical pair reading while requiring current mounted evidence to use strict UI-link navigation and actual 1.0 zoom readback.
  - Keep the selected Acme pair database separate and unchanged between setup and the direct browser capture.
  - Keep VERIFY-01 and EVIDENCE-01 pending until their remaining Phase 256 work and verification are complete.

requirements: [VERIFY-01, EVIDENCE-01]
requirements-completed: []

coverage:
  - id: D1
    description: Ordinary seeded Acme #4521 Home-to-row-history investigation with selected Storybook and mounted responsive measurements
    requirement: VERIFY-01
    verification:
      - kind: e2e
        ref: examples/threadline_phoenix/e2e/tests/operator-earned-flows.spec.ts#Acme 4521 whole investigation
        status: pass
      - kind: automated_ui
        ref: examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts#Acme #4521 transaction preview uses full Storybook content width at the shell breakpoint
        status: pass
    human_judgment: false
  - id: D2
    description: Immutable mounted-256 before candidate bound to actual 100% tab zoom, measured regions, current sources, ordinary materialization and complete history
    requirement: EVIDENCE-01
    verification:
      - kind: integration
        ref: operator-investigation-pair.ts check-before for candidate mounted-baseline-256
        status: pass
      - kind: integration
        ref: operator-investigation-pair.ts candidate-check mounted-baseline-256
        status: pass
      - kind: unit
        ref: examples/threadline_phoenix/e2e/support/operator-investigation-pair.test.ts#mounted-256 asset and system-condition contracts
        status: pass
    human_judgment: false

duration: "77min observed from first task commit"
completed: 2026-11-15
status: complete
---

# Phase 256 Plan 01: Mounted Investigation Journey Summary

**The ordinary Acme #4521 investigation now produces a checked, immutable 100% mounted baseline from Home through first-class Row history.**

## Performance

- **Duration:** 77 minutes observed from the first production task commit through summary preparation.
- **Started:** 2026-11-15T22:39:35Z (first task commit; the executor start timer was not retained across context continuation).
- **Completed:** 2026-11-15T23:56:53Z.
- **Tasks:** 2.
- **Files modified:** 6.

## Accomplishments

- Extended the existing ordinary seeded journey to follow Home, committed Timeline filters, Transaction, transaction-origin reply History, first-class Row history and supported return links. It retains the runtime-resolved IDs, selected two changes, redaction, event/action clocks, connected LiveView, keyboard copy, focus and filter assertions. It does not create synthetic posts.
- Expanded the existing Storybook width case to observe inner content at 320 and 767/768/769 CSS pixels, and added separate measurements for the mounted journey surfaces.
- Added the mounted-256 capture contract while preserving legacy receipt handling. Each of the 12 dark/light checkpoint captures binds the actual loopback tab's 1.0 zoom readback, source and fixture identities, asset hashes, shell/content bounds and screenshot bytes. Two additional observations bind actual dark and light system preference.
- Preserved a complete before candidate for Plan 02. No production UI source, route, API, dependency or CI job changed.

## Task Commits

1. **Task 1: Prove the ordinary mounted investigation journey** — cc48939685509d2ddb03a6890505605f73791e20 (test).
2. **Task 2 RED: Cover the mounted pair evidence contract** — baf84471f633577a05b32a17410503d83516d3f8 (test).
3. **Task 2 GREEN: Bind mounted baseline captures** — 412f7fb5e62af040ab42284c71e3ee91a38d05a2 (feat).

Plan metadata was committed separately after this summary write.

## Files Created/Modified

- examples/threadline_phoenix/e2e/tests/operator-earned-flows.spec.ts — ordinary whole-journey proof and capture checkpoints.
- examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts — selected inner-content width observations.
- examples/threadline_phoenix/e2e/support/operator-investigation-pair.ts — mounted receipt, capture, strict validation and candidate checks.
- examples/threadline_phoenix/e2e/support/operator-investigation-pair.test.ts — positive and independently mutated contract coverage.
- examples/threadline_phoenix/e2e/support/operator-route-evidence.test.ts — route evidence contract coverage.
- examples/threadline_phoenix/e2e/support/operator-tab-zoom.ts — isolated tab zoom setter and readback.

## Verification

- Task 1 focused format, Storybook contract, selected Storybook browser case and selected ordinary journey checks passed.
- MIX_TEST_PARTITION=256 mix verify.format — passed after the final source edits.
- Focused Node contracts for operator-investigation-pair, operator-ci-evidence and operator-route-evidence — 57 passed, 0 failed.
- Playwright list for Acme 4521 whole investigation — exactly one desktop-chromium case, retries 0, workers 1.
- Direct selected mounted baseline run — 1 passed in 13.8 seconds; retries 0, workers 1. Its logged exit status is 0.
- check-before — passed, 38 capture/evidence files validated against the retained app, selected rows and full history.
- candidate-check mounted-baseline-256 — passed.
- Plan evaluation scope resolved this branch's three task commits. All six modified files exist, all task commits are ancestors of HEAD, and git diff --check passed.
- The mounted journey produced no visual-soft-assertion failures. The selected evidence describes the baseline only; Plan 02 owns any correction and final acceptance.

### Baseline Identity and Measurements

The task-owned external pair root is /private/tmp/threadline-phase256-pair/baseline-256-r9, candidate mounted-baseline-256, pair ID b243f73a-e5ff-4efb-abc2-61fe1e788846. Its before-half SHA-256 is defcbf19ea18fd6d035955c15dff0133d0bc36de33cd5ac4a3077b3a0b01a976. The candidate receipt SHA-256 is f9fd2e442052706bebf62895da7e66d17ae9ced3781c9f110aa494481d2336ce.

- Browser: desktop Chromium 148.0.7778.96, Playwright 1.60.0; 1280 × 900 CSS px, DPR 1, reduced motion enabled, measured zoom 1.0.
- Ordinary pair DB: threadline_phoenix_testthreadline256pair, partition threadline256pair, PostgreSQL loopback port 60456, system ID 7708520804112449635. It contains one selected ordinary action, one transaction, two changes and three history changes.
- Retained app: PID 14047 at http://127.0.0.1:4012, connected to that DB. PostgreSQL PID 41143. App and database are task-owned and separate from the other example test databases.
- Materialization content hash: e3b12b410fc2173370029db27c2940f7bcacc9a270041f2488ab626bdb1be11c. History content hash: 6a0d77b56151331d6e7b4ef6d9f61627c907f420c183997a5a42e7420c773fdb.
- App receipt file hash: 0f6765c6f7f98cb888678d3a10334a992899fc4935e13a05fe72d929cac2b503. Materialization manifest file hash: babc28eaa111d9b960e214a1cc804cf9610f072b990b5a7a884b9c2fb33fe10b.
- The before half contains 12 screenshot groups (shell, content, observation) and 2 system observations. The half digest binds their individual byte hashes. Home shell/content measured 1280 × 1296.7 and 1000 × 1251.7 CSS px; Transaction, prior-ticket and reply-history measured 1280 × 1368.5 and 1000 × 1323.5; Row history and returned Timeline measured 1280 × 901 and 1032 × 856. Screenshot pixel dimensions match each measured region within the validator's one-pixel tolerance.
- Capture-source identity digests: instrumentation d04891dbe0e6042957d70312df7d81e061301a6449f12fa985ae26a7f39583d2; fixture deef9a9b209ae473fe7b5a3f481a713174052bb9a17442ba084fbd74c211ce1c.

## Decisions Made

- The current mounted journey is a separate explicit evidence contract; old historical receipts remain readable but cannot satisfy mounted-256 acceptance.
- An absent inline script is recorded as the SHA-256 of empty bytes for current capture asset identity, preserving a verifiable value without changing the historical reader.
- Actual system color scheme is recorded and matched instead of assuming the isolated capture context always starts dark.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] Aligned the mounted pair and row-history selectors with the current journey.**
- **Found during:** Task 2 browser execution.
- **Issue:** Mounted capture startup selected the legacy partition, and the Timeline link lookup used the wrong test ID.
- **Fix:** Select threadline256pair for mounted-256 and use the rendered Timeline row-history link. Keep activation on the actual link after the visible-focus check.
- **Files modified:** operator-investigation-pair.ts; operator-earned-flows.spec.ts.
- **Verification:** Focused pair contracts and final selected mounted journey passed.
- **Committed in:** 412f7fb5e62af040ab42284c71e3ee91a38d05a2.

**2. [Rule 1 - Bug] Capture theme states without interacting behind the History drawer.**
- **Found during:** Task 2 browser execution.
- **Issue:** The drawer covered the header's theme control, so changing theme on that route waited for an obscured button.
- **Fix:** Prepare the theme on the parent page, then follow the rendered History link and capture the resulting route.
- **Files modified:** operator-investigation-pair.ts.
- **Verification:** Final mounted run captured all six journey states in dark and light.
- **Committed in:** 412f7fb5e62af040ab42284c71e3ee91a38d05a2.

**3. [Rule 1 - Bug] Record actual browser identity and complete current asset metadata.**
- **Found during:** Task 2 capture finalization and check-before validation.
- **Issue:** The code queried version() on the Chromium launcher; current Home has no delegated copy script and produced no inline-script digest; the app port was missing from the app receipt object.
- **Fix:** Read the running browser fixture version, hash empty script bytes, and include the app port in the receipt.
- **Files modified:** operator-investigation-pair.ts; operator-investigation-pair.test.ts.
- **Verification:** Focused contracts passed; final selected run and check-before passed.
- **Committed in:** 412f7fb5e62af040ab42284c71e3ee91a38d05a2.

**4. [Rule 1 - Bug] Validate observed system-theme conditions and routes accurately.**
- **Found during:** Task 2 candidate validation.
- **Issue:** The validator assumed a dark system scheme for every screenshot and the system-observation summary omitted its route.
- **Fix:** Accept the observed dark or light scheme, preserve the system observation route, and match the resulting conditions across halves.
- **Files modified:** operator-investigation-pair.ts; operator-investigation-pair.test.ts.
- **Verification:** New positive and negative controls pass; final check-before and candidate-check pass.
- **Committed in:** 412f7fb5e62af040ab42284c71e3ee91a38d05a2.

**Total deviations:** 4 auto-fixed (Rule 1 bugs). **Impact:** Each correction was required to finish the planned journey or retain truthful capture identity; no product behavior or scope changed.

## Issues Encountered

- The first selected browser attempt was blocked before test execution by the sandbox's macOS Chromium bootstrap restriction. The same bounded selected test was run with the required elevated browser permission.
- Early candidates were retained as failed/partial evidence after diagnosed journey, capture and validation defects; none was reused. The final r9 candidate is complete and checked.
- An early check-before was called before a candidate existed, and one auxiliary candidate-check lacked the required app identity environment; both errors were diagnosed, the latter was rerun with complete identity, and no evidence was overwritten.
- No full suite, full Playwright run, CI, 200% zoom, or product-source correction was performed.

## User Setup Required

None.

## Next Phase Readiness

Plan 01 is complete. Plan 02 can consume mounted-baseline-256 from the task-owned external evidence root and perform the conditional matched comparison. VERIFY-01 and EVIDENCE-01 remain incomplete until the remaining Phase 256 plan and phase verification finish.

## Self-Check: PASSED

The six changed files exist, the three task commits are ancestors of the current plan HEAD, focused format and contract checks pass, the selected journey passes, and the fresh external candidate passes both check-before and candidate-check. STATE.md and ROADMAP.md were not modified.

---
*Phase: 256-review-the-mounted-investigation-journey*
*Completed: 2026-11-15*
