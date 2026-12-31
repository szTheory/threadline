---
phase: 272-coverage-gaps-lead-to-their-fix
verified: 2026-12-31T05:28:55Z
status: passed
score: 7/7 must-haves verified
covered_files:
  - ".planning/phases/272-coverage-gaps-lead-to-their-fix/272-01-PLAN.md"
  - ".planning/phases/272-coverage-gaps-lead-to-their-fix/272-01-SUMMARY.md"
  - ".planning/phases/272-coverage-gaps-lead-to-their-fix/272-02-PLAN.md"
  - ".planning/phases/272-coverage-gaps-lead-to-their-fix/272-02-SUMMARY.md"
  - ".planning/phases/272-coverage-gaps-lead-to-their-fix/272-03-PLAN.md"
  - ".planning/phases/272-coverage-gaps-lead-to-their-fix/272-03-SUMMARY.md"
  - "CHANGELOG.md"
  - "GLOSSARY.md"
  - "examples/threadline_phoenix/e2e/support/operator-ci-evidence.test.ts"
  - "examples/threadline_phoenix/e2e/support/operator-journey-inventory.json"
  - "examples/threadline_phoenix/e2e/tests/operator-accessibility.spec.ts"
  - "examples/threadline_phoenix/e2e/tests/operator-component-contracts.spec.ts"
  - "examples/threadline_phoenix/e2e/tests/operator-coverage-readiness.spec.ts"
  - "examples/threadline_phoenix/e2e/tests/operator-find-mobile.spec.ts"
  - "examples/threadline_phoenix/e2e/tests/operator-motion.spec.ts"
  - "examples/threadline_phoenix/e2e/tests/operator-responsive-mobile-first.spec.ts"
  - "examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts"
  - "examples/threadline_phoenix/e2e/tests/operator-timeline-investigation-flow.spec.ts"
  - "examples/threadline_phoenix/e2e/tests/operator-zoom-proof.spec.ts"
  - "examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/coverage_preview.ex"
  - "examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/fixtures.ex"
  - "examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/wrapper.ex"
  - "examples/threadline_phoenix/storybook/components/page/page_header.story.exs"
  - "examples/threadline_phoenix/storybook/screens/_.index.exs"
  - "examples/threadline_phoenix/storybook/screens/coverage/_.index.exs"
  - "examples/threadline_phoenix/storybook/screens/coverage/all_recorded.story.exs"
  - "examples/threadline_phoenix/storybook/screens/coverage/capture_off.story.exs"
  - "examples/threadline_phoenix/storybook/screens/coverage/couldnt_check.story.exs"
  - "examples/threadline_phoenix/storybook/screens/coverage/earlier_results.story.exs"
  - "examples/threadline_phoenix/storybook/screens/coverage/fix_by_hand.story.exs"
  - "examples/threadline_phoenix/storybook/screens/coverage/key_changed.story.exs"
  - "examples/threadline_phoenix/storybook/screens/coverage/long_names.story.exs"
  - "examples/threadline_phoenix/storybook/screens/coverage/no_primary_key.story.exs"
  - "examples/threadline_phoenix/storybook/screens/coverage/no_tables.story.exs"
  - "examples/threadline_phoenix/storybook/screens/coverage/not_enabled.story.exs"
  - "examples/threadline_phoenix/storybook/screens/coverage/not_recorded.story.exs"
  - "examples/threadline_phoenix/storybook/screens/coverage/partition_needs_fix.story.exs"
  - "examples/threadline_phoenix/storybook/screens/coverage/partitioned_not_recorded.story.exs"
  - "examples/threadline_phoenix/storybook/screens/coverage/recorded_twice.story.exs"
  - "examples/threadline_phoenix/storybook/screens/coverage/schema_not_found.story.exs"
  - "examples/threadline_phoenix/storybook/screens/coverage/shared_capture.story.exs"
  - "examples/threadline_phoenix/storybook/screens/coverage/with_warning.story.exs"
  - "examples/threadline_phoenix/storybook/sections/coverage_table.story.exs"
  - "examples/threadline_phoenix/storybook/user_flows/_.index.exs"
  - "examples/threadline_phoenix/storybook/user_flows/coverage_fix.story.exs"
  - "examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs"
  - "guides/domain-reference.md"
  - "guides/operator-surface.md"
  - "guides/production-checklist.md"
  - "guides/upgrading-to-0.11.md"
  - "lib/mix/tasks/threadline.verify_coverage.ex"
  - "lib/threadline/capture/primary_key_sql.ex"
  - "lib/threadline/health/capture_function.ex"
  - "lib/threadline/health/capture_setup.ex"
  - "lib/threadline/health/finding.ex"
  - "lib/threadline/health/finding_fix.ex"
  - "lib/threadline/health/fix_command.ex"
  - "lib/threadline/health/fix_sql.ex"
  - "lib/threadline/health/key_drift_findings.ex"
  - "lib/threadline/health/trigger_catalog.ex"
  - "lib/threadline/health/trigger_findings.ex"
  - "lib/threadline/health/verdict.ex"
  - "lib/threadline/operator_surface/components/surface_header.ex"
  - "lib/threadline/operator_surface/coverage/by_hand.ex"
  - "lib/threadline/operator_surface/coverage/fix_blocks.ex"
  - "lib/threadline/operator_surface/coverage/remediation.ex"
  - "lib/threadline/operator_surface/live/coverage_live.ex"
  - "lib/threadline/operator_surface/live/coverage_live/components.ex"
  - "lib/threadline/operator_surface/live/coverage_live/page.ex"
  - "lib/threadline/operator_surface/live/coverage_live/rows.ex"
  - "lib/threadline/operator_surface/live/policy_redaction_live.ex"
  - "lib/threadline/operator_surface/presentation.ex"
  - "lib/threadline/operator_surface/style/07a_find_primitives.css"
  - "lib/threadline/operator_surface/style/09_responsive.css"
  - "test/fixtures/operator_surface/route-inventory.json"
  - "test/fixtures/operator_surface/source-surface-checklist.json"
  - "test/fixtures/style/README.md"
  - "test/fixtures/style/operator_surface.css"
  - "test/partition_weights.txt"
  - "test/partition_weights_latest.txt"
  - "test/partition_weights_min.txt"
  - "test/support/coverage_fix_matrix.ex"
  - "test/support/coverage_fix_scenarios.ex"
  - "test/threadline/capture/public_sql_contract_test.exs"
  - "test/threadline/export_public_contract_test.exs"
  - "test/threadline/health/trigger_findings_test.exs"
  - "test/threadline/health/verdict_agreement_test.exs"
  - "test/threadline/health/verdict_test.exs"
  - "test/threadline/operator_surface/coverage/denied_access_test.exs"
  - "test/threadline/operator_surface/coverage/fix_matrix_partition_test.exs"
  - "test/threadline/operator_surface/coverage/fix_matrix_test.exs"
  - "test/threadline/operator_surface/coverage/remediation_test.exs"
  - "test/threadline/operator_surface/coverage_doc_contract_test.exs"
  - "test/threadline/operator_surface/live/coverage_fix_loop_test.exs"
  - "test/threadline/operator_surface/live/coverage_live_test.exs"
  - "test/threadline/operator_surface/live/policy_redaction_live_test.exs"
  - "test/threadline/operator_surface/presentation_test.exs"
  - "test/threadline/operator_surface/style_byte_lock_test.exs"
  - "test/threadline/operator_surface/style_contract_test.exs"
