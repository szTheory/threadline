---
phase: 272-coverage-gaps-lead-to-their-fix
fixed_at: 2026-12-30T21:34:00Z
review_path: .planning/phases/272-coverage-gaps-lead-to-their-fix/272-REVIEW.md
iteration: 1
findings_in_scope: 12
fixed: 12
skipped: 0
status: all_fixed
---

# Phase 272: Code Review Fix Report

**Fixed at:** 2026-12-30
**Source review:** .planning/phases/272-coverage-gaps-lead-to-their-fix/272-REVIEW.md
**Iteration:** 1

**Summary:**
- Findings in scope: 12 (3 critical, 5 warnings, 4 info)
- Fixed: 12
- Skipped: 0

## Fixed Issues

### CR-01: A row offers `DROP TRIGGER` with no way to add capture back, so following it stops recording

**Files modified:** `lib/threadline/health/trigger_findings.ex`, `lib/threadline/operator_surface/coverage/remediation.ex`, and tests
**Commit:** 510559a63
**Applied fix:** With no command, nothing is removed. The row says to keep the current capture, or, for several hand-named triggers, to choose which stays in your own migration. At most one switched-off trigger is turned on, and only when none records. A duplicate without Threadline's own trigger has no `details.statements`, and its CLI message no longer says to drop them all. A Needs a fix row no longer suggests `expected_uncovered_tables`. The test that asserted the drops were kept is replaced.

The review suggested keeping one trigger by dropping `tl(details.triggers)`. That was not done: the page cannot tell which hand-named trigger is the right one, so it offers nothing destructive.

### CR-02: `DROP TRIGGER` without `IF EXISTS` is offered for a migration that runs in every environment

**Files modified:** `lib/threadline/health/fix_sql.ex` (new), `lib/threadline/health/trigger_findings.ex`, `lib/threadline/operator_surface/coverage/remediation.ex`, and tests
**Commit:** 3c2d73bfe
**Applied fix:** `IF EXISTS` alone is not enough: where the trigger meant to stay is missing or switched off, the drop still removes the only capture. Migration code is now a `DO` block that drops only where the kept trigger is enabled and fires for insert, update and delete. Enables in a migration run only where the trigger exists. Messages use `DROP TRIGGER IF EXISTS`. Tests change the database into another environment between copying and migrating.

The guard does not look at a `WHEN` clause or an `UPDATE OF` column list on a hand-edited Threadline trigger.

### CR-03: The shared-function command records writes twice when another table in the group has a hand-named trigger

**Files modified:** `lib/threadline/health/verdict.ex`, `lib/threadline/operator_surface/coverage/remediation.ex`, and tests
**Commit:** a70918e86
**Applied fix:** Each entry carries the other tables its command generates. The same migration removes their extra triggers. A row names a table that must be fixed first (no key, unneeded override, missing index), and offers no command while a sharer is a partition that already gets capture from its parent.

### WR-01: The SQL block cannot be pasted into a migration as told, and the fix-loop test never tries it

**Files modified:** `lib/threadline/health/fix_sql.ex`, `lib/threadline/operator_surface/coverage/remediation.ex`, `.../coverage_live/rows.ex`, and tests
**Commit:** 6f9764d24
**Applied fix:** Text meant for a migration is one `execute` line per statement, labelled **Migration code**. The fix-loop test uses each copied value as its line says: it pastes migration code at the named end of `def up` and runs it through `Ecto.Migrator`.

### WR-02: On long partitioned names the numbered fix fails to migrate

**Files modified:** `lib/threadline/operator_surface/coverage/remediation.ex`, and tests
**Commit:** 2c2d938c3
**Applied fix:** A partition drop whose name equals the parent's trigger name is left out; the row says adding capture there replaces theirs.

### WR-03: With `primary_key:` already set and no index, the Not covered row gives the wrong precondition and a command that fails

**Files modified:** `lib/threadline/health/trigger_catalog.ex`, `lib/threadline/health/trigger_findings.ex`, `lib/threadline/health/verdict.ex`, `lib/threadline/operator_surface/coverage/remediation.ex`, and tests
**Commit:** 6e483f67d (shared with WR-04; both use one index builder)
**Applied fix:** The row says what the entry lacks and puts the index code at the start of `def up` in the migration the command writes. A column the table lacks gets no command and says to correct the entry.

### WR-04: The override index SQL fails on a partitioned table, and the lock note understates the block

**Files modified:** as WR-03
**Commit:** 6e483f67d
**Applied fix:** No statements when the entry leaves out a partition key, or the key is an expression; the row, the finding message and `details` (`partition_key_missing`, `partition_expression`) say why. The note now says reads and writes wait.

### WR-05: A screen reader cannot read the SQL or command before copying it

