# v1.50 Storybook and brand direction: upstream sanity check

**Date:** 2026-11-16  
**Purpose:** Research handoff for the next OpenGSD milestone discussion. This is upstream research only; it does not select a milestone, change requirements, or create phases/plans.

## Recommendation

Continue the multi-milestone UI program, but do not repeat the Acme #4521 investigation pilot. The next milestone should establish a dependable, brand-correct PhoenixStorybook review surface and carry one bounded, still-missing operator job/category through it. First verify the current served revision and re-check the reported examples, because the screenshots in this discussion predate the cleanup commits.

Use the existing operator journey inventory to select the next supported job. The Exports job is a plausible first candidate because it already has a distinct JTBD and its Storybook page was among the reported problem views; confirm its current state and renderer fit before committing to it. A story is for the UI states its renderer can faithfully show. Keep route, query, authorization, database, download, and focus behavior with mounted owners. Do not fabricate a route/page story just to fill a catalog slot.

The milestone should deliver these bounded outcomes:

1. **Trust the preview first.** Confirm the running app serves the current checkout/assets at known viewport, zoom and theme. Re-check the reported pages after the November 15/16 fixes. Diagnose only defects that reproduce on the current revision; do not reopen already-fixed overlap/overlay issues based on pre-fix captures.
2. **Apply the approved brand through shared production styles.** Keep `brand/BRAND.md`, `brand/brand.json`, `brand/tokens.json`, and the provided font/logo assets authoritative. Reuse the existing font embedding and font-loading proof; verify the Storybook-served preview receives those fonts instead of re-embedding them. Check rendered dark/light brand roles and fix shared styles only where the approved rules and current product output differ. Keep the PhoenixStorybook tool chrome recognizable as tooling; brand the Threadline content and shared operator UI. Do not add a host-logo/white-label API or migrate the runtime token system without the already-required deliberate decision.
3. **Expand one real catalog slice.** Choose an existing supported job/state gap from `operator-journey-inventory.json`; use normal data for the ordinary story and separate stress cases. Prefer shared production renderers. Where the behavior depends on routing, `handle_params`, authorization, the database, or focus return, retain a mounted LiveView/browser owner instead of a static imitation.
4. **Keep verification focused and evidence-bound.** Use existing tests and browser tooling first. A screenshot must identify source revision, served assets, fixture/state, viewport, zoom and theme. Test visible content and local overflow, not only wrapper width. Do not add a permanent CI lane until its recurring defect coverage and runtime cost are measured.

Suggested milestone title for OpenGSD to refine: **Brand the Storybook foundation and complete the next operator UI slice.** This is a recommendation, not a milestone created or authorized by this memo.

## What the repository already establishes

- Phase 255 added one static Acme #4521 Transaction excerpt composed from shared production renderers. It deliberately did not simulate the full route, query, host scope, database reads, clipboard, focus or mutation behavior. See [Phase 254 story map](../phases/254-scope-the-core-investigation-stories/254-STORY-MAP.md), [Phase 255 summary](../phases/255-storybook-the-core-investigation/255-01-SUMMARY.md), and [Phase 255 UI review](../phases/255-storybook-the-core-investigation/255-UI-REVIEW.md).
- Phase 256 separately verified the mounted Acme investigation journey, selected keyboard/focus behavior, and matched dark/light desktop evidence. It explicitly does not establish all viewports, all states, full WCAG conformance, or operator comprehension. See [Phase 256 evidence](../phases/256-review-the-mounted-investigation-journey/256-EVIDENCE.md) and [Phase 256 UI review](../phases/256-review-the-mounted-investigation-journey/256-UI-REVIEW.md).
- The new brand source and assets are already present, and the canonical inventory records embedded-font and font-loading owners from Phase 250. The UI contract for Phase 256 kept the existing production token system and type scale; that phase was not a full brand migration. Reuse the existing font proof and verify it applies to the Storybook document before changing font plumbing. Check [brand/BRAND.md](../../brand/BRAND.md), [brand/brand.json](../../brand/brand.json), [brand/assets/README.md](../../brand/assets/README.md), and [the token parity test](../../test/threadline/brandbook_token_parity_test.exs) before any shared-token changes.
- The example app pins PhoenixStorybook 1.2.0, Phoenix 1.8.13 and LiveView 1.1.33 in `examples/threadline_phoenix/mix.lock`; use that version boundary when discussing Storybook capabilities. Current HexDocs show PhoenixStorybook 1.5.0, so newer APIs or examples must not be assumed to apply to this checkout.
- The issue screenshots were taken around 22:17–22:18 Eastern on November 15. Cleanup planning was committed at 23:16; the Storybook component/overlay fixes landed at 00:13 on November 16, followed by the bookkeeping close at 00:16. The fix touched the Data Table, Field, Operator Groups stories, feedback CSS and overlay component. Thus the screenshots are useful reports of the old defect, not proof of the current render. The `/operations/exports` screenshot was not directly edited by that content-specific fix, so it still deserves a fresh current-source inspection.
- The approved content job is plain and exact: show support staff who changed a record, what changed and when; preserve actual identifiers/timestamps and explicit words such as Insert, Update, Delete and Redacted. The palette should clarify meaning, not carry meaning alone.

The existing catalog inventory distinguishes several other operator jobs, including checking capture coverage, reviewing export jobs and configured retention. It also identifies Storybook as a development/test catalog over shared production components. Keep that inventory as the scope source rather than creating a competing screen list. The current operator journey inventory is at `examples/threadline_phoenix/e2e/support/operator-journey-inventory.json`.

## Upstream implementation guidance

### PhoenixStorybook and LiveView

