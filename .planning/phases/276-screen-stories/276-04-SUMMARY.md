---
phase: 276-screen-stories
plan: 04
subsystem: ui
tags: [phoenix-storybook, phoenix-liveview, operator-surface, coverage, results, redaction, playwright, exunit]
requires:
  - phase: 276-screen-stories
    provides: "276-02 screen state table and checker; 276-03 Exports and Audit cleanup stories"
provides:
  - "Screen stories for every Coverage, Results and Redaction situation in the matrix"
  - "A screen state table that fails on a screen with no row and on a screen story no state lists"
  - "Per-story browser assertions for Exports, Audit cleanup and Start a cleanup that run"
  - "Transaction link and time helpers in TransactionLive.Helpers"
affects: [277, storybook-coverage, operator-surface]
actuals:
  tokens: 430440   # chars/4 over the diff and every tool result of this run, repeated reads included
  basis: touched
  tasks: 2
  commits: 6
commits: 6
plan_head_before: fdcfd330705d7458a18abe721d769f1ca25966cb
plan_head_after: c7540f337a4b5e40646d9caadecffee9b9c13b7f
tech-stack:
  added: []
  patterns:
    - "Each Coverage and Redaction summary total is checked against the rows its story draws"
    - "Per-story browser assertions sit in one table keyed by story, and a test fails on a key that is not a story"
key-files:
  created:
    - examples/threadline_phoenix/storybook/screens/evidence/saved_results.story.exs
    - examples/threadline_phoenix/storybook/screens/evidence/history.story.exs
    - examples/threadline_phoenix/storybook/screens/evidence/failed_cleanup.story.exs
    - examples/threadline_phoenix/storybook/screens/evidence/none_yet.story.exs
    - examples/threadline_phoenix/storybook/screens/evidence/invalid_link.story.exs
    - examples/threadline_phoenix/storybook/screens/redaction/table_not_in_database.story.exs
    - examples/threadline_phoenix/storybook/screens/redaction/long_names.story.exs
    - examples/threadline_phoenix/storybook/screens/redaction/not_turned_on.story.exs
  modified:
    - examples/threadline_phoenix/test/threadline_phoenix_web/storybook_screen_states_test.exs
    - examples/threadline_phoenix/test/support/storybook_screen_states.ex
    - examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts
    - examples/threadline_phoenix/e2e/tests/operator-route-states.spec.ts
    - lib/threadline/operator_surface/live/transaction_live.ex
    - lib/threadline/operator_surface/live/transaction_live/helpers.ex
    - test/threadline/operator_surface/live/coverage_live_test.exs
    - test/threadline/operator_surface/live/evidence_live_test.exs
    - test/threadline/operator_surface/live/policy_redaction_live_test.exs
    - .planning/phases/276-screen-stories/deferred-items.md
key-decisions:
  - "Home stays the only exempt screen. Its reason says it redirects and names the test that holds the redirect."
  - "The revived browser assertions were rewritten against the current stories, because their old words and story paths were stale."
  - "The Transaction link, return-path and time functions moved to TransactionLive.Helpers, so no file-length exception was added."
