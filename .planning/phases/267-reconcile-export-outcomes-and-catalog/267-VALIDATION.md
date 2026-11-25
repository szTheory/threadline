---
phase: "267"
slug: "reconcile-export-outcomes-and-catalog"
status: draft
nyquist_compliant: false
wave_0_complete: false
created: "2026-11-25"
---

# Phase 267 — Validation Strategy

> Per-phase validation contract for feedback sampling during execution.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | ExUnit and Node.js `node:test` via `tsx` |
| **Config file** | Root `mix.exs`; `examples/threadline_phoenix/mix.exs`; `examples/threadline_phoenix/e2e/package.json` |
| **Quick run command** | `npm exec -- tsx --test support/operator-route-evidence.test.ts` from `examples/threadline_phoenix/e2e`; plus the story-render owner when Storybook source changes |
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
| 267-01-01 | 01 | 1 | EXP-05 | — | Preserve host authorization; ready/unavailable/denied remain distinct | mounted | `mix test test/threadline/operator_surface/live/export_status_live_test.exs` from repository root when production-visible output changes | ✅ | ⬜ pending |
| 267-01-02 | 01 | 1 | STORY-04, STORY-05 | — | Static stories use deterministic fixtures and current production renderers; no fake live controls | render | `mix test test/threadline_phoenix_web/storybook_stories_test.exs` from `examples/threadline_phoenix` | ✅ | ⬜ pending |
| 267-01-03 | 01 | 1 | TRACE-02, VERIFY-02 | — | Literal required story paths remain independent of inventory and filesystem omissions | contract | `npm exec -- tsx --test support/operator-route-evidence.test.ts` from `examples/threadline_phoenix/e2e` | ✅ | ⬜ pending |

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
- [ ] `nyquist_compliant: true` set in frontmatter after implementation evidence is recorded.

**Approval:** pending implementation and fresh owner receipts
