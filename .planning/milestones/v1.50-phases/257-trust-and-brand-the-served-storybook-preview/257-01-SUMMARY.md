---
phase: 257-trust-and-brand-the-served-storybook-preview
plan: "01"
completed: 2026-11-16
---

# Plan 257-01 summary: trace the served Storybook preview

## Outcome

The managed Storybook candidate was bound to its serving BEAM, checkout, source digests, effective route, CSS, scripts, and embedded approved font bytes. All six reported routes were exercised at the planned widths and received a current-source disposition. The old port-4000 report remains unverified because no current listener or recoverable historical process identity was available.

Two current defects were reproduced and retained for their planned owners:

- Foundation body copy in `.tl-card__body` renders at 12px instead of the UI-SPEC's 16px reading role. Plan 02 owns the shared style correction.
- The Modal review trigger leaves the dedicated story closed. The panel never appeared within the bounded assertion window; Cancel was therefore not exercised. Plan 03 owns the precise assign-event contract and Modal interaction correction.

Field, Data Table, Groups, and Operations Exports showed no reported composition defect under the recorded candidate, state, theme, width, and zoom conditions. Data Table's 320px overflow is reachable inside its existing `.tl-table-wrap` scroll owner. Groups links to Modal and has no unrelated dialog.

## Changes

- Extended the existing six representative Playwright cases with serving/source receipts, served asset hashes, responsive local content geometry, state observations, and route-specific before attachments.
- Added the exact six-row classification, evidence links, invocation record, and limits to [257-PREVIEW-EVIDENCE.md](257-PREVIEW-EVIDENCE.md).
- Added a `lsof` process-command fallback for the managed runner because sandbox process listing is unavailable in this environment.
- Updated the Modal representative case's marker after confirming the served story heading changed from the stale marker.

No production CSS, story composition, Storybook route, or runtime behavior was changed in this plan.

## Verification and retained attempts

`mix verify.format` passed. The approved token/font source contracts passed (10 tests), and the helper tests passed (41 tests) during browser runner invocations. The final six-case browser run executed all six selected routes: Field, Data Table, Groups, and Exports passed; Foundation and Modal failed their expected diagnostic assertions. The full invocation history and the precise reasons for the earlier setup/instrumentation failures are in [257-PREVIEW-EVIDENCE.md](257-PREVIEW-EVIDENCE.md).

The browser used a managed Chromium 148.0.7778.96 install, Playwright retries 0, an isolated PostgreSQL 15.17 cluster, and a task-local cache. It did not modify shared PostgreSQL 14 or other project services. Viewport and browser zoom limits are recorded in the evidence file.

## Handoff

Plan 02 should correct only the reproduced shared Foundation body size and establish matched after evidence, with the existing mounted heading check because the shared typography source changes. Plan 03 should correct the Modal contract and the served trigger path, then finalize the evidence record after relevant route checks. Historical port-4000 identity, browser chrome zoom, glyph coverage beyond the approved subset, and live behavior of static examples remain unverified.
