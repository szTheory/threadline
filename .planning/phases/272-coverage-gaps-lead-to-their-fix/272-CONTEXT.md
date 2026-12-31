# Phase 272: Coverage Gaps Lead to Their Fix - Context

**Gathered:** 2026-12-29
**Status:** Ready for planning
**Mode:** Autonomous smart discuss. Recommendations were auto-followed; no question was put to the maintainer. D-08, D-09, D-13 and D-15 are judgement calls the maintainer may want to override.

<domain>
## Phase Boundary

On the Coverage page, an operator goes from a table that needs attention to its cause, copies the matching fix, applies it outside the UI, checks again and sees the result. Covered rows lead to Timeline. Storybook gets the Coverage screen situations and one walkthrough.

Requirements: COV-05, COV-06. Also the Coverage share of CAT-04 and FLOW-01.

Not in this phase: the omission test and catalog-wide vocabulary sweep (Phase 273); running any fix or migration from the UI; a new public function, route, config key or dependency; showing `:unresolved_legacy_keys` (a row scan, out of scope in REQUIREMENTS.md). `trigger_coverage/1`, the four states and the Ready rule from Phase 271 do not change.
</domain>

<decisions>
## Implementation Decisions

### Cause and fix (COV-05)

- **D-01: One source for every fix; the page never parses a finding message.** SQL fixes come from the same functions that build the finding, exposed as an additive `details.statements` list (exact SQL strings) on `:capture_trigger_disabled`, `:duplicate_capture_trigger` and `:pk_drift` with reason `:override_without_qualifying_index`. No other details map changes (`trigger_findings_key_test.exs` asserts one exactly). Operator-words cause copy goes in a new hidden operator-surface module, not `presentation.ex` (749 of 800 lines).
  - **Reversibility:** costly once adopters read `statements` from `health.coverage --json`.
  - **Rationale:** `Finding.details` keys are documented as additive. Page and CLI cannot drift apart.

- **D-02: One fix shape per row:** at most one precondition sentence, one SQL block, one command block, in that order unless both SQL and command are needed for one migration (then numbered steps). Merge all findings on the row: `ENABLE` statements before `DROP`, never enable a trigger another statement drops, show an identical command once. A `DROP TRIGGER` fix says to run it in a migration so every environment gets it; an `ENABLE` fix is run on the database. A duplicate whose canonical trigger is absent needs generate plus drops in the same migration, so capture never stops.
  - **Reversibility:** easy.

- **D-03: Cause copy is the table in `<specifics>`.** One sentence per cause, plus a second only where it changes what the operator concludes (history lost while capture was off; index build blocks writes; restart needed). Unknown future codes get a catch-all cause and the `mix threadline.health.coverage` command, because `Finding` allows new codes in a minor release.
  - **Reversibility:** easy.

- **D-04: A row shows a fix only for a finding on its own table.** A finding on a partitioned parent (inherited) or on a partition below makes the row name that table and carry no command, the same pattern as "Add capture to the table above". If the named table is in another schema, link to Coverage for that schema.
  - **Reversibility:** easy.
  - **Rationale:** twelve monthly partitions must not show twelve copies of one command.

- **D-05: Copyable only when it is executable as written.**
  - A `mix` command is offered only when schema and table match the generator's own identifier rule (`[A-Za-z_][A-Za-z0-9_]*`, 63 bytes) and the table does not carry a Threadline table name (D-09). This widens `copy_safe_identifier?/1` from lowercase only; mixed-case names have no shell risk and the generator quotes them.
  - SQL is copyable for any name because identifiers are quoted; withhold the copy control if a name holds a control character.
  - Otherwise name the table in prose and say why no command is shown.
  - **Reversibility:** easy.

- **D-06: Copy uses the shared click-to-copy control with a toast** (review checklist), with a specific accessible name (`Copy SQL for public.tickets`). Without the script the text is plain and selectable.
  - **Reversibility:** easy; `.tl-copy--command` selectors in the browser spec change.

- **D-07: Needs a fix shows its fix open. Not covered and warning fixes sit in a disclosure whose open state the LiveView holds**, so the 30 s poll and Check again do not close it. `phoenix_live_view ~> 1.0` rules out relying on `JS.ignore_attributes`.
  - **Reversibility:** easy.
  - **Rationale:** the close-on-patch behavior is inferred from source; write the red test first.

