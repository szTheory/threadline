---
phase: 272-coverage-gaps-lead-to-their-fix
verified: 2026-12-30T21:45:33Z
status: gaps_found
score: 4/6 must-haves verified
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
  - "lib/mix/tasks/threadline.verify_coverage.ex"
  - "lib/threadline/health/fix_command.ex"
  - "lib/threadline/health/fix_sql.ex"
  - "lib/threadline/health/trigger_catalog.ex"
  - "lib/threadline/health/trigger_findings.ex"
  - "lib/threadline/health/verdict.ex"
  - "lib/threadline/operator_surface/components/surface_header.ex"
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
  - "test/threadline/health/trigger_findings_test.exs"
  - "test/threadline/health/verdict_agreement_test.exs"
  - "test/threadline/health/verdict_test.exs"
  - "test/threadline/operator_surface/coverage/denied_access_test.exs"
  - "test/threadline/operator_surface/coverage/remediation_test.exs"
  - "test/threadline/operator_surface/coverage_doc_contract_test.exs"
  - "test/threadline/operator_surface/live/coverage_fix_loop_test.exs"
  - "test/threadline/operator_surface/live/coverage_live_test.exs"
  - "test/threadline/operator_surface/live/policy_redaction_live_test.exs"
  - "test/threadline/operator_surface/presentation_test.exs"
  - "test/threadline/operator_surface/style_byte_lock_test.exs"
  - "test/threadline/operator_surface/style_contract_test.exs"
covered_digest: "v5:sha256:16c8ac9183c4428cc963338264a991467eca0a081387ae203ff47f1af3bd9474"
behavior_unverified: 0
overrides_applied: 0
gaps:
  - truth: "Each table that needs attention states its cause and a copyable fix that matches that cause (roadmap SC1, COV-05, D-20)"
    status: failed
    reason: "For tables that share a capture function, with a hand-named trigger on one of them and capture rules for the function's owner in :trigger_capture, the offered migration fails in the database the operator is looking at. The generator's owner guard raises before the pasted DROP TRIGGER at the end of def up runs. Both rows offer the same failing fix, so there is no way through from the page."
    artifacts:
      - path: "lib/threadline/operator_surface/coverage/fix_blocks.ex"
        issue: "at_end/1 places the sharer's trigger drop after every generated statement, including function_owner_guard"
      - path: "lib/threadline/operator_surface/coverage/remediation.ex"
        issue: "group_drops/2 adds removals that can only run after the guard has already raised"
      - path: "lib/mix/tasks/threadline.gen.triggers.ex"
        issue: "migration_content/3 orders functions, triggers, owner guard, retire (lines 479-487)"
      - path: "test/threadline/operator_surface/live/coverage_fix_loop_test.exs"
        issue: "The shared hand-trigger test (line 808) builds the owner's per-table function with no :trigger_capture entry, so the regenerated migration is default mode and has no guard"
    missing:
      - "For a table the same command generates capture for, the drop has to run before the owner guard. Tried on PostgreSQL 16: a plain DROP TRIGGER IF EXISTS pasted at the start of def up migrates and records each write once."
      - "Fix-loop cases with :trigger_capture rules on the owner (mask, and store_changed_from), and with --store-changed-from added to the command as the row says"
  - truth: "No offered command or migration code leaves a table recorded less or twice, or fails where the hand-added trigger does not exist"
    status: partial
    reason: "Holds for plain tables. Breaks in partition trees where the page lists or orders rows so that one row's fix is right only after another's, or only for this database. The combinations are narrow; see the adversarial table."
    artifacts:
      - path: "lib/threadline/operator_surface/coverage/remediation.ex"
        issue: "Partition row drops the partition's own trigger in favour of a hand-named parent trigger (guarded, so a no-op elsewhere); the parent row's later migration then does not drop it, and another database records the partition twice"
      - path: "lib/threadline/health/trigger_findings.ex"
        issue: "A parent's ENABLE or DROP does not look at the state of each partition below it"
    missing:
      - "When the trigger a partition copies is hand-named, send the partition row to the parent, so one migration adds the parent's capture and drops both"
      - "Offer no parent removal while a partition's copy of the kept trigger is switched off, and no parent ENABLE that doubles a partition with its own capture, or point at the partition first"
---

# Phase 272: Coverage Gaps Lead to Their Fix - Verification Report

**Phase Goal:** An operator can go from a coverage gap to its cause, apply the fix outside the UI, and confirm the result
**Verified:** 2026-12-30T21:45:33Z
**Status:** gaps_found
**Re-verification:** No, initial verification (HEAD 78928a952, review fixes included)

## Goal Achievement

The loop works for every single-table cause and for the ordinary partition cases. It
does not work for one of the causes the page names: shared capture with a hand-named
trigger, when the function's owner has capture rules.

### Observable Truths

