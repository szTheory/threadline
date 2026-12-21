---
phase: "261"
slug: navigate-named-groups-screens-and-user-flows
status: validated
nyquist_compliant: true
wave_0_complete: true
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
| CAT-01 | Six clear native hierarchy levels, one review purpose per entry, correct PhoenixStorybook folder/index discovery | ExUnit + Playwright | `storybook_stories_test.exs`; `operator-storybook.spec.ts` | Yes; update | Pass |
| CAT-03 | Six focused group stories; Coverage, Exports, Retention, and Acme excerpt as separate screens; operation scenes separately navigable; flow links to relevant screens | ExUnit + Playwright | `storybook_stories_test.exs`; `operator-storybook.spec.ts` | Yes; update | Pass |
| TRACE-01 | Every migrated story route/source/fixture/proof reference resolves in the existing canonical journey inventory | ExUnit/source contract | `storybook_stories_test.exs` and inventory assertions | Yes; update | Pass |
| LIVE-01 | Static previews use deterministic fixtures and shared production renderers; docs do not claim mounted authorization, reads, refresh, downloads, focus, or mutations | ExUnit + Playwright; reuse mounted owners only if their contract changes | Story source boundary, `operator-storybook.spec.ts`, existing mounted owner references | Yes; update/reuse | Pass |
| VERIFY-01 | New story routes render; native docs links resolve; responsive evidence is source/fixture/theme/viewport/zoom-bound | ExUnit + Playwright | `storybook_route_test.exs`; `operator-storybook.spec.ts` and its existing evidence protocol | Yes; update | Pass |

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

- [x] Update `storybook_stories_test.exs` discovery to match the pinned PhoenixStorybook 1.2.0 index-file suffix and verify the six-root tree.
- [x] Extend the existing `operator-storybook.spec.ts` to cover migrated story routes, independently navigable operation states, documentation links, boundary copy, and required viewport/theme evidence.
- [x] Reuse existing isolated PostgreSQL and app startup mechanisms; do not use shared PostgreSQL 5432 or browser port 4100.

## Execution Record — Plan 09

**Source freeze:** `ee70b1e727953a4a509b5c731c79f7039a896811` (`test(261-09): reconcile Storybook catalog ownership`). The tracked source tree was clean for the final browser run. No production API, mounted route, database behavior, dependency, or package files changed.

**Cheap checks before browser acceptance:** the pinned scanner/source ExUnit owner passed (43/43 on partition `261191665`), the package boundary owner passed (4/4 on partition `261191666`), `mix verify.format` passed, JSON parsing passed, and the coupled Node route-evidence owner passed 18/18. Playwright `--list` confirmed 144 selected cases before the full owner started. A later source-digest reconciliation matched all 86 currently authored Storybook stories to the visual-run receipt exactly; no story source changed between that capture and the frozen source.

**Browser acceptance and bounded repairs:**

- Full owner run `p261-09-03-20261119-r2`, partition `261191668`, took 23.9 minutes and reported 136/144 passing. It exposed three navigation failures, one Dropdown viewport race, and four failures caused by required clean-source receipts running before the source commit. The four clean-source cases are not product failures.
- The initial default Chromium launch at partition `261191667` failed before reaching the app because macOS denied the browser sandbox bootstrap; 43 launch failures were recorded and the run was stopped. The same bounded owner then ran using the approved escalated browser launch.
- Retests isolated the failures: the three navigation cases passed on `261191669`; Dropdown exposed an open/closed transition race on `261191670`, a temporary test-helper initialization error on `261191671`, and transition races on `261191673`/`261191674`. The helper was corrected to preserve an already-open menu across viewport changes. Dropdown passed on `261191675` and again in the final clean-source run.
- Final clean-source run `p261-09-03-20261119-r10`, partition `261191676`, passed 5/5 selected cases in 26.7 seconds: Dropdown, the three Phase 261 guides, and the Phase 260 Data States guide. It also passed the runner's 41/41 Node preflight. Together, the initial 136 passes and targeted reruns cover all 144 selected browser cases; the full 144-case owner was not repeated.
- The earlier visual capture receipt records 12 dirty inventory/test/deletion paths, so it is not presented as a clean-worktree run. Its 86/86 Storybook story-source digests match the final source, and fresh clean-source receipts cover the guide pages and Dropdown. The captured responsive images and route receipts are retained under `artifacts/after/`.

**Other invocation notes:** one preflight used the nonexistent `./deps/.bin/mix` path and exited 127 before starting a test; the corrected `mix` shim was used thereafter. One formatter shell invocation failed before formatting because a read-only shell variable name was reused; the corrected formatter completed successfully. An early source partition `261191664` had one ordering failure; the corrected source owner passed 43/43 on `261191665`. These setup/test attempts are recorded as failures, not counted as green runs. Detailed raw full-run output and exit status are in `artifacts/diagnostics/p261-09-execution/`.

