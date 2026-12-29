---
phase: 271-coverage-verdicts-are-true
reviewed: 2026-12-29T15:55:00Z
depth: standard
files_reviewed: 47
files_reviewed_list:
  - lib/mix/tasks/threadline.health.coverage.ex
  - lib/mix/tasks/threadline.policy.show.ex
  - lib/mix/tasks/threadline.verify_coverage.ex
  - lib/threadline/health.ex
  - lib/threadline/health/coverage_schemas.ex
  - lib/threadline/health/legacy_key_findings.ex
  - lib/threadline/health/trigger_catalog.ex
  - lib/threadline/health/trigger_findings.ex
  - lib/threadline/health/verdict.ex
  - lib/threadline/operator_surface/components/surface_header.ex
  - lib/threadline/operator_surface/coverage/on_mount.ex
  - lib/threadline/operator_surface/coverage/snapshot.ex
  - lib/threadline/operator_surface/live/coverage_live.ex
  - lib/threadline/operator_surface/live/coverage_live/components.ex
  - lib/threadline/operator_surface/live/evidence_live.ex
  - lib/threadline/operator_surface/live/policy_redaction_live.ex
  - lib/threadline/operator_surface/live/timeline_live.ex
  - lib/threadline/operator_surface/live/timeline_live/helpers.ex
  - lib/threadline/operator_surface/live/transaction_live.ex
  - lib/threadline/operator_surface/presentation.ex
  - lib/threadline/operator_surface/stress_fixtures.ex
  - lib/threadline/operator_surface/style/02_base_shell.css
  - lib/threadline/operator_surface/style/03_page_home.css
  - lib/threadline/operator_surface/style/06b_layout_tables.css
  - lib/threadline/operator_surface/style/09_responsive.css
  - lib/threadline/storage_schema.ex
  - mix.exs
  - CHANGELOG.md
  - guides/domain-reference.md
  - guides/operator-surface.md
  - guides/production-checklist.md
  - examples/threadline_phoenix/mix.exs
  - examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/fixtures.ex
  - examples/threadline_phoenix/storybook/components/display/badge.story.exs
  - examples/threadline_phoenix/storybook/groups/app_shell.story.exs
  - examples/threadline_phoenix/storybook/sections/coverage_table.story.exs
  - examples/threadline_phoenix/storybook/sections/coverage_verdict.story.exs
  - examples/threadline_phoenix/e2e/tests/operator-accessibility.spec.ts
  - examples/threadline_phoenix/e2e/tests/operator-coverage-readiness.spec.ts
  - examples/threadline_phoenix/e2e/tests/operator-features.spec.ts
  - examples/threadline_phoenix/e2e/tests/operator-motion.spec.ts
  - examples/threadline_phoenix/e2e/tests/operator-responsive-mobile-first.spec.ts
  - examples/threadline_phoenix/e2e/tests/operator-screenshot-regression.spec.ts
  - examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts
  - examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs
  - examples/threadline_phoenix/test/threadline_phoenix_web/walkthrough_evidence_test.exs
  - test/threadline/operator_surface/coverage/denied_access_test.exs
findings:
  critical: 1
  warning: 4
  info: 6
  total: 11
  necessity: 0
status: issues_found
---

# Phase 271: Code Review Report

**Reviewed:** 2026-12-29
**Depth:** standard, with cross-file tracing
**Files Reviewed:** 47
**Status:** issues_found

## Summary

Scope was `git diff 48af0b2a5..HEAD` over `lib`, `test`, `examples`, `guides`,
`mix.exs` and `CHANGELOG.md`, without the merged dependency lockfiles. Other
files under `test/` were only spot-checked. The test suite was not run.

CR-01 and WR-01 to WR-04 were reproduced against a throwaway PostgreSQL 16
container (the database behaviour, and the real `Verdict`, `Snapshot` and
Timeline helper functions).

Checked with no finding:

- **Authorization.** The only coverage reads outside the Coverage page come from
  `Coverage.OnMount`, which is gated. Coverage events and `handle_params` check
  the permission before any query. Links to Coverage are gated. Redaction keeps
  its own permission, as D-18 says.
- **SQL safety.** Schema names reach SQL only as bind parameters on the changed
  paths, including the redaction report. Copyable commands on the changed
  screens use the copy-safety check.