- **D-08: Fix the four cases where today's "Add capture" would not work.**
  - No primary key: the migration stops. State the precondition (add a primary key, or `primary_key:` in `:trigger_capture` naming a unique index) before the command. Common for join tables.
  - A hand-named trigger already calls Threadline capture: adding capture records twice. Offer the command plus the `DROP TRIGGER` SQL for the same migration. The state stays Not covered.
  - Parent above partitions that have their own capture: make both parts copyable as numbered steps (generate; add this SQL to that migration). Today neither is.
  - Partition of an uncaptured parent: unchanged pointer to the parent.
  - **Reversibility:** easy.
  - **Rationale:** needs one catalog query for the schema (partitioned flag, has primary key) and the declared-trigger list the findings run already reads. Run it inside `Verdict.fetch`, so permission gating still covers it.

- **D-09: A host table named like a Threadline table (for example `billing.audit_actions`) gets no command.** `gen.triggers` refuses it by bare name (`threadline.gen.triggers.ex:213`). Say so and give the two real options: rename it, or list it in `expected_uncovered_tables`. Do not change the generator here.
  - **Reversibility:** easy.

- **D-22 (gap closure, 2026-12-30): Offer a fix only where it is proven; otherwise say to fix it by hand.** `Threadline.Health.CaptureSetup` names the trigger setups a command or migration code may be built for. Every other row says what is wrong and offers nothing to copy. It narrows D-02, D-05 and D-08 where they would have offered more. The proof is `test/threadline/operator_surface/coverage/fix_matrix_test.exs`; the list of refused setups is in `272-REVIEW-FIX.md`.

### Warnings (COV-05)

- **D-10: A warned table stays Covered, visibly.** Today only `:legacy_trigger_no_pk_args` reaches the screen. Show a `Warning` chip beside `Covered`, the cause and optional fix; sort warned rows above other Covered rows; the summary card says `1 table has a warning. It does not block Ready.` Header and schema status are unchanged. A Needs a fix row lists errors first, then warnings. Add "Coverage warning" to `GLOSSARY.md` before the UI changes.
  - **Reversibility:** easy.

### Check again (COV-06)

- **D-11: Rename `Refresh coverage` to `Check again`** (button, alert copy, docs, tests). Keep one control. Add `phx-disable-with="Checking…"` and, after a manual check only, announce the schema result once in a polite live region. The poll stays silent.
  - **Reversibility:** easy.
  - **Rationale:** matches "Couldn't check" and the fix loop. A fix that edits config (`primary_key:` removal, `expected_uncovered_tables`) says "restart your app", because the check reads loaded config.

- **D-12: The card's next step becomes `Apply each fix outside Threadline, then select Check again.`** It replaces the pointer to `mix threadline.health.coverage`, whose reason is now on the page. Ready has none, apart from D-10's sentence.
  - **Reversibility:** easy.

### Timeline link (COV-06)

- **D-13: `View activity` always sends `table_schema` and `table`, including `public`.** Today a public link omits the schema, so Timeline also lists same-named tables from other schemas. Only Covered rows link. Timeline re-runs authorization and `scope_query_fn`; the link carries nothing else.
  - **Reversibility:** easy; a browser spec and `guides/operator-surface.md` assert the old form.

- **D-14: A partitioned parent has no link; it says `Changes are listed under each partition.`** PostgreSQL records them under the partition's name (verified: a row trigger on a parent reports `TG_TABLE_NAME` = the partition), so the parent's link always finds nothing.
  - **Reversibility:** easy.

### `expected_tables` and expected gaps

- **D-15: The UI does not mention `verify_coverage` `expected_tables`.** The guide states the rule: add a `public` table to the list in the same change that adds its capture, when losing its history would be a defect. Names are checked in whichever `--schema` the run uses, so do not add a non-public name to a default run. The walkthrough description repeats it.
  - **Reversibility:** easy.
  - **Rationale:** the running app cannot know what CI is configured with.

- **D-16: Name the other way out of Not covered** inside the Add capture disclosure: `Not meant to be recorded? Add it to expected_uncovered_tables and restart your app.` A Needs a fix table that is also listed there says so in one sentence and keeps its fix.
  - **Reversibility:** easy.

### CLI

- **D-17: Finding messages include a `mix` command only under D-05's rule.** They embed unquoted `schema.table` today. Safe names keep byte-identical messages. Closes a 271 deferred item.
  - **Reversibility:** easy (message text is not a contract).

