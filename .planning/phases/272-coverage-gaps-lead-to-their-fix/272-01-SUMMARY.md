---
phase: 272-coverage-gaps-lead-to-their-fix
plan: 01
subsystem: ui
tags: [liveview, coverage, postgresql-triggers, remediation, copy]

requires:
  - phase: 271
    provides: Threadline.Health.Verdict states and TriggerFindings codes
provides:
  - Every Needs a fix row names its cause and offers text that runs as written
  - details.statements on disabled, duplicate and unindexed-override findings
  - One rule for when a mix threadline.gen.triggers command may be offered
  - Check again action and a schema-qualified View activity link
affects: [272-02, 272-03, coverage, storybook, browser-specs]

actuals:
  tokens: 89352
  basis: touched
  tasks: 3
  commits: 6

commits: 6
plan_head_before: 08672860087ff52f46045f7aaa03a3ba2ee9d9e9
plan_head_after: 81d98317c82e8d4f891b595f08e605bbeaf4f55c

tech-stack:
  added: []
  patterns:
    - "Row copy is built by a pure module from finding codes and details, never messages"
    - "A fix is proven by running the copied text unchanged on PostgreSQL, then Check again"

key-files:
  created:
    - lib/threadline/health/fix_command.ex
    - lib/threadline/operator_surface/coverage/remediation.ex
    - lib/threadline/operator_surface/live/coverage_live/rows.ex
    - test/threadline/operator_surface/live/coverage_fix_loop_test.exs
  modified:
    - lib/threadline/health/trigger_findings.ex
    - lib/threadline/operator_surface/live/coverage_live.ex
    - lib/threadline/operator_surface/live/coverage_live/components.ex
    - lib/threadline/operator_surface/style/07a_find_primitives.css
    - lib/threadline/operator_surface/style/09_responsive.css
    - guides/operator-surface.md

key-decisions:
  - "Remediation.for_entry/2 returns causes, pointers, steps and blocks, so the rows only render"
  - "Index SQL is built where the configured column order and live columns are known; no detail key besides statements is added"
  - "Not covered rows keep Presentation.coverage_remediation/2 until plan 02 moves it"

patterns-established:
  - "Health.FixCommand is the only place that decides whether a command is offered"

requirements-completed: []

coverage:
  - id: D1
    description: "Each finding cause shows one sentence and a fix that reaches Covered and Ready when run unchanged"
    requirement: "COV-05"
    verification:
      - kind: integration
        ref: "test/threadline/operator_surface/live/coverage_fix_loop_test.exs"
        status: pass
    human_judgment: false
  - id: D2
    description: "A fault on a parent or partition names that table, links across schemas, and offers no command"
    requirement: "COV-05"
    verification:
      - kind: integration
        ref: "test/threadline/operator_surface/live/coverage_live_test.exs#what a Needs a fix row offers"
        status: pass
    human_judgment: false
  - id: D3
    description: "Disabled, duplicate and unindexed-override findings carry details.statements"
    requirement: "COV-05"
    verification:
      - kind: integration
        ref: "test/threadline/health/trigger_findings_test.exs#details.statements"
        status: pass
    human_judgment: false
  - id: D4
    description: "Finding messages offer a mix command only for names gen.triggers accepts; other messages are unchanged"
    requirement: "COV-05"
    verification:
      - kind: integration
        ref: "test/threadline/health/trigger_findings_test.exs#the mix command in a message"
        status: pass
    human_judgment: false
  - id: D5
    description: "Check again replaces Refresh coverage, and View activity names the schema, public included"
    requirement: "COV-06"
    verification:
      - kind: integration
        ref: "test/threadline/operator_surface/live/coverage_fix_loop_test.exs#View activity"
        status: pass
      - kind: integration
        ref: "test/threadline/operator_surface/live/coverage_live_test.exs#shows the explicit Check again action"
        status: pass
    human_judgment: false
  - id: D6
    description: "Fix blocks wrap without sideways scroll at 390px and sit well at desktop widths in both themes"
    requirement: "COV-05"
    verification: []
    human_judgment: true
    rationale: "Only the CSS text is asserted here; plan 272-03 owns the browser and capture proof."

duration: 35min
completed: 2026-12-29
status: complete
---

