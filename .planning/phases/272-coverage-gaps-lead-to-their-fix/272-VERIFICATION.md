---
phase: 272-coverage-gaps-lead-to-their-fix
verified: 2026-12-31T00:10:50Z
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
  - "lib/mix/tasks/threadline.verify_coverage.ex"
  - "lib/threadline/capture/primary_key_sql.ex"
  - "lib/threadline/health/capture_setup.ex"
  - "lib/threadline/health/fix_command.ex"
  - "lib/threadline/health/fix_sql.ex"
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
  - "test/threadline/health/trigger_findings_test.exs"
  - "test/threadline/health/verdict_agreement_test.exs"
  - "test/threadline/health/verdict_test.exs"
  - "test/threadline/operator_surface/coverage/denied_access_test.exs"
  - "test/threadline/operator_surface/coverage/fix_matrix_test.exs"
  - "test/threadline/operator_surface/coverage/remediation_test.exs"
  - "test/threadline/operator_surface/coverage_doc_contract_test.exs"
  - "test/threadline/operator_surface/live/coverage_fix_loop_test.exs"
  - "test/threadline/operator_surface/live/coverage_live_test.exs"
  - "test/threadline/operator_surface/live/policy_redaction_live_test.exs"
  - "test/threadline/operator_surface/presentation_test.exs"
  - "test/threadline/operator_surface/style_byte_lock_test.exs"
  - "test/threadline/operator_surface/style_contract_test.exs"
covered_digest: "v5:sha256:c9397c9061c202f077c39066e544a5766c6d66845e2f6b1c1480cb01e57977d8"
behavior_unverified: 0
overrides_applied: 0
re_verification:
  previous_status: gaps_found
  previous_score: 4/6
  gaps_closed:
    - "Shared capture with a hand-named trigger no longer offers a migration that the owner guard refuses"
    - "No offered fix in a partition tree loses or doubles records, or fails where the hand-added trigger is absent"
  gaps_remaining: []
  regressions:
    - "A switched-off partitioned table with a switched-off partition trigger now has no way forward on the page"
gaps:
  - truth: "Each table that needs attention states its cause and a copyable fix that matches that cause (roadmap SC1, COV-05)"
    status: failed
    reason: "When a partitioned table's Threadline trigger is switched off or replica-only and a partition has its own trigger that is also off or replica-only, the parent row says to fix the partition first, the partition row offers a migration whose guard matches nothing, and the other partitions point at the parent. Following the page changes nothing, so writes stay unrecorded. The gap closure introduced this."
    artifacts:
      - path: "lib/threadline/health/trigger_findings.ex"
        issue: "inherited_duplicate turns the switched-off copy on only when an own trigger fires, while the drop it offers requires the copy to fire"
      - path: "lib/threadline/health/capture_setup.ex"
        issue: "under_parent allows that fix; above_partitions holds the parent with :partition_first until the partition is resolved"
      - path: "test/support/coverage_fix_scenarios.ex"
        issue: "'partitions: top off, eu own_off' and 'eu copy_off' are enumerated as :safe, so a text that does nothing passes"
    missing:
      - "Turn the switched-off copy on before dropping the partition's own triggers whether or not one of them fires, or give the parent row its ENABLE, or say to fix it by hand"
      - "In the matrix, require every offered text to change the page, and every Needs a fix row to end with something the reader can do"
---

# Phase 272: Coverage Gaps Lead to Their Fix - Verification Report

**Phase Goal:** An operator can go from a coverage gap to its cause, apply the fix outside the UI, and confirm the result
**Verified:** 2026-12-31T00:10:50Z
**Status:** gaps_found
**Re-verification:** Yes, after gap closure (HEAD 79efbb29f)

## Goal Achievement

Both previous gaps are closed: no setup tried here has an offered fix that loses or
doubles records in an ordinary session, or whose migration fails where the hand-added
trigger is absent. One new defect came with the closure: a partition-tree state that
the page can no longer lead out of.

### Observable Truths

| # | Truth | Status | Evidence |
|---|-------|--------|----------|
| 1 | Each table that needs attention states its cause and a copyable fix that matches it; the UI runs nothing | FAILED | Holds except for the dead end below (see also W3). Read-only queries confirmed by `coverage_live_test.exs` |
| 2 | Warnings are visible while the schema can still show Ready | VERIFIED | `coverage_live_test.exs`, in the 286 focused tests, 0 failures |
| 3 | After applying a fix the operator can check again and sees the new verdict | VERIFIED | Fix-loop and matrix tests apply the copied text on PostgreSQL and re-render |
| 4 | A Covered table leads to its Timeline | VERIFIED | `coverage_live_test.exs`, same run |
| 5 | Storybook shows the new screen situations and the walkthrough | VERIFIED | `storybook_stories_test.exs`: 63 tests, 0 failures, including `fix_by_hand` |
| 6 | No offered text leaves a table recorded less or twice, or fails where the hand-added trigger is absent | UNCERTAIN | Holds on every setup tried for ordinary writes. One exception in replica sessions, warning W1 |