### Catalog and proof (CAT-04, FLOW-01 share)

- **D-18: Screens → Coverage is a folder of vignettes rendering one shared page body** that the mounted view also renders. Extract it from `CoverageLive` with per-row components (120-line function limit) and `static_preview`. Fixtures go through `Verdict.build` with findings made by the same constructors the inspection uses, never hand-written structs. List in `272-UI-SPEC.md`.
  - **Reversibility:** easy.

- **D-19: One user flow, "Fix a table that isn't recorded":** find it, apply the fix, check again. One scenario, identical rows across steps.
  - **Reversibility:** easy.

- **D-20: Mounted proof owners.** Each live claim has one owner:

| Claim | Owner |
|---|---|
| The copied text, run unchanged, then Check again gives Covered and Ready, for each cause | new `test/threadline/operator_surface/live/coverage_fix_loop_test.exs` (real PostgreSQL; SQL through the repo, `gen.triggers` into a temp migrations path then migrated) |
| Row copy, warnings non-blocking, pointer rows, open state, Timeline link lands on the right schema's records | `live/coverage_live_test.exs` |
| Statements, table facts, hand-named trigger | `health/verdict_test.exs` |
| The page issues only reads across mount, expand and check | `coverage_live_test.exs` (query telemetry) |
| Denied users cause none of the new queries | `coverage/denied_access_test.exs` |
| Browser loop, disclosure survives a poll, 390px, keyboard | `examples/.../e2e/tests/operator-coverage-readiness.spec.ts` |
| Stories render | `storybook_stories_test.exs`, `operator-storybook.spec.ts` |

  Update `route.coverage` states, actions and proof refs in `operator-journey-inventory.json`, then `mix run scripts/regenerate_operator_inventory.exs`.

- **D-21: Ship as fixes plus additive detail keys.** `CHANGELOG.md` Unreleased, action first: the button name, the public Timeline link now naming the schema, `details.statements`, commands for mixed-case names.
  - **Reversibility:** n/a. Publishing to Hex is the maintainer's action.

### Claude's Discretion

- Module and function names, row component split, sidebar index of the new flow.
- Sentence polish within the specifics table, using the ux-writing checks.
</decisions>

<code_context>
## Existing Code Insights

### Gaps to close

| # | Gap | Where | Basis |
|---|-----|-------|-------|
| 1 | Needs a fix row shows only "Run the coverage check" | `coverage_live.ex:216-227` | source |
| 2 | Warnings are on the snapshot entries but never rendered | `verdict.ex`, `coverage_live.ex` | source |
| 3 | Public Timeline link omits `table_schema` | `coverage_live.ex` `timeline_table_path/3`; `query.ex:716` | source |
| 4 | Partitioned parent links to an empty Timeline | `trigger_sql.ex:379,565,577` | verified on PostgreSQL 16 |
| 5 | Add capture offered for a table with no primary key | `presentation.ex:537`; generator moduledoc | source |
| 6 | Add capture offered for a `threadline_table?` name the generator refuses | `threadline.gen.triggers.ex:213`; `storage_schema.ex:244` | source |
| 7 | Covered check matches trigger name only, findings also match function name | `health.ex` `fetch_threadline_covered_tables`; `trigger_catalog.ex` | source; 271 verification INFO |
| 8 | Messages embed unquoted names in `mix` commands | `trigger_findings.ex` `fix_command/2` | source |
| 9 | Open disclosure likely closes on each patch | `coverage_live.ex:238` | inferred, prove first |

Also verified: `CREATE OR REPLACE TRIGGER` re-enables a disabled trigger; `SET NOT NULL` on a `NOT NULL` column succeeds.

### Reusable assets
- `Snapshot.entries` already carries `findings`, `inherited_from`, `capture_via`, `captured_below`.
- `Presentation.coverage_remediation/2` (move with the new module), `UI.Display.inline_copy`, clipboard toast templates already in the page shell.
- Storybook `Wrapper.operator_screen` needs a schema attribute so the header chip reads like the page. `PolicyRedactionLive.inspection/1` is the model for a shared page body.

