---
phase: 257-trust-and-brand-the-served-storybook-preview
plan: "02"
completed: 2026-11-16
---

# Plan 257-02 summary: correct the reproduced shared typography role

## Outcome

Changed the shared `.tl-card__body` rule in `06_layout_primitives.css` from the compact label token to the existing body-size token. The Foundation paragraph now renders in Geist 400 at 16px with a 24.8px line height. The matched before screenshot shows the original 12px paragraph; the after screenshot shows the correction at the same route, fixture, dark Threadline lane, 1280×900 viewport, DPR 1, CSS zoom 1, and visual viewport scale 1.

The final after proof records the same approved CSS cascade and WOFF2 bytes, all four loaded Threadline face entries, the expected 28px heading, 16px body, 12px label, 13px identifier, and matching approved dark/light palette roles. The correction did not introduce root overflow or local text clipping in the Foundation story at 320, 375, 768, or 1280px.

Plan 02 Task 02 found no additional shared clipping or overlay-style cause. The six after routes have zero root horizontal overflow at the four widths. Data Table retains its intentional `.tl-table-wrap` scroll behavior. The only remaining reported failure is the dedicated Modal review trigger, which remains for Plan 03.

## Changes

- Corrected only `lib/threadline/operator_surface/style/06_layout_primitives.css` `.tl-card__body` to use `--tl-font-size-body`.
- Added an exact source contract requiring the base card body rule to use the body-size and body-line-height tokens.
- Tightened the Foundation browser contract to assert the approved size and line height for all four rendered type anchors.
- Added an explicit before/after artifact destination for the existing Storybook evidence collector and scoped the Foundation scenario to its first dark preview wrapper. That selector fix was needed because the Storybook markup contains nested dark wrappers.
- Scoped the existing Phase 139 shell-navigation source test to `02_base_shell.css`. Its previous broad concatenated-source slice crossed unrelated stylesheet segments and falsely rejected the existing `#0B6F67` transaction accent in `08_overlays_motion.css`; no overlay CSS changed.
- Did not change the wrapper, embedded fonts, token definitions, other CSS segments, or story compositions.

The only mounted `.tl-card__body` consumer found in the current application is Retention History's `data-testid="retention-scope"` paragraph. Its more-specific `03_page_home.css` rule already sets the body-size and body-line-height tokens, so its effective mounted style is unchanged. The selected mounted headline check was not run because this body-only correction does not affect that owner.

## Matched Foundation evidence

| Evidence | Before | After |
|---|---|---|
| Rendered paragraph | [12px body role](artifacts/before/p01-six-routes-final-20261116-foundation-render-and-brand-json) | [16px / 24.8px body role and theme/font proof](artifacts/after/p02-foundation-after-verified-20261116-foundation-render-and-brand-json) |
| Card screenshot | [before](artifacts/before/p01-six-routes-final-20261116-foundation-body-role-before-png) | [after](artifacts/after/p02-foundation-after-verified-20261116-foundation-body-role-after-png) |
| Process and served assets | [before identity](artifacts/before/p01-six-routes-final-20261116-foundation-process-and-source-json.zip), [before CSS/fonts](artifacts/before/p01-six-routes-final-20261116-foundation-inline-assets-json) | [after identity](artifacts/after/p02-foundation-after-verified-20261116-foundation-process-and-source-json.zip), [after CSS/fonts](artifacts/after/p02-foundation-after-verified-20261116-foundation-inline-assets-json) |
| Responsive layout | [before](artifacts/before/p01-six-routes-final-20261116-foundation-responsive-layout-json) | [after](artifacts/after/p02-foundation-after-verified-20261116-foundation-responsive-layout-json) |

The after candidate was served by BEAM PID `21631` from the example checkout. The receipt binds revision `4feb132cbd06b81c210d8786b2af9753b2aa2620` plus the then-dirty source digests. At that time the shared style, browser spec, and source contract were the tracked working changes. This receipt establishes the current candidate at those captured contents, not the historical port-4000 process.

## Six-route regression after the shared change

The six-case after run bound all routes to BEAM PID `23783` from the same example checkout and revision. Served CSS and font bytes matched local approved sources for every route; all route identities and fixture markers were captured.

