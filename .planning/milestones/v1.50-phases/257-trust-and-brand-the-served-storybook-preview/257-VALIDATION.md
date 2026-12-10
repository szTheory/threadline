---
phase: "257"
slug: "trust-and-brand-the-served-storybook-preview"
status: validated
nyquist_compliant: true
wave_0_complete: true
created: "2026-11-16"
---

# Phase 257 — Validation Strategy

> Focused validation contract for the reported Storybook preview and its approved brand roles. All seven planned task rows have current source-contract, browser, or evidence-record owners; no new test file was needed in the Nyquist audit.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | Existing ExUnit contracts and Playwright (`@playwright/test`) |
| **Config file** | `examples/threadline_phoenix/e2e/playwright.config.ts`; root `mix.exs` aliases |
| **Quick run command** | `mix verify.test test/threadline/brandbook_token_parity_test.exs test/threadline/operator_surface/fonts_test.exs` |
| **Focused browser command** | `mix verify.example_browser --project=desktop-chromium operator-storybook.spec.ts --grep "renders the representative (foundation|form|overlay|data display|group|operations export) story"` |
| **Full suite command** | `mix verify.test` (use only if the plan's shared-style impact warrants it) |
| **Estimated runtime** | Not measured for this phase; keep sampling to the focused owners unless an in-scope shared change requires more. |

## Sampling Rate

- **After each task commit:** Run the affected existing source contract(s); use the focused Storybook browser command for served-render changes.
- **After each plan wave:** Re-run the focused owners affected by that wave; do not run an unrelated full suite just to satisfy this template.
- **Before `$gsd-verify-work`:** All phase requirements must have current, source-bound evidence from their actual proof owners. Run the root suite only if a shared production-style change materially warrants it.
- **Max feedback latency:** No new slow verification lane is planned. Record measured duration when the existing browser runner is used; the runner owns its bounded startup and browser execution.

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Threat Ref | Secure Behavior | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|------------|-----------------|-----------|-------------------|-------------|--------|
| 257-01-01 | 257-01 | 1 | PREVIEW-01, BRAND-01 | T-257-01, T-257-02 | Actual listener/cwd/checkout and served CSS/JS/embedded font identity precede render interpretation; explicit loaded faces and computed roles. | source + browser tracer | `mix verify.test test/threadline/brandbook_token_parity_test.exs test/threadline/operator_surface/fonts_test.exs`; `mix verify.example_browser --project=desktop-chromium operator-storybook.spec.ts --grep "renders the representative foundation story"` | ✅ Existing owners; bounded observations added during execution | ✓ green — source, font, and served-render evidence recorded |
| 257-01-02 | 257-01 | 1 | PREVIEW-01 | T-257-01, T-257-02, T-257-03 | Exactly six reports; historical port-4000 identity is separate from current candidate proof; inert examples and local clipping limits stay explicit. | six-route browser diagnosis | `mix verify.example_browser --project=desktop-chromium operator-storybook.spec.ts --grep "renders the representative (foundation|form|overlay|data display|group|operations export) story"` | ✅ Existing browser spec | ✓ green — six routes diagnosed; old listener identity remains explicitly unknown |
| 257-02-01 | 257-02 | 2 | BRAND-01, PREVIEW-01 | T-257-04, T-257-06 | Existing shared brand/font owners only after attributed reproduction; inline sandbox and independent chrome mode preserved. | source + browser | `mix verify.test test/threadline/brandbook_token_parity_test.exs test/threadline/operator_surface/fonts_test.exs`; `mix verify.example_browser --project=desktop-chromium operator-storybook.spec.ts --grep "renders the representative foundation story"` | ✅ Existing owners | ✓ green — token/font contracts and focused Foundation proof passed |
| 257-02-02 | 257-02 | 2 | BRAND-01, PREVIEW-01 | T-257-04, T-257-05 | Correct only reproduced shared clipping/cascade causes; production-shared changes receive impact-selected mounted proof. | source + six-route browser | `mix verify.test test/threadline/brandbook_token_parity_test.exs test/threadline/operator_surface/fonts_test.exs`; `mix verify.example_browser --project=desktop-chromium operator-storybook.spec.ts --grep "renders the representative (foundation|form|overlay|data display|group|operations export) story"` | ✅ Existing owners | ✓ green — shared body-role correction passed source, format, and six-route checks |
| 257-03-01 | 257-03 | 3 | PREVIEW-01, BRAND-01 | T-257-07, T-257-08 | Permit only existing safe Storybook assign paths; destructive-button region remains unwired, with a non-executing negative control. | source + safe overlay browser tracer | `(cd examples/threadline_phoenix && mix test test/threadline_phoenix_web/storybook_stories_test.exs test/threadline_phoenix_web/storybook_route_test.exs)`; `mix verify.example_browser --project=desktop-chromium operator-storybook.spec.ts --grep "renders the representative (overlay|group) story"` | ✅ Existing contracts/spec | ✓ green — safe assigns, inert action, and Modal close paths passed |
| 257-03-02 | 257-03 | 3 | PREVIEW-01, BRAND-01 | T-257-08 | Reproduced table/form/export composition only; preserve full values, explicit states, production renderer and static behavior. | source + focused browser | `(cd examples/threadline_phoenix && mix test test/threadline_phoenix_web/storybook_stories_test.exs)`; `mix verify.example_browser --project=desktop-chromium operator-storybook.spec.ts --grep "renders the representative (form|data display|operations export) story"` | ✅ Existing owners | ✓ green — Field, Data Table, and Exports passed with final six-route rerun |
| 257-03-03 | 257-03 | 3 | PREVIEW-01, BRAND-01 | T-257-08, T-257-09 | Final six dispositions bind source/assets/conditions; no unobserved, broad catalog, mounted-lifecycle or glyph claims. | source + final six-route browser + review | `mix verify.test test/threadline/brandbook_token_parity_test.exs test/threadline/operator_surface/fonts_test.exs`; `mix verify.format`; `mix verify.example_browser --project=desktop-chromium operator-storybook.spec.ts --grep "renders the representative (foundation|form|overlay|data display|group|operations export) story"` | ✅ Existing owners; evidence record created during execution | ✓ green — final source assertions and six-route acceptance recorded; independent review hooks completed; goal verification remains the closeout check |

### Conditional mounted owners

These commands run only when the corresponding production-shared source changed. A preview-only correction or current no-change disposition does not justify another mounted run.

| Task | Trigger | Exact root command |
|------|---------|--------------------|
| 257-02-01 | Shared production font/type source changed | `mix verify.example_browser --project=desktop-chromium operator-accessibility.spec.ts --grep "Phase253 page headlines use served heading font"` |
| 257-02-02 | Production-shared overlay styles changed | `mix verify.example_browser --project=desktop-chromium operator-accessibility.spec.ts --grep "preserves modal and drawer Escape focus through repeated LiveView patches"` |
| 257-02-02 | Production-shared Exports layout/feedback changed | `mix verify.example_browser --project=desktop-chromium operator-accessibility.spec.ts --grep "keeps Exports queue and download states named and keyboard reachable"` |

### Command grounding and result interpretation

- Root `mix.exs` forwards `verify.example_browser` arguments unchanged to `examples/threadline_phoenix/e2e/run-e2e.sh`. That runner preserved the explicit project, spec and grep arguments through `npm test --`, selected port 4002 for the managed app, exported `E2E_BASE_URL`, and verified listener VM/cwd before Playwright. The final six-route result and all prelaunch/run outcomes are recorded in `257-PREVIEW-EVIDENCE.md`.
- Preserve the default port. Read-only identify the old port-4000 listener separately; a managed candidate on another port does not clear the old process report. Each browser observation must independently bind its effective URL to the current listener/checkout and served bytes.
- Nested example commands use its existing test task because root `verify.example` ignores arguments and runs broader setup/tests. All written commands are runnable from repo root.
- Every executable plan check states a concrete adjacent `fails_when`. A failing diagnosis supplies a finding for the correction owner; it is not acceptance. Required final six-route/font/theme proof must pass before requirement completion.
- Run checks in managed background sessions, retain real exit status and first-attempt/retry outcomes, and preserve existing explicit limits/stops. Reuse current passing source-identical proof; do not mechanically repeat expensive checks after record-only edits.
- The review-fix six-route browser acceptance passed with retries disabled; the focused source/font checks and `mix verify.format` passed. An ordinary-sandbox launch failure remains recorded separately from the successful run and is not relabeled as a product failure.

## Wave 0 Requirements

Existing infrastructure covers all phase requirements. No framework or dependency installation is planned.

## Manual-Only Verifications

No maintainer-only manual verification is required. Remaining evidence limits are explicit: the historical port-4000 process and its zoom are unknown, browser chrome zoom cannot be observed in the managed headless browser, glyph coverage beyond the approved embedded subset is unproven, and no full route-by-theme matrix was run. Independent code, UI, and security reviews are recorded separately from the Nyquist audit and goal-verification report.

## Validation Sign-Off

- [x] Every planned task has an automated verification owner or an explicit reason the requirement cannot be automated.
- [x] Sampling stays with the existing source and browser owners; no new recurring CI lane or broad screenshot matrix.
- [x] The port-4000 report is not treated as current evidence unless its serving process and assets are identified.
- [x] Browser evidence is bound to source revision, served CSS/JS/font identity, route, fixture/state, Threadline theme, Storybook mode, viewport and CSS zoom. Browser chrome zoom remains unobserved.
- [x] No watch-mode commands.
- [x] Feedback latency remains bounded by the existing focused owners.
- [x] `nyquist_compliant: true` is set only after the validation strategy is audited at the phase validation stage.

**Nyquist audit:** 7/7 planned task rows have current automated source/browser/evidence owners. No unfilled test gap was found; no additional tests were generated. Review hooks and the goal verifier remain separate phase-closeout steps.

## Validation Audit 2026-11-16

| Metric | Count |
|---|---|
| Gaps found | 0 |
| Resolved | 0 |
| Escalated | 0 |
