---
phase: 259-separate-storybook-notes-from-product-previews
plan: "01"
subsystem: ui
tags: [phoenixstorybook, coverage, css, exunit, playwright]
requires: []
provides:
  - Coverage story documentation outside its themed product preview.
  - Approved Coverage heading metrics with current narrow and wide browser evidence.
affects: [259-02, 259-03, 259-04, META-01, COVERAGE-01]
actuals:
  tokens: 30950 # 123801 changed text characters divided by four; binary screenshots excluded.
  tasks: 2
  commits: 4
commits: 4
plan_head_before: d9233e6b61133b215a16d41464b992eb0d4b72ba
plan_head_after: 56cf8fe0d4758d14f73b74469d6edd4aafbaab3e
tech-stack:
  added: []
  patterns:
    - Native PhoenixStorybook documentation owns fixture annotations; themed previews contain production renderers only.
    - Current-phase browser receipts bind observed shell, source, assets, fonts, viewport and computed type.
key-files:
  created:
    - .planning/phases/259-separate-storybook-notes-from-product-previews/artifacts/before/p01-coverage-before-coverage-story-observation-json
    - .planning/phases/259-separate-storybook-notes-from-product-previews/artifacts/after/p01-coverage-tracer-coverage-story-observation-json
    - .planning/phases/259-separate-storybook-notes-from-product-previews/artifacts/after/p01-coverage-type-coverage-story-observation-json
  modified:
    - examples/threadline_phoenix/storybook/operations/coverage_readiness.story.exs
    - examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs
    - examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts
    - examples/threadline_phoenix/e2e/support/operator-route-evidence.test.ts
    - lib/threadline/operator_surface/style/08_overlays_motion.css
    - lib/threadline/operator_surface/style/09_responsive.css
    - test/threadline/operator_surface/style_contract_test.exs
key-decisions:
  - Keep fixture identity, provenance and static/live limitations in native Storybook docs outside the Threadline theme wrapper.
  - Apply the approved -0.01em tracking only to the shared Coverage heading; retain the global token and existing narrow clamp.
patterns-established:
  - Static stories show shared production renderers and never claim mounted database or authorization behavior.
  - Capture target identity and source receipts stay within the active phase artifact directory.
requirements-completed: [META-01, COVERAGE-01]
coverage:
  - id: D1
    description: Coverage fixture context is presented in native Storybook documentation while the product preview contains the shared verdict only.
    requirement: META-01
    verification:
      - kind: unit
        ref: examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs#Coverage documentation and preview contract
        status: pass
      - kind: automated_ui
        ref: .planning/phases/259-separate-storybook-notes-from-product-previews/artifacts/after/p01-coverage-tracer-coverage-story-observation-json
        status: pass
    human_judgment: false
  - id: D2
    description: The Coverage status and complete heading fit at 320px and 375px in both shell modes, and the shared heading uses the approved type metrics.
    requirement: COVERAGE-01
    verification:
      - kind: unit
        ref: test/threadline/operator_surface/style_contract_test.exs#Coverage verdict and responsive type contract
        status: pass
      - kind: automated_ui
        ref: .planning/phases/259-separate-storybook-notes-from-product-previews/artifacts/after/p01-coverage-type-coverage-story-observation-json
        status: pass
      - kind: e2e
        ref: examples/threadline_phoenix/e2e/tests/operator-coverage-readiness.spec.ts#selected-schema verdict and controls at five viewport contexts
        status: pass
    human_judgment: false
duration: 65m
completed: 2026-11-17
status: complete
---

# Phase 259 Plan 01: Coverage Story Boundary and Typography Summary

**Coverage now keeps fixture notes in native Storybook documentation and presents the shared verdict with the approved responsive heading metrics.**

## Performance

- **Duration:** 65 minutes from the earliest retained runtime preflight (2026-11-17 11:43:10 -05:00).
- **Started:** 2026-11-17T11:43:10-05:00 (earliest preserved setup record; plan reading may have begun earlier).
- **Completed:** 2026-11-17, after the Task 2 commit at 12:44:15 -05:00.
- **Tasks:** 2.
- **Files modified:** 7 planned implementation and contract files, plus phase-local proof artifacts.

