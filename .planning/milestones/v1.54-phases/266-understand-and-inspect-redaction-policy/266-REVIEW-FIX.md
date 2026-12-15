---
phase: 266-understand-and-inspect-redaction-policy
fixed_at: 2026-11-21T01:40:08Z
review_path: .planning/phases/266-understand-and-inspect-redaction-policy/266-REVIEW.md
iteration: 1
findings_in_scope: 3
fixed: 3
skipped: 0
status: all_fixed
---

# Phase 266: Code Review Fix Report

**Fixed at:** 2026-11-21T01:40:08Z
**Source review:** `.planning/phases/266-understand-and-inspect-redaction-policy/266-REVIEW.md`
**Iteration:** 1

**Summary:**
- Findings in scope: 3
- Fixed: 3
- Skipped: 0

## Fixed Issues

### CR-01: Committed Storybook contracts required uncommitted Actor History stories

**Files modified:** `examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs`
**Integrated commit:** `d2dec429`
**Applied fix:** Redaction-owned guide assertions now require Redaction navigation directly while accepting either the baseline catalog or the exact optional Actor History entries. Component contracts still require their committed baseline variations and permit only the identified Actor History additions for Pager, Segmented Control, Empty State, and Error State.

### WR-01: Redaction theme inputs were unsupported by the committed wrapper

**Files modified:** `.planning/phases/266-understand-and-inspect-redaction-policy/266-03-PLAN.md`, `examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/wrapper.ex`, `examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs`, `lib/threadline/operator_surface/style/01_tokens.css`, `lib/threadline/operator_surface/style/02_base_shell.css`, `lib/threadline/operator_surface/style/08_overlays_motion.css`, `lib/threadline/operator_surface/style/09_responsive.css`
**Integrated commit:** `d2dec429`
**Applied fix:** The wrapper now supports opt-in Storybook root mode and transparent surface while retaining fixed explicit themes by default. Existing light theme selectors follow PhoenixStorybook's light document-root state for the opt-in mode. Rendered Storybook contracts cover wrapper attributes and emitted stylesheet selectors; Plan 266-03 records the narrow wrapper recovery.

### WR-02: Static screens hid the configured/deployed policy details

**Files modified:** `examples/threadline_phoenix/storybook/screens/redaction/ordinary.story.exs`, `examples/threadline_phoenix/storybook/screens/redaction/drift.story.exs`, `examples/threadline_phoenix/storybook/screens/redaction/partial.story.exs`, `examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs`, `lib/threadline/operator_surface/live/policy_redaction_live.ex`
**Integrated commit:** `d2dec429`
**Applied fix:** The production inspection component has a private `open_policy_details` presentation option defaulting to false. The three static stories with comparison rows set it true while keeping their inert wrapper. Contracts check that those static rows render open and the default production renderer keeps them closed.

## Verification

The source patch was integrated as `d2dec429`; the whitespace correction discovered by verification was committed separately as `e3846b34`. The committed range was formatted and passed `git diff --check`.

- Root mounted owner invocation: `DB_HOST=127.0.0.1 DB_PORT=5433 mix test test/threadline/operator_surface/live/policy_redaction_live_test.exs` exited before tests because the default dependency symlink contained stale Phoenix dependencies (lock mismatch). PostgreSQL 5433 was accepting connections. The last successful root receipt remains the Plan 266-03 run (20 tests, 0 failures), before this presentation-only option was added. No retry was made because the existing root-owner stop is consumed.
- Example dependency preflight: `mix deps.check` was an invalid task name and exited after compiling 3 changed files; the correct `mix deps check` passed for the isolated locked dependency path.
- Example Storybook owner: with the isolated locked dependency path and `DB_HOST=127.0.0.1 DB_PORT=5433`, the full owner ran 47 tests; 46 passed and one index-presence assertion failed because source indentation was not normalized. Commit `e3846b34` trims those lines. The exact failing Redaction guide test then passed with 46 tests excluded. The full owner was not rerun.
- Focused `mix format --check-formatted` checks and `git diff --check` passed after formatting.
- No app restart, browser automation, extra database query/mutation, or broad suite was run in the fixer pass. The existing PhoenixStorybook preview and isolated PostgreSQL service remain running.

## Follow-up Review Findings

The independent review of `87dda2e6..e3846b34` identified two warnings. The follow-up correction is limited to the affected contracts and static Redaction stories:

- WR-03 now asserts the required Storybook variation IDs remain in curated relative order while still allowing only the known optional Actor History additions.
- WR-02 replaces the whole-story `inert` wrapper with an opt-in `static_preview` presentation attr. Only the schema form, refresh control, and route links are inert in static stories; the Redaction comparison headings and tables remain outside inert subtrees. The production default stays interactive.

The ordinary, drift, and partial story contracts assert that no page-content container is inert, the static controls are inert, and the expected links cannot navigate. Focused verification selected the two Redaction screen contracts: 2 tests passed, 45 were excluded. Root and example formatter checks and `git diff --check` passed. The full Storybook owner was not rerun; its earlier 46 passing tests and one repaired focused contract remain the composite receipt recorded above.

The same independent reviewer re-reviewed `e3846b34..ecad6bb6` and returned a clean delta verdict with no new findings. The review report preserves the initial concerns as resolved history.

## Follow-up: outcome-story accessibility and theme surface

The source UI audit found that the no-policy, unavailable, and invalid-schema stories still made their whole preview inert, and all six screen stories used the transparent canvas surface. The bounded follow-up removes wrapper-level inertness, opts those three outcomes into the production renderer's `static_preview` controls, and switches all six screen stories to the Threadline theme surface. The ordinary story now says that it expands table details for the preview while the mounted route starts collapsed.

The code reviewer re-read this Redaction-only delta and found no issues. The UI auditor marked the accessible outcomes, themed screen surfaces, and disclosed expanded details resolved at source level; the score is 16/24. Its remaining recommendations concern small explanatory typography, the decorative Signal Cyan sweep, match-label consistency, and section spacing. These touch shared, byte-locked stylesheet artifacts that currently contain unrelated Phase 265 edits, so they remain visible in the source audit for the maintainer's live review rather than being mixed into this slice.

Verification after the follow-up: the six Redaction story files and Storybook owner passed `mix format --check-formatted`; `git diff --check` passed. One focused Storybook invocation selected the drift/partial and no-policy/unavailable/invalid-schema contracts: 2 passed, 45 excluded (exit 0, about 1.5 seconds). It used `HEX_HOME=/private/tmp/threadline-v154-hex MIX_DEPS_PATH=/private/tmp/threadline-v154-example-deps MIX_BUILD_PATH=/private/tmp/threadline-v154-example-build DB_HOST=127.0.0.1 DB_PORT=5433 mix test test/threadline_phoenix_web/storybook_stories_test.exs:3258 test/threadline_phoenix_web/storybook_stories_test.exs:3383 --formatter ThreadlineTAPFormatter --no-color`. The runner reported two existing fixture-migration module-redefinition warnings after the passing results. The mounted support-schema owner and full Storybook owner were not rerun. No browser, screenshot, or UI interaction was performed; RED-05 remains pending the live Chrome review.

---

_Fixed: 2026-11-21T01:40:08Z_
_Fixer: the agent (gsd-code-fixer)_
_Iteration: 1_