# Phase 272 Plan 01: Coverage causes and runnable fixes Summary

**Each Coverage row now says why a table is not healthy and gives the SQL or command that fixes it, proven by running the copied text on PostgreSQL and checking again.**

## Task Commits

1. **Task 1: switched-off capture, end to end** - `bde260dd3` (test), `05a1ce806` (feat)
2. **Task 2: every other cause and pointer rows** - `e42653a84` (test), `1479c3af7` (feat)
3. **Task 3: finding messages obey the command rule** - `eb2771a36` (test), `81d98317c` (fix)

Task 1 tracer gate: its four verify files were rerun after the commit (72 tests, 0 failures).

## Changed operator strings (for plans 02 and 03)

- Button `Refresh coverage` is now `Check again`; the three alerts and the guide say the same.
- Card next step, for any Not ready result: `Apply each fix outside Threadline, then select Check again.`
- Columns are `TABLE`, `STATUS`, `DETAILS` (`SOURCE` and the Actions column are gone).
- Not covered: `No capture, so changes aren't recorded.`
- Expected gap: `Listed in expected_uncovered_tables.` or `Not recorded by default.`, then `Does not block Ready`.
- Needs a fix causes, preconditions and follow-ups: the table in `272-CONTEXT.md`. Block labels are `SQL` and `Command`, or `1. Command` and `2. SQL`.
- Pointer rows: `Fix SCHEMA.PARENT. This partition uses its capture.` and `Fix partition SCHEMA.PARTITION.`
- Copy control names: `Copy SQL for schema.table`, `Copy command for schema.table` (was `Copy schema.table capture command`); hint `Click to copy`.
- A finding message for an unaccepted name says `regenerate capture for this table` (shared: `regenerate capture for these tables in one migration`).

## Classes and functions (for plans 02 and 03)

- New classes: `tl-coverage-cause`, `tl-coverage-pointer`, `tl-coverage-step`, `tl-fix`, `tl-command-copy__label`, `tl-command-copy__value`. Removed: `tl-copy--command` (the browser spec still names it).
- Kept: `tl-table__row--*`, `tl-row-action`, `tl-command-copy`, `tl-remediation__command`, `tl-coverage-actions`.
- `Threadline.Health.FixCommand.safe_name?/1`, `command/1` (`{schema, table}` pairs; `{:error, :unsafe_name | :threadline_name}`).
- `Threadline.OperatorSurface.Coverage.Remediation.for_entry/2` returns `%{causes, pointers, steps, blocks}`.
- `Threadline.OperatorSurface.Live.CoverageLive.Rows.coverage_table/1` and `coverage_path/2`; `CoverageLive.coverage_table/1` delegates with the same attributes.
- `TriggerFindings` `drop_statements/3` (private) now returns a list; plan 02 makes it `@doc false` public.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 3 - Blocking] Files outside the plan's list had to change**
- `test/threadline/operator_surface/style_contract_test.exs` pinned the fourth coverage column at 48%; it now pins the third at 62%.
- `test/partition_weights_min.txt` and `test/partition_weights_latest.txt` need a row for the new test file (CI topology contract), not only `partition_weights.txt`. The three values are uncalibrated estimates.

**2. [Rule 1 - Bug in test] Partition row text in the verdict agreement test**
- Reading a cell's whole text joined two elements without a space; the helper now reads each element.

## Issues Encountered

One full run (between Tasks 2 and 3) had two failures in `browser_journey_evidence_contract_test.exs`, "Playwright CLI is missing". `examples/threadline_phoenix/e2e/node_modules` was rewritten at 13:13 during that run by something other than this agent (no npm command was run here). The file passed 9/9 on rerun and the final full run was clean.

## Verification

- `DB_PORT=5433 mix test`: 32 properties, 3628 tests, 0 failures, 3 excluded.
- `mix format --check-formatted`, `mix credo --strict`, `mix verify.compile_no_optional`: clean.
- Not run: example-app tests and browser specs. Those asserting the old copy are expected to fail until plan 03.

## Known Stubs

None.

## Next Phase Readiness

Plan 02 can build on `Remediation`, `FixCommand` and `Rows`.

## Self-Check: PASSED
