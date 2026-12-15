# Phase 267 — UI Review

**Audited:** 2026-11-26  
**Baseline:** [267-UI-SPEC.md](267-UI-SPEC.md), approved Threadline brand, and the [operator-language and journey convention](../../../conventions/operator-language-and-journey-curation.md)

**Screenshots:** Not captured — the Phase 267 plan excludes browser and screenshot runs; this follow-up was source-only.  
**Interaction captures:** Off — no browser or Chrome driver was invoked.  
**Visual evidence limit:** Rendered geometry, responsive wrapping, actual contrast and accent distribution, focus behavior, and live Storybook output remain unmeasured. Source and prior phase receipts establish only the claims noted below.

---

## Pillar Scores

| Pillar | Score | Key Finding |
|--------|-------|-------------|
| 1. Copywriting | 4/4 | Contract copy and sentence-case catalog labels are present; ready, unavailable, empty, error, and denied meanings remain distinct. |
| 2. Visuals | 3/4 | Source hierarchy puts export history first and removes duplicate summaries; rendered geometry remains unmeasured. |
| 3. Color | 3/4 | Stories now follow the selected Storybook mode and use semantic tokens; rendered 60/30/10 balance and contrast were not measured. |
| 4. Typography | 3/4 | Job-history rules use the contract's four sizes and two weights; actual font loading and text fit remain unmeasured. |
| 5. Spacing | 3/4 | Job-history spacing uses the approved token scale; 375px and 1280px wrapping and overflow backstops remain unmeasured. |
| 6. Experience Design | 3/4 | State recovery and static-preview boundaries are explicit in source; browser-level interaction was excluded. |

**Overall: 19/24**

No blocker or remaining source-level defect was found. Scores below 4 reflect visual and browser evidence that this source-only review could not collect, not a claim that an unobserved rendering is defective.

---

## Top 3 Priority Fixes

These are validation follow-ups, not confirmed implementation defects:

1. **Check the 375px and 1280px long-value states** — the contract requires references, metadata, denial copy, and flow links to fit while the eligible download stays reachable — inspect the existing long-text, denied, and flow examples in a future authorized visual pass and adjust only if clipping or reachability fails.
2. **Inspect both selected theme modes** — source now follows Storybook's selected mode, but actual contrast and the 60/30/10 surface balance are not established by CSS declarations — view the component and denied screen in light and dark and compare their rendered colors with the contract.
3. **Confirm the complete interaction boundary in the live UI** — source distinguishes inert story links from active mounted actions, but this review did not use a browser — verify Storybook links stay inert and mounted refresh/download behavior remains reachable in a future authorized interaction pass.

---

## Re-review Delta

The previous review's three findings are resolved in the current source:

