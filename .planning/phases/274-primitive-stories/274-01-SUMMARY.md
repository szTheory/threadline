---
phase: 274-primitive-stories
plan: 01
subsystem: ui
tags: [phoenix-storybook, liveview, exunit, operator-surface]
requires:
  - phase: 273-storybook-coverage-gate
    provides: coverage test and pending-line manifest that these stories clear
provides:
  - "Storybook stories for icon, logo, inline_copy, value, empty_state, error_state, loading_state and data_state"
  - "A states test that fails when a new icon name or data-state reason has no variation"
  - "A route test that fails when a redirect takes the path of a story"
affects: [274-02, 274-03, storybook-coverage]
actuals:
  tokens: 31800
  tasks: 2
  commits: 5
commits: 5
plan_head_before: e575ad382aaa7141b6b20945ce893fbfd66b877a
plan_head_after: 7b9e1141a4fd1ec37d6e469c615f44c98f1feae7
tech-stack:
  added: []
  patterns:
    - "States wider than declared attribute values are listed in one ExUnit file that reads the source clauses"
key-files:
  created:
    - examples/threadline_phoenix/storybook/components/display/icon.story.exs
    - examples/threadline_phoenix/storybook/components/display/logo.story.exs
    - examples/threadline_phoenix/storybook/components/display/inline_copy.story.exs
    - examples/threadline_phoenix/storybook/components/display/value.story.exs
    - examples/threadline_phoenix/storybook/components/data/empty_state.story.exs
    - examples/threadline_phoenix/storybook/components/data/error_state.story.exs
    - examples/threadline_phoenix/storybook/components/data/loading_state.story.exs
    - examples/threadline_phoenix/storybook/components/data/data_state.story.exs
    - examples/threadline_phoenix/test/threadline_phoenix_web/storybook_primitive_states_test.exs
  modified:
    - examples/threadline_phoenix/lib/threadline_phoenix_web/router.ex
    - examples/threadline_phoenix/test/threadline_phoenix_web/storybook_route_test.exs
    - examples/threadline_phoenix/e2e/support/operator-journey-inventory.json
    - examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts
    - examples/threadline_phoenix/test/support/storybook_coverage_manifest.ex
key-decisions:
  - "The icon page groups 31 names into five previews and prints each name beside its glyph."
  - "The error state page has two examples, not three: each takes focus on mount, and three opened the page scrolled to the last one."
  - "Three retired-story redirects were removed because the new stories use those URLs."
requirements-completed: [CAT-02]
coverage:
  - id: D1
    description: "Icon story shows every icon name with its name beside it"
    requirement: CAT-02
    verification:
      - kind: unit
        ref: "examples/threadline_phoenix/test/threadline_phoenix_web/storybook_primitive_states_test.exs"
        status: pass
      - kind: e2e
        ref: "mix verify.example_browser -g components/display/icon"
        status: pass
    human_judgment: false
  - id: D2
    description: "Logo, inline copy and value stories show every case they support; the redacted value has no copy action"
    requirement: CAT-02
    verification:
      - kind: unit
        ref: "examples/threadline_phoenix/test/threadline_phoenix_web/storybook_primitive_states_test.exs"
        status: pass
      - kind: e2e
        ref: "mix verify.example_browser -g components/display/(logo|inline_copy|value)"
        status: pass
    human_judgment: false
  - id: D3
    description: "Empty, error, loading and data state stories show every variant and reason"
    requirement: CAT-02
    verification:
      - kind: unit
        ref: "examples/threadline_phoenix/test/threadline_phoenix_web/storybook_primitive_states_test.exs"
        status: pass
      - kind: e2e
        ref: "mix verify.example_browser -g components/data/(empty_state|error_state|loading_state|data_state)"
        status: pass
    human_judgment: false
  - id: D4
    description: "No redirect in the example router takes the path of a story"
    verification:
      - kind: unit
        ref: "examples/threadline_phoenix/test/threadline_phoenix_web/storybook_route_test.exs#no redirect takes the path of a story"
        status: pass
    human_judgment: false
