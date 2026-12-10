---
phase: 270-review-one-evidence-snapshot-and-its-proof-history
plan: "02"
subsystem: ui
tags: [evidence, phoenix-storybook, operator-journey-inventory, source-contract]
requires:
  - phase: 270-01
    provides: Shared Evidence presentation, deterministic fixture, and four screen states.
provides:
  - Separate first-time and repeat Evidence review flow stories.
  - Canonical route, scenario, fixture, story, and proof ownership for the Evidence walkthroughs.
  - Truthful not-applicable loading coverage for the synchronous Evidence route.
affects: [270-03, evidence, storybook-catalog, operator-journey-inventory]
actuals:
  tokens: 6083
  tasks: 1
  commits: 2
commits: 2
plan_head_before: 631059711d3015db7a2e26b7d16d20ab5dea0d6b
plan_head_after: 8994387aa8847f81f76eee920d00a06702dde27f
tech-stack:
  added: []
  patterns:
    - Native PhoenixStorybook flows compose shared production screens with deterministic fixtures.
    - The canonical journey inventory links source stories and proof limits without a parallel registry.
key-files:
  created:
    - examples/threadline_phoenix/storybook/user_flows/evidence_first_review.story.exs
    - examples/threadline_phoenix/storybook/user_flows/evidence_repeat_review.story.exs
  modified:
    - examples/threadline_phoenix/storybook/user_flows/_.index.exs
    - examples/threadline_phoenix/e2e/support/operator-journey-inventory.json
    - examples/threadline_phoenix/e2e/support/operator-route-evidence.test.ts
key-decisions:
  - "Keep Retention's handoff subject-scoped; the first-time review selects the exact Offboarded Co reference in Evidence, while repeat review starts with that pair selected."
  - "Keep the query value `retention_run` while using Retention run in human-facing copy."
  - "Mark Evidence loading not applicable because the route reads synchronously in handle_params/3."
  - "Document static story limits in PhoenixStorybook and keep mounted route proof linked to its existing owners."
patterns-established:
  - "Evidence flow stories use the shared production Retention and Evidence screen renderers with static fixture data."
  - "Source-only inventory contracts assert story paths, route/job/scenario/fixture links, state disposition, and proof ownership."
requirements-completed: [EVID-01, EVID-03, EVID-04, EVID-05]
coverage:
  - id: D1
    description: "Both Evidence walkthrough source files are distinct, indexed, and identify the generic subject handoff, selected reference, and static presentation limits."
    requirement: EVID-01
    verification:
      - kind: unit
        ref: "examples/threadline_phoenix/e2e/support/operator-route-evidence.test.ts#Evidence flows and screens have canonical source ownership"
        status: pass
    human_judgment: false
  - id: D2
    description: "The canonical Evidence route and Storybook resource link the four screen stories, two flows, fixture, mounted proof owner, source contract, and truthful loading disposition."
    requirement: EVID-05
    verification:
      - kind: unit
        ref: "examples/threadline_phoenix/e2e/support/operator-route-evidence.test.ts#Evidence flows and screens have canonical source ownership"
        status: pass
    human_judgment: false
duration: 35min
completed: 2026-12-07
status: complete
---

# Phase 270 Plan 02: Evidence Review Walkthroughs Summary

**Two indexed Evidence review flows now connect the generic Retention handoff, exact Offboarded Co reference, four production-backed screen stories, and honest proof ownership.**

## Performance

- **Duration:** 35 min
- **Started:** 2026-12-07T21:47:59-05:00
- **Completed:** 2026-12-07T22:22:54-05:00
- **Tasks:** 1
- **Implementation/test files modified:** 5

## Accomplishments

- Added a first-time flow that starts with Retention's generic **Review evidence** handoff, explains that it selects the Retention run subject only, then presents the exact Offboarded Co reference in latest Evidence and its proof history.
- Added a distinct repeat flow that starts with the selected subject and exact reference already present, opens proof history, and returns to latest for the same pair.
- Linked the two flows, four Evidence screen stories, their indexes, deterministic fixture, mounted route owner, and source-contract proof through the existing route and Storybook inventory entries.
- Marked loading not applicable with the actual synchronous `handle_params/3` source owner. No loading story or retry claim was introduced.

## Task Commits

1. **Task 1 RED:** `ecbef56a` — `test(270-02): add failing Evidence catalog contract`
2. **Task 1 GREEN:** `8994387a` — `feat(270-02): add canonical Evidence review walkthroughs`

The plan ledger records two task commits from `631059711d3015db7a2e26b7d16d20ab5dea0d6b` through `8994387aa8847f81f76eee920d00a06702dde27f`. Summary and deferred-item metadata are committed separately by the orchestrator.

## TDD Gate Compliance

