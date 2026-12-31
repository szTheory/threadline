---
phase: 273-consistent-rules-and-a-test-for-missing-stories
plan: 07
subsystem: ui
tags: [storybook, demo-seed, fixtures, css-tokens, vendored-assets]

requires:
  - phase: 273-01
    provides: "The render check that opens every story"
  - phase: 273-05
    provides: "Results wording in the stories and demo this plan changes"
provides:
  - "Storybook fixtures and demo records with only the statuses and field combinations the library writes, held by tests over both"
  - "A 24px subtitle token that sizes the saved-result title"
  - "The example app serving the LiveView client of its locked dependency, held by a byte-equality test"
affects: [273-08, 273-09, 276]

actuals:
  tokens: 193000
  basis: touched
  tasks: 3
  commits: 4
commits: 4
plan_head_before: 8bdcc5a162f09015d746a82694dc06612df16099
plan_head_after: 29d7c318bd03b9179c95c26b9d9122fc919ada69

tech-stack:
  added: []
  patterns:
    - "One test-support module holds the field rules; the fixture test and the seed test both call it"
    - "A vendored browser asset is compared byte for byte with the file the locked dependency ships"

key-files:
  created:
    - examples/threadline_phoenix/test/support/record_coherence.ex
    - examples/threadline_phoenix/test/threadline_phoenix_web/storybook_fixture_coherence_test.exs
    - examples/threadline_phoenix/test/threadline_phoenix/demo_seed_coherence_test.exs
    - examples/threadline_phoenix/test/threadline_phoenix_web/vendored_assets_test.exs
  modified:
    - examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/fixtures.ex
    - examples/threadline_phoenix/lib/threadline_phoenix/demo/seed/retention_runs.ex
    - examples/threadline_phoenix/lib/threadline_phoenix/demo/seed/retention_tail.ex
    - examples/threadline_phoenix/lib/threadline_phoenix/demo/seed/exports.ex
    - examples/threadline_phoenix/priv/static/assets/phoenix_live_view.esm.js
    - examples/threadline_phoenix/WALKTHROUGH.md
    - lib/threadline/operator_surface/style/01_tokens.css
    - lib/threadline/operator_surface/style/08b_feedback_motion.css
    - test/fixtures/style/operator_surface.css
    - CHANGELOG.md

key-decisions:
  - "The demo seeds no queued or running cleanup. D-06 said to rename pending to queued, but a queued run disables starting a cleanup and nothing in the demo would finish it"
  - "D-07 applied as written: demo result records read completed. The maintainer may overturn it"
  - "The subtitle token is 24px at every width; no media query restyles the title"

patterns-established:
  - "Fixture and seed records are checked against what the library writers set, not only against the status list"

requirements-completed: [SWP-03, SWP-04]

coverage:
  - id: D1
    description: "Storybook fixtures and demo data show only statuses the library writes, and each record's fields agree with its status"
    requirement: "SWP-03"
    verification:
      - kind: unit
        ref: "examples/threadline_phoenix/test/threadline_phoenix_web/storybook_fixture_coherence_test.exs"
        status: pass
      - kind: unit
        ref: "examples/threadline_phoenix/test/threadline_phoenix/demo_seed_coherence_test.exs"
        status: pass
      - kind: e2e
        ref: "mix verify.example_browser operator-features.spec.ts -g 'retention history shows the full run lifecycle'"
        status: pass
    human_judgment: false
  - id: D2
    description: "The saved-result identifier title is 24px from --tl-font-size-subtitle and wraps"
    requirement: "SWP-04"
    verification:
      - kind: unit
        ref: "test/threadline/operator_surface/style_contract_test.exs"
        status: pass
      - kind: unit
        ref: "test/threadline/operator_surface/style_byte_lock_test.exs"
        status: pass
    human_judgment: false
  - id: D3
    description: "The example app serves the same LiveView JavaScript as its locked dependency"
    verification:
      - kind: unit
        ref: "examples/threadline_phoenix/test/threadline_phoenix_web/vendored_assets_test.exs"
        status: pass
    human_judgment: false
  - id: D4
    description: "The unused test helper is gone and the composite-key as_of test reads the database clock"
    verification:
      - kind: unit
        ref: "test/threadline/operator_surface/live/evidence_live_test.exs"
        status: pass
      - kind: unit
        ref: "test/threadline/query/row_key_composite_test.exs"
        status: pass
    human_judgment: false
  - id: D5
    description: "The environment-gated Coverage availability browser test matches the current page copy"
    verification:
      - kind: e2e
        ref: "THREADLINE_PHASE258_ENABLE_COVERAGE_AVAILABILITY=1 mix verify.example_browser operator-route-states.spec.ts --project=desktop-chromium"
        status: pass
    human_judgment: false

duration: 80min
completed: 2026-12-31
status: complete
---

# Phase 273 Plan 07: Believable Data, a Subtitle Token and Four Deferred Items Summary

**Stories and the demo now hold only records the library could have written, the saved-result title is a 24px token, and the four D-18 items are closed.**

## Decisions to confirm

1. **D-06 is not applied to the demo as written.** It said to rename the demo's `pending` cleanup to `queued`. I did that first and ran `operator-route-states.spec.ts -g "Retention confirmation focus and cancel preserve state"`: it failed on both browser projects, because a queued run disables Estimate and Start (`retention_history_live.ex`), and nothing in the demo finishes a seeded run. I removed the row instead. The demo cleanup history now has three rows. The queued state stays in the Storybook stories.
2. **D-07** is applied: demo result records that read `active` or `snapshot` now read `completed`.

## Performance

