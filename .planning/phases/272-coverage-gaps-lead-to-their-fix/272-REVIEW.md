---
phase: 272-coverage-gaps-lead-to-their-fix
reviewed: 2026-12-30T20:14:00Z
depth: deep
files_reviewed: 34
files_reviewed_list:
  - lib/threadline/health/fix_command.ex
  - lib/threadline/health/trigger_catalog.ex
  - lib/threadline/health/trigger_findings.ex
  - lib/threadline/health/verdict.ex
  - lib/threadline/operator_surface/coverage/remediation.ex
  - lib/threadline/operator_surface/live/coverage_live.ex
  - lib/threadline/operator_surface/live/coverage_live/page.ex
  - lib/threadline/operator_surface/live/coverage_live/rows.ex
  - lib/threadline/operator_surface/live/coverage_live/components.ex
  - lib/threadline/operator_surface/components/surface_header.ex
  - lib/threadline/operator_surface/presentation.ex
  - lib/threadline/operator_surface/style/07a_find_primitives.css
  - lib/threadline/operator_surface/style/09_responsive.css
  - test/threadline/operator_surface/live/coverage_fix_loop_test.exs
  - test/threadline/operator_surface/live/coverage_live_test.exs
  - test/threadline/operator_surface/coverage/remediation_test.exs
  - test/threadline/operator_surface/coverage/denied_access_test.exs
  - test/threadline/operator_surface/coverage_doc_contract_test.exs
  - test/threadline/operator_surface/presentation_test.exs
  - test/threadline/operator_surface/style_contract_test.exs
  - test/threadline/health/trigger_findings_test.exs
  - test/threadline/health/verdict_test.exs
  - test/threadline/health/verdict_agreement_test.exs
  - examples/threadline_phoenix/e2e/tests/operator-coverage-readiness.spec.ts
  - examples/threadline_phoenix/e2e/tests/operator-accessibility.spec.ts
  - examples/threadline_phoenix/e2e/tests/operator-responsive-mobile-first.spec.ts
  - examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts
  - examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs
  - examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/coverage_preview.ex
  - guides/operator-surface.md
  - guides/domain-reference.md
  - guides/production-checklist.md
  - CHANGELOG.md
  - GLOSSARY.md
findings:
  critical: 3
  warning: 5
  info: 4
  total: 12
  necessity: 0
status: issues_found
---

# Phase 272: Code Review Report

**Reviewed:** 2026-12-30
**Depth:** deep
**Status:** issues_found

## Summary

Three fixes that the Coverage page offers can hurt an operator: one removes the only
capture on a table, one fails a deploy, and one starts recording writes twice.

Checked and found sound:

- Permission gating after the page body extraction. `Page.body` renders only in the
  `threadline_coverage_enabled` branch, `toggle-fix` is gated, and the new table-facts
  query runs inside `Verdict.fetch`.
- Identifier handling. SQL quotes every identifier and doubles embedded quotes. Shell
  commands are built only from names matching `\A[A-Za-z_][A-Za-z0-9_]*\z`. No injection
  or XSS path was found.
- The Timeline link now names the schema and matches Timeline's own filter.

CR-01, CR-02, CR-03, WR-01, WR-02, WR-03 and WR-04 were reproduced on a throwaway
PostgreSQL 16 (port 5433, since removed) by taking the text from `Remediation.for_entry/2`
and running it. No full test suite or browser run was done.

Not reviewed line by line: the 16 screen stories, the walkthrough story, the Storybook
fixtures and wrapper, the inventory JSON, the smaller e2e wait-for-connect edits and the
style golden. `coverage_live_test.exs` was checked only for removed and added assertions.
Changes brought in from main by #128 were skipped.

## Critical Issues

### CR-01: A row offers `DROP TRIGGER` with no way to add capture back, so following it stops recording

**File:** `lib/threadline/operator_surface/coverage/remediation.ex:97-108`, `:143-144`, `:378-411`; `lib/threadline/health/trigger_findings.ex:225`

**Issue:** When `FixCommand.command/1` refuses a table, the drops are still built and
offered as copyable SQL.

- A host table named like a Threadline table (the D-09 case, such as
  `billing.audit_actions`) with one hand-named capture trigger reads Not covered. The row
  says no command is shown because `gen.triggers` refuses it, and offers
  `DROP TRIGGER "billing_audit" ON ...`. Reproduced: records per insert went from 1 to 0,
  and `gen.triggers` then refused to add capture back.
- A table such as `"order-items"` with two capture triggers reads Needs a fix.
  `canonical_trigger_name/2` is nil for it, so `extra` is every trigger and the SQL drops
  all of them. Reproduced: records per insert went to 0.
- The same applies to `captured_below` drops under a parent that gets no command: it
  removes capture from every partition.

The follow-up text says "Add this to a migration that also adds capture", which is
impossible for a Threadline-named table. `remediation_test.exs:50-56` asserts the drops
are kept, so the test locks this in. The same step text also says to list the table in
`expected_uncovered_tables`, which does not clear a Needs a fix row.

