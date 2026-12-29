---
phase: 271-coverage-verdicts-are-true
fixed_at: 2026-12-29T16:30:00Z
review_path: .planning/phases/271-coverage-verdicts-are-true/271-REVIEW.md
iteration: 1
findings_in_scope: 11
fixed: 10
skipped: 1
status: partial
---

# Phase 271: Code Review Fix Report

**Source review:** `.planning/phases/271-coverage-verdicts-are-true/271-REVIEW.md`
**Iteration:** 1

**Summary:**
- Findings in scope: 11 (critical, warnings and info)
- Fixed: 10
- Skipped: 1 (IN-01, deferred)

## Fixed Issues

Each CR and WR fix, plus IN-02 and IN-06, has a regression test that was run
and seen to fail before the fix.

### CR-01: A schema reads Ready while a partition's capture trigger is disabled

**Files modified:** `lib/threadline/health/trigger_catalog.ex`, `lib/threadline/health/trigger_findings.ex`, `lib/threadline/health/verdict.ex`, `lib/threadline/health/finding.ex`, `test/threadline/health/verdict_test.exs`, `test/threadline/health/verdict_agreement_test.exs`, three guides, `CHANGELOG.md`
**Commit:** caaec004c
**Applied fix:** A disabled or replica-only trigger clone is now a `capture_trigger_disabled` finding on the partition when the trigger it was cloned from is still enabled. Every partitioned table above it, in any schema, needs a fix. Tests cover both states, a multi-level tree, a healthy tree and the agreement matrix on real PostgreSQL 16.

### WR-01: An inherited "Needs a fix" has no visible cause, or is labelled "not gated"

**Files modified:** `lib/mix/tasks/threadline.verify_coverage.ex`, `lib/threadline/operator_surface/live/coverage_live/components.ex`, `guides/domain-reference.md`, `CHANGELOG.md`, tests
**Commit:** f6d813b45
**Applied fix:** `verify_coverage` gates the findings the listed rows carry and prints a `note:` naming the other table. The page command names the schema that holds the cause, or `--all-schemas` when there is more than one.

### WR-02: Timeline lists a table with a disabled trigger as audited

**Files modified:** `lib/threadline/operator_surface/live/timeline_live/helpers.ex`, `guides/operator-surface.md`, `CHANGELOG.md`, tests
**Commit:** 02a326dc6
**Applied fix:** Suggestions list tables with an enabled trigger, not the Covered and Needs a fix buckets. This narrows the wording of D-17 ("covered and needs-fix"): a table that needs a fix is listed only while its trigger records.

### WR-03: Timeline says "is not audited" about tables outside `public`

**Files modified:** `lib/threadline/operator_surface/live/timeline_live/helpers.ex`, `examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts`, `examples/threadline_phoenix/e2e/tests/operator-route-states.spec.ts`, `CHANGELOG.md`, tests
**Commit:** fe0380b67 (browser spec follow-up in a second `test(271)` commit)
**Applied fix:** The message now reads "No audited table named `X` in the public schema. Select an audited table or clear the table filter."

### WR-04: A failed refresh of an empty schema announces results it does not show

**Files modified:** `lib/threadline/operator_surface/live/coverage_live/components.ex`, tests
**Commit:** 74c7d98af
**Applied fix:** That alert now reads "No tables were found at {time}. Select Refresh coverage to try again." No CHANGELOG entry: the faulty text was never released.

### IN-02: One failed Coverage load emits the error event several times

**Files modified:** `lib/threadline/operator_surface/live/coverage_live.ex`, tests
**Commit:** 9ede53158
**Applied fix:** The unavailable branch no longer validates `public` a second time. The `on_mount` load still emits its own event on a full page load.

### IN-03: Guidance points to a task that does not report the new state

**Files modified:** `guides/production-checklist.md`, `CHANGELOG.md`
**Commit:** 5922dcdfd
**Applied fix:** Reworded both, including the `--schema=NAME` note.

### IN-04: CHANGELOG omits one public behaviour change and overstates another

**Files modified:** `CHANGELOG.md`
**Commit:** 5922dcdfd
**Applied fix:** Added the `assert_capture_ready!/2` change and named the two tasks that accept the wider set of schema names.