**Score:** 4/6 truths verified (0 present, behavior-unverified)

### The gap: a switched-off tree with no way forward (BLOCKER)

Setup: `events` is captured, `events_eu` also has its own trigger, and both are
switched off (matrix scenario `partitions: top off, eu own_off`).

| Row | What it says | Following it |
|-----|--------------|--------------|
| `events` | Capture is switched off. Fix partition `events_eu` first | nothing to copy |
| `events_eu` | Its own capture on top of its parent's. Migration code that drops it | runs, changes nothing |
| `events_us` | Fix `events` | points back |

Writes to every partition stay unrecorded. The partition's `DROP` is guarded on the
parent's copy firing, which it does not, and `inherited_duplicate` adds the `ENABLE`
only when the partition's own trigger fires (`trigger_findings.ex`).

Extent, on PostgreSQL 16:

- A cross product of 342 partition trees had 72 dead ends. They are exactly the 72
  trees where the parent's Threadline trigger is off or replica-only and at least one
  partition has its own trigger (Threadline's or hand-added) off or replica-only. The
  other 270 had none.
- Two of them are in the matrix's own enumeration.
- Three hand-written variants that are dead ends now all reached Covered by following
  the page on the code before the closure (`dcdd86eea`). The parent row offered its
  `ENABLE` then.

Tried on a scratch copy: removing the "an own trigger fires" condition from the
`turn_on` rule in `inherited_duplicate` left no violation and no dead end on 15 trees
sampled from the 72.

This state needs a redundant partition trigger and two switch-offs, so it is narrow.
It blocks because the page gives a text that cannot work, for a state where nothing is
being recorded.

### Previous gaps and safety-bar breaks

| Previous break | Now |
|----------------|-----|
| Shared capture with a hand-named trigger: offered migration stopped on the owner guard | Closed. No command; the row says to fix it by hand. 196 shared-function combinations: no violation, no dead end |
| Partition row drops its trigger for a hand-named parent trigger; other database then records twice | Closed. By hand |
| One partition's copy off under a hand-named parent trigger: parent row lost writes | Closed. By hand (`:beside_partitions`) |
| Parent off, partition has its own firing trigger: parent row doubled | Closed. Parent waits for the partition, whose text turns the copy on and drops its own |
| `UPDATE OF` or `WHEN` on Threadline's trigger plus a full hand-named one lost updates | Closed. By hand (`:altered`) |
| `primary_key:` without index on a hand-named trigger failed elsewhere | Closed. Index code is in the migration; matrix runs it elsewhere |
| Trigger name containing `$threadline$` broke the migration | Closed. The dollar tag is chosen to be absent from the body |

### The matrix test

`fix_matrix_test.exs`: 294 tests, 0 failures. It does what the fix report says:

- **Other database:** `elsewhere/2` drops the schemas, replays only the `:both` steps
  and runs the written migrations through `Ecto.Migrator`. Checked by mutation: an
  unguarded `DROP TRIGGER` fails it with "trigger does not exist".
- **Counts:** after each row it inserts, updates and deletes in every table and counts
  per operation. 245 of 294 setups start with a counted update or delete and 84 start
  doubled. A mutated generator that dropped `OR UPDATE` was caught.

What it cannot see:

| Blind spot | Consequence |
|------------|-------------|
| A `:safe` setup need not progress | A text that does nothing passes. This hid the gap |
| Rows saying "First" or "too before you run this" are never followed | Warning W3 |
| Writes run with the origin role only | Warning W1 |
| Stored values are not compared, only whether before-values exist | Warning W2 |

### Setups outside the enumeration

Held to the matrix's own bar plus a dead-end check: 64 single-table, 196 shared and
342 partition combinations, plus about 35 hand-written setups (public and mixed-case
schemas, expected-gap parents, borrowed and chained functions, redaction config). No
cross-product combination broke the bar. The hand-written ones found W1 to W3.

| # | Severity | Finding | Suggested handling |
|---|----------|---------|--------------------|
| W1 | Warning | A hand-added second trigger set `ENABLE ALWAYS` is the only one recording in replica sessions. The offered drop removes it (`drop_beside` accepts a kept trigger in `O` mode). Replica-session writes recorded before: 3, after: 0 | Require the kept trigger's mode to cover the removed one's, or say by hand |
| W2 | Warning | A function that masks a column whose `mask:` is no longer in config: after a key change the offered command records the value in clear (`[REDACTED]` before, plain text after). Before-values have a hold; masking has none | Hold the command, or say which columns will stop being masked |
| W3 | Warning | Two tables sharing a function, both lacking their `primary_key:` index: each row says to fix the other first, and either one followed as written fails. Putting both index blocks in one migration works | Give both rows both index blocks |

### The two open notes in the fix report

**`health.coverage` printing old-rule DROP statements: not a Phase 272 gap (WARNING).**
Confirmed: for a second trigger that records before-values through its own function,
the page says by hand, while the task prints `DROP TRIGGER`, and running
`details.statements` leaves the table without before-values. The success criteria are
about the page, and the message's DROP predates the phase. But `details.statements` is
new in this phase and the CHANGELOG tells operators to run the finding's DROP, so this
deserves a follow-up in this milestone: apply the `CaptureSetup` rules to findings.

**A disabled insert-only old-name trigger reading Ready after `ENABLE`: not a Phase 272
gap (WARNING), but the verdict is wrong.** Confirmed: the row reaches Covered with
inserts recorded and updates and deletes not. The same is true without any fix for an
enabled `AFTER INSERT` or `UPDATE OF` trigger under Threadline's own name: Covered and
Ready, with no finding. Phase 271's criteria name four faults (disabled, key drift,
duplicate, shared function) and COV-02 speaks of error findings, so they still pass as
written; "Coverage never says Covered when it is not" does not hold for hand-edited
triggers. No release creates such a trigger, the gap predates both phases, and the
offered `ENABLE` only adds records. Follow-up: a finding for a Threadline trigger that
does not fire on all three operations (`CaptureSetup` already computes `standard?`).
This needs a maintainer scope decision because it adds a finding code.