**Fix:** Never remove the last working trigger when the page cannot offer the replacement.

```elixir
# uncovered/2: no command means nothing new is added, so nothing may be dropped
drops =
  if command do
    TriggerFindings.drop_statements(schema, table, entry.other_triggers) ++ below_drops
  else
    []
  end
```

For a duplicate row with no command and no canonical trigger, keep one trigger: build the
drops from `tl(details.triggers)` and say which one stays. For `:unsafe_name`, where a
hand-written migration is possible, the alternative is to show the drops without a copy
control and only alongside the instruction to add capture first. The CLI message for these
names ("DROP ...; then regenerate capture for this table") has the same hazard.

### CR-02: `DROP TRIGGER` without `IF EXISTS` is offered for a migration that runs in every environment

**File:** `lib/threadline/health/trigger_findings.ex:296-302`; `lib/threadline/operator_surface/coverage/remediation.ex:53-54`, `:393-401`

**Issue:** The row says "Add this to a migration so every environment gets it" and gives
`DROP TRIGGER "prod_only_copy" ON "s"."t";`. A second trigger is often added by hand in one
database only. In every environment without it (CI, a fresh developer database, another
region) `mix ecto.migrate` fails with `trigger "prod_only_copy" for table "tickets" does
not exist` (reproduced), which blocks the deploy. The same applies to drops on partitions
that only some environments have. Threadline's own `TriggerSQL.drop_trigger/1`
(`trigger_sql.ex:240`) already uses `IF EXISTS`, which tolerates both a missing trigger and
a missing table (verified).

**Fix:**

```elixir
"DROP TRIGGER IF EXISTS #{quote_identifier(name)} ON " <>
  "#{quote_identifier(schema)}.#{quote_identifier(table)};"
```

Update `dropped?/3` (`remediation.ex:417`) with it. It matches the literal
`DROP TRIGGER "name" ` and would otherwise stop suppressing the `ENABLE` of a trigger that
is about to be dropped.

### CR-03: The shared-function command records writes twice when another table in the group has a hand-named trigger

**File:** `lib/threadline/operator_surface/coverage/remediation.ex:78`, `:154-160`, `:325-336`

**Issue:** `command_tables/3` puts every table of the shared group into one command, but
`other_drops/5` drops only the current row's `other_triggers`. With `shared_a` on its own
per-table function and `shared_b` calling that function through a hand-named trigger, row
`shared_a` shows only `mix threadline.gen.triggers --tables s.shared_a,s.shared_b`.
Reproduced: the migration succeeds, and each insert into `shared_b` is then recorded twice.
Row `shared_b` shows the numbered command and drop, so the two rows give different fixes for
the same command, and the one without the drop is wrong. D-08 requires the drop in the same
migration. The trigger shape is uncommon, but the result is duplicated audit history.

The command also ignores the other tables' preconditions (no primary key, unneeded
override) and whether one of them is a partition that already inherits capture.

**Fix:** Build the drops for every table in the command, not only this row's. Pass each
group member's `other_triggers` into the entry (`Verdict.place/5` already has `declared`
keyed by `{schema, table}`), then:

```elixir
drops =
  Enum.flat_map(command_tables(schema, table, own), fn {s, t} ->
    TriggerFindings.drop_statements(s, t, Map.get(other_by_table, {s, t}, []))
  end)
```

If that is too much plumbing, withhold the command on a row when another group member has a
non-canonical trigger and point at that member's row.

## Warnings

### WR-01: The SQL block cannot be pasted into a migration as told, and the fix-loop test never tries it

**File:** `lib/threadline/operator_surface/coverage/remediation.ex:54-56`, `:393-401`, `:430`; `test/threadline/operator_surface/live/coverage_fix_loop_test.exs:584-591`

**Issue:** The follow-ups say "Add this to a migration" and "Add the SQL from step 2 to the
migration this writes". The copied value is several statements joined by newlines. One
`execute/1` with that value fails with `cannot insert multiple commands into a prepared
statement` (reproduced), and nothing on the row says to split it or to wrap it in `execute`.

The test hides this. `run_copied!/2` splits on `"\n"` and runs each statement straight on
the database, and for numbered steps it migrates first and runs step 2 afterwards. No
instruction that says "add to a migration" is exercised, so D-20's "the copied text, run
unchanged" is not proven for those blocks. WR-02 gets through for this reason.

**Fix:** For blocks destined for a migration, copy ready `execute` lines
(`execute ~S|DROP TRIGGER IF EXISTS ...;|`, one per statement). In the test, insert the
copied step 2 into the generated file's `up` and run `Harness.migrate_up/1`.

### WR-02: On long partitioned names the numbered fix fails to migrate

**File:** `lib/threadline/operator_surface/coverage/remediation.ex:97-101`; `lib/threadline/capture/naming.ex:114`

