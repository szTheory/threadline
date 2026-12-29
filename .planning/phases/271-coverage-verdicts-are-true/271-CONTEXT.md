# Phase 271: Coverage Verdicts Are True - Context

**Gathered:** 2026-12-29
**Status:** Ready for planning
**Mode:** Autonomous smart discuss. Recommendations were auto-followed; no question was put to the maintainer. D-07, D-12 and D-18 are judgement calls the maintainer may want to override.

<domain>
## Phase Boundary

Coverage verdicts are true and permission-gated on the Coverage page, the header indicator, the Timeline table filter and `mix threadline.verify_coverage`.

Requirements: COV-01, COV-02, COV-03, COV-04, COV-07, COV-08.

Not in this phase: per-table cause and copyable fix, visible warnings, recheck flow, Coverage walkthrough (COV-05 and COV-06, Phase 272); catalog-wide vocabulary sweep (Phase 273). No UI runs a migration or fix. No new public API, route, config key or dependency.
</domain>

<decisions>
## Implementation Decisions

### One shared verdict (COV-02, COV-03)

- **D-01: One hidden module owns the verdict.** Add `Threadline.Health.Verdict` (`@moduledoc false`, under `lib/threadline/health/`, no LiveView dependency). It combines `Health.trigger_coverage/1` with the trigger findings and returns, for one schema, each table's state, its findings, and the schema status. The Coverage page, header, Timeline and `verify_coverage` all read it; none of them derives a state from coverage tuples again.
  - Table state, first match wins: any `:error` finding -> `:needs_fix`; else `:covered`; else `:expected_gap` (from `:expected_uncovered`); else `:not_covered`.
  - Schema status: `:ready` when no table is `:needs_fix` or `:not_covered`; `:not_ready` otherwise; `:empty` when there are no tables to check (shown as "No tables found", never Ready). A failed inspection is an error result, never a status.
  - Warnings never change a state or the status. Keep them on the table entry for Phase 272.
  - **Reversibility:** easy (hidden module).
  - **Rationale:** agreement by construction. It cannot live under `OperatorSurface`: the Mix task needs it and `layer_boundary_contract_test.exs` forbids that reference.

- **D-02: An error finding beats every bucket, including Expected gap.** A table listed as expected-uncovered that has a drifted, duplicate, shared or disabled trigger reads "Needs a fix" and blocks Ready.
  - **Reversibility:** easy.
  - **Rationale:** COV-02 is unconditional. A shared function can apply another table's redaction rules, so fail closed.

- **D-03: Partitions inherit their ancestors' error findings.** Resolve ancestors with `pg_partition_ancestors` (PostgreSQL 12+, floor is 15). Keep the parent's finding on the entry and record which ancestor it came from.
  - **Reversibility:** easy.
  - **Rationale:** verified on PostgreSQL 16: the parent's trigger is cloned onto each partition, disabling the parent disables the clones, but findings exclude clones (`tgparentid = 0`). Without inheritance a partition of a drifted parent reads Covered.

- **D-04: Fix the two finding defects that would break the verdict.**
  - `shared_functions/1` joins `schema.table` into one string and splits at the first dot (`trigger_catalog.ex:166,190-193`). For schema `a.b` the finding is attributed to schema `a`, so the real table reads Covered. Return schema and table as separate values.
  - `reject_storage_own_tables` and the shared-function filter call `StorageSchema.threadline_table?/1`, which raises on names such as `odd-name` (`trigger_findings.ex:80,419`; `legacy_key_findings.ex:89`). Under default storage one such triggered table raises `ArgumentError` from the whole findings run. Use a non-raising membership check; leave the public function's behavior alone.
  - **Reversibility:** easy.
  - **Rationale:** both reproduced. The page starts calling findings in this phase, so the second would turn into a permanent "Couldn't check".

### `trigger_coverage/1` and semver (COV-01)

