---
phase: "261"
slug: navigate-named-groups-screens-and-user-flows
status: planned
nyquist_compliant: true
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
| **Quick run command** | `(cd examples/threadline_phoenix && DB_HOST=127.0.0.1 DB_PORT=5433 MIX_ENV=test MIX_TEST_PARTITION="${THREADLINE_PHASE261_PARTITION:?set a fresh numeric test partition}" mix test test/threadline_phoenix_web/storybook_stories_test.exs test/threadline_phoenix_web/storybook_route_test.exs)` — prepare a fresh numeric partition on the existing isolated PostgreSQL service first |
| **Browser command** | `DB_HOST=127.0.0.1 DB_PORT=5433 MIX_ENV=test MIX_TEST_PARTITION="${THREADLINE_PHASE261_PARTITION:?set a fresh numeric test partition}" THREADLINE_E2E_PORT=4231 THREADLINE_PHASE261_CAPTURE_STATE=after THREADLINE_PHASE261_CAPTURE_ID="${THREADLINE_PHASE261_CAPTURE_ID:?set a unique capture ID}" mix verify.example_browser --project=desktop-chromium operator-storybook.spec.ts --grep 'Phase261|Phase260 focused component' --retries=0` — run from repository root, where this alias is defined; the cases set their own viewports/themes |
| **Coupled inventory owner** | `(cd examples/threadline_phoenix/e2e && ./node_modules/.bin/tsx --test support/operator-route-evidence.test.ts)` |
| **Focused package boundary** | `DB_HOST=127.0.0.1 DB_PORT=5433 MIX_ENV=test MIX_TEST_PARTITION="${THREADLINE_PHASE261_PARTITION:?set a fresh numeric test partition}" mix test test/threadline/operator_surface/storybook_boundary_test.exs` — prepare its separate root test partition first |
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

## Planned Task and Wave Map

Every task runs the focused ExUnit owner list above. The first tracer also runs the real native-discovery browser case before path migration. Each wave ends with its relevant `Phase261` browser cases and the coupled Node inventory check. Final acceptance reruns all affected `Phase261` and existing `Phase260 focused component` cases with retries disabled. Zero selected tests, skipped cases, unresolved references or absent required receipts cannot establish acceptance.

| Wave / plan | Task IDs | Delivered capability / owner |
| --- | --- | --- |
| 1 / 261-01 | 261-01-01, 261-01-02, 261-01-03, 261-01-04 | Verify the pinned scanner and align all four index families; keep the Data Table story inside its production scroll wrapper, with canonical source and responsive browser owners. |
| 2 / 261-02 | 261-02-01, 261-02-02, 261-02-03 | Native Display/Forms/Page/Overlays/Foundations/States metadata and canonical index references. |
| 3 / 261-03 | 261-03-01, 261-03-02, 261-03-03 | Actions/Display/Page, Forms and Data Display documentation guides nested under Components. |
| 4 / 261-04 | 261-04-01, 261-04-02, 261-04-03 | Overlay guide, focused Modal and focused Drawer nested under Components with preserved variations. |
| 5 / 261-05 | 261-05-01, 261-05-02, 261-05-03 | Six named group owners, native Groups metadata and duplicate-gallery retirement. |
| 6 / 261-06 | 261-06-01, 261-06-02, 261-06-03 | Nine separately navigable Export scenes, three per bounded task. |
| 7 / 261-07 | 261-07-01, 261-07-02, 261-07-03 | Nine separately navigable Retention scenes, three per bounded task. |
| 8 / 261-08 | 261-08-01, 261-08-02, 261-08-03 | Coverage tracked-ready screen, Acme transaction excerpt, canonical documentation-only flow, Screens/User Flows native metadata. |
| 9 / 261-09 | 261-09-01, 261-09-02, 261-09-03 | Retire unused roots/galleries, enforce exact six-root tree and complete current-source contracts/evidence. |

Dependencies are `261-01 → 261-02 → 261-03 → 261-04 → 261-05 → 261-06 → 261-07 → 261-08 → 261-09`. Shared inventory/source/browser owners require sequential waves. All 28 tasks have executable verification and at most five authored files. Nine plans preserve the whole scope within that file limit; the parent confirmed that the coarse plan-count target is not a cap.

