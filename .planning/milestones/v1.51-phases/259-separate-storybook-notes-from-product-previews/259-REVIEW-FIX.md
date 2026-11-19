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
**Commits:** `94a4e6b1`, `df8f3063`
**Applied fix:** Moved keyboard guidance and static-preview limitations into native PhoenixStorybook documentation, replaced fixture-ledger text and case metadata in Groups/Patterns previews with product-shaped examples, removed Coverage's Storybook-only accessible wrapper label, and added rendered-preview rejection checks.

### WR-01: Responsive evidence ignores the selected phase artifact destination

**Files modified:** `examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts`
**Commit:** `22acf261`
**Applied fix:** Lower-content screenshots, responsive-layout receipts, and Foundation proof receipts now receive the selected evidence target. Assertions bind their returned paths to the selected artifact prefix and run ID.

## Verification

Syntax checks passed in the isolated worktree using `elixir Code.string_to_quoted!` on the modified Elixir stories and contract test, `node --experimental-strip-types --check` on the E2E spec, and `git diff --check`.

Verification ran in the main checkout after fast-forward:

- The first `mix format --check-formatted` found formatting in the new contract assertions. The focused test attempt on partition `2026111705` completed 20 tests with two failures because the new source notes wrap across lines; startup also logged the known test migration-order `CleanupTask` warning. No `:5432` connection occurred.
- After formatting, the focused test on migrated partition `2026111706` reproduced only the two whitespace-sensitive documentation assertion failures. Those assertions now normalize source documentation whitespace.
- `mix format --check-formatted` and `git diff --check` pass. `mix test test/threadline_phoenix_web/storybook_stories_test.exs` passes 20 tests on fresh migrated partition `2026111707`.
- The managed browser runner passed all 41 E2E helper tests and the ordinary Coverage route on partition `2026111708`, port `4231`, with Phase 257–259 capture variables unset. This confirms the normal `test-run` branch and its local evidence target.
- The final Phase 259 after-state representative capture passed all 14 story owners with capture ID `reviewfix-20261117` on partition `2026111710`, port `4231`. Coverage heading, counts, and first-view checks passed at 320px, 375px, and desktop widths. Receipts are in `.planning/phases/259-separate-storybook-notes-from-product-previews/artifacts/after/`.

Every database-backed invocation explicitly used `DB_HOST=127.0.0.1 DB_PORT=5433 MIX_ENV=test` with a numeric partition. No command inspected or connected to `:5432`, and the user-owned server on `:4100` was not touched. The example worktree's focused formatter/test attempts were also recorded; they stopped before execution because that isolated worktree had no installed Phoenix dependencies.

_Fixer: gsd-code-fixer with parent continuation_
_Iteration: 1_

## Parent Follow-up Fixes

### WR-02: Ordinary Coverage assertions omitted visible metrics and responsive widths

**Commit:** `af16adba`
The ordinary current-markup path now asserts the exact labels and values, card visibility, visible text, text clipping, and page overflow at 320/375/768/1280px. A hidden-card negative control proves that CSS hiding fails the check. The focused Storybook contract passed 20/20 tests. The normal Coverage and Disclosures browser cases passed on desktop and mobile (4/4 cases; 41 E2E helper tests passed).

### Disclosures menu linked static examples to a mounted route

**Commit:** `af16adba`
The menu entries now use disabled `menuitem` elements without `href` attributes. Native Storybook documentation identifies the mounted Timeline as the owner of real exports. Source and browser assertions verify the disabled state and no `/audit/exports` links. The final source-bound after-capture passed all 14 story owners; its 728 digest comparisons match revision `af16adba`.

The initial browser-runner invocation stopped before Phoenix startup because sandboxed Playwright install could not create its cache lock. The installed cache was verified and the focused browser run and 14-route capture then completed through the existing runner with escalation limited to its browser-cache write. All test database work used port 5433 and fresh numeric partitions; the application ran on port 4231. Port 5432 and the user-owned port 4100 were not touched.
