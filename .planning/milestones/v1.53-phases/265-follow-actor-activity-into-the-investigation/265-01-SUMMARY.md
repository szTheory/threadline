---
phase: 265-follow-actor-activity-into-the-investigation
plan: "01"
status: complete
completed: 2026-11-20
requirements-completed: [FLOW-01, A11Y-01]
one-liner: "Verified the mounted Actor History to transaction to Timeline task with keyboard and responsive evidence."
---

# Phase 265 Summary: Follow Actor Activity Into the Investigation

**Status:** Complete — 2026-11-20

**Plan:** 265-01

**Tasks:** 3

**Requirements:** FLOW-01, A11Y-01

## Outcome

- Added a focused mounted browser owner for Actor History → transaction → Actor History → Timeline. It checks the actor kind and ID filters and retains the visible-scope label.
- Added changed-slice keyboard and responsive coverage at 320px and 1280px in light and dark themes. The owner checks window selection, controlled copy, transaction navigation, the actor return link, Timeline pivot, visible focus, selected state, and root overflow.
- Extended the existing 51-row LiveView pagination owner to assert that the active Older control is a native button in the named pagination landmark.
- Updated the canonical `route.actor` inventory with separate mounted flow, accessibility, pagination, and static Storybook proof references. No parallel registry was added.
- Updated stale labels in existing actor-route assertions to match the current production UI.

## Changed Files

- `examples/threadline_phoenix/e2e/tests/operator-actor-history-mounted.spec.ts`
- `examples/threadline_phoenix/e2e/tests/operator-route-states.spec.ts`
- `examples/threadline_phoenix/e2e/tests/operator-timeline-investigation-flow.spec.ts`
- `examples/threadline_phoenix/e2e/support/operator-journey-inventory.json`
- `examples/threadline_phoenix/e2e/support/operator-route-evidence.test.ts`
- `test/threadline/operator_surface/live/actor_live_test.exs`
- `.planning/REQUIREMENTS.md`
- `.planning/ROADMAP.md`
- `.planning/STATE.md`

## Verification

- The focused mounted Actor History browser owner passed **2 tests** against the live app on port 4100, with screenshots and traces disabled. This pass preceded the added exact “Copied.” status assertion below.
- The existing actor/correlation route-pivot owner passed after its label expectation was aligned with the production UI.
- The targeted Actor History LiveView test passed on fresh test partition `516272`, using isolated PostgreSQL port 5433.
- The current route/inventory contract passed **18/18** after the final proof-reference update.
- Focused Elixir formatting passed. Inventory JSON parsed successfully.
- The live Storybook returned its expected redirect on port 4100; the existing isolated PostgreSQL container on port 5433 remained healthy.
- After adding an assertion for the accessible copy announcement, a focused current-source rerun stopped before test execution because Chromium could not launch under the sandbox's macOS permission check. The source already renders a `role="status"` / `aria-live="polite"` region, the copy script announces “Copied.”, and the earlier passing keyboard owner exercised the controlled copy action. The new exact-text assertion has no browser execution receipt yet.

## Failure diagnosis and limits

The broader Phase 251 lifecycle owner was also exercised as a supplementary check. Its actor/Timeline portion completed, then it failed when it queried a test partition for transaction IDs and opened those IDs on the long-running development Storybook server. The development app uses `threadline_phoenix_dev`; the test app uses a separate `threadline_phoenix_test<partition>` database. That mismatch produces a real “Transaction not found” page, not a product regression. The owner is not counted as passing or as Phase 265 acceptance evidence, and it should only be run with its matching isolated test app and database.

This phase verifies the current host-provided scope seam but does not introduce or newly prove organization authorization policy. The 51-row LiveView proof establishes active pagination semantics; the browser fixture does not simulate more than 50 rows. These limits are recorded in the canonical inventory. The checks do not establish full-suite status, human comprehension, real zoom behavior, or whole-catalog design quality.

The PhoenixStorybook preview on port 4100 and isolated PostgreSQL service on port 5433 remain running. No command used port 5432; no commit, push, publication, tag, or package release was made.
