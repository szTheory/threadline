---
phase: 259-separate-storybook-notes-from-product-previews
plan: "04"
subsystem: ui
tags: [phoenixstorybook, elixir, heex, playwright, native-documentation]
requires:
  - phase: "259-03"
    provides:
      - Native documentation/product-preview boundary for the first nine current stories.
provides:
  - Native Storybook documentation and product-only previews across all fourteen current stories.
  - Retired shared preview annotation renderer after migrating its final callers.
  - Final-source browser evidence for the representative catalog and Coverage first view.
affects: [META-01, COVERAGE-01, phase-260, phase-261]
actuals:
  tokens: 135489 # 541957 changed text characters / 4; binary captures excluded.
  tasks: 2
  commits: 8
commits: 8
plan_head_before: 9dc2197e3f5083afbb9c6854dfb7ecee5de2a582
plan_head_after: db63a01ea03b6413c26dd6ea17d9626c04cf1cab
tech-stack:
  added: []
  patterns:
    - Native Storybook documentation owns purpose, provenance, source references, and static limitations; themed previews contain actual production compositions.
    - Static Operations stories retain shared production renderers and deterministic scene fixtures without claiming live operations.
key-files:
  created:
    - .planning/phases/259-separate-storybook-notes-from-product-previews/deferred-items.md
    - .planning/phases/259-separate-storybook-notes-from-product-previews/artifacts/after/p04-final-source-coverage-story-observation-json
  modified:
    - examples/threadline_phoenix/storybook/groups/operator_groups.story.exs
    - examples/threadline_phoenix/storybook/patterns/operator_patterns.story.exs
    - examples/threadline_phoenix/storybook/patterns/acme_4521_transaction.story.exs
    - examples/threadline_phoenix/storybook/operations/exports.story.exs
    - examples/threadline_phoenix/storybook/operations/retention.story.exs
    - examples/threadline_phoenix/storybook/operations/coverage_readiness.story.exs
    - examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/wrapper.ex
    - examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs
    - examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts
key-decisions:
  - Keep the five higher-level stories in their existing routes and hierarchy while moving Storybook-authored metadata and limitations into native documentation.
  - Retire Wrapper.preview_section/1 only after removing every current story caller; Coverage keeps its registered section selector in a direct local section.
  - Keep complete raw process receipts locally and use repo-relative paths in committed receipts so repository hygiene passes without losing source and process evidence.
requirements-completed: [META-01, COVERAGE-01]
coverage:
  - id: D1
    description: All fourteen current stories keep native documentation outside product-only themed previews, and the obsolete annotation helper has no remaining callers.
    requirement: META-01
    verification:
      - kind: unit
        ref: examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs#the complete authored catalog has fourteen product-only story previews
        status: pass
      - kind: automated_ui
        ref: .planning/phases/259-separate-storybook-notes-from-product-previews/artifacts/after/p04-final-source-operations-export-scenario-json and the fourteen p04-final-source representative receipts
        status: pass
    human_judgment: false
  - id: D2
    description: Coverage retains its current narrow first-view and exact proof locator, while mounted Coverage behavior remains separately owned by its LiveView route.
    requirement: COVERAGE-01
    verification:
      - kind: integration
        ref: test/threadline/operator_surface/live/coverage_live_test.exs#existing mounted Coverage route contract
        status: pass
      - kind: automated_ui
        ref: .planning/phases/259-separate-storybook-notes-from-product-previews/artifacts/after/p04-final-source-coverage-story-observation-json
        status: pass
    human_judgment: false
duration: 96min
completed: 2026-11-17
status: complete
---

# Phase 259 Plan 04: Higher-level Storybook Boundaries Summary

**Groups, Patterns, the Acme excerpt, Exports, and Retention now keep Storybook notes outside product previews, completing the fourteen-story boundary with current-source browser evidence.**

## Performance

- **Duration:** 96 minutes.
- **Started:** 2026-11-17T21:23:07Z.
- **Completed:** 2026-11-17T22:59:00Z.
- **Tasks:** 2.
- **Files changed:** 129 tracked files, including nine source/test owners and phase-owned evidence.

## Accomplishments

- Moved Group, Pattern, Acme, Export, and Retention purpose, provenance, canonical source/job/route references, and static limitations into native PhoenixStorybook documentation. Existing routes, catalog hierarchy, fixtures, production renderers, and represented states remain intact.
- Removed `Wrapper.preview_section/1` and its annotation slot/attrs after migrating all current callers. Coverage keeps the exact registered `section[aria-label="Static table audit readiness example"]` proof locator through a direct section in its story.
- Extended the existing catalog owner to discover and assert all fourteen authored stories. Updated rendered-page checks to read native documentation and product previews independently, while retaining the existing negative control that rejects documentation injected into `.threadline-ui`.
- Preserved 78 final-source capture artifacts for the fourteen representative routes. All 504 source hashes in those receipts match the committed source files; the final browser run also exercises Coverage's 320/375/768 px checks and Acme's Storybook-width breakpoint proof.
- Kept static claims distinct from mounted behavior. The final receipts show authored static scenes and served identity; existing mounted Coverage tests remain the behavior owner.

