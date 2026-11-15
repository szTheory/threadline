---
phase: "255"
slug: "storybook-the-core-investigation"
status: draft
nyquist_compliant: false
wave_0_complete: false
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
| **Quick run command** | `mix verify.format`; then `cd examples/threadline_phoenix && DB_HOST=127.0.0.1 DB_PORT=<owned-port> MIX_TEST_PARTITION=threadline255 mix test test/threadline_phoenix_web/storybook_stories_test.exs` |
| **Full suite command** | `cd examples/threadline_phoenix && DB_HOST=127.0.0.1 DB_PORT=<owned-port> MIX_TEST_PARTITION=threadline255 mix precommit` — run once after all example code changes, using the prepared dependencies and a task-owned PostgreSQL instance (15+). Do not duplicate with `mix verify.example`. |
| **Estimated runtime** | Targeted checks expected under 60 seconds warm; unmeasured. The nested `precommit` and selected browser case are longer and run only after cheap checks pass. |

The selected browser check uses only the exact `operator-storybook.spec.ts` breakpoint declaration, `--project=desktop-chromium`, `--retries=0`, a unique `MIX_TEST_PARTITION=threadline255storybook`, and an owned loopback `DB_HOST`/`DB_PORT`. First list the exact declaration with identical selectors (`--list`) and confirm a nonzero count before execution. Do not use the default/full browser lane or local `mix ci.all`.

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
| 255-01-01 | 01 | 1 | STORY-01, STORY-03 | T-255-01 | Ordinary fictional fixture only; no internal-note text/canary, DB read, or interactive event | ExUnit contract | `cd examples/threadline_phoenix && DB_HOST=127.0.0.1 DB_PORT=<owned-port> MIX_TEST_PARTITION=threadline255 mix test test/threadline_phoenix_web/storybook_stories_test.exs` | ✅ existing | ⬜ pending |
| 255-01-02 | 01 | 1 | STORY-03 | T-255-01 | Story wrapper remains isolated from the production shell; no production-shell reset unless the rendered check proves it necessary | Playwright geometry | `DB_HOST=127.0.0.1 DB_PORT=<owned-port> MIX_TEST_PARTITION=threadline255storybook mix verify.example_browser operator-storybook.spec.ts --grep "Acme #4521 transaction preview uses full Storybook content width at the shell breakpoint" --project=desktop-chromium --retries=0` | ✅ existing file | ⬜ pending |

Inventory consistency is checked by the same ExUnit owner test and a focused `jq -e` assertion against `resource.storybook`, `route.transaction`, `job.acme-4521-investigation`, and `scenario.acme-4521-investigation` in `e2e/support/operator-journey-inventory.json`.

---

## Wave 0 Requirements

Existing infrastructure covers all phase requirements. No new test framework, dependency, CI job, or Wave 0 test scaffold is required.

---

## Manual-Only Verifications

All Phase 255 facts have automated source, rendered-component, inventory, or selected browser checks. The maintainer's planned whole-milestone UI review is a steering and feedback loop after Phase 256, not a manual verification gate.

---

## Validation Sign-Off

- [ ] All tasks have `<automated>` verify or Wave 0 dependencies
- [ ] Sampling continuity: no 3 consecutive tasks without automated verify
- [ ] Wave 0 covers all MISSING references
- [ ] No watch-mode flags
- [ ] Feedback latency < 60s for focused checks
- [ ] `nyquist_compliant: true` set in frontmatter after verification

**Approval:** pending
