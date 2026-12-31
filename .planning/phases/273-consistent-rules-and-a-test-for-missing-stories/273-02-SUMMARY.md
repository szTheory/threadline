---
phase: 273-consistent-rules-and-a-test-for-missing-stories
plan: 02
subsystem: health
tags: [triggers, coverage, findings, redaction]

requires:
  - phase: 272-coverage-gaps-lead-to-their-fix
    provides: CaptureSetup holds and by-hand reasons, and the Coverage row sentences for them
provides:
  - "Threadline.Health.CaptureDecision (hidden): the one place the page and finding messages ask whether a command may be shown"
  - "Finding messages that offer mix threadline.gen.triggers only where the table's Coverage row does"
affects: [273-03, 273-04]

actuals:
  tokens: 101000
  basis: touched
  tasks: 3
  commits: 2
commits: 2
plan_head_before: 835e9195e02f45fcf7a0d36b45b6ffa8c14b24d4
plan_head_after: cb893eff298cb39d1b957ff29843b25cf56d075e

tech-stack:
  added: []
  patterns:
    - "Sentences are lists of parts ({:code, value}), rendered as markup by the page and joined as text by messages"
    - "A test derives the hold and by-hand kinds from CaptureSetup's types, so a new kind needs a message case"

key-files:
  created:
    - lib/threadline/health/capture_decision.ex
    - test/threadline/health/finding_message_holds_test.exs
  modified:
    - lib/threadline/health/finding_fix.ex
    - lib/threadline/health/trigger_findings.ex
    - lib/threadline/health/key_drift_findings.ex
    - lib/threadline/health/verdict.ex
    - lib/threadline/operator_surface/coverage/by_hand.ex
    - lib/threadline/operator_surface/coverage/remediation.ex
    - test/threadline/health/trigger_findings_test.exs
    - test/threadline/health/verdict_test.exs
    - test/partition_weights.txt
    - test/partition_weights_latest.txt
    - test/partition_weights_min.txt
    - CHANGELOG.md

key-decisions:
  - "Where the page holds the command, the message says the page's sentence; by-hand messages may add one command-line sentence after it"
  - "A missing primary_key: index gets the index statements and no command, as before that index no migration would run"
  - "A warning on a Not covered partition points at the table above, as its row does"

patterns-established:
  - "Finding builders take one catalog context; a nil context (Storybook fixtures) keeps the name-only wording"

requirements-completed: [COV-05]

coverage:
  - id: D1
    description: "No finding message offers a gen.triggers command for any of the nine hold kinds, an expression key or a doubled shared member; it says the row's sentence"
    requirement: "COV-05"
    verification:
      - kind: integration
        ref: "test/threadline/health/finding_message_holds_test.exs#no command while <kind> holds it, as on the row"
        status: pass
    human_judgment: false
  - id: D2
    description: "No finding message offers a command for any of the five by-hand reasons, including a disabled trigger on a by-hand row"
    requirement: "COV-05"
    verification:
      - kind: integration
        ref: "test/threadline/health/finding_message_holds_test.exs#no command where <kind> leaves it to hand, as on the row"
        status: pass
    human_judgment: false
  - id: D3
    description: "A command that is offered carries the row's preconditions, replication cover, index statements and --except-columns reminder"
    requirement: "COV-05"
    verification:
      - kind: integration
        ref: "test/threadline/health/finding_message_holds_test.exs; test/threadline/health/trigger_findings_test.exs"
        status: pass
    human_judgment: false
  - id: D4
    description: "The Coverage page shows the same text and fixes as before the decision moved"
    requirement: "COV-05"
    verification:
      - kind: integration
        ref: "DB_PORT=5433 mix test test/threadline/operator_surface/coverage/ (547 tests, 0 failures, no scenario edited)"
        status: pass
      - kind: integration
        ref: "test/threadline/operator_surface/live/coverage_live_test.exs and coverage_fix_loop_test.exs"
        status: pass
    human_judgment: false

duration: 23min
completed: 2026-12-31
status: complete
---

# Phase 273 Plan 02: Command-line messages follow the page Summary

**Health finding messages now ask the same module as the Coverage page before offering `mix threadline.gen.triggers`, so no message tells an operator to drop before-values, store a hidden value or run a migration that would stop.**

## Performance

- **Duration:** about 23 min, 5 of them the fix matrix
- **Started:** 2026-12-31T06:40:47Z
- **Completed:** 2026-12-31T07:03:42Z
- **Tasks:** 3
- **Task commits:** 2

## Accomplishments

- `Threadline.Health.CaptureDecision` now holds the needs and fact computation, the hold and by-hand sentences, and the "may a command be shown" answer. `health` code refers to nothing under `operator_surface`; the page's rendered text is unchanged.
- Every message that offered a command goes through it, over the same set of tables the page's command would cover.
- A sweep of all 533 fix-matrix setups (980 messages, 157 commands in them) found no message offering a command its row does not. It was a throwaway script, not committed; plan 03 builds the executing version.
- Both halves of the new test were shown to fail: with holds switched off, 11 of 24 tests fail; with by-hand switched off, 6 fail. The kind guard fails when one case is removed. All three temporary edits were reverted.