- Loading and read-error states no longer receive a second `workflow_summary`; the dedicated loading message or error alert and refresh action own those states. Context summaries remain only for distinct Timeline or Evidence guidance ([`export_status_live.ex:189-220`](../../../../lib/threadline/operator_surface/live/export_status_live.ex#L189), [`export_status_live.ex:468-497`](../../../../lib/threadline/operator_surface/live/export_status_live.ex#L468)).
- The denied screen follows Storybook's selected theme on an explicit themed surface, and the component story follows the selected mode on a transparent canvas ([`denied.story.exs:31-37`](../../../examples/threadline_phoenix/storybook/screens/exports/denied.story.exs#L31), [`export_job_history.story.exs:35-40`](../../../examples/threadline_phoenix/storybook/components/data/export_job_history.story.exs#L35)).
- The catalog entries now use sentence case: `Export job history` and `Review export status` ([Data index](../../../../examples/threadline_phoenix/storybook/components/data/_.index.exs#L16), [User Flows index](../../../../examples/threadline_phoenix/storybook/user_flows/_.index.exs#L9)).
- Static component variations set `static_preview: true`; the production component defaults it to false, and its Actor, download, and source-search links receive `inert` only in the preview ([component](../../../../lib/threadline/operator_surface/live/export_status_live/components.ex#L14), [links](../../../../lib/threadline/operator_surface/live/export_status_live/components.ex#L58), [download](../../../../lib/threadline/operator_surface/live/export_status_live/components.ex#L67), [source search](../../../../lib/threadline/operator_surface/live/export_status_live/components.ex#L107), [variations](../../../examples/threadline_phoenix/storybook/components/data/export_job_history.story.exs#L43)). The mounted test asserts the real download link has its route, target, and rel attributes and no `inert` attribute ([mounted owner](../../../../test/threadline/operator_surface/live/export_status_live_test.exs#L675)).

The phase summary records the post-fix mounted and Storybook owners passing, plus the unchanged source/catalog owner receipt. This source-only re-review ran no tests and did not claim browser behavior ([267-01-SUMMARY.md](267-01-SUMMARY.md)).

---

## First-Time Operator Pass

The canonical task is to review the current operator's export jobs, refresh status, download eligible output, and return to the source search. The guide identifies the example host's authenticated-operator gate and admin-only Export capability, while leaving adopter policy to the host app. It also distinguishes the job's recorded `ActorRef` from the operator reading the page. Ready means the file is eligible now; a completed job without an output file remains `Completed`, appears under `Unavailable`, says `File unavailable`, and offers no download. Denial is a separate capability fallback with no job rows or download action. Empty history points to Timeline; failed rows retain recovery guidance; source-search return preserves committed filters. These meanings align across the guide, production renderer, route entry, fixtures, and proof owners ([guide](../../../../examples/threadline_phoenix/storybook/user_flows/operator_export_status.story.exs#L8), [job renderer](../../../../lib/threadline/operator_surface/live/export_status_live/components.ex#L50), [route inventory](../../../../examples/threadline_phoenix/e2e/support/operator-journey-inventory.json#L429)).

The component story keeps production links visible as examples while documenting them as inert in that preview. The flow story is documentation-only: its `render/1` returns an empty container, and its native documentation links to component variations and screen stories while explicitly denying live navigation, authorization, reads, refresh, downloads, focus, or mutation ([component story](../../../examples/threadline_phoenix/storybook/components/data/export_job_history.story.exs#L21), [flow story](../../../../examples/threadline_phoenix/storybook/user_flows/operator_export_status.story.exs#L27)). The mounted Export route retains the actual refresh and download controls. This is a source-level task pass; the live task and responsive layout were not inspected in a browser.

---

## Detailed Findings

### Pillar 1: Copywriting (4/4)

- **PASS — Contract states and recovery are clear.** The loading branch says `Loading export jobs…`; the read error explains saved jobs are unchanged and provides `Refresh export history`; the empty state gives one next step and `Open timeline` ([`export_status_live.ex:208-233`](../../../../lib/threadline/operator_surface/live/export_status_live.ex#L208)). The duplicate loading/error summary branches were removed; the remaining context summaries add separate Timeline or Evidence actions ([`export_status_live.ex:468-497`](../../../../lib/threadline/operator_surface/live/export_status_live.ex#L468)).
- **PASS — Permission matches the rendered action.** The shared component only renders `Download export` when `Presentation.export_downloadable?/1` is true; other jobs retain a written status hint ([`components.ex:67-78`](../../../../lib/threadline/operator_surface/live/export_status_live/components.ex#L67)). The denied story uses the mounted Export descriptor and fallback renderer ([`unsupported.ex:45-56`](../../../../lib/threadline/operator_surface/unsupported.ex#L45), [`denied.story.exs:24-36`](../../../examples/threadline_phoenix/storybook/screens/exports/denied.story.exs#L24)).
- **PASS — Catalog casing and task language match the contract.** Both new catalog labels and the guide heading use sentence case ([Data index](../../../../examples/threadline_phoenix/storybook/components/data/_.index.exs#L16), [User Flows index](../../../../examples/threadline_phoenix/storybook/user_flows/_.index.exs#L9), [guide](../../../../examples/threadline_phoenix/storybook/user_flows/operator_export_status.story.exs#L4)).

### Pillar 2: Visuals (3/4)

- The page source orders the `Exports` heading and task lede before context guidance and the job state/list ([`export_status_live.ex:175-240`](../../../../lib/threadline/operator_surface/live/export_status_live.ex#L175)). The shared renderer separates readiness group, lifecycle chip, row summary, permitted action, timestamps, and source-search action ([`components.ex:23-113`](../../../../lib/threadline/operator_surface/live/export_status_live/components.ex#L23)). Removing duplicate state summaries lets the dedicated loading/error state retain focus.
- **WARNING — Geometry is unmeasured.** The UI contract calls for narrow/wide checks of the job history, denied fallback, and flow text. No browser capture was run under this audit's scope, so visual balance, fold position, alignment, wrapping, and whether the download remains in easy reach are not verified.

### Pillar 3: Color (3/4)

- **PASS — The fixed-dark story issue is resolved.** The denial screen requests `theme_mode="storybook"` with a themed surface; the component story requests the selected mode with a transparent surface ([denial](../../../examples/threadline_phoenix/storybook/screens/exports/denied.story.exs#L31), [component](../../../examples/threadline_phoenix/storybook/components/data/export_job_history.story.exs#L35)). The wrapper maps Storybook mode to the root-aware theme selector ([`wrapper.ex:14-25`](../../../../examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/wrapper.ex#L14), [`01_tokens.css:192-194`](../../../../lib/threadline/operator_surface/style/01_tokens.css#L192)).
- **PASS — Components and story templates use semantic color roles.** No raw color literals appear in the changed component or story templates. Palette values are declared in the token layer; primary action, status, text, surface, and border styles use semantic classes or CSS variables ([tokens](../../../../lib/threadline/operator_surface/style/01_tokens.css#L42), [job styles](../../../../lib/threadline/operator_surface/style/07_find_detail.css#L284)).
- **WARNING — Rendered distribution and contrast remain unmeasured.** Source declarations do not establish how much area each role occupies or how both selected modes look in the final preview. The UI contract's 60/30/10 balance and live contrast therefore remain unchecked.

### Pillar 4: Typography (3/4)

- **PASS — Job-history selectors use the contract scale.** The job title uses body size; metadata and dense values use 13px; labels use 12px; group titles use 28px. The job selectors use regular 400 and semibold 600, with Geist, Familjen Grotesk, and IBM Plex Mono token families ([tokens](../../../../lib/threadline/operator_surface/style/01_tokens.css#L15), [job styles](../../../../lib/threadline/operator_surface/style/07_find_detail.css#L303), [group/reference styles](../../../../lib/threadline/operator_surface/style/06_layout_primitives.css#L635)).
- **WARNING — Actual font and fit were not observed.** Source-level font tokens match the contract, but this pass cannot establish loaded font faces, rendered line breaks, or long identifiers' fit next to the download action.

### Pillar 5: Spacing (3/4)

- **PASS — Job-history spacing uses approved tokens.** The token layer defines the 4px base and existing 8/12/16/20/24/32/40/48px values ([`01_tokens.css:5-13`](../../../../lib/threadline/operator_surface/style/01_tokens.css#L5)). Job groups, rows, metadata, and source actions use those custom properties instead of new arbitrary spacing values ([`06_layout_primitives.css:613-640`](../../../../lib/threadline/operator_surface/style/06_layout_primitives.css#L613), [`07_find_detail.css:284-342`](../../../../lib/threadline/operator_surface/style/07_find_detail.css#L284), [`07_find_detail.css:352-386`](../../../../lib/threadline/operator_surface/style/07_find_detail.css#L352)).
- **WARNING — Responsive backstops are source-only.** Existing CSS changes row layout at wider widths and wraps source actions ([`09_responsive.css:96-108`](../../../../lib/threadline/operator_surface/style/09_responsive.css#L96), [`09_responsive.css:367-384`](../../../../lib/threadline/operator_surface/style/09_responsive.css#L367)). The specified 375px and 1280px long-text/overflow cases remain unmeasured.

### Pillar 6: Experience Design (3/4)

- **PASS — The operator states have distinct recovery.** Production source separates loading, read error with refresh, empty history with Timeline action, populated history, and capability denial ([`export_status_live.ex:208-249`](../../../../lib/threadline/operator_surface/live/export_status_live.ex#L208)). Unavailable rows retain the lifecycle and reason without a download link; failed rows retain their row recovery path ([`components.ex:50-78`](../../../../lib/threadline/operator_surface/live/export_status_live/components.ex#L50), [`components.ex:107-119`](../../../../lib/threadline/operator_surface/live/export_status_live/components.ex#L107)). No destructive action was added.
- **PASS — Static examples do not claim live behavior.** Component story variations set `static_preview: true`, and the component applies `inert` to actor, eligible-download, and source-search links only when that flag is set ([`components.ex:14-20`](../../../../lib/threadline/operator_surface/live/export_status_live/components.ex#L14), [`components.ex:58-75`](../../../../lib/threadline/operator_surface/live/export_status_live/components.ex#L58), [`components.ex:107-112`](../../../../lib/threadline/operator_surface/live/export_status_live/components.ex#L107)). The flow guide names its limitations and contains no simulated product controls ([`operator_export_status.story.exs:46-55`](../../../../examples/threadline_phoenix/storybook/user_flows/operator_export_status.story.exs#L46)).
- **WARNING — Browser-level interaction remains outside this review.** Test source checks the static links' inert attributes and the mounted download's active attributes ([Storybook owner](../../../../examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs#L3484), [mounted owner](../../../../test/threadline/operator_surface/live/export_status_live_test.exs#L682)). The phase summary records the scoped owners passing; this follow-up ran no tests and no browser, so it makes no new live DOM, keyboard, or assistive-technology claim ([267-01-SUMMARY.md](267-01-SUMMARY.md)).

---

## Files Audited

- Phase contract and execution evidence: [267-UI-SPEC.md](267-UI-SPEC.md), [267-01-PLAN.md](267-01-PLAN.md), [267-CONTEXT.md](267-CONTEXT.md), [267-01-SUMMARY.md](267-01-SUMMARY.md), [267-REVIEW-DISPOSITION.md](267-REVIEW-DISPOSITION.md), [267-PATTERNS.md](267-PATTERNS.md), [267-RESEARCH.md](267-RESEARCH.md), prior [267-UI-REVIEW.md](267-UI-REVIEW.md).
- Project and product guidance: [AGENTS.md](../../../../AGENTS.md), [operator-language-and-journey-curation.md](../../../conventions/operator-language-and-journey-curation.md), [BRAND.md](../../../../brand/BRAND.md), [brand.json](../../../../brand/brand.json), [asset guide](../../../../brand/assets/README.md).
- Production UI: [export_status_live.ex](../../../../lib/threadline/operator_surface/live/export_status_live.ex), [export_status_live/components.ex](../../../../lib/threadline/operator_surface/live/export_status_live/components.ex), [display.ex](../../../../lib/threadline/operator_surface/ui/display.ex), [unsupported.ex](../../../../lib/threadline/operator_surface/unsupported.ex), [wrapper.ex](../../../../examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/wrapper.ex).
- Style tokens and rules: [01_tokens.css](../../../../lib/threadline/operator_surface/style/01_tokens.css), [06_layout_primitives.css](../../../../lib/threadline/operator_surface/style/06_layout_primitives.css), [07_find_detail.css](../../../../lib/threadline/operator_surface/style/07_find_detail.css), [09_responsive.css](../../../../lib/threadline/operator_surface/style/09_responsive.css).
- Storybook and traceability: [export_job_history.story.exs](../../../examples/threadline_phoenix/storybook/components/data/export_job_history.story.exs), [denied.story.exs](../../../examples/threadline_phoenix/storybook/screens/exports/denied.story.exs), [operator_export_status.story.exs](../../../../examples/threadline_phoenix/storybook/user_flows/operator_export_status.story.exs), [Data index](../../../../examples/threadline_phoenix/storybook/components/data/_.index.exs), [User Flows index](../../../../examples/threadline_phoenix/storybook/user_flows/_.index.exs), [operator journey inventory](../../../../examples/threadline_phoenix/e2e/support/operator-journey-inventory.json), [source/catalog owner](../../../../examples/threadline_phoenix/e2e/support/operator-route-evidence.test.ts).
- Behavior proof source: [Storybook story tests](../../../../examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs), [mounted Export tests](../../../../test/threadline/operator_surface/live/export_status_live_test.exs).

### Recommendation Count

- Priority follow-ups: 3 (visual validation gaps; no confirmed implementation fix remains)
- Minor recommendations: 0