covered_digest: "v5:sha256:2ebcb290046de7303f09af7cb381a6c08566eb6e49e24c3aa858a73e433ed4e2"
behavior_unverified: 0
overrides_applied: 0
re_verification:
  previous_status: gaps_found
  previous_score: 6/7
  gaps_closed:
    - "Following what mix threadline.health.coverage prints for a duplicate never records less than before"
  gaps_remaining: []
  regressions: []
---

# Phase 272: Coverage Gaps Lead to Their Fix - Verification Report

**Phase Goal:** An operator can go from a coverage gap to its cause, apply the fix outside the UI, and confirm the result
**Verified:** 2026-12-31T05:28:55Z, HEAD b84f1aba2
**Status:** passed, with warnings
**Re-verification:** Yes, closing round. Scope: the two source commits since the last round, `ef1edb2c5` and `c6c7a4ca3`.

## Verdict

The blocker is closed. The printed duplicate message ends at its statements, and running
them on PostgreSQL lost no record and no before-values in any setup tried.

One new warning, W-f: two guide tables still tell the operator to regenerate after the
`DROP`, which is the step removed from the message. It should be fixed before the next
release. W-a to W-e stay deferred.

## Goal Achievement

### Observable Truths

Truths 1 to 6 are carried from the last full round (HEAD 18f5276a8) and were not audited
again. The only `lib/` change since then is the duplicate message string, and CI passed on
`c6c7a4ca3`.