requirements-completed: [CAT-04]
coverage:
  - id: D1
    description: "Coverage, Results and Redaction stories show each situation in the matrix"
    requirement: CAT-04
    verification:
      - kind: integration
        ref: "examples/threadline_phoenix/test/threadline_phoenix_web/storybook_screen_states_test.exs"
        status: pass
      - kind: integration
        ref: "test/threadline/operator_surface/live/{coverage_live,evidence_live,policy_redaction_live}_test.exs"
        status: pass
      - kind: e2e
        ref: "DB_PORT=5433 mix verify.example_browser (no Storybook test failed)"
        status: pass
    human_judgment: false
  - id: D2
    description: "Every operator screen has a row, every screen story belongs to a state, and the manifest keeps only reasoned exemptions"
    requirement: CAT-04
    verification:
      - kind: integration
        ref: "examples/threadline_phoenix/test/threadline_phoenix_web/storybook_screen_states_test.exs#leave out no operator screen and no screen story"
        status: pass
      - kind: integration
        ref: "examples/threadline_phoenix/test/threadline_phoenix_web/storybook_coverage_test.exs#leaves no story for a later phase to write"
        status: pass
    human_judgment: false
  - id: D3
    description: "The per-story browser assertions for Exports, Audit cleanup and Start a cleanup run"
    requirement: CAT-04
    verification:
      - kind: e2e
        ref: "examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts#every per-story assertion names a story in the catalog"
        status: pass
      - kind: other
        ref: "Mutation check: a wrong export job count and a story key that does not exist each failed the run"
        status: pass
    human_judgment: false
  - id: D4
    description: "The mounted Exports page showing a support reader no read-only chip is recorded for Phase 277 (FLOW-03)"
    verification:
      - kind: other
        ref: "lib/threadline/operator_surface/live/export_status_live.ex render/1 passes no scoped to UI.Page.shell; entry in deferred-items.md"
        status: pass
    human_judgment: false
  - id: D5
    description: "transaction_live.ex is back under the 800-line limit with no exception"
    verification:
      - kind: unit
        ref: "test/threadline/source_size_contract_test.exs"
        status: pass
      - kind: integration
        ref: "DB_PORT=5433 mix ci.all"
        status: pass
    human_judgment: false
  - id: D6
    description: "The copy-feedback browser test waits for the Transaction page to join and no longer fails intermittently"
    verification:
      - kind: e2e
        ref: "mix verify.example_browser operator-route-states.spec.ts -g 'Copy feedback fits long URLs' --project=desktop-chromium --project=mobile-chromium --repeat-each=30"
        status: pass
    human_judgment: false
duration: 232min
completed: 2027-01-01
status: complete
---

# Phase 276 Plan 04: Coverage, Results and Redaction Screen Stories Summary

**Every operator screen now has a Storybook story for each situation in the matrix, and a test fails when a screen or a screen story is left out of the table.**

## Performance

- **Duration:** 3 hours 52 minutes, most of it gate runs
- **Started:** 2027-01-01T12:41:01Z
- **Completed:** 2027-01-01
- **Tasks:** 2 of 2

## Accomplishments

- 8 new stories, 5 for Results and 3 for Redaction. The Coverage stories already covered its 17 situations.
- The screen state table has rows for Coverage, Results and Redaction, and fails on a screen with no row or a screen story in no state.
- The per-story browser assertions for Exports, Audit cleanup and Start a cleanup now run. They had been inside a branch no story reached.
- The Exports support-reader gap is recorded for Phase 277 (FLOW-03). It was confirmed in `ExportStatusLive.render/1`.
- `transaction_live.ex` is under the 800-line limit again.
- One intermittent browser test now waits for its page.

## Task Commits

1. **Task 1: Coverage, Results and Redaction** - `4bfa8271e` (feat)
2. **Task 2: Completeness and deferred list** - `971938ac7` (test)
3. **Extra: run the per-story browser assertions** - `bc45c7615`, `16e20b9da` (test)
4. **Gate fix: Transaction file length** - `412f48c86` (refactor)
5. **Gate fix: intermittent copy test** - `c7540f337` (test)

The failing-first run was made in the working tree and is not a separate commit: the new rows failed on unknown test names and unproven words before the tests and stories were written.

## Phase Gate

Both apps compiled with `--force --warnings-as-errors` in dev and test before each `ci.all` run.

| Check | Result |
| ----- | ------ |
| `DB_PORT=5433 mix ci.all`, first run | exit 2: one failure, `source_size_contract_test.exs` (829-line `transaction_live.ex`) |
| `DB_PORT=5433 mix ci.all`, after `412f48c86` | exit 0 |
| Root suite inside it | 4956 tests and 32 properties, 0 failures, 3 excluded |
| Example app suite inside it (`mix test`) | 351 tests, 0 failures |
| Dialyzer, and the live slice | passed; 17 tests, 0 failures |
| CI browser lane inside it | 1286 passed, 71 skipped, 1 flaky (the copy test) |
| Whole `DB_PORT=5433 mix verify.example_browser`, before `c7540f337` | 1287 passed, 76 skipped, 9 failed: 8 known image comparisons and the copy test |
| Copy test after `c7540f337`, 30 runs on each of two projects | 60 passed (before: 4 of 20 failed) |
| Render spec time (limit 4 minutes) | 117 s: its 234 test durations with one worker |
| `mix format --check-formatted`, root and example app | passed |
| `mix credo --strict`, root | no issues |
| Screenshot baselines | no file under a `*-snapshots` directory changed |

