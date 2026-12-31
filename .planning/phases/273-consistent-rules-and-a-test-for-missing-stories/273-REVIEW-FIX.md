---
phase: 273-consistent-rules-and-a-test-for-missing-stories
fixed_at: 2026-12-31T21:46:52Z
review_path: .planning/phases/273-consistent-rules-and-a-test-for-missing-stories/273-REVIEW.md
iteration: 1
findings_in_scope: 6
fixed: 4
skipped: 2
status: partial
---

# Phase 273: Code Review Fix Report

**Source review:** `273-REVIEW.md`
**Iteration:** 1

**Summary:**
- Findings in scope: 6 (CR-01, WR-01, WR-02 and IN-01 asked for; IN-02 and IN-03 recorded)
- Fixed: 4
- Skipped: 2

## Fixed Issues

### CR-01: The Redaction hint says to add capture to a parent that already covers the partition

**Files modified:** `lib/threadline/health/capture_decision.ex`, `lib/threadline/health/finding_fix.ex`, `test/threadline/policy/redaction_presenter_catalog_test.exs`, `guides/domain-reference.md`, `CHANGELOG.md`
**Commit:** e31a84c2e
**Applied fix:** A partition under a captured table is no longer treated as Not covered. Where it has no trigger of its own, its hint reads "Fix: This partition records through the capture of X, so only that table's redaction rules apply here. Follow that table's row." A partition with a trigger of its own beside the copy keeps the doubled-capture advice. Four new tests failed before the change: mask still configured, mask dropped, rules on the partition only, two levels down; a fourth case covers a hand-added trigger beside the copy.

The wording differs from the review's suggestion by the clause about redaction rules, so that rules listed for the partition alone are not left looking applied.

This fixes the advice, not the row's status: see the first follow-up below.

### WR-01: The message sweep never runs a command that follows a precondition

**Files modified:** `test/support/coverage_fix_messages.ex`, `test/support/coverage_fix_matrix.ex`, `test/threadline/operator_surface/coverage/fix_matrix_messages_test.exs`
**Commit:** 5f18260c1
**Applied fix:** The sweep now takes the step a message names, then runs its command, here and on a database without the hand-made changes. It skipped 11 messages in 6 setups (10 distinct actions); it now skips none. A step it does not know fails the test, and a floor of 10 commands run after a step keeps the count. No product defect showed up. With the steps left out, those 6 setups fail, so the commands really run.

Messages that leave the fix to hand, or say to regenerate in words, carry no command and are still not followed.

### WR-02: The "page stories send no event" test lets every `JS` command through

**Files modified:** `examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs`
**Commit:** 2d250e8ea
**Applied fix:** The sweep now flags a `JS` command that pushes, navigates or patches, and an element with `data-tl-toggle`. Client-only commands stay legal. The command name is matched only in command position, so `JS.add_class("push")` passes. A test on the pattern failed against the old one. No page story was caught.

### IN-01: Typed filter values across the new More filters round trip are untested

**Files modified:** `examples/threadline_phoenix/e2e/tests/operator.spec.ts`
**Commit:** 1fe5d5343
**Applied fix:** The lookup browser test types a table and an actor id, opens More filters, waits for the reply and checks both. It passes on both browser projects (LiveView 1.1.36), so typed values survive.

**The LiveView 1.0 claim of D-16, checked against a scratch copy resolved to LiveView 1.0.22:**

| Checked | Result |
|---|---|
| Library compiles | Yes, with one HEEx warning at `ui/form.ex:226` (older than this phase), so `--warnings-as-errors` fails on 1.0 |
| `disclosure_patch_test`, `disclosure_state_test`, `surface_header_test` | Pass |
| `policy_redaction_live_test` | 1 failure, a test-parser difference: 1.0 tests read inside `<template>`, where the copy toast has `role="alert"` |
| `timeline_live_test` | Does not compile: `refute_patched/1` is not in 1.0 |
| Client has `JS.exec`, element locking and `phx-update="ignore"` handling | Yes, read in the 1.0.22 source |
| Browser behavior on the 1.0 client | Not run: the example app's dependencies require LiveView 1.1 |
| A CI lane that resolves 1.0 | None; every lane uses `mix.lock` (1.2.18) |

Nothing found contradicts D-16 for the disclosures, but 1.0 is allowed by `mix.exs` and untested: see the second follow-up.

## Skipped Issues

### IN-02: "shows the full run lifecycle" now checks only Failed and Completed

**File:** `examples/threadline_phoenix/e2e/tests/operator-features.spec.ts:139`
**Reason:** Not asked for, and the review says no fix is required. The queued state stays covered by `retention_history_live_test.exs`. Renaming the test would touch the source inventories for a title only.
**Original issue:** The demo no longer seeds a queued cleanup, so the title claims more than the test checks.

### IN-03: The render check does not see content clipped inside a preview

**File:** `examples/threadline_phoenix/e2e/tests/operator-storybook-render.spec.ts:69`
**Reason:** Not asked for, and not small: a new clipping detector over every story needs its own triage of what it reports. The check matches D-13 as written.
**Original issue:** A component that hides long text at 390px passes.

## Follow-ups

1. A partition under a masked or excluded table, with no `:trigger_capture` entry of its own, still reads **Drift detected** although its parent matches config. The report compares each table with its own entry, as it did before this phase. Judging such a partition against its parent's entry would change what counts as drift, in the page, `mix threadline.policy.show` and its counts.
2. `mix.exs` allows LiveView 1.0 and nothing tests it. Either add a lane or raise the floor to 1.1; both are release decisions.

Both are in `deferred-items.md`.

## Verification

All gates ran in the main checkout on `milestone/v1.58` (no worktree), with PostgreSQL 16 from `docker compose -p threadline-273` on port 5433, on Elixir 1.17.3.

| Gate | Result |
|---|---|
| `mix verify.test` (once, after the last code commit) | 32 properties, 4874 tests, 0 failures, 3 excluded |
| `mix format --check-formatted` (root and example app) | Pass |
| `mix compile --warnings-as-errors --force` | Pass |
| `mix credo --strict` | No issues |
| `mix verify.dialyzer` | 0 errors |
| Example app `storybook_stories_test.exs` | 66 tests, 0 failures |
| `mix verify.example_browser tests/operator.spec.ts` | 16 passed, 2 skipped by design |

The full example-app suite and the other browser specs were not run. No markup changed.

CR-01 is a change of condition. It is not marked for human verification: the project rule is to verify by test, and the new tests failed before the fix.

---

_Fixer: Claude (gsd-code-fixer)_
_Iteration: 1_
