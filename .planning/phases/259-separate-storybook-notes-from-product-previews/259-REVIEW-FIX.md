---
phase: 259
source_review: .planning/phases/259-separate-storybook-notes-from-product-previews/259-REVIEW.md
iteration: 1
findings_in_scope: 3
fixed: 3
skipped: 0
status: all_fixed
---

# Phase 259: Code Review Fix Report

**Fixed at:** 2026-11-17  
**Source review:** `.planning/phases/259-separate-storybook-notes-from-product-previews/259-REVIEW.md`  
**Iteration:** 1

## Fixed Issues

### CR-01: Ordinary Coverage browser runs select assertions for deleted story markup

**Files modified:** `examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts`  
**Commit:** `64c20401`  
**Applied fix:** Current Coverage markup is asserted by default, including ordinary local `test-run` cases. Only an explicit historical `before` target uses the legacy markup assertions. The ordinary route checks its product verdict and keeps capture-only viewport and typography checks out of normal browser projects.

### CR-02: Storybook annotations still render inside several product previews

**Files modified:** `examples/threadline_phoenix/storybook/overlays/disclosures.story.exs`, `examples/threadline_phoenix/storybook/operations/exports.story.exs`, `examples/threadline_phoenix/storybook/operations/retention.story.exs`, `examples/threadline_phoenix/storybook/groups/operator_groups.story.exs`, `examples/threadline_phoenix/storybook/patterns/operator_patterns.story.exs`, `examples/threadline_phoenix/storybook/operations/coverage_readiness.story.exs`, `examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts`, `examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs`  
**Commit:** `94a4e6b1`  
**Applied fix:** Moved keyboard guidance and static-preview limitations into native PhoenixStorybook documentation, replaced fixture-ledger text and case metadata in Groups/Patterns previews with product-shaped examples, removed Coverage's Storybook-only accessible wrapper label, and added rendered-preview rejection checks.

### WR-01: Responsive evidence ignores the selected phase artifact destination

**Files modified:** `examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts`  
**Commit:** `22acf261`  
**Applied fix:** Lower-content screenshots, responsive-layout receipts, and Foundation proof receipts now receive the selected evidence target. Assertions bind their returned paths to the selected artifact prefix and run ID.

## Verification

Syntax checks passed in the isolated worktree using `elixir Code.string_to_quoted!` on the modified Elixir stories and contract test, `node --experimental-strip-types --check` on the E2E spec, and `git diff --check`.

The focused `mix format --check-formatted` and `mix test test/threadline_phoenix_web/storybook_stories_test.exs` invocations stopped before running because the isolated worktree has no installed Phoenix dependencies. They used `DB_HOST=127.0.0.1 DB_PORT=5433 MIX_ENV=test MIX_TEST_PARTITION=2026111704`; no database migration or default `:5432` connection occurred. Parent checkout verification is pending.

_Fixer: gsd-code-fixer with parent continuation_  
_Iteration: 1_