The project is pinned to PhoenixStorybook 1.2.0. Its tagged code and release history should be treated as authoritative for this work: [PhoenixStorybook v1.2.0 story source](https://github.com/phenixdigital/phoenix_storybook/blob/v1.2.0/lib/phoenix_storybook/stories/story.ex), [v1.2.0 sandboxing guide](https://github.com/phenixdigital/phoenix_storybook/blob/v1.2.0/guides/sandboxing.md), and [release history](https://github.com/phenixdigital/phoenix_storybook/releases). The upstream model separates reusable component stories, page documentation, and child LiveView examples. A child example can mount/render/respond to events, but it cannot own `handle_params/3`; iframe isolation is available for content that needs a separate document. Use the narrowest form that preserves the behavior under review.

Storybook's current generic writing guidance makes the useful cross-framework point that a story records one rendered UI state, and distinguishes component examples from complete page compositions ([Storybook: Writing stories](https://storybook.js.org/docs/writing-stories)). Its React/TypeScript APIs do not transfer to PhoenixStorybook; transfer only the design principle. For Threadline, shared `UI.*` components are the safe static-story seam. Stateful flows stay in mounted LiveViews and browser tests.

The screenshots show overlay examples and multiple states, but modal correctness is an interaction/focus contract as well as a visual one. WAI-ARIA's modal-dialog pattern calls for focus to enter the dialog, tab to remain inside it, Escape to close, a visible close/cancel control, and focus to return to the opener ([WAI-ARIA APG: Dialog (Modal) Pattern](https://www.w3.org/WAI/ARIA/apg/patterns/dialog-modal/)). The current Threadline mounted dialog/focus owner should be reused; do not infer a production defect from an old Storybook overlay capture alone.

### Accessibility and rendering

- Ordinary page content should reflow at 320 CSS px without losing information or functionality; a genuinely two-dimensional data table may scroll within its own region. Cells still need to remain readable ([WCAG 2.2 Reflow](https://www.w3.org/WAI/WCAG22/Understanding/reflow.html)).
- Measure rendered text contrast where a color or token changes. WCAG 2.2 requires 4.5:1 for ordinary text and 3:1 for large text ([WCAG 2.2 Contrast Minimum](https://www.w3.org/WAI/WCAG22/Understanding/contrast-minimum.html)). The existing brand parity contract checks source tokens; it does not prove that a browser loaded the intended font or that every composed surface looks correct.
- For forms, keep a visible label tied to its control and actionable error text next to the invalid field; where a form has multiple errors, an error summary should lead to the fields. For data, use real table headers/captions when the content is tabular. These are focused component contracts, not grounds for claiming complete accessibility conformance.
- A preview can look correct while stale CSS/JS, theme, zoom, or browser context changes what is served. Bind visual evidence to the exact checkout and served assets and make sure the relevant content is visible in the capture. Storybook wrapper geometry alone does not establish inner-content wrapping or absence of clipping.

## Cross-project lessons that transfer

These are comparison evidence, not Threadline authority:

- **Accrue:** A complete component catalog and green checks can still leave an operator task incoherent. Start from one job, keep ordinary data distinct from stress data, and inspect source-bound captures that include the content under review. One Accrue report also found stale served Storybook assets; establish served revision before diagnosing CSS. Do not import its billing domain, React stack, fixtures, or owner-specific review waivers.
- **Sigra:** Token parity is not the same as rendered brand correctness. Check the actual font face and both rendered theme lanes; verify a planted review defect is truly in the artifact and detectable before trusting a new automated reviewer. Its lean local checks align with Threadline's no-new-dependency default.
- **Mailglass:** Roll out one job before scaling a catalog. Bind evidence to the actual CSS/JS, revision and fixture; ensure negative controls really exercise the detector. A false-green can result when a calibration defect never reaches the rendered artifact.
- **ExifCleaner:** Measure the current CI path before adding a recurring Storybook/browser lane. Its visual CI took about 365–388 seconds against a 400-second budget; that is a caution to measure Threadline's own cost, not a target to copy.
- **Fablebook:** Jobs-first, small-to-large review is a useful design idea. Its workbench remains unreleased and only its mount path is proven, so it is not an adoption basis or architecture template.

These comparisons support a small, evidence-backed rollout: no React migration, no new Storybook abstraction/dependency, no duplicated inventory, no broad screenshot matrix, and no recurring CI expansion without measured value.

## Decision points for downstream OpenGSD

1. Reconcile completed v1.49 review/cleanup before selecting the successor; the rolling roadmap currently describes v1.49 as awaiting maintainer review even though the review and quick cleanup have now occurred.
2. Select one remaining supported job/category from the canonical inventory. Exports is an evidence-backed candidate to inspect, not a predetermined answer.
3. Scope the brand work to the existing approved identity and production style owners. Explicitly separate Threadline content from PhoenixStorybook tool chrome, and defer any new host customization API.
4. Reuse the mounted tests, token parity check and current browser tooling. Add only the smallest missing proof after measuring its cost and confirming it detects the intended failure.

## Sources and evidence limits

This memo used the pinned dependency lock, existing Phase 254–256 artifacts, the approved brand files, the recent cleanup commits, sibling-project notes/phase evidence, and primary upstream documentation linked above. The November 15 screenshots were not recaptured in this research pass, and no tests or browser sessions were run. Therefore the note diagnoses the age of the screenshots and provides a scope recommendation; it does not certify the current Storybook output or select the next milestone.

Sibling comparison pointers for a future reviewer: Accrue `.planning/notes/2026-11-10-admin-design-review-program-proposal.md` and `.planning/notes/2026-11-11-admin-review-iteration-efficiency.md`; Sigra phases 261-06/07/08; Mailglass Phase 182; ExifCleaner commit `da7deab`; Fablebook `.planning/notes/2026-11-09-admin-storybook-systematic-review.md`.