- **RED:** `.gsd/tdd-evidence/270-02/storybook-red.json` was classified `RED_EVIDENCE_OK`. The named assertion failed because the Evidence screens and flows lacked canonical route/resource links, the scenario and fixture were not connected, loading was incorrectly mapped, and the source-contract owner was missing. The complete TAP report is `.gsd/tdd-evidence/270-02/storybook-red.tap`; the target executed without setup or import errors.
- **GREEN:** The focused source-only contract passed 1/1 after the stories and inventory links were added. It checks all six authored Evidence screen/flow paths, route and Storybook references, the existing scenario/fixture association, loading disposition, mounted proof owner, source-contract proof, and static story limits.
- **Final full source owner:** `./node_modules/.bin/tsx --test support/operator-route-evidence.test.ts` completed with 21 tests, 14 passing and 7 failing. The Evidence contract passed. The seven failures are outside this plan and are itemized in `deferred-items.md`.

## Verification

- **Passed:** Focused Evidence source contract — 1 test, 0 failures.
- **Passed:** `mix verify.format` after correcting one formatting issue in the first flow story.
- **Passed:** Inventory JSON parse and `git diff --check` for the Evidence changes and deferred record.
- **Ran with unrelated failures:** Full source-contract owner — 21 tests, 14 passed, 7 failed. Failing assertions concern the native catalog, Acme investigation, Coverage links, brand/carry mappings, semantic source ownership, and a Retention source anchor in the existing shared-worktree baseline. The Evidence contract itself is green.
- **Not rerun in this source-only plan:** The Storybook ExUnit renderer owner. Plan 01's retained result was 52 tests with 4 failures before the Evidence catalog reconciliation. This plan adds the six Evidence story paths; the remaining four missing authored-story references belong to already-dirty user stories, and the other three assertions remain with their existing dirty owners.

The static source contract verifies authored paths and literal inventory relationships. It does not establish Storybook runtime loading, mounted navigation, authorization, repository reads, or focus behavior.

## Issues Encountered

- `tsx` was already declared by the E2E package but absent from `node_modules`. An install using the shared npm cache failed with a permissions error; the same declared dependencies installed successfully with a task-local cache. No package manifest or lockfile changed. The created `node_modules` directory is retained for Plan 270-03 and must be removed after that plan.
- The first formatter check identified a long alias and pipeline line in the new first-time story. Those lines were formatted and the named formatter passed.
- The full source owner exposes existing unrelated inventory and source-locator mismatches. Those findings were preserved without changing their owners; details and prior Storybook owner failures are recorded in `deferred-items.md`.

## Files Created/Modified

- `examples/threadline_phoenix/storybook/user_flows/evidence_first_review.story.exs` — first-time Retention-to-Evidence review.
- `examples/threadline_phoenix/storybook/user_flows/evidence_repeat_review.story.exs` — selected-reference repeat review.
- `examples/threadline_phoenix/storybook/user_flows/_.index.exs` — adds only the two Evidence flow entries; existing dirty labels remain untouched.
- `examples/threadline_phoenix/e2e/support/operator-journey-inventory.json` — adds only Evidence-specific route, state, scenario, fixture, Storybook, and proof references.
- `examples/threadline_phoenix/e2e/support/operator-route-evidence.test.ts` — adds the source/inventory contract and checks its static-limit copy across line wrapping.

`storybook/screens/_.index.exs` already contained the Evidence folder entry from Plan 01, so Plan 02 did not modify it.

## Decisions Made

- Retention's `retention_run` handoff remains generic; the first-time flow requires selecting the exact seeded reference in Evidence latest.
- The repeat flow starts from the same selected reference and uses the existing history/return behavior without inventing navigation.
- Story guide text describes the static preview boundary. It makes no claim that the preview performs a route transition, authorization check, data read, or focus management.
- No app, browser, test database, or full E2E suite was started for this plan.

## Deviations from Plan

None. The task-local npm cache was an allowed way to install the already-declared development dependencies after the shared cache permission failure. No dependencies or unrelated source changes were added.

## Deferred Issues

- The final source-only owner still reports seven baseline failures: the native hierarchy misses `clipboard_feedback`, `toast_notifications`, `audit_changes`, and `transaction_summary`; Acme/Coverage checks report stale dirty transaction or row-history source locators; and brand crosswalk, carry disposition, semantic identity, and Retention source-anchor assertions fail. Plan 02 does not own those changes.
- The pre-reconciliation Storybook ExUnit receipt remains 52 tests with 4 failures. Evidence paths are now linked; the four other dirty story paths and the other three owner failures remain unmodified. See `deferred-items.md` for the precise existing assertions and evidence.
- Plan 03 owns the bounded browser proof. The source-only checks in this plan are not visual or mounted-route evidence.

## Known Stubs

None. The first-time handoff and selected Evidence states use deterministic fixtures over the shared production screen components.

## Threat Flags

None. This plan adds no route, persistence, authorization, or trust-boundary surface.

## Next Phase Readiness

Plan 270-03 can perform its single bounded browser invocation against the approved Evidence review flow. The declared E2E dependencies remain available until that plan finishes. No other user action is needed.

---
*Phase: 270-review-one-evidence-snapshot-and-its-proof-history*
*Completed: 2026-12-07*

## Self-Check: PASSED

- Summary exists at the expected phase path.
- RED commit `ecbef56a` and GREEN commit `8994387a` are ancestors of the current branch head.
