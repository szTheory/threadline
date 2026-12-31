---
phase: 273-consistent-rules-and-a-test-for-missing-stories
plan: 05
subsystem: ui
tags: [copy, glossary, storybook, playwright]

requires:
  - phase: 273-01
    provides: "The render check that opens every story, and its self-checks"
provides:
  - "Results wording in the library screens, stories and demo app home"
  - "Covered and Not covered for host-recorded coverage statuses"
  - "A render check that fails a preview holding Evidence or proof history"
affects: [273-06, 273-07, 273-09]

actuals:
  tokens: 75000
  basis: touched
  tasks: 2
  commits: 2
commits: 2
plan_head_before: d2cfef5c214a5b4b23f0c43f3d00f0450a6c60ba
plan_head_after: 85557039520ccfe179c6fda52ac8489de674ebeb

tech-stack:
  added: []
  patterns:
    - "The story walker reads all of a preview's text and its aria-label, title, placeholder and alt"

key-files:
  created: []
  modified:
    - lib/threadline/operator_surface/live/export_status_live.ex
    - lib/threadline/operator_surface/live/evidence_live.ex
    - lib/threadline/operator_surface/live/policy_redaction_live.ex
    - lib/threadline/operator_surface/presentation.ex
    - examples/threadline_phoenix/e2e/tests/operator-storybook-render.spec.ts
    - examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts
    - examples/threadline_phoenix/e2e/tests/operator-earned-flows.spec.ts
    - examples/threadline_phoenix/lib/threadline_phoenix_web/controllers/page_controller.ex
    - examples/threadline_phoenix/lib/threadline_phoenix_web/controllers/page_html.ex
    - examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/fixtures.ex
    - examples/threadline_phoenix/storybook/components/display/card.story.exs
    - examples/threadline_phoenix/storybook/components/page/page_header.story.exs
    - examples/threadline_phoenix/storybook/sections/audit_changes.story.exs
    - examples/threadline_phoenix/storybook/user_flows/audit_cleanup/evidence_first_review.story.exs
    - test/fixtures/operator_surface/route-inventory.json
    - test/fixtures/operator_surface/source-surface-checklist.json
    - test/threadline/operator_surface/rendered_output_contract_test.exs
    - test/threadline/operator_surface/copy_contract_test.exs
    - test/threadline/operator_surface/live/evidence_live_test.exs
    - test/threadline/operator_surface/live/export_status_live_test.exs
    - test/threadline/operator_surface/live/policy_redaction_live_test.exs
    - CHANGELOG.md

key-decisions:
  - "The word check reads all a preview holds, collapsed content and spoken labels included, not only text visible at rest"
  - "The Exports filter list's accessible name is also renamed, to Results filters"
  - "Module, route, param, data-testid and CLI names, story ids and test titles keep evidence"

patterns-established:
  - "A banned word in any story preview fails the render check"

requirements-completed: [SWP-02]

coverage:
  - id: D1
    description: "The Exports context, its errors, the Redaction link and the failed export result say Results"
    requirement: "SWP-02"
    verification:
      - kind: integration
        ref: "test/threadline/operator_surface/live/export_status_live_test.exs, evidence_live_test.exs, policy_redaction_live_test.exs"
        status: pass
    human_judgment: false
  - id: D2
    description: "Host-recorded covered and uncovered statuses read Covered and Not covered"
    requirement: "SWP-02"
    verification:
      - kind: unit
        ref: "test/threadline/operator_surface/copy_contract_test.exs#host-recorded coverage statuses use the Coverage words"
        status: pass
    human_judgment: false
  - id: D3
    description: "A story preview holding Evidence or proof history fails the render check"
    requirement: "SWP-02"
    verification:
      - kind: automated_ui
        ref: "DB_PORT=5433 mix verify.example_browser operator-storybook-render.spec.ts --project=mobile-chromium (148 passed)"
        status: pass
    human_judgment: false
  - id: D4
    description: "The page header, card and audit change stories use the new wording"
    requirement: "SWP-02"
    verification:
      - kind: e2e
        ref: "DB_PORT=5433 mix verify.example_browser operator-storybook.spec.ts (441 passed, 3 skipped)"
        status: pass
      - kind: automated_ui
        ref: "operator-storybook-render.spec.ts"
        status: pass
    human_judgment: false
  - id: D5
    description: "The demo app home and the cleanup result flow guide say Results"
    requirement: "SWP-02"
    verification:
      - kind: integration
        ref: "DB_PORT=5433 mix verify.example (202 tests, 0 failures); the pages render"
        status: pass
    human_judgment: true
    rationale: "No test asserts these strings; the wording needs a reading"

