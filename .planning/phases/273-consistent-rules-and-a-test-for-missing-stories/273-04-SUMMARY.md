---
phase: 273-consistent-rules-and-a-test-for-missing-stories
plan: 04
subsystem: health
tags: [triggers, redaction, coverage, findings, test-matrix]

requires:
  - phase: 273-02
    provides: "CaptureDecision, the one place the page and finding messages ask whether a command may be shown"
  - phase: 273-03
    provides: "The message-path fix matrix and the list of setups that needed unmask_ok"
provides:
  - "A shared-function fix is held where it would start storing a column another table's function hid"
  - "Function bodies edited with =, a query INTO, or a changed inserted value are read as hand-edited"
  - "The redaction drift hint advises a plain rerun only where the Coverage row offers it"
  - "The overlap sentence on the Coverage page ends Keep it at one level."
affects: [273-05, 273-06, 273-07, 273-08, 273-09]

actuals:
  tokens: 84000
  basis: touched
  tasks: 2
  commits: 7
commits: 7
plan_head_before: 33fcb0bde2f8f9af5d3c53c9684079f5d511df72
plan_head_after: 65821b112f936687560aa4bf947a704a5b96cfde

tech-stack:
  added: []
  patterns:
    - "A surface that advises gen.triggers asks FindingFix.rerun_advice with TriggerFindings.decision_context"

key-files:
  created:
    - test/threadline/health/capture_function_test.exs
  modified:
    - lib/threadline/health/capture_setup.ex
    - lib/threadline/health/capture_function.ex
    - lib/threadline/health/capture_decision.ex
    - lib/threadline/health/finding_fix.ex
    - lib/threadline/health/trigger_findings.ex
    - lib/threadline/policy/redaction_presenter.ex
    - test/support/coverage_fix_matrix.ex
    - test/support/coverage_fix_messages.ex
    - test/support/coverage_fix_scenarios.ex
    - test/threadline/health/finding_message_holds_test.exs
    - test/threadline/policy/redaction_presenter_catalog_test.exs
    - test/threadline/operator_surface/policy_show_mix_test.exs
    - guides/operator-surface.md
    - guides/domain-reference.md
    - CHANGELOG.md
    - test/partition_weights.txt
    - test/partition_weights_latest.txt
    - test/partition_weights_min.txt

key-decisions:
  - "Redaction rules are compared per table that borrows a function, so own_function? is gone and unmask_ok with it"
  - "The redaction hint keeps its old text where the plain rerun is what the Coverage row offers, and otherwise uses the finding messages' words"
  - "Any = assignment to a watched variable is a hand edit, because the generator only ever wrote :="

patterns-established:
  - "An inserted-values list is compared with the three forms every release wrote, ignoring whitespace"

requirements-completed: [COV-05]

coverage:
  - id: D1
    description: "A shared-function fix that would start storing a column hidden through the other table's function is held and names the column, on the page and in messages"
    requirement: "COV-05"
    verification:
      - kind: integration
        ref: "test/threadline/health/finding_message_holds_test.exs#a borrowed function's rules are kept until config names them for the borrowing table"
        status: pass
      - kind: integration
        ref: "test/threadline/operator_surface/coverage/fix_matrix_test.exs, fix_matrix_messages_test.exs (no unmask_ok exemption)"
        status: pass
    human_judgment: false
  - id: D2
    description: "A capture function edited by hand with =, a query INTO, or in the inserted values is held as hand-edited, and every body the generator writes is still read"
    requirement: "COV-05"
    verification:
      - kind: unit
        ref: "test/threadline/health/capture_function_test.exs"
        status: pass
      - kind: integration
        ref: "test/threadline/operator_surface/coverage/fix_matrix_test.exs#redaction edited by hand with_equals and in_the_values, and the same names in fix_matrix_messages_test.exs"
        status: pass
    human_judgment: false
  - id: D3
    description: "The overlap sentence ends Keep it at one level. on the page and once in the message"
    requirement: "COV-05"
    verification:
      - kind: integration
        ref: "test/threadline/health/finding_message_holds_test.exs#no command where levels leaves it to hand, as on the row"
        status: pass
    human_judgment: false
  - id: D4
    description: "The redaction drift hint, on the policy page and in mix threadline.policy.show, no longer advises a rerun that would store a hidden value, drop before-values or replica capture, or record a change twice"
    verification:
      - kind: integration
        ref: "test/threadline/policy/redaction_presenter_catalog_test.exs#Threadline.Policy.RedactionRerunHintTest"
        status: pass
      - kind: integration
        ref: "test/threadline/operator_surface/policy_show_mix_test.exs#advises no rerun where it would stop recording before-values"
        status: pass
    human_judgment: false

duration: 55min
completed: 2026-12-31
status: complete
---

