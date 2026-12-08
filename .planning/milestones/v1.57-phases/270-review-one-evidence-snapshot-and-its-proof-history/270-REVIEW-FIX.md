---
phase: 270-review-one-evidence-snapshot-and-its-proof-history
fixed_at: 2026-12-08T04:18:09Z
review_path: .planning/phases/270-review-one-evidence-snapshot-and-its-proof-history/270-REVIEW.md
iteration: 1
findings_in_scope: 5
fixed: 5
skipped: 0
status: all_fixed
---

# Phase 270: Code Review Fix Report

**Fixed at:** 2026-12-08T04:18:09Z
**Source review:** `.planning/phases/270-review-one-evidence-snapshot-and-its-proof-history/270-REVIEW.md`
**Iteration:** 1

**Summary:**
- Findings in scope: 5
- Fixed: 5
- Skipped: 0

## Fixed Issues

### CR-04: Static Evidence scenes retain navigation into mounted application routes

**Files modified:** `lib/threadline/operator_surface/live/evidence_live.ex`, `lib/threadline/operator_surface/live/retention_history_live/components.ex`, `examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/retention_preview.ex`, `examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs`
**Commit:** `b2185883`
**Applied fix:** Propagated the static-preview flag to the Evidence summary and capability fallback, made Evidence navigation links inert in static scenes, and made the Retention handoff inert inside the static first-review flow. Added a render contract that checks application-route links across the four Evidence screens and both flows. Mounted rendering keeps `static_preview` false by default.

### WR-01: Repeated Evidence scenes share main and navigation IDs

**Files modified:** `examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/evidence_preview.ex`, `examples/threadline_phoenix/storybook/user_flows/evidence_first_review.story.exs`, `examples/threadline_phoenix/storybook/user_flows/evidence_repeat_review.story.exs`, `examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs`
**Commit:** `6a5299a6`
**Applied fix:** Added a configurable Evidence screen ID prefix with a standalone default, assigned unique prefixes to every Evidence step in both flows, and added checks for unique document IDs and each scene's skip-link target.

### CR-01: New browser proof expects a reference that the seed does not contain

**Files modified:** `examples/threadline_phoenix/e2e/tests/operator-route-states.spec.ts`
**Commit:** `9dd2d800`
**Applied fix:** Asserted the selected reference parses to the complete manifest-owned `run_id`, `org_slug`, and `organization_id`, then reused the selected reference's exact serialized bytes for history and latest URL comparisons.

### CR-02: Long-reference assertion rejects the intentional truncated presentation

**Files modified:** `examples/threadline_phoenix/e2e/tests/operator-route-states.spec.ts`
**Commit:** `dfce76c0`
**Applied fix:** Asserted the full long value in `title`, `data-tl-copy`, and the full-value disclosure, while checking the visible text follows the shared 34-character maximum reference presentation contract.

### CR-03: Changed claim-boundary copy breaks the existing mounted browser owner

**Files modified:** `examples/threadline_phoenix/e2e/tests/operator-route-states.spec.ts`
**Commit:** `e65589c7`
**Applied fix:** Updated the existing Evidence assertion to check the recorded-snapshot boundary, purge-completion and capture limits, absence-of-other-activity limit, and the latest/history scope statement.

## Verification

Verification ran in the shared active checkout; no isolated fixer worktree was created. The following checks passed:

- `mix format --check-formatted` on the changed Elixir implementation and Storybook files.
- `DB_PORT=5433 mix test test/threadline_phoenix_web/storybook_stories_test.exs:3637` — 1 selected test passed, 51 excluded. It covers the static application-link and Evidence flow ID/skip-target contracts.
- `DB_PORT=5433 mix test test/threadline/operator_surface/live/evidence_live_test.exs:506` — 1 selected test passed, 18 excluded. It confirms mounted history and return-to-latest links still navigate with the selected reference.
- Re-read the changed TypeScript assertion sections and staged hunks. No TypeScript project config includes this file, so verification was limited to source inspection.

The first focused ExUnit invocation passed but logged connection and missing-table errors while the test application started before the test helper created and migrated `threadline_phoenix_test`. A second focused invocation passed without those startup errors. No cleanup-table query was run.

The authorized Playwright invocation had already failed before its test body. No browser or Playwright test was run again, and this report does not claim browser verification.

---

_Fixed: 2026-12-08T04:18:09Z_
_Fixer: the agent (gsd-code-fixer)_
_Iteration: 1_
