---
phase: 275-pattern-and-area-stories
plan: 02
subsystem: ui
tags: [phoenix-storybook, liveview, exunit, playwright, operator-surface]
requires:
  - phase: 275-pattern-and-area-stories
    provides: the area case table test and the section story layout from plan 01
  - phase: 273-storybook-coverage-gate
    provides: coverage test and the pending-line manifest that these stories clear
provides:
  - "Five more rows in the case table: Cleanup history, Audit cleanup, Start a cleanup, export history and export details"
  - "New stories: Audit cleanup, Start a cleanup, Export details"
  - "A record rule for every way a cleanup can fail"
  - "ExportStatusLive.Components.job_unavailable, used by the mounted page and its story"
affects: [275-03, 275-04, storybook-coverage]
actuals:
  tokens: 131144
  basis: touched
  tasks: 3
  commits: 3
commits: 3
plan_head_before: 1ce10c0562388d33f057a03c783f4437a31e1f3c
plan_head_after: 9a5c94502885dd81e053beac4391453bc48cb0d3
tech-stack:
  added: []
  patterns:
    - "One state per failure cause, because a follow-up line shows only for the newest failed run"
key-files:
  created:
    - examples/threadline_phoenix/storybook/sections/audit_cleanup.story.exs
    - examples/threadline_phoenix/storybook/sections/start_cleanup.story.exs
    - examples/threadline_phoenix/storybook/sections/export_job_details.story.exs
  modified:
    - examples/threadline_phoenix/storybook/sections/cleanup_history.story.exs
    - examples/threadline_phoenix/storybook/sections/export_job_history.story.exs
    - examples/threadline_phoenix/storybook/sections/exports/error.story.exs
    - examples/threadline_phoenix/storybook/sections/_.index.exs
    - examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/fixtures.ex
    - examples/threadline_phoenix/test/support/record_coherence.ex
    - examples/threadline_phoenix/test/support/storybook_coverage_manifest.ex
    - examples/threadline_phoenix/test/threadline_phoenix_web/storybook_area_states_test.exs
    - examples/threadline_phoenix/test/threadline_phoenix_web/storybook_fixture_coherence_test.exs
    - examples/threadline_phoenix/e2e/support/operator-journey-inventory.json
    - lib/threadline/operator_surface/live/export_status_live.ex
    - lib/threadline/operator_surface/live/export_status_live/components.ex
    - test/threadline/operator_surface/static_preview_controls_test.exs
key-decisions:
  - "The record rule encodes what each cleanup writer leaves, one shape per error code; the prune_error rules were extended, not relaxed."
  - "Export history shows its loading state although the mounted page never reaches it: the component ships and the matrix lists it. The story's source doc says so."
  - "An expired export got its own details state, because the export writer always sets an expiry and no fixture had one in the past."
  - "Long export values are asserted as the page cuts them, so the state names say request or job ID and promise no export ID, which the page does not show."
requirements-completed: [CAT-03]
coverage:
  - id: D1
    description: "Cleanup history and the Audit cleanup page show their recorded, running, failed, capped, off, empty, loading, error and long cases"
    requirement: CAT-03
    verification:
      - kind: unit
        ref: "examples/threadline_phoenix/test/threadline_phoenix_web/storybook_area_states_test.exs"
        status: pass
      - kind: e2e
        ref: "mix verify.example_browser operator-storybook-render.spec.ts operator-storybook.spec.ts -g sections/(cleanup_history|audit_cleanup)"
        status: pass
    human_judgment: false
  - id: D2
    description: "Every cleanup and export record the fixtures draw is one a library writer leaves"
    requirement: CAT-03
    verification:
      - kind: unit
        ref: "examples/threadline_phoenix/test/threadline_phoenix_web/storybook_fixture_coherence_test.exs"
        status: pass
    human_judgment: false
  - id: D3
    description: "Start a cleanup shows records to delete, nothing to delete, estimating, estimate failed, a refused start and a large count"
    requirement: CAT-03
    verification:
      - kind: unit
        ref: "examples/threadline_phoenix/test/threadline_phoenix_web/storybook_area_states_test.exs"
        status: pass
      - kind: e2e
        ref: "mix verify.example_browser operator-storybook-render.spec.ts operator-storybook.spec.ts -g sections/start_cleanup"
        status: pass
    human_judgment: false
  - id: D4
    description: "Export history and export details show their ready, preparing, failed, unavailable, expired, empty, loading, error and long cases"
    requirement: CAT-03
    verification:
      - kind: unit
        ref: "examples/threadline_phoenix/test/threadline_phoenix_web/storybook_area_states_test.exs"
        status: pass
      - kind: e2e
        ref: "mix verify.example_browser operator-storybook-render.spec.ts operator-storybook.spec.ts -g sections/(export_job|exports/)"
        status: pass
    human_judgment: false
  - id: D5
    description: "The Export unavailable header is a component with the same controls mounted and in preview"
    requirement: CAT-03
    verification:
      - kind: unit
        ref: "test/threadline/operator_surface/static_preview_controls_test.exs"
        status: pass
      - kind: integration
        ref: "test/threadline/operator_surface/live/export_status_live_test.exs"
        status: pass
    human_judgment: false
