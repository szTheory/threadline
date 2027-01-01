---
phase: 275-pattern-and-area-stories
plan: 03
subsystem: ui
tags: [phoenix-storybook, liveview, exunit, playwright, operator-surface]
requires:
  - phase: 275-pattern-and-area-stories
    provides: the area case table test and the section story layout from plans 01 and 02
  - phase: 273-storybook-coverage-gate
    provides: coverage test and the pending-line manifest that these stories clear
provides:
  - "Six more rows in the case table: Timeline results, Timeline header, filter form, record lookup, Search tools, Delete saved search"
  - "New stories: Timeline header, Search tools, Delete saved search"
  - "static_preview on UI.Overlay.modal, timeline_filter_drawer and saved_search_delete_modal"
  - "Overlay previews drawn open in place, with a browser test that they take no focus or page scroll"
affects: [275-04, storybook-coverage]
actuals:
  tokens: 101153
  basis: touched
  tasks: 3
  commits: 4
commits: 4
plan_head_before: 619d1a44a3703da07e2808750187fcf3bebb3153
plan_head_after: aa6de21e4763cf843abedde3b544638619fe016c
tech-stack:
  added: []
  patterns:
    - "A preview keeps each mounted link as written and draws a separate inert button, so source contracts and control declarations still match"
    - "An overlay taller than the fixed frame gets a preview frame that grows to it (tl-storybook-whole-drawer)"
key-files:
  created:
    - examples/threadline_phoenix/storybook/sections/timeline_header.story.exs
    - examples/threadline_phoenix/storybook/sections/search_tools.story.exs
    - examples/threadline_phoenix/storybook/sections/delete_saved_search.story.exs
  modified:
    - lib/threadline/operator_surface/live/timeline_live/filters.ex
    - lib/threadline/operator_surface/live/timeline_live/saved_search_modal.ex
    - lib/threadline/operator_surface/ui/overlay.ex
    - examples/threadline_phoenix/storybook/sections/timeline_results.story.exs
    - examples/threadline_phoenix/storybook/sections/timeline_record_lookup.story.exs
    - examples/threadline_phoenix/storybook/sections/_.index.exs
    - examples/threadline_phoenix/storybook/groups/timeline_filters.story.exs
    - examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/fixtures.ex
    - examples/threadline_phoenix/priv/static/assets/css/storybook.css
    - examples/threadline_phoenix/test/threadline_phoenix_web/storybook_area_states_test.exs
    - examples/threadline_phoenix/test/support/storybook_coverage_manifest.ex
    - examples/threadline_phoenix/e2e/support/operator-journey-inventory.json
    - examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts
    - test/threadline/operator_surface/static_preview_controls_test.exs
    - test/fixtures/operator_surface/route-inventory.json
    - test/fixtures/operator_surface/source-surface-checklist.json
key-decisions:
  - "Preview stand-ins for links are separate inert buttons; the mounted <.link> source is unchanged, which the exports source contract requires."
  - "The Timeline heading id follows preview_prefix only in a preview, so one page can hold several headers and the mounted id stays."
  - "The search-unavailable state stays on results_error so that component has a story; the results_feedback pass-through is held by the parity test only."
  - "Search tools previews grow to the whole drawer instead of scrolling inside a fixed frame."