**Files modified:** `lib/threadline/operator_surface/live/coverage_live/rows.ex`, `.../page.ex`, two Coverage stories, and tests
**Commit:** 1149e7b4c
**Applied fix:** The copy button has `aria-describedby` pointing at the code. Click-to-copy stays, as the shared pattern, so selecting part of the text with a mouse inside the button is unchanged.

### IN-01: A warned table listed as expected says it "still needs a fix" under "Optional fix"

**Files modified:** `remediation.ex`, `remediation_test.exs`
**Commit:** 182b1fcd0
**Applied fix:** The sentence shows only for an error finding.

### IN-02: Rolling back a numbered migration leaves the table uncaptured

**Files modified:** `fix_blocks.ex`, `coverage_fix_loop_test.exs`
**Commit:** 9931b7052
**Applied fix:** A step that removes triggers says rolling back does not restore them.

### IN-03: The offered command silently drops capture options given only on the command line

**Files modified:** `trigger_catalog.ex`, `verdict.ex`, `remediation.ex`, and tests
**Commit:** 2a80fa4ac
**Applied fix:** A table with its own capture function says to add `--store-changed-from` or `--except-columns` if used before.

### IN-04: The `expected_uncovered_tables` hint does not say the name matches in every schema

**Files modified:** `rows.ex`, `coverage_live_test.exs`
**Commit:** 6e9cbbf51
**Applied fix:** The hint and the operator guide say it.

## Other commits

- 5bfe2409c: block building moved to `coverage/fix_blocks.ex`; `remediation.ex` was at the size limit.
- e2d8a60d5, 2b73ddcbf: guides, CHANGELOG, `272-UI-SPEC.md`.
- 1c268fcd2, bb932b2b4: Storybook expectations and a Credo note.
- 02022e45c: the browser spec for a switched-off trigger under an older name.

## Not changed

CLI finding messages for `:shared_capture_function`, `:pk_drift` and `:legacy_trigger_no_pk_args` still name only the command. On a table whose trigger is hand-named, the command alone records twice until the duplicate finding it then raises is followed. The Coverage row gives the whole fix. This is outside the findings.

## Verification

Run in the main checkout (no worktree), against Postgres 16 in compose project `threadline-272` on port 5433. Load average was about 15 to 45; no run timed out.

**Fails without the fix.** Each critical and warning finding has a test that failed on real Postgres or on the rendered page before its fix. Checked again on the final code:

- WR-01: offering raw SQL again fails 19 of the 44 fix-loop tests, with `SyntaxError` on the pasted migration.
- WR-02: removing the partition-name filter fails the offered migration with Postgres `2BP01`.

**Results:**

- `mix verify.test`: 3684 tests and 32 properties, 1 failure, 3 excluded. The failure was the planning-independence test, which compares `git status` before and after; this report was created while it ran. Alone with an unchanged tree: 5 tests, 0 failures.
- `mix verify.format`, `mix verify.credo`, `mix compile --warnings-as-errors`, `mix verify.compile_no_optional`: passed.
- `mix verify.example`: 201 tests, 0 failures.
- `mix verify.dialyzer`: 0 errors.
- `mix verify.example_browser operator-coverage-readiness.spec.ts operator-storybook.spec.ts`: 461 passed, 2 failed, 3 skipped. Both failures were one test on desktop and mobile that still expected "Copy SQL" where WR-01 now shows "Copy migration code". Updated in 02022e45c; the Coverage spec then passed, 24 of 24. No screenshot baseline changed.

**Visual check.** The changed Coverage stories at 1440x900 and 390x844, dark and light: no sideways overflow. At phone width the migration code wraps long names mid-word; the copy button copies the exact text.

---

_Fixed: 2026-12-30_
_Fixer: Claude (gsd-code-fixer)_
_Iteration: 1_

---

# Gap closure (2026-12-30)

Closes the two gaps in `272-VERIFICATION.md`. The approach changed from patching cases to offering less: `Threadline.Health.CaptureSetup` names the setups a fix may be built for, and every other row says what is wrong and that it is fixed by hand.

## The bar and its proof

Any fix the page offers, followed one row at a time in the order shown and also only partway, never leaves a table recorded less or twice, and its migration runs in every environment.

`test/threadline/operator_surface/coverage/fix_matrix_test.exs` builds 294 trigger setups (`test/support/coverage_fix_scenarios.ex`), renders the rows, uses the copied text as each row says, and after every step writes to every table and counts records per insert, update and delete, and before-values. It also starts from each later row. The migrations it wrote then run on a second database built without the hand-made changes, held to the same bar. A first version with 283 setups failed 72 of them on the code before this closure. It takes about 90 seconds.

What it does not show: it enumerates setups, so it is not a proof over every PostgreSQL state. It runs with one storage schema, on PostgreSQL 16, and does not model a database changed between reading the page and running the text.