- **D-05: No new tuple status; `trigger_coverage/1` keeps meaning "has an enabled Threadline trigger".** It does not consult findings. Say so in its `@doc` and in `guides/domain-reference.md`: "covered" there is not proof of correct recording; check `trigger_findings/1`.
  - **Reversibility:** costly to undo if changed (public contract), so do not change it.
  - **Rationale:** a new status breaks exhaustive matches. Downgrading drifted tables to `:uncovered` would offer the wrong fix and change `Continuity.assert_capture_ready!/2`.

- **D-06: Exclude all seven Threadline tables, only in the configured storage schema.** Today only three `audit_*` names are excluded, by bare name, in every schema (`health.ex:57,199`). Use `StorageSchema`'s table list, scoped to `StorageSchema.get()`. Apply the same rule in `coverage_by_schema/1` (`classify` needs the schema).
  - **Reversibility:** costly (observable public output).
  - **Rationale:** reproduced: a dedicated storage schema lists `threadline_saved_views`, `threadline_export_jobs`, `threadline_retention_runs` and `threadline_evidence_records` as uncovered. Scoping also stops hiding a host's own `audit_actions` in another schema, which would be a false Ready.

### `mix threadline.verify_coverage` (COV-03)

- **D-07: Same states and schema status as the page; exit status stays the positive-list gate.**
  - TABLE/STATUS uses `covered`, `needs_fix`, `uncovered`, `expected`, `missing`.
  - "N/M expected tables covered" counts only `covered`. A `needs_fix` table is a violation (today a drifted table prints `covered` and counts as covered even while the task exits 1).
  - Add one line with the schema result (`Ready`, `Not ready`, `No tables found`) and its counts. When the result is Not ready but the exit is 0, name the tables not listed in `:expected_tables` and say they are not gated.
  - Exit 1 on: an expected table that is `missing`, `uncovered` or `needs_fix`, or an inspection that fails ("couldn't check"). Unlisted tables never fail it (the `NOT GATED` contract stays).
  - **Reversibility:** making exit status follow the schema result later is a breaking change (major); adding an opt-in flag is a minor.
  - **Rationale:** "agree on the same verdict" is met by printing the identical result. Failing CI on unlisted tables would turn currently green builds red, including this repo's `verify.threadline` against its test database.

- **D-08: Fix the expected-gap crash.** `print_report` has no `{:ok, :expected_uncovered}` clause (`threadline.verify_coverage.ex:190-195`), so an expected table that is also expected-uncovered raises `CaseClauseError` (reproduced). Print `expected`, add a line saying the two config keys contradict, and do not count it as a violation (keeps `CoveragePolicy.violations/2`, D-32f).
  - **Reversibility:** easy.
  - **Rationale:** matches the documented public policy module, which stays unchanged: compute `needs_fix` gating in the task, not by widening `CoveragePolicy.violation()`.

- **D-09: `mix threadline.health.coverage` stays a raw viewer.** It gets D-06, D-04 and D-13, and one moduledoc sentence saying `covered` means an enabled trigger and the FINDINGS section says whether it records correctly. Its buckets and JSON keys do not change. Update the sentence that says the storage schema "stays included" in `--all-schemas` (it now has no reportable tables when dedicated).
  - **Reversibility:** easy.
  - **Rationale:** no requirement names it; `--strict` already fails on error findings.

### Header cost (COV-03)

- **D-10: Run the full verdict on the header poll. No cheap path, no cache.**
  - **Reversibility:** easy.
  - **Rationale:** a cheaper header query is how the header and page disagree. Measured medians on a local PostgreSQL 16: 100 triggered tables, coverage 1.4 ms and findings 6.4 ms; 1,000 tables, 2.7 ms and 14.7 ms. Per permitted open tab, every 30 s (floor 5 s).
  - Keep it synchronous. Update the "two `pg_*` queries" wording in `on_mount.ex:73` and `guides/operator-surface.md`. `[:threadline, :health, :findings_checked]` now fires on each poll with the selected schema's counts.

### "Couldn't check" and stale results (COV-04)