| # | Truth | Status | Evidence |
|---|-------|--------|----------|
| 1 | Each table that needs attention states its cause and a fix, or what to do by hand or change first; a fix is copyable; the UI runs nothing | VERIFIED | Carried: both fix matrices, 533 tests, 0 failures |
| 2 | Warnings are visible while the schema can still show Ready | VERIFIED | Carried: `coverage_live_test.exs` |
| 3 | After applying a fix the operator can check again and sees the new verdict | VERIFIED | Carried: fix-loop and matrix tests on PostgreSQL |
| 4 | A Covered table leads to its Timeline | VERIFIED | Carried: `coverage_live_test.exs` |
| 5 | Storybook shows the screen situations and the walkthrough | VERIFIED | Carried: `storybook_stories_test.exs`, 63 tests, 0 failures |
| 6 | No text the page offers leaves a table recorded less or twice, or breaks a migration where the hand change is absent | VERIFIED | Carried. The page builds from `details.statements`, which did not change |
| 7 | Following what `health.coverage` prints for a duplicate never records less than before | VERIFIED | Run here, below |

**Score:** 7/7 truths verified (0 present, behavior-unverified)

### The closed blocker

Each setup is a table with Threadline's trigger and a second one added by hand. The finding
was built by `Threadline.Health.trigger_findings/1` and its statements run exactly as
printed. Numbers are records from one update with the property named. The last column is a
control: the statements plus the removed regenerate step, simulated with the generator's
trigger SQL.

| Setup | Counted | Before | After the statements | Control |
|-------|---------|--------|----------------------|---------|
| Hand-added trigger `ENABLE ALWAYS` | replica session | 1 | 1 | 0 |
| Threadline trigger `ENABLE ALWAYS` | replica session | 1 | 1 | 0 |
| Both `ENABLE ALWAYS` | replica session | 2 | 1 | 0 |
| `--store-changed-from`, second trigger on the default function | with before-values | 1 | 1 | 0 |
| `--store-changed-from`, second trigger on the same function | with before-values | 2 | 1 | 0 |
| `--store-changed-from`, Threadline trigger `ENABLE ALWAYS` | replica, with before-values | 1 | 1 | 0 |
| `--store-changed-from`, hand-added trigger `ENABLE ALWAYS` | replica, with before-values | 0 | 1 | 0 |
| Threadline trigger disabled, hand-added `ENABLE ALWAYS` | replica session | 1 | 1 | 0 |
| Threadline trigger replica-only | replica session | 1 | 1 | 0 |

A drop from 2 to 1 is the duplicate going away. No setup had a finding left afterwards, and
no message named `gen.triggers`.

- **Other message branch** (no Threadline trigger, two added by hand, one `ENABLE ALWAYS`):
  it still names `gen.triggers`, because nothing else can create the trigger, and adds
  `ENABLE ALWAYS`. Replica-session records 1 to 1, no findings left. It is offered only
  when every trigger calls the default function, so no before-values are at stake.
- **Nothing the removed step was needed to repair:** where Threadline's trigger is
  `INSERT` only, has a `WHEN` condition or has a column list, the message says to fix it by
  hand and offers no statements.

### What the two commits change

| Commit | Change | Result |
|--------|--------|--------|
| `ef1edb2c5` | `duplicate_fix/4` drops the appended clause; its tests assert the new sentence and refute `gen.triggers`; two planning notes | Closes the blocker. One assertion now appears twice in a row (info) |
| `c6c7a4ca3` | A browser spec waits for LiveView to connect before measuring rows | Test only; the assertions are unchanged |

PR #129 (squash `9d2ae2cfe`) has the same tree as `c6c7a4ca3`, and its 17 checks all read
SUCCESS.

### Warnings

#### W-f (new): two guides still give the removed step

| File | What the row says |
|------|-------------------|
| `guides/domain-reference.md:270` | `DROP TRIGGER ...`, then `mix threadline.gen.triggers --tables <schema.table>` |
| `guides/upgrading-to-0.11.md:113` | "Drop the extra trigger(s) the finding names, then regenerate and migrate" |

Run here in the `domain-reference.md` order: with a hand-added `ENABLE ALWAYS` trigger,
replica-session records went from 1 to 0; with flag-set before-values, records carrying
them went from 1 to 0. No finding remained in either case. The upgrading row prescribes the
same order and was not run separately.