| # | Truth | Status | Evidence |
|---|-------|--------|----------|
| 1 | Each table that needs attention states its cause and a copyable fix that matches it; the UI runs nothing | FAILED | Causes render and the UI only reads (`coverage_live_test.exs` query telemetry). The shared-capture fix fails to migrate, gap 1 |
| 2 | Warnings are visible while the schema can still show Ready | VERIFIED | `coverage_live_test.exs` "stays Covered, shows why, and leaves the schema Ready": Covered and Warning chips, header Ready, card sentence. Passed |
| 3 | After applying a fix the operator can check again and sees the new verdict | VERIFIED | Fix-loop test applies the copied text on PostgreSQL, selects Check again, reads Covered and Ready. Passed; repeated in the scenarios below |
| 4 | A Covered table leads to its Timeline | VERIFIED | "View activity lists only the records of that schema" follows the link to the right transaction. A partitioned parent has no link and says why (D-14); its partitions link |
| 5 | Storybook shows the new screen situations and the walkthrough | VERIFIED | 16 stories plus `user_flows/coverage_fix.story.exs`, all rendering the production `Page.body` from `Verdict.build` fixtures. `storybook_stories_test.exs`: 62 tests, 0 failures. Browser rendering not run here |
| 6 | No offered text leaves a table recorded less or twice, or fails where the hand-added trigger is absent | FAILED | Holds for plain tables; breaks in partition-tree combinations, gap 2 |

**Score:** 4/6 truths verified (0 present, behavior-unverified)

### Gap 1: the offered shared-capture fix does not migrate (BLOCKER)

Reproduced through the mounted page by copying the phase's own test "a hand-named
trigger on one is dropped by the same migration" and adding one line of config:

```elixir
Application.put_env(:threadline, :trigger_capture,
  tables: %{"coverage_fix_loop.accounts" => [store_changed_from: true]})
```

Result: `Postgrex.Error P0001: triggers on coverage_fix_loop.orders also use the capture
function of coverage_fix_loop.accounts`. The hint tells the operator to run the command
they just ran, "or regenerate orders first". Doing that leaves `orders` recording each
write twice, and regenerating `accounts` afterwards is still refused.

The same failure occurs:

- with `mask` or `exclude` on the owner, followed from either row;
- when the owner's function was installed by `mix threadline.gen.triggers` itself;
- when the sharer also has its own trigger (it stays at 2 records per write);
- with no config at all, once the operator adds `--store-changed-from` as the row says.

With the hand-named trigger present, the fix migrates only for an owner with no
configured rules and no added flag. That moves the owner to the default capture
function, which stops recording `changed_from`.

Nothing is damaged (the transaction rolls back), but the row cannot be resolved by
following it. A per-table function exists only because a table was given capture rules,
so configured rules are the normal case for this cause. CR-03 in `272-REVIEW-FIX.md`
is therefore only partly fixed.

### Gap 2 and other adversarial results

Each was run on PostgreSQL 16 with the row's own text, used as the line under it says.
Records per write are for the named table.

| Setup | What was followed | Result | Severity |
|-------|-------------------|--------|----------|
| Partition captured by migration; hand-named trigger on the parent in this database only | Partition row (the parent row offers only a pointer), then parent row | Here 1. On a database with only the migrations: `events_eu` 1 -> 2 | Gap 2 |
| Parent and partitions captured; one partition's copy switched off; hand-named trigger on the parent records it | Parent row (listed first) | `events_eu` 1 -> 0 until the partition row is followed too | Gap 2 |
| Parent trigger switched off; partition has its own capture | Parent row (listed first) | `events_eu` 1 -> 2 until the partition row is followed | Gap 2 |
| Threadline's own trigger hand-edited with `UPDATE OF` or `WHEN`, plus a full hand-named one | The duplicate row | Updates 1 -> 0 and the row reads Covered. Stated as a limit in `272-REVIEW-FIX.md` | Warning |
| `primary_key:` with no index, only a hand-named trigger | Index SQL (this database), then command and drop | Fine here; on another database the second migration stops with "no unique index" | Warning |
| Hand trigger named like `x$threadline$y` | The duplicate row | Migration syntax error: the name ends the `DO $threadline$` quote | Warning (contrived, but injection-shaped) |

Held up (each migrated, recorded once, and where a hand-added trigger was involved also
migrated and recorded once on a database without it): own plus extra trigger; hand-named
only; two hand-named; own trigger off or replica-only plus an extra; disabled hand-named
only; key drift with an extra or on a lone hand-named trigger; a partition's hand-named
trigger under a captured parent; a three-level tree; a partition in another schema;
63-byte, reserved-word, mixed-case and leading-underscore names; legacy shared function
with both triggers canonical.

Also held, run on this database only: extra trigger names with pipes, quotes,
backslashes, `#{`, `"""`, semicolons, non-ASCII characters and 63 bytes.

### The CLI leftover in 272-REVIEW-FIX.md: not a phase gap