## Task Commits

1. **Task 1 RED:** `99f1f071` — higher-level Storybook boundary assertions.
2. **Task 1 implementation:** `812390e4` — native docs for Groups, Patterns, and Acme.
3. **Task 1 browser correction:** `8cfa4fe6` — dismiss a local modal before inspecting native docs.
4. **Task 1 theme correction:** `9cb10bbd` — default the Acme story to dark when Storybook passes nil.
5. **Task 2 RED:** `2a9a8296` — catalog-wide product-preview boundary test.
6. **Task 2 implementation:** `66571a4a` — migrate Operations stories and retire the annotation helper.
7. **Repository-hygiene correction:** `3fd41495` — normalize paths in 38 previously committed Phase 259 process receipts while preserving exact raw copies.
8. **Final evidence:** `db63a01e` — retain the final fourteen-story browser capture set with normalized process receipts.

## Verification

- Task 1 post-commit tracer: selected Group, Pattern, Acme route, and Acme full-width proof passed 4/4 browser cases. Task 1 focused story ExUnit passed 23 tests.
- Task 2 focused command, `(cd examples/threadline_phoenix && mix test test/threadline_phoenix_web/storybook_stories_test.exs test/threadline_phoenix_web/storybook_route_test.exs)`: 24 tests, 0 failures.
- E2E support command, `(cd examples/threadline_phoenix/e2e && ./node_modules/.bin/tsx --test support/operator-route-evidence.test.ts)`: 17 tests, 0 failures.
- Task 2 selected Operations/viewport/index browser batch: 7 passed. The final representative browser command, `mix verify.example_browser --project=desktop-chromium operator-storybook.spec.ts --grep 'renders the representative|Acme #4521 transaction preview' --retries=0`, passed 15/15.
- Root affected tests, `mix verify.test test/threadline/brandbook_token_parity_test.exs test/threadline/operator_surface/fonts_test.exs test/threadline/operator_surface/style_contract_test.exs test/threadline/operator_surface/live/coverage_live_test.exs`: 98 tests, 0 failures. Root `mix verify.format` passed.
- Example `mix precommit`: 158 tests, 0 failures. Root `mix verify.repo_hygiene` passed after normalizing the tracked process receipts (5,598 tracked text files clean; eight allowlist entries used). The first hygiene run identified 152 absolute-path hits across 38 earlier Phase 259 receipts; the exact original bytes are retained in ignored P04 storage.
- Final receipt-to-worktree check verified 504 SHA-256 source digests across the fourteen final process/source receipts. `git diff --check` passed. No full root test suite was run.
- Each database-backed child command exported `DB_HOST=127.0.0.1`, `DB_PORT=5433`, `MIX_ENV=test`, and a fresh numeric `MIX_TEST_PARTITION`; Hex stayed offline. No command queried or connected to port 5432.

Detailed `.invocation`, `.log`, and `.exit` records remain in `examples/threadline_phoenix/tmp/phase-259/p04/logs/`. The final capture set is under `.planning/phases/259-separate-storybook-notes-from-product-previews/artifacts/after/` with the `p04-final-source-` prefix. The exact original process/source JSON copies remain in the ignored P04 `hygiene-raw-originals/` directory. The P04-only Hex/browser caches and external TMPDIR were removed after the final checks; Storybook captures, test results, logs, and raw receipt copies were retained.

## Preserved Safety and Review Boundaries

- The possible Plan 03 migration against the shared development database on port 5432 remains documented in `STATE.md`. Plan 04 did not inspect, query, migrate, roll back, or otherwise touch that database.
- The browser runner's normal EXIT cleanup trap terminates its managed server process. The wrapper was inspected; direct process-table inspection was denied by the sandbox. The host Storybook PID 62438 on port 4100 was preserved.
- Parent-owned independent code/security/UI review is pending against the frozen source and final receipts. No duplicate review was launched. No user UAT is needed.
- Example test startup logs still include `Threadline.Export.CleanupTask` failures for missing `threadline.threadline_export_jobs` (PostgreSQL `42P01`) before the suite settles. Both focused Example tests and `mix precommit` pass; the observation is recorded in [deferred-items.md](./deferred-items.md) for a separate investigation.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] Keep native-doc inspection observable with an open local modal.**
- **Found during:** Task 1 tracer.
- **Issue:** A page-local modal scrim prevented the Storybook documentation control from receiving the click.
- **Fix:** The docs helper dismisses the local modal with Escape before reading native Storybook content; the product preview remains unchanged.
- **Verification:** Task 1 post-commit tracer passed 4/4 selected cases.
- **Committed in:** `8cfa4fe6`.