### IN-05: Comments say the redaction report writes the schema into SQL

**Files modified:** `lib/threadline/operator_surface/live/policy_redaction_live.ex`, `lib/mix/tasks/threadline.policy.show.ex`
**Commit:** 340ac6235
**Applied fix:** The comments now say the name is a bind parameter and why the identifier rule still applies.

### IN-06: `verify_coverage` ignores unknown switches

**Files modified:** `lib/mix/tasks/threadline.verify_coverage.ex`, `CHANGELOG.md`, tests
**Commit:** 1ad5cfbe3
**Applied fix:** Unknown switches and stray arguments raise before the repo starts. Listed under Required action in the CHANGELOG.

## Skipped Issues

### IN-01: Page loads run many more catalog queries

**File:** `lib/threadline/operator_surface/coverage/on_mount.ex:79-82`
**Reason:** Deferred. It is a performance question with no measured problem, and skipping the `on_mount` load changes how the Coverage page and header get their data. CR-01 adds one more catalog query to each result.
**Original issue:** One result is several catalog queries, run on both mounts and again by `handle_params` on the Coverage page.

## Noticed, not changed

A partition given its own Threadline trigger beside the parent's clone records
each write twice, and no duplicate finding reports it, because
`duplicate_findings` does not see clones. This follows from reading the code, was
not reproduced, predates the phase and is outside this review.

## Verification

Run in the main checkout against a throwaway PostgreSQL 16 container on port
5433, removed afterwards.

- `mix test`: 32 properties, 3582 tests, 0 failures, 3 excluded
- `mix verify.example`: 198 tests, 0 failures
- `mix format --check-formatted`, `mix compile --warnings-as-errors --force`, `mix credo --strict`: clean
- Browser specs on the installed Chromium (`desktop-chromium` and
  `mobile-chromium`, `CI=true`, no baseline updates): coverage readiness,
  Storybook, accessibility, features, motion, responsive, route states and
  screenshot regression gave 580 passed, 2 failed, 32 skipped. Both failures
  were the long-filter route-state test still looking for the old WR-03 text.
  After updating it, the route-state spec gave 43 passed, 21 skipped. The
  platform-local screenshot guards are skipped under `CI=true`.

---

_Fixer: Claude (gsd-code-fixer)_
_Iteration: 1_

## Gap closure: partition recorded twice (271-VERIFICATION, COV-02)

**Disposition:** fixed. It also resolves "Noticed, not changed" above. The
regression tests were run first and seen to fail (17 cases).

### Detection

**Commit:** 916d55e31

- Cloned triggers are now counted. A partition with its own trigger beside an
  inherited one is a `duplicate_capture_trigger` finding, and every partitioned
  table above it needs a fix.
- The finding drops only triggers the partition declares. A switched-off
  inherited copy is turned on first, so capture does not stop. The tests run the
  statements exactly as written, then check one record per write.
- With clones from two levels and no declared trigger, the finding is on the
  table above that has the droppable trigger.
- A declared trigger that is to be dropped gets no key or enable finding, which
  would have told the operator to keep it.

### Add capture

**Commit:** 2bdd2caa7

The page's own command could create the state, both on a partition and on a
parent whose partition already had capture.

- A Not covered partition offers no command. Its row names the partitioned table.
- Such a parent shows no command to copy. It shows the command with the
  `DROP TRIGGER` statements to add to the same migration.

Running `mix threadline.gen.triggers` by hand for both can still create the
state. It is now reported. Rows already recorded twice stay.

### Verification

`mix ci.all` exited 0 at `2bdd2caa7`, in the main checkout, against a throwaway
PostgreSQL 16 container on port 5433, removed afterwards.

- Suite: 32 properties, 3599 tests, 0 failures, 3 excluded
- Example app: 198 tests, 0 failures
- Dialyzer: 0 errors
- Browser lane: 825 passed, 69 skipped, 2 flaky that passed on retry
  (`operator-accessibility.spec.ts`, the Exports and retention journeys, which
  do not open Coverage). No screenshot baseline was updated.
- The new row texts were also looked at on a partitioned schema at 390px and
  1440px: no horizontal overflow. No Storybook state was added for them.