## Accomplishments

- Moved Coverage route, job, fixture, tracked-ready meaning, migration-history gap and static/live ownership notes into native Storybook documentation. The dark product preview now begins with one shared `Components.coverage_verdict` renderer; the fixture, renderer, counts, inventory IDs and mounted owners remain unchanged.
- Added the approved explicit heading family, size, weight, line height and local `-0.01em` tracking. Removed only the dead story-authored heading selector and retained the existing 480px clamp, wrapping and count reflow.
- Added source mutation controls for removal and substitution of all five heading metrics, and browser measurements of settled computed values at 320, 375, 768 and 1280 pixels.
- Preserved the before observation and current-source after evidence. Static proof remains separate from mounted authorization, selected-schema reads, refresh and remediation proof.

## Task Commits

1. **Task 1: Show the Coverage verdict through the native documentation boundary**
   - `ac264401` — failing boundary assertions (TDD RED).
   - `79a141a0` — story migration, assertions and before/after capture (GREEN).
   - `63e19297` — post-commit tracer capture and verification.
2. **Task 2: Enforce approved Coverage heading metrics and preserve mounted ownership**
   - `56cf8fe0` — scoped heading CSS, metric contracts and current-source typography capture.

The separate plan metadata commit records this summary and planning state; its hash is returned by the executor.

## Files Created/Modified

- `examples/threadline_phoenix/storybook/operations/coverage_readiness.story.exs` — native documentation boundary and single shared verdict preview.
- `examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs` — documentation, markup, fixture count and inert-preview contracts.
- `examples/threadline_phoenix/e2e/support/operator-route-evidence.test.ts` — static/live ownership and five-metric mutation controls.
- `examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts` — phase-owned captures, initial scrollport checks and computed typography evidence.
- `lib/threadline/operator_surface/style/08_overlays_motion.css` — approved local Coverage heading tracking.
- `lib/threadline/operator_surface/style/09_responsive.css` — removal of the obsolete story-only heading rule; scoped narrow rule retained.
- `test/threadline/operator_surface/style_contract_test.exs` — explicit shared and responsive heading style contract.
- `artifacts/before/p01-coverage-before-coverage-story-observation-json` — current pre-migration baseline with existing first-view displacement recorded.
- `artifacts/after/p01-coverage-tracer-coverage-story-observation-json` — post-commit Task 1 boundary and first-view proof.
- `artifacts/after/p01-coverage-type-coverage-story-observation-json` — final current-source computed typography and viewport proof.

## Verification

All commands used the isolated PostgreSQL service at `127.0.0.1:5433`; no Threadline check used shared port 5432. Mix used the existing offline Hex cache. Browser checks used the existing Chromium cache through a local symlink and ran headlessly through the canonical alias.

- `mix verify.format` — exit 0.
- `(cd examples/threadline_phoenix && MIX_ENV=test mix test test/threadline_phoenix_web/storybook_stories_test.exs test/threadline_phoenix_web/storybook_route_test.exs)` — 19 tests, 0 failures.
- `(cd examples/threadline_phoenix/e2e && ./node_modules/.bin/tsx --test support/operator-route-evidence.test.ts)` — 17 tests, 0 failures.
- `mix verify.test test/threadline/brandbook_token_parity_test.exs test/threadline/operator_surface/fonts_test.exs test/threadline/operator_surface/style_contract_test.exs test/threadline/operator_surface/live/coverage_live_test.exs` — 98 tests, 0 failures.
- `THREADLINE_PHASE259_CAPTURE_STATE=after THREADLINE_PHASE259_CAPTURE_ID=p01-coverage-type mix verify.example_browser --project=desktop-chromium operator-storybook.spec.ts --grep "renders the representative operations coverage readiness story" --retries=0` — helper tests 41/41, one selected Storybook case passed, exit 0. Computed heading values were 20px at 320px, 21.75px at 375px, and 28px at 768px/1280px; all were weight 600, 1.2 line height and `-0.01em` tracking. Both shell modes showed the full heading and status within the initial scrollport.
- `mix verify.example_browser --project=desktop-chromium operator-coverage-readiness.spec.ts --grep "keeps the selected-schema verdict, picker, row actions, and table readable" --retries=0` — helper tests 41/41 and five selected viewport cases passed, exit 0.
- The Task 1 post-commit tracer gate repeated its selected owners and browser case successfully: route support 17/17, example ExUnit 19/19, browser helpers 41/41, and one selected Storybook case passed.

