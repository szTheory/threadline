# Phase 258 Coverage Evidence

## Selected final capture

The selected final packet is capture `p02-final-coverage-20261116-r4`. It was run on 2026-11-17 at 01:51 UTC from the Plan 02 isolated checkout at base revision `6026a0dec88b1f2ddbec61de9e19084b48aecde7`. The receipt records the exact dirty source paths and hashes at capture time; a follow-up hash check found no mismatch between the captured digests and the files in this packet.

The static story is at `/dev/storybook/operations/coverage_readiness`. The separate mounted diagnostic is `/audit/coverage?schema=public`. The managed Phoenix process served both from the isolated checkout on loopback port 4002. See the [Coverage story process and source receipt](artifacts/after/p02-final-coverage-20261116-r4-operations-coverage-readiness-process-and-source-json), [Coverage mounted process and source receipt](artifacts/after/p02-final-coverage-20261116-r4-coverage-mounted-process-and-source-json), and [served asset receipt](artifacts/after/p02-final-coverage-20261116-r4-operations-coverage-readiness-inline-assets-json).

| CSS width × height | Fixture and 3/0/1 count pairs | Visible/showable targets | Clipping ancestors | Document horizontal overflow | Hidden verdict rejected |
|---:|---|---:|---:|---:|---|
| 320 × 900 | Exact ordinary fixture and `Covered=3`, `Needs capture=0`, `Expected gaps=1` | 10/10 | 0 | 0 px | Not run at this width |
| 375 × 900 | Exact ordinary fixture and `Covered=3`, `Needs capture=0`, `Expected gaps=1` | 10/10 | 0 | 0 px | Not run at this width |
| 768 × 900 | Exact ordinary fixture and `Covered=3`, `Needs capture=0`, `Expected gaps=1` | 10/10 | 0 | 0 px | Not run at this width |
| 1280 × 900 | Exact ordinary fixture and `Covered=3`, `Needs capture=0`, `Expected gaps=1` | 10/10 | 0 | 0 px | Yes |

The ten targets are the status, heading, three count labels and values, next-step prose, and boundary disclaimer. Each is measured for visible text and actual text rectangles before and after being brought into view. At 1280px the negative control hides the status, verifies the visibility predicate rejects it, and restores the authored style. The story content contains no operative controls. The [observation receipt](artifacts/after/p02-final-coverage-20261116-r4-coverage-story-observation-json) holds the viewport-by-viewport geometry, scroll positions, count pairs, theme and Storybook mode.

The authored Threadline theme was dark at every width. PhoenixStorybook independently reported system mode with a light system scheme. Device scale factor, CSS zoom, and visual viewport scale were all 1; browser chrome zoom was not observable and was not inferred. The captured inline Threadline stylesheet matched local source at SHA-256 `c9fd872c52a3bf768b7d73e9ac374919767dfd78c5557fee3dd28429bbfa867b`. All four served approved WOFF2 font files matched their local bytes. The process/source and served-assets receipts include response URLs, status, byte counts, hashes, source hashes, fixture, process cwd, listener and pre-start checkout identity.

## Distinct verification claims

| Claim | Evidence | What it establishes |
|---|---|---|
| Source and inventory contract | Plan 01 Storybook contract, semantic inventory owner, and mutation controls; see [Plan 01 summary](258-01-SUMMARY.md) | The story, fixture, route/job, shared presenter and static boundary are linked through canonical sources. |
| Approved brand and font source parity | `mix verify.test test/threadline/brandbook_token_parity_test.exs test/threadline/operator_surface/fonts_test.exs` — 10 tests passed | The approved token declarations and local font bytes still match their declared sources. This does not establish glyph coverage outside the embedded subset. |
| Mounted presentation extraction | `mix verify.test test/threadline/operator_surface/live/coverage_live_test.exs` — 29 tests passed in Plan 01 | Existing readiness branches, presenter parity, and mounted read-failure/stale/timer ownership remain covered. |
| Static browser presentation | Final `p02-final-coverage-20261116-r4` capture — both selected Chromium cases passed; the runner's 41 helper tests passed | The static fixture, status, 3/0/1 counts, prose, local clipping, hidden-content control and served identity were observed at the four widths above. |
| Mounted schema and public link behavior | `operator-coverage-readiness.spec.ts` selected snapshot and table-scoped public-link cases — 2 passed, retries 0 | Real selected-schema/query state, refresh, reload, empty reads and the existing table-scoped Timeline target remain exercised. |
| Mounted invalid-input and availability behavior | `operator-route-states.spec.ts` “Phase251 Coverage availability boundaries” — 1 passed, retries 0, on isolated DB port 55432 | Invalid schema recovery, support-lane unavailability and anonymous host login were exercised. The test uses a narrow Phase 258 environment opt-in because the general evidence lane otherwise skips this case. |

These browser cases exercised the mounted route; the Storybook page remains a fixed fixture and does not claim to observe the host database. The Storybook assertions are in `operator-storybook.spec.ts`; the targeted availability opt-in is in `operator-route-states.spec.ts`.

## Comparability and scope limits

