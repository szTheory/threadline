---
phase: 276-screen-stories
plan: 03
subsystem: ui
tags: [phoenix-storybook, phoenix-liveview, operator-surface, exports, audit-cleanup, exunit]
requires:
  - phase: 276-screen-stories
    provides: "276-01 corrected screen copy; 276-02 screen state table and checker"
provides:
  - "Screen stories for every Exports, Audit cleanup and Start a cleanup situation in the matrix"
  - "ExportStatusLive.page and RetentionHistoryLive.Components.prune_modal, called by the mounted pages and by the story previews"
  - "Fixture checks for export expiry, saved results inside listed cleanups, and column limits"
affects: [276-04, storybook-coverage, operator-surface]
actuals:
  tokens: 126000
  basis: touched
  tasks: 2
  commits: 2
commits: 2
plan_head_before: b9d2951bc8b5a5ec6bf9c8f289f99cdf146e1e31
plan_head_after: b38e37f4b6f4edbf3a527f1e261100c52959b66e
tech-stack:
  added: []
  patterns:
    - "A confirmation dialog is drawn open in a screen preview through the same component, with its form inert"
    - "Fixtures shown together on one screen agree with each other, and a test holds it"
key-files:
  created:
    - examples/threadline_phoenix/storybook/screens/exports/
    - examples/threadline_phoenix/storybook/screens/retention/
    - examples/threadline_phoenix/storybook/screens/retention/start_cleanup/
  modified:
    - lib/threadline/operator_surface/live/export_status_live.ex
    - lib/threadline/operator_surface/live/retention_history_live.ex
    - lib/threadline/operator_surface/live/retention_history_live/components.ex
    - examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/fixtures.ex
    - examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/retention_preview.ex
    - examples/threadline_phoenix/priv/static/assets/css/storybook.css
    - examples/threadline_phoenix/test/threadline_phoenix_web/storybook_screen_states_test.exs
    - examples/threadline_phoenix/test/threadline_phoenix_web/storybook_fixture_coherence_test.exs
    - test/threadline/operator_surface/live/export_status_live_test.exs
    - test/threadline/operator_surface/live/retention_history_live_test.exs
key-decisions:
  - "prune_modal lives in RetentionHistoryLive.Components; the events, the canonical policy name and the comparison stay in the LiveView."
  - "The preview keeps the form's phx-submit and marks the form inert, so the source contract still finds one submit binding."
  - "The long cleanup fixture is a UUID run with the largest count the column holds and a long service account ID."
requirements-completed: []
coverage:
  - id: D1
    description: "Exports stories show each situation in the matrix, drawn by ExportStatusLive.page"
    requirement: CAT-04
    verification:
      - kind: integration
        ref: "examples/threadline_phoenix/test/threadline_phoenix_web/storybook_screen_states_test.exs"
        status: pass
      - kind: integration
        ref: "test/threadline/operator_surface/live/export_status_live_test.exs"
        status: pass
      - kind: integration
        ref: "test/threadline/operator_surface/static_preview_controls_test.exs"
        status: pass
      - kind: e2e
        ref: "mix verify.example_browser operator-storybook-render.spec.ts operator-storybook.spec.ts -g 'screens/exports|Export'"
        status: pass
    human_judgment: false
  - id: D2
    description: "Audit cleanup and Start a cleanup stories show each situation in the matrix, including the open confirmation and its name mismatch"
    requirement: CAT-04
    verification:
      - kind: integration
        ref: "examples/threadline_phoenix/test/threadline_phoenix_web/storybook_screen_states_test.exs"
        status: pass
      - kind: integration
        ref: "test/threadline/operator_surface/live/retention_history_live_test.exs"
        status: pass
      - kind: e2e
        ref: "mix verify.example_browser operator-storybook-render.spec.ts operator-storybook.spec.ts -g 'screens/retention|start_cleanup|Audit cleanup|Retention'"
        status: pass
    human_judgment: false
  - id: D3
    description: "Export and cleanup fixtures are records the library can write, and saved results match a listed cleanup"
    requirement: CAT-04
    verification:
      - kind: unit
        ref: "examples/threadline_phoenix/test/threadline_phoenix_web/storybook_fixture_coherence_test.exs"
        status: pass
    human_judgment: false
duration: 74min
completed: 2027-01-01
status: complete
---

# Phase 276 Plan 03: Exports and Audit Cleanup Screen Stories Summary

**Exports, Audit cleanup and Start a cleanup now have a Storybook story for each situation, drawn by the components the mounted pages use.**

## Performance

- **Duration:** 74 minutes
- **Tasks:** 2 of 2
- **Completed:** 2027-01-01

## Accomplishments

