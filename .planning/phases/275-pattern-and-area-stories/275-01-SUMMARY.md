---
phase: 275-pattern-and-area-stories
plan: 01
subsystem: ui
tags: [phoenix-storybook, liveview, exunit, playwright, operator-surface]
requires:
  - phase: 274-primitive-stories
    provides: registration path, states test and the browser render check for every story
  - phase: 273-storybook-coverage-gate
    provides: coverage test and the pending-line manifest that these stories clear
provides:
  - "A case table test: seven areas, each case either drawn by a named story state or recorded with why it cannot happen"
  - "New stories: Coverage check result, Coverage page, Results page"
  - "New states on the coverage table, coverage verdict, redaction and saved result stories"
  - "A long table name wraps on the Redaction page instead of scrolling it sideways"
affects: [275-02, 275-03, 275-04, storybook-coverage]
actuals:
  tokens: 83000
  basis: touched
  tasks: 3
  commits: 4
commits: 4
plan_head_before: 4c8860cc6046ba625820c37f30f454e202aea264
plan_head_after: 16ad30af98f5de57705814699d3e70876956584f
tech-stack:
  added: []
  patterns:
    - "One table of {story, state, words} or {:cannot, reason} per area, checked against the rendered preview with captions removed"
key-files:
  created:
    - examples/threadline_phoenix/test/threadline_phoenix_web/storybook_area_states_test.exs
    - examples/threadline_phoenix/storybook/sections/coverage_check.story.exs
    - examples/threadline_phoenix/storybook/sections/coverage_page.story.exs
    - examples/threadline_phoenix/storybook/sections/results_page.story.exs
  modified:
    - examples/threadline_phoenix/storybook/sections/coverage_table.story.exs
    - examples/threadline_phoenix/storybook/sections/coverage_verdict.story.exs
    - examples/threadline_phoenix/storybook/sections/redaction_inspection.story.exs
    - examples/threadline_phoenix/storybook/sections/saved_evidence.story.exs
    - examples/threadline_phoenix/storybook/sections/_.index.exs
    - examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/coverage_preview.ex
    - examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/fixtures.ex
    - examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/evidence_fixtures.ex
    - examples/threadline_phoenix/priv/static/assets/css/storybook.css
    - examples/threadline_phoenix/test/support/storybook_coverage_manifest.ex
    - examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs
    - examples/threadline_phoenix/e2e/support/operator-journey-inventory.json
    - examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts
    - lib/threadline/operator_surface/style/07b_detail_panels.css
    - test/fixtures/style/operator_surface.css
    - test/fixtures/style/README.md
    - test/threadline/operator_surface/style_byte_lock_test.exs
key-decisions:
  - "The long table name overflow was fixed in the library stylesheet; shortening the story data would have hidden it."
  - "The Results page's saved-results state is the overview list of cleanup results, because no screen story shows a list."
  - "The failed cleanup is its own run, so no run appears both finished and failed."
  - "No area draws a loading case: each reads before it draws and has no waiting form of its own; the reason is recorded per row."
requirements-completed: [CAT-03]
coverage:
  - id: D1
    description: "A case table test holds seven areas to a drawn state or a recorded reason for normal, empty, loading, error and long, and checks caption counts and duplicate ids"
    requirement: CAT-03
    verification:
      - kind: unit
        ref: "examples/threadline_phoenix/test/threadline_phoenix_web/storybook_area_states_test.exs"
        status: pass
    human_judgment: false
  - id: D2
    description: "Coverage check result story shows success, no tables and failed checks, with and without an earlier result, and a long schema name"
    requirement: CAT-03
    verification:
      - kind: unit
        ref: "examples/threadline_phoenix/test/threadline_phoenix_web/storybook_area_states_test.exs"
        status: pass
      - kind: e2e
        ref: "mix verify.example_browser operator-storybook-render.spec.ts operator-storybook.spec.ts -g sections/coverage_check"
        status: pass
    human_judgment: false
  - id: D3
    description: "Coverage page, table and verdict show not ready, no tables, couldn't check, unknown schema with and without the way back, warnings and long names"
    requirement: CAT-03
    verification:
      - kind: unit
        ref: "examples/threadline_phoenix/test/threadline_phoenix_web/storybook_area_states_test.exs"
        status: pass
      - kind: e2e
        ref: "mix verify.example_browser operator-storybook-render.spec.ts operator-storybook.spec.ts -g sections/coverage_(page|table|verdict)"
        status: pass
    human_judgment: false
  - id: D4
    description: "Redaction page, Results page and saved result row show their empty, error and long cases, including a failed cleanup"
    requirement: CAT-03
    verification:
      - kind: unit
        ref: "examples/threadline_phoenix/test/threadline_phoenix_web/storybook_area_states_test.exs"
        status: pass
      - kind: e2e
        ref: "mix verify.example_browser operator-storybook-render.spec.ts operator-storybook.spec.ts -g sections/(redaction_inspection|results_page|saved_evidence)"
        status: pass
    human_judgment: false
  - id: D5
    description: "A long table name wraps on the Redaction page at phone widths"
    verification:
      - kind: e2e
        ref: "mix verify.example_browser operator-storybook-render.spec.ts -g sections/redaction_inspection"
        status: pass
      - kind: unit
        ref: "test/threadline/operator_surface/style_byte_lock_test.exs"
        status: pass
    human_judgment: false
