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
