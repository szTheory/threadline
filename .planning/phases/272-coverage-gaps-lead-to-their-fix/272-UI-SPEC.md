# Phase 272: Coverage Gaps Lead to Their Fix - UI Contract

Decisions and cause copy: `272-CONTEXT.md`. Brand: `brand/BRAND.md`. No new tokens, colors or primitives; reuse `tl-table--coverage`, `tl-chip`, `tl-row-action`, `tl-command-copy`, `tl-hint`.

## Page

Order is unchanged: header (schema picker, `Check again`), alert, summary card, table.

- Summary card: status and four counts as today, then at most one sentence.
  - Needs a fix or Not covered: `Apply each fix outside Threadline, then select Check again.`
  - Ready with warnings: `1 table has a warning. It does not block Ready.`
  - Ready: none.
- Table columns: `TABLE`, `STATUS`, `DETAILS` (replaces `SOURCE` and `Actions`).
- Row order: Needs a fix, Not covered, Covered with a warning, Expected gap, Covered.

## Row details

| Row | Content, top to bottom |
|---|---|
| Needs a fix | cause; fix always visible |
| Not covered | cause; `Add capture` disclosure with fix and the expected-gap sentence |
| Pointer (partition or parent) | one sentence naming the table; no command |
| Fix by hand | cause; one `Fix this by hand: ...` sentence; on a Not covered row also the expected-gap sentence, without a disclosure; nothing to copy |
| Covered with warning | `Warning` chip in STATUS; cause; `View activity`; optional fix in a disclosure |
| Expected gap | source sentence, `Does not block Ready` |
| Covered | `View activity`, or `Changes are listed under each partition.` |

Fix block: a small label (`SQL`, `Migration code` or `Command`), mono text that wraps and copies on click with the shared toast, then one line saying what to do next. Nothing on the page runs a fix.

- `SQL` runs on the database. `Migration code` is `execute` lines that paste into an Ecto migration and run in every environment.
- Blocks for one migration are numbered: `Command`, then any index code (start of `def up`), then any trigger code (end of `def up`), so at most 1 to 3.
- A fix never removes capture that nothing replaces. With no command the row offers no removal that would stop recording, and says to keep the current capture or to choose which trigger stays.
- A command covering several tables that share a function removes the extra triggers of all of them, and names any table that has to be fixed first.
- A fix is offered only for trigger setups where it runs in every environment and leaves no table recorded less or twice (`Threadline.Health.CaptureSetup`). Every other row keeps its cause and shows one `Fix this by hand: ...` sentence, with no block and no `Add capture` or `Optional fix` control of its own (a warned row keeps `Optional fix` around the sentence).
- A command whose migration would stop, or record less, is not shown; the row says what to change first, or `No command is shown: ...`. Fixes that do not need the command stay.
- A trigger that records only some changes needs a fix: cause `Capture misses changes: ...` naming what it skips. A changed trigger under Threadline's own name is fixed by hand; one under another name is replaced by the command.
- Where capture runs during replication, the command's migration ends with `ENABLE ALWAYS TRIGGER` code and the row says why. Nothing turns a trigger on in a way that stops it running during replication.
- When tables that share a function need indexes, each row's migration carries all of them, so no two rows wait on each other. A row says to fix another table first only for what its own migration cannot include.
- A table partitioned by an expression with no key gets no command and no `First add a primary key`: the row says to add capture with your own migration.

Extra row copy:

- `Not meant to be recorded? Add its name to expected_uncovered_tables, which applies in every schema, and restart your app.`
- `Add --except-columns to the command if you used it before, so the same columns stay out of before-values.` (a table that records before-values, once config says so)
- `First set store_changed_from: true for TABLE in :trigger_capture and restart your app, or the command would stop recording before-values.`
- A trigger step ends `Rolling it back does not restore removed triggers.`; an index line says reads and writes wait.
- `ENABLE ALWAYS keeps capture running during replication, as it does now.`
- `First add COLUMN to mask: or exclude: for TABLE in :trigger_capture and restart your app, or the command would store it unmasked.`
- `No command is shown: capture hides COLUMN, now a key column of TABLE. Change it in your own migration.`
- `No command is shown: the capture function of TABLE was edited by hand, and the command would replace it. Change it in your own migration.`
- `No command is shown: Threadline can't use key column COLUMN of TABLE, whose type it doesn't support. Add capture with your own migration.`
- `This table is partitioned by an expression, so it can have no primary key. Add capture with your own migration.`

## Interaction

- `Check again` shows `Checking…`, keeps the schema and open disclosures, updates card, table and header, and announces the result once.
- Failed checks keep Phase 271 behavior; alert copy says `Select Check again to try again.`
- `View activity` sends `table_schema` and `table`.

## Accessibility and responsive

- Status and warning are words first, color second.
- Each copy control names its table and is described by the text it copies (`aria-describedby`); disclosures are keyboard operable with visible focus and keep a stable accessible name.
- At 390px SQL and names wrap, rows stack, nothing scrolls sideways. Both themes.

## Storybook

`Screens → Coverage` (`screens/coverage/`, `folder_name` `Coverage`). Each story is the whole screen from the shared page body with a matching header result; static, with inert controls and no preview notes.

| Story file | Label |
|---|---|
| `all_recorded` | Every table recorded |
| `with_warning` | Ready with a warning |
| `not_recorded` | A table isn't recorded |
| `no_primary_key` | Table without a primary key |
| `partitioned_not_recorded` | Partitioned table not recorded (parent with SQL steps; partition pointing up) |
| `partition_needs_fix` | A partition needs a fix |
| `capture_off` | Capture switched off |
| `recorded_twice` | Recorded twice |
| `key_changed` | Primary key changed |
| `shared_capture` | Two tables share capture |
| `fix_by_hand` | Triggers to fix by hand |
| `long_names` | Long names, and a name without a command |
| `couldnt_check` | Couldn't check |
| `earlier_results` | Earlier results shown |
| `no_tables` | No tables found |
| `schema_not_found` | Schema not found |
| `not_enabled` | Coverage isn't turned on |

There is no loading story: the page has no loading state. Keep the two Coverage section stories and add the new row types to `coverage_table`.

Flow `user_flows/coverage_fix.story.exs`, "Fix a table that isn't recorded". ReplyDock data; `ticket_replies` capture left switched off after a reply import.

1. **Find the table that isn't recorded** - `public: Not ready (1 table)`, one Needs a fix row.
2. **Turn capture back on** - copy the SQL and run it on the database.
3. **Check again** - `Ready`, `ticket_replies` Covered with `View activity`; counts add up to step 1.

## Done when

- [ ] Every row that needs attention shows a cause, and a fix, a pointer or a by-hand sentence.
- [ ] Copied text runs unchanged, each block used as its line says: migration code pasted into a migration and migrated (mounted proof).
- [ ] Each story renders in both themes at 390px without overflow.
- [ ] Review checklist run; captures at 1440x900 and 390x844 inspected.
