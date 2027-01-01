---
phase: 275-pattern-and-area-stories
plan: 04
subsystem: ui
tags: [phoenix-storybook, exunit, playwright, operator-surface]
requires:
  - phase: 275-pattern-and-area-stories
    provides: the area case table test and the rows from plans 01 to 03
  - phase: 273-storybook-coverage-gate
    provides: the component inventory and the pending-line manifest
provides:
  - "A case row for every pattern and area, and a check that fails on a missing or doubled row"
  - "A Field comparison section story"
  - "Top bar states for a failed check and a long schema name, clipboard states for a long value and a failed copy, and a long row history title"
affects: [276, storybook-coverage]
actuals:
  tokens: 45494
  tasks: 2
  commits: 5
commits: 5
plan_head_before: 255e5184352d262347ab0bcd585537246aec94b6
plan_head_after: 86e4e935fbb3b1eb557b9a4ae0ba3a90bf2c2625
tech-stack:
  added: []
  patterns:
    - "A row for a pattern built from shared primitives names those primitives; every Live.* component is named by exactly one row"
    - "Words the copy script writes are asserted against interactions.js so a story cannot drift from them"
key-files:
  created:
    - examples/threadline_phoenix/storybook/sections/field_comparison.story.exs
  modified:
    - lib/threadline/operator_surface/style/06a_layout_primitives.css
    - test/fixtures/style/operator_surface.css
    - test/fixtures/style/README.md
    - test/threadline/operator_surface/style_byte_lock_test.exs
    - examples/threadline_phoenix/storybook/groups/app_shell.story.exs
    - examples/threadline_phoenix/storybook/groups/clipboard_feedback.story.exs
    - examples/threadline_phoenix/storybook/components/page/detail_header.story.exs
    - examples/threadline_phoenix/storybook/components/overlays/row_history_drawer.story.exs
    - examples/threadline_phoenix/storybook/sections/audit_changes.story.exs
    - examples/threadline_phoenix/storybook/sections/_.index.exs
    - examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/fixtures.ex
    - examples/threadline_phoenix/priv/static/assets/css/storybook.css
    - examples/threadline_phoenix/test/threadline_phoenix_web/storybook_area_states_test.exs
    - examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs
    - examples/threadline_phoenix/test/support/storybook_coverage_manifest.ex
    - examples/threadline_phoenix/e2e/support/operator-journey-inventory.json
    - examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts
key-decisions:
  - "The record title wraps in the library stylesheet; shorter story data would have hidden a page that scrolls sideways on a phone."
  - "The app shell overflow was the story host's grid column, not the top bar, so it was fixed in the example's storybook.css."
  - "The detail header's no-error reason says what the code does: the header is drawn from the page address before anything is read."
  - "The omitted and absent field states are drawn from rows stored without a value, and the source doc says current triggers do not store such rows."