- **D-11: A failed inspection shows "Couldn't check" everywhere.** The snapshot carries its own schema, checked time and error; status is "Couldn't check" whenever an error is set, whatever older data it holds.
  - First failure: page says it couldn't check the named schema, shows no counts or rows; header reads `{schema}: Couldn't check`.
  - Failed refresh after a success: badge and header read "Couldn't check". The last successful rows and counts may stay, captioned with their schema and checked time. Today the card still says "Ready" (`coverage_live/components.ex:72-79` ignores `error`).
  - Never reuse another schema's result (`on_mount.ex:156-161` falls back without comparing schemas; make the comparison explicit).
  - The header chip names the schema; its `title` adds the checked time. Exception text is never rendered.
  - **Reversibility:** easy.
  - **Rationale:** COV-04 verbatim. Keeping dated old rows preserves what the operator already knew without claiming it is current.

- **D-12: Header text states the result, not a count of audited tables.** `{schema}: Ready`, `{schema}: Not ready (N tables)` where N is needs-a-fix plus not-covered, `{schema}: Couldn't check`, `{schema}: No tables found`, or the existing "Coverage not inspected". The page badge uses `Ready` / `Not ready`; drop "Ready for tracked tables" (the expected-gap count is already on the card).
  - **Reversibility:** easy (copy), but tests and e2e specs assert these strings.
  - **Rationale:** one word per state across page, header and CLI, matching `GLOSSARY.md`.

### Schema selection (COV-07)

- **D-13: Coverage accepts any existing non-system schema, checked by exact bind-parameter lookup.** Today the validator allows lowercase only (`coverage_schemas.ex:6`) while the selector offers everything (`:40-49`), so mixed-case names are offered and then "not found" (reproduced).
  - Before querying, reject values that are not valid UTF-8, contain NUL, or exceed 63 bytes (PostgreSQL would truncate a longer value to `name` and could match another schema). Then `SELECT 1 FROM pg_namespace WHERE nspname = $1`, with the same system-schema exclusion as `available/1`.
  - No case folding, no interpolation. `StorageSchema.validate_identifier!/1` is unchanged: every path that puts a name into SQL or DDL keeps it. The redaction screen and `policy.show` keep requiring that identifier rule (mixed case passes it).
  - **Reversibility:** costly once adopters script `--schema` with such names.
  - **Rationale:** coverage only reads, and the name reaches SQL only as `$1`. Filtering the selector to identifier-safe names would silently hide an unrecorded schema.

- **D-14: Unsafe names are never interpolated into a copyable command.** `verifier_command/1` (`components.ex:96-97`) interpolates the schema unquoted. Emit `--schema=NAME` only when the name passes the existing copy-safety check (`presentation.ex:524`); otherwise name the schema in prose.
  - **Reversibility:** easy.
  - **Rationale:** D-13 makes names with shell metacharacters reachable.

- **D-15: The selector offers only what opens.** Stop adding the requested (invalid) value and an unconditional `"public"` to the options (`coverage_live.ex:453-460`); include `public` when it exists. Omit a schema whose only tables are Threadline's own. A direct URL to it still opens with the empty state. Do not trim selected values beyond mapping an empty value to `public`.
  - **Reversibility:** easy.

### Authorization (COV-08)

- **D-16: `Coverage.OnMount` is the only source of coverage data outside the Coverage page, and it is already gated** (`on_mount.ex:23`; `coverage_live.ex:48,78`). Every other consumer reads its snapshot.
  - **Reversibility:** easy.

- **D-17: Timeline stops querying.** `timeline_live.ex:40-46` calls `trigger_coverage/1` for every user, with no rescue. Build `audited_tables` from the on_mount snapshot (tables that have capture: covered and needs-fix). With no snapshot (denied) or a failed one: empty datalist and `unknown_table_attempted` false, so no "is not audited / Audited tables: ..." message. Also make no such claim when the filter's `table_schema` is not `public`: the list only covers `public`, so today a covered table in another schema can be called "not audited".
  - `timeline_live.ex` is 786 lines against an 800-line limit; the change must not grow it past that.
  - **Reversibility:** easy.
  - **Rationale:** closes the leak, removes a duplicate query and a mount crash.
  - **Adopter impact:** hosts without `:coverage_authorize_fn` (default deny) lose Table filter suggestions and the unknown-table hint. Free-text filtering still works.

