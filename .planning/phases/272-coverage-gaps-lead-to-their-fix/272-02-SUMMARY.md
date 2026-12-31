---
phase: 272-coverage-gaps-lead-to-their-fix
plan: 02
subsystem: ui
tags: [liveview, coverage, partitions, warnings, accessibility, copy]
status: complete

requires:
  - phase: 272-01
    provides: Remediation rows, details.statements, Health.FixCommand
provides:
  - Every Not covered row leads to a fix that runs, or names the table to fix
  - Warnings on Covered rows that do not block Ready
  - Page-held open fixes, a pending Check again state and one announcement
  - A partitioned table points at its partitions instead of linking
affects: [272-03, coverage, storybook, browser-specs]

actuals:
  tokens: 94500
  basis: touched
  tasks: 3
  commits: 9

commits: 9
plan_head_before: b6b2521b1f6cc9c90979ebe56b64cde79c489a57
plan_head_after: 89fd1a60469b49f44b9d447c7a233e23ccf86983

tech-stack:
  added: []
  patterns:
    - "Disclosure open state lives in a MapSet assign, so polls and checks keep it"
    - "One persistent live region gets a new child per manual check, so a repeated result is read again"

key-files:
  created:
    - test/threadline/operator_surface/coverage/remediation_test.exs
  modified:
    - lib/threadline/health/verdict.ex
    - lib/threadline/health/trigger_catalog.ex
    - lib/threadline/health/trigger_findings.ex
    - lib/threadline/operator_surface/coverage/remediation.ex
    - lib/threadline/operator_surface/live/coverage_live.ex
    - lib/threadline/operator_surface/live/coverage_live/components.ex
    - lib/threadline/operator_surface/live/coverage_live/rows.ex
    - lib/threadline/operator_surface/components/surface_header.ex
    - lib/threadline/operator_surface/presentation.ex
    - lib/threadline/operator_surface/style/07a_find_primitives.css
    - guides/operator-surface.md
    - guides/production-checklist.md
    - guides/domain-reference.md
    - GLOSSARY.md
    - CHANGELOG.md

key-decisions:
  - "Verdict entries carry the table facts (partitioned?, identifiable?, other_triggers, expected_gap?), so Remediation stays pure"
  - "A partitioned table has no View activity link, because its changes are recorded under the partition names"

requirements-completed: []

coverage:
  - id: D1
    description: "A Not covered row offers a fix that reaches Covered and Ready when run unchanged, or names the table to fix"
    requirement: "COV-05"
    verification:
      - kind: integration
        ref: "test/threadline/operator_surface/live/coverage_fix_loop_test.exs"
        status: pass
      - kind: unit
        ref: "test/threadline/operator_surface/coverage/remediation_test.exs"
        status: pass
    human_judgment: false
  - id: D2
    description: "A warned table stays Covered and Ready, shows its cause and an optional fix, and the summary counts it"
    requirement: "COV-06"
    verification:
      - kind: integration
        ref: "test/threadline/operator_surface/live/coverage_live_test.exs"
        status: pass
      - kind: integration
        ref: "test/threadline/health/verdict_agreement_test.exs"
        status: pass
    human_judgment: false
  - id: D3
    description: "An opened fix stays open through Check again and the poll, and only a manual check is announced"
    requirement: "COV-06"
    verification:
      - kind: integration
        ref: "test/threadline/operator_surface/live/coverage_live_test.exs"
        status: pass
    human_judgment: false
  - id: D4
    description: "View activity lists only that schema's records, a partitioned table has no link, and the page only reads"
    requirement: "COV-06"
    verification:
      - kind: integration
        ref: "test/threadline/operator_surface/live/coverage_live_test.exs#where a row leads"
        status: pass
    human_judgment: false
  - id: D5
    description: "Native disclosure behavior, the pending button and layout at 390px in both themes"
    requirement: "COV-06"
    verification: []
    human_judgment: true
    rationale: "LiveViewTest has no browser: plan 03 proves these with the browser spec and captures"
---

# Phase 272 Plan 02: Not covered fixes, warnings and Check again Summary

Every row that needs attention on the Coverage page now states a cause and a working fix or pointer, warnings show while the schema is Ready, and Check again confirms its result.

## Commits

| Task | Commit | What |
|------|--------|------|
| 1 | f7e847739 | test: a Not covered row leads to a fix that works |
| 1 | e2862a4df | feat: every Not covered row leads to a fix that runs |
| 2 | 3d557e460 | test: an open fix stays open through Check again and the poll |
| 2 | 2be480285 | docs: define Coverage warning |
| 2 | 742ceab3f | test: warnings show while Ready and Check again confirms the result |
| 2 | 33228f564 | feat: warnings show while Ready and Check again confirms |
| 3 | 04f663848 | test: each row leads to its own records and the page only reads |
| 3 | 55d38f96d | style: a lint suggestion in the new test |
| 3 | 89fd1a604 | feat: a partitioned table points at its partitions; guides and changelog |

## For plan 03

### Strings