requirements-completed: [CAT-03]
coverage:
  - id: D1
    description: "Timeline results show first-run, future window, unknown table, search unavailable, large and truncated export, and long identifiers"
    requirement: CAT-03
    verification:
      - kind: unit
        ref: "examples/threadline_phoenix/test/threadline_phoenix_web/storybook_area_states_test.exs"
        status: pass
      - kind: e2e
        ref: "mix verify.example_browser operator-storybook-render.spec.ts operator-storybook.spec.ts -g sections/timeline_|groups/timeline_filters"
        status: pass
    human_judgment: false
  - id: D2
    description: "The Timeline header, filter form and record lookup show their normal, error and long cases"
    requirement: CAT-03
    verification:
      - kind: unit
        ref: "examples/threadline_phoenix/test/threadline_phoenix_web/storybook_area_states_test.exs"
        status: pass
      - kind: e2e
        ref: "mix verify.example_browser operator-storybook-render.spec.ts operator-storybook.spec.ts -g sections/timeline_|groups/timeline_filters"
        status: pass
    human_judgment: false
  - id: D3
    description: "Search tools is drawn open in place with saved, none, anonymous, needs correction, delete failed and long name states"
    requirement: CAT-03
    verification:
      - kind: unit
        ref: "test/threadline/operator_surface/static_preview_controls_test.exs"
        status: pass
      - kind: e2e
        ref: "mix verify.example_browser operator-storybook-render.spec.ts operator-storybook.spec.ts -g sections/search_tools"
        status: pass
    human_judgment: false
  - id: D4
    description: "The delete saved search dialog shows confirm, deletion failed, search already removed and a long name"
    requirement: CAT-03
    verification:
      - kind: unit
        ref: "test/threadline/operator_surface/static_preview_controls_test.exs"
        status: pass
      - kind: e2e
        ref: "mix verify.example_browser operator-storybook-render.spec.ts operator-storybook.spec.ts -g sections/delete_saved_search|overlays/"
        status: pass
    human_judgment: false
  - id: D5
    description: "Mounted Timeline renders and behaves as before the preview switches"
    requirement: CAT-03
    verification:
      - kind: integration
        ref: "test/threadline/operator_surface/live/timeline_live_test.exs"
        status: pass
      - kind: unit
        ref: "test/threadline/operator_surface/operator_evidence_contract_test.exs"
        status: pass
      - kind: unit
        ref: "test/threadline/operator_surface/exports_doc_contract_test.exs"
        status: pass
    human_judgment: false
duration: 102min
completed: 2027-01-01
status: complete
---

# Phase 275 Plan 03: Timeline area stories Summary

**The Timeline areas now show their normal, empty, loading, error and long cases in Storybook, with Search tools and the delete dialog drawn open in place, and the mounted screens render the same elements, attributes and text as before.**

One browser test outside this plan's change fails on both projects. It was introduced by 275-01. See Deferred.

## Performance

- **Duration:** about 102 minutes, most of it waiting on test runs
- **Started:** 2027-01-01T04:04Z
- **Completed:** 2027-01-01T05:46Z
- **Tasks:** 3 of 3
- **Files:** 19 changed (3 new) in the task commits

## Accomplishments

- Timeline results, header, filter form and record lookup have their cases, including first run, a window in the future, an unknown table and large and truncated exports.
- Search tools and the delete saved search dialog are drawn open where they stand, with no events and no `/audit` link.
- A browser test holds that those previews take no focus, lock no scroll and are whole on a 320px screen.
- All four `TimelineLive` pending lines are gone. The one line left for this phase is `TransactionLive.field_comparison` (plan 04).

## Task Commits

1. **Task 1: Results, header, filter form and record lookup** - `9f84f2ce4` (feat)
2. **Task 2: Search tools, drawn open in place** - `db46dbf7a` (feat)
3. **Task 2 correction: link markup and control declarations** - `ca23ad5b6` (fix)
4. **Task 3: Delete saved search dialog** - `aa6de21e4` (feat)

## Decisions Made

- The long-identifiers results caption no longer claims a two-part key, which the row does not show.
- State names are plain: "Search already removed", "Deletion didn't work", "Anonymous session".
- The other decisions are in the frontmatter.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] The first link stand-in broke the exports source contract**
- **Found during:** the full `operator_surface` run after Task 3
- **Issue:** a shared `drawer_link` helper hid the `<.link ... download>` markup that `exports_doc_contract_test.exs` requires (2 failures).
- **Fix:** the mounted links are written as before; a preview draws `inert_link`, a plain button. The test is unchanged.
- **Files modified:** `timeline_live/filters.ex`
- **Commit:** `ca23ad5b6`