- **D-18: Results and Redaction keep their own permissions.** Saved "Audit coverage" results are records the host wrote, read under `:evidence_authorize_fn`; they render no table names unless the host put them in the reference. Redaction introspection stays under `:policy_authorize_fn`. Only change: hide the Results "Check coverage" link when coverage is denied (`evidence_live.ex:594-595`).
  - **Reversibility:** easy to tighten later.
  - **Rationale:** both match the documented mount options. COV-08 is applied to coverage inspection data.
  - Permission is evaluated at mount, not on each poll (same as every mounted permission). Accepted.

### Release

- **D-19: Ship as fixes, not a major.** No public signature or tuple shape changes. Add a `CHANGELOG.md` Unreleased entry, action-first, listing: Timeline suggestions need coverage permission; Threadline tables leave coverage output and telemetry counts; host `audit_*` tables outside storage now appear; previously "Ready" or green databases with latent problems can now read "Not ready" (and listed partitions of a broken parent now fail `verify_coverage`); new `verify_coverage` statuses and result line; `findings_checked` fires on each poll; operator wording changes.
  - **Reversibility:** n/a. Publishing to Hex is the maintainer's action.

### Claude's Discretion

- Struct and field names, function split between `Verdict` and `Snapshot`, and how `TriggerFindings` exposes unfiltered findings for D-03 without double telemetry.
- Exact sentences for the "Couldn't check" and stale captions, within D-11 and the UI review checklist.
- Row layout for "Needs a fix" in this phase. It must not offer "Add capture"; a short pointer to `mix threadline.health.coverage` is enough until Phase 272. Sort needs-fix first.
</decisions>

<code_context>
## Existing Code Insights

### Verified defects

| # | Defect | Where | How verified |
|---|--------|-------|--------------|
| 1 | Four `threadline_*` tables listed as gaps | `health.ex:57,199` | reproduced |
| 2 | Drifted key reads `covered`; page, header and `trigger_coverage` never look at findings | `health.ex:270-283`; `on_mount.ex:84,112` | reproduced |
| 3 | Mixed-case schema offered, then "not found" | `coverage_schemas.ex:6,23-33,40-49` | reproduced |
| 4 | Dotted schema misattributes shared-function findings | `trigger_catalog.ex:166,190-193` | reproduced |
| 5 | Findings raise on a non-identifier table name under default storage | `trigger_findings.ex:76-82,412-420`; `storage_schema.ex:237` | reproduced |
| 6 | `verify_coverage` crashes on an expected table that is expected-uncovered | `threadline.verify_coverage.ex:190-195` | reproduced |
| 7 | `verify_coverage` exits 1 on expected-table errors, but still prints `covered` for a drifted one; unlisted errors are `NOT GATED` | `threadline.verify_coverage.ex:73-85,182-216`; `coverage_policy.ex:97-105` | source |
| 8 | Failed refresh still shows "Ready" | `coverage_live/components.ex:55-79` | source |
| 9 | Timeline queries the catalog and lists table names without permission | `timeline_live.ex:40-46` | source; `timeline_live_test.exs:1573-1605` asserts it on a mount with no `coverage_authorize_fn` |
| 10 | Selector offers the invalid value it just rejected | `coverage_live.ex:453-460` | source |

### Reusable assets
- `TriggerFindings`, `TriggerCatalog`: all error codes already exist. `severity` separates errors from warnings.
- `Coverage.Snapshot` plus `Coverage.OnMount`: one assign already feeds header and page.
- `CoveragePolicy.partition_findings/2`: keeps gated / not-gated / warnings split.
- `StorageSchemaCase`, `OperatorSurfaceCase`, `force_coverage_read_failure!/0` in `coverage_live_test.exs`.

