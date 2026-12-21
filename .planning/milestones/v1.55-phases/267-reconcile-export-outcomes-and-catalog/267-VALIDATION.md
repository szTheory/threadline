---
phase: "267"
slug: "reconcile-export-outcomes-and-catalog"
status: validated
nyquist_compliant: true
wave_0_complete: true
created: "2026-11-25"
---

# Phase 267 — Validation Strategy

> Per-phase validation contract for feedback sampling during execution.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | ExUnit and Node.js `node:test` via installed Node 26 `--experimental-strip-types` (the example's local `tsx` binary was absent) |
| **Config file** | Root `mix.exs`; `examples/threadline_phoenix/mix.exs`; `examples/threadline_phoenix/e2e/package.json` |
| **Quick run command** | `node --experimental-strip-types --test support/operator-route-evidence.test.ts` from `examples/threadline_phoenix/e2e`; plus the story-render owner when Storybook source changes |
| **Full suite command** | Focused Phase 267 owners only: source/catalog contract, Storybook story-render owner, and the mounted Export owner only if production-visible behavior changes |
| **Estimated runtime** | Not measured for this phase; record the first scoped invocation receipt before estimating |

---

## Sampling Rate

- **After every task commit:** Run the smallest changed owner for that task; run the Storybook renderer and source/catalog owners after catalog wiring is complete.
- **After every plan wave:** Run all affected Phase 267 owners listed below; include the mounted Export owner only when a production-visible claim changed.
- **Before `$gsd-verify-work`:** Re-run the exact final affected owners against the frozen implementation source.
- **Max feedback latency:** Measure on the first scoped run; no runtime estimate is established yet.

---

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Threat Ref | Secure Behavior | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|------------|-----------------|-----------|-------------------|-------------|--------|
| 267-01-01 | 01 | 1 | EXP-05 | — | Preserve host authorization; ready/unavailable/denied remain distinct | mounted | `MIX_ENV=test DB_HOST=127.0.0.1 DB_PORT=5433 MIX_TEST_PARTITION=26702 mix test test/threadline/operator_surface/live/export_status_live_test.exs` from repository root | ✅ | ✅ green (32 tests; rerun after review fixes 2026-11-26) |
| 267-01-02 | 01 | 1 | STORY-04, STORY-05 | — | Static stories use deterministic fixtures and current production renderers; no fake live controls | render | `MIX_ENV=test DB_HOST=127.0.0.1 DB_PORT=5433 MIX_TEST_PARTITION=26703 mix test test/threadline_phoenix_web/storybook_stories_test.exs` from `examples/threadline_phoenix` | ✅ | ✅ green (47 tests; rerun after review fixes 2026-11-26) |
| 267-01-03 | 01 | 1 | TRACE-02, VERIFY-02 | — | Literal required story paths remain independent of inventory and filesystem omissions | contract | `node --experimental-strip-types --test support/operator-route-evidence.test.ts` from `examples/threadline_phoenix/e2e` | ✅ | ✅ green (19 tests) |

*Status: ⬜ pending · ✅ green · ❌ red · ⚠️ flaky*

---

## Wave 0 Requirements

Existing ExUnit and Node.js test infrastructure covers all phase requirements. No Wave 0 setup or new test framework is needed. Before the first example Mix test, follow the repository's database preflight and use only the task-owned PostgreSQL service on port 5433; do not probe port 5432.

---

## Manual-Only Verifications

| Behavior | Requirement | Why Manual | Test Instructions |
|----------|-------------|------------|-------------------|
| None for acceptance. | All five | Story rendering, traceability, omission controls, and affected mounted behavior have automated owners. A live Storybook design-feedback handoff at milestone close is non-blocking design steering, not a manual behavior gate. | Keep the preview owned by this checkout on port 4100; share the direct component and flow routes at milestone close. |

---

## Validation Sign-Off

- [x] All tasks have an existing automated owner; production-visible mounted proof is conditional on the changed behavior.
- [x] Sampling continuity is scoped to the owner affected by each task; final wave proof covers all changed owners.
- [x] Wave 0 is unnecessary because all owner files and infrastructure already exist.
- [x] No watch-mode flags.
- [x] `nyquist_compliant: true` set in frontmatter after implementation evidence is recorded.

**Approval:** approved 2026-11-26; the mounted Export owner (32 tests) and full Storybook owner (47 tests) passed after review fixes. The independent source/catalog owner (19 tests) remains current because its source and inventory inputs did not change.

## Validation Audit 2026-11-26

| Metric | Count |
|---|---|
| Gaps found | 0 |
| Resolved | 0 |
| Escalated | 0 |

## Review-fix verification 2026-11-26

- The mounted Export owner passed 32 tests after duplicate loading/read-error summaries were removed. The dedicated loading/error branches, refresh action, active mounted download, and Timeline/Evidence context guidance remain covered.
- The complete Storybook rendering owner passed 47 tests after component-story links were made inert, the denied screen was switched to the selected Storybook theme, and catalog labels were changed to sentence case.
- The 19-test source/catalog owner was not rerun because its required paths and inventory references did not change.
- `mix format --check-formatted` passed for all changed Elixir files in both owning projects; `git diff --check` passed.
