---
phase: 271-coverage-verdicts-are-true
plan: "01"
subsystem: health
tags: [elixir, phoenix-liveview, postgres, triggers, mix-task, coverage]

requires: []
provides:
  - Hidden Threadline.Health.Verdict, the one owner of per-table state and schema status
  - Coverage page, header chip and mix threadline.verify_coverage report that same result
  - Coverage excludes Threadline's own tables only in the configured storage schema
  - Partitions of a faulty parent read Needs a fix
affects: [271-02, 271-03, 271-04]

actuals:
  tokens: 81000
  basis: touched
  tasks: 3
  commits: 8

commits: 8
plan_head_before: 48af0b2a5fe94a37b3c09a423cd16cb9d902bca6
plan_head_after: f04baaebdf38b789ba09a29382ca49b484af376a

tech-stack:
  added: []
  patterns:
    - "Surfaces read Verdict (directly or through Snapshot); none derives a state from coverage tuples"
    - "A failed inspection is an error, never a status"

key-files:
  created:
    - lib/threadline/health/verdict.ex
    - test/threadline/health/verdict_test.exs
    - test/threadline/health/verdict_agreement_test.exs
  modified:
    - lib/threadline/health.ex
    - lib/threadline/health/trigger_catalog.ex
    - lib/threadline/health/trigger_findings.ex
    - lib/threadline/health/legacy_key_findings.ex
    - lib/threadline/storage_schema.ex
    - lib/threadline/operator_surface/coverage/snapshot.ex
    - lib/threadline/operator_surface/coverage/on_mount.ex
    - lib/threadline/operator_surface/live/coverage_live.ex
    - lib/threadline/operator_surface/live/coverage_live/components.ex
    - lib/threadline/operator_surface/components/surface_header.ex
    - lib/mix/tasks/threadline.verify_coverage.ex
    - lib/mix/tasks/threadline.health.coverage.ex
    - GLOSSARY.md

key-decisions:
  - "State order per table: an error finding gives needs_fix, then covered, then expected_gap, then not_covered. Warnings change nothing."
  - "TriggerFindings.run_with_all returns schema-filtered and unfiltered findings from one catalog pass, so a partition can inherit from a parent in another schema while findings_checked fires once."
  - "The contradiction note is printed from the coverage tuple, so a listed expected gap that needs a fix gets both needs_fix and the note."

patterns-established:
  - "owned_table?/2 is the non-raising test for Threadline's own relations in catalog rows"

requirements-completed: [COV-01, COV-02, COV-03]

coverage:
  - id: D1
    description: "A disabled, replica-only, drifted, duplicate or shared-function trigger reads Needs a fix and the schema reads Not ready on the page, the header and verify_coverage"
    requirement: "COV-02"
    verification:
      - kind: integration
        ref: "test/threadline/health/verdict_agreement_test.exs#every state reads the same on the page, the header and the Mix task"
        status: pass
    human_judgment: false
  - id: D2
    description: "A partition of a faulty parent reads Needs a fix, including a partition in another schema"
    requirement: "COV-02"
    verification:
      - kind: integration
        ref: "test/threadline/health/verdict_test.exs#partitions of a faulty parent"
        status: pass
    human_judgment: false
  - id: D3
    description: "Threadline's seven tables are left out of the configured storage schema only; a host table with the same name elsewhere is listed"
    requirement: "COV-01"
    verification:
      - kind: integration
        ref: "test/threadline/health/verdict_test.exs#Threadline's own tables"
        status: pass
    human_judgment: false
  - id: D4
    description: "Shared-function findings survive a schema with a dot, and non-identifier table names no longer raise"
    requirement: "COV-02"
    verification:
      - kind: integration
        ref: "test/threadline/health/verdict_test.exs#names PostgreSQL allows and Threadline's generator does not"
        status: pass
    human_judgment: false
  - id: D5
    description: "verify_coverage prints covered, needs_fix, uncovered, expected and missing with a schema result line, exits 1 only for listed tables or a failed inspection, and no longer crashes on a listed expected gap"
    requirement: "COV-03"
    verification:
      - kind: integration
        ref: "test/threadline/health/verdict_agreement_test.exs"
        status: pass
      - kind: integration
        ref: "test/threadline/verify_coverage_task_test.exs"
        status: pass
    human_judgment: false

duration: 24min
completed: 2026-12-29
status: complete
---

# Phase 271 Plan 01: One Shared Coverage Verdict Summary

**A hidden `Threadline.Health.Verdict` now decides each table's state and each schema's status, so the Coverage page, the header chip and `mix threadline.verify_coverage` can no longer report Ready or Covered over a trigger that records wrongly.**

## Performance

- **Duration:** 24 min
- **Started:** 2026-12-29T11:57:36Z
- **Completed:** 2026-12-29T12:21:16Z
- **Tasks:** 3
- **Verification:** `DB_PORT=5433 mix test` on PostgreSQL 16.14 gave 32 properties, 3536 tests, 0 failures, 3 excluded. `mix compile --warnings-as-errors`, `mix format --check-formatted` and `mix credo --strict` were clean. The example app's tests were not run; the changed story file was only parsed.

