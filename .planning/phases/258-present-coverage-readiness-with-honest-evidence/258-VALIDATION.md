---
phase: "258"
slug: "present-coverage-readiness-with-honest-evidence"
status: draft
nyquist_compliant: false
wave_0_complete: false
created: "2026-11-16"
---

# Phase 258 — Validation Strategy

> Drafted from current source owners and Phase 258 research. This is a planning artifact; no app, browser, test, or CI command was run while preparing it. Reconcile task IDs and exact selected cases against the resulting PLAN.md files before plan verification.

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | Existing ExUnit/Mix contracts and Playwright (`@playwright/test`) |
| **Config files** | Root `mix.exs`; `examples/threadline_phoenix/mix.exs`; `examples/threadline_phoenix/e2e/playwright.config.ts` |
| **Quick run command** | `mix verify.format` |
| **Focused source contract** | `(cd examples/threadline_phoenix && mix test test/threadline_phoenix_web/storybook_stories_test.exs)` |
| **Focused Storybook browser owner** | `mix verify.example_browser --project=desktop-chromium operator-storybook.spec.ts --grep "Coverage"` |
| **Full suite command** | `mix ci.all` only if the approved plan or a demonstrated shared impact requires it |
| **Estimated runtime** | Not measured for this phase; retain the existing runner's bounded startup and execution limits. |

## Sampling Rate

- After a task changes a source contract, run the affected existing ExUnit owner.
- After the shared renderer and static story are served, run the focused Storybook browser owner with source and asset identity captured.
- If extraction changes mounted output, run the existing Coverage LiveView test and selected-schema browser owner before continuing to final evidence.
- Before phase verification, run cheap format, story/inventory consistency, and source-contract checks before longer browser checks.
- Do not add a dependency, broad screenshot matrix, recurring CI lane, or package-release work.

## Requirement-to-Verification Map

Task IDs are assigned by the planner. Every resulting plan task must name its affected owner and a concrete failure condition; reconcile this map with those task IDs before plan verification.

| Requirement | Existing owner | Planned verification | File exists |
|-------------|----------------|----------------------|-------------|
| COVERAGE-01 | `examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs`; `examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts`; canonical journey inventory | Source contract links the static story, fixture, route/job and production verdict renderer; focused Storybook case renders the static slice with its represented state visible. | Yes; extend existing owners |
| BOUNDARY-01 | Storybook source contract; `test/threadline/operator_surface/live/coverage_live_test.exs` when renderer extraction changes the mounted output | Assert the story has no simulated schema selection, refresh, route/query, authorization, database, remediation, download, or focus behavior; mounted output retains the existing live boundary. | Yes; extend existing owners |
| EVIDENCE-01 | `examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts` and the phase evidence record | Bind final source and served assets, fixture/state, theme, viewport, and observable zoom status; inspect the verdict content and local clipping at representative existing widths; state unmatched conditions. | Yes; extend existing browser owner |
| VERIFY-01 | `test/threadline/operator_surface/live/coverage_live_test.exs`; `examples/threadline_phoenix/e2e/tests/operator-coverage-readiness.spec.ts`; affected existing route/accessibility owners | Preserve mounted selected-schema, refresh, navigation, authorization, and truthful availability behavior after extraction; add only distinct proof missing from current owners. | Yes |

## Conditional Mounted Owners

| Trigger | Focused existing command |
|---------|--------------------------|
| Shared verdict extraction changes mounted rendered output | `mix verify.test test/threadline/operator_surface/live/coverage_live_test.exs` |
| Selected-schema, refresh, row, or reload behavior is affected | `mix verify.example_browser --project=desktop-chromium operator-coverage-readiness.spec.ts --grep "Phase251 Coverage selected snapshot"` |
| Availability, invalid input, feature-disabled, or host authorization behavior is affected | Select the matching existing Coverage availability case in `operator-route-states.spec.ts`; do not run unrelated cases. |
| Shared production font or token owner changes | Reuse `mix verify.test test/threadline/brandbook_token_parity_test.exs test/threadline/operator_surface/fonts_test.exs`; only if the plan demonstrates such an impact. |

## Wave 0 Requirements

Existing infrastructure covers all phase requirements. No framework, dependency, or new test lane is planned.

## Manual-Only Verifications

None identified. Independent visual/copy review may judge the bounded presentation, while automated source, mounted, and browser owners establish behavior. This does not claim human comprehension or broad accessibility coverage.

## Validation Sign-Off

- [ ] Every planned task has a concrete automated verification owner or an explicit reason it cannot be automated.
- [ ] Cheap consistency and source checks precede longer browser checks.
- [ ] Existing attempt, time-window, and no-retry stops are preserved.
- [ ] No broad state/viewport matrix, new recurring CI lane, or watch-mode command is added.
- [ ] `nyquist_compliant: true` is set only after the validation strategy is audited at the phase validation stage.

**Current status:** Draft; task-ID reconciliation and phase validation audit remain pending.
