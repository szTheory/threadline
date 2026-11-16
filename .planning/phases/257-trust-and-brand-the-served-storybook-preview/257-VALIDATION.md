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
| Assigned by planner | TBD | TBD | PREVIEW-01 | — | Storybook remains in the existing dev/test boundary; served-process identity is verified before visual claims. | browser + source/process preflight | `mix verify.example_browser --project=desktop-chromium operator-storybook.spec.ts --grep "renders the representative (foundation|form|overlay|data display|group|operations export) story"` | ✅ Existing browser spec | ⬜ pending |
| Assigned by planner | TBD | TBD | BRAND-01 | — | No remote font origin or new dependency; verify actual loaded font faces and computed roles, not only declared tokens. | ExUnit + browser | `mix verify.test test/threadline/brandbook_token_parity_test.exs test/threadline/operator_surface/fonts_test.exs` and focused Storybook browser command | ✅ Existing contracts; browser observation may be added to existing owner | ⬜ pending |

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