- Phase 01's before capture is the live public-schema Coverage route; its after capture is the new static story. They differ in route, shell, and source of data, so no matched whole-page or live-readiness comparison is claimed. Phase 01's static after image remains an earlier after-only observation, not a historical before image for this story.
- Phase 257's final preview/font/theme observations are reused only for unchanged owners. The current receipt's digests for `brand/brand.json`, the operator style and font modules, all nine operator CSS files, and all four approved WOFF2 files match the final Phase 257 receipt. Phase 257's [preview evidence](../257-trust-and-brand-the-served-storybook-preview/257-PREVIEW-EVIDENCE.md) still owns its historical port and browser-chrome-zoom limitations; this capture independently proves its current route, process, served styles, and font bytes.
- The static story covers one ordinary tracked-ready fixture only. It does not simulate static error, stale, loading, empty-table, authorization, database, refresh, or remediation states. Mounted owners remain responsible for real routing, reads, authorization, refresh, and failure behavior.
- The packet does not establish broad Storybook catalog coverage, all browser engines, all viewport/theme combinations, comprehensive accessibility, glyph coverage beyond the approved subset, or human comprehension.

## Invocation ledger and superseded outcomes

All retries were bounded to the selected cases with `--retries=0`. The final known-good browser runs used loopback PostgreSQL 15 on port 55432. Older artifacts and logs are retained; only the r4 receipts above are selected as the final static/mounted diagnostic packet.

| Invocation | Result | Notes |
|---|---|---|
| First Plan 02 executor launch, worktree `agent-p02-1794877075` | Exited 42 before edits or tests | A generated base-HEAD assertion compared against a stale revision. The failed worktree was preserved and not merged. |
| Second Plan 02 executor launch, worktree `agent-p02-1794877239` | Stopped before tests or commits | Its prompt incorrectly prohibited the plan's locked local dependency setup. The worker began an uncommitted candidate spec edit, then halted; the worktree was preserved and not merged. |
| Third executor, worktree `agent-p02-1794878067` | Abnormal end before SUMMARY or plan commits | The executor had source edits and receipts but was interrupted while a browser command omitted the database port. Completion was reconciled from disk and git; the plan was then completed in this same isolated worktree. |
| `mix verify.format` after final source assertions | Passed | No source edits followed the final format check. |
| Approved token/font parity test files | Passed, 10 tests | Ran before the final browser batch; the token and font source owners were unchanged afterwards. |
| First Plan 02 static capture attempt | Setup exit 130 before selected cases | The default sandbox stalled at cached Chromium setup. Only the task-owned installer was interrupted; rerun used the reviewed cache access. |
| Capture `p02-final-coverage-20261116-r2` | 2 browser cases passed | Retained but superseded: later edits changed the Storybook assertions and added the current availability opt-in. Its recorded `operator-storybook.spec.ts` digest no longer matched the final source. |
| Selected mounted behavior partition `2580202` | 2 passed, retries 0 | Explicit loopback PostgreSQL port 55432. An earlier symbolic partition attempt passed the public-link case but the selected-snapshot case rejected the nonnumeric partition before its assertions; the corrected run passed both. |
| Initial availability partition `2580203` | 1 skipped | The general evidence-lane guard skipped the selected case. The invocation did not record `DB_HOST`/`DB_PORT`; the Mix alias defaults to localhost:5432. Its database target and effects are therefore unknown. |
| Availability opt-in partition `2580204` | Playwright reported 1 passed | The wrapper's final exit was not captured because the executor turn was interrupted immediately after the test output. The invocation also omitted explicit database host/port, so it is not selected as proof. |
| Availability evidence-mode preflight partition `2580205` | Exited before suite startup | Evidence mode requires an `operator_<unique-id>` partition; the numeric partition was rejected before database inspection or reset. |
| Availability partition `2580206` | Setup interrupted with exit 130 before selected case | Explicit port 55432. The default sandbox stalled at cached Chromium setup; the task-owned browser runner was interrupted before Playwright. |
| Availability partition `2580207` | 1 passed, retries 0; 41 runner helper tests passed | Explicit port 55432 and the narrow Phase 258 test opt-in. This is the selected availability result. |
| Static capture `p02-final-coverage-20261116-r3` | 2 selected cases failed before assertions | Explicit port 55432, but the command omitted pre-start checkout identity variables; both cases correctly failed closed and wrote no selected receipts. |
| Static capture `p02-final-coverage-20261116-r4` | 2 passed in 3.0s; 41 runner helper tests passed | Explicit port 55432, unique partition, pre-start checkout identity, `--retries=0`; all r4 receipt digests match current source. |
| Root `mix verify.test` full-suite attempt | Failed: 3,471 tests, 11 failures, 3 excluded | The invocation lacked database/cache overrides and used default PostgreSQL 5432. Two phase-related contract failures were corrected and their focused owner files passed; other failures were unrelated or not attributable from the retained output. Do not treat the full suite as green. |

The root suite and the two unpinned availability setup attempts may have touched the shared PostgreSQL 14 instance. Their exact database effects cannot be established without another connection, so no inspection or cleanup was attempted. This preserves the standing no-connect stop. Every corrected browser run selected as proof explicitly used isolated port 55432.