requirements-completed: [CAT-03]
coverage:
  - id: D1
    description: "Field comparison shows a new row, an update, a table without earlier values, redacted, null, omitted, absent, JSON and long text"
    requirement: CAT-03
    verification:
      - kind: unit
        ref: "examples/threadline_phoenix/test/threadline_phoenix_web/storybook_area_states_test.exs"
        status: pass
      - kind: e2e
        ref: "mix verify.example_browser operator-storybook-render.spec.ts operator-storybook.spec.ts"
        status: pass
    human_judgment: false
  - id: D2
    description: "The row history drawer, transaction summary and audit changes show their cases or state why one cannot happen"
    requirement: CAT-03
    verification:
      - kind: unit
        ref: "examples/threadline_phoenix/test/threadline_phoenix_web/storybook_area_states_test.exs"
        status: pass
      - kind: e2e
        ref: "mix verify.example_browser operator-storybook-render.spec.ts operator-storybook.spec.ts"
        status: pass
    human_judgment: false
  - id: D3
    description: "The app shell, clipboard feedback, toast notifications and detail header show their cases or state why one cannot happen"
    requirement: CAT-03
    verification:
      - kind: unit
        ref: "examples/threadline_phoenix/test/threadline_phoenix_web/storybook_area_states_test.exs"
        status: pass
      - kind: e2e
        ref: "mix verify.example_browser operator-storybook-render.spec.ts operator-storybook.spec.ts"
        status: pass
    human_judgment: false
  - id: D4
    description: "Every pattern and area is named by exactly one row, and none is left pending"
    requirement: CAT-03
    verification:
      - kind: unit
        ref: "examples/threadline_phoenix/test/threadline_phoenix_web/storybook_area_states_test.exs#has every pattern and area in exactly one row"
        status: pass
      - kind: unit
        ref: "examples/threadline_phoenix/test/threadline_phoenix_web/storybook_area_states_test.exs#leaves no pattern or area waiting for a story"
        status: pass
    human_judgment: false
  - id: D5
    description: "A long table name no longer makes the row history page scroll sideways on a phone"
    verification:
      - kind: unit
        ref: "test/threadline/operator_surface/style_byte_lock_test.exs"
        status: pass
      - kind: e2e
        ref: "examples/threadline_phoenix/e2e/tests/operator-storybook-render.spec.ts#components/page/detail_header renders and fits a phone"
        status: pass
    human_judgment: false
  - id: D6
    description: "The Coverage readiness browser check passes again"
    verification:
      - kind: e2e
        ref: "examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts#renders the representative Coverage readiness story"
        status: pass
    human_judgment: false
duration: 95min
completed: 2027-01-01
status: complete
---

# Phase 275 Plan 04: Investigation areas, reused patterns and the completeness rule Summary

**Every reused pattern and area now shows its normal, empty, loading, error and long cases in Storybook or says why a case cannot happen, and a new component with no row fails the suite.**

## Performance

- **Duration:** 95 min, about half of it the two browser runs and the CI gate
- **Started:** 2027-01-01T05:50Z
- **Completed:** 2027-01-01T07:25Z
- **Tasks:** 2
- **Files changed:** 18

## Accomplishments

- A Field comparison section story with nine stored changes.
- Rows for the row history drawer, transaction summary, audit changes, field comparison, app shell, clipboard feedback, toast notifications and detail header.
- A check that every `Live.*` component outside the stress harness is named by exactly one row, and that nothing is left pending.
- The row history title wraps. At 390px the mounted page ran to 610px before and 390px after.

## Task Commits

1. **Blocking browser test named by the task** - `d8dabc008` (test)
2. **Task 1: Field comparison and the investigation area rows** - `cad4ac115` (feat)
3. **Task 2, library fix: wrap a long table name in the record title** - `3cfb15c8e` (fix)
4. **Task 2: pattern rows and the completeness rule** - `f6c635953` (feat)
5. **Task 2: the clipboard loading reason names the status line** - `86e4e935f` (test)

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] A long table name made the row history page scroll sideways on a phone**
- **Found during:** Task 2, by the render spec on the new long title state
- **Issue:** `.tl-detail-header__title` had no wrapping rule. Measured on the mounted row history page at 390px: the document was 610px wide.
- **Fix:** one `overflow-wrap: anywhere` declaration, with the golden file, both hash pins and the fixture README updated by the documented procedure. This is library code outside the plan's file list.
- **Committed in:** `3cfb15c8e`

**2. [Rule 3 - Blocking] A long schema name widened the app shell story**
- **Found during:** Task 2, by the render spec
- **Issue:** the story step is a grid with an automatic column, so the top bar's no-wrap chip set its width. The top bar itself truncates the name once the column is held to the page.
- **Fix:** `grid-template-columns: minmax(0, 1fr)` on `.psb-user-flow__step` in the example's `storybook.css`. It applies to every page story; both whole Storybook specs pass with it.
- **Committed in:** `f6c635953`

**3. [Rule 1 - Bug] The drawer story showed an error message the library never writes**
- **Found during:** Task 1
- **Fix:** the unavailable state now shows "Row history is unavailable. Retry row history or return to Timeline." (D-05).
- **Committed in:** `cad4ac115`

### Other differences from the plan

