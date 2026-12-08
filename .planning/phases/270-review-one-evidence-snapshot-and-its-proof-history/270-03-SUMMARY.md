---
phase: 270-review-one-evidence-snapshot-and-its-proof-history
plan: "03"
subsystem: operator-evidence
tags: [evidence, keyboard, playwright]
dependency-graph:
  requires: [270-02]
  provides: [bounded-mounted-evidence-keyboard-test-unverified]
  affects: [operator-route-states]
tech-stack:
  added: []
  patterns: [single-filtered-zero-retry-playwright-test]
key-files:
  created: [.planning/phases/270-review-one-evidence-snapshot-and-its-proof-history/270-03-BROWSER-RECEIPT.md]
  modified: [examples/threadline_phoenix/e2e/tests/operator-route-states.spec.ts]
decisions:
  - No browser retry after the only authorized invocation failed before the test body.
metrics:
  duration: "not fully measured; execution resumed from earlier preflight work"
  completed: 2026-12-07
status: blocked
actuals:
  tokens: 3963
  tasks: 0
  commits: 1
plan_head_before: 68fbc728019040433b9a6961fb31216b2c810838
plan_head_after: 2b3a96992124a3941eff48a7659aaf76eb72812a
---

# Phase 270 Plan 03: Mounted Evidence Keyboard Proof Summary

The Evidence-only keyboard/responsive regression was added and committed, but its one authorized Playwright invocation could not start Chromium. The plan remains blocked because the test body never ran.

## Work Completed

- Added the exact-title test `Evidence review stays keyboard-operable at 320 CSS pixels in both themes` and admitted it through the existing Evidence test gate.
- The test source confines navigation to Evidence, selects light and dark through the mounted theme control, and checks keyboard focus, exact subject/reference/mode parameters, and long-reference reflow. It does not call the evidence seeder or reset helper.
- The test-only commit is `2b3a9699`; its committed diff is exactly 77 additions in the browser spec. Pre-existing dirty changes in that same file remain unstaged and preserved.
- The TypeScript owner parsed through the already-installed esbuild transformer, and `git diff --check` passed.

## Browser Proof and Limits

The one direct, grep-filtered Playwright invocation used the desktop Chromium project and `--retries=0`. Playwright discovered one test, but Chromium failed during launch at `0ms` with a macOS Mach rendezvous permission error and `SIGTRAP`. The target body was not entered. No route navigation, keyboard focus, theme, reference preservation, or narrow reflow behavior was verified. See [270-03-BROWSER-RECEIPT.md](270-03-BROWSER-RECEIPT.md). The allowance is consumed; this plan did not retry.

The browser run's raw stdout and error-context remain in the task-local temporary evidence directory. They are kept outside tracked files because the raw output contains machine-local paths.

## TDD Gate Compliance

- RED evidence: not established. Chromium failed before the named test body executed, so this is not an intentional assertion failure and no `RED_EVIDENCE_OK` result is claimed.
- GREEN evidence: not established. The browser allowance was consumed, and no retry was run.
- Refactor: none.
- The test-only source commit is retained as unverified work; it does not satisfy the plan's mounted proof criterion.

## Preview and Resource Cleanup

- The PhoenixStorybook preview remains available at `http://127.0.0.1:4100/dev/storybook`, bound only to loopback. A plain HTTP GET followed the route redirect and returned `200`.
- The app used the existing `threadline_phoenix_dev` database through client port `5433`. No database reset, seed, or migration was run. Startup logged the known export-cleanup update; the cleanup table was not queried.
- The Playwright runner exited, and Chromium's failed launch process exited with `SIGTRAP`. The approved preview is the only task-owned process intentionally left running.
- The phase-created `examples/threadline_phoenix/e2e/node_modules` directory and preflight scratch were removed. E2E package manifests are unchanged.

## Deferred Issues

- Mounted behavior remains unverified because the browser could not launch. A future attempt requires a separately authorized browser window after the macOS Mach rendezvous permission issue is resolved.
- The best-effort `.planning/WINDOWS.md` append was rejected because existing ledger entry 70 has the unsupported kind `test-run`. That unrelated ledger entry was left untouched; this unrun verification is recorded in the phase deferred list.
- An initial preview-start command stopped before server startup because this Elixir version does not implement `Application.update_env/3`. The loopback override was changed to use `Application.get_env/3` and `Application.put_env/3`; the preview then started and passed the HTTP readiness check. No project source was changed for this adjustment.

## Deviations from Plan

The plan's one browser invocation failed before test execution. The source contract and formatting checks passed, but a separate RED run or retry was not attempted because both would violate the explicit one-invocation limit. Plan 03 remains blocked rather than being reported as verified.

## Self-Check: PASSED

- Summary and browser receipt exist at the expected phase paths.
- Test-only commit `2b3a9699` exists in the current history and contains only the 77-line Evidence addition.
- The browser receipt records the pre-body launch failure and the consumed no-retry allowance.
