# Changelog

<!--
  This file is HUMAN-OWNED. release-please has no write access to it: its
  `changelog-path` points at CHANGELOG-GENERATED.md, and no `extra-files` entry
  or version marker may ever name this file. Bot-generated, commit-subject-
  derived release notes live in CHANGELOG-GENERATED.md, which is deliberately
  absent from the published package and from HexDocs. The release workflow,
  not release-please, renames the Unreleased block to the dated release
  heading on the release branch (bin/date-release-changelog).

  This is the changelog adopters read: it ships in the Hex tarball and renders
  on HexDocs. Write for an upgrader. Within a release entry, breaking changes
  and required action come BEFORE the feature tour — an upgrader's first two
  questions are "will this break me" and "what must I do". An explicit "None"
  beats omission, which reads as oversight.

  Entries dated 0.9.0 and earlier were written by release automation when this
  file was its target. They stay as published history.
-->

## Unreleased — highlights

_Nothing yet for the next release._

## [2.0.1] - 2027-01-01

Coverage results are now accurate. A table that Threadline records wrongly no
longer reads Covered or Ready, and only users with coverage permission see
coverage data. No public function signature, tuple shape or config key changed.

### Required action

- **The Coverage button is now Check again**, not Refresh coverage. Update any
  browser test or runbook that names it.
- **View activity now names the schema in its address**, `public` included
  (`table_schema=public`). A partitioned table has no link, because its changes
  are listed under each partition. Update tests that expect the old address.
- **Timeline table suggestions now need coverage permission.** If your mount has
  no `coverage_authorize_fn`, the **Table** filter offers no suggestions and no
  message about tables that are not audited. Typing a table name still filters.
  Pass `coverage_authorize_fn` to keep them. The suggestions list the `public`
  tables with an enabled capture trigger.
- **A database that read Ready, or passed CI, may now read Not ready.** A table
  whose trigger is disabled, duplicated, shared with another table or recording
  the wrong key now needs a fix, and so does each partition of such a table.
  Disabling the trigger on one partition loses that partition's writes.
  `trigger_findings/1` now reports it on the partition, and every partitioned
  table above it needs a fix.
  `mix threadline.verify_coverage` fails when a table in `:expected_tables`
  needs a fix, including a listed partition of a faulty parent. It counts the
  finding behind that row as gated and names its table, even in another schema.
  Run `mix threadline.health.coverage` to see why, with `--schema=NAME` outside
  `public`.
- **A trigger that records only some changes now needs a fix.** A table whose
  only Threadline-named trigger skips inserts, updates or deletes, runs only
  when listed columns change, has a `WHEN` condition or runs once per statement
  no longer reads Covered or Ready, and fails
  `mix threadline.verify_coverage` when listed. `mix threadline.gen.triggers`
  writes no such trigger in any release, so it was made or altered by hand.
  Its row or finding says whether a command is safe or you replace it yourself.
- **A partition with its own capture trigger records every write twice.** This
  happens when capture was generated for a partitioned table and also for one of
  its partitions, or when an audited table was attached as a partition. It now
  needs a fix, and so does every partitioned table above it. Run the
  `DROP TRIGGER` statement in the finding, or paste the migration code from its
  Coverage row, which checks each database first. Do not generate capture for
  that partition again. Rows already recorded twice stay.
- **`mix threadline.verify_coverage` rejects unknown arguments.** A mistyped
  switch such as `--shema=tenant` used to check `public` silently. It now stops
  with an error, so fix any such argument in CI.
- **Coverage output and telemetry counts change.** Threadline's seven tables are
  left out of the configured storage schema, and only there. The `covered` and
  `uncovered` measurements of `[:threadline, :health, :checked]` can move, and a
  host table such as `audit_actions` in another schema now appears.

### Changed

- Each Coverage row that needs attention now says why. It gives SQL, migration
  code or a command only for trigger setups where that fix runs in every
  environment and records no table less or twice; otherwise it says what is
  wrong and that you fix it by hand. It can also name the table to fix instead.
  Migration code removes a trigger only where the one that stays fires after
  every insert, update and delete. A table that records before-values needs
  `store_changed_from: true` in `:trigger_capture` before a command is shown.
  The Coverage table columns are Table, Status and Details. See "Rows you fix
  by hand" in the operator surface guide.
- The `:pk_drift`, `:legacy_trigger_no_pk_args` and `:shared_capture_function`
  messages no longer lead to double recording when a trigger was added by hand:
  they add the `DROP TRIGGER` to the same migration, or say to fix it by hand.
- `:capture_trigger_incomplete` is a new error finding, with the operations the
  trigger covers in `details.operations`.
- Where capture runs during replication (`ENABLE ALWAYS` or `ENABLE REPLICA`),
  a fix keeps it running: the command's migration runs
  `ENABLE ALWAYS TRIGGER` after it, and a trigger is turned on with
  `ENABLE ALWAYS` where plain `ENABLE` would stop it.
- A command is not shown when regenerating would store a column that capture
  hides today, or replace a capture function edited by hand.
- A warning now shows on its Covered row and in the summary, and does not block
  Ready.
- `details.statements` is new on `:capture_trigger_disabled`,
  `:duplicate_capture_trigger` and unindexed-override `:pk_drift` findings,
  including in `mix threadline.health.coverage --json`. A duplicate without
  Threadline's own trigger has none, nor does one whose triggers are not proven
  safe to remove (its message says to fix it by hand), and an unindexed
  override that leaves out a partition key has `details.partition_key_missing`
  instead. SQL a finding message gives you to run uses
  `DROP TRIGGER IF EXISTS`; what it adds to a migration checks the database
  first.
- Commands now appear for mixed-case table names, and no longer for names
  `mix threadline.gen.triggers` would refuse or a shell would misread. A finding
  message for such a name describes the step in words.
- `mix threadline.verify_coverage` prints `covered`, `needs_fix`, `uncovered`,
  `expected` or `missing` per table, then a `result:` line for the whole schema.
  The `summary:` line counts only `covered`.
- The Exports context opened from Results, its errors and the Redaction link
  now say Results, not Evidence: the chip reads "From Results" and the links
  "View these results" and "View results". A failed export result reads "Failed
  export". Routes, query parameters, `data-testid` names and Mix tasks keep
  `evidence`. Update tests that match the old text.
- A result your app records as `covered` or `uncovered` now reads Covered or
  Not covered, not Captured or Needs capture.
- Start a cleanup and Cleanup history say "cleanup" throughout, not "prune",
  for example "Cleanup request accepted. Follow its status here." Update tests
  that match the old text.
- Messages in Threadline Admin that named a setting, a module or an internal
  part now say what to do: export access denied, export history with no signed-in
  user, Row history for a table that is not set up, the Timeline message for an
  unknown table, and a Results link that doesn't point to a saved result.
- A redaction policy row for a configured table the database doesn't have now
  says to remove it from the redaction settings or correct its name, on the page
  and in `mix threadline.policy.show`. It no longer says to rerun
  `mix threadline.gen.triggers`.
- The Timeline limit warning reads "CSV, JSON and NDJSON downloads stop at
  10,000 rows. Narrow the filters to include everything." It is no longer shown
  where exports are turned off. Export history no longer repeats the opened
  search in a second summary card.
- The reference that titles a saved result is 24px, from the new
  `--tl-font-size-subtitle` token, instead of 28px.
- The Coverage page, its header result and Timeline use one set of words:
  Covered, Needs a fix, Not covered, Expected gap, Ready, Not ready and
  Couldn't check. "Needs capture" and "Ready for tracked tables" are gone from
  these screens.
- The header states one schema's result, such as
  `public: Not ready (2 tables)`, instead of a count of audited tables.
- A Not covered partition offers no **Add capture** command; its row names the
  partitioned table to add capture to. A partitioned table whose partitions
  already have capture gives the command and then the migration code that
  removes theirs.
- `[:threadline, :health, :findings_checked]` now also fires on each operator
  page load and coverage poll, with the counts for the schema it checked.
- `Threadline.Continuity.assert_capture_ready!/2` accepts mixed-case schema
  names and raises "was not found" for a system schema.

### Fixed

- A failed coverage check reads Couldn't check instead of keeping the last
  Ready.
- Actor activity shows "Actor activity unavailable" with a **Retry** button when
  a read fails, instead of failing the page, and logs a warning that names the
  kind of failure and nothing else. A list widened to 30 days no longer says to
  widen it further, and "+ 1 table" is singular.
- Start a cleanup now says that a cleanup is already queued or running, instead
  of disabling its buttons with no reason.
- A saved result no longer shows a field name in place of its title when it has
  no label of its own.
- After a saved search can't be deleted, **Keep saved search** no longer moves
  the error into Search tools.
- Row history for a record with no changes says that none are recorded, not to
  choose a later time. Where `scope_query_fn` narrows what the reader sees, it
  says that none are available in their current scope, and a time before their
  first visible change no longer says the record did not exist.
- Export history no longer offers **Refresh export history** when it can't tell
  who you are, which refreshing doesn't change.
- The transaction page no longer reports a capture fault for a deletion, or for
  an update that changed no captured field. It says which of the two happened.
  Actor history no longer adds "0 changes" to an insert or a deletion.
- Timeline no longer says a table "is not audited" when only the `public` schema
  was checked. It says no audited table of that name is in `public`.
- Every schema the Coverage selector offers now opens, including mixed-case,
  dotted and hyphenated names. `--schema` on `mix threadline.health.coverage`
  and `mix threadline.verify_coverage` accepts them too.
  `mix threadline.policy.show --schema` still takes identifiers only.
- A dotted schema name or a table name such as `odd-name` no longer hides or
  crashes trigger findings.
- A long schema name no longer makes the Coverage page scroll sideways on a
  phone.
- Selecting **Row history** on a transaction opens it in place. It no longer
  reloads the page as well, which could leave **Close** doing nothing.