- **Duration:** about 80 minutes
- **Started:** 2026-12-31T12:46:29Z
- **Completed:** 2026-12-31
- **Tasks:** 3
- **Files modified:** 26

## Accomplishments

- A shared rules module checks every Storybook fixture record and the seeded database: status sets, start and end order, duration against the two times, the error code on a failed cleanup.
- `--tl-font-size-subtitle: 24px` sizes the saved-result title, down from 28px, with a CHANGELOG line and a regenerated style golden.
- The vendored LiveView client went from 1.1.33 to the locked 1.1.36.
- The other D-18 items: an unused helper removed, the composite-key `as_of` test reads the database clock, the environment-gated browser test expects the current heading and body.

## Task Commits

1. **Task 1: coherent fixtures and demo data** - `8ea437cf0` (fix)
2. **Task 2: saved-result title size** - `393766273` (fix)
3. **Task 3: four deferred items** - `9a4bb146f` (chore)
4. **Browser assertion that expected the removed demo row** - `29d7c318b` (test)

## Screens whose content changed (for plan 09 to capture)

| Screen | Change |
|--------|--------|
| Demo `/audit/policy/retention` | Three rows, no Queued row; the failed run shows 0 rows deleted |
| Demo `/audit/evidence` | Posture and coverage results read Completed; one history entry reads Queued |
| Saved result on `/audit/evidence` and its stories | Title is 24px |
| `screens/retention/partial` | Named "Cleanup queued"; deletion count 0, no cutoff |
| `sections/exports/many`, `screens/exports/preparing_and_failed`, `user_flows/operator_export_status` | One job fewer |

The demo change also alters what the retention screenshot comparisons see. They already failed before this plan, and no baseline was added or changed.

## Verification

All runs used the `threadline-273` Postgres on port 5433.

| Check | Result |
|-------|--------|
| `mix test` (root) | 32 properties, 4850 tests, 0 failures, 3 excluded |
| `mix verify.example` | 213 tests, 0 failures |
| `mix compile --warnings-as-errors`, `mix verify.format`, `mix verify.credo` | pass |
| `operator-storybook-render.spec.ts --project=mobile-chromium` | 148 passed |
| `operator-storybook.spec.ts` | 441 passed, 3 skipped |
| `operator-route-states.spec.ts` | 43 passed, 21 skipped |
| All specs but the two Storybook ones and the screenshot comparisons, in one run | 419 passed, 71 skipped, 8 failed (see Issues) |
| `operator-screenshot-regression.spec.ts`, before any change | 8 failed, the known set; not rerun afterwards |

The new tests were red before their changes (fixtures 3 and seed 3 failures, style 2, vendored asset 1). Each was committed with its change, one commit per task.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] The demo queued cleanup would have blocked the demo's own cleanup flow**
- **Found during:** Task 1
- **Fix:** removed the row instead of renaming it; added a seed test that forbids an unfinished run.
- **Files:** `demo/seed/retention_runs.ex`, `demo_seed_coherence_test.exs`
- **Commit:** `8ea437cf0`

**2. [Rule 1 - Bug] A browser test expected that row**
- **Found during:** the wider browser run after Task 3
- **Fix:** `operator-features.spec.ts` expects a Completed row where it expected a Queued one. The test keeps its title, which the source inventories anchor on. The no-queued-run property is asserted by the seed test, not in the browser.
- **Verification:** 8 of 8 repeats passed.
- **Commit:** `29d7c318b`

**3. [Rule 1 - Bug] Field combinations beyond D-08 that the library never writes**
- Failed exports lost `completed_at`, run durations now agree with their start and end, the failed demo run records 0 deletions, and the queued story run has no cutoff.
- **Commit:** `8ea437cf0`

**4. [Rule 3] Files outside the plan's list**
- The shared rules module, `demo/seed/exports.ex`, three browser specs, two export stories, one paragraph in `test/fixtures/style/README.md`.

---

**Total deviations:** 4 auto-fixed (3 bugs, 1 blocking). **Impact:** one locked decision (D-06) is met differently in the demo.

## Threat Model

- T-273-SC: no package added or bumped.
- T-273-16: the vendored file was copied from the locked Hex dependency, and a byte-equality test holds it.

No new network endpoint, auth path, file access or schema change.

## Issues Encountered

The wider browser run had 8 failures. Two were deviation 2. For the rest I ran the same tests on a copy of `8bdcc5a16`, the commit before this plan:

| Test | After, pass/fail | Before, pass/fail |
|------|------------------|-------------------|
| `ticket_replies row history shows redacted capture` (4 per project) | 3 / 5 | 4 / 4 |
| `admin investigation and governance surfaces` (4 per project) | 4 / 4 | 5 / 3 |
| `captures accessibility-tree evidence` (4 per project) | 6 / 2 | 6 / 2 |
| `keeps export and retention journeys readable` | fails | fails |

The Timeline copy-metadata test failed once in the wide run and passed alone on both projects. None of these is caused by this plan; they are in `deferred-items.md`. Because the reconnect test stops at the theme button, its cleanup steps were not exercised here.

## Limits

- Completed export fixtures still have no `expires_at`, and the demo's failed export carries a free sentence as its error (deferred).
- Demo cleanups have no origin or cutoff, like runs recorded before those were tracked.
- The vendored `phoenix.mjs` also trails its dependency; D-18 did not name it (deferred).
- Not run: Dialyzer, `mix ci.all`, the dependency audit, hosted CI.

## Known Stubs

None.

## User Setup Required

None.

## Self-Check: PASSED

Four created files and four task commits found; the coverage block classifies with no errors.