### Contracts that assert today's behavior (expect to update)
- `live/coverage_live_test.exs` (`<th>SOURCE</th>`, next-step sentences, `Refresh coverage`), `coverage_doc_contract_test.exs`, `health/verdict_agreement_test.exs:127-128` ("trigger problem"), `presentation_test.exs:370-432`, `style_byte_lock_test.exs` if CSS changes.
- Example app: `storybook_stories_test.exs` (~lines 574, 2500-2530; line 2367 refutes `screens/coverage/tracked_ready.story.exs`, so do not use that filename), `operator-coverage-readiness.spec.ts`, `operator-storybook.spec.ts`.
- Guides: `operator-surface.md` (Row actions, Refresh, Schema selection), `domain-reference.md`, `production-checklist.md`.

### Limits
800 lines per file, 120 per function (`source_size_contract_test.exs`). `trigger_findings.ex` is at 554.
</code_context>

<specifics>
## Specific Ideas

### Cause and fix copy

`{…}` is filled from finding details. "command" means `mix threadline.gen.triggers --tables schema.table`, followed by "Apply the migration, then select Check again."

| Situation | Code / reason | Cause shown | Fix |
|---|---|---|---|
| No trigger | state Not covered | No capture, so changes aren't recorded. | command |
| No trigger, no primary key | D-08 | No capture, and no primary key to identify rows. | precondition, command |
| Switched off | `capture_trigger_disabled` `D` | Capture is switched off, so changes aren't recorded. Changes made while it was off are not in history. | `ENABLE TRIGGER` SQL |
| Replica only | same, `R` | Capture runs only during replication, so your app's changes aren't recorded. | `ENABLE ALWAYS TRIGGER` SQL |
| Twice | `duplicate_capture_trigger` | {n} capture triggers record every change more than once. | `DROP TRIGGER` SQL (D-02) |
| Twice on a partition | same, inherited | This partition has its own capture on top of its parent's. | `DROP` SQL. Don't add capture to this partition again. |
| Key changed | `pk_drift` `key_mismatch` | Capture records {recorded} as the key, but the table's key is {expected}. | command |
| Key column gone | `recorded_column_missing` | Capture records key column {missing}, which the table no longer has. | command |
| Old trigger, other key | `legacy_trigger_on_non_id_key` | An older trigger records `id`, but the table's key is {expected}. | command |
| Key dropped | `no_primary_key` | The table has no primary key, so a change can't be matched to its record. | precondition, command |
| Override, no index | `override_without_qualifying_index` | `primary_key:` names {columns}, which have no unique index. | `SET NOT NULL` and `CREATE UNIQUE INDEX` SQL. Writes wait while it builds. |
| Override not needed | `override_on_table_with_primary_key` | Config sets `primary_key:` for a table that has a primary key. | Remove that entry, then command and restart your app. |
| Shared function | `shared_capture_function` | Shares a capture function with {others}, so one can apply the other's field rules. | one command listing every affected table |
| Old trigger (warning) | `legacy_trigger_no_pk_args` | An older release installed this trigger, so Threadline can't detect a key change. | command, optional |
| Unknown code | any other | Threadline found a capture problem. | `mix threadline.health.coverage` |
| Inherited | `inherited_from` | Fix {parent}. This partition uses its capture. | pointer |
| Broken partition below | finding on a partition | Fix partition {partition}. | pointer |
| Expected gap | state | Listed in `expected_uncovered_tables`. / Not recorded by default. Does not block Ready. | none |

### Test approach
- `docker compose up -d --wait postgres`; prefix every Mix command with `DB_PORT=5433`. Never touch 5432. Do not call `pg_isready`, `verify.test_partitioned` or Playwright directly.
- Red first for each row of the gaps table.
- Finish with `DB_PORT=5433 mix ci.all` and `DB_PORT=5433 mix verify.example_browser`.
- Run `.planning/conventions/operator-ui-review-checklist.md`; capture both themes at 1440 and 390.
</specifics>

<deferred>
## Deferred Ideas

- Let `gen.triggers` capture a host table with a Threadline table name outside the storage schema (D-09).
- Detect an unsupported primary-key column type before the migration does.
- Regenerating does not repeat CLI-only `--store-changed-from` / `--except-columns`; note it in the generator guide or persist the flags.
- In a three-level partition tree, a leaf's `ENABLE` can name a copy that another row's `DROP` removes; applying one fix then checking again converges.
- One combined command for every Not covered table.
- `gen.triggers` output reminding about `expected_tables`.
- Phase 273: Results still shows old coverage words for host-recorded statuses; the env-gated `Phase251 Coverage availability boundaries` spec expects old copy.
</deferred>
