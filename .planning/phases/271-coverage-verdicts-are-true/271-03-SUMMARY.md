---
phase: 271-coverage-verdicts-are-true
plan: "03"
subsystem: auth
tags: [elixir, phoenix-liveview, postgres, coverage, authorization, telemetry]

requires:
  - phase: 271-coverage-verdicts-are-true
    provides: Permission-gated coverage Snapshot (plans 01 and 02)
provides:
  - Timeline table suggestions and the unknown-table message come only from the permitted coverage snapshot
  - Results hides "Check coverage" without coverage permission
  - A query and health telemetry probe proving a denied user runs no coverage read on any mounted route
affects: [271-04]

actuals:
  tokens: 47000
  basis: touched
  tasks: 2
  commits: 5

commits: 5
plan_head_before: db180b440e288ba2cd585e9b5f5c3806995879a6
plan_head_after: 630de36da0da64d85d2529b053d0aebbe1d72d34

tech-stack:
  added: []
  patterns:
    - "A surface reads the threadline_coverage assign at render time; it never queries the catalog or holds its own copy"
    - "A denial test pairs catalog query and health telemetry with a positive control on the same probe"

key-files:
  created:
    - test/threadline/operator_surface/coverage/denied_access_test.exs
  modified:
    - lib/threadline/operator_surface/live/timeline_live.ex
    - lib/threadline/operator_surface/live/timeline_live/helpers.ex
    - lib/threadline/operator_surface/live/evidence_live.ex
    - test/threadline/operator_surface/live/timeline_live_test.exs
    - test/threadline/operator_surface/live/evidence_live_test.exs
    - test/partition_weights.txt
    - test/partition_weights_latest.txt
    - test/partition_weights_min.txt

key-decisions:
  - "The unknown-table message is derived wholly at render time, so a poll can never leave a stale \"not audited\" claim"
  - "The probe is a VM-wide telemetry handler, so a query from a process without $callers still fails the test"

requirements-completed: [COV-08]

coverage:
  - id: D1
    description: "A user without coverage permission runs no coverage catalog query and sees no table name or coverage state on Timeline, Coverage (including forced events and a forced poll), Results, Transaction, row history, Actor, Exports and Audit cleanup"
    requirement: "COV-08"
    verification:
      - kind: integration
        ref: "test/threadline/operator_surface/coverage/denied_access_test.exs#a denied user runs no coverage query and sees no table name on any route"
        status: pass
      - kind: integration
        ref: "test/threadline/operator_surface/coverage/denied_access_test.exs#forced events and a forced poll on Coverage read nothing for a denied user"
        status: pass
      - kind: integration
        ref: "test/threadline/operator_surface/coverage/denied_access_test.exs#positive control: the same probe records a permitted user's coverage read"
        status: pass
    human_judgment: false
  - id: D2
    description: "Timeline suggestions are the permitted public tables that are Covered or Needs a fix; a denied, failed or stale check gives none and makes no claim, and free text still returns rows"
    requirement: "COV-08"
    verification:
      - kind: integration
        ref: "test/threadline/operator_surface/live/timeline_live_test.exs#table suggestions come from the permitted coverage check"
        status: pass
    human_judgment: false
  - id: D3
    description: "A saved Audit coverage result has no Check coverage link without coverage permission, and has it with permission"
    requirement: "COV-08"
    verification:
      - kind: integration
        ref: "test/threadline/operator_surface/live/evidence_live_test.exs#the Check coverage link on a saved Audit coverage result"
        status: pass
    human_judgment: false

duration: 20min
completed: 2026-12-29
status: complete
---

# Phase 271 Plan 03: Coverage Data Only for Permitted Users Summary

**Timeline no longer queries the catalog or lists table names for users without coverage permission, and Results no longer links them to Coverage.**

## Performance

- **Duration:** about 20 min
- **Tasks:** 2
- **Database:** an ephemeral PostgreSQL 16.14 on port 5433, removed afterwards
- **Verification:** the full `DB_PORT=5433 mix test` run gave 32 properties, 3571 tests, 4 failures, 3 excluded. All four were the partition-weight contract missing the new test file. After adding the rows that contract passed (35 tests), and the Timeline, Results, denied-access and source-size files passed (124 tests); the full suite was not run again. `mix format --check-formatted`, `mix credo --strict` and `mix compile --warnings-as-errors` were clean. Inventory regeneration produced no diff.

## Task Commits

1. **Task 1: Timeline suggestions need coverage permission and stop querying**
   - `8590c386b` test (red, 8 failures)
   - `1a46a1ea8` fix (green)
2. **Task 2: hide the Results link and prove the denied user**
   - `91c91018e` test (red, 2 failures)
   - `b84439f24` fix (green)

- `630de36da` test, partition weight rows and one module alias

Mutation checks, both restored: the old `timeline_live.ex` makes the probe fail on Timeline naming the scratch table; reading stream inserts for emptiness makes the rows guard test fail.

## Changed operator behaviour (for plan 04)

- **Timeline:** `datalist#audited-tables` is empty without coverage permission or after a failed check. With both, it lists `public` tables that are Covered or Needs a fix. The unknown-table message copy is unchanged; it now needs a current check and a blank or `public` schema filter.
- **Results:** no `Check coverage` link without coverage permission. No class or test id changed.
- **Storybook:** the Results preview renders no Audit coverage record, so it did not change. `EvidenceLive.presentation/1` has a new `coverage_enabled` attribute (default false); a fixture with such a record must pass true.
- **CHANGELOG (D-19):** hosts without `:coverage_authorize_fn` lose Table suggestions and the unknown-table hint. Free-text filtering still works.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] A later poll could leave a false "not audited" claim**
- **Found during:** Task 1
- **Issue:** the plan computed the flag when the page loaded. A poll that then found the table audited would list it in the message that called it not audited.
- **Fix:** the flag is derived at render time and the `unknown_table_attempted` assign is gone. `timeline_live.ex` went from 786 to 762 lines.
- **Committed in:** `1a46a1ea8`

**2. [Rule 1 - Bug] The message could appear above shown rows after a poll**
- **Found during:** Task 1
- **Issue:** `empty_changes` read the stream inserts, which are empty on a later render. A snapshot-driven list makes that render happen.
- **Fix:** it reads `@shown_count == 0`.
- **Committed in:** `1a46a1ea8`

**3. [Rule 3 - Blocking] Partition weight rows for the new test file**
- **Fix:** added a local one-run estimate (3800ms) to the three `test/partition_weights*.txt` files. It is not a measured CI timing.
- **Committed in:** `630de36da`

---

**Total deviations:** 3 auto-fixed (2 bugs, 1 blocking)
**Impact on plan:** no new data source, permission, route or dependency.

Planned files that needed no change: `rendered_output_contract_test.exs`, `route-inventory.json`, `source-surface-checklist.json`.

## Issues Encountered

`evidence_live_test.exs` warns that `byte_index/2` is unused. It was unused before this plan and is logged in `deferred-items.md`.

## Known Stubs

None.

## Next Phase Readiness

Plan 04 (Storybook fixtures, browser specs, guides, CHANGELOG, full gate) remains. The example app's tests, browser specs and `ci.all` were not run for this plan.

## Self-Check: PASSED

The five commits and the new test file were found, and `uat classify-coverage` accepted the coverage block (3 of 3 auto-covered).