# Phase 273 Plan 04: Hidden columns stay hidden through every advised fix

**No Coverage row, finding message or redaction hint now leads to storing a column that capture hides today, including through a borrowed or hand-edited function.**

## Performance

- **Duration:** about 55 min
- **Started:** 2026-12-31T07:55:12Z
- **Completed:** 2026-12-31T08:50:00Z
- **Tasks:** 2 of 2, plus the redaction hint named in the task prompt
- **Files modified:** 19

## Accomplishments

- W-d: a borrowed function's redaction rules are compared with the borrowing table's own config, so the eight matrix setups that needed `unmask_ok` are now held.
- W-c: hand edits the generator never writes are noticed, so no command is offered to replace them.
- W-e: the page's overlap sentence says what to do.
- The redaction drift hint goes through the same decision as the Coverage row.

## Task Commits

1. **Task 1 (W-d)** - `2512e6c7b` (test), `aada2d1cb` (fix)
2. **Redaction drift hint** - `3ab925caf` (test), `04d3450b9` (test cleanup), `5d439b56b` (fix)
3. **Task 2 (W-c, W-e)** - `e9424caf9` (test), `65821b112` (fix, with the W-e assertion)

## Redaction hint: reproduced, then fixed

A throwaway sweep (never committed) did what each drift hint says on every matrix setup and judged the result with the matrix judge.

| Following the hint | Before | After |
|---|---|---|
| Hints | 174 | 174 |
| Hidden column stored | 22 | 0 |
| Before-values lost | 4 | 0 |
| Change recorded twice | 28 | 0 |
| Replica capture lost | 10 | 0 |
| Migration fails | 21 | 4 |

The 4 left are a `:trigger_capture` entry for a table that does not exist. Nothing is stored or lost; logged in `deferred-items.md`.

## Verification

- RED before each fix: 21 failures for W-d (8 message setups, 12 page setups, 1 new test); 6 for the hint; 5 unit cases plus 4 matrix tests for W-c, each storing the hidden value; 1 for W-e.
- Full `DB_PORT=5433 mix test`: 32 properties, 4826 tests, 1 failure, 3 excluded, 622 s. The failure is `planning_independence_contract_test.exs:68`, which could not create a temporary directory left over from a run on Dec 29; the file passes alone (5 tests, 0 failures).
- `mix verify.format`, `mix verify.credo`, `mix compile --warnings-as-errors`, `source_size_contract_test` and `ci_topology_contract_test`: pass.
- No browser run; no screenshot baseline changed.

## Decisions Made

See `key-decisions`.

## Deviations from Plan

**1. [Rule 2 - Security] The redaction drift hint** (asked for in the task prompt, outside the plan's files)
- **Fix:** `RedactionPresenter.build/1` asks `FindingFix.rerun_advice` with `TriggerFindings.decision_context`; `CaptureDecision.context` takes the hinted tables. `build_report/3` stays pure.
- **Committed in:** `5d439b56b`

**2. [Rule 2 - Security] One hand-edit form beyond W-c**
- A query writing `INTO v_row` or `INTO v_data_after`, and upper-case variable names, are also read as hand-edited. The generator writes neither.

**3. [Rule 1 - Test fixtures] Fixtures that relied on the gap**
- Two `finding_message_holds_test` fixtures configured only the owning table. The drift table in `policy_show_mix_test` recorded before-values its config did not list. Config corrected, existing assertions unchanged, held cases added.

**4. [Rule 3] Matrix cleanup**
- Removed a parameter that Task 1 left unused (compiler warning), `04d3450b9`.

**5. Files not in the plan's list**
- `guides/operator-surface.md`, `guides/domain-reference.md`, `trigger_findings.ex`, `finding_fix.ex`, `redaction_presenter.ex` and their tests.

The plan asks for per-row and per-statement bodies. The generator writes row-level triggers only, so the unit test covers its two function forms, shared and per-table.

**Total deviations:** 5. **Impact:** all serve "never store a hidden value"; no public API or dependency change.

## For the maintainer to know

- Removing a `mask:` entry on purpose now shows "First add ... or the command would store it unmasked" on the redaction page too, as the Coverage row already did. No surface offers a command for a deliberate unmask; running `mix threadline.gen.triggers` yourself still works.
- Where a fix needs extra migration lines, the SQL now appears inside the hint sentence.

## Known Stubs

None.

## Next Phase Readiness

W-a to W-e are closed. Open items are in `deferred-items.md`.

---
*Phase: 273-consistent-rules-and-a-test-for-missing-stories*
*Completed: 2026-12-31*

## Self-Check: PASSED

- Created file present, all 7 commit hashes on HEAD.
- `uat.classify-coverage`: 4 of 4 auto-covered, no errors.
