---
phase: 261-navigate-named-groups-screens-and-user-flows
plan: "09"
subsystem: ui
tags: [PhoenixStorybook, ExUnit, Playwright, catalog]
requires:
  - phase: 261-08
    provides: Coverage, Acme transaction excerpt and docs-only investigation flow
provides:
  - Exactly six native PhoenixStorybook root folders
  - A single current-source/inventory/browser contract for every authored story route
  - Independent screen-state routes and removed duplicate legacy galleries
  - Final responsive evidence and whole-phase verification
affects: [v1.51, Storybook catalog, operator-journey-inventory]
actuals:
  tasks: 3
  commits: 3
key-files:
  modified:
    - examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs
    - examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts
    - examples/threadline_phoenix/e2e/support/operator-journey-inventory.json
    - examples/threadline_phoenix/e2e/support/operator-route-evidence.test.ts
    - .planning/phases/261-navigate-named-groups-screens-and-user-flows/261-VALIDATION.md
key-decisions:
  - The existing operator journey inventory remains the only catalog relationship map.
  - Final acceptance used the complete browser run plus bounded reruns of its eight failures instead of repeating all 144 cases.
  - Story-level source digests were reconciled to the final commit before relying on the wider visual captures.
patterns-established:
  - Assert the real PhoenixStorybook runtime tree and exact source-to-route bijection.
  - Check a folder's actual LiveView open/closed state before toggling it in browser navigation.
  - Preserve open overlay state across viewport checks to avoid transition races.
requirements-completed: [CAT-01, CAT-03, TRACE-01, LIVE-01, VERIFY-01]
completed: 2026-11-19
status: complete
---

# Phase 261 Plan 09: Whole-Catalog Reconciliation

**PhoenixStorybook now exposes six native review levels, and its current authored routes reconcile exactly to the existing operator journey inventory.**

## Accomplishments

- Removed obsolete top-level component indexes and the broad Export/Retention galleries after their individual stories were established.
- Retained only Foundations, Components, States, Groups, Screens, and User Flows at the root.
- Added source contracts for the exact root order, PhoenixStorybook's pinned `_.index.exs` discovery rule, every authored story source/route, retired-gallery absence, and all nine Export and nine Retention scenes.
- Updated the existing browser owner to derive route/source expectations from the canonical inventory and navigate folders according to LiveView's actual open state.
- Kept story purpose, fixture provenance, and static/live caveats in PhoenixStorybook documentation, outside `.threadline-ui`.
- Preserved mounted behavior owners for authorization, data reads, refresh, downloads, focus and mutations.

## Task Commits

1. **261-09-01 — Retire empty legacy component roots:** `0c1afb8f`
2. **261-09-02 — Retire broad operation pages and old branches:** `bfd06ccd`
3. **261-09-03 — Reconcile catalog and current-source acceptance:** `ee70b1e7`

## Verification

- Example story/route owners passed 43/43 on isolated partition `261191665`; the first partition had one root-order assertion failure and was corrected.
- Root Storybook boundary owner passed 4/4 on isolated partition `261191666`.
- Coupled inventory Node owner passed 18/18; format, JSON parsing and the six-root/source-route contracts passed.
- Playwright confirmed 144 selected tests. The complete owner passed 136/144 in 23.9 minutes; all eight failures were diagnosed and passed in affected-case reruns. The final clean-source run `p261-09-03-20261119-r10` passed 5/5 selected browser cases in 26.7 seconds, with the runner's Node preflight at 41/41. No full 144-case rerun was made.
- The retained visual run's receipt lists dirty test/inventory paths, so it is not described as a clean-tree run. A cheap SHA-256 reconciliation matched all 86 current `.story.exs` sources to that run exactly; fresh clean-source receipts cover the guides and Dropdown. Responsive screenshots and receipts are retained under `artifacts/after/`.
- Visual inspection at 320/375 confirmed Coverage's native Storybook notes sit above a promptly visible verdict; the third count tile wraps below the first two at 320px without horizontal overflow. The verdict preview contains only the shared Threadline component.
- The complete attempt/retest record and known setup errors are in [261-VALIDATION.md](261-VALIDATION.md) and `artifacts/diagnostics/p261-09-execution/`.

## Efficiency Findings

The long initial browser run began before the clean source freeze and spent time on three two-minute navigation timeouts, a Dropdown transition race, and four clean-source receipt failures. The route helper now waits for LiveView connection and route changes with a 15-second bound, and the Dropdown check avoids closing an already-open menu. The final acceptance used targeted reruns after the full run identified the affected cases. The durable preflight rule is recorded in repository `AGENTS.md`.

## Limits

The historical root suite was not rerun. Browser captures prove static presentation and native navigation only. Existing mounted owners remain authoritative for live route behavior. No milestone closeout, push, or package release occurred.

---
*Phase: 261-navigate-named-groups-screens-and-user-flows*
*Completed: 2026-11-19*