## Task Commits

1. **Task 1 (tracer): drifted table is never Covered or Ready**
   - `09359b442` docs, define "Couldn't check" in GLOSSARY.md
   - `9e1e0b69d` test (red)
   - `2c90a4a3e` fix (green)
2. **Task 2: verdict rules**
   - `621b3614c` test (red, 7 failures)
   - `d38216ff6` fix (green)
3. **Task 3: verify_coverage result and agreement matrix**
   - `966314655` test (red, 4 failures)
   - `c7c1aeb01` fix (green)

- `f04baaebd` test, partition weight rows for the two new files

TDD gates: each defect has a red commit before its fix.

## Changed operator strings, classes and test ids (for plan 04)

**Header chip** (`data-testid="coverage-status"`, `tl-chip--muted` only when Ready, else `tl-chip--warning`):
`Coverage not inspected`, `{schema}: Ready`, `{schema}: Not ready (1 table)` / `(N tables)`, `{schema}: No tables found`, `{schema}: Couldn't check`. It no longer counts audited tables.

**Coverage page:**
- Badge (`.tl-coverage-verdict__status`): `Ready` or `Not ready`. "Ready for tracked tables" and "Needs capture" are gone.
- Counts: `Covered`, `Needs a fix`, `Not covered`, `Expected gaps`.
- Section modifiers: `tl-coverage-verdict--empty`, `--not-ready`, `--tracked-ready`, `--ready`.
- Next step: `Add capture to each Not covered table, apply the migration, then select Refresh coverage.` or `Run mix threadline.health.coverage [--schema=NAME] to see why tables need a fix[, then add capture to Not covered tables].`
- Needs-fix rows: new `tr.tl-table__row--needs-fix`, chip `Needs a fix` (`tl-chip--danger`), source `trigger problem`, action hint `Run the coverage check`, no Add capture.
- Uncovered chip: `Not audited` is now `Not covered` (row class unchanged).
- Expected-gap hint: `Excluded from readiness` is now `Does not block Ready`.
- Empty schema: `No tables found` / `Schema {schema} has no tables to check. Choose another schema.` with no summary card.

**Mix output:** `needs_fix` and `expected` statuses; `note: T is in :expected_tables and in expected_uncovered_tables; remove it from one.`; `result: Ready|Not ready|No tables found (N covered, N needs_fix, N uncovered, N expected)`; `not gated (not in :expected_tables): a, b`; `threadline.verify_coverage: couldn't check schema X. ...`.

**Behaviour for the CHANGELOG (D-19):** Threadline's tables leave coverage output and telemetry counts; host `audit_*` tables outside storage now appear; `findings_checked` fires on each page load and header poll; `summary:` counts only `covered`.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 3 - Blocking] Re-pinned the hidden-function contract**
- **Found during:** Task 2
- **Issue:** `classify` became arity 4 and `owned_table?/2` is a new `@doc false` function, both as the plan requires. The hidden-surface pin rejects unpinned entries.
- **Fix:** Updated both pin maps with a reason and raised the two counts in the contract test (23 to 24, 31 to 32). No assertion was removed.
- **Files modified:** `test/support/doc_contract.ex`, `test/threadline/doc_spec_coverage_contract_test.exs`
- **Committed in:** `d38216ff6`

**2. [Rule 1 - Bug] All-schemas tests depended on the bare-name exclusion D-06 removes**
- **Found during:** Task 2
- **Issue:** Two tests in `coverage_mix_test.exs` used `audit_changes` in a scratch schema as an excluded table. It is now a host table.
- **Fix:** The omission test now asserts the storage schema is absent and the host `audit_changes` is listed. The union test (findings with no coverage rows) now uses an extension-member schema, with the same assertions as before.
- **Committed in:** `d38216ff6`

**3. [Rule 3 - Blocking] Partition weight rows for the two new test files**
- **Fix:** Added local estimates to the three `test/partition_weights*.txt` files, with the same admission-exception comment used for `fonts_test.exs`. They are not measured CI timings.

Planned files that needed no change: `verify_coverage_task_test.exs`, `rendered_output_contract_test.exs`, `route-inventory.json`, `source-surface-checklist.json` (inventory regeneration produced no diff).

---

**Total deviations:** 3 auto-fixed (1 bug, 2 blocking)
**Impact on plan:** Test and contract upkeep only. No public signature, tuple shape or `CoveragePolicy` type changed.

## Issues Encountered

The header first crashed on pages without coverage permission, where the snapshot is nil. Fixed inside Task 1 before its commit.

## Known Stubs

None.

## Next Phase Readiness

Still open, owned by later plans: stale and Couldn't-check page copy, header title and spans, schema validation (02); Timeline and Results link (03); Storybook fixtures, example-app tests that still expect the old wording, e2e specs, guides, CHANGELOG, full gate (04). The full gate (`ci.all`, browser lanes) was not run for this plan.

The contradiction note also applies to built-in expected gaps such as `schema_migrations`, where removing the entry from the gap list takes `:audit_anyway`.

## Self-Check: PASSED

All eight commits and three created files were found, and `uat classify-coverage` accepted the coverage block (5 of 5 auto-covered).