**Issue:** Trigger names are cut to 63 bytes, so a partitioned table and its partition can
get the same canonical name (schema plus table of about 45 bytes is enough, such as
`..._event_stream` and `..._event_stream_2026`). The parent's `CREATE OR REPLACE TRIGGER`
then takes over the partition's trigger as its clone, and step 2 tries to drop that clone.
Reproduced: `ERROR 2BP01 cannot drop trigger ... on table ..._2026 because trigger ... on
table ... requires it`. The migration rolls back every time, so the row can never be fixed
by following it. Step 1 alone migrates, records once and reads Covered.

**Fix:** When a command is offered, leave out below-drops whose name equals
`TriggerFindings.canonical_trigger_name(schema, table)`, and add a fix-loop case with a long
name.

### WR-03: With `primary_key:` already set and no index, the Not covered row gives the wrong precondition and a command that fails

**File:** `lib/threadline/health/verdict.ex:169-173`; `lib/threadline/operator_surface/coverage/remediation.ex:139-141`, `:289-297`

**Issue:** `identifiable?` is false both when there is no override and when the override has
no qualifying index. Both get "First add a primary key, or name a unique index as
primary_key: in :trigger_capture". In the second case the entry already exists. The offered
command then fails with `no unique index on ... matches primary_key: [account_id, user_id]`
(reproduced). Adding a primary key instead, as the text suggests, fails too while the
override remains. The row offers no index SQL, although `index_statements/3` could build it.

**Fix:** Carry a separate fact (override set, no qualifying index) from `facts/2`, and for
it say to build the index, with the same statements the `:pk_drift` row uses.

### WR-04: The override index SQL fails on a partitioned table, and the lock note understates the block

**File:** `lib/threadline/health/trigger_findings.ex:394-405`; `lib/threadline/operator_surface/coverage/remediation.ex:57`

**Issue:** On a partitioned table whose `primary_key:` columns omit the partition key,
`CREATE UNIQUE INDEX` fails with `unique constraint on partitioned table must include all
partitioning columns`, after the `SET NOT NULL` statements have already applied
(reproduced). The same statements are published in `details.statements`.

Separately, "Writes to this table wait while the index builds" leaves out reads. `SET NOT
NULL` takes an `ACCESS EXCLUSIVE` lock while it scans, and if the block runs as one
transaction the lock is held through the index build.

**Fix:** Return no statements when the table is partitioned and the declared columns do not
include the partition key, and say why. Change the note to say the table is locked while
this runs.

### WR-05: A screen reader cannot read the SQL or command before copying it

**File:** `lib/threadline/operator_surface/live/coverage_live/rows.ex:309-321`; `lib/threadline/operator_surface/ui/display.ex:277-294`

**Issue:** The `<code>` sits inside a `<button>` with `aria-label="Copy SQL for s.t"`. A
button's children are presentational and the label replaces them, so assistive technology
announces only the label. These are `DROP TRIGGER`, `ALTER TABLE` and migration commands
that the operator should read first. Before this phase the command was text beside the Copy
button. Mouse selection of a single statement inside a button is also unreliable.

**Fix:** Keep `<code>` outside the button and give the button its own visible control, or at
least point `aria-describedby` at the code element's id.

## Info

### IN-01: A warned table listed as expected says it "still needs a fix" under "Optional fix"

**File:** `lib/threadline/operator_surface/coverage/remediation.ex:162-174`; `.../coverage_live/rows.ex:158-166`

**Issue:** `listed/2` fires for any findings, including a warning on a Covered table that is
in `expected_uncovered_tables`, which contradicts the Covered chip and the optional label.

**Fix:** Match only when a finding has `severity: :error`.

### IN-02: Rolling back a numbered migration leaves the table uncaptured

**File:** `lib/mix/tasks/threadline.gen.triggers.ex:601`; `.../coverage/remediation.ex:393-401`

**Issue:** The generated `down` drops the new canonical trigger for a first-run table, and
the triggers dropped by the pasted SQL are not restored. After `mix ecto.rollback` nothing
records the table. The row does not say so.

**Fix:** Add one sentence to the step 2 follow-up, or give matching `down` statements.

### IN-03: The offered command silently drops capture options given only on the command line

**File:** `lib/threadline/operator_surface/coverage/remediation.ex:466-478`

**Issue:** A table first generated with `--store-changed-from` or `--except-columns` loses
them when the page's command is run, so before-values stop being recorded. CONTEXT lists
this as deferred; it matters more now that the page offers the command.

**Fix:** Say on the row, or in the operator guide, to repeat any flags used before.

### IN-04: The `expected_uncovered_tables` hint does not say the name matches in every schema

**File:** `lib/threadline/operator_surface/live/coverage_live/rows.ex:130`

**Issue:** `ExpectedGaps` matches bare table names, so listing one to quiet `billing.users`
also turns an unrecorded `public.users` into an expected gap, and that schema can then read
Ready.

**Fix:** Add "in every schema" to the hint and the guide.

---

_Reviewed: 2026-12-30_
_Reviewer: Claude (gsd-code-reviewer)_
_Depth: deep_
