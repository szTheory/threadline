---
phase: "261"
slug: navigate-named-groups-screens-and-user-flows
status: draft
nyquist_compliant: false
wave_0_complete: false
created: "2026-11-18"
---

# Phase 261 — Validation Strategy

> Feedback sampling for the Storybook catalog reorganization.

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | ExUnit source/catalog contracts and Playwright browser catalog contract |
| **Config file** | `examples/threadline_phoenix/e2e/playwright.config.ts`; example `mix.exs` verification aliases |
| **Quick run command** | `cd examples/threadline_phoenix && DB_HOST=127.0.0.1 DB_PORT=5433 MIX_ENV=test MIX_TEST_PARTITION="${THREADLINE_PHASE261_PARTITION:?set a fresh numeric test partition}" mix test test/threadline_phoenix_web/storybook_stories_test.exs test/threadline_phoenix_web/storybook_route_test.exs` (use the existing isolated PostgreSQL service) |
| **Browser command** | `cd examples/threadline_phoenix && DB_HOST=127.0.0.1 DB_PORT=5433 MIX_ENV=test MIX_TEST_PARTITION="${THREADLINE_PHASE261_PARTITION:?set a fresh numeric test partition}" THREADLINE_E2E_PORT=4231 mix verify.example_browser --project=desktop-chromium operator-storybook.spec.ts` |
| **Full suite command** | None by default. Run only a relevant scoped owner if changed contracts or a failure require it. |
| **Estimated runtime** | Source checks: under 1 minute; browser owner: several minutes, depending on isolated app startup |

## Sampling Rate

- After each implementation task that changes story ownership or navigation, run the focused story/catalog ExUnit checks with a fresh phase-owned test partition.
- After the catalog migration wave, run the existing Storybook Playwright owner against isolated PostgreSQL and app ports; preserve logs and exit status.
- Before phase verification, run the complete affected Storybook browser owner and inspect generated responsive evidence at 320, 375, and 1280 CSS pixels in both supported theme modes at 100% zoom.
- Maximum feedback latency: source checks remain under 1 minute; browser feedback is collected once per plan wave.

## Per-Requirement Verification Map

| Requirement | Secure behavior / contract | Test type | Automated owner | File exists | Status |
|-------------|----------------------------|-----------|-----------------|-------------|--------|
| CAT-01 | Six clear native hierarchy levels, one review purpose per entry, correct PhoenixStorybook folder/index discovery | ExUnit + Playwright | `storybook_stories_test.exs`; `operator-storybook.spec.ts` | Yes; update | Pending |
| CAT-03 | Six focused group stories; Coverage, Exports, Retention, and Acme excerpt as separate screens; operation scenes separately navigable; flow links to relevant screens | ExUnit + Playwright | `storybook_stories_test.exs`; `operator-storybook.spec.ts` | Yes; update | Pending |
| TRACE-01 | Every migrated story route/source/fixture/proof reference resolves in the existing canonical journey inventory | ExUnit/source contract | `storybook_stories_test.exs` and inventory assertions | Yes; update | Pending |
| LIVE-01 | Static previews use deterministic fixtures and shared production renderers; docs do not claim mounted authorization, reads, refresh, downloads, focus, or mutations | ExUnit + Playwright; reuse mounted owners only if their contract changes | Story source boundary, `operator-storybook.spec.ts`, existing mounted owner references | Yes; update/reuse | Pending |
| VERIFY-01 | New story routes render; native docs links resolve; responsive evidence is source/fixture/theme/viewport/zoom-bound | ExUnit + Playwright | `storybook_route_test.exs`; `operator-storybook.spec.ts` and its existing evidence protocol | Yes; update | Pending |

Task IDs and plan waves will be linked here once the phase plans are checked. This phase needs no new test harness, dependency, CI lane, or manual-only verification; the existing browser owner can exercise the migrated routes and capture evidence.

## Wave 0 Requirements

- [ ] Update `storybook_stories_test.exs` discovery to match the pinned PhoenixStorybook 1.2.0 index-file suffix and verify the six-root tree.
- [ ] Extend the existing `operator-storybook.spec.ts` to cover migrated story routes, independently navigable operation states, documentation links, boundary copy, and required viewport/theme evidence.
- [ ] Reuse existing isolated PostgreSQL and app startup mechanisms; do not use shared PostgreSQL 5432 or browser port 4100.

## Manual-Only Verifications

All phase behaviors have automated source and browser owners. Final visual evidence is machine-captured and checked against current sources and fixture metadata; no human-only acceptance step is required.

## Validation Sign-Off

- [ ] Every plan task has an automated verify command or an explicit Wave 0 dependency.
- [ ] Sampling continuity: no three consecutive tasks without automated verification.
- [ ] Wave 0 covers all existing test-owner gaps.
- [ ] No watch-mode flags.
- [ ] Feedback latency remains bounded by focused ExUnit checks per task and one browser check per wave.
- [ ] `nyquist_compliant: true` after task mapping and execution validation are complete.

**Approval:** pending plan review.
