---
phase: 273-consistent-rules-and-a-test-for-missing-stories
plan: 03
subsystem: health
tags: [triggers, coverage, findings, test-matrix]

requires:
  - phase: 273-02
    provides: "CaptureDecision, the one place the page and finding messages ask whether a command may be shown"
provides:
  - "Finding messages that remove every other trigger the Coverage row's migration removes"
  - "CoverageFixMessages: the fix matrix's message path, one test per trigger setup"
affects: [273-04]

actuals:
  tokens: 84000
  basis: touched
  tasks: 3
  commits: 4
commits: 4
plan_head_before: 4e5bcf177eec5c96ceb02b26617375e692575e55
plan_head_after: 6a86ff2c0bb025e3d597a8d42560923824728454

tech-stack:
  added: []
  patterns:
    - "A message's migration statement is the page's guarded statement on one line (FixSQL.one_line)"
    - "A test with many cases holds a floor on what it executed, checked in setup_all's on_exit"

key-files:
  created:
    - test/support/coverage_fix_messages.ex
    - test/threadline/operator_surface/coverage/fix_matrix_messages_test.exs
  modified:
    - lib/threadline/health/capture_decision.ex
    - lib/threadline/health/finding_fix.ex
    - lib/threadline/health/fix_sql.ex
    - lib/threadline/health/trigger_findings.ex
    - lib/threadline/health/verdict.ex
    - lib/threadline/operator_surface/coverage/remediation.ex
    - test/support/coverage_fix_matrix.ex
    - test/threadline/health/finding_message_holds_test.exs
    - test/threadline/health/trigger_findings_test.exs
    - test/partition_weights.txt
    - test/partition_weights_latest.txt
    - test/partition_weights_min.txt
    - guides/domain-reference.md
    - CHANGELOG.md

key-decisions:
  - "Statements a message adds to a migration are the page's guarded removals, not a plain DROP; SQL a message gives to run by hand keeps the plain DROP"
  - "A switched-off trigger beside another says the duplicate finding's fix; where every trigger is off and there is nothing to run, only the first by name says to turn it on, the one the page turns on"
  - "The message runner also fails a table that still records twice after a message turns on or regenerates its capture, which the matrix judge alone allows"

patterns-established:
  - "The choice of which triggers to remove lives in CaptureDecision (other_triggers, removals, other_removals)"

requirements-completed: [COV-05]

coverage:
  - id: D1
    description: "Every command and SQL any finding message gives, run alone as written over every matrix setup, leaves no table recorded less or twice, stores no hidden value (W-d allowance aside) and runs without the hand-made changes"
    requirement: "COV-05"
    verification:
      - kind: integration
        ref: "test/threadline/operator_surface/coverage/fix_matrix_messages_test.exs (533 setups)"
        status: pass
    human_judgment: false
  - id: D2
    description: "A key, legacy, incomplete or switched-off message beside a second hand-added trigger names its removal, as the row does"
    requirement: "COV-05"
    verification:
      - kind: integration
        ref: "test/threadline/health/finding_message_holds_test.exs#removes the trigger added beside capture"
        status: pass
      - kind: integration
        ref: "test/threadline/health/finding_message_holds_test.exs#a disabled trigger beside a second one is turned on and the second removed"
        status: pass
    human_judgment: false
  - id: D3
    description: "With every trigger off and the command held, only the first message by name turns its trigger on"
    requirement: "COV-05"
    verification:
      - kind: integration
        ref: "test/threadline/health/finding_message_holds_test.exs#with every trigger off and the command held, only the first is turned on"
        status: pass
    human_judgment: false
  - id: D4
    description: "The message matrix cannot pass by running nothing"
    requirement: "COV-05"
    verification:
      - kind: integration
        ref: "test/threadline/operator_surface/coverage/fix_matrix_messages_test.exs setup_all floors (90 commands, 300 SQL, every code); with the command floor raised to 1000 the run failed"
        status: pass
    human_judgment: false
  - id: D5
    description: "The CI test partitions stay inside their budget with the new file"
    verification:
      - kind: integration
        ref: "DB_PORT=5433 mix verify.test_partitioned"
        status: pass
      - kind: integration
        ref: "test/threadline/ci_topology_contract_test.exs"
        status: pass
    human_judgment: false

duration: 47min
completed: 2026-12-31
status: complete
---

# Phase 273 Plan 03: Finding messages proven by running them Summary

**The fix matrix now runs what every health finding message says to do, and no message followed alone leaves a table recording a change twice beside a hand-added trigger.**

## Performance

- **Duration:** about 47 min, most of it test runs
- **Started:** 2026-12-31T07:08:15Z
- **Completed:** 2026-12-31T07:54:00Z
- **Tasks:** 3
- **Task commits:** 4 (one extra fix)

## Accomplishments

- `Threadline.Test.CoverageFixMessages` reads each message for its command, the statements to add to `def up`, or the SQL to run, does it on a fresh build, and judges it with the matrix judge. A command or SQL it cannot read fails the test.
- Messages and the Coverage page now take the triggers to remove from one place in `CaptureDecision`. The page's text is unchanged; its 533-setup matrix passed with no scenario or allowance edited.
- Statements that go into a migration are the guarded `DO` blocks the page writes, on one line.

## Violations before the fix

First run over every setup, before any library change: 50 of 533 setups failed.

| Message code | Setups | What happened |
|---|---|---|
| `capture_trigger_disabled` | 29 | `ENABLE` turned a trigger on beside a hand-added one (ordinary or replica writes twice) |
| `pk_drift` | 21 | the regenerated trigger recorded beside the hand-added one; 6 of these setups were the runner's (next paragraph) |
| `capture_trigger_incomplete` | 4 | the command dropped the old-name trigger only |
| `legacy_trigger_no_pk_args` | 3 | the hand-added trigger stayed |