| Route | Result after the shared correction | Evidence |
|---|---|---|
| Foundation | Passed with the corrected body role. | [rendered proof](artifacts/after/p02-six-routes-after-20261116-foundation-render-and-brand-json), [layout](artifacts/after/p02-six-routes-after-20261116-foundation-responsive-layout-json), [scenario](artifacts/after/p02-six-routes-after-20261116-foundation-scenario-json) |
| Field | Passed; existing adjacent error content remained visible. | [scenario](artifacts/after/p02-six-routes-after-20261116-form-scenario-json), [layout](artifacts/after/p02-six-routes-after-20261116-form-responsive-layout-json) |
| Data Table | Passed; existing null/redacted/non-ASCII content and legitimate table scrolling remained available. | [scenario](artifacts/after/p02-six-routes-after-20261116-data-display-scenario-json), [layout and scroll](artifacts/after/p02-six-routes-after-20261116-data-display-responsive-layout-json) |
| Groups | Passed; Modal link remained available and no unrelated dialog appeared. | [scenario](artifacts/after/p02-six-routes-after-20261116-group-scenario-json), [layout](artifacts/after/p02-six-routes-after-20261116-group-responsive-layout-json) |
| Operations Exports | Passed; ordinary and static boundary states remained visible. | [scenes](artifacts/after/p02-six-routes-after-20261116-operations-export-scenario-json), [layout](artifacts/after/p02-six-routes-after-20261116-operations-export-responsive-layout-json) |
| Modal | Failed at the already reproduced “Review prune confirmation” trigger: no `.tl-modal__panel` appeared within 15 seconds. No prune action was clicked. | [process/source](artifacts/after/p02-six-routes-after-20261116-overlay-process-and-source-json.zip), [closed-state layout](artifacts/after/p02-six-routes-after-20261116-overlay-responsive-layout-json) |

## Verification and invocation record

All browser invocations used the existing managed runner, the pinned Node 22.14.0/npm 10.9.2 toolchain, Playwright 1.60.0, installed Chromium revision 1223, retries 0, and the isolated PostgreSQL 15.17 test cluster. The shell exposed Node 26 inside the nested E2E directory even though `.tool-versions` pins Node 22; subsequent browser runs explicitly placed the pinned Node 22 binary first on `PATH`. The expired Hex-auth warning was non-blocking; locked dependency resolution and compilation completed. No dependency or lockfile changed.

| Command boundary | Result |
|---|---|
| New exact `.tl-card__body` source contract before the style edit | Expected failure: the base rule still used the label token. |
| Initial parity/font/style contract batch after the edit | One unrelated Phase 139 shell-navigation assertion failed because its broad slice included `#0B6F67` from the separate overlay segment. The test fixture was narrowed to its `02_base_shell.css` owner; product CSS was untouched. |
| Final `mix verify.test test/threadline/brandbook_token_parity_test.exs test/threadline/operator_surface/fonts_test.exs test/threadline/operator_surface/style_contract_test.exs` | 69 tests passed. |
| `mix verify.format` | All four invocations passed. `mix format --check-formatted test/threadline/operator_surface/style_contract_test.exs` also passed. |
| Focused Foundation browser run, first after capture-state change | Node helper tests passed 41/41; browser case reached current 16px/24.8px proof but failed later because a scenario locator matched two nested dark wrappers. The locator was scoped to the intended first wrapper. |
| Focused Foundation browser run after the locator correction | Node helper tests passed 41/41; one Foundation browser case passed. |
| Six-route browser run after the shared correction | Node helper tests passed 41/41; five Playwright cases passed and Modal failed at its 15-second trigger assertion. Playwright retries remained 0. |

The complete Plan 01 invocation history remains in [257-PREVIEW-EVIDENCE.md](257-PREVIEW-EVIDENCE.md). Browser chrome zoom remains unobservable; no new route/theme matrix was run. The report still does not establish the historical port-4000 process or glyph coverage beyond the approved embedded font subset.

## Handoff

Plan 03 owns the Modal assign-event source contract and safe open/close proof. It should preserve the corrected Foundation body role, current shared CSS and matched evidence. Only make additional story edits for a directly reproduced cause. Phase 258 remains unplanned until Phase 257 completes.
