---
phase: 259-separate-storybook-notes-from-product-previews
reviewed: 2026-11-19T14:31:42Z
depth: standard
files_reviewed: 1
files_reviewed_list:
  - examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts
findings:
  critical: 0
  warning: 0
  info: 0
  total: 0
  necessity: 0
status: clean
---

# Phase 259: Code Review Report

**Reviewed:** 2026-11-19T14:31:42Z  
**Depth:** standard, bounded final closeout recheck  
**Files Reviewed:** 1 changed browser owner, with affected guide/flow renderers and identity helpers cross-referenced  
**Status:** clean

## Summary

The earlier blockers and receipt-portability warning are resolved. No further issues were found in the final closeout delta and its affected representative dispatch/serialization paths.

This bounded recheck inspected the two-line portability delta in `68250a42878f5628a66a1d697009c113be912034`, its surrounding browser helpers, and every common representative route that can select a Phase 259 receipt. The supplied Phase 260 Plan 06 handoff worktree was on branch `worktree-agent-phase260-p06-inline` at that exact HEAD, and the reviewed browser source had no uncommitted modifications. The earlier fixes in `d766f2e6243c609824efe3a292056689cb2d03d0`, `4c041d19db08e5530b6a4b5924a08074296b084d`, `1e7026c2434efe63965ac106a1eeb545851d606a`, and `d7693d7ce4acf1b5ee0ec99dbff21868606dfe4d` retain their resolved dispositions. This is an incremental review of those paths, not a new whole-file or whole-catalog audit. The earlier 26-owner review is preserved verbatim below as historical context; its findings do not contribute to the current frontmatter counts.

Source inspection traced documentation-only representative and compact-smoke dispatch, the Phase 258 capture guard, and raw-versus-portable identity collection and serialization, including canonical source-reference resolution for Data Display, the Data Panel component, and the distinct Data Panel group. All 13 current representatives that enter the common receipt branch are covered by the Phase 259 page set or the explicit Coverage/Modal/Drawer dispatch; the Button and Data Table representatives use the separate nonreceipt branch. Collection and post-serialization assertion use matching conditions. Raw checkout/listener identity is validated before roots and cwd are converted to repository-relative values; source digests remain attached. The parent reported a final clean-source selection with seven passes and one capture-only skip; those runtime results were not independently rerun. No tests, browser, app, database, or network operations were performed by this reviewer. No source files were modified. Project instructions, research/verification conventions, and the necessity rubric were read; no necessity finding was established. No project-local skills directories or `.codexignore` were present; the configured reviewer-skills query returned no additional skills. Read/Write-named tools were unavailable, so shell reads and the file-patch tool were used.

| Earlier finding | Current disposition | Evidence |
| --- | --- | --- |
| CR-01: documentation-only owners require product previews | **RESOLVED** | The six documentation-only paths share an explicit predicate at lines 155–166. The representative loop branches before preview/asset assertions at lines 5700–5732, collects native documentation, and keeps zero product roots required. Native docs use `#psb-doc-next`, with their purpose checked separately outside the theme. The compact helper applies the same documentation dispatch and checks shell presence/document containment for product owners; component-owned checks retain rendered-variation responsibilities. |
| CR-02: ordinary runs execute historical capture without a target | **RESOLVED** | Lines 4701–4708 skip the Phase 258 evidence case before resource capture, login, or navigation when its target is absent. A selected nonnull target still uses the existing live/pre-start identity assertions. |
| WR-01: Phase 259 receipts contain machine-local paths | **RESOLVED** | Lines 1878–1910 validate raw identity before portable serialization. Data Display appears in both owner sets at lines 1429 and 1592. The distinct `catalog-data-panel` component now appears at lines 1430 and 1593, resolving to `/dev/storybook/components/data/data_panel` through the canonical inventory; the similarly named group remains a separate reference. The representative collection and assertion conditions at lines 5653–5694 both select the portable schema. |

## Narrative Findings (AI reviewer)

No current findings in the bounded review scope. The intermediate review at `d7693d7ce4acf1b5ee0ec99dbff21868606dfe4d` identified that the Data Panel component still bypassed portable serialization despite Data Display being fixed. The final two-line change adds that exact component to both the portable-dispatch set and the Phase 259 source-receipt set. The finding is now resolved by source inspection; no broader runtime claim is made here.

---

_Reviewed: 2026-11-19T14:31:42Z_  
_Reviewer: the agent (gsd-code-reviewer)_  
_Depth: standard_

## Preserved Pre-Fix Review

The following quoted report is the unchanged earlier review at its original source identity. Its open classifications describe that historical revision, not the current recheck.