duration: 45min
completed: 2027-01-01
status: complete
---

# Phase 275 Plan 01: Coverage, Redaction and Results area stories Summary

**Seven Admin areas now show their normal, empty, error and long cases in Storybook, held by one case table test, and a long table name no longer makes the Redaction page scroll sideways on a phone.**

## Performance

- **Duration:** about 45 minutes
- **Started:** 2027-01-01T02:40Z
- **Completed:** 2027-01-01T03:25Z
- **Tasks:** 3 of 3
- **Files:** 21 changed (4 new)

## Accomplishments

- A case table test names, for each of seven areas, the story state and words that draw each case, or why the case cannot happen. It was run red before each batch was drawn.
- New stories for the Coverage check result, the Coverage page and the Results page. The coverage table is now one state per situation.
- The `CoverageLive.Page`, `CoverageLive.Components`, `EvidenceLive.presentation` and `PolicyRedactionLive.inspection` pending lines are gone; twelve areas remain pending.
- Fixed a phone layout bug on the Redaction page that the new long-names state found.

## Task Commits

1. **Task 1: Coverage check result cases and the test** - `59791bf84` (feat)
2. **Task 2: Coverage page, table and verdict cases** - `c9a1c6b38` (feat)
3. **Task 3: Redaction page, Results page and saved result row** - `524c5e374` (fix), `16ad30af9` (feat)

## Decisions Made

- The unknown-schema state without a way back renders `Page.invalid_schema` with `public?={false}`; the other page states render the whole page body through `CoveragePreview.body/1`, which the screen stories now share.
- Verdict variations were appended in order, and the two places that pin their ids (stories test, browser spec) were appended the same way.
- The other decisions are in the frontmatter.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 3 - Blocking] A long schema name in a story caption stretched the Storybook page**
- **Found during:** Task 1
- **Issue:** the 63-character name in a caption made the content pane 109px wider than a 390px phone.
- **Fix:** `overflow-wrap: anywhere` on flow captions in the example's `storybook.css` (Storybook host only).
- **Committed in:** `59791bf84`

**2. [Rule 1 - Bug] A long table name made the Redaction page scroll sideways on a phone**
- **Found during:** Task 3
- **Issue:** `.tl-policy__table` had no wrapping rule. Measured 236px past the edge at 320px and 181px at 375px; no overflow at 600px or 768px. This is library code, outside the plan's file list.
- **Fix:** one `overflow-wrap: anywhere` declaration, with the style golden file, both hash pins and the fixture README updated by the documented procedure.
- **Verification:** the browser render check for the story, the style byte lock, the operator-surface tests, and every browser case matching "Redaction".
- **Committed in:** `524c5e374`

**Total deviations:** 2 auto-fixed. No test was weakened and no screenshot baseline changed.

## Issues Encountered

- A temporary capture spec of my own hung once waiting for visibility; it was interrupted, fixed and removed. It is not in the repository.

## Checks Run

- Four Storybook test files: 106 tests, 0 failures.
- Example app `mix test`: 308 tests, 0 failures.
- `test/threadline/operator_surface` and the release artifact contract: 2188 tests, 0 failures.
- `test/threadline/browser_journey_evidence_contract_test.exs`: 9 tests, 0 failures.
- `mix format --check-formatted` (example app) and `mix verify.format` (root): clean.
- Browser, filtered to the touched stories on desktop and phone: all pass. Browser, `-g "[Rr]edaction"`: 34 passed, 5 skipped.

## Not Verified

- The full browser lane and its screenshot baselines were not run; only the filtered runs above.
- The 5 skipped Redaction browser cases did not run.
- The full root `mix test`, `mix ci.all`, Credo and Dialyzer were not run.
- Nothing ran in CI, so the 320px fit and the wrap fix are checked on macOS fonts only.
- The mounted Redaction page was not driven with a long table name; the fix was checked through the Storybook render of the same component.
- No screen reader heard the Coverage check announcements.
- Captures looked at: both themes at 320px and 1280px for the three new pages (for Coverage check result, two of the four only over the first 900px). For the changed pages, one capture each of coverage table, redaction inspection and saved result, and two of coverage verdict.

## Deferred

- An invalid Results link is headed "No results yet". Library copy; logged in `deferred-items.md`.

## Known Stubs

None.

## User Setup Required

None.

## Next Phase Readiness

275-02 can add rows to the same table. The remaining pending lines are for the later plans' areas. CAT-03 stays open in REQUIREMENTS.md until 275-02 to 275-04 finish; `requirements.ready-ids` reports it blocked.

---
*Phase: 275-pattern-and-area-stories*
*Completed: 2027-01-01*

## Self-Check: PASSED

The four new files and the four commits are present, and `uat classify-coverage` reads the coverage block with no errors.