- `mix threadline.verify_coverage` no longer crashes on an expected table that
  is also an expected gap.
- A user without coverage permission no longer causes a catalog query from
  Timeline, and Results no longer links them to Coverage.
- A health finding message no longer offers `mix threadline.gen.triggers` where
  the Coverage page holds it back. It says what to change first instead, and
  reminds you to repeat `--except-columns` where that applies.
- Following a health finding's fix no longer records a change twice where a
  second trigger was added by hand. A command comes with the removal for its
  migration, and the message for a switched-off trigger no longer tells you to
  turn it on beside another one.
- A shared capture function's redaction rules are no longer lost by the offered
  fix. Where a table uses another table's function and its own
  `:trigger_capture` entry doesn't list a hidden column, no command is shown
  until it does.
- The redaction policy page and `mix threadline.policy.show` no longer say to
  rerun `mix threadline.gen.triggers` where that would store a hidden column,
  stop recording before-values or replica writes, or record a change twice.
  The hint says what the Coverage row says instead. For a partition that records
  through its parent's trigger, it points at the parent's row.
- A capture function edited by hand is now noticed where the edit assigns with
  `=` or changes a value as the row is recorded. No command is offered to
  replace it, which would have stored what the edit hid. The Coverage page's
  overlap sentence now ends "Keep it at one level."
- The phone **Audit navigation** menu, **Look up a record**, **More filters**,
  full values and redaction policy rows now stay as you left them when the page
  refreshes in the background.

## [2.0.0] - 2026-12-28

This release raises the minimum to Elixir 1.17 and OTP 27. In Threadline Admin,
Audit cleanup gets its own **Start a cleanup** screen, records who started each
cleanup and how far back it reached, and says what to do after a failed cleanup.
The capture layer and Phoenix dependency ranges are unchanged.

### Breaking changes

- **Elixir 1.15 and OTP 26 are no longer supported.** The minimum is Elixir 1.17
  and OTP 27. This applies to capture-only adopters too.

No capture, semantics or public mount API changed.

### Required action

- On Elixir 1.15 or 1.16, or on OTP 26, upgrade your toolchain before upgrading
  Threadline.