- Disclosure labels: `Add capture` (Not covered), `Optional fix` (warning). Each summary's accessible name ends with a hidden ` for SCHEMA.TABLE`.
- Chip: `Warning`, beside `Covered`.
- Summary card, only when Ready: `1 table has a warning. It does not block Ready.` / `N tables have warnings. They do not block Ready.`
- Causes added here: `A trigger with another name records changes here, so adding capture alone would record them twice.` and `Partitions below have their own capture, so adding it here alone would record their changes twice.`
- Precondition: `First remove primary_key: from this table's :trigger_capture entry.`
- Expected gap that still has a fault: `Listed in expected_uncovered_tables, but its capture still needs a fix.`
- Not covered hint: `Not meant to be recorded? Add it to expected_uncovered_tables and restart your app.`
- Follow-up: `Apply the migration, then select Check again.`
- Partitioned table: `Changes are listed under each partition.`
- Pending button: `Checking…`. The announcement uses the header result's words, for example `public: Ready`.

### Classes and test ids

- `tl-table__row--warning` (with `tl-table__row--covered`), `tl-coverage-status` (new CSS: the two chips wrap).
- `details.tl-row-action.tl-row-action--capture` with `summary.tl-row-action__summary[phx-click="toggle-fix"][phx-value-table]`.
- `data-testid="coverage-announcement"` (`role="status"`, one child `#coverage-announcement-N` per manual check).

### Fixture-facing public functions (all `@doc false`)

- `Threadline.Health.Verdict.place(verdict, facts, ancestors, declared_below, declared)`; entries gain `partitioned?`, `identifiable?`, `override_unneeded?`, `other_triggers`, `expected_gap?`.
- `Threadline.Health.TriggerCatalog.table_facts(repo, schema)`.
- `Threadline.Health.TriggerFindings.canonical_trigger_name/2`, `drop_statements/3`, `override_columns/2`; `run_with_all/1` now returns five elements.
- `Threadline.OperatorSurface.Coverage.Remediation.for_entry/2` (now handles `:not_covered`), `warned?/1`.
- `Threadline.OperatorSurface.Components.SurfaceHeader.result_text(coverage, error, schema)`.
- Removed: `Presentation.coverage_remediation/2` and `copy_safe_identifier?/1`.

A Storybook fixture whose trigger name is not the canonical one reads as a hand-named trigger.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] The locked cause would have been false in two cases**
- **Found during:** Task 1
- **Issue:** `No capture, so changes aren't recorded.` is untrue when another trigger, or captured partitions, already record the changes.
- **Fix:** the two causes listed above.
- **Commit:** e2862a4df

**2. [Rule 2 - Missing] An unneeded primary_key: override**
- **Found during:** Task 1
- **Issue:** the generated migration raises when a table with a primary key still has `primary_key:` configured.
- **Fix:** a precondition step and the restart follow-up.
- **Commit:** e2862a4df

**3. [Rule 1 - Bug] Tests that asserted the old behavior**
- **Found during:** Tasks 1 to 3
- **Fix:** old `verify_coverage` follow-ups now expect `Check again`; a mixed-case schema now expects a command; the drift fixture uses the canonical trigger name; record counts use deltas; status cells are read chip by chip, and `legacy_t` expects `Covered Warning`; the partitioned parent's fix loop no longer expects a link.
- **Commits:** e2862a4df, 33228f564, 04f663848

`remediation_test.exs` is not in the plan's file list; it replaces the removed `presentation_test.exs` cases and has weight rows in all three partition files.

## Issues Encountered

Docker's VM disk filled to 0 bytes free during a test run and crashed the ephemeral PostgreSQL on port 5433. I recreated only that container with its data in memory (a compose override in the session scratchpad). The full disk is outside this repository and remains for the machine's owner.

## Known Stubs

None.

## Deferred

Closing a disclosure on patch is inferred from the source; LiveViewTest cannot reproduce native `details`. Plan 03's browser spec proves it.

## Verification

Gate run on port 5433. No single full run was green: the machine was under heavy load from other programs (load average 70 to 140) and filesystem-heavy contract tests passed the default 60 s ExUnit timeout. No timeout or test was changed.

| Check | Result |
|-------|--------|
| `mix format --check-formatted` | clean |
| `mix verify.compile_no_optional` | exit 0 |
| `mix credo --strict` | no issues; two or fewer unrelated contract test files were not parsed in the time allotted on the last runs (all parsed, clean, after task 2) |
| `mix test`, run 1 | 3653 tests, 1 failure: a timeout in `planning_independence_contract_test.exs`; that file then passed alone (5/5) |
| `mix test`, run 2 | 3653 tests, 4 failures, all 60 s timeouts: the Credo config, formatter topology, Playwright fail-fast and planning independence contracts; each then passed alone |

Run 1 was on the final code except for the one-line test binding in 55d38f96d, which `coverage_live_test.exs` covers (69/0).

## Self-Check: PASSED

The nine commits are ancestors of HEAD, the created test file exists, and the coverage block classifies with no errors (D5 is left to plan 03).
