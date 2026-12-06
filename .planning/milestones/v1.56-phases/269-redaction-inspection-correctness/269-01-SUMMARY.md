---
phase: 269-redaction-inspection-correctness
plan: "01"
subsystem: policy
tags: [redaction, elixir, exunit, plpgsql]
requires: []
provides:
  - Complete generated INSERT/UPDATE exclusion extraction with fail-closed disagreement handling.
  - Generated-body coverage for supported trigger forms, drift, parser guards, and the outer UPDATE boundary.
affects: [RED-INSPECT-01, RED-INSPECT-02, RED-INSPECT-03]
actuals:
  tokens: 6575.25
  tasks: 2
  commits: 5
  plan_head_before: 7621f8f545405bad641b0ebbf2c445a8eec6b1d9
  plan_head_after: db1b4b1ac2ef768e9e5daa84d939cc1dd441eec6
tech-stack:
  added: []
  patterns:
    - Compare normalized INSERT and UPDATE exclusion lists while preserving multiplicity.
key-files:
  created:
    - .planning/phases/269-redaction-inspection-correctness/269-01-SUMMARY.md
  modified:
    - lib/threadline/policy/redaction_presenter.ex
    - test/threadline/policy/redaction_presenter_test.exs
key-decisions:
  - Require unique generated operation boundaries and equal complete exclusion lists before reporting deployed policy.
  - Recognize the emitted two-space outer UPDATE ELSE; nested ELSE branches do not establish the operation boundary.
requirements-completed: [RED-INSPECT-01, RED-INSPECT-02, RED-INSPECT-03]
coverage:
  - id: D1
    description: Generated multi-exclusion definitions report the full list; equal-count branch disagreement remains unreadable.
    requirement: RED-INSPECT-01
    verification:
      - kind: unit
        ref: test/threadline/policy/redaction_presenter_test.exs#matches a generated per-table function body with multiple exclusions
        status: pass
      - kind: unit
        ref: test/threadline/policy/redaction_presenter_test.exs#rejects equal-count generated INSERT and UPDATE exclusion disagreement
        status: pass
  - id: D2
    description: Supported generated forms preserve true drift and parser guard outcomes, including a missing outer UPDATE boundary.
    requirement: RED-INSPECT-02
    verification:
      - kind: unit
        ref: test/threadline/policy/redaction_presenter_test.exs#matches generated global and per-table exclusion combinations
        status: pass
      - kind: unit
        ref: test/threadline/policy/redaction_presenter_test.exs#reports generated deployed exclusions as precise policy drift
        status: pass
      - kind: unit
        ref: test/threadline/policy/redaction_presenter_test.exs#fails closed when the generated outer UPDATE boundary is missing
        status: pass
  - id: D3
    description: Generated function-body inspection runs through the pure report boundary without app or database startup.
    requirement: RED-INSPECT-03
    verification:
      - kind: unit
        ref: .planning/evidence/phase269-redaction-inspection-correctness/review-fix-focused-01.log
        status: pass
      - kind: other
        ref: .planning/evidence/phase269-redaction-inspection-correctness/review-fix-format-01.log
        status: pass
human_judgment: false
duration: not-measured
completed: 2026-12-06
status: complete
---

# Phase 269 Plan 01: Redaction inspection correctness Summary

**Generated INSERT and UPDATE parsing now uses the actual outer operation boundary, preserves complete exclusion policies, and keeps malformed or disagreeing definitions unreadable.**

## Accomplishments

- Extracted exclusions independently from the generated INSERT and UPDATE arms, preserving multiplicity and rejecting fragments outside those arms.
- Added generated-body coverage for zero, one, and multiple exclusions, supported `store_changed_from` modes, true policy drift, equal-count branch disagreement, and existing parser warnings.
- Added a negative control that starts from matching generated DDL, replaces only the outer UPDATE separator while retaining nested primary-key ELSE branches, and expects the exact ambiguous-redaction warning with no deployed policy.
- Corrected the parser to use the emitted two-space outer separator and retain the existing unique-marker and whole-source accounting checks.

## Product and Test Commits

1. `06f64827` — `test(269-01): add generated-body inspection regressions`
2. `62b38451` — `fix(269-01): parse generated exclusions by branch`
3. `7de66e02` — `test(269-01): cover generated redaction policy matrix`
4. `e69f5373` — `test(269): guard the outer UPDATE boundary`
5. `db1b4b1a` — `fix(269): recognize outer UPDATE boundary`

## Verification

- **Review-fix RED:** [review-fix-red-01.log](../../../evidence/phase269-redaction-inspection-correctness/review-fix-red-01.log) ran 22 tests and produced one intended failure: the old parser falsely accepted the generated body after its outer UPDATE separator was replaced.
- **Focused GREEN:** [review-fix-focused-01.log](../../../evidence/phase269-redaction-inspection-correctness/review-fix-focused-01.log) ran 22 tests with 0 failures through `mix run --no-start`; it did not load `test/test_helper.exs` or start the application.
- **Formatting:** [review-fix-format-01.log](../../../evidence/phase269-redaction-inspection-correctness/review-fix-format-01.log) records `mix verify.format`, exit 0.
- **Independent source review:** [269-REVIEW.md](269-REVIEW.md) is clean and confirms the outer/nested branch distinction.
- The [run index](../../../evidence/phase269-redaction-inspection-correctness/run-index.log) records commands, source state, timing, and limits.

The earlier plan execution summary recorded a 19-test RED/GREEN pair and a 21-test final run, but the referenced ignored raw receipts are absent from this checkout. Those historical results are not reconstructed here; the review-fix RED/GREEN and format receipts above are present and bind to the final source state.

The proof covers generated SQL through the pure presenter/report path. It does not cover live catalog access, trigger execution, the full suite, PostgreSQL, browser behavior, hosted CI, or production deployment.

## Deviations

- The isolated executor initially needed the existing dependency caches. It reused the locked dependency source tree as read-only input and seeded a task-local build cache; no package installation occurred.
- The review-fixer worktree could not be created because the sandbox denied its Git ref-lock write. It made no changes. The narrow two-owner fix was then applied in the authoritative checkout, committed by explicit paths, and independently reviewed.

## User Setup Required

None.

## Next Phase Readiness

The plan implementation and all three requirements are complete; goal-backward verification passed 4/4 must-haves. Milestone audit, archive, and cleanup remain with the autonomous orchestrator. No user action is needed. Full-suite, database, browser, and CI results remain unclaimed.