**2. [Rule 1 - Bug] Preserve the Acme story's dark theme when Storybook passes nil.**
- **Found during:** Task 1 tracer.
- **Issue:** `assign_new/3` retained an explicit nil theme, so the wrapper omitted its `data-tl-theme` proof attribute.
- **Fix:** The story assigns dark when the incoming theme is nil, and the width test observes production content without requiring a story-only lede.
- **Verification:** Task 1 post-commit tracer and final fourteen-route browser run passed.
- **Committed in:** `9cb10bbd`.

**3. [Rule 3 - Blocking issue] Migrate Coverage's remaining annotation-helper caller.**
- **Found during:** Task 2 compile/focused test.
- **Issue:** `CoverageReadinessStory` still called `preview_section/1` after the shared helper was removed.
- **Fix:** Replaced the helper call with a direct story-local section and preserved the exact registered `aria-label` locator and component structure.
- **Verification:** Focused ExUnit and final Coverage browser proof passed.
- **Committed in:** `66571a4a`.

**4. [Rule 1 - Bug] Align Operations browser evidence with intentional table scrolling and Playwright serialization.**
- **Found during:** Task 2 selected browser run.
- **Issue:** The generic clipping check treated the production `tl-table-wrap` horizontal scroll container as accidental clipping; a browser-evaluate callback also referenced a Node-side constant that was not serialized into the page.
- **Fix:** Allow only the known `auto`/`scroll` table wrapper for the existing Data Table, Exports, and Retention owners while retaining document-overflow and row/state assertions; pass scene names as an explicit evaluate argument.
- **Verification:** Selected Operations batch passed 7/7, followed by final representatives passing 15/15.
- **Committed in:** `66571a4a`.

**5. [Rule 3 - Blocking issue] Keep committed Phase 259 process receipts compatible with repository hygiene.**
- **Found during:** Root `mix verify.repo_hygiene`.
- **Issue:** The committed Plan 01–03 source/process JSON included machine-local repository and cwd values; the tracked-text gate reported 152 hits in 38 receipts.
- **Fix:** Preserved byte-identical originals in ignored P04 storage and changed only those path strings to repo-relative values in tracked receipts. The final fourteen current process receipts use the same format.
- **Verification:** All raw copies and normalized JSON parsed, 504 final source hashes matched the committed files, and `mix verify.repo_hygiene` passed.
- **Committed in:** `3fd41495` and `db63a01e`.

**Total deviations:** 5 auto-fixed (3 Rule 1, 2 Rule 3). All were needed to keep the native-doc proof runnable, retire the helper without a remaining caller, preserve source evidence, or pass the required repository hygiene gate.

## Issues Encountered

- The first offline browser setup lacked cached Hex metadata for locked `sigra`; the existing local cache and package were copied into the isolated P04 `HEX_HOME`, after which browser runs succeeded without network fetches.
- An initial `mix verify.example_browser` invocation from the Example directory used an unavailable alias; the supported root alias was used thereafter. The first Task 2 browser run passed five cases and exposed the table-scroll assertion; the next passed six and exposed the evaluate-callback scope issue; after fixing both, the selected batch passed seven.
- An early Task 2 focused ExUnit run still expected the removed `Pending` story annotation; the assertion now checks the production `Loading` renderer, and the final focused run passed all 24 tests.
- The first git staging attempt was denied because `.git` is outside the sandbox writable roots. The authorized commits succeeded with `require_escalated`; no source was lost or reverted.
- The shell PATH did not expose `rm` during cache cleanup; the exact task-owned cache and TMPDIR paths were removed with `/bin/rm` after checking they were not symlinks.

## User Setup Required

None. No user action or UAT is required before the parent-owned review and phase acceptance.

## Next Phase Readiness

All fourteen current story owners now enforce the native-documentation/product-preview boundary, and final-source evidence is ready for the parent-owned independent review. Phase 260 can continue with individual component and variation granularity after the parent completes Phase 259 review and acceptance.

## Self-Check: PASSED

The summary, deferred-item note, and representative final-source receipts exist. All eight plan commits are ancestors of the recorded plan head, and the ledger reports eight commits from the recorded base.

---
*Phase: 259-separate-storybook-notes-from-product-previews*
*Completed: 2026-11-17*