### Integration points
- Header: `components/surface_header.ex:47,196-216`. Page: `live/coverage_live.ex`, `coverage_live/components.ex`.
- `public_surface_contract_test.exs` lists hidden modules; add the new one if required.
- Limits: 800 lines per file, 120 per function (`source_size_contract_test.exs`).

### Contracts that assert today's behavior (expect to update)
- `test/threadline/health_test.exs` (`classify/3`), `operator_surface/coverage_doc_contract_test.exs` (source literals), `operator_surface/live/coverage_live_test.exs`, `live/timeline_live_test.exs`, `operator_surface/coverage_mix_test.exs`.
- Example app: `e2e/tests/operator-coverage-readiness.spec.ts`, `operator-features.spec.ts`, `operator-storybook.spec.ts`; `test/.../storybook_stories_test.exs`, `walkthrough_evidence_test.exs`; Coverage Storybook fixtures.
- Guides: `operator-surface.md` (Coverage section), `production-checklist.md`, `domain-reference.md`; `verify_coverage` and `health.coverage` moduledocs.
</code_context>

<specifics>
## Specific Ideas

### Wording
Operator terms from `GLOSSARY.md` on the surfaces this phase rewrites: Covered, Needs a fix, Not covered, Expected gap, Ready, Couldn't check. This replaces "Not audited" and "Needs capture" there. Never "verdict" in operator copy. CLI keeps internal status names. Run `.planning/conventions/operator-ui-review-checklist.md` before changing the screen; check both themes and 390 px.

### Test approach (real PostgreSQL, port 5433 only)
- Start with `docker compose up -d --wait postgres` (compose maps `127.0.0.1:5433`). Prefix every Mix command with `DB_PORT=5433`, because `config/test.exs` defaults to 5432. Never touch 5432. Do not call `pg_isready`. Do not run `verify.test_partitioned` locally. Subprocess task tests inherit the variable.
- Red first: each defect in the table gets a test that fails before its fix.
- **One agreement matrix:** one scratch schema holding covered, disabled, replica-only, drifted, duplicate, a shared-function pair, not covered, expected gap, a listed expected gap with an error, a legacy warning only, and a partitioned parent with a fault. Assert the same per-table state and schema result from `Verdict`, the mounted page, the header chip and `verify_coverage` output and exit status.
- Storage cases: dedicated (test default) and `public` via `Application.put_env`. Create only `threadline_*` stand-ins in `public`; `test_helper.exs` rejects leftover `public.audit_*`.
- Schema names: `Mixed`, `a.b`, `my-schema`, one with a quote and `;`, a 64-byte value, a NUL byte. Assert open or "not found", and no copyable command for unsafe names.
- Failure cases: first failure, same-schema refresh failure, changed-schema failure, malformed `:trigger_capture`; assert no "Ready" anywhere.
- **Denied user:** across Timeline, Coverage (including `?schema=` and forced `refresh` / `select-schema` events), Results and the other mounted routes, attach to the test repo's query telemetry and `[:threadline, :health, :*]`; assert no coverage catalog query and no table names. Redaction is excluded from the query assertion (its own permission).
- Finish with `DB_PORT=5433 mix ci.all`, and `DB_PORT=5433 mix verify.example_browser` for the changed strings. Never run Playwright directly.
</specifics>

<deferred>
## Deferred Ideas

**For Phase 272 (COV-05, COV-06):**
- Cause and matching fix per table; warnings on the page.
- A not-covered partition currently gets "Add capture" for the partition rather than its parent.
- Mixed-case names get no generator command because the copy-safety rule is lowercase-only.
- Finding messages embed unquoted `schema.table` in `mix` commands; quote or suppress before the UI copies them.

**Later, not scheduled:**
- Opt-in `verify_coverage` flag that fails when the schema is not Ready.
- Public multi-schema or verdict API.
- Redaction screen lists non-identifier schema names it cannot open.
- `mix threadline.health.coverage` showing `needs_fix` in its table.
- Detecting a Threadline trigger hand-edited to fire on only some operations (not a current finding code).
</deferred>