**2. [Rule 3 - Blocking] Control declarations had to follow the source**
- **Found during:** the same run
- **Issue:** `operator_evidence_contract_test.exs` wants every control line and browser test name declared. Changed lines and the new browser test were not (1 failure).
- **Fix:** updated `route-inventory.json` and `source-surface-checklist.json`, which the plan did not list. IDs are unchanged. The drawer's three declarations moved to occurrence 2, because the modal now writes the same lines and comes first.
- **Commits:** `ca23ad5b6`, `aa6de21e4`

`db46dbf7a` on its own fails those three tests; `ca23ad5b6` fixes them. I had run only the drawer-related test files before committing Task 2.

### Other changes

- The area case test now counts what a text or date field shows as words on screen.
- Added the in-place overlay test to `operator-storybook.spec.ts`. With the old fixed-height frame it fails (878px of the drawer cut off).
- Added `tl-storybook-whole-drawer` to `storybook.css`, which the plan allowed if the drawer was clipped.
- `storybook_stories_test.exs` is listed in the plan and needed no change.
- Each task is one commit. The failing run was recorded before the code, but there are no separate test-only commits.

## Issues Encountered

- The result list cuts long table and actor names in the middle, so the case table asserts the cut forms.
- Both whole Storybook browser specs have one failing test, "renders the representative Coverage readiness story". It is not from this plan's change.

## Checks Run

- Red first: Task 1, parity 2 failures of 22 and case table 1 of 16; Task 2, parity 2 of 25 and case table 2 of 17; Task 3, parity 2 of 28 and case table 1 of 17.
- Final tree, `test/threadline/operator_surface`: 2176 tests, 0 failures.
- Formatter topology, two repository hygiene, browser journey evidence, row history evidence and release artifact contract tests: 119 tests, 0 failures.
- `mix test --only repo_contract`: 0 failures (32 properties, 4883 tests, 4086 excluded).
- Example app `mix test`: 313 tests, 0 failures.
- `mix compile --warnings-as-errors` (test env), root and example app: clean. Format check, root and example: clean.
- `mix credo --strict` on the three changed library files and the parity test: no issues.
- The modal, delete dialog and drawer rendered from `619d1a44a` and from the new code have the same elements, attributes and text; only blank space differs.
- Both whole Storybook browser specs, desktop and phone: 656 passed, 2 failed (the one test above, once per project), 3 skipped.

## Not Verified

- The other browser specs and the screenshot baselines were not run. No baseline changed.
- The full root `mix test`, `mix ci.all`, Credo over the whole repository and Dialyzer were not run.
- Nothing ran in CI, so the 320px fit is checked on macOS fonts only.
- The mounted Timeline was not driven by hand in a browser.
- No screen reader was used.
- Captures looked at, both themes: Timeline header, all four states at 320px and 1280px; Search tools, all six states at 320px and two at 1280px; delete dialog, all four at 320px and two at 1280px; six new results states at 320px only; long record lookup and long filter form at both widths. Other changed states were not viewed.

## Deferred

Logged in `deferred-items.md`:

- **Open test failure, needs a fix before the phase closes:** the Coverage verdict test expects one tracked-ready preview and finds two since `c9a1c6b38` (275-01).
- Timeline warnings show literal backticks.
- A failed saved-search delete moves the Search tools layout at desktop width.
- The delete error stays in Search tools after the dialog is closed.

## Known Stubs

None.

## User Setup Required

None.

## Next Phase Readiness

275-04 can add its row to the same table; `field_comparison` is the pending line it clears. CAT-03 stays open until it finishes. The Coverage test failure should be fixed before phase verification.

---
*Phase: 275-pattern-and-area-stories*
*Completed: 2027-01-01*

## Self-Check: PASSED

The three new story files and the four commits are present, and `uat classify-coverage` reads the coverage block with no errors.