duration: 15min
completed: 2026-12-31
status: complete
---

# Phase 274 Plan 01: Display and data primitive stories Summary

**Eight display and data primitives now have Storybook pages, their states are held by a test, and 14 pending coverage lines are gone.**

## Performance

- **Duration:** about 15 min
- **Started:** 2026-12-31T22:28:54Z
- **Completed:** 2026-12-31T22:43:14Z
- **Tasks:** 2
- **Files changed:** 20 (9 created)

## Accomplishments

- Stories for icon, logo, inline_copy, value, empty_state, error_state, loading_state and data_state, registered in the indexes, the journey inventory and (display) the guide page.
- A states test that reads the icon and data-state reason clauses from source, so a new one without a variation is reported by name.
- 14 `pending(274` lines removed. The 16 that belong to 274-02 and 274-03 remain.

## Task Commits

1. **Task 1: Icon story, registered and green in the browser** - `e1a802211` (test, RED), `1301e43b5` (feat, GREEN)
2. **Task 2: Logo, inline copy, value and data-state primitives** - `49c18ff28` (test, RED), `9102c91fe` (fix), `7b9e1141a` (feat, GREEN)

RED was seen failing before each GREEN: Task 1 2 tests and 2 failures, Task 2 16 tests and 14 failures. The route test listed the three shadowed paths before the redirects were removed. `check tdd-red-evidence` does not read ExUnit output, so the evidence is recorded here.

The tracer gate after Task 1 was re-run and passed before Task 2 started.

## Verification

- Example app suite: 253 tests, 0 failures.
- Browser lane, only through `mix verify.example_browser`: Task 1 filter 10 passed; Task 2 filter 29 passed, 1 skipped; error state re-run after its last edit 3 passed.
- Root contract tests (operator evidence, browser journey evidence, copy): 33 tests, 0 failures.
- `mix format --check-formatted` passes in the root and the example app. `mix credo --strict` passes in the root; the example app has no Credo task.
- Root `lib/` is unchanged. No screenshot baseline changed. No package added.
- Captures of all eight new pages were read at 1280px and at 320px, a sample of the light and dark sets; both themes of the logo lockup were checked.
- Stories use fictional fixture data and make no `Repo` call (T-274-01). The redacted value is built by `Presentation.value_token("[REDACTED]")` with no copy value (T-274-02).

## Added to D-07

D-07.4 now notes that the `actions/display/page` guide lists its links twice (`source_doc/0` and `render/1`) and that the browser spec counts them in two places.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 3 - Blocking] Retired-story redirects hid three of the new stories**
- **Found during:** Task 2, first browser run (9 failures).
- **Issue:** `router.ex` still redirected `components/data/empty_state`, `error_state` and `loading_state` to other pages, ahead of `live_storybook`.
- **Fix:** Removed the three redirects and added a route test so a redirect can never take a story's path. Old links to those URLs now open the new stories.
- **Files modified:** `examples/threadline_phoenix/lib/threadline_phoenix_web/router.ex`, `examples/threadline_phoenix/test/threadline_phoenix_web/storybook_route_test.exs`
- **Verification:** route test red then green; browser filter green.
- **Committed in:** `9102c91fe`

### Small additions

- A grid rule in the example app's `storybook.css` puts each icon name beside its glyph.
- The value story has a number example in addition to the listed kinds.
- The states test also asserts rendered markup where a refutation alone could pass on an empty render.

**Total deviations:** 1 auto-fixed (blocking). **Impact:** one change in the example app router; no library code.

## Issues Encountered

- `operator-route-evidence.test.ts` has 7 failures that are identical at the base commit and is not part of `test:unit`. Its rule that the inventory covers every story file passes at HEAD. Logged in `deferred-items.md`.

## Known Stubs

None.

## Next Phase Readiness

274-02 and 274-03 can follow the same registration path. CAT-02 holds for these eight primitives; the requirement also covers the other two plans.

## Self-Check: PASSED

All key files exist, all five commits are ancestors of HEAD, and the coverage block classifies with no errors (4 of 4 auto-covered).