- **Semver.** No public signature or tuple shape changed. `classify` is hidden.
- **Failed checks.** A failed inspection never reads Ready on the page or
  header, and another schema's result is not reused.

## Critical Issues

### CR-01: A schema reads Ready while a partition's capture trigger is disabled

**File:** `lib/threadline/health/verdict.ex:36-44, 99-111`;
`lib/threadline/health/trigger_catalog.ex:43-56`
**Issue:** `identification_predicate/0` keeps only `tgparentid = 0`, so a
finding never sees a partition's cloned trigger. `Verdict` then carries errors
only downward, from ancestor to partition. PostgreSQL allows disabling the
clone on one partition (`ALTER TABLE <partition> DISABLE TRIGGER ...`, also via
`DISABLE TRIGGER USER`, a common backfill step).

Reproduced with a parent in `r_a` and its partition in `r_b`:

- `Verdict.fetch(repo, "r_a")` returns `:ready`, with `events` `:covered` and no
  findings.
- An insert through the parent records 0 rows.
- `r_b` shows the partition as `:not_covered`, so the page offers **Add
  capture** on the partition instead of saying it needs a fix. With both in one
  schema, the parent still reads Covered.

This is the outcome COV-02 rules out. It is a blind spot that predates the
phase, not a regression, but the phase now states Ready with authority.
`mix threadline.verify_coverage` passes for the parent too.
**Fix:** Report disabled or replica-only clones and carry the fault to every
ancestor as well as onto the partition.

```sql
SELECT n.nspname, c.relname, t.tgname, t.tgenabled::text, an.nspname, a.relname
FROM pg_trigger t
JOIN pg_class c ON c.oid = t.tgrelid
JOIN pg_namespace n ON n.oid = c.relnamespace
CROSS JOIN LATERAL pg_partition_ancestors(c.oid::regclass) AS p(relid)
JOIN pg_class a ON a.oid = p.relid
JOIN pg_namespace an ON an.oid = a.relnamespace
WHERE t.tgparentid <> 0 AND a.oid <> c.oid
  AND t.tgenabled IN ('D', 'R')
  AND t.tgname LIKE 'threadline\_audit\_%' ESCAPE '\'
```

Emit `:capture_trigger_disabled` for the partition when its parent trigger is
still enabled, and have `Verdict.fetch/2` attach it to the ancestors in the
inspected schema. Add the case to the agreement matrix.

## Warnings

### WR-01: An inherited "Needs a fix" has no visible cause, or is labelled "not gated"

**File:** `lib/mix/tasks/threadline.verify_coverage.ex:93-104, 287-321`;
`lib/threadline/operator_surface/live/coverage_live/components.ex:141-148`
**Issue:** `verdict.findings` holds only the inspected schema, and both the
tasks and the page hint drop `inherited_from`.

- Parent in another schema (reproduced): the partition is `:needs_fix` while
  `verdict.findings == []`. `verify_coverage` exits 1 and prints
  `findings: none`. The page says to run
  `mix threadline.health.coverage --schema=X`, which shows no finding for that
  schema (the table reads `covered`, or `uncovered` if the parent is disabled).
- Parent in the same schema but not in `:expected_tables`: the finding that
  fails the task is printed under `NOT GATED (table not in :expected_tables)`,
  and the footer says `0 gated error(s)`.

**Fix:** Gate the findings the listed rows actually carry, and name the parent.

```elixir
carried =
  for %{table: table, findings: found} <- verdict.tables, table in expected,
      finding <- found, finding.severity == :error, do: finding

gated = Enum.uniq(partition.gated ++ carried)
partition = %{partition | gated: gated, not_gated: partition.not_gated -- gated}
```

On the page, use the parent's schema in the command when `inherited_from` points
elsewhere.

### WR-02: Timeline lists a table with a disabled trigger as audited

**File:** `lib/threadline/operator_surface/live/timeline_live/helpers.ex:581-585`
**Issue:** `audited_tables/1` joins the `covered` and `needs_fix` buckets.
`needs_fix` includes tables with a disabled or replica-only trigger, and
partitions of a disabled parent, which record nothing. Reproduced:
`probe_orders`, trigger disabled, is returned as audited. It appears in the
datalist and in "Audited tables: ...", and the unknown-table message is
suppressed for it. Before this phase it was excluded. D-17 meant "tables that
have capture".
**Fix:** Filter on capture, not on state.

