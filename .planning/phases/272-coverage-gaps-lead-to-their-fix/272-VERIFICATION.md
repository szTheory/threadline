---
phase: 272-coverage-gaps-lead-to-their-fix
verified: 2026-12-31T04:23:14Z
status: gaps_found
score: 6/7 must-haves verified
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
covered_digest: "v5:sha256:ee1cb1dcef137c9ea3a33b0a2a432dc7429c00f4fa524b859cf06ef6dfd2fa6c"
behavior_unverified: 0
overrides_applied: 0
re_verification:
  previous_status: gaps_found
  previous_score: 4/6
  gaps_closed:
    - "A switched-off partitioned table with a switched-off partition trigger can be followed to Covered"
    - "W1 on the page and in details.statements: the only trigger recording in replica sessions is no longer removed"
    - "W2: the page offers no command that would stop hiding a column the generated function hides"
    - "W3: two tables that both lack their primary_key index are fixed by one migration"
  gaps_remaining:
    - "W1 on the printed duplicate message: its last step resets ENABLE ALWAYS"
  regressions: []
gaps:
  - truth: "Following what mix threadline.health.coverage prints for a duplicate never records less than before"
    status: failed
    reason: "The message ends 'then mix threadline.gen.triggers --tables X to confirm the canonical trigger.' The statements before it fix the finding. That last step regenerates the trigger and function, which stops replica-session capture (ENABLE ALWAYS is reset) and drops before-values set up with --store-changed-from. health.coverage reports nothing afterwards in the reproduced cases."
    artifacts:
      - path: "lib/threadline/health/trigger_findings.ex"
        issue: "duplicate_fix/4 (line 408) appends the regenerate step after the statements, undoing the ENABLE ALWAYS the same function adds"
      - path: "test/threadline/health/trigger_findings_test.exs"
        issue: "line 644 asserts the sentence"
    missing:
      - "End the message after the statements (delete the 'then ... to confirm the canonical trigger.' clause) and update the asserting test"
---

# Phase 272: Coverage Gaps Lead to Their Fix - Verification Report

**Phase Goal:** An operator can go from a coverage gap to its cause, apply the fix outside the UI, and confirm the result
**Verified:** 2026-12-31T04:23:14Z, HEAD 18f5276a8
**Status:** gaps_found (one CLI message; the Coverage page passes)
**Re-verification:** Yes, final round. Scope: the delta since 8e69fd0ea and the last section of `272-REVIEW-FIX.md`.

## Verdict

The previous blocker, W2 and W3 are closed. W1 is closed on the page and in
`details.statements`, but not for someone who follows the printed message to the end.
The new finding flags nothing a release or generator option writes. No `DROP` printed by
`health.coverage` loses a record. The declared by-hand exception is acceptable.

One blocker: the last step of the duplicate message. The fix is one clause and one
assertion. The sentence dates from #52, before the phase, but this round added
`ENABLE ALWAYS` to the same message and the sentence undoes it.

## Goal Achievement

### Observable Truths

| # | Truth | Status | Evidence |
|---|-------|--------|----------|
| 1 | Each table that needs attention states its cause and a fix, or what to do by hand or change first; a fix is copyable; the UI runs nothing | VERIFIED | Both matrix files: 533 tests, 0 failures. The previous dead end now follows to all Covered |
| 2 | Warnings are visible while the schema can still show Ready | VERIFIED | `coverage_live_test.exs`, in the focused run |
| 3 | After applying a fix the operator can check again and sees the new verdict | VERIFIED | Fix-loop and matrix tests apply the copied text on PostgreSQL and re-render |
| 4 | A Covered table leads to its Timeline | VERIFIED | `coverage_live_test.exs`, same run |
| 5 | Storybook shows the screen situations and the walkthrough | VERIFIED | `storybook_stories_test.exs`: 63 tests, 0 failures |
| 6 | No text the page offers leaves a table recorded less or twice, or breaks a migration where the hand change is absent | VERIFIED | Matrix, all orders, ordinary and replica sessions, second database. One hand-edited-function case is warning W-c |
| 7 | Following `health.coverage` for a duplicate never records less than before | FAILED | See below |