### Common cases

Each still gets something to copy and reaches Ready in the matrix or here: table not
recorded, partitioned table not recorded, `primary_key:` without index, switched off or
replica-only (including a partitioned table), recorded twice, key changed, older
release trigger, shared function with generated triggers, `public` and mixed-case
schemas. One change to note: a table whose before-values came from the
`--store-changed-from` flag now needs `store_changed_from: true` in config before its
command appears.

### Roadmap wording (needs maintainer acceptance)

D-22 and the new COV-05 text allow "fix it by hand" rows with nothing to copy.
Roadmap SC1 still says every table that needs attention gets a copyable fix. The
narrowing is consistent with the safety bar, but no acceptance of it against SC1 is
recorded. Prefer rewording SC1 to match COV-05 over an override here, since an override on
SC1 would also hide defects like the one above.

### Advisory (New Scope, Unevidenced)

None. Every finding above was reproduced.

### Required Artifacts and Key Links

| Artifact | Status | Details |
|----------|--------|---------|
| `health/capture_setup.ex` | VERIFIED, one defect | Used by `Verdict.guard`; see gap |
| `coverage/by_hand.ex` | VERIFIED | Used by `remediation.ex` |
| `coverage/remediation.ex`, `coverage/fix_blocks.ex` | VERIFIED | Used by `rows.ex` |
| `health/fix_sql.ex` | VERIFIED | Guards behaved as written; see W1 |
| `screens/coverage/fix_by_hand.story.exs` | VERIFIED | Renders in the story tests |
| `Verdict.fetch` to `TriggerCatalog` setup queries | WIRED | Rows are built from the connected database |

### Behavioral Spot-Checks

PostgreSQL 16 in compose project `threadline-272` on port 5433, torn down afterwards.

| Check | Result | Status |
|-------|--------|--------|
| `fix_matrix_test.exs` | 294 tests, 0 failures | PASS |
| Health, remediation, permission, doc contract, fix-loop, LiveView and public SQL files | 286 tests, 0 failures | PASS |
| Example app `storybook_stories_test.exs` | 63 tests, 0 failures | PASS |
| `mix format --check-formatted`, `mix credo --strict` | clean | PASS |
| Full suite, browser lane, dialyzer | not run, CI owns them | SKIP (not run) |

### Requirements Coverage

| Requirement | Status | Evidence |
|-------------|--------|----------|
| COV-05 cause and fix or hand guidance; warnings visible | BLOCKED | The gap. REQUIREMENTS.md already marks it Complete |
| COV-06 check again; Covered leads to Timeline | SATISFIED | Truths 3 and 4 |

The CAT-04 and FLOW-01 shares are covered by truth 5.

### Anti-Patterns Found

No `TBD`, `FIXME`, `XXX` or `TODO` marker in the code and test files changed since the
review fixes.

### Decision Coverage (warning)

21 of 22 trackable decisions are cited by shipped artifacts. D-22 is not: it was added
after the plans. It is implemented (`CaptureSetup`).

### Human Verification Required

None. The unrun browser checks are automated and belong to CI.

### Gaps Summary

One gap, small to close: the switched-off partition state that the page cannot lead out
of. W1 to W3 and the two open notes do not block, and are worth a follow-up each.

---

_Verified: 2026-12-31T00:10:50Z_
_Verifier: Claude (gsd-verifier)_