- Installs that already have the cleanup history table: run
  `mix threadline.gen.retention_run_provenance`, then `mix ecto.migrate`, before
  deploying. The migration is additive and safe to repeat. New installs get it
  from `mix threadline.install`. Until the three new columns exist, reading and
  recording cleanup history fails. See the
  [upgrade guidance](guides/upgrade-path.md#current-unreleased-admin-changes).

### Changed

- **Start a cleanup** is always at the top of Audit cleanup. Estimating and
  confirming a cleanup happen on `/policy/retention/new` (a new route in the
  mounted Admin router); confirming returns to the history.
- A failed newest cleanup shows when the next one runs and offers **Run cleanup
  again**; a failed row shows how many rows it deleted before it stopped.
- **Evidence** is now labelled **Results** in the Admin navigation (**Cleanup
  results** inside Audit cleanup). The `/evidence` route, modules and CLI keep
  their names.
- A saved result is laid out as a detail view, with its recording details shown
  inline.
- The sidebar has a new **Time** setting (Local or UTC) beside the theme choice.
  UTC is the default.
- The Redaction schema choice applies as soon as you select it, and the separate
  refresh button is gone: reload the page to check again.

## [1.2.0] - 2026-11-14

The optional Phoenix surface is presented as Threadline Admin, with the approved
brand assets, connected investigation and Operations flows, and clearer adoption
and upgrade guidance. The capture layer and supported dependency ranges remain
unchanged.

### Breaking changes

None to the supported capture, semantics or public mount APIs. Missing or
statically invalid mount authorization is rejected at compile time; opaque
expressions are validated at runtime and unusable values refuse access. See the
required action below.

### Required action

- Admin mounts must provide a usable unary `:authorize_fn`. A host authentication
  pipeline alone is insufficient. Use
  `adopter_acknowledges_unauthenticated: true` only for an intentionally public
  mount; it must be the literal `true` in every environment.
- On Retention, use **Preview retention**, then **Review and confirm**, and enter
  the exact policy name before **Prune now**. Estimates cover the global
  configured worker store; an operator's or tenant's query scope does not narrow
  it. Review run history after an uncertain result before another deliberate
  attempt.
- No database migration, trigger regeneration or dependency-floor change is
  required. Capture-only adopters need no Admin mount or font migration. See the
  [current upgrade guidance](guides/upgrade-path.md#current-unreleased-admin-changes)
  for refusal and recovery details.

### Changed

- Threadline Admin uses the approved identity, private embedded font aliases and
  native immediate-submit Dark, Light and System controls. The existing font and
  script opt-outs and host-owned authentication boundaries remain.
- Investigation keeps committed query and return context through Timeline,
  transaction, row-history, actor, correlation and saved-search flows. Operations
  separates export readiness and recorded Retention outcomes from transient
  preview estimates, with explicit recovery and confirmation boundaries.
- Narrow host slots reflow Timeline controls without hiding overflow. Page
  headlines use the approved heading-family token; compact preview labels keep
  their dense-interface type role.
- README, example and guides distinguish current adoption instructions, historical
  release context and superseded brand/font source. Local checks do not imply
  hosted CI, publication or observed adopter understanding.
- The contributor guide, configuration and commands reference and adoption-pilot
  guide are updated. Maintainer-only Mix aliases changed; a dependency's aliases
  are not exposed to the host application.

## [1.1.0] - 2026-10-23

Threadline 1.1.0 refines the optional operator surface for real
investigations and makes retention runs record their outcome durably.

### Breaking changes

None.

### Required action

None. No migration, trigger regeneration or configuration change is needed.

### Changed

- Transaction details pair each database transaction with its own row changes
  and distinguish absent data from `null` values and read failures.
- Timeline keeps the applied query and its rows together while a replacement
  search is pending, and separates a filtered empty result from a retryable
  read error. Actor and correlation pivots, saved searches and share URLs keep
  the applied query.
- Timeline exports carry the committed filters through to a protected download
  and return to the same search; export and retention actions stay blocked
  after a socket loss until fresh persisted state is rendered.
- Coverage, Evidence and Redaction pages separate confirmed-empty results from
  unavailable reads and stale data.
- Clipboard controls report success only after a confirmed write and offer a
  selectable fallback when copying fails.

### Fixed

- `Threadline.Retention.purge/1` records a failed run when it stops early
  (disabled or invalid policy, or an error mid-run) instead of leaving the run
  marked as running, and keeps partial deletion counts.

## [1.0.1] - 2026-10-08

Threadline 1.0.1 hardens actor-reference validation at the audit transaction
and job boundaries.

### Breaking changes

None.

### Required action

None.

### Fixed

- `Threadline.Audit.transaction/3` rejects malformed actor references before
  opening the database transaction, and `Threadline.Job.actor_ref_from_args/1`
  safely classifies present non-map actor data instead of raising.

## [1.0.0] - 2026-10-07

`Threadline.Capture.AuditTransaction` and `Threadline.Semantics.AuditAction` no
longer declare a direct Ecto association to each other, enforcing this
project's capture/semantics layer boundary at the schema level. Reading the
linked action still works the same way through `Threadline.transaction_context/2`
and `Threadline.incident_bundle/2`.

### Breaking changes

- PostgreSQL 15 is the supported minimum. PostgreSQL 14 adopters must upgrade
  their database before upgrading Threadline.
  <!-- threadline:upgrade:1.0:pg-floor -->

- `Threadline.Job.context_opts/2` now rejects unsupported `extra` keys and
  malformed context IDs with `ArgumentError`; integer `:job_id` and
  `:correlation_id` values are converted to strings. Required action: remove
  unsupported extras and provide string, integer, or `nil` context IDs.
  <!-- threadline:upgrade:1.0:job-context -->

- These functions are no longer part of the documented API; they are still
  callable and may change in 1.x:
  - `Threadline.Evidence.Proof.present_record/1`
  - `Threadline.Evidence.Proof.record_claim_assessment/1`
  - `Threadline.StorageSchema.quote_ident/1`
  - `Threadline.StorageSchema.qualify/2`
  - `Threadline.StorageSchema.function/2`
  - `Threadline.StorageSchema.parse_table_identifier/1`
  - `Threadline.StorageSchema.qualified_host_table/1`
  - `Threadline.StorageSchema.host_table_suffix/1`
  <!-- threadline:upgrade:1.0:hidden-apis -->

- `Threadline.timeline/2`, `Threadline.timeline_page/2`, and
  `Threadline.actor_history/2`, `Threadline.actor_window/3`,
  `Threadline.correlation_bundle/3`, `Threadline.export_csv/2`, and
  `Threadline.export_json/2` now raise `ArgumentError` for unknown filter or
  option keys; `:surface` and `:params` are not accepted. Required action:
  remove unknown keys from calls to these functions. The direct
  `Threadline.Export.to_csv_iodata/2`, `to_json_document/2`,
  `count_matching/2`, `csv_header/1`, `format_changes_iodata/3`,
  `stream_changes/2`, and `stream_export_rows/2` functions also reject unknown
  option keys, including `:surface` and `:params`.
  <!-- threadline:upgrade:1.0:strict-options -->

- `Threadline.transaction_context/2` now returns `{:ok, %Threadline.Investigation.LinkedTransaction{}}`
  or `{:error, :not_found}` instead of a bare struct. Before:

  ```elixir
  ctx = Threadline.transaction_context(id, repo: Repo)
  if ctx.transaction, do: render(ctx)
  ```

  After:

  ```elixir
  case Threadline.transaction_context(id, repo: Repo) do
    {:ok, ctx} -> render(ctx)
    {:error, :not_found} -> :not_found
  end
  ```

  The 0.12 idiom of matching `%LinkedTransaction{transaction: nil}` for a
  missing transaction no longer happens — a missing id and an id filtered out
  by the scope both now return `{:error, :not_found}`, and an existing
  transaction with no visible changes now returns
  `{:ok, %LinkedTransaction{changes: []}}` with its transaction set. Required
  action: use `Threadline.transaction_context!/2` when absence is a bug, or
  `case` on the tuple.
  <!-- threadline:upgrade:1.0:linked-lookup-shape -->

- `Threadline.audit_transaction/2`, `transaction_context/2` and
  `incident_bundle/2`, and their `!` siblings, accept only `:repo`,
  `:storage_schema`, `:scope` and `:scope_query_fn` — `:surface`, `:params`
  and `:preload` now raise `ArgumentError` (previously silently dropped or
  honored). A binary id that is not a valid UUID now returns
  `{:error, :not_found}` (the bangs raise `Threadline.NotFoundError`) instead
  of raising `ArgumentError`; a non-binary id still raises. A
  `scope_query_fn` configured for these three now sees the transaction row
  under `surface: :transaction_header` with a single `[at]` binding, and its
  changes under `surface: :transaction`. Missing `:repo` raises `KeyError`
  before the id is checked, regardless of the id shape. Required action: drop
  those option keys from calls to these three lookups; give your
  `scope_query_fn` a `:transaction_header` clause.
  <!-- threadline:upgrade:1.0:transaction-lookup-options -->

- An un-hydrated `AuditTransaction.action` is now `nil` instead of
  `%Ecto.Association.NotLoaded{}`. `AuditTransaction` no longer declares
  `belongs_to :action, Threadline.Semantics.AuditAction` and `AuditAction` no
  longer declares `has_many :transactions, Threadline.Capture.AuditTransaction`,
  so a bare `Repo.preload(transaction, :action)` in adopter code now raises.
  Required action: read the linked action through
  `Threadline.transaction_context/2` or `Threadline.incident_bundle/2`, or
  query `audit_actions` directly by `action_id`. The `action_id` column and its
  foreign key are unchanged.
  <!-- threadline:upgrade:1.0:association-hydration -->

- `Threadline.Query.TimelinePage` is removed. `Threadline.timeline_page/2`
  (and the row-history, actor-window and correlation-bundle pagers) return
  `%Threadline.Page{entries, cursor, has_more}`; `next_cursor` is now
  `cursor`; `has_more` is exact, so a final full page no longer returns a
  cursor; passing `cursor: nil` raises `ArgumentError` — start a walk with
  `cursor: :start` or omit `:cursor`. Required action: pattern-match
  `%Threadline.Page{}` and read `.cursor` / `.has_more`.
  <!-- threadline:upgrade:1.0:timeline-page -->

- `Threadline.Query.ActorHistoryPage` is removed. `Threadline.actor_history/2`
  returns `%Threadline.Page{entries, cursor, has_more}`: `next_cursor` and
  `prev_cursor` are replaced by one `cursor` for the direction walked
  (`{:before, %{occurred_at, id}}` when walking newer) plus exact `has_more`.
  Required action: pattern-match `%Threadline.Page{}` and read `.cursor` /
  `.has_more`.
  <!-- threadline:upgrade:1.0:actor-history-page -->

- `Threadline.row_history/2,3` now take one keyword opts list (filters and
  paging options together) and return at most 200 changes by default,
  newest first. Pass `limit: :infinity` for the whole history, or `cursor:
  :start` (with optional `page_size:`) to page through it as a
  `%Threadline.Page{}`. `:limit` combined with `:cursor`, or `:page_size`
  without `:cursor`, raises `ArgumentError`. `actor_window/3` and
  `correlation_bundle/3` gain the same `cursor:`/`page_size:` paging option
  while keeping their existing `(subject, filters, opts)` shape. Required
  action: pass `limit: :infinity` if you relied on the previous unbounded
  default.
  <!-- threadline:upgrade:1.0:bounded-row-history -->

- The `Threadline.Telemetry` `emit_*` functions and
  `Threadline.Query.export_changes_query/1,2` no longer appear in the
  generated docs. They were internal helpers, not part of the supported API,
  and remain callable but unsupported. Required action: none for adopters
  using the documented API.
  <!-- threadline:upgrade:1.0:hidden-helpers -->

- Passing a non-nil `:scope` without a 3-arity `:scope_query_fn`, or a
  `:scope_query_fn` that is not 3-arity, now raises `ArgumentError` on every
  scoped read — `timeline/2`, `timeline_page/2`, `row_history/3`,
  `actor_history/2`, `actor_window/3`, `correlation_bundle/3`,
  `audit_changes_for_transaction/2`, `audit_transaction/2`,
  `transaction_context/2`, `incident_bundle/2`, `export_csv/2`,
  `export_json/2`, and both operator-surface transports (LiveView mounts and
  the HTTP export controller) — instead of silently reading every tenant's
  rows. `scope: nil` with a `scope_query_fn` configured still reads unscoped
  (the host's explicit unscoped authorization, for example an
  `authorize_fn` that returns `:ok` for admins). Required action: pair every
  non-nil `:scope` with a 3-arity `scope_query_fn`, or pass `scope: nil` for
  an intentionally unscoped read; end your `scope_query_fn` with a deny-all
  clause (`where(query, false)`) rather than a catch-all that returns the
  query unchanged.
  <!-- threadline:upgrade:1.0:fail-closed-scope -->

### Deprecations

- `Threadline.Query.audit_transaction/2` is deprecated in favor of
  `Threadline.audit_transaction/2`. It still returns the transaction or
  `nil`, still raises `ArgumentError` on a malformed id, and its `:preload`
  option — including passing `:action` (or `transaction: :action`), which
  still returns a hydrated `.action` and still emits one deprecation warning
  per call — still works. It emits one compiler deprecation warning naming
  `Threadline.audit_transaction/2`. Removal is no earlier than Threadline 2.0.
  <!-- threadline:upgrade:1.0:deprecated-query-audit-transaction -->

- Passing `:action` (or `transaction: :action`) in the `:preload` option of
  `Threadline.Query.audit_changes_for_transaction/2` still works and still
  returns a hydrated `.action` — it now emits one deprecation warning per call.
  Removal is no earlier than Threadline 2.0.
  <!-- threadline:upgrade:1.0:deprecated-preload-action -->

- `Threadline.row_history/4` (the retired `(schema, id, filters, opts)`
  shape) still works and keeps its previous unbounded default. It emits one
  compiler deprecation warning naming `row_history/3`. Removal is no earlier
  than Threadline 2.0.
  <!-- threadline:upgrade:1.0:deprecated-row-history-4 -->

- `Threadline.history/3` still works and keeps its previous unbounded default
  and its plain `%AuditChange{}` return shape. It emits one compiler
  deprecation warning naming `row_history/3` — pass `limit: :infinity` for
  the same unbounded read; map `.audit_change` on a `row_history/3` result to
  recover the same struct this function returns. Removal is no earlier than
  Threadline 2.0.

  <!-- threadline:upgrade:1.0:deprecated-history-3 -->

- `Threadline.row_history_page/2,3,4` still works and keeps its previous
  "absent or `nil` `:cursor` means first page" convention. It emits one
  compiler deprecation warning naming `row_history/3` — pass `cursor: :start`
  (with optional `page_size:`) instead. Removal is no earlier than
  Threadline 2.0.
  <!-- threadline:upgrade:1.0:deprecated-row-history-page -->

- `Threadline.actor_window_page/1,2,3` still works the same way. It emits one
  compiler deprecation warning naming `actor_window/3` — pass `cursor: :start`
  (with optional `page_size:`) instead. Removal is no earlier than
  Threadline 2.0.
  <!-- threadline:upgrade:1.0:deprecated-actor-window-page -->

- `Threadline.correlation_bundle_page/1,2,3` still works the same way. It
  emits one compiler deprecation warning naming `correlation_bundle/3` — pass
  `cursor: :start` (with optional `page_size:`) instead. Removal is no
  earlier than Threadline 2.0.
  <!-- threadline:upgrade:1.0:deprecated-correlation-bundle-page -->

- `Threadline.actor_history/2`'s `:after`, `:before` and `:limit` options
  still work and each still emits one deprecation warning per call. They are
  replaced by `cursor:` (a map, or `{:before, map}` to walk newer) and
  `page_size:`. Removal is no earlier than Threadline 2.0.
  <!-- threadline:upgrade:1.0:deprecated-actor-history-options -->

### Changed

- Options and results now have named types. Dialyzer users may see new warnings on calls Threadline already rejects at runtime.

### Added

- `Threadline.audit_transaction/2`, and `audit_transaction!/2`,
  `transaction_context!/2`, `incident_bundle!/2`, which raise
  `Threadline.NotFoundError` when the id is missing or filtered out by the
  scope. `Threadline.NotFoundError` implements `Plug.Exception` with status
  404.
- `[:threadline, :row_history, :truncated]` telemetry fires when
  `Threadline.row_history/3`'s default 200-row cap drops older changes.

## [0.12.0] - 2026-10-02

This release adds export and retention telemetry with a new telemetry guide, a
`limit:` option for `Threadline.history/3`, `--strict` and `--all-schemas`
flags for `mix threadline.health.coverage`, and a legacy-key health warning for
audit rows captured before 0.11. It carries three breaking changes, each with
a fix below.

<a id="breaking-changes-0-12-0"></a>

### Breaking changes

- A non-list `exclude:`/`mask:`/`except_columns:` on a
  `:threadline, :trigger_capture` table entry (for example `exclude: :ssn`)
  used to be ignored silently, so the column was never redacted or omitted. It now raises `ArgumentError` at config load
  and at trigger generation. Fix: wrap the column name in a list, e.g.
  `exclude: [:ssn]`. A non-string `mask_placeholder:` now raises
  `ArgumentError` instead of `FunctionClauseError`; no fix is needed beyond
  passing a string.
  <!-- threadline:upgrade:0.12:config-shape -->
- The `[:threadline, :operator_surface, :authorize]`, `[:threadline,
  :operator_surface, :export_authorize]` and `[:threadline, :operator_surface,
  :actor_ref_mismatch]` telemetry events no longer carry `actor_ref`,
  `session_actor_ref` or `scope_actor_ref`, so telemetry never carries actor
  identity. Fix: remove those keys from your handler's pattern matches and
  read the actor from your own session or scope instead. `result`, `count`,
  `path` and `scope_keys` are unchanged; `actor_ref_mismatch` is now a pure
  incidence counter with no metadata.
  <!-- threadline:upgrade:0.12:telemetry-actor -->
- The `[:threadline, :health, :checked, :error]` telemetry event's metadata is
  now `%{exception: module}` instead of `%{error: message}`, because
  exception messages can echo database values. Fix: match `%{exception: mod}`
  in your handler; `Threadline.Telemetry.emit_health_checked_error/1` now
  takes the exception struct itself, not a string.
  <!-- threadline:upgrade:0.12:health-error -->

### Added

- `Threadline.history/3` accepts a new `limit: n` option, returning at most
  the n most recent changes (`captured_at desc, id desc`). It is additive and
  the default is unchanged (unbounded); use `row_history_page/4` for keyset
  paging.
- `[:threadline, :export, :completed]` and `[:threadline, :export, :failed]`
  telemetry events, firing once per logical export (eager CSV/JSON, the async
  export job, and the chunked operator-surface download) with `row_count`,
  `duration`, and `format` so you can alert on export failures and track
  export volume without polling.
- `[:threadline, :retention, :purge, :start/:stop/:exception]` span events and
  a `[:threadline, :retention, :batch_purged]` event per purge batch, with
  rows-deleted counts, so a scheduled retention purge is observable the same
  way exports are.
- The `Threadline.Telemetry` module documentation now lists every telemetry
  event in one table (name, measurements, metadata, and when it fires),
  replacing a partial prose list.
- A new [Telemetry guide](guides/telemetry.md) with an `attach_many` example
  per event family, a metrics-library example, handler-safety and
  cardinality guidance, and a recipe for observing Threadline's own database
  queries through your host repo's own `[:my_app, :repo, :query]` event.
- `Threadline.Health.legacy_key_findings/1` reports a new
  `:unresolved_legacy_keys` warning per table for audit rows captured before
  0.11 that `history/3` cannot find by key, with a link to the upgrade
  guide's backfill step; it is time-limited and capped.
- `mix threadline.health.coverage --strict`: exit 1 via `exit({:shutdown, 1})`
  when any `:error`-severity finding is present in the checked schema
  (`trigger_findings/1` plus the new `legacy_key_findings/1`). Composes with
  `--json` and `--schema`. Uncovered tables and `:warning` findings never
  fail `--strict`; use `mix threadline.verify_coverage` for the
  positive-list gate. A cancelled `:unresolved_legacy_keys` probe (typically
  a missing row-history index) prints a stderr hint and never fails
  `--strict`.
- `mix threadline.health.coverage --all-schemas`: checks every reportable
  schema in one batched catalog snapshot (never a per-schema loop) instead
  of a single `--schema`, as a schema-keyed table or, with `--json`, an
  envelope (`{"schemas": {"<name>": <single-schema payload>, ...},
  "summary": {...}}`) whose `schemas` values are byte-identical to what
  `--schema=NAME --json` prints for that schema. Cannot be combined with
  `--schema`. A schema that is itself a member of a PostgreSQL extension is
  excluded; a schema with no reportable tables and no findings is omitted.
  `--strict --all-schemas` gates the union of every reported schema's
  `:error` findings.

### Fixed

- `mix threadline.health.coverage` now raises on unknown or misspelled
  options (for example `--stict`) instead of silently ignoring them. No
  action needed unless you were passing a typo'd flag and relying on it
  being a no-op; fix the flag name. It also now raises on a stray
  positional argument (for example a dropped leading `--`, as in
  `schema=public` instead of `--schema=public`) instead of silently running
  against the default `"public"` schema. No action needed unless you were
  relying on a malformed argument being ignored; fix the argument.
- `[:threadline, :operator_surface, :authorize]`'s `path` metadata now comes
  from the mount macro's own compile-time path argument instead of the live
  request path. If you mount `threadline_operator_surface/2` under a dynamic
  router segment (for example `/accounts/:account_id/audit`), `path` now
  reports the un-substituted route template (`"/accounts/:account_id/audit/theme"`)
  instead of the real segment value matched for that request. No action
  needed unless you mount under a dynamic segment and pattern-match `path`'s
  exact value.
- `Threadline.Retention.purge/1`'s dry run now counts the audit transactions
  the purge itself would empty, so `deleted_transactions` matches what a
  completed run deletes. It used to count only transactions that were
  already empty before the run. No action needed.
- CSV export now quotes a field containing a lone carriage return (for
  example a `table_name` or correlation id with an embedded `\r`), which
  spreadsheet and Python CSV readers otherwise read as a line break,
  splitting one audit row into two apparent records. Values unaffected by
  this are byte-identical to before; for an RFC 4180-compliant reader, a
  newly-quoted value round-trips unchanged.
- Rolling back a whole `mix threadline.gen.triggers` chain whose rerun gave a
  table its own capture function (redaction, exclusions or
  `store_changed_from`) no longer leaves that function behind. The first
  trigger migration's `down` now removes it too, as long as no trigger still
  uses it, and never with `CASCADE`. For a chain whose first trigger
  migration was generated by 0.11.2 or earlier, see the
  [Rolling back](guides/upgrading-to-0.11.md#rolling-back) section of the
  upgrade guide for the cleanup step.
- `Threadline.Retention.purge/1` now returns a `dry_run` key on every result
  map: `false` for a real purge (previously absent) and `true` for a dry run
  (unchanged), and its success type documents it. No action needed unless you
  match the real-purge result map exactly; a pattern on a subset of keys is
  unaffected. The `:dry_run` option
  doc now also states explicitly that `:batch_size` and `:max_batches` are
  ignored when `dry_run: true`: the preview was always a single full-table
  count rather than a batched simulation, so passing either alongside
  `dry_run: true` was already a no-op. No action needed.

## [0.11.2] - 2026-09-29

This release refreshes a locked dependency to clear published security
advisories and changes no public API or configuration.

### Breaking changes

None.

### Security

- `mint` bumped to 1.11.0 (with `hpax` 1.1.0), fixing three advisories:
  EEF-CVE-2026-91043 (high; GHSA-9x8p-qrf4-jq7g), EEF-CVE-2026-92103
  (GHSA-q95c-ccq6-j5j6) and EEF-CVE-2026-94194 (GHSA-gvrc-75rc-7gj9, response
  smuggling through chunked framing). Threadline reaches `mint` only through
  its optional `req` dependency (`req` -> `finch` -> `mint`), so the package's
  own requirements do not change. Applications that depend on `req` should run
  `mix deps.update mint` to pick up the fix.

### Changed

- No library code changed. CI now also builds and tests against the newest
  stable toolchain, Erlang/OTP 29.1.1 with Elixir 1.20.4 and PostgreSQL 18.6.
  That lane is tested-on evidence, not a change to the supported floor.

## [0.11.1] - 2026-09-27

This release refreshes a locked dependency to clear a published security
advisory and changes no public API or configuration.

### Breaking changes

None.

### Security

- `mint` bumped to 1.10.1, fixing a response-smuggling advisory
  (EEF-CVE-2026-82672 / GHSA-rj5m-69wp-cxq9). Threadline reaches `mint` only
  through its optional `req` dependency (`req` -> `finch` -> `mint`), so the
  package's own requirements do not change. Applications that depend on `req`
  should run `mix deps.update mint` to pick up the fix.

### Changed

- No library code changed. The supported toolchain range is now tested
  exactly rather than approximately: CI builds and tests against the pinned
  Erlang/OTP 27.3.4.15 and Elixir 1.17.3, and the minimum lane runs
  Erlang/OTP 26.2.5.21 with Elixir 1.15.8 on Ubuntu 24.04.

## [0.11.0] - 2026-09-26

Capture now resolves every supported primary-key shape -- single-column,
composite, or a configured override -- instead of assuming an `id` column.
History and as-of reads match those keys back exactly, including composite
keys given as a map or keyword list. Health reporting finds broken or
misconfigured capture, including two tables that were silently sharing one
capture function, which this release also fixes for tables regenerated
together going forward. See `guides/upgrading-to-0.11.md` for the full
upgrade procedure, including a backfill for existing rows.

### Security

Releases up to 0.10.2 could give two audited tables one per-table capture
function -- a table in `public` and a same-named table in another schema (for
example `public.billing_invoices` and `billing.invoices`), or two long table
names that begin with the same bytes. Only tables with per-table capture
settings -- redaction (`mask` or `exclude`) or `store_changed_from` -- ever
get a per-table function, so a table left on the default trigger was never
affected.

Two tables sharing one function had their triggers call whichever table's
migration ran last, so writes to the other table were captured under that
table's rules: a column one table masks or excludes could be stored in the
clear for the other, or the reverse. Rolling back one of the two tables'
0.10.x trigger migrations also drops the shared function with a cascade,
removing the other table's trigger along with it.

Upgrading does not rewrite `audit_changes`. Rows already captured for an
affected table before you regenerate its trigger stay exactly as written --
review them and remove or redact any your redaction policy requires.

Detect this with `mix threadline.health.coverage`, which reports
`shared_capture_function` for each affected table. Fix it by regenerating
every affected table together, for example `mix threadline.gen.triggers
--tables billing_invoices,billing.invoices`, then `mix ecto.migrate` --
migrations generated by this release refuse the unsafe order and apply
nothing. See the upgrade guide, `guides/upgrading-to-0.11.md`.

### Breaking changes

`Threadline.Health.trigger_coverage/1` — and so `mix threadline.verify_coverage`
and `mix threadline.health.coverage` — no longer counts a table as covered
when its Threadline trigger is disabled (`ALTER TABLE ... DISABLE TRIGGER`) or
enabled only for replica sessions (`ALTER TABLE ... ENABLE REPLICA TRIGGER`),
because writes to it are not being captured. A `verify_coverage` gate that
passed before this change can now fail on upgrade. Fix: `ALTER TABLE ...
ENABLE TRIGGER` (or `ENABLE ALWAYS TRIGGER` to keep firing for replica
sessions too).

`Threadline.history/3`, `Threadline.as_of/4`, and row history now raise
`ArgumentError` for an `id` whose keys do not match the schema's key fields
exactly, a `nil` key value, or a value that cannot be cast to the key field's
type. Earlier releases silently returned `[]` (or `{:error, :before_audit_horizon}`)
for these cases instead of raising. History for a table that has since been
dropped or renamed, or a key column that was retyped, keeps working: the
key's comparison type falls back to the schema field's Ecto type.

`mix threadline.install` now rejects flags it does not recognise and stops
with an error. Earlier releases ignored every flag, so a script that passed a
stray flag ran silently; remove any such flag. Positional arguments are still
ignored: a directory or repo is chosen only with `--migrations-path` or
`--repo`.

`mix threadline.gen.triggers` migrations now resolve the table's real primary
key and require one:

* Generating triggers for a table with no primary key and no `primary_key:`
  override now fails when the migration runs (`mix ecto.migrate`), instead of
  silently installing a trigger keyed only on a column named `id`. The error's
  hint gives the config to add.
* A primary-key column whose type has no stable text form for an audit key —
  `timestamptz`, `numeric`, a float, `json`/`jsonb`, an array, or `bytea` — is
  refused the same way. A table with such a key keeps its existing trigger,
  capturing exactly as before, until it is regenerated.
* A primary-key or declared `primary_key:` column listed in the table's
  `:mask` or `:exclude` is refused: redacting a key column would erase row
  identity from the audit trail.
* Once a table's trigger migration refreshes the global capture function to
  the version that resolves real primary keys, triggers generated by earlier
  releases on a table with no `id` column now record `table_pk` as `{}`
  instead of `{"id": null}`. This affects only rows that never had a usable
  identity in `table_pk`; rows with a meaningful key are unchanged.

### Required action

Only if `mix threadline.verify_coverage` now fails on a table it passed
before: the table's Threadline trigger is disabled or replica-only. Run
`ALTER TABLE ... ENABLE TRIGGER` (or `ENABLE ALWAYS TRIGGER`) to restore
capture, or remove the table from the expected-table list if it is
intentionally not audited.

Existing installs run `mix threadline.gen.row_history_index` once to add the
new `audit_changes_row_history_idx` index that `history`, `as_of`, and row
history now rely on (concurrent build; prints recovery steps if a build is
left `INVALID`). A fresh `mix threadline.install` creates it already.

Only if your scripts pass flags to `mix threadline.install`: remove the ones it
does not document.

Only if your repo sets `:priv` or is not named `Repo`:
`mix threadline.gen.triggers` now writes trigger migrations to the repo's own
migrations directory, where `mix ecto.migrate` reads them and where
`mix threadline.install` already wrote. Earlier releases always wrote to
`priv/repo/migrations`, which `mix ecto.migrate` did not read for such a repo.
Trigger migrations written there earlier stay where they are; move them into the
repo's migrations directory, or regenerate them, if you want them applied.
Otherwise none.

Only if `mix ecto.migrate` now stops on a trigger migration with a "no primary
key" error: add a `primary_key:` entry under
`config :threadline, :trigger_capture, tables: %{...}` naming a unique index
over `NOT NULL` columns, then rerun `mix threadline.gen.triggers --tables
<table>` and `mix ecto.migrate`. The error's hint gives a paste-ready
snippet when a qualifying index already exists.

Only if `mix ecto.migrate` now stops on a trigger migration naming a column
type such as `timestamptz`: that table's key has no stable text form for an
audit key and cannot be regenerated yet. Its existing trigger keeps
capturing under its current (pre-regeneration) behavior; no action is
required unless you want the primary key resolved, which is not yet
supported for that type.

Only if `mix ecto.migrate` now stops naming a column in `:mask` or
`:exclude`: remove that column from the table's redaction rules, or choose a
different `primary_key:` column set, then regenerate.

Only if you match on `table_pk = '{"id": null}'` for legacy no-`id` rows:
after regenerating that table's trigger, match `table_pk = '{}'` instead (or
match both, since un-regenerated triggers still write the old shape).

### Fixed

`Threadline.history/3` and `Threadline.as_of/4` now return rows for tables
with an integer-typed primary key. Earlier releases matched `table_pk` with a
jsonb-containment predicate that silently returned no rows for an integer,
string, or keyword-list `id` on these tables.

### Added

`Threadline.Health.trigger_findings/1` reports specific, actionable problems
with a table's capture trigger, each as a `%Threadline.Health.Finding{}` with
a `code`, `severity`, `schema`, `table`, `message`, and `details`. It is
catalog-only (no `SET`, DDL, or advisory locks), so it is safe to run through
PgBouncer transaction pooling and as a role with no table grants. Unlike
`trigger_coverage/1`, which defaults to the `"public"` schema, it checks every
non-system schema by default. The five codes:

* `:legacy_trigger_no_pk_args` (warning) — a trigger installed before primary
  keys were recorded, still keying on `id` implicitly.
* `:pk_drift` (error) — the trigger's recorded key set no longer matches the
  table's actual (or configured) primary key.
* `:shared_capture_function` (error) — more than one table shares a per-table
  capture function.
* `:duplicate_capture_trigger` (error) — more than one Threadline trigger
  installed on the same table.
* `:capture_trigger_disabled` (error) — the trigger is disabled or
  replica-only, so writes are not being captured.

Each finding's message names the qualified table and an exact fix command.
`trigger_findings/1` emits telemetry event `[:threadline, :health,
:findings_checked]` with measurements `%{errors: n, warnings: n}`.

`mix threadline.verify_coverage` now also fails when `trigger_findings/1`
reports an `:error`-severity finding for one of its expected tables, printing
warnings and errors on unlisted tables without failing on them.

`mix threadline.health.coverage` gains a FINDINGS section in its text output,
and an additive `findings` key in its `--json` output, alongside the existing
coverage keys.

`Threadline.history/3` and `Threadline.as_of/4` accept a composite key as a
map or keyword list naming every key field (atom- or string-keyed, any
order), and honor a table's `primary_key:` override, matching its declared
columns instead of the schema's Ecto primary key.

`mix threadline.gen.row_history_index` adds `audit_changes_row_history_idx`
to an existing install, for upgraders whose install predates this index.

`mix threadline.install` accepts `--migrations-path PATH` and `--repo`/`-r`.
`--migrations-path` is used as given, relative to the current directory, and
wins over everything else. `--repo` picks the repo whose migrations directory is
used; it may be given once. Without either flag the directory is chosen as
before, from the first repo in `:ecto_repos` and its `:priv` setting. In an
umbrella, run the task from the child app's directory.

`mix threadline.gen.triggers` accepts the same `--migrations-path PATH` and
`--repo`/`-r` flags and resolves its directory exactly as
`mix threadline.install` does, so both tasks write to and read from one
directory.

Trigger migrations now capture a table's real primary key, whatever its
name, type, or column count: a single column of any supported name, or a
composite key of more than one column. A table with no primary key can
declare one with `primary_key:` in `config/config.exs`:

    config :threadline, :trigger_capture,
      tables: %{"posts_tags" => [primary_key: ["post_id", "tag_id"]]}

enforced at migrate time against a qualifying unique index over the declared
columns. See "Primary keys" in the `mix threadline.gen.triggers` moduledoc.

### Changed

In default capture mode, `mix threadline.gen.triggers` now generates a trigger
migration for a table whose trigger name would exceed PostgreSQL's 63-byte
identifier limit, instead of failing. The trigger gets the name PostgreSQL
would store, `threadline_audit_<table>` cut to 63 bytes, and a rerun for that
table is recognised. Trigger names that fit are unchanged. Tables using
redaction rules or `--store-changed-from` now generate too: a table that is not
in the `public` schema, or whose name is longer than 36 bytes, gets its own
capture function whose name ends in a hash. Generated migrations drop a capture
function only when no trigger still uses it, and never cascade. A trigger
migration name that would exceed 63 bytes is shortened and ends in a hash of
its tables.

An invalid or oversized `--tables` value now stops the task with an error that
names the host table and its size in bytes, instead of a stack trace.

When the first repo in `:ecto_repos` cannot be loaded or its config raises,
`mix threadline.install` and `mix threadline.gen.triggers` write to
`priv/repo/migrations`, as before, and now print a warning naming the repo.

## [0.10.2] - 2026-09-24

`mix threadline.install` could give two or three of its generated migrations the
same version, so `mix ecto.migrate` refused to run them. Every release through
0.10.1 is affected. Since 0.1.0 the installer has computed each migration's
version from the current second, so the audit and semantics migrations shared a
version whenever both were written in the same second. The governance
migration, written since 0.6.0, could share it too. The installer now gives each
migration a distinct version that sorts after every migration already in the
directory.

Rerunning `mix threadline.gen.triggers` for tables that already had a trigger
migration, as the redaction drift guides instruct, wrote a migration that could
not be applied. Every release from 0.1.0 through 0.10.1 is affected. The
generator reused the first migration's name and module, and its trigger
statement could not replace a trigger that already existed. A rerun whose
table-derived name is already taken now gets a numbered name and module, such
as `threadline_triggers_posts_2`; a rerun for a different table set, and a first
run, are named as before. The rerun migration replaces the trigger in place, drops a
per-table capture function left behind when a table returns to the default
trigger, and rolling it back keeps capture on for tables that already had a
trigger migration.

Every generated trigger migration, including a first run, now uses
`CREATE OR REPLACE TRIGGER` (PostgreSQL 14 or later, the supported floor), so
it no longer applies on PostgreSQL 13 or older. For each table on the default
trigger it also drops a leftover per-table capture function; on a table without
one, PostgreSQL prints a harmless NOTICE during `mix ecto.migrate`.

### Breaking changes

None.

### Required action

None for an app that has already migrated, including one whose migration files
were renamed by hand, because the installer runs once.

If you are on an earlier release and `mix ecto.migrate` failed with the error
below, rename the numeric prefixes of every Threadline migration that shares the
duplicated version, including any `_threadline_triggers_*.exs` migration written
by `mix threadline.gen.triggers`. Keep the audit migration's prefix and give
each of the others a distinct, later timestamp so the order is
`_threadline_audit_schema.exs`, then `_threadline_semantics_schema.exs`, then
`_threadline_governance_schema.exs`, then any `_threadline_triggers_*.exs`
migration, which must run after the audit migration. Then re-run
`mix ecto.migrate`.

None for trigger migrations, unless a rerun of `mix threadline.gen.triggers`
wrote a migration that failed with one of the trigger errors listed under Fixed.
That migration never applied: delete its file, upgrade, and run
`mix threadline.gen.triggers` again.

### Fixed

- `mix threadline.install` no longer writes duplicate migration versions, which
  made `mix ecto.migrate` fail with
  `(Ecto.MigrationError) migrations can't be executed, migration version <N> is duplicated`.
  The versions are computed once, before any file is written, and sort after
  the newest existing migration, including a future-dated one.
- `mix threadline.gen.triggers` had the same kind of bug: run in the same second
  as the installer, its migration could share a version. It now uses the same
  version logic.
- The dedicated-schema advice now prints only after a fresh install that wrote
  all three migrations. A re-run that finds some Threadline migrations already
  present is told to keep `:storage_schema` unset, because switching then would
  split Threadline's tables across two schemas. The fresh-install advice no
  longer ends with a paragraph that contradicted its own steps.
- Rerunning `mix threadline.gen.triggers` for a table that already had a
  trigger migration now writes a migration that applies. Before, it failed with
  `(Ecto.MigrationError) migrations can't be executed, migration name threadline_triggers_<tables> is duplicated`
  when the rerun listed the same tables and both trigger migrations were
  pending together (a fresh or CI database, `mix ecto.reset`, or a rollback
  across both). Otherwise it failed with
  `trigger "threadline_audit_<table>" for relation "<table>" already exists`:
  on a database that had already applied the first trigger migration, or when
  the rerun listed a different set of tables, such as `posts` after
  `posts,users`.
- Rolling back a rerun trigger migration no longer leaves the table uncaptured.
  The generated migration explains its rollback: capture stays on with the
  policy the rerun installed, and if the rerun removed redaction rules, a
  rolled-back rerun continues unredacted until you regenerate the trigger
  migration.
- `guides/audit-indexing.md`, `guides/production-checklist.md`,
  `guides/how-threadline-works.md` and `guides/domain-reference.md` now state
  the real `storage_schema` default, `public`.

## [0.10.1] - 2026-09-22

A patch release that corrects the storage-schema advice `mix threadline.install`
prints on a new install, and the default the configuration reference states for
`storage_schema`. No library behavior changes: an install that followed the
getting-started guide, or that ignored the installer's advice, is unaffected.

### Breaking changes

None.

### Required action

None for most installs. One case needs a check: on 0.10.0, if you ran
`mix threadline.install` with no `storage_schema` configured, then followed its
advice to add `config :threadline, storage_schema: "threadline"` and re-ran the
task, the re-run kept the migrations it had already generated for `public`. Your
config then names a schema your migrations do not create. To fix it:

- **Not yet migrated:** delete the three generated `*_threadline_*_schema.exs`
  migrations and run `mix threadline.install` again. The dedicated schema is
  then frozen into the new migrations.
- **Already migrated:** remove the `storage_schema` key (or set it to
  `"public"`) so Threadline reads the tables where your migrations put them.
  Moving them to a dedicated schema is deliberate migration work — see
  [`guides/upgrade-path.md`](guides/upgrade-path.md).

### Fixed

- `mix threadline.install` now gives its storage-schema advice after generating,
  names the migration files it just wrote, and says to delete them before
  re-running. It gives no advice when every migration already exists, which is
  an existing install that `public` already describes correctly.
- `guides/configuration-and-commands.md` stated the `storage_schema` default as
  `"threadline"`; it has been `"public"` since 0.10.0. A test now ties the
  documented default to the resolved one.

## [0.10.0] - 2026-09-22

The public-surface and release-truth release: a documented surface an evaluator
can read end to end, a storage-schema default that matches what existing
installs already have, and an operator surface with a theme lane and row-level
deep links.

### Breaking changes

**None.** No commit in this release carries a breaking-change footer or a
breaking-change subject marker, and the one default that did change — the
storage schema — was changed *toward* what every existing install already runs,
which is what makes this release non-breaking rather than merely declared so.
See "Storage schema default" below.

### Required action

Four adopter actions remain. None of them break an install that does nothing,
but each one leaves something unchanged that you probably wanted changed.

- **S3 export adopters** — the export HTTP client moved from `:hackney` to
  `{:req, "~> 0.7"}`, and the `:ex_aws` floor rose from `~> 2.4` to `~> 2.7`.
  Swap the dependency and raise the floor in your host `mix.exs`; a raised floor
  is not additive.
- **Operator-surface mounters** — two new routes, `POST <path>/theme` and
  `<path>/rows/:table/:record_id`, must pass any method allowlist, proxy rule,
  or Content-Security-Policy in front of your `/audit` mount.
- **Custom `Threadline.Storage` adapters** — the `c:Threadline.Storage.put/2` callback narrowed to
  binary content. This is visible to Dialyzer with no runtime change; update
  your adapter's typespec.
- **Callers of implementation modules** — 25 implementation modules became
  `@moduledoc false`. They remain callable for Threadline's own composition, but
  they are no longer a supported surface.

### Storage schema default

Threadline-owned tables, functions, and triggers now default to the host's
`public` schema. A dedicated schema became an explicit opt-in:
`config :threadline, storage_schema: "threadline"`, set before
`mix threadline.install`.

- **Existing installs need no action.** The default now matches the schema your
  install already generated into, so the read paths and your already-deployed
  triggers keep agreeing about where Threadline-owned objects live. This is
  settled by the change in this release, not by an earlier one.
- **New installs should opt in.** The default no longer provides schema
  isolation. Choose `storage_schema` before you run the installer — the choice
  is frozen at generation time, and changing it later is deliberate migration
  work rather than a runtime config edit.

### Added

- **Architecture documentation** — rewrote How Threadline Works as an end-to-end
  visual architecture guide and added a source-driven Code Walkthrough, with
  dark/light Mermaid rendering and the Threadline mark as the HexDocs favicon.
- **Operator-surface theme lane** — `threadline_operator_surface/2` accepts
  `:theme` (`:dark | :light | :system`, default `:dark`), backed by a
  session-persisted picker served from the new `POST <path>/theme` route.
- **Row-level history deep links** — `<path>/rows/:table/:record_id` addresses a
  single audited row's history directly, rather than only through a transaction.

### Changed

- **Documented surface** — generated module documentation now focuses on
  supported façades, returned data, extension points, integrations, the operator
  `Threadline.OperatorSurface.Router` and `Threadline.OperatorSurface.Auth`
  boundary, and adopter Mix tasks. The following implementation modules that had
  pages in the 0.9 documentation are no longer listed:
  - Capture and lifecycle implementation: Threadline.Capture.Migration,
    Threadline.Capture.RedactionPolicy,
    Threadline.Capture.TriggerCaptureConfig, Threadline.Capture.TriggerSQL,
    Threadline.Export.CleanupTask, Threadline.Governance.ExportJob,
    Threadline.Governance.Migration, Threadline.Governance.RetentionRun,
    Threadline.Governance.SavedView, Threadline.Policy.RedactionPresenter,
    Threadline.Retention.Pruner, and Threadline.Semantics.Migration.
  - Operator implementation: Threadline.OperatorSurface.Style,
    Threadline.OperatorSurface.Script, Threadline.OperatorSurface.Scope,
    Threadline.OperatorSurface.SessionPlug,
    Threadline.OperatorSurface.ExportAuthPlug,
    Threadline.OperatorSurface.Components.SurfaceHeader,
    Threadline.OperatorSurface.Controllers.ExportController,
    Threadline.OperatorSurface.Coverage.OnMount,
    Threadline.OperatorSurface.Coverage.Snapshot,
    Threadline.OperatorSurface.Exports.Filename,
    Threadline.OperatorSurface.Exports.FilterParams,
    Threadline.OperatorSurface.Live.ActorLive, and
    Threadline.OperatorSurface.Live.TransactionLive.

  These modules remain callable for Threadline's own composition; this is a
  documentation-surface clarification, not runtime privacy or a change to
  supported façade behavior.
- **S3 export HTTP client** — `:hackney` gave way to `{:req, "~> 0.7"}` and the
  `:ex_aws` floor rose to `~> 2.7`. Both remain optional dependencies; only
  hosts that export to S3 are affected.
- **`c:Threadline.Storage.put/2`** — the first argument narrowed from a path
  or content union to binary content.

## [0.9.0](https://github.com/szTheory/threadline/compare/v0.8.0...v0.9.0) (2026-06-03)


### Features

* **operator-surface:** first-class positioning + accessibility pass ([#16](https://github.com/szTheory/threadline/issues/16)) ([4bf1a07](https://github.com/szTheory/threadline/commit/4bf1a071cc26a81efd08b01cd19c8f91a16f6cc0))

## [0.8.0] - 2026-06-03

Operator-surface release: the `/audit` admin UI matured into a coherent, branded operator console, backed by a fully automated (zero-human-verification) test gate.

### Added

- **Operator surface overhaul** — dark "night infrastructure" theme; a Home task-launcher (Find / Verify / Prove) as the default `/audit` page; copy-to-clipboard affordances for correlation and transaction ids; evidence verdicts (Proven / Inferred / Unsupported) with drill-down history; forward "completion" links so every Verify/Prove screen reaches a done state; a scoped-view indicator and scope-aware empty states for support-read-only operators; explicit "all clear" success states; and restrained, brand-coherent motion.
- **Asset/CSP controls** — `config :threadline, operator_surface_embed_scripts: false` opts out of the embedded (zero-dependency) copy-to-clipboard helper; the new "Assets and Content-Security-Policy" section in `guides/operator-surface.md` documents the inline style/font/script embeds and CSP guidance.

### Changed

- **Design system** — consolidated onto tokenized status stripes and a letter-spacing scale, a canonical metric card (`tl-card--metric` + `[data-status]`) and metadata row (`tl-meta`), and ARIA-driven selected/active state.
- **CI / quality** — official GitHub Actions bumped to their Node 24 majors ahead of GitHub's forced migration; an opt-in/nightly flake-detection gate; and test-determinism hardening across the suite. The operator-surface behaviors are locked by deterministic LiveView + Playwright assertions that gate every PR.

## [0.7.0](https://github.com/szTheory/threadline/compare/v0.6.0...v0.7.0) (2026-05-30)


### Features

* **documentation:** add Configure Threadline subsection to getting-started ([7b929a1](https://github.com/szTheory/threadline/commit/7b929a17963b01b09cd1c51d0972f77cce73927a))
* **documentation:** add host-repository wiring prerequisite to the production checklist ([a07775d](https://github.com/szTheory/threadline/commit/a07775dd039aa3dedfa6b40eca21f3c6bf80bd5f))
* **operator surface:** wire the schemas mount and synchronize operator-surface examples ([17507ba](https://github.com/szTheory/threadline/commit/17507ba958215b86c761d1e4b613ab5193bdd502))
* **auth integration:** add the PhxGenAuthReference.Audit guide module ([2836be1](https://github.com/szTheory/threadline/commit/2836be141df0e5c2547a9fb91f9478cf35431213))


### Bug Fixes

* **ci:** format the phx-gen-auth integration contract for the ci.all gate ([e04f275](https://github.com/szTheory/threadline/commit/e04f275cd3bd123ae18f192da73f6da332aa1285))
* operator timeline crash on correlation_id filter (+ release-please changelog guard) ([43a6f23](https://github.com/szTheory/threadline/commit/43a6f2364feb3a285c15b13a68f35f905bc8a0d5))
* **operator-surface:** prevent timeline crash on correlation_id filter ([d62e509](https://github.com/szTheory/threadline/commit/d62e509e932b3b85b1749a13745b510ad78c0042))
* **release:** run publish chain when release-ref succeeds via dispatch ([19c7549](https://github.com/szTheory/threadline/commit/19c7549d64f67f34329566590ebf45eca96223a7))
* **release:** use hex.build preflight instead of verify.release in CI ([d4413ef](https://github.com/szTheory/threadline/commit/d4413efe783779554a8d9b39d395034d0dea405f))

## [0.6.0] - 2026-05-27

Threadline 0.6.0 is the adopter-ready release: it packages the in-repo stack since 0.5.0 — the Evidence plane (`Threadline.Evidence`, proof vocabulary, `/audit/evidence`), the blessed audited write path (`Threadline.Audit.transaction/3`), and operator/demo surfaces from the realistic walkthrough — so Hex evaluators and pilot hosts see the same truth the library already ships in-tree.

### Added

- **Evidence plane** — `Threadline.Evidence`, `Threadline.Evidence.Proof`, `Threadline.Evidence.Subject`, evidence persistence schema, and `mix threadline.evidence.show` for machine-readable proof export.
- **Audited write path** — `Threadline.Audit.transaction/3` as the blessed helper wrapping capture + semantics in one transaction.
- **Operator and evidence surfaces** — `/audit/evidence` LiveView, host-owned `evidence_authorize_fn` (not inherited from `/audit` auth), and viewer parity with coverage/policy Mix tasks.
- **Reference composition (sigra-reference)** — example app and maintainer walkthrough demonstrate end-to-end audited writes and evidence mounts; see `examples/threadline_phoenix/README.md` and walkthrough docs.

### Changed

- **Public documentation and evidence-plane contract** — Evidence-plane contract locks across public docs: canonical non-goals list, shared verdict vocabulary, and narrower `/audit/evidence` support language. Public guidance treats `/audit/evidence` as a separately authorized capability under the `phoenix-surface` lane instead of a blanket `/audit` inheritance claim.
- **Release metadata** — install snippets target `{:threadline, "~> 0.6"}`; Hex metadata and adoption-pilot distribution preflight align with `0.6.0`.

### Deprecated

- Manual `SET LOCAL` GUC recipes and hand-rolled `record_action/2`-only write paths remain supported as legacy escape hatches; new code should prefer `Threadline.Audit.transaction/3`.

### Breaking

- **None** for existing `capture-only` and `phoenix-surface` adopters who do not opt into Evidence or the audited write helper.

### Upgrade from 0.5.x

- Bump dependency to `{:threadline, "~> 0.6"}` in host `mix.exs`.
- Run `mix deps.get` and `mix deps.compile`.
- If using Evidence: apply evidence schema migrations from library docs / example migrations before calling `Threadline.Evidence` APIs.
- Wire `evidence_authorize_fn` on `threadline_operator_surface/2` when mounting `/audit/evidence` — it does **not** inherit timeline/export `authorize_fn`.
- Adopt `Threadline.Audit.transaction/3` for new write paths; keep legacy GUC/`record_action/2` only where migration cost is high.
- Use `mix threadline.evidence.show` (not the earlier `verify.evidence` alias) for CLI proof export.
- Re-run host verification: `mix threadline.verify_coverage`, `mix verify.doc_contract` (host), and operator-surface smoke tests if mounted.
- See `guides/upgrade-path.md` for lane matrix (`capture-only`, `phoenix-surface`, `phx-gen-auth-reference`, `sigra-reference`) and surface deprecation policy.
- ExDoc sidebar adds **Evidence** group and Core API entries for Audit, Query, Investigation, ChangeDiff.
- Maintainer pre-flight before tag: `mix verify.release` on a clean tree (see `CONTRIBUTING.md`).
- Apply evidence migrations before enabling `/audit/evidence` in production — schema must exist before first proof query.
- Deny `/audit/evidence` with the same host-owned auth UX as timeline/export; do not rely on blanket `/audit` session checks.
- Correlation filter semantics on timeline/export are unchanged from 0.5.x — no migration needed for existing query params.
- Re-run `mix threadline.gen.triggers` after evidence schema changes if audited tables gain new columns.
- Confirm `evidence_authorize_fn` returns explicit deny reasons for operator logs — inherited `/audit` auth is not sufficient.

## [0.5.0] - 2026-05-08

Threadline 0.5.0 is the integration-breadth release: the package now ships a narrower and more honest support matrix, a first-party Sigra/Phoenix reference path, canonical admin and support-read-only operator-surface mount recipes, an explicit `threadline_web` extraction-readiness scorecard with a documented stay-in-tree decision, and a repaired shared authorization/scope contract that keeps auth and scoping host-owned across timeline, actor, transaction, and export flows.

### Added

- **Upgrade-path guide** at `guides/upgrade-path.md` — canonical lifecycle policy for the optional Phoenix/LiveView/HTML/PubSub surface. It distinguishes `capture-only` from `surface-mounted`, documents the supported compatibility matrix from declared deps + current lock resolution + CI coverage, and locks the surface-only deprecation/removal overlap policy in one place.
- **Integration breadth guide** at `guides/integration-contracts.md` — canonical host-integration contract for actor extraction, additive audit context, optional dependency posture, operator-surface composition, and fallback CLI workflows.
- **Support-matrix closeout** — the project now names only the three proven lanes `capture-only`, `phoenix-surface`, and `sigra-reference`, and the compile-without-optional / example / doc-contract proof chain is locked to those claims.
- **Sigra/Phoenix reference refresh** — the first-party Sigra integration path and example app were refreshed to the current supported lines while keeping Sigra a soft dependency.
- **Canonical access-tier runbooks** — docs, example code, and tests now prove one shared host-owned `authorize_fn` contract, one host-owned `scope_query_fn` seam, and a real support-read-only `exports: false`/scoped-query story across the operator surface.
- **Packaging Boundary Scorecard** — `guides/upgrade-path.md` now records the explicit `threadline_web` extraction-readiness rubric and the current answer: stay in-tree for now.
- **Coverage dashboard** at `/audit/coverage` — polled three-bucket coverage view with a surface-header pill on every operator-surface LV. `?schema=NAME` URL param for multi-schema adopters; manual Refresh affordance with cancel-and-reschedule timer semantics; on-poll-error UX that keeps the last-good snapshot and ALWAYS reschedules.
- **`mix threadline.health.coverage`** parity Mix task with `--json` and `--schema=NAME` flags. Viewer-only — always exits 0; the CI gate remains `mix threadline.verify_coverage`.
- **Policy redaction drift viewer** at `/audit/policy/redaction` — read-only configured-vs-deployed redaction reconciliation with the three operator-safe states `Config matches deployed`, `Drift detected`, and `Could not introspect`. The surface never shows sample values; it exposes only column names and placeholder metadata, and drift/introspection failures instruct operators to rerun `mix threadline.gen.triggers` and apply the migration.
- **`mix threadline.policy.show`** parity Mix task with `--json`. Default output prints one summary line plus an aligned `TABLE / STATUS / CONFIG / DEPLOYED / HINT` table; `--json` emits the same stable state taxonomy as `config_matches_deployed`, `drift_detected`, and `could_not_introspect`. Viewer-only — drift does not exit non-zero by itself.
- **`Threadline.Health.trigger_coverage/1` `:schema` opt** (default `"public"`). Both inner SQL queries are now parameterized; the `pg_trigger`/`pg_class` query gains a `pg_namespace` join so cross-schema results no longer leak into the covered set. Programmatic callers are responsible for sanitizing `:schema`; surfaces that take untrusted input validate at the edge.
- **Three-bucket return shape on `Threadline.Health.trigger_coverage/1`** — `[{:covered | :uncovered | :expected_uncovered, name}]`. The third bucket is hardcoded to `["schema_migrations"]` plus `config :threadline, :health, expected_uncovered_tables: [...]`, with `:audit_anyway` removing entries. Existing pattern-match callsites (`Continuity.assert_capture_ready!/2`, `TimelineLive` datalist) remain unchanged — the third tuple variant is purely additive.
- **`Threadline.Health.Policy.validate!/1`** — pure-stdlib config validator mirroring capture-time redaction validation. Validate at boot to fail loud on bad config.
- **`[:threadline, :health, :checked]` event metadata** gains `expected_uncovered` measurement key (additive). Old subscribers reading only `covered`/`uncovered` keep working unchanged.
- **`[:threadline, :health, :checked, :error]` sibling event** for polled coverage check failures.
- **`mix threadline.verify_coverage --schema=NAME`** additive flag with the same edge validation contract as the new Mix task. Default behavior unchanged.

### Changed

- **Release metadata** — install snippets now target `{:threadline, "~> 0.5"}`, ExDoc names the operator surface `Optional In-Tree`, and the release/audit artifacts record the integration-breadth release boundary.
- **Operator-surface auth/scoping contract** — the example app no longer relies on a socket-only auth bypass, and timeline, actor, transaction, and export flows all consume the same host-owned scope seam.
- **`Threadline.Verify.CoveragePolicy.violations/2`** treats `{:expected_uncovered, _}` as covered-equivalent for tables not in the adopter's `:expected_tables`. Existing semantics preserved for tables IN `:expected_tables`.

## [0.4.0] - 2026-05-06

Threadline 0.4.0 is the operator-surface foundation release: an opt-in web UI ships behind optional Phoenix/LiveView/HTML/PubSub deps so capture-only adopters keep zero new transitive bloat, the timeline / export query and Mix-task surface gains a `:correlation_id` filter that walks `audit_actions.correlation_id` via the action linkage, and exports learn an opt-in action-metadata pair (JSON `action` object, CSV `include_action_metadata: true`) so incident-response tooling can correlate rows back to the action that produced them — all without changing the default column order or breaking pre-0.4 callers.

### Added

- **Operator Surface** — introduces an opt-in web UI via `Threadline.OperatorSurface.Router`. `phoenix`, `phoenix_live_view`, `phoenix_html`, and `phoenix_pubsub` are now declared as `optional: true` dependencies, meaning zero bloat for capture-only adopters. Hosts that want the UI must add these dependencies to their `mix.exs` and use the `threadline_operator_surface` mount macro in their router.
- **`examples/threadline_phoenix`** — **`audit_transaction_id`** on **`POST /api/posts`** and **`GET /api/audit_transactions/:id/changes`** returning ordered changes with **`change_diff`** maps per row (composition demo; add auth in production). **`guides/domain-reference.md`** documents the pattern under **COMP-EXAMPLE-INCIDENT-JSON**.
- **`:correlation_id` timeline / export filter** — optional keyword on `Threadline.Query.timeline/2`,
  `timeline_query/1`, `export_changes_query/1`, and export entrypoints. Values are trimmed; empty
  after trim, `nil`, non-binary, or longer than **256 UTF-8 bytes** raise `ArgumentError`. When set,
  only `audit_changes` whose transaction has a matching `audit_actions.correlation_id` (via
  `action_id`) are returned (inner join; omit the key for previous behavior). See `Threadline.Query`
  moduledoc for full rules.
- **Export JSON `action` object** — each change may include `"action": {"id", "correlation_id"}`
  when the transaction is linked to an `audit_actions` row.
- **Export CSV `include_action_metadata: true`** — opt-in trailing columns `correlation_id` and
  `action_id`; default CSV column order is unchanged.
- **`guides/adoption-pilot-backlog.md`** — matrix aligned to the production checklist for host pilots, plus distribution preflight and prioritized issue rows.
- **Telemetry (operator reference)** — `[:threadline, …]` event table in **`guides/domain-reference.md`**, linked from **`guides/production-checklist.md`** observability section.

### Changed

- **README** — Documentation list includes the adoption pilot backlog; **ExDoc** extras include the new guide.

## [0.3.0] - 2026-05-05

Threadline 0.3.0 is the drop-in production adoption release for Phoenix SaaS teams: the release packages the first-hour SaaS onboarding path, Sigra-ready actor capture, operator incident guidance, and published capture baselines into one taggable Hex surface.

### Added

- **SaaS onboarding route** — [`guides/getting-started-saas.md`](guides/getting-started-saas.md) ships as the first-hour Phoenix SaaS path and is now promoted from the package front door.
- **Sigra integration route** — [`guides/integrations/sigra.md`](guides/integrations/sigra.md) ships as the best-supported auth bridge for Sigra-backed Phoenix hosts and is surfaced separately in ExDoc navigation.
- **Published capture baselines** — the cold-single-table benchmark now anchors the release story with `insert` at `4.87 K` IPS / `205.13 µs`, `update` at `4.30 K` IPS / `232.49 µs`, and `delete` at `7.61 K` IPS / `131.39 µs`.
- **Release-surface contract** — `test/threadline/release_artifact_contract_test.exs` locks package files, ExDoc extras/module grouping, guide presence on disk, and release-only README / maintainer literals.

### Changed

- **README install and routing** — the install snippet now targets `{:threadline, "~> 0.3"}` and sends new adopters first to the SaaS quickstart and Sigra guide, with performance and incident docs one step deeper.
- **ExDoc information architecture** — `guides/integrations/sigra.md` now matches an `Integrations` extras group before the broader reference bucket, and `Threadline.Integrations.Sigra` now appears under a new plural `Integrations` module group while Plug / Job / Health / Continuity / Telemetry remain under the singular `Integration` group.
- **Release pre-flight** — `mix verify.release` now validates the exact taggable tree through release metadata checks, pure file-read release contracts, `MIX_ENV=dev mix docs`, and `mix hex.build`.
- **Maintainer publish runbook** — `CONTRIBUTING.md` now documents the `mix verify.release` pre-flight and the `main` CI wait before tagging `v0.3.0`.

### Deprecated

- No runtime API is deprecated in 0.3.0. Older install snippets using `{:threadline, "~> 0.2"}` should be treated as stale documentation, not a supported release target.

### Breaking

- No breaking runtime, dependency, config, or schema changes are introduced in 0.3.0.

### Upgrade from 0.2.x

- **Dependencies:** no runtime dependency changes are required to adopt 0.3.0.
- **Config changes:** none.
- **Migration steps:** none beyond bumping the dependency and re-running your normal dependency fetch/docs sync flow.
- **Sigra adapter:** use `Threadline.Integrations.Sigra.actor_ref_from_conn/1` as the `Threadline.Plug` `actor_fn` when your host already authenticates requests with Sigra.

## [0.2.0] - 2026-04-23

### Added

- **Production checklist** — [`guides/production-checklist.md`](guides/production-checklist.md) for first-week production review (capture, redaction, retention, export, observability, brownfield).
- **`Threadline.Query.timeline_repo!/2`** — resolves `:repo` from filters or opts with clear `ArgumentError` messages for timeline and export callers.
- **ExDoc** — `guides/production-checklist.md` in extras; **`Threadline.Retention`** and **`Threadline.Retention.Policy`** listed under Core API module groups.

### Changed

- **Timeline filter errors** — `validate_timeline_filters!/1` messages now point at allowed keys and `Threadline.Export`.
- **Validation order** — `timeline/2` and export entrypoints validate filter keys before resolving `:repo`, so unknown keys surface before a missing-repo error.

### Release notes (capabilities since 0.1.0)

This minor release documents and packages capabilities shipped after **0.1.0** that were not fully reflected in that changelog entry:

- **Before-values** — optional `changed_from` on UPDATE when triggers are generated with `--store-changed-from`; `Threadline.history/3` loads the column when present.
- **Verify coverage & doc contracts** — `mix threadline.verify_coverage`, CI `verify.threadline` / `verify.doc_contract`, README fixture contracts.
- **Brownfield continuity** — `Threadline.Continuity`, `mix threadline.continuity`, [`guides/brownfield-continuity.md`](guides/brownfield-continuity.md).
- **Redaction at capture** — `config :threadline, :trigger_capture`, per-table `exclude` / `mask`, codegen validation.
- **Retention** — `Threadline.Retention.Policy`, `Threadline.Retention.purge/1`, `mix threadline.retention.purge`.
- **Export** — `Threadline.Export`, `Threadline.export_csv/2`, `Threadline.export_json/2`, `mix threadline.export`, shared timeline filter validation.

## [0.1.0] - 2026-04-23

### Added

- `Threadline` core API plus `Threadline.Semantics.ActorRef` and `Threadline.Semantics.AuditContext` for attributing writes to actors in audit context.
- `Threadline.Plug` for resolving `ActorRef` from `Plug.Conn`, plus integration modules `Threadline.Job`, `Threadline.Health`, and `Threadline.Telemetry`.
- `Threadline.Semantics.AuditAction` and `Threadline.Capture` schemas (`AuditTransaction`, `AuditChange`) for PostgreSQL trigger-backed row-change capture.
- Mix tasks `Mix.Tasks.Threadline.Install` and `Mix.Tasks.Threadline.Gen.Triggers` to generate migrations and table-specific audit triggers.