**Score:** 6/7 truths verified (0 present, behavior-unverified)

### The gap

Reproduced on PostgreSQL 16 with the message exactly as printed. Each number is how many
records one write produced with the property in question.

| Setup (a hand-added second trigger in each) | Before | After the statements | After the last step | Findings left |
|---|---|---|---|---|
| Hand-added trigger `ENABLE ALWAYS` (the W1 setup): replica-session write | 1 | 1 | 0 | none |
| Threadline trigger `ENABLE ALWAYS`: replica-session write | 1 | 1 | 0 | none |
| `--store-changed-from`: update with before-values | 1 | 1 | 0 | none |

Across all 533 matrix setups, one finding at a time: the duplicate statements alone never
lost, doubled or unmasked anything. With the last step, 30 cases lost replica-session
capture, all with no finding left, and 9 lost before-values. No ordinary-session record
was lost. It needs a duplicate trigger plus a hand-set `ENABLE ALWAYS` or before-values
set by flag.

### Previous blocker and warnings

Each fix was also undone in memory (no file changed) to confirm the runs depend on it.

| Item | Now | Setups run | With the fix undone |
|---|---|---|---|
| Switched-off parent and partition | Closed: `top off, eu own_off` and `eu copy_off` end Covered | 113, 0 failures | 38 fail |
| W1 `ENABLE ALWAYS` lost | Closed on the page and in `details.statements`; open in the printed message (the gap) | 34 page setups, 0 failures | 6 fail |
| W2 mask removed from config | Closed on the page; CLI commands are W-a | 14, 0 failures | 8 fail |
| W3 two tables each pointing at the other | Closed | 3, 0 failures | 1 fails |

### `:capture_trigger_incomplete` on legitimate triggers

No false positive found.

- The current generator, with every option (`--store-changed-from`, `--except-columns`,
  `mask`, `exclude`, `primary_key`), on mixed-case, long and reserved names, a two-level
  partition tree, a partition-only capture and a partition attached afterwards: no
  finding of any kind.
- The trigger statement of 17 of the 20 release tags, v0.1.0 to v2.0.0, run on real
  tables: all are `AFTER INSERT OR UPDATE OR DELETE ... FOR EACH ROW`, no column list,
  no `WHEN`. None is flagged (releases before 0.11 get the expected legacy warning). The
  other three tags have the same `trigger_sql.ex` as a tested one.
- The new function reader reads the generated bodies of 16 release tags and HEAD
  correctly.

Upgraders do not turn red from this finding.

### `health.coverage` and `DROP`

`details.statements`, the message SQL and the message commands were applied finding by
finding in all 533 setups. No `DROP` lost a record, lost before-values or unmasked a
value. Where records stay doubled after one finding, another hand-added trigger is still
in place (W-b). Eight generated migrations carrying a `DROP` were refused by a guard and
rolled back (W-a). The same harness on the code at 8e69fd0ea found 559 violating cases
against 382 now, including 89 record losses from the old duplicate `DROP`s, all gone.

### The declared exception: 10 of 306 partition trees

**Acceptable.** The full 306-tree product was run: 0 violations, 72 trees end with a
by-hand row, and exactly 10 of those carry out a step first. All 72 have a hand-added
trigger on the partitioned table and none has Threadline's own. In the 10, the step is an
`ENABLE` of a switched-off copy on one partition. It only adds records, in every order.
The row then points at the parent, which points at the partition that says to fix it by
hand. Criterion 1 allows that. Nothing is left silent.

### Warnings