| Requirement | Planned task coverage |
| --- | --- |
| CAT-01 | 261-01-01 through 261-05-03; 261-08-01 through 261-09-03 |
| CAT-03 | 261-05-01 through 261-09-03 |
| TRACE-01 | All tasks; existing canonical inventory references change with each move/split |
| LIVE-01 | 261-01-01; 261-03-01 through 261-09-03; mounted references remain reference-only unless a changed contract justifies its exact existing owner |
| VERIFY-01 | All tasks and each wave browser gate; final complete affected owner set in 261-09-03 |

No new test harness, dependency, CI lane or manual-only verification is required. New Phase261 case titles/evidence selection are added in 261-01-01 before dependent commands select them. Preserve the original source/fixture/renderer and negative-control assertions when path resolution changes.

## Evidence and Isolation Contract

- Prepare a fresh numeric `THREADLINE_PHASE261_PARTITION` and explicitly create/migrate the example test database before each invocation; app boot occurs even for pure source contracts. Export `DB_HOST=127.0.0.1`, `DB_PORT=5433`, `MIX_ENV=test`, and `MIX_TEST_PARTITION` on every setup command. Prepare a separate root database partition before its focused boundary check.
- Use task-owned app port 4231, check its owner first and restart/recompile after path changes. PostgreSQL 5432 and browser 4100 remain stopped. Use background managed sessions, retain logs and real exit status, record every attempted invocation, and diagnose before bounded affected retests. Preserve all existing special-window and no-retry stops.
- Use the existing evidence protocol with `THREADLINE_PHASE261_CAPTURE_STATE=before|after` and a unique nonempty `THREADLINE_PHASE261_CAPTURE_ID`. Capture current before views before editing an existing surface when claiming a matched comparison; new state/flow pages have no invented historical before route.
- Final changed groups, screen states and flow documentation are captured at 320/375/1280 CSS pixels, 100% zoom, both native shell modes and existing product themes. Receipts bind actual git/source/worktree and served assets, route, fixture/state, product theme, shell mode, viewport/device scale and zoom. Preserve earlier capsules; recapture changed owners and update only fresh selected after pointers.
- Assert keyboard/link reachability, native docs wrapping, document/preview containment, each scene's counts/missing/status meaning, inert controls and Coverage's narrow first view. A static receipt never becomes authorization, database, query, refresh, download, focus or mutation proof.
- Final source freeze and independent code/security/UI judgment are parent-owned. Preserve the archived v1.50 flags, historical full-root non-green result and existing mounted proof limits. No intermediate feedback pause, milestone closeout, release or push is authorized.

## Capability Checkpoints

- API detector: `detected=false`, no signals; [COVERAGE](COVERAGE.md) records no external API integration.
- Assumption delta: `no-change`; the “second competing registry” wording is a false-positive prohibition signal. No new registry or domain identity is introduced. SourceRef relationships extend the same canonical inventory.
- Schema push: not applicable; no schema/migration/database logic changes or package install.
- Full source audit: [261-SOURCE-AUDIT](261-SOURCE-AUDIT.md). All goal, requirement, research and locked-decision items are covered.

## Wave 0 Requirements

- [ ] Update `storybook_stories_test.exs` discovery to match the pinned PhoenixStorybook 1.2.0 index-file suffix and verify the six-root tree.
- [ ] Extend the existing `operator-storybook.spec.ts` to cover migrated story routes, independently navigable operation states, documentation links, boundary copy, and required viewport/theme evidence.
- [ ] Reuse existing isolated PostgreSQL and app startup mechanisms; do not use shared PostgreSQL 5432 or browser port 4100.

## Manual-Only Verifications

All phase behaviors have automated source and browser owners. Final visual evidence is machine-captured and checked against current sources and fixture metadata; no human-only acceptance step is required.

## Validation Sign-Off

- [x] Every planned task has an automated verify command with an explicit failing direction.
- [x] Sampling continuity: every planned task runs the existing focused source owners.
- [x] Planned tracer/expansion tasks cover the existing test-owner gaps; execution remains pending.
- [x] No watch-mode flags.
- [ ] Feedback latency remains bounded by focused ExUnit per task, a tracer route check, the scoped Data Table responsive owner, and one final wave browser gate.
- [x] `nyquist_compliant: true` records complete planned feedback coverage; it is not an implementation or runtime pass. `wave_0_complete` remains false until execution proves the owner changes.

**Approval:** executable mapping complete; independent plan review and all runtime acceptance remain pending. No implementation was executed during planning.