## Setups that now get no fix

### Nothing to copy

| Setup | Row says | Why |
|---|---|---|
| Threadline's trigger is not the generated shape (not after every insert, update and delete, a column list or `WHEN`), or calls a function that is not a Threadline capture function in the storage schema | differs from the trigger Threadline creates | The page cannot tell what the edit was for, and another environment may not have it. |
| Another trigger on the table calls a function other than `threadline_capture_changes()` and the kept trigger's (hand-added functions, renamed tables with their own capture function, older before-values or mask installs) | uses another function | Removing it could lose what only that function records. |
| A partitioned table has its own trigger and a second one | would also remove it from the partitions | A partition's copy of the kept trigger can be off on its own, so the second one may be the only record there. |
| Triggers on more than one level of a partition tree | capture here overlaps with the table above | Which copy is on decides between a loss and a double, and that differs by database. |
| A partitioned table with its own trigger, above partitions with their own | fix the partition first | The same. |

Two partition shapes keep their fix: a partition whose only trigger is the copy from above (switching it on), and a plain partition's own triggers beside the parent's generated Threadline trigger (dropping them, under the function rule above). A partitioned table with no trigger, above partitions that call `threadline_capture_changes()`, keeps its command and drops.

### No command (fixes that need no command stay)

| Setup | Row says | Why |
|---|---|---|
| Tables share a capture function and one has anything but a single generated trigger under Threadline's name, or is in a partition tree | no command is shown; fix that table by hand | The migration stops on the owner guard, or leaves a second trigger recording. |
| The command would write a per-table function (mask, exclude or before-values) that a trigger on another table already calls | no command is shown | The migration stops on the owner guard. |
| The capture function records before-values and `:trigger_capture` has no `store_changed_from: true` | set it first | Regenerating would stop recording before-values. |
| `mask:` or `exclude:` names a column the table lacks | remove it first | The migration stops. |
| `mask:` or `exclude:` names a key column | remove it first | The generator refuses. |
| A key column has a type capture does not support | no command is shown | The migration stops. |

### Refused before this closure, unchanged

Names `gen.triggers` refuses (not a plain identifier, or over 63 bytes), a host table named like a Threadline table, and a `primary_key:` entry no index can match (missing column, partition expression, partition key left out).

## Common cases that still get a copyable fix

A table with no primary key at all still says to add one first, as before.

Not recorded (command), partitioned table not recorded (command), a `primary_key:` entry with no unique index (SQL, then command), switched off or replica-only (SQL), recorded twice with `threadline_capture_changes()` (SQL or migration code), key changed and legacy trigger (command), shared capture function with generated triggers (command). The matrix requires these setups to reach Ready.

## Other changes

- `drop_beside` statements also require the kept trigger to have no column list or condition, and the generated `DO` block picks a dollar tag its body does not contain (a trigger named with `$threadline$` broke it).
- CLI messages for `:pk_drift`, `:legacy_trigger_no_pk_args` and `:shared_capture_function` no longer lead to double recording on a hand-added trigger.
- Storybook gains `Screens, Coverage, Triggers to fix by hand`. The browser test for a switched-off trigger under an older name now has that trigger call Threadline's function; one calling another function is by hand.
- COV-05 wording in `REQUIREMENTS.md` now says what is delivered: a fix, or where none is proven, what to do by hand or change first.

## Not changed

`mix threadline.health.coverage` still prints the `:duplicate_capture_trigger` statements and message without these setup rules. A second trigger that records before-values through its own function would be dropped by them. The Coverage page does not offer it. This needs a follow-up.

Coverage counts any enabled Threadline trigger as Covered, whatever events it fires on. So a trigger under an older name that fires only on insert, calls `threadline_capture_changes()` with its key and is switched off gets the `ENABLE` statement, and the table then reads Ready with updates and deletes unrecorded. Nothing is recorded less than before. A finding for a trigger that does not fire on all three would be the fix.

## Verification

Main checkout, no worktree, PostgreSQL 16.14 in compose project `threadline-272` on port 5433.

- `mix verify.test`: 3983 tests and 32 properties, 2 failures, 3 excluded. One was real: the contract that pins naming call sites did not list `capture_setup.ex`; its two pins now do. The other was a temp directory name colliding with a leftover one in the planning-independence test. Both files then passed alone, 9 tests.
- `mix verify.format`, `mix verify.credo`, `mix compile --warnings-as-errors`, `mix verify.compile_no_optional`: passed.
- `mix verify.dialyzer`: 0 errors. `mix verify.example`: 202 tests, 0 failures.
- `mix verify.example_browser operator-coverage-readiness.spec.ts operator-storybook.spec.ts`: 463 passed, 2 failed, 3 skipped. Both failures were one Coverage test on desktop and mobile whose fixture passed key columns, so the row rightly offered no command. With the fixture corrected the Coverage spec passed, 24 of 24. No screenshot baseline changed.