duration: 40min
completed: 2027-01-01
status: complete
---

# Phase 275 Plan 02: Audit cleanup and Exports area stories Summary

**The Audit cleanup and Exports areas now show their normal, empty, loading, error and long cases in Storybook, including each way a cleanup or an export can fail, and every cleanup record drawn is one the library can write.**

## Performance

- **Duration:** about 40 minutes of active work
- **Started:** 2027-01-01T03:23Z
- **Completed:** 2027-01-01T04:00Z
- **Tasks:** 3 of 3
- **Files:** 16 changed (3 new) in the task commits

## Accomplishments

- Cleanup history draws completed, queued, running, each of the four failure causes, the 40-row limit and a long ID.
- A new Audit cleanup page story draws all three cleanup modes, saved results, no cleanups, loading, both load errors and long values.
- A new Start a cleanup story draws the estimate in each of its states.
- A new Export details story, and empty, loading, long and no-identifiable-user states for export history.
- All seven `RetentionHistoryLive` and `ExportStatusLive` pending lines are gone; five areas remain pending.

## Task Commits

1. **Task 1: Cleanup history and the Audit cleanup page** - `1557ab1bd` (feat)
2. **Task 2: Start a cleanup and its estimate** - `e06d986a0` (feat)
3. **Task 3: Export history and export details** - `9a5c94502` (feat)

## Decisions Made

- States drawn beyond the plan's list: Audit cleanup with saved results and with results that cannot be loaded; the confirmation estimate and a refused start; an expired export.
- The refused-start message is a literal copied from the LiveView, so it can drift from it. Only one of the refusal messages is drawn.
- The other decisions are in the frontmatter.

## Deviations from Plan

None that changed behaviour or scope beyond the added states above. `storybook_stories_test.exs` and `operator-storybook.spec.ts` are listed in the plan and needed no change. The now-unused `pending/4` helper in the coverage manifest was removed so the example app compiles without warnings.

## Issues Encountered

- A value I expected in full is cut in the middle by the export pages, so the case table asserts the cut form.
- My temporary capture script first measured pages too short and left the last states of two pages unseen. I captured those two states again as elements and looked at them. The script is not in the repository.
- One wait loop of my own matched its own command line and could not end; I stopped it by its process id. The test run it watched was not affected.

## Checks Run

- Red first: Task 1, 4 failures in 20 tests; Task 2, 2 failures in 15; Task 3, the preview-parity case failed (1 of 20) and the case table failed (1 of 15).
- Four Storybook test files: 109 tests, 0 failures.
- Example app `mix test`: 311 tests, 0 failures.
- `test/threadline/operator_surface`: 2168 tests, 0 failures.
- Formatter topology, the two repository hygiene, browser journey evidence and release artifact contract tests: 115 tests, 0 failures.
- Format check and `mix compile --warnings-as-errors` (test env), root and example app: clean.
- `mix credo --strict` on the three changed library and library-test files: no issues.
- Browser, desktop and phone: `sections/(cleanup_history|audit_cleanup)` 6 passed; `sections/start_cleanup` 3 passed; `sections/(export_job|exports/)` 27 passed.

## Not Verified

- The full browser lane and its screenshot baselines were not run; only the filtered runs above. No baseline changed.
- The full root `mix test`, `mix ci.all`, Credo over the whole repository and Dialyzer were not run.
- Nothing ran in CI, so the 320px fit is checked on macOS fonts only.
- The mounted export details page was not driven by hand in a browser; the header move is covered by the library tests.
- No screen reader was used.
- Captures looked at: both themes at 320px and 1280px for the three new pages. For changed pages: export history at 1280px in both themes (320px captured, not viewed), the export error page at 320px in both themes and 1280px light, and cleanup history at 320px dark and 1280px light plus its long-ID state in all four.

## Deferred

Logged in `deferred-items.md`, all library behaviour or copy that was left as it is:

- The mounted Exports page never shows its loading text.
- Start a cleanup and export errors use "prune", "retention", "preview" and "actor".
- Long values wrap mid-value in the cleanup history table at desktop width.
- The cleanup history error says "Refresh to check the saved results."

## Known Stubs

None.

## User Setup Required

None.

## Next Phase Readiness

275-03 can add rows to the same table. The five pending lines left are for later plans. CAT-03 stays open in REQUIREMENTS.md until 275-03 and 275-04 finish.

---
*Phase: 275-pattern-and-area-stories*
*Completed: 2027-01-01*

## Self-Check: PASSED

The three new story files and the three task commits are present, and `uat classify-coverage` reads the coverage block with no errors.