Confirmed: after following only the message for `:pk_drift`,
`:legacy_trigger_no_pk_args` or `:shared_capture_function` on a hand-named trigger, the
table records each write twice. It is not counted against this phase because:

- the message text predates the phase (at 086728600 it named only the command);
- the success criteria and COV-05 are about the page, which adds the drop itself and
  does not send the operator to the CLI for these codes;
- the next check reports the duplicate with its `DROP TRIGGER`, which resolves the
  double recording.

It is still worth a follow-up (WARNING): for the legacy warning, following the message
turns a non-blocking warning into a duplicate error, and with owner capture rules the
shared command fails on the same guard as gap 1. Neither suggestion in the generator's
hint gets past it.

### Required Artifacts

| Artifact | Expected | Status | Details |
|----------|----------|--------|---------|
| `coverage/remediation.ex`, `coverage/fix_blocks.ex` | Cause copy and fix shape per row | VERIFIED, one defect | Used by `rows.ex`; gap 1 |
| `health/fix_command.ex` | One rule for offering a command | VERIFIED | Used by remediation and finding messages |
| `health/fix_sql.ex` | Guarded migration SQL | VERIFIED | Guards behaved as written except the dollar-quote name |
| `health/trigger_catalog.ex` | Table facts per schema | VERIFIED | Read inside `Verdict.fetch` |
| `coverage_live/page.ex` | Shared page body | VERIFIED | Used by the LiveView and the stories |
| `user_flows/coverage_fix.story.exs` | Walkthrough | VERIFIED | Renders in the story tests |

### Key Link Verification

`verify.key-links` reported "not referenced" for all six because Elixir refers to module
aliases, not paths. Checked by reading the source:

| From | To | Status |
|------|----|--------|
| finding `details.statements` | `FixBlocks.finding_statements/2` | WIRED |
| `remediation.ex` | `FixCommand.command/1` | WIRED |
| `rows.ex` | `Remediation.for_entry/2` | WIRED |
| `verdict.ex` | `TriggerCatalog.table_facts/2` | WIRED |
| Coverage stories | `Page.body` through `CoveragePreview` | WIRED |
| story fixtures | `Verdict.build` and finding constructors | WIRED |

### Data-Flow Trace

Rows come from `Snapshot` -> `Verdict.fetch` -> catalog queries on the connected
database. Copy values are `block.value` from that entry. FLOWING.

### Behavioral Spot-Checks

PostgreSQL 16 in compose project `threadline-272` on port 5433.

| Check | Result | Status |
|-------|--------|--------|
| `mix verify.test` | 3684 tests, 32 properties, 1 failure, 3 excluded. The failure was a leftover temp directory (`File.mkdir!` already exists) in `planning_independence_contract_test.exs` | see next row |
| That file alone | 5 tests, 0 failures | PASS |
| Coverage, health and doc-contract files | 280 tests, 0 failures | PASS |
| Example app `storybook_stories_test.exs` | 62 tests, 0 failures | PASS |
| `mix verify.format`, `mix verify.credo` | clean | PASS |
| Browser lane (poll, 390px, keyboard, both themes) | not run, CI owns it | SKIP (not run) |

### Probe Execution

No probes declared for this phase.

### Requirements Coverage

| Requirement | Source Plan | Status | Evidence |
|-------------|-------------|--------|----------|
| COV-05 cause and matching copyable fix; warnings visible | 272-01, 272-02, 272-03 | BLOCKED | Gap 1. REQUIREMENTS.md already marks it Complete |
| COV-06 check again; Covered leads to Timeline | 272-01, 272-02, 272-03 | SATISFIED | Truths 3 and 4 |

No orphaned requirement IDs. The CAT-04 and FLOW-01 shares are covered by truth 5.

### Test Quality Audit

No skipped tests in the coverage, health or story files. The fix-loop test uses real
PostgreSQL and behavioral assertions. One test passes without exercising what its name
claims in the normal setup: the shared hand-trigger case (line 808), see gap 1. No test
covers the owner guard refusing an offered migration.

### Anti-Patterns Found

No `TBD`, `FIXME`, `XXX`, `TODO` or placeholder marker in lines the phase added.
`guides/operator-surface.md` line 407 says each row gives text "that runs as written",
which gap 1 makes untrue.

### Decision Coverage

All trackable CONTEXT.md decisions are honored by shipped artifacts (21/21).

### Human Verification Required

None. The unrun browser checks are automated and belong to CI.

### Gaps Summary

Gap 1 should block: one of the page's named causes offers a fix that cannot be applied.
It is small to close (where the drop goes, plus the missing test cases).

Gap 2 covers narrow partition-tree combinations. All are visible to a later check and
two recover by following the other row, but they break the stated safety bar. Fix them,
or accept them with an override naming who accepted and why.

---

_Verified: 2026-12-30T21:45:33Z_
_Verifier: Claude (gsd-verifier)_
