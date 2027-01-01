---
phase: 274-primitive-stories
plan: 03
subsystem: ui
tags: [phoenix-storybook, liveview, exunit, playwright, operator-surface]
requires:
  - phase: 274-primitive-stories
    provides: states test, registration path and stories from 274-01 and 274-02
  - phase: 273-storybook-coverage-gate
    provides: coverage test and pending-line manifest that these variations clear
provides:
  - "Variations for every declared variant of the shared primitives, defaults included"
  - "State rows for sizes, slots, nil cases and kinds that the coverage test cannot see"
  - "A check that no shared primitive or primitive variant stays pending"
affects: [275-pattern-stories, storybook-coverage]
actuals:
  tokens: 76000
  basis: touched
  tasks: 2
  commits: 5
commits: 5
plan_head_before: 372f8e6005cb89b32c1e377e0b2a4afb3a38dfc0
plan_head_after: ee84ae3a409a1c9b664d513b800c50e34476fb80
tech-stack:
  added: []
  patterns:
    - "A preview value that the product formats against the clock is asserted with the year condition written in the test"
key-files:
  created: []
  modified:
    - examples/threadline_phoenix/storybook/components/actions/button.story.exs
    - examples/threadline_phoenix/storybook/components/actions/link.story.exs
    - examples/threadline_phoenix/storybook/components/data/data_table.story.exs
    - examples/threadline_phoenix/storybook/components/data/stale_banner.story.exs
    - examples/threadline_phoenix/storybook/components/display/badge.story.exs
    - examples/threadline_phoenix/storybook/components/display/card.story.exs
    - examples/threadline_phoenix/storybook/components/display/ref.story.exs
    - examples/threadline_phoenix/storybook/components/display/stat_tile.story.exs
    - examples/threadline_phoenix/storybook/components/overlays/drawer.story.exs
    - examples/threadline_phoenix/storybook/components/page/detail_header.story.exs
    - examples/threadline_phoenix/storybook/components/page/page_header.story.exs
    - examples/threadline_phoenix/storybook/components/page/pager.story.exs
    - examples/threadline_phoenix/test/support/storybook_coverage_manifest.ex
    - examples/threadline_phoenix/test/threadline_phoenix_web/storybook_primitive_states_test.exs
    - examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs
    - examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts
key-decisions:
  - "The stat tile signal status is shown as it renders, with no new CSS (D-05); the missing style rule is a deferred item."
  - "error_summary already had variations with their own title, so only the state row was added and the story was not changed."
  - "Each declared default of a UI primitive must be drawn by a variation; the one exclusion is the page shell's fixed theme mode."
requirements-completed: [CAT-02]
coverage:
  - id: D1
    description: "Action, display and data stories show the missing variants, sizes, slots, nil cases and reference kinds"
    requirement: CAT-02
    verification:
      - kind: unit
        ref: "examples/threadline_phoenix/test/threadline_phoenix_web/storybook_primitive_states_test.exs"
        status: pass
      - kind: e2e
        ref: "mix verify.example_browser operator-storybook-render.spec.ts operator-storybook.spec.ts"
        status: pass
    human_judgment: false
  - id: D2
    description: "Page header, pager, detail header and drawer show the welcome heading, location trail, unknown total, untitled and unanimated states"
    requirement: CAT-02
    verification:
      - kind: unit
        ref: "examples/threadline_phoenix/test/threadline_phoenix_web/storybook_primitive_states_test.exs"
        status: pass
      - kind: e2e
        ref: "mix verify.example_browser operator-storybook-render.spec.ts operator-storybook.spec.ts"
        status: pass
    human_judgment: false
  - id: D3
    description: "No shared primitive is pending, declared defaults are drawn, and each state left out is listed with its reason (D-06)"
    requirement: CAT-02
    verification:
      - kind: unit
        ref: "examples/threadline_phoenix/test/threadline_phoenix_web/storybook_primitive_states_test.exs"
        status: pass
      - kind: unit
        ref: "examples/threadline_phoenix/test/threadline_phoenix_web/storybook_coverage_test.exs"
        status: pass
    human_judgment: false
  - id: D4
    description: "Phase 274 gate: the full local CI run is green"
    requirement: CAT-02
    verification:
      - kind: e2e
        ref: "DB_PORT=5433 mix ci.all"
        status: pass
    human_judgment: false
duration: 155min
completed: 2027-01-01
status: complete
---

# Phase 274 Plan 03: Remaining primitive states and the phase gate Summary

**Every shared primitive now has each declared variant and its hidden states on a Storybook page, nothing primitive is pending, and `mix ci.all` is green.**

## Performance

- **Duration:** about 155 min, of which the two `ci.all` runs took 115
- **Started:** 2026-12-31T23:05:09Z
- **Completed:** 2027-01-01
- **Tasks:** 2
- **Files modified:** 16, plus `deferred-items.md`