duration: 57min
completed: 2026-12-31
status: complete
---

# Phase 273 Plan 05: One vocabulary Summary

**The library screens, stories and demo app now say Results where they said Evidence, and the story render check fails any preview that brings the old words back.**

## Performance

- **Duration:** about 57 min, mostly test and browser runs
- **Started:** 2026-12-31T08:51:36Z
- **Completed:** 2026-12-31T09:48:40Z
- **Tasks:** 2 of 2
- **Files modified:** 22

## Screens whose visible text changed

For plan 09 to capture.

| Where | What changed |
|---|---|
| `/audit/exports?source=evidence&...` (Exports opened from Results) | Context chip, heading, text, link, filter list label, summary band, error alert and parameter errors. No story draws this state. |
| `/audit/evidence` | Failed export chip reads "Failed export"; unsupported subject and mode errors; `covered` and `uncovered` results read Covered and Not covered |
| `/audit/policy/redaction` | Link reads "View results" |
| `/audit/policy/retention` | Only where the host records `covered` or `uncovered` on a cleanup result |
| `/dev/storybook/components/page/page_header` | Title-only example reads "Results" |
| `/dev/storybook/components/display/card` | Action reads "View results" |
| `/dev/storybook/sections/audit_changes` | Heading reads "Missing field values" |
| `/dev/storybook/user_flows/audit_cleanup/evidence_first_review` | Guide text only |
| `/` (demo app home) | Intro, step 3 ("Check the controls") and the admin quick link "Results" |

## Task Commits

1. **Task 1: library copy** - `992da0b26` (fix)
2. **Task 2: stories, demo app and the render check** - `855570395` (fix)

## Verification

Each test was red before its change: 5 expectations for Task 1; the `page_header` story for Task 2.

| Run | Result |
|---|---|
| `mix test test/threadline/operator_surface/` | 2127 tests, 1 failure (the receipt pin below); its file passed after the update |
| Render check, mobile | 148 passed |
| `operator-storybook.spec.ts` | 441 passed, 3 skipped |
| `mix verify.example` | 202 tests, 0 failures |
| `mix test` (whole root suite) | 4827 tests, 2 failures, both below |
| `operator-earned-flows.spec.ts` | 23 passed, 1 skipped, 2 failed (pre-existing, below) |
| `mix compile --warnings-as-errors`, format, credo | pass |

The two root failures:

- The evidence contract had no owner for the new probe test. The inventory was regenerated (one declaration added) and the contract files rerun: 63 tests, 0 failures.
- `planning_independence_contract_test.exs` could not create a temporary directory left over from an older run, as in 273-04. The file passes alone (5 tests).

The whole root suite was not run again after regenerating the inventory.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Test pin] One rendered-output receipt moved**
- **Found during:** Task 1
- **Issue:** `rendered_output_contract_test.exs` pins the Exports context structure, which includes the filter list's accessible name
- **Fix:** updated that one pin. With the old label put back, the old pin matched, so the label is the only structural change
- **Commit:** `992da0b26`

**2. [Rule 2 - Missing check] The word check reads more than visible text**
- **Found during:** Task 2
- **Issue:** a visibility test missed bare text in a closed disclosure, and visible text never includes the accessible name that Task 1 had to rename
- **Fix:** the check reads all of a preview's text except `style`, `script` and `template`, plus `aria-label`, `title`, `placeholder` and `alt`. A self-check proves each case fails
- **Commit:** `855570395`

**Total deviations:** 2. **Impact:** none on scope; no public API or dependency change.

## Issues Encountered

`Phase251 retained-context recovery` in `operator-earned-flows.spec.ts` fails on both projects, outside this plan:

- With the library as it was before this plan, it fails at the same line: the Row history drawer never opens after Timeline, transaction, Row history.
- With 271-04's `transaction_live.ex` change reverted, the drawer opens and the test fails later, because Close leaves it covering the page.

The cause is not diagnosed. CI runs this spec, so this branch is expected to fail there. It is in `deferred-items.md`.

## Limits

- The word check covers story previews only, not mounted screens or the demo app home.
- The "Needs capture" assertions in `operator-storybook.spec.ts` are in collectors that run only with phase capture variables set. They were updated as the plan asks and not run.
- No screenshots were captured (plan 09). No screenshot baseline changed.
- `mix ci.all`, Dialyzer and the dependency audit were not run.

## Known Stubs

None.

## User Setup Required

None.

## Self-Check: PASSED

- Both task commits are on the branch and the checked files are present.
- `uat.classify-coverage`: 5 entries, 4 auto-covered, 1 for a reading, no errors.