Both rows had this step before the last round, which did not check the guides. Since
`ef1edb2c5` they also disagree with the message.

It is a warning and not a blocker: no success criterion or plan must-have covers these
tables, the page and the command line are right, and the loss needs a hand-set
`ENABLE ALWAYS` or flag-set before-values, as in W-a.

Fix: end both rows at the `DROP`, keeping "generate first" only for the case with no
Threadline trigger. Both files are in `covered_files`, so editing them makes this report
read `stale`.

#### W-a to W-e (carried, deferred, not re-run)

Recorded in `deferred-items.md`.

| # | Finding |
|---|---------|
| W-a | Command-line messages for key, legacy and shared-function findings name a bare command where the page holds it: it can drop flag-set before-values, store a hidden value in clear, or write a migration a guard refuses |
| W-b | Following one message alone can double records while a second hand-added trigger is in place; a duplicate finding then says so |
| W-c | The function reader misses a hand edit written with `=`, or one inside the `INSERT` values, in a generated function |
| W-d | A shared-function fix can start storing a column hidden only through the other table's function, without naming it |
| W-e | The page's overlap sentence lacks the command line's "Keep it at one level" |

Also open in `deferred-items.md`, and not from this phase: the coverage poll closes open
disclosures on other operator pages.

### Advisory (New Scope, Unevidenced)

None.

### Required Artifacts and Key Links

| Artifact | Status | Details |
|----------|--------|---------|
| `health/trigger_findings.ex` | VERIFIED | The last round's defect is gone |
| `health/capture_setup.ex`, `finding_fix.ex`, `fix_sql.ex` | VERIFIED | Decide when a duplicate gets statements; unchanged |
| `health/capture_function.ex` | VERIFIED, see W-c | Carried |
| `health/key_drift_findings.ex` | VERIFIED, see W-a | Carried |
| `coverage/remediation.ex`, `fix_blocks.ex`, `by_hand.ex` | VERIFIED | Carried |

### Behavioral Spot-Checks

PostgreSQL 16 in compose project `threadline-272` on port 5433, torn down afterwards.

| Check | Result | Status |
|-------|--------|--------|
| Message statements run and counted (table above) | No loss in 9 setups and the other branch | PASS |
| Control with the removed step | Loses replica-session records or before-values | PASS (the harness detects the loss) |
| `trigger_findings_test.exs`, `verdict_test.exs`, `verdict_agreement_test.exs`, `coverage_doc_contract_test.exs` | 123 tests, 0 failures | PASS |
| `mix format --check-formatted` on the two changed Elixir files | clean | PASS |

Not run here: the full suite, the browser lanes, Credo and Dialyzer. All passed in CI on
`c6c7a4ca3`.

### Test Quality Audit (delta only)

`trigger_findings_test.exs`: 44 active, none skipped, expected sentences written as
literals. No committed test runs a plain-table duplicate message in a replica session or
with before-values; the exact sentence and `refute ... "gen.triggers"` are what stop the
step returning. `verdict_test.exs` does run message statements and count records, for
partition duplicates.

### Requirements Coverage

| Requirement | Status | Evidence |
|-------------|--------|----------|
| COV-05 cause and fix or hand guidance; warnings visible | SATISFIED | Truths 1, 2, 6, 7 |
| COV-06 check again; Covered leads to Timeline | SATISFIED | Truths 3 and 4 |

### Anti-Patterns Found

No `TBD`, `FIXME`, `XXX` or `TODO` marker in the three changed source files.

### Decision Coverage (warning)

21 of 22 trackable decisions are cited by shipped artifacts. D-22 is not: it was added
after the plans. It is implemented (`CaptureSetup`).

### Human Verification Required

None.

## Earlier Rounds

| Round | HEAD or commit of report | Status | Score | What was open |
|-------|--------------------------|--------|-------|---------------|
| 1 | `dcdd86eea` | gaps_found | 4/6 | Fixes that did not match their cause, or left a table recorded less or twice |
| 2 | `8e69fd0ea` | gaps_found | 4/6 | A dead end on switched-off partition trees, plus W1 to W3 |
| 3 | `7cb75e4f5` | gaps_found | 6/7 | One blocker: the last step of the printed duplicate message |
| 4 | this report | passed | 7/7 | Warnings only |

After round 3, `ef1edb2c5` added a short addendum by the orchestrating session saying the
blocker was closed. This report replaces it with an independent run.

---

_Verified: 2026-12-31T05:28:55Z_
_Verifier: Claude (gsd-verifier)_