The focused coverage checks all selected cases; no check reported zero executed cases or skips. The full root suite was not run.

## Evidence

- [Before observation](artifacts/before/p01-coverage-before-coverage-story-observation-json) records status and heading displacement at 320px and 375px rather than treating the old layout as an acceptance condition.
- [Task 1 after observation](artifacts/after/p01-coverage-tracer-coverage-story-observation-json) and [final typography observation](artifacts/after/p01-coverage-type-coverage-story-observation-json) record the served checkout, shell mode, theme, source/assets/fonts, reset window and Storybook scroll, content bounds, overflow and computed style.
- The type observation links four current-source screenshots: 320px and 375px in native shell light and dark modes. Those screenshots were reviewed independently; at 320px the lower next-step copy continues below the viewport as ordinary scroll content while status and the complete heading remain visible.
- The current-source receipt reports the expected loopback example app process on port 4002. Its listener was gone after the run; the user’s Storybook PID 62438 on port 4100 remained untouched.

## Decisions Made

- Keep approved tracking local to `.tl-coverage-verdict__title`; do not alter global brand tokens or native Storybook shell styles.
- Keep the existing mounted Coverage route as the authority for host data and operational behavior; static fixture evidence proves presentation and explanatory documentation only.

## Deviations from Plan

None in product scope. Runtime setup failures were diagnosed and corrected within the plan’s bounded retry rules; no dependencies or manifests were changed.

## Issues Encountered

- Initial browser setup could not write the global Playwright cache. A follow-up exposed a TSX pipe path problem; a short repository-local TMPDIR then invalidated the runner’s containment test. The path was moved to a unique `/private/tmp` directory.
- Mix initially attempted to write the global Hex cache. The runner was switched to the already-populated local `HEX_HOME` with `HEX_OFFLINE=true`; locked dependencies were present and no auth/config files were read.
- Chromium’s default-sandbox launch was denied by the macOS Mach bootstrap boundary even with Playwright’s headless/no-sandbox flags. The parent ran the bounded headless check through the previously authorized host-permission route; the selected check then passed.
- The canonical browser runner performs `npm ci` and `npx playwright install chromium`. It restored the existing lockfile’s 10 packages (zero reported vulnerabilities) and reused installed browser assets. No package manifest or lockfile changed, and no browser assets were downloaded or copied.
- The GSD `requirements.ready-ids` guard returned no safe IDs because sibling plans 259-02 through 259-04 still carry META-01/COVERAGE-01. Requirements remain pending at phase level; no premature checkbox update was made. META-01 remains catalog-wide pending as specified by the plan.

## Known Limitations

- Browser chrome zoom is not observable in the managed headless browser; CSS zoom and visual viewport scale were recorded.
- The full root test suite is not claimed green. Phase 258’s archived `human_needed` status and existing annotations were not changed.
- Phase 259 Plan 01 completes the Coverage tracer only. Catalog-wide META-01 still depends on Plans 02–04.

## Threat Flags

None. This plan changes only presentation and test/evidence contracts; it adds no route, authorization path, database schema or new file-access boundary.

## Self-Check: PASSED

The summary, all listed implementation/evidence files, and all four measured task commits exist in the plan history.

---
*Phase: 259-separate-storybook-notes-from-product-previews*
*Plan: 01*
*Completed: 2026-11-17*