The 8 image comparisons are `operator-screenshot-regression.spec.ts` dense Timeline, row-history drawer, Exports readiness and Retention safety, each on desktop and mobile.

`mix credo --strict` does not run in the example app: it has no Credo dependency, and the root Credo configuration does not include `examples/`.

## Decisions Made

See `key-decisions` in the frontmatter.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 3 - Blocking] `transaction_live.ex` was over the file-length limit**
- **Found during:** the phase gate
- **Issue:** 276-02 (`103cadccc`) took the file from 785 to 829 lines. `origin/main` has 785. The earlier plans ran selected test paths, which did not include this contract.
- **Fix:** link, return-path and time formatting functions moved unchanged to `TransactionLive.Helpers`. The file is 725 lines. No exception was added and no test was changed.
- **Commit:** `412f48c86`

**2. [Rule 1 - Bug] Per-story browser assertions never ran**
- **Issue:** the Exports, export section and Audit cleanup cases sat inside the `groups/` branch of `operator-storybook.spec.ts`. Their words and story paths had gone stale, for example the denied Exports sentence.
- **Fix:** a table keyed by story, called outside every branch, with a test that every key is a story. One unreachable `actions_display_page` case was removed; its own standalone test asserts the same things.
- **Commits:** `bc45c7615`, `16e20b9da` (the new test needed an inventory owner, so the two fixtures were regenerated)

**3. [Rule 3 - Blocking] A browser test raced the page join**
- **Found during:** the phase gate
- **Issue:** "Copy feedback fits long URLs and redacted values stay non-copyable" pressed a copy button on the Transaction page before it had joined. The first patch then removed the toast. A trace showed the toast added, then removed about 15 ms later by the initial join. It is not from this phase: the toast script and the transaction link are unchanged from `origin/main`.
- **Fix:** the test waits for the new URL and `phx-connected`. No assertion changed.
- **Commit:** `c7540f337`

### Other differences from the plan text

- No existing story needed a change and no Coverage story was added.
- A test compares each Coverage and Redaction summary total with the rows its story draws.
- The Redaction fixtures gained `:absent_table` for the "Table isn't in the database" story.
- `coverage_preview.ex`, `evidence_preview.ex`, `evidence_fixtures.ex` and `storybook_stories_test.exs` needed no change.

## What was not verified

- `mix ci.all` and the whole browser lane were not rerun after `c7540f337`, which changes only that one browser test. The test was run 60 times alone, and the operator evidence contract and the repository hygiene check passed.
- The copy race was not reproduced on an `origin/main` checkout. The conclusion rests on the trace and on the unchanged toast script and link.
- The 8 image comparisons fail on the known four cases. Their pixel differences were not compared with a run of `origin/main`.
- The light browser lane (`mix verify.example_browser_light`) was not run.
- Only the 8 new stories' captures were looked at, in both themes at 1280 and 320 wide. Existing Coverage, Results and Redaction stories were held to their state words and summary counts, not compared element by element with the mounted page.
- The missing read-only chip on Exports was confirmed by reading `render/1`; no test asserts it.

## Issues Encountered

- The intermittent copy test passed on retry in both `ci.all` runs, so it never failed the gate. The whole lane has no retry, where it showed as a ninth failure.
- A first attempt at that fix, choosing the button inside the Transaction summary, still failed 6 of 50 runs and was discarded.

## User Setup Required

None.

## Next Phase Readiness

The four plans of Phase 276 are done. `deferred-items.md` holds the entries for Phase 277 (FLOW-03): the three scoped-reader absence claims and the Exports page.

## Self-Check: PASSED

- The 18 created and modified files listed above exist.
- `bc45c7615`, `16e20b9da`, `4bfa8271e`, `971938ac7`, `412f48c86` and `c7540f337` are ancestors of HEAD.
- `uat.classify-coverage`: 6 deliverables, all covered by passing automated checks, no errors.