---

# Second gap closure (2026-12-30)

Closes what `272-VERIFICATION.md` (8e69fd0ea) left open: the blocker, W1 to W3, the two open notes and the roadmap wording.

## Fixed

- **Blocker, parent and partition both switched off.** The partition's copy was turned on only when the partition's own trigger fired, so the guarded `DROP` changed nothing and writes stayed unrecorded. The copy is now turned on either way.
- **W1, `ENABLE ALWAYS` lost.** Whatever replaces, removes or turns on a trigger now sets `ENABLE ALWAYS` where a trigger it replaces or resets runs during replication.
- **W2, a mask removed from config.** No command is offered that would store in clear a column the current function hides. The row says to add it to `mask:` or `exclude:` first. A key column the function hides, or a function edited by hand, gets no command.
- **W3, two tables each sending the other first.** The index code for every table of a shared command goes into one migration.
- **`health.coverage` statements.** `details.statements` is emitted only where the setup rules allow it, and never without Threadline's own trigger to keep.
- **Partial triggers.** New, additive finding code `:capture_trigger_incomplete`: every `threadline_audit_%` trigger on the table misses some change (an operation, an `UPDATE OF` list, `WHEN`, or statement level). The page, header and `verify_coverage` then read Needs a fix or Not ready. The row gives the generated migration where the setup rules allow it, and otherwise says to fix it by hand. No release or generator option creates such a trigger.
- **Partition key that is an expression, without a primary key.** No command: PostgreSQL allows such a table no unique index for the key.
- **Roadmap.** Phase 272 success criterion 1 now allows a fix, or what to do by hand or change first.
- **Module size.** `trigger_findings.ex` passed the 800-line limit, so key drift moved to `KeyDriftFindings` and the fix wording to `FindingFix`. The trigger name has one definition, in `CaptureSetup`, and the pinned list of naming call sites lost the findings module.

## The matrix requires progress

From every setup it follows the rows in every order the page allows. It carries out the "First ..." lines (adds the key, edits the config entry) and the rows that name another table. It fails on copied text that changes nothing, a row with nothing to copy that does not say what to do, a table recorded less or twice, a lost before-value, and a hidden value stored in clear. Writes run in ordinary and replica sessions, and the migrations replay on a second database.

- `fix_matrix_test.exs`: 380 setups.
- `fix_matrix_partition_test.exs` (new): 153 partition trees. Every parent state with every state of one partition, with the second partition taking all its states under a switched-off or replica-only parent and one in turn elsewhere. The full 306-tree product passed once (800 s on a loaded machine) and was then cut for the CI time budget.

Reverting each of the blocker, replication, mask and shared-index fixes alone makes a matrix test fail.

**One rule to accept.** A setup with a part that is by hand from the start may end not Covered. A row left over must offer nothing, say what to do by hand, and be by hand from the start or point at a row that was. A setup with no such part must end with every row done.

## Left as it was

- CLI finding messages still name `gen.triggers` for a key or legacy fault on a canonical trigger that was edited by hand. The Coverage row says to fix that by hand. Only `details.statements` was in scope.
- `ENABLE` statements on `:capture_trigger_disabled` are not limited by the setup rules. They only add records.

## For the maintainer

- The two partition weights for the matrix files are local estimates (160 s and 100 s). The first CI run replaces them, and may show the partition split needs rebalancing.

## Verification

Run in the main checkout against Postgres 16 in compose project `threadline-272` on port 5433. Load average was 10 to 100 from other work on the machine.

- `mix verify.test`: the first run had 2 failures (a new naming call site and the 800-line limit), fixed in f6c24c6ca. The second run had 32 properties and 4231 tests, 0 failures, 3 excluded.
- `mix format --check-formatted`, `mix credo --strict`, `mix compile --warnings-as-errors` and `mix verify.dialyzer` (0 errors): passed.
- `mix verify.example`: 202 tests, 0 failures.
- `mix verify.example_browser operator-coverage-readiness.spec.ts`: 24 passed. No baseline changed.
- PostgreSQL 15 and 18.6, the CI `min` and `latest` lanes, in throwaway containers: the health, fix-loop and both matrix files, 722 tests, run before the module split. 18.6 had no failure. 15 had one, a temp-directory clash between the two runs side by side, and that file then passed alone (45 tests).
- After those runs, a last change reads only a return-only function body as hiding nothing. On that code: 779 tests touching coverage or SQL functions (the matrix files left out, since they use only generated functions), 0 failures, and Dialyzer again.

---

_Fixed: 2026-12-30_
