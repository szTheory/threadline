---
phase: "255"
slug: "storybook-the-core-investigation"
status: validated
nyquist_compliant: true
wave_0_complete: true
created: "2026-11-15"
---

# Phase 255 — Validation Strategy

> Validate the static Storybook excerpt and its inventory linkage with focused checks before the selected browser geometry check. Keep the consumed full-root and default-browser stops intact.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | ExUnit and Playwright (Chromium) |
| **Config file** | `examples/threadline_phoenix/mix.exs`, `examples/threadline_phoenix/config/test.exs`, `examples/threadline_phoenix/e2e/playwright.config.ts` |
| **Quick run command** | `mix verify.format`; then `cd examples/threadline_phoenix && DB_HOST=127.0.0.1 DB_PORT=$THREADLINE_OWNED_DB_PORT MIX_TEST_PARTITION=threadline255 mix test test/threadline_phoenix_web/storybook_stories_test.exs` |
| **Full suite command** | `cd examples/threadline_phoenix && DB_HOST=127.0.0.1 DB_PORT=$THREADLINE_OWNED_DB_PORT MIX_TEST_PARTITION=255 mix precommit` — run once after all example code changes, using the prepared dependencies and a task-owned PostgreSQL instance (15+). The numeric partition suffix is required by Incident Replay's disposable-database guard. Do not duplicate with `mix verify.example`. |
| **Estimated runtime** | Targeted checks expected under 60 seconds warm; unmeasured. The nested `precommit` and selected browser case are longer and run only after cheap checks pass. |

List the exact `operator-storybook.spec.ts` breakpoint declaration with the already-installed `examples/threadline_phoenix/e2e/node_modules/.bin/playwright` binary, using `--project=desktop-chromium`, `--retries=0`, and `--list`; this selection check must not launch the application, reset a database, or reinstall packages. Execute the one selected case through the existing `mix verify.example_browser` runner with the same file/title/project/retry selectors, a unique `MIX_TEST_PARTITION=threadline255storybook`, and an owned loopback `DB_HOST`/`DB_PORT`. That runner performs its documented locked setup (`mix deps.get`, `npm ci`, Chromium install), migrates and resets only the owned example database, and runs the selected case. Do not change package manifests or locks, add or upgrade packages, use the default/full browser lane, or run local `mix ci.all`.

---

## Sampling Rate

- **After every task commit:** Run `mix verify.format` and the targeted `storybook_stories_test.exs` owner check with the owned database variables above.
- **After the plan wave:** Run example `mix precommit` once after the last source edit, then the single selected Chromium layout check.
- **Before `$gsd-verify-work`:** Targeted Storybook contract, inventory consistency, selected browser check, and the example `precommit` must be green.
- **Max feedback latency:** Under 60 seconds for warm focused source and ExUnit checks; browser setup is separately recorded and follows only after those checks pass.

---

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Threat Ref | Secure Behavior | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|------------|-----------------|-----------|-------------------|-------------|--------|
| 255-01-01 | 01 | 1 | STORY-01, STORY-03 | T-255-01 | Ordinary fictional fixture only; no internal-note text/canary, DB read, or interactive event | ExUnit contract | `cd examples/threadline_phoenix && DB_HOST=127.0.0.1 DB_PORT=$THREADLINE_OWNED_DB_PORT MIX_TEST_PARTITION=threadline255 mix test test/threadline_phoenix_web/storybook_stories_test.exs` | ✅ existing | ✅ pass — 14 focused tests; final nested precommit 152/0 |
| 255-01-02 | 01 | 1 | STORY-03 | T-255-01 | Story wrapper remains isolated from the production shell; no production-shell reset unless the rendered check proves it necessary | Playwright geometry | List: `cd examples/threadline_phoenix/e2e && node_modules/.bin/playwright test --list operator-storybook.spec.ts --grep "Acme #4521 transaction preview uses full Storybook content width at the shell breakpoint" --project=desktop-chromium --retries=0`; execute the same selected case through `mix verify.example_browser` with the owned DB environment above | ✅ existing file | ✅ pass — one baseline measurement and one final-source check |

Inventory consistency is checked by the same ExUnit owner test and a focused `jq -e` assertion against `resource.storybook`, `route.transaction`, `job.acme-4521-investigation`, and `scenario.acme-4521-investigation` in `e2e/support/operator-journey-inventory.json`.