- 11 new Exports stories and 8 redrawn, 19 in all, each listed in the screen state table.
- 12 new Audit cleanup and Start a cleanup stories, 21 in all.
- The confirmation dialog is drawn open, with and without the name mismatch, on the screen and in the Start a cleanup section.
- Export fixtures are dated from today, so "Ready to download" is never past its expiry.
- Saved results on Audit cleanup now sit beside cleanups that were running at their recorded times.

## Task Commits

1. **Task 1: Exports** - `49fe533a1` (feat)
2. **Task 2: Audit cleanup and Start a cleanup** - `b38e37f4b` (feat)

The failing-first runs were made in the working tree and are not separate commits. The Exports run failed 3 of 29 tests (11 missing stories, no expiry on finished fixtures) before the stories were written.

## Test Results

- Example app `DB_PORT=5433 mix test`: 346 tests, 0 failures.
- `DB_PORT=5433 mix test test/threadline/operator_surface`: 2235 tests, 0 failures after Task 1; 2240, 0 failures after Task 2.
- Hygiene, release artifact, removed artifact, planning dependency, formatter and CI parity contracts on the committed code: 168 tests, 0 failures.
- Browser, Task 1 (`-g "screens/exports|Export"`, desktop and phone): 86 passed, 57 of them for the 19 Exports screen stories.
- Browser, Task 2 (the plan's filter plus `cleanup_history|audit_cleanup|stat_tile`, desktop and phone): 94 passed, 63 of them for the 21 Audit cleanup screen stories.
- The dialog styles changed after that run. The Start a cleanup stories and section were rerun with a temporary capture spec: 30 passed, and the dialog fits its preview with no inner scroll on desktop and phone.
- `mix compile --force --warnings-as-errors` (root, and the example app in dev and test), `mix verify.credo`, `mix verify.dialyzer` and both format checks: passed.
- No screenshot baseline changed.

## Decisions Made

See `key-decisions` in the frontmatter.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] The long cleanup fixture was a row the table cannot hold**
- **Found during:** Task 2
- **Issue:** its ID was not a UUID and its count, 9,999,999,999, is over the `integer` column, so no mounted test could prove the long state.
- **Fix:** UUID ID, count 2,147,483,647, and the long value moved to the service account that started it. A new coherence test holds both limits. Expected values were updated in `storybook_stories_test.exs`, `storybook_area_states_test.exs` and `operator-storybook.spec.ts`. The story is now named "Long IDs and large counts"; the screen shows no table names.
- **Commit:** `b38e37f4b`

**2. [Rule 3 - Blocking] The open dialog covered the whole Storybook window**
- **Found during:** Task 2
- **Fix:** rules in the example app's `storybook.css` keep it inside its screen preview.
- **Commit:** `b38e37f4b`

### Other differences from the plan text

- Mounted tests were added for states that had no literal proof. Assertions were added to three existing retention tests, one of them on the destructive path; none was removed or changed. One Exports test now binds `view` and gained a `refute`.
- `prune_modal` sits above `run_history` in `components.ex`, so the existing contract that nothing destructive follows the history table still holds.
- The Start a cleanup section keeps "The estimate in the confirmation" beside the new whole dialog, as the direct example of `retention_preview/1` that the coverage check needs.
- The saved results scene shows weekly cleanups, so its settings say "Every week".
- The operator inventory fixtures were regenerated.

## What was not verified

- Browser runs were filtered to these screens and the areas that share their fixtures; the whole browser lane, the light lane and `mix ci.all` were not run. The root `mix test` was run only for the paths listed above.
- No committed test asserts that the dialog stays inside its preview; the temporary spec that checked it was removed.
- Start a cleanup draws one refused start, "your request couldn't be recorded". The other refusal messages have no story of their own.
- The per-screen assertions for these screens in `operator-storybook.spec.ts` sit in a branch that never runs (logged in `deferred-items.md`). The generic catalog and phone checks did run.

## Issues Encountered

- With a long account ID, the desktop cleanup table wraps the ID mid-word and breaks 2147483647 across two lines. The mounted page does the same. It is layout only and was added to the deferred wrapping item.

## User Setup Required

None.

## Next Phase Readiness

276-04 can proceed. The three scoped-reader absence claims are recorded in `deferred-items.md` as assigned to Phase 277 (FLOW-03). CAT-04 stays open until Coverage, Results and Redaction are done.

## Self-Check: PASSED

- Commits `49fe533a1` and `b38e37f4b` are ancestors of HEAD.
- The Exports, Audit cleanup and Start a cleanup story files and the changed library files exist.
- `uat.classify-coverage`: 3 deliverables, all covered by passing automated checks.
