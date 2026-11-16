---
phase: "257"
slug: "trust-and-brand-the-served-storybook-preview"
status: draft
nyquist_compliant: false
wave_0_complete: false
created: "2026-11-16"
---

# Phase 257 — Validation Strategy

> Focused feedback contract for verifying the reported Storybook preview and its approved brand roles. This phase is still in planning; no checks have been run for it.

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
| 257-01-01 | 257-01 | 1 | PREVIEW-01, BRAND-01 | T-257-01, T-257-02 | Actual listener/cwd/checkout and served CSS/JS/embedded font identity precede render interpretation; explicit loaded faces and computed roles. | source + browser tracer | `mix verify.test test/threadline/brandbook_token_parity_test.exs test/threadline/operator_surface/fonts_test.exs`; `mix verify.example_browser --project=desktop-chromium operator-storybook.spec.ts --grep "renders the representative foundation story"` | ✅ Existing owners; bounded observations added during execution | ⬜ pending |
| 257-01-02 | 257-01 | 1 | PREVIEW-01 | T-257-01, T-257-02, T-257-03 | Exactly six reports; historical port-4000 identity is separate from current candidate proof; inert examples and local clipping limits stay explicit. | six-route browser diagnosis | `mix verify.example_browser --project=desktop-chromium operator-storybook.spec.ts --grep "renders the representative (foundation|form|overlay|data display|group|operations export) story"` | ✅ Existing browser spec | ⬜ pending |
| 257-02-01 | 257-02 | 2 | BRAND-01, PREVIEW-01 | T-257-04, T-257-06 | Existing shared brand/font owners only after attributed reproduction; inline sandbox and independent chrome mode preserved. | source + browser | `mix verify.test test/threadline/brandbook_token_parity_test.exs test/threadline/operator_surface/fonts_test.exs`; `mix verify.example_browser --project=desktop-chromium operator-storybook.spec.ts --grep "renders the representative foundation story"` | ✅ Existing owners | ⬜ pending |
| 257-02-02 | 257-02 | 2 | BRAND-01, PREVIEW-01 | T-257-04, T-257-05 | Correct only reproduced shared clipping/cascade causes; production-shared changes receive impact-selected mounted proof. | source + six-route browser | `mix verify.test test/threadline/brandbook_token_parity_test.exs test/threadline/operator_surface/fonts_test.exs`; `mix verify.example_browser --project=desktop-chromium operator-storybook.spec.ts --grep "renders the representative (foundation|form|overlay|data display|group|operations export) story"` | ✅ Existing owners | ⬜ pending |
| 257-03-01 | 257-03 | 3 | PREVIEW-01, BRAND-01 | T-257-07, T-257-08 | Permit only existing safe Storybook assign paths; destructive-button region remains unwired, with a non-executing negative control. | source + safe overlay browser tracer | `(cd examples/threadline_phoenix && mix test test/threadline_phoenix_web/storybook_stories_test.exs test/threadline_phoenix_web/storybook_route_test.exs)`; `mix verify.example_browser --project=desktop-chromium operator-storybook.spec.ts --grep "renders the representative (overlay|group) story"` | ✅ Existing contracts/spec | ⬜ pending |
| 257-03-02 | 257-03 | 3 | PREVIEW-01, BRAND-01 | T-257-08 | Reproduced table/form/export composition only; preserve full values, explicit states, production renderer and static behavior. | source + focused browser | `(cd examples/threadline_phoenix && mix test test/threadline_phoenix_web/storybook_stories_test.exs)`; `mix verify.example_browser --project=desktop-chromium operator-storybook.spec.ts --grep "renders the representative (form|data display|operations export) story"` | ✅ Existing owners | ⬜ pending |
| 257-03-03 | 257-03 | 3 | PREVIEW-01, BRAND-01 | T-257-08, T-257-09 | Final six dispositions bind source/assets/conditions; no unobserved, broad catalog, mounted-lifecycle or glyph claims. | source + final six-route browser + independent agent review | `mix verify.test test/threadline/brandbook_token_parity_test.exs test/threadline/operator_surface/fonts_test.exs`; `mix verify.format`; `mix verify.example_browser --project=desktop-chromium operator-storybook.spec.ts --grep "renders the representative (foundation|form|overlay|data display|group|operations export) story"` | ✅ Existing owners; evidence record created during execution | ⬜ pending |

### Conditional mounted owners

These commands run only when the corresponding production-shared source changed. A preview-only correction or current no-change disposition does not justify another mounted run.

| Task | Trigger | Exact root command |
|------|---------|--------------------|
| 257-02-01 | Shared production font/type source changed | `mix verify.example_browser --project=desktop-chromium operator-accessibility.spec.ts --grep "Phase253 page headlines use served heading font"` |
| 257-02-02 | Production-shared overlay styles changed | `mix verify.example_browser --project=desktop-chromium operator-accessibility.spec.ts --grep "preserves modal and drawer Escape focus through repeated LiveView patches"` |
| 257-02-02 | Production-shared Exports layout/feedback changed | `mix verify.example_browser --project=desktop-chromium operator-accessibility.spec.ts --grep "keeps Exports queue and download states named and keyboard reachable"` |

### Command grounding and result interpretation

- Root `mix.exs` forwards `verify.example_browser` arguments unchanged to `examples/threadline_phoenix/e2e/run-e2e.sh`. That runner preserves the explicit project, spec and grep arguments through `npm test --`, selects its actual available port, exports `E2E_BASE_URL`, and verifies listener VM/cwd before Playwright. This was established by source inspection during planning; no runner or test was invoked.
- Preserve the default port. Read-only identify the old port-4000 listener separately; a managed candidate on another port does not clear the old process report. Each browser observation must independently bind its effective URL to the current listener/checkout and served bytes.
- Nested example commands use its existing test task because root `verify.example` ignores arguments and runs broader setup/tests. All written commands are runnable from repo root.
- Every executable plan check states a concrete adjacent `fails_when`. A failing diagnosis supplies a finding for the correction owner; it is not acceptance. Required final six-route/font/theme proof must pass before requirement completion.
- Run checks in managed background sessions, retain real exit status and first-attempt/retry outcomes, and preserve existing explicit limits/stops. Reuse current passing source-identical proof; do not mechanically repeat expensive checks after record-only edits.
- No phase runtime, build, test, browser or app result is claimed by this planning update.

## Wave 0 Requirements

Existing infrastructure covers all phase requirements. No framework or dependency installation is planned.

## Manual-Only Verifications

All phase behavior and render evidence should be captured by existing automated owners and independently reviewed; no maintainer-only manual verification is a required gate. The plan must state any remaining proof limit, including glyph-subset fallback, unobserved theme/viewport combinations, or inability to establish which process served the old port-4000 captures.

## Validation Sign-Off

- [ ] Every planned task has an automated verification owner or an explicit reason the requirement cannot be automated.
- [ ] Sampling stays with the existing source and browser owners; no new recurring CI lane or broad screenshot matrix.
- [ ] The port-4000 report is not treated as current evidence unless its serving process and assets are identified.
- [ ] Browser evidence is bound to source revision, served CSS/JS/font identity, route, fixture/state, Threadline theme, Storybook mode, viewport and zoom.
- [ ] No watch-mode commands.
- [ ] Feedback latency remains bounded by the existing focused owners.
- [ ] `nyquist_compliant: true` is set only after the validation strategy is audited at the phase validation stage.

**Approval:** pending phase execution and validation audit.
