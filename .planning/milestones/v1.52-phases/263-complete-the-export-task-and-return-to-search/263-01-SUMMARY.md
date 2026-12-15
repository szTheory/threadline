---
phase: 263-complete-the-export-task-and-return-to-search
plan: "01"
status: complete
completed: 2026-11-19
requirements-completed: [FLOW-01, A11Y-01]
one-liner: "Verified the scoped export task from committed Timeline filters through protected download and exact return with accessible states."
---

# Phase 263 Summary: Complete the Export Task and Return to Search

**Status:** Complete — 2026-11-19  
**Plan:** 263-01  
**Tasks:** 2  
**Requirements:** FLOW-01, A11Y-01

## Outcome

- The mounted Timeline export flow now asserts the row-level `Ready to download` status next to its permitted action, the protected attachment response, and return to the exact committed `table` and `correlation_id` filters.
- The seeded expired output is explicitly `Export expired`, and the unavailable group has no download action. The support-user denial case confirms administrator guidance and no queue/download controls; invalid source context remains a separate alert.
- The existing accessibility owner now traverses by keyboard to the queue, download, and return actions and checks visible, unobscured focus. The theme/viewport owner checks explicit Light and Dark modes at 320px and 1280px, plus 375px and 768px, and retains the root-overflow and long-filter assertions.
- Added the existing support-denial and end-to-end return scenarios as separate proof references in the same canonical journey inventory. No second registry was created.

## Changed Files

- `examples/threadline_phoenix/e2e/tests/operator-route-states.spec.ts`
- `examples/threadline_phoenix/e2e/tests/operator-accessibility.spec.ts`
- `examples/threadline_phoenix/e2e/support/operator-journey-inventory.json`
- `.planning/phases/263-complete-the-export-task-and-return-to-search/263-CONTEXT.md`
- `.planning/phases/263-complete-the-export-task-and-return-to-search/263-UI-SPEC.md`
- `.planning/phases/263-complete-the-export-task-and-return-to-search/263-01-PLAN.md`
- `.planning/phases/263-complete-the-export-task-and-return-to-search/263-01-SUMMARY.md`

`operator-features.spec.ts` was updated in Phase 262 to match the denied-state copy; Phase 263 ran its existing support-user scenario as the denial proof owner.

## Verification

Final focused Playwright receipts, all with retries disabled and no skips:

- Desktop route lane: **3 passed** — support denial, seeded outcomes/invalid context, and Timeline → protected download → exact filter return. Fresh partition 26304, browser port 4200.
- Desktop accessibility lane: **2 passed** — queue/download state and keyboard focus, plus theme/viewport/reconnect. Fresh partition 26305, browser port 4201.
- Light-system accessibility lane: **1 passed**. Fresh partition 26306, browser port 4202.
- The runner's Node unit suite passed **41/41** in each invocation. The direct route/inventory contract passed **18/18** after the final proof-reference update.
- Changed Elixir files pass `mix format --check-formatted`; inventory JSON parsing and `git diff --check` pass.

Initial failures were preserved and diagnosed before retesting: Playwright's status-role name filter did not match visible live-region text, so assertions now match the text and separately assert `role="status"`; the queue-focus assertion ran before LiveView enabled the button, so it now waits for enabled state and then uses keyboard traversal. The corrected fresh-partition runs passed. An initial light-project list omitted `THREADLINE_E2E_THEME=system`; the corrected discovery-only list selected exactly one light test before execution.

Each browser runner used `DB_HOST=127.0.0.1 DB_PORT=5433`, a fresh test partition, an isolated app port, and no `CI` flag. Port 4100 Storybook remained running, and the existing database service remained on 5433. No command used or probed port 5432. The existing `idna` and `plug` advisories were reported by dependency resolution; no dependency or lockfile changes were made.

The browser tests prove mounted behavior and responsive/focus contracts. Playwright generated its automatic failure artifacts on the initial failed attempts; they were not used as the visual review surface. The live Storybook route checks from Phase 262 remain HTTP route evidence, not a screenshot-based visual claim.

During final goal verification, the verifier found that the original end-to-end locator could select an older ready job that shared the same correlation value. The assertion now scopes the row by both the committed `ticket_replies` table and correlation value, confirms exactly one row, and gets both the protected download and source-return actions from that row. The final selected case passed on fresh partition 26309 at app port 4204: 1 passed, 0 skipped, retries=0; the runner Node helper passed 41/41. The preceding attempt on partition 26307 stopped before browser execution because the sandbox blocked Chromium launch. Partition 26308 reached the test and exposed a seeded row sharing the correlation value; that evidence led to adding the table discriminator. These receipts supersede the earlier flow assertion for this final source version; the other route/accessibility receipts remain valid because their source did not change.

## Limitations and Disposition

- The seeded mounted queue has expired output but no completed job with a missing file. The exact `Download unavailable` missing-file state is covered by Phase 262's production-renderer tests, component story, and static copy contract; no test fixture was added to the mounted demo seed.
- No new product behavior, route/API, dependency, CI lane, screenshot matrix, real zoom, native clipboard, push, publication, or release was added.
- No task commit was created; unrelated dirty work in the shared phase checkout remains preserved.