| # | Finding | Evidence | Suggested handling |
|---|---------|----------|--------------------|
| W-a | CLI command messages for `:pk_drift`, `:legacy_trigger_no_pk_args` and `:shared_capture_function` name a bare command where the page holds or covers it. 71 cases drop before-values set by flag. 7 store in clear a value that was hidden (a removed `mask:`/`exclude:`, or another table's rules; one is a per-statement trigger that had recorded no values). 73 stop the migration on a guard, which rolls back. In 14 of those the shared-function command can never succeed: a hand-added trigger still calls the function, and the hint asks for the tables already named. None is new since 8e69fd0ea; the guard dates from #52. **Read literally, the severity bar covers these too**; they are warnings here because the round is scoped to the delta. The fix report mentions only hand-edited triggers | Harness over 533 setups | Follow-up: apply the page's holds to the messages, or say which flags to repeat and which trigger to drop |
| W-b | Following one message alone can double records while a second hand-added trigger is in place (disabled, incomplete, key and legacy messages). All 191 such cases raise a duplicate finding afterwards, so none is silent | Same harness | Leave, or name the other trigger |
| W-c | The function reader misses a hand edit written with `=` instead of `:=`, or one that hides a column inside the `INSERT` values. With `=` the page offers the command and the column is stored in clear. It needs a hand-edited generated function, which is not a supported way to mask; before this round every hand edit got the command. CHANGELOG says an edited function gets none | `=` reproduced on the page; the `INSERT` form on the reader only | Treat any body that differs from the generated one as unknown, or soften the CHANGELOG line |
| W-d | On a shared-function fix, a table that hid a column only through the other table's function starts storing it, and the row does not name the column | `CaptureSetup.redaction_hold/6`; the matrix allows it (`unmask_ok`) | Name the columns in the row |
| W-e | The page's overlap sentence says "fix this by hand" without the CLI's "Keep it at one level" | `by_hand.ex` | Add the sentence |

### Advisory (New Scope, Unevidenced)

None.

### Required Artifacts and Key Links

| Artifact | Status | Details |
|----------|--------|---------|
| `health/capture_setup.ex` | VERIFIED | Fed by `TriggerCatalog.capture_setup/1`, used by findings and `Verdict` |
| `health/capture_function.ex` | VERIFIED, see W-c | Feeds `redacts` in the catalog |
| `health/finding_fix.ex`, `health/key_drift_findings.ex` | VERIFIED | Used by `TriggerFindings` |
| `health/trigger_findings.ex` | VERIFIED, one defect | The gap |
| `coverage/remediation.ex`, `fix_blocks.ex`, `by_hand.ex` | VERIFIED | Rendered rows in the matrix |
| `fix_matrix_partition_test.exs` | VERIFIED | 153 trees, part of the 533 |

### Behavioral Spot-Checks

PostgreSQL 16 in compose project `threadline-272` on port 5433, torn down afterwards.

| Check | Result | Status |
|-------|--------|--------|
| `fix_matrix_test.exs` and `fix_matrix_partition_test.exs` | 533 tests, 0 failures | PASS |
| Health, remediation, permission, doc contract, fix-loop, LiveView, public SQL, export contract, changelog files | 338 tests, 0 failures | PASS |
| Example app `storybook_stories_test.exs` | 63 tests, 0 failures | PASS |
| `mix format --check-formatted`, `mix credo --strict` | clean | PASS |

Not run here: the full suite and browser lane (CI is running them) and dialyzer.

### Requirements Coverage

| Requirement | Status | Evidence |
|-------------|--------|----------|
| COV-05 cause and fix or hand guidance; warnings visible | SATISFIED | Truths 1, 2, 6 |
| COV-06 check again; Covered leads to Timeline | SATISFIED | Truths 3 and 4 |

The roadmap wording question from the last round is settled: criterion 1 now allows a
by-hand row. The CAT-04 and FLOW-01 shares are covered by truth 5.

### Anti-Patterns Found

No `TBD`, `FIXME`, `XXX` or `TODO` marker in the files changed since 8e69fd0ea.

### Decision Coverage (warning)

21 of 22 trackable decisions are cited by shipped artifacts. D-22 is not: it was added
after the plans. It is implemented (`CaptureSetup`).

### Human Verification Required

None.

---

_Verified: 2026-12-31T04:23:14Z_
_Verifier: Claude (gsd-verifier)_

## Addendum: duplicate-message blocker closed

Checked by the orchestrating session, not by a fresh verifier. The duplicate message no longer ends with a `gen.triggers` step (`trigger_findings.ex`, `duplicate_fix/4`), so nothing resets the kept trigger's session mode or drops flag-set before-values. 677 health, coverage and contract tests ran; the only 2 failures asserted the removed sentence, were updated, and their file passed 44/44. W-a to W-e stay open in `deferred-items.md`.