**Efficiency lesson:** run inventory/format/source/boundary checks and `--list` before the browser owner; commit/freeze the tested source before requiring clean-source receipts; use bounded waits and rerun only failed cases. The navigation helper now polls connected LiveView state and route changes for 15 seconds, and the overlay viewport check no longer toggles an already-open menu. This preflight rule is also recorded in the repository's `AGENTS.md`.

**Isolation and limits:** example tests/browser used PostgreSQL `127.0.0.1:5433` and app port `4231`; shared PostgreSQL `5432` and browser port `4100` were untouched. Historical full root suite was not rerun. Mounted authorization, database reads, refresh, downloads, focus, and mutation owners were unchanged and remain the sole evidence for those behaviors. No push, release, or milestone closeout occurred.

## Manual-Only Verifications

All phase behaviors have automated source and browser owners. Final visual evidence is machine-captured and checked against current sources and fixture metadata; no human-only acceptance step is required.

## Validation Sign-Off

- [x] Every planned task has an automated verify command with an explicit failing direction.
- [x] Sampling continuity: every planned task runs the existing focused source owners.
- [x] Planned tracer/expansion tasks cover the existing test-owner gaps; execution remains pending.
- [x] No watch-mode flags.
- [x] Feedback latency remains bounded by focused ExUnit per task, cheap consistency checks before the browser owner, a tracer route check, and affected-case retests.
- [x] `nyquist_compliant: true` records complete planned feedback coverage; runtime acceptance is recorded above. `wave_0_complete` is true.

**Approval record:** the executable map was approved before implementation. Runtime acceptance and parent-owned source/security/UI review are complete; planning correctly recorded that no implementation had run at approval time.

## Milestone Closeout Follow-Up — Shared Browser Owner

The Phase 259 code review identified that the shared representative-story owner still treated documentation-only guides and flows as product previews, and that its old Phase 258 capture-only test ran during ordinary browser selection. The browser owner now classifies native documentation separately, records documentation receipts without CSS/font preview assertions, skips the Phase 258 capture-only case unless its explicit capture environment is set, and serializes Phase 259 process receipts with repository-relative paths. Compact viewport smoke checks assert the Storybook heading, an attached product preview, and no document overflow; component-specific tests remain responsible for preview visibility and variation layout.

Source checkpoints: `d766f2e6` (docs-vs-preview handling, capture skip, portable Phase 259 receipt), `4c041d19` (PhoenixStorybook native docs container), and `1e7026c2` (compact-shell smoke contract). `mix verify.format`, `git diff --check`, and Playwright collection passed before each bounded run. The selected browser owner was listed as eight cases before running; no full browser owner was repeated.

The browser invocations and outcomes are retained in `artifacts/diagnostics/v151-closeout/`:

- Partition `261191677`: 1 pass, 6 failures, 1 skip. The docs routes correctly exposed the missing `<main>` assumption; the saved error contexts confirmed native Storybook headings and body content. See `browser-r1-261191677.log`.
- Partition `261191678`: 5 passes, 2 failures, 1 skip. All five native documentation/flow representatives passed. The compact loops exposed a hidden Data Table preview in PhoenixStorybook's compact shell; the smoke now checks shell content/overflow and leaves preview visibility to its component owner. See `browser-r2-261191678.log`.
- Partition `261191679`: both affected compact viewport cases passed with retries disabled; runner preflight passed 41/41. See `browser-r3-261191679.log`.

- Partition `261191680`, capture `p261-closeout-20261119-r4`: final clean-source selection passed 7/7 executed cases with the Phase 258 capture-only case skipped before navigation; exit 0. The runner preflight passed 41/41. The managed invocation output and retained after-state receipts identify the exact selected cases; the database preparation log is `db-prepare-261191680.log`. Source was clean at `68250a42` before launch. This is the last bounded closeout selection; the 144-case owner and historical full root suite were not rerun.

Each partition was freshly created and migrated against `127.0.0.1:5433` before its invocation; setup logs retain command and exit status. Browser runs used port `4231`. No browser test or SQL client used shared PostgreSQL `5432` or browser port `4100`. The normal-run Phase 258 capture-only test was skipped before navigation in both eight-case runs. The 144-case browser owner was not rerun.

Dependency resolution reported lock-selected medium advisories for `idna 7.1.0` (EEF-CVE-2026-117678) and `plug 1.20.3` (EEF-CVE-2026-120287); no dependency manifests or lockfiles changed. The Plug advisory is already in Phase 261's deferred items. The idna advisory is recorded for closeout review rather than treated as fixed by these catalog checks.

## Closeout Reliability Retest 2026-11-19

The ordinary, non-capture Playwright selection also passed the Actions/Display/Page, Overlays, and Data Display guide owners (3 of the five selected tests; the other two covered Phase 260). This confirms that the Phase 261 guide contracts run with their local artifact fallback when no capture environment is set. The invocation used the same isolated partition and ports recorded in Phase 260's validation follow-up; see `../260-browse-individual-components-and-meaningful-variations/artifacts/diagnostics/v151-closeout/guide-retest-r2-escalated.log`. No full browser matrix or repository suite was rerun.