## Execution Evidence

- Toolchain: Elixir/Mix 1.17.3, OTP 27.3.4.15, Node 22.14.0, npm 10.9.2, and task-owned loopback PostgreSQL 15.17 on `127.0.0.1:60027`. The browser runner used locked Playwright 1.60.0 / Chromium 148.0.7778.96 with project-local caches. The isolated cluster was stopped after verification; `workflow.use_worktrees` was restored to `true`.
- Task 1: `mix verify.format` passed; focused `storybook_stories_test.exs` passed 14 tests; the inventory `jq -e` assertion passed. The task was committed in `8970466c` (TDD contract) and `0fd33d60` (fixture, story, inventory and tests).
- Geometry selection: the direct installed-binary `--list` selected exactly one desktop-Chromium case before baseline and again after the CSS correction. The baseline measured 767px as 735/735px root/container, 768px as 488/240px, and 769px as 489/241px. At the shell breakpoint, the inherited live-shell grid reserved a 232px navigation track that the static preview does not have. A preview-attribute-scoped one-column override corrected only that wrapper and its direct preview child. Final measurements were 735/735px, 488/488px and 489/489px, with content contained at all widths. The existing production-shell grid declarations were not changed.
- Final source checks: `mix verify.format` passed, focused Storybook ExUnit passed 14 tests, the post-change list selected exactly one case, and the selected runner passed 41 Node unit tests plus the one geometry case with `--retries=0`. The Storybook suite includes deterministic data, rendered HTML, redaction and inventory-link contracts; it does not establish mounted route behavior or general responsive/accessibility acceptance.
- Nested example `mix precommit` was first run once with the initially documented named partition `threadline255`; 4 `IncidentReplaySmokeTest` child commands failed because `IncidentReplaySafety` only permits `threadline_phoenix_test` or a numeric suffix. Per the existing safety contract, the validation command now uses unique numeric partition `255`. The corrected nested `mix precommit` completed with exit 0: 152 tests, 0 failures. The initial receipt remains retained. Startup connection and cleanup errors occurred while the new test database was being created; `test_helper.exs` then creates it, migrates it, and restarts `:threadline`/`CleanupTask` against the migrated schema. The final suite passed, so those messages were transient bootstrap output, not a residual failure.
- Runner receipts, including setup failures before Playwright, are retained under ignored `examples/threadline_phoenix/tmp/phase-255/`. Four earlier invocations did not reach Playwright: (1) process-owner inspection was denied by the sandbox; (2) a temporary path inside the checkout caused one Node path-containment unit test to fail; (3) a later invocation again lacked escalation for the runner's ownership guard; and (4) an unsupported `--screenshot=off` option stopped the CLI after all 41 Node tests passed. The exact selected baseline and final-source invocations then ran successfully as described above. The failing baseline caused Playwright's configured failure screenshot/trace artifacts to be retained automatically; no manual screenshot, real zoom, native clipboard, foreground UI, or default browser lane was used.
- Package manifests and locks were unchanged. The plan-level baseline failure and final passing geometry proof are retained separately; no source edit occurred between the final list and passing final-source run.

---

## Wave 0 Requirements

Existing infrastructure covers all phase requirements. No new test framework, dependency, CI job, or Wave 0 test scaffold is required.

---

## Manual-Only Verifications

All Phase 255 facts have automated source, rendered-component, inventory, or selected browser checks. The maintainer's planned whole-milestone UI review is a steering and feedback loop after Phase 256, not a manual verification gate.

---

## Validation Sign-Off

- [x] All tasks have `<automated>` verify or Wave 0 dependencies
- [x] Sampling continuity: no 3 consecutive tasks without automated verify
- [x] Wave 0 covers all MISSING references
- [x] No watch-mode flags
- [x] Feedback latency < 60s for focused checks
- [x] `nyquist_compliant: true` set in frontmatter after verification

**Approval:** Automated validation complete; comprehensive mounted and four backstop truths remain assigned to Phase 256.

## Validation Audit 2026-11-15

| Metric | Count |
|---|---|
| Gaps found | 0 |
| Resolved | 0 |
| Escalated | 0 |