```elixir
if coverage_known?(snapshot),
  do: for(%{coverage: :covered, table: table} <- snapshot.entries, do: table),
  else: []
```

### WR-03: Timeline says "is not audited" about tables outside `public`

**File:** `lib/threadline/operator_surface/live/timeline_live/helpers.ex:588-595`
**Issue:** `unknown_table?/2` makes the claim when `table_schema` is `nil`. A
blank Table schema queries every schema, but the list covers only `public`.
Reproduced: `logs`, which exists only in another schema, returns `true`. With no
results in the time window the page says "Table filter `logs` is not audited",
which may be false. D-17 set out to stop this but only handled an explicit
non-public schema.
**Fix:** Scope the sentence to what was checked, for example "No audited table
named `logs` in the public schema", or make no claim when `table_schema` is
blank.

### WR-04: A failed refresh of an empty schema announces results it does not show

**File:** `lib/threadline/operator_surface/live/coverage_live/components.ex:17-42`
**Issue:** When the earlier result was `:empty`, `result?/1` hides the card and
table, but `coverage_alert/1` still matches the clause that says "Showing
results from {time}." Nothing is shown below it.
**Fix:** Add a clause before the generic one.

```elixir
def coverage_alert(%{snapshot: %{status: :empty}} = assigns) do
  # "No tables were found at {time}. Select Refresh coverage to try again."
end
```

## Info

### IN-01: Page loads run many more catalog queries

**File:** `lib/threadline/operator_surface/coverage/on_mount.ex:79-82`
**Issue:** One result is now 7 catalog queries (was 2), plus 1 per table with a
`primary_key:` override. It runs on the static and the connected mount, and
twice more on the Coverage page (`on_mount`, then `handle_params`). The findings
queries read every schema, so cost grows with all triggered tables, not with
`public`. D-10 accepted the per-poll cost; its measurements were per run.
**Fix:** If it shows up, skip the `on_mount` load on the Coverage page.

### IN-02: One failed Coverage load emits the error event several times

**File:** `lib/threadline/operator_surface/live/coverage_live.ex:366-374, 388-389`
**Issue:** With the database down, `safe_validate_schema/2` runs for the
selected schema and again for `public` in `assign_schema_options/2`, and each
emits `[:threadline, :health, :checked, :error]`. The production checklist tells
adopters to alert on that event.
**Fix:** Skip the `public` check in the `:unavailable` branch.

### IN-03: Guidance points to a task that does not report the new state

**File:** `guides/production-checklist.md:33`; `CHANGELOG.md:38-39`
**Issue:** The "Mix-task parity" item (under "Coverage as a release gate") says
`mix threadline.health.coverage` "prints the same data", but it prints `covered`
for a table that needs a fix (D-09). The CHANGELOG's "Run
`mix threadline.health.coverage` to see why" needs `--schema=NAME` outside
`public`.
**Fix:** Reword both.

### IN-04: CHANGELOG omits one public behaviour change and overstates another

**File:** `CHANGELOG.md`; `lib/threadline/continuity.ex:122-127`
**Issue:** `Threadline.Continuity.assert_capture_ready!/2` now accepts
mixed-case schemas and reports system schemas as not found, through the changed
`CoverageSchemas.validate/2`. That is not listed. "`--schema` accepts them too"
(dotted and hyphenated names) is not true for `mix threadline.policy.show`.
**Fix:** Add the first and name the two tasks that the second applies to.

### IN-05: Comments say the redaction report writes the schema into SQL

**File:** `lib/threadline/operator_surface/live/policy_redaction_live.ex:282-283`;
`lib/mix/tasks/threadline.policy.show.ex:85-86`
**Issue:** `RedactionPresenter.fetch_deployed/2` binds the schema as `$1`. The
identifier rule is needed because `build_report/3` validates the name.
**Fix:** Correct the comments so nobody infers an interpolation path.

### IN-06: `verify_coverage` ignores unknown switches

**File:** `lib/mix/tasks/threadline.verify_coverage.ex:77`
**Issue:** Predates the phase. A mistyped `--shema=tenant` silently checks
`public` and now prints `result: Ready` for it. `health.coverage` rejects bad
switches.
**Fix:** Raise on a non-empty invalid or extra argument list.

---

_Reviewed: 2026-12-29_
_Reviewer: Claude (gsd-code-reviewer)_
_Depth: standard_
