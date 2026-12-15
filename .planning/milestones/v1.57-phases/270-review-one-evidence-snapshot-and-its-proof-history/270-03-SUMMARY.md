---
phase: 270-review-one-evidence-snapshot-and-its-proof-history
plan: "03"
subsystem: operator-evidence
tags: [evidence, keyboard, playwright]
dependency-graph:
  requires: [270-02]
  provides: [mounted-evidence-keyboard-and-responsive-proof]
  affects: [operator-route-states]
tech-stack:
  added: []
  patterns: [single-filtered-zero-retry-playwright-test]
key-files:
  created: []
  modified: [.planning/phases/270-review-one-evidence-snapshot-and-its-proof-history/270-03-BROWSER-RECEIPT.md, examples/threadline_phoenix/e2e/tests/operator-route-states.spec.ts]
requirements-completed: [EVID-03, EVID-06]
decisions:
  - Keep the browser test focused on Evidence and preserve exact selected-reference assertions.
  - Use one explicitly authorized synthetic development snapshot and minimal auth fixture; do not run the full demo seed or retention purge.
  - Preserve zero-retry behavior and the per-authorization run limit.
metrics:
  duration: "not fully measured; execution resumed from prior phase work"
  completed: 2026-12-08
  tasks: 1
  commits: 1
plan_head_before: 68fbc728019040433b9a6961fb31216b2c810838
plan_head_after: 2b3a96992124a3941eff48a7659aaf76eb72812a
status: complete
---

# Phase 270 Plan 03: Mounted Evidence Keyboard Proof Summary

The Evidence-only browser owner now passes against the mounted app with the authorized local auth and snapshot fixtures. It verifies keyboard navigation, visible focus, exact-reference return, both themes, and 320px reflow.

## Work Completed

- Added the exact-title test `Evidence review stays keyboard-operable at 320 CSS pixels in both themes` and admitted it through the existing Evidence test gate.
- The test selects dark and light through the mounted theme control, reaches both navigation links with the keyboard, checks visible focus, asserts exact subject/reference/mode parameters, and checks long-reference reflow.
- It does not call an Evidence seed/reset helper. The test-only source change remains the scoped 77-line commit `2b3a9699`; pre-existing dirty changes in the same file remain untouched.
- Added one confirmed demo admin and one synthetic append-only Evidence snapshot through the application APIs, after explicit authorization. Normal login created one workspace membership, agent, and session. These local development records remain by authorization.

## Browser Proof

The final authorized invocation ran the exact grep-selected test with `--project=desktop-chromium` and `--retries=0`. Playwright discovered and ran one test; it passed in 2.3 seconds. Both themes passed at 320 CSS pixels, including keyboard activation, visible focus, exact subject/reference/mode retention through history and latest, full-reference disclosure, and no horizontal overflow. See [270-03-BROWSER-RECEIPT.md](270-03-BROWSER-RECEIPT.md) for the command and all prior attempt outcomes.

Earlier authorized attempts recorded environment setup failures: Chromium first failed to start under the restricted sandbox, then the test could not log in because the demo admin was missing. Those outcomes were not Evidence assertion failures. No browser run beyond the approved windows was used, and no automatic retries occurred.

## TDD Gate Compliance

- The browser test source was added and committed in the implementation pass. Earlier attempted invocations did not produce a valid product red: one failed at Chromium startup and one stopped at login.
- **GREEN:** The final selected owner passed 1/1 after the authorized local fixtures were present.
- No product-code change was needed after the browser reached the Evidence route.

## Environment and Resource Cleanup

- The preview remains ready at `http://127.0.0.1:4100/dev/storybook`, bound to loopback and connected to the existing development database over host port `5433`.
- No reset, full demo seed, purge, or migration was run. The one Evidence row is synthetic and demonstrates the recorded snapshot presentation; it is not evidence that a real retention purge occurred. The UI's claim boundary remains explicit.
- The Playwright runner/browser exited. The E2E `node_modules` directory and task-local npm cache were removed; package files remain unchanged. The preview is the only task-owned process intentionally left running.

## Verification

- **Passed:** Named Evidence keyboard/theme/320px Playwright owner — 1 test, 0 failures, 0 retries.
- **Passed:** Read-only post-run checks confirmed the single authorized account, exact Evidence snapshot, and normal login's workspace/session records.
- **Preserved:** The prior focused LiveView, Storybook render, inventory, source-contract, and review receipts remain attributed in Plans 01–02 and the phase verification report.
- **Not claimed:** Full browser suite, full application suite, hosted CI, production behavior, or completion of an actual retention purge.

## Deferred Issues

- Existing broad Storybook/source-owner failures and the stale WALK-04-02 wording remain outside this plan; they are documented in `deferred-items.md`.
- No unresolved requirement remains for Plan 03. The phase is ready for milestone audit and closeout.

---
*Phase: 270-review-one-evidence-snapshot-and-its-proof-history*
*Completed: 2026-12-08*