## Message sites changed

| Site | Change |
|------|--------|
| `KeyDriftFindings` legacy warning | holds and by-hand; on a Not covered partition it points at the table above |
| `KeyDriftFindings` pk_drift | holds, by-hand, preconditions, reminder |
| `KeyDriftFindings` override with no index | never a command; index statements, or what to correct |
| `TriggerFindings` incomplete | holds and by-hand |
| `TriggerFindings` duplicate without statements | holds; the command now includes tables sharing the function |
| `TriggerFindings` disabled | on a by-hand row, the row's sentence instead of `ENABLE` (`details` unchanged) |
| `TriggerFindings` inherited duplicate | by-hand sentence as the row says it |
| `TriggerFindings` shared function | holds per row, preconditions, replication cover, reminder |
| Legacy key probe | unchanged: its message names a backfill guide and no generator command |

## Existing tests edited

Plan expectation was that unheld exact strings pass unedited. They do, after fixture corrections; these are the edits.

Fixtures (`trigger_findings_test.exs`, the "mix command in a message" block):

- `trigger!` made insert-only triggers. The page calls those altered and fixed by hand, so they were held cases. They now have the shape `gen.triggers` writes (insert, update, delete), and the byte-for-byte legacy, drift and duplicate strings pass as they were. The insert-only behavior is covered by the `altered` case.
- `shared!` put its function outside the storage schema, which is also by-hand. It now lives in `threadline`, so the one byte-for-byte shared string changed in the function's schema name only.
- The shared-function test seeds `:trigger_capture` with the mask its function applies; without it the row holds the command as `unmasked`.

Assertions, each on a held fixture, now the row's sentences:

- shared function with a hand-added trigger (one sentence per table)
- hand trigger calling another function
- name a shell would misread, for the `odd-shared` table only
- two `"Fix: by hand."` assertions on altered triggers
- `verdict_test.exs`, the two-level `"Fix: by hand. Capture here overlaps"`

## Task Commits

1. **Task 1: One held message, from catalog to text** - `c8ad89d49` (fix)
2. **Task 2: Every message that offers a command** - `cb893eff2` (test)
3. **Task 3: Confirm the page did not move** - no file change to commit; its guard test is in `cb893eff2`

## Decisions Made

- The by-hand sentences carry one command-line addition where the row's wording alone leaves the reader without a step: "Replace it in your own migration." (altered) and " Keep it at one level." (levels). Plan 04 moves the second into the shared sentence; the addition here should then go.
- A message whose page sentence begins "Fix " is not prefixed with "Fix: ".

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] Override with no index still offered a command**
- **Found during:** Task 1
- **Issue:** the key-drift message for `:override_without_qualifying_index` offered the generator, whose migration stops on that guard
- **Fix:** it gives the index statements, or says what to correct in config
- **Files modified:** `lib/threadline/health/key_drift_findings.ex`
- **Commit:** `c8ad89d49`

**2. [Rule 1 - Bug] Duplicate and disabled messages disagreed with the row**
- **Found during:** Task 1
- **Issue:** a duplicate's command named only its own table even where the function was shared, and a disabled altered trigger was told to enable it
- **Fix:** both follow the row
- **Files modified:** `lib/threadline/health/trigger_findings.ex`
- **Commit:** `c8ad89d49`

### Other differences

- Task 1's routing already covered every builder, so Task 2's cases passed when written (apart from errors in the tests themselves). The mutation runs above stand in for a red run.
- One commit per task: Task 1's failing test was observed before the implementation but committed with it.
- `legacy_key_findings.ex` was not changed (see the table).

**Total deviations:** 2 auto-fixed (Rule 1).
**Impact on plan:** none on scope.

## Issues Encountered

None. No test timed out or needed a rerun for load.

## For plan 03

- The sweep's four disagreements are the safe direction: in "shared without indexes", the key-drift message gives the index statements while the page also offers the command with them.
- Messages still append a plain `DROP TRIGGER IF EXISTS`, where the page's migration step drops only if the kept trigger is in place. Unchanged here; the executing matrix should judge it.
- A Redaction drift hint outside this plan offers the generator without asking the holds. It is in `deferred-items.md`.

## Next Phase Readiness

`CaptureDecision.withheld/3` and `command_fix/4` are the places to change when plan 03 moves the drop choice and plan 04 tightens `redaction_hold`.

## User Setup Required

None.

## Self-Check: PASSED

- Both created files exist; commits `c8ad89d49` and `cb893eff2` are on the branch.
- `uat classify-coverage`: 4 deliverables, all covered by passing automated runs, no errors.
- Fix matrix 547 tests; health, Coverage page, coverage tasks, contract and doc tests; format, credo and compile with warnings as errors: all passed.
