---
phase: "263"
slug: complete-the-export-task-and-return-to-search
status: validated
nyquist_compliant: true
wave_0_complete: true
created: "2026-11-19"
---

# Phase 263 — Validation Strategy

> Reconstructed from the executed Phase 263 plan, current mounted owners, journey inventory, and passing receipts recorded in `263-01-SUMMARY.md`.

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | Playwright mounted browser owners and Node `node:test` route/inventory contract |
| **Config file** | `examples/threadline_phoenix/e2e/playwright.config.ts`; browser verification aliases are defined in root `mix.exs` |
| **Quick run command** | Use the Phase 263 selected-case commands in `263-01-PLAN.md` with fresh numeric `MIX_TEST_PARTITION`, isolated app ports, and `DB_HOST=127.0.0.1 DB_PORT=5433` |
| **Coupled inventory owner** | `(cd examples/threadline_phoenix/e2e && ./node_modules/.bin/tsx --test support/operator-route-evidence.test.ts)` |
| **Full suite command** | None; this phase used affected browser owners only |
| **Estimated runtime** | Not captured; each run also passed the runner's 41-case Node helper suite |

## Sampling Rate

- Run the selected route and accessibility cases after changes to their assertions or export behavior.
- Keep the canonical route/inventory contract paired with changes to proof references.
- Preserve mounted owners for route, authorization, query return, protected download, keyboard focus, theme, viewport, and overflow claims.
- Keep the Storybook app on port 4100 and explicit database access on port 5433; never use PostgreSQL port 5432.

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Threat Ref | Secure Behavior | Test Type | Automated Command / Receipt | File Exists | Status |
|---------|------|------|-------------|------------|-----------------|-----------|-----------------------------|-------------|--------|
| 263-01-01 | 01 | 1 | FLOW-01 | — | Denied, unavailable, invalid-context, and ready outcomes keep distinct permitted actions | browser integration | `mix verify.example_browser --project=desktop-chromium` selected route cases; final partition 26304: 3 passed, 0 skipped, retries=0; ports 4200/5433. Support denial, seeded outcomes, protected attachment, and exact filter return are separately mapped in the existing inventory. | ✅ `operator-route-states.spec.ts`, `operator-features.spec.ts` | ✅ green |
| 263-01-02 | 01 | 1 | A11Y-01 | — | Status remains textual; actions are keyboard reachable with visible focus and no root overflow | browser accessibility | Desktop partition 26305: 2 passed, 0 skipped, retries=0. Light-system partition 26306: 1 passed, 0 skipped, retries=0. Both use ports 4201/4202 and DB port 5433; explicit Light/Dark and 320/1280 widths were covered. | ✅ `operator-accessibility.spec.ts` | ✅ green |
| 263-01-02 | 01 | 1 | A11Y-01, FLOW-01 | — | Current source and proof references resolve through the sole journey inventory | source contract | `tsx --test support/operator-route-evidence.test.ts`: 18 passed, 0 failed after the final proof-reference update. The browser runner's Node helper suite passed 41/41 per invocation. | ✅ `operator-journey-inventory.json` | ✅ green |

### Goal-verification follow-up

The verifier identified that the earlier route receipt could select an old ready job sharing the correlation value. The test now scopes the row using both the committed table (`ticket_replies`) and correlation filter, asserts one match, and obtains the download and return links from that row. The final focused run passed on fresh partition 26309 and app port 4204: 1 passed, 0 skipped, retries=0; Node helper 41/41. Partition 26307 failed before browser execution because Chromium launch was blocked by the sandbox. Partition 26308 ran and correctly exposed the ambiguous correlation-only match. Neither failed attempt is counted as a pass.

## Wave 0 Requirements

Existing Playwright, Node, ExUnit, and Mix verification infrastructure covers both phase requirements. No test files or infrastructure were missing, so no tests were added or rerun during this retroactive audit.

## Manual-Only Verifications

All Phase 263 requirements have automated mounted-browser or source-contract verification. The test receipts establish the specified route, keyboard, theme, viewport, and overflow behavior; they do not claim a visual screenshot audit or human comprehension study.

## Validation Sign-Off

- [x] All tasks have automated verification.
- [x] Sampling continuity: both tasks have existing affected owners and recorded passing receipts.
- [x] Wave 0 covers all missing references; no infrastructure gap was found.
- [x] No watch-mode flags; the recorded browser runs had retries disabled.
- [x] `nyquist_compliant: true` set in frontmatter.

**Approval:** approved 2026-11-19