- The Coverage readiness browser check was fixed first, as the task asked: 275-01's `warnings` example is also tracked-ready, so the locator now looks inside `#tracked-ready-component`. The count stays one.
- `sections/audit_changes` counted "two tickets" over three changes, so its caption now names tickets #4816 and #4817.
- `pending/3` was removed in Task 1, not Task 2: the last line using it left then and the unused function warned.
- Field comparison has a state the plan did not list, "Table without earlier values", which is what a table without stored earlier values draws.
- The detail header error reason differs from the matrix. The matrix says the header is drawn only for a record that was read; row history and actor history draw it from the page address. The reason was written to match the code (D-02). The header itself has no error form, so there is no state to draw.
- `sections/transaction_summary`, `groups/toast_notifications`, `groups/detail_header` and `components/overlays/toast` are listed in the plan and needed no change.

**Total deviations:** 3 auto-fixed. No test was weakened, no timeout raised and no screenshot baseline changed.

## Judgement calls to check

- **Failed copy state.** It draws the reference with the whole value through `UI.Display.inline_copy`, which is what the DOM holds after the copy script's failure path.
- **Clipboard loading.** Ruled out for the notification. A status line does read "Copying…" for the moment a browser takes to answer; only the script writes it, and no server render holds it.
- **Toast rows.** They point at existing stories whose messages the product never raises (see `deferred-items.md`).
- **Omitted and absent.** The library draws both, and current capture triggers store earlier and new values for every changed column, so neither comes from a new capture.

## Checks Run

- Four Storybook test files after Task 1: 114 tests, 0 failures. After Task 2: 118 tests, 0 failures.
- Red runs: area states before Task 1's stories, 2 failing tests; before Task 2's states, 1 failing test listing five missing states and one uncounted number.
- Filtered browser run for Task 1's four pages, desktop and phone: 12 tests, 12 passed.
- Filtered browser run for the Coverage readiness check: 2 tests, 2 passed.
- Whole `operator-storybook-render.spec.ts`: 170 tests, 170 passed, 1.6 minutes (limit 4). The first run found the two overflows above: 168 passed, 2 failed.
- Whole `operator-storybook.spec.ts`: 494 tests, 491 passed, 3 skipped by conditions already in the spec, 19.8 minutes.
- Example app `mix test`: 320 tests, 0 failures.
- `style_byte_lock_test.exs`: 15 tests, 0 failures.
- `mix verify.format` and `mix credo --strict` (root): clean. `mix format --check-formatted` (example app): clean.
- `mix ci.all`: exit 0. Library 4883 tests and 32 properties, 0 failures, 3 excluded; example app 320 tests, 0 failures; Dialyzer 0 errors; live Dialyzer tag 17 tests, 0 failures, 16 excluded; browser lane 1095 passed, 71 skipped, 30.0 minutes. It ran at `f6c635953`; after `86e4e935f`, which changes one reason string, the area states test ran again: 24 tests, 0 failures.
- No file under a `*-snapshots` directory changed.
- Captures at 320 and 1280px in light and dark of the new field comparison states and the new pattern states were looked at.

## Not Verified

- `mix credo --strict` in the example app: it has no Credo dependency and the root configuration does not include `examples/`.
- The "Copying…" status and the live failed-copy path were not driven in a browser; the failed state is drawn, and its words are asserted against `interactions.js`.
- The delete observation in `deferred-items.md` was read from the code and not rendered.
- The row history width was measured once with a temporary browser spec that is not committed. The committed guard is the render check on the story, not on the mounted page.
- Wider platform fonts (Linux) were not checked; nothing was pushed, so no CI run exists for these commits.

## Deferred Issues

Logged in `deferred-items.md`: a deleted row reads as "No row-level changes captured" on the transaction page, and the toast stories show messages the product never raises. The Coverage verdict browser test entry is marked resolved.

## Known Stubs

None.

## User Setup Required

None.

## Self-Check: PASSED

- Created file found: `examples/threadline_phoenix/storybook/sections/field_comparison.story.exs`.
- Commits `d8dabc008`, `cad4ac115`, `3cfb15c8e`, `f6c635953` and `86e4e935f` are ancestors of HEAD.
- The coverage block classifies with no error; all six deliverables are auto-covered.