A setup can appear under two codes. No message stored a hidden value outside the existing allowance, and no migration failed on the database without the hand-made changes. The judged migration plain `DROP TRIGGER IF EXISTS` (noted by 273-02) caused no violation in the matrix; it was replaced anyway, because it would also drop the only recorder on a database where the kept trigger is off.

Six of the `pk_drift` setups failed because the command stops with "has no primary key". Their messages say "Declare one with: ..." before the command, so the runner now treats that as a step to take first and does not run the command.

## Executed counts

Final code, 533 setups, 980 messages:

- 99 generator commands run: `pk_drift` 47, `legacy_trigger_no_pk_args` 46, `shared_capture_function` 32, `capture_trigger_incomplete` 8, `duplicate_capture_trigger` 6, `capture_trigger_disabled` 3 (a command shared by several messages is run once and counted for each code)
- 334 lots of SQL run
- 18 messages name a step to take first and were not followed

Floors in the test: 90 commands, 300 lots of SQL, each of the six codes at least once.

## Partition seconds

`DB_PORT=5433 mix verify.test_partitioned` on a fresh database, on a loaded 18-core machine (load 5 to 10). Both runs: 4798 tests, 0 failures, exit 0.

| Partition | Final code (`6a86ff2c0`) | Before the last fix (`815197739`) |
|---|---|---|
| 1 | 216 s, 951 tests | 243 s, 951 tests |
| 2 | 164 s, 851 tests | 157 s, 784 tests |
| 3 | 164 s, 1259 tests | 156 s, 1326 tests |
| 4 | 190 s, 1737 tests | 190 s, 1737 tests |

No partition came near the 400 s stop line. The new file took 93 s alone and 131 to 134 s inside the partitioned runs, so it stays one file, weighted 92000. Both runs warn that the max/min ratio is over 1.15 (1.56, then 1.32): the page matrix file alone is about 214 s of partition 1.

## Existing tests edited

Two exact strings in `trigger_findings_test.exs` pinned a plain `DROP TRIGGER IF EXISTS` in a migration addition. They now pin the whole guarded one-line block. No assertion was loosened.

## Task Commits

1. **Task 1: Follow one message end to end** - `bdc810695` (test, red on two setups with duplicate records)
2. **Task 2: Every setup, and the other trigger's removal** - `815197739` (fix)
3. **Task 3: Partition weights** - `99773b400` (test)
4. **Fix found while writing this summary** - `6a86ff2c0` (fix, deviation 2)

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] A switched-off trigger on a table with a second one was told only to turn it on**
- **Found during:** Task 2
- **Issue:** this was most of the W-b violations, and some were on the hand-added trigger itself (replica only), which `ENABLE ALWAYS` then doubled
- **Fix:** the message says what the duplicate finding says; where every trigger is off and there is nothing to run, it still turns one on, as the page does
- **Files modified:** `lib/threadline/health/trigger_findings.ex`, `lib/threadline/health/finding_fix.ex`
- **Commit:** `815197739`

**2. [Rule 1 - Bug] With every trigger off, each message said to turn its own on**
- **Found during:** checking this summary against the page's code
- **Issue:** with no SQL or command to run, two messages each gave an `ENABLE`; running both recorded every write twice. The matrix follows one message at a time and cannot see this
- **Fix:** only the first by name says `ENABLE`, the one the Coverage page turns on; the others say the duplicate finding's fix
- **Files modified:** `lib/threadline/health/trigger_findings.ex`, `test/threadline/health/finding_message_holds_test.exs`, `CHANGELOG.md`, `guides/domain-reference.md`
- **Commit:** `6a86ff2c0`

### Other differences

- The runner adds one check the plan did not ask for: after a message turns on or regenerates capture, its tables may not record a write twice, even where they did before. Without it a message could leave an already doubled table doubled and pass.
- `key_drift_findings.ex`, `legacy_key_findings.ex` and `coverage_fix_scenarios.ex` needed no change.
- `guides/domain-reference.md` was not in the plan's file list; its `capture_trigger_disabled` row described the old message.
- The `.planning/WINDOWS.md` ledger was not written.
- The gates ran on the final code except the doc contract tests, which were rerun alone after the last wording edit (293 tests, 0 failures).

**Total deviations:** 2 auto-fixed (Rule 1).
**Impact on plan:** none on scope.

## Issues Encountered

- One coverage-and-health run took 875 s where its parts add up to about 6 min. It passed (1243 tests, 0 failures). The database had carried several matrix runs; timings above are from a fresh one.
- No test timed out or needed a rerun for load.

## For plan 04

- With `unmask_ok` emptied, the message path stores a hidden value in exactly 8 setups: `shared mask_in_config` with `own`, `own_off`, `two`, `schema` (from `shared_capture_function` messages) and `shared older_masking_function` with `own`, `own_off`, `two`, `schema` (from `legacy_trigger_no_pk_args` messages). Holding the command in `CaptureDecision.withheld/3` covers both, and the message matrix will show it.
- If the new hold makes fewer commands run, the floors in `fix_matrix_messages_test.exs` may need lowering to the new real count.
- The message matrix follows each message alone. It does not follow two messages from the same run one after the other.
- Deferred items gained two entries.

## Known Stubs

None.

## User Setup Required

None.

## Self-Check: PASSED

Both created files and all four commits are present. The coverage block check reported 5 entries, no errors.