> ---
> phase: 259-separate-storybook-notes-from-product-previews
> reviewed: 2026-11-19T13:49:30Z
> depth: standard
> files_reviewed: 26
> files_reviewed_list:
>   - examples/threadline_phoenix/e2e/support/operator-route-evidence.test.ts
>   - examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts
>   - examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/wrapper.ex
>   - examples/threadline_phoenix/storybook/foundations/index.story.exs
>   - examples/threadline_phoenix/storybook/components/guides/actions_display_page.story.exs
>   - examples/threadline_phoenix/storybook/components/guides/forms.story.exs
>   - examples/threadline_phoenix/storybook/components/guides/data_display.story.exs
>   - examples/threadline_phoenix/storybook/components/guides/overlays.story.exs
>   - examples/threadline_phoenix/storybook/components/overlays/modal.story.exs
>   - examples/threadline_phoenix/storybook/components/overlays/drawer.story.exs
>   - examples/threadline_phoenix/storybook/states/data_state.story.exs
>   - examples/threadline_phoenix/storybook/groups/data_panel.story.exs
>   - examples/threadline_phoenix/storybook/groups/detail_header.story.exs
>   - examples/threadline_phoenix/storybook/groups/modal_destructive.story.exs
>   - examples/threadline_phoenix/storybook/groups/offline.story.exs
>   - examples/threadline_phoenix/storybook/groups/permission_denied.story.exs
>   - examples/threadline_phoenix/storybook/groups/toolbar.story.exs
>   - examples/threadline_phoenix/storybook/screens/coverage/tracked_ready.story.exs
>   - examples/threadline_phoenix/storybook/screens/transactions/acme_4521_excerpt.story.exs
>   - examples/threadline_phoenix/storybook/screens/exports/ordinary.story.exs
>   - examples/threadline_phoenix/storybook/screens/retention/ordinary.story.exs
>   - examples/threadline_phoenix/storybook/user_flows/acme_4521_investigation.story.exs
>   - examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs
>   - lib/threadline/operator_surface/style/08_overlays_motion.css
>   - lib/threadline/operator_surface/style/09_responsive.css
>   - test/threadline/operator_surface/style_contract_test.exs
> findings:
>   critical: 2
>   warning: 1
>   info: 0
>   total: 3
>   necessity: 0
> status: issues_found
> ---
> 
> # Phase 259: Code Review Report
> 
> **Reviewed:** 2026-11-19T13:49:30Z
> **Depth:** standard
> **Files Reviewed:** 26 current owners, with historical Phase 259 lineage inspected
> **Status:** issues_found
> 
> ## Summary
> 
> Reviewed the source owners listed in the four Phase 259 summaries against current revision `31a11ef64ab3110e865b190d01552ff5e48e9dee`. The phase's documentation move, retired annotation helper, Coverage typography, and corresponding test changes were traced through their current owners. Two deterministic browser-suite failures remain in the shared browser owner, and Phase 259's receipt generator still recreates the path-hygiene problem repaired manually in its retained artifacts. No capture-layer, database, authentication, or authorization implementation changed in this phase's source scope.
> 
> The initial evaluation-scope resolver returned a degraded union containing later catalog work. The orchestrator supplied the explicit original 21-file scope from `259-01` through `259-04`, which superseded that fallback. Deleted gallery owners were read at the Phase 259 completion revision `db63a01ea03b6413c26dd6ea17d9626c04cf1cab` and followed to their current guides, named groups, ordinary screens, and flow documentation. The list above records the current owners inspected for that lineage; this is not a review of every new Phase 260/261 component or screen variation. `Wrapper.preview_section/1` was removed, while `wrapper.ex` and `threadline_preview/1` still exist. The current Coverage section's removed `aria-label` is a later deliberate migration, not an unresolved Phase 259 defect.
> 
> Project instructions, research/verification conventions, brand references, the agent-skills bootstrap, and the necessity rubric were read. No project-local `.codex/skills` or `.agents/skills` directories were present, and the configured reviewer-skills query returned no additional skills. No structural pre-pass or external reviewer evidence was supplied. Findings below distinguish later integration regressions and pre-existing behavior from Phase 259 changes.
> 
> Review used source/diff inspection and caller/callee tracing. No Mix tests, browser runs, servers, migrations, or database operations were invoked. Source was not modified. Read/Write-named tools were unavailable in this runtime; shell reads and the file-patch tool were used to read source and create this report only.
> 
> ## Narrative Findings (AI reviewer)
> 
> ## Critical Issues
> 
> ### CR-01: Documentation-only entries are still sent through product-preview assertions
> 
> **Classification:** BLOCKER
> **File:** `examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts:5620-5638`
> **Related lines:** `examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts:1120-1136`, `:1888-1965`, `:5685-5689`
> **Category:** bug / test reliability
> **Origin:** Later Phase 260/261 integration of the Phase 259 browser owner; not a regression in the original documentation move.
> **Issue:** The representative list now contains the Form, Data Display, and Overlay guides and the Acme investigation flow. Each current guide/flow intentionally renders only an empty div, with its content in native Storybook documentation. The representative loop exempts only `states/data_state` before awaiting `[data-threadline-storybook-preview="true"]`; the other documentation-only representatives therefore always time out. Even the exempted state guide proceeds into `assertServedInlineAssets`, which searches only `.threadline-ui` roots and requires nonempty product CSS plus four embedded fonts, so that representative also fails. The responsive-smoke helper exempts only Data Display; its other documentation-only routes still require a product preview. Data Display's exemption additionally looks for its purpose heading in `#psb-doc-next`, although the page-story purpose is rendered in the native documentation header. These are impossible test premises, not intermittent browser timing failures.
> 
> **Evidence:** The current `components/guides/{forms,data_display,overlays}.story.exs` and `user_flows/acme_4521_investigation.story.exs` render an empty div. `states/data_state.story.exs:15-43` renders native guide content without `threadline_preview`. The assertions in the representative/scoped scenario helpers themselves require zero `.threadline-ui` roots for these same routes, contradicting the common setup.
> 
> **Fix:** Explicitly distinguish native documentation entries from product-preview entries in the existing representative metadata. For native entries, expand/read native header and body, verify the intended links and zero themed roots, and check document overflow. Run CSS/font, preview visibility, and product layout assertions only for entries with actual production previews. Apply this distinction consistently to the representative loop and responsive-smoke helper. Keep the native purpose-header assertion outside `#psb-doc-next`. Recheck the affected guide/state/flow representatives and the responsive smoke owners with retries disabled after correction.
> 
> ### CR-02: A capture-only Coverage test is unconditionally registered in ordinary browser runs
> 
> **Classification:** BLOCKER
> **File:** `examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts:4625-4635`
> **Related lines:** `examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts:1473-1475`, `:1782-1791`, `:1745-1750`
> **Category:** bug / test reliability
> **Origin:** Pre-existing Phase 258 capture test retained in the reviewed file; not introduced by Phase 259.
> **Issue:** `phase258EvidenceTarget()` returns `null` when capture mode is unset, but this test always runs, logs in, and passes that nullable result to `collectPhase258ServingIdentity`. In an ordinary browser invocation, that collector first fails because the Phase 258 pre-start capture environment is absent; if those assertions were bypassed, `collectPhase258SourceDigests` would dereference `target.state` on null. Neither `playwright.config.ts` nor `run-e2e.sh` excludes this case or supplies its private Phase 258 capture environment. Consequently a normal full `operator-storybook.spec.ts` run fails independently of product behavior. Selected representative runs omit this failure.
> 
> **Fix:** Gate this historical evidence-only case before any login/navigation when the Phase 258 capture target is absent, or place it in an explicitly selected capture-only project/spec. Keep ordinary mounted Coverage behavior covered by the existing ordinary Coverage tests. When capture mode is selected, require a nonnull target and preserve the existing pre-start identity assertions. Validate both ordinary test selection and the opt-in capture path.
> 
> ## Warnings
> 
> ### WR-01: Phase 259 captures regenerate machine-local paths in commit-bound receipts
> 
> **Classification:** WARNING
> **File:** `examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts:1863-1864`
> **Related lines:** `examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts:1412-1424`, `:1718-1729`, `:2725-2730`
> **Category:** robustness / evidence generation
> **Origin:** Phase 259 implementation; remains in the current source.
> **Issue:** `collectPhase259ServingIdentity` spreads the raw serving identity, including absolute repository roots, example root, and listener cwd, into the JSON written directly under the phase's `artifacts/before|after` directory. Capturing from a checkout inside a user home directory therefore recreates receipts rejected by the tracked-text hygiene gate when staged. The Phase 259 Plan 04 summary records exactly this failure and a manual repair of 38 earlier receipts; the generator itself was not repaired. The adjacent Phase 258 collector already demonstrates validation of absolute identity followed by portable serialization, but Phase 259 bypasses it.
> 
> **Evidence:** `collectServingIdentity` assigns `repositoryRoot`, `gitRoot.stdout`, and `exampleRoot` directly at lines 1718-1729. The Phase 259 evidence target selects the commit-bound phase artifact directory, and `retainEvidence` serializes the supplied body without transformation. `bin/verify-repo-hygiene:2-13,79-88` scans tracked text for personal home paths; the allowlist does not exempt a maintainer's home directory. `259-04-SUMMARY.md` records that the earlier capture output required path normalization after hygiene failed.
> 
> **Fix:** Keep the raw identity for live assertions and, where needed, ignored local diagnostics. Serialize a portable copy for Phase 259 receipts after validation, translating repository roots to `.` and listener/example cwd to repository-relative paths, following the Phase 258 collector's existing approach. Adjust any post-serialization identity assertion to the portable schema so it does not compare relative paths to absolute constants. A focused pure serialization check can assert portability and unchanged source digests without starting a browser.
> 
> ---
> 
> _Reviewed: 2026-11-19T13:49:30Z_
> _Reviewer: the agent (gsd-code-reviewer)_
> _Depth: standard_
> 