## Accomplishments

- Button, link, badge, card, stat tile, reference, stale banner and data table gained the listed variations.
- Page header, pager, detail header and drawer gained the listed variations.
- The states test holds a row for each, lists the D-06 exclusions with reasons, and fails if a shared primitive becomes pending or a declared default is no longer drawn.
- The coverage manifest has no `pending(274` line; `primitive_variants/0` is removed.

## Task Commits

1. **Task 1 (RED): action, display and data state rows** - `ef997c151` (test), 13 failures
2. **Task 1 (GREEN): action, display and data states** - `6dbbfca45` (feat)
3. **Task 2 (RED): page, form and overlay state rows** - `dbc3c1b18` (test), 6 failures
4. **Task 2 (GREEN): page and overlay states** - `c91825c15` (feat)
5. **Year-rollover fix found by the phase gate** - `ee84ae3a4` (fix)

The defaults check passed when first written, because Task 1 had already drawn every default. It was proven live by emptying its exclusion for one run: it then reported the shell's `theme_mode`.

## Verification

- `grep -c 'pending(274'` on the manifest: 0.
- States, coverage and stories tests: 140 tests, 0 failures (also rerun after the year rolled over).
- Both Storybook specs unfiltered, desktop and mobile, before the year rolled over: 627 passed, 3 skipped, 0 failed. The skips are by design (two need an evidence capture environment, one is desktop-only).
- Render spec time: 76 s of test time for 160 tests (mobile only, one worker), against the 4 minute limit.
- `DB_PORT=5433 mix ci.all`, run 1: exit 1, browser lane 1058 passed, 2 failed, 1 flaky, 71 skipped.
  - The 2 failures were this plan's (see Deviations 1).
  - The flaky case was `operator-route-states.spec.ts` "Copy feedback fits long URLs and redacted values stay non-copyable": the toast was empty on the first try and passed on retry. This plan changed no route or library code; it did not recur in run 2.
- `DB_PORT=5433 mix ci.all`, run 2: exit 0. 4874 tests and 32 properties, 0 failures, 3 excluded; 289 tests and 17 tests, 0 failures; Dialyzer 0 errors; browser lane 1061 passed, 71 skipped, 0 flaky.
- No file under `lib/`, `priv/` or a `*-snapshots` directory changed.
- Full-height captures of eleven of the twelve edited story pages (all but the drawer) were taken at 320 and 1280px in both themes; one or two of each page's four were looked at. No layout or theme defect was found.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] The stat tile date check broke at midnight UTC**
- **Found during:** phase gate, `ci.all` run 1, which crossed into 2027
- **Issue:** The new `signal` expectation was "Last completed May 27, 12:00 PM UTC". The product adds the year to a date outside the current year, so the preview then read "May 27, 2026, ...".
- **Fix:** The expectation states the year condition, as `7476971d3` does for the earlier date checks.
- **Files modified:** `e2e/tests/operator-storybook.spec.ts`
- **Commit:** `ee84ae3a4`

**2. [Rule 1 - Bug] Two wrong strings on the Detail Header page**
- **Found during:** Task 2 visual check
- **Issue:** The first label said "its required title", which the new untitled state disproves, and the introduction read "request or job IDentify".
- **Fix:** The label is now "Title alone" and the sentence reads "request or job ID identify".
- **Commit:** `c91825c15`

### Differences from the plan text

- `error_summary` already had two variations with their own title, so no variation was added. The state row holds both forms.
- The pager's new variation uses the id `actor_single_page`, which the stories test already allowed as optional; it is now required.
- D-02 states beyond the listed ones: a reference with a short label, a stat tile with a linked number, and the check on declared defaults.

A temporary capture spec was placed in `e2e/tests` for the visual check, run through `mix verify.example_browser`, and deleted without being committed.

## Issues Encountered

None beyond the items above.

## Known Stubs

None. The count of cleanups without a deletion count on the stat tile page is an illustrative value, and the page says so.

## Not Verified

- The Copy button on the ten new block references is shown but never pressed in the browser. The browser checks their label and opens the shortened values; the unit row checks the value each button carries.
- That the drawer's `:immediate` motion draws no animation: the browser runs with reduced motion, so it cannot tell the two motions apart. The checks cover the attribute and that the drawer opens, takes focus and closes.
- The open drawer was not looked at by eye for the new variation.
- The image comparisons that `CI=true` leaves out of `ci.all` were not run. No operator CSS or library code changed.
- Older stories outside this plan's list were not re-audited for missing slot or nil states beyond what the omission test and the new rows cover.

## Next Phase Readiness

CAT-02 is complete. Phase 275 (patterns and areas) owns the remaining `pending(275` lines. Open items for a later pass are in `deferred-items.md`.

## Self-Check: PASSED

The five task commits are reachable from HEAD, every changed file exists, and the coverage block classifies with no errors.
