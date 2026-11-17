# Phase 258 — UI Review

**Audited:** 2026-11-17  
**Baseline:** Approved Threadline Brand v1.0 and abstract 6-pillar standards; no phase UI-SPEC.md is present.  
**Screenshots:** Reviewed the selected final r10 top, metadata and verdict captures at 320, 375, 768 and 1280 CSS px (12 frames total). No new captures were made for this review.  
**Interaction captures:** Off; this review covers the intentionally static story only.

The selected packet is [r10](artifacts/after/p02-final-coverage-20261116-r10-operations-coverage-readiness-process-and-source-json), bound to the final story and CSS source digests. Its [observation receipt](artifacts/after/p02-final-coverage-20261116-r10-coverage-story-observation-json) records all ten verdict targets, zero clipping ancestors and zero horizontal overflow at each width. Its [served-assets receipt](artifacts/after/p02-final-coverage-20261116-r10-operations-coverage-readiness-inline-assets-json) confirms the authored CSS and all four approved font files match local source bytes.

---

## Pillar Scores

| Pillar | Score | Key Finding |
|--------|-------|-------------|
| 1. Copywriting | 3/4 | Surrounding copy is clear; shared verdict vocabulary remains constrained by the phase's exact contract. |
| 2. Visuals | 2/4 | The verdict is clear when reached, but the initial 320/375 px view does not reach the main verdict card. |
| 3. Color | 4/4 | The authored preview uses the approved dark palette and pairs readiness color with text. |
| 4. Typography | 3/4 | Code metadata uses IBM Plex Mono; story and verdict headings still inherit Geist instead of Familjen Grotesk. |
| 5. Spacing | 4/4 | Token spacing and the centered mobile count wrap remain balanced, with no measured clipping or overflow. |
| 6. Experience Design | 4/4 | The ordinary fixture is explicitly static, inert and separated from mounted-route behavior. |

**Overall: 20/24**

---

## Prior Warning Disposition

| Earlier finding | R10 disposition |
|-----------------|-----------------|
| Copy used internal terms and unexplained metadata | **Partly improved.** Story copy explains the migration-history gap and static-fixture boundary. The new metadata frames show the complete route, job, fixture and state references at all four widths. The shared verdict's exact `Covered` / `Expected gaps` wording remains fixed by Plan 01. |
| Route/job/fixture identifiers used body type | **Resolved.** Values use `<code>` and the served IBM Plex Mono font. |
| Mobile first view lacked the verdict and the third tile was stranded left | **Partly improved.** The third tile is centered and the 320/375 metadata frames now show complete references. The top frames still place the verdict below the initial mobile viewport; the verdict is available in its dedicated lower frame and can be reached by scrolling. |
| Color, spacing and static boundary | **No remaining finding.** Authored theme, token spacing, centered count wrap and explicit ownership boundary hold in the selected final packet. |
| Heading-family mismatch | **Remains.** Source still leaves the story `<h2>` and shared verdict title on the Threadline root's Geist default, while the approved brand assigns Familjen Grotesk to headings. |

---

## Top 3 Priority Fixes

1. **Improve the initial mobile story hierarchy** — at 320 and 375 px, the first viewport ends before the verdict card — reduce repeated headings/context or move the preview higher while retaining required provenance and scope copy.
2. **Apply Familjen Grotesk to the story and verdict headings** — both currently inherit Geist — use the approved heading face in a coordinated style update.
3. **Resolve the verdict vocabulary only through its shared contract** — `Covered`, `Expected gaps` and the exact readiness heading conflict with preferred brand vocabulary, but Plan 01 requires preserving the shared renderer wording — keep this static slice compliant and coordinate a future shared presenter/test contract change if the vocabulary is revised.

---

## Detailed Findings

### Pillar 1: Copywriting (3/4)

**WARNING —** Story-only copy uses plain language: “Audit readiness for public tables,” explains the fixture is not the host app's database, labels route/job and fixture/state references, identifies `schema_migrations` as the table recording database migration history, and says that selection, authorization, reads, refresh and remediation belong to the mounted Coverage route ([story source](../../../examples/threadline_phoenix/storybook/operations/coverage_readiness.story.exs#L21)). The route/job and fixture/state references are fully readable in the r10 metadata frames at [320](artifacts/after/p02-final-coverage-20261116-r10-coverage-story-320-metadata-png), [375](artifacts/after/p02-final-coverage-20261116-r10-coverage-story-375-metadata-png), [768](artifacts/after/p02-final-coverage-20261116-r10-coverage-story-768-metadata-png) and [1280](artifacts/after/p02-final-coverage-20261116-r10-coverage-story-1280-metadata-png). At 320 px the long job reference wraps onto its own line but remains visible.

The shared verdict still uses “Covered” and “Expected gaps,” with the required heading “Ready for tracked tables in public: 3 covered, 1 expected gaps excluded.” Those phrases conflict with the approved glossary preference for “audited table,” but Plan 01 requires preserving the shared renderer's exact wording and classes ([contract](258-01-PLAN.md#L92), [heading](258-01-PLAN.md#L96); [brand glossary](../../../brand/BRAND.md#L481)). The story's explanation reduces ambiguity; changing the shared phrase is outside this static-story scope.

### Pillar 2: Visuals (2/4)

**WARNING —** The verdict card has a clear status, heading, count grouping and supporting instruction when shown. The lower verdict frames show the complete component, including the 2+1 count wrap at [320](artifacts/after/p02-final-coverage-20261116-r10-coverage-story-320-png), [375](artifacts/after/p02-final-coverage-20261116-r10-coverage-story-375-png), [768](artifacts/after/p02-final-coverage-20261116-r10-coverage-story-768-png) and [1280](artifacts/after/p02-final-coverage-20261116-r10-coverage-story-1280-png). At 320/375, the count wrap is centered; at 768/1280 all three tiles align in a row.

The initial top frames at [320](artifacts/after/p02-final-coverage-20261116-r10-coverage-story-320-top-png) and [375](artifacts/after/p02-final-coverage-20261116-r10-coverage-story-375-top-png) devote the first view to Storybook chrome, the page title and a multi-line explanation; the preview then begins, but the main verdict is below the fold. The [768](artifacts/after/p02-final-coverage-20261116-r10-coverage-story-768-top-png) and [1280](artifacts/after/p02-final-coverage-20261116-r10-coverage-story-1280-top-png) tops bring the verdict into the initial view. R10 fixes the earlier incomplete metadata view: a separate frame at each width shows the full route/job and fixture/state references. The [observation](artifacts/after/p02-final-coverage-20261116-r10-coverage-story-observation-json) further confirms 10/10 showable verdict targets, no clipping ancestors and 0 px horizontal overflow. These reduce concerns about truncation and reachability but do not fix the mobile first-view hierarchy; consolidate repeated heading/context or raise the preview on narrow screens while preserving the required scope copy.

### Pillar 3: Color (4/4)

The authored Threadline preview uses the approved dark theme: near-black background, raised graphite surfaces, fog text and muted metadata. The green readiness stripe/chip accompanies a visible “Ready” label rather than communicating status by color alone. Verdict surfaces use semantic CSS tokens ([tokens](../../../lib/threadline/operator_surface/style/01_tokens.css#L42), [verdict styles](../../../lib/threadline/operator_surface/style/08_overlays_motion.css#L544)). R10 records the authored Threadline theme as dark at all widths, separately from PhoenixStorybook's system/light mode. The served CSS has an exact local match and all four approved font files match local bytes ([served assets](artifacts/after/p02-final-coverage-20261116-r10-operations-coverage-readiness-inline-assets-json)). This score applies to the authored preview, not Storybook chrome. No separate contrast calculation was performed.

### Pillar 4: Typography (3/4)

**WARNING —** Route, job, fixture and state references use `<code>`, selecting IBM Plex Mono; the story markup and served-font receipt confirm this ([story](../../../examples/threadline_phoenix/storybook/operations/coverage_readiness.story.exs#L25), [code token](../../../lib/threadline/operator_surface/style/02_base_shell.css#L85), [served assets](artifacts/after/p02-final-coverage-20261116-r10-operations-coverage-readiness-inline-assets-json)). The two heading roles remain off-brand: the story's unclassed `<h2>` and `.tl-coverage-verdict__title` do not set `font-family`; the Threadline root defaults to Geist. The approved brand assigns Familjen Grotesk to page titles and section heads ([story](../../../examples/threadline_phoenix/storybook/operations/coverage_readiness.story.exs#L23), [verdict rule](../../../lib/threadline/operator_surface/style/08_overlays_motion.css#L584), [brand role](../../../brand/brand.json#L482)). The correct font bytes are served, but these headings do not select that face.

### Pillar 5: Spacing (4/4)

The verdict uses the existing spacing scale: 12 px internal gap, 16 px card padding, 8 px between count tiles, and 8/12 px tile padding ([verdict styles](../../../lib/threadline/operator_surface/style/08_overlays_motion.css#L544), [spacing tokens](../../../lib/threadline/operator_surface/style/01_tokens.css#L5)). The 120 px tile minimum produces a 2+1 wrap on narrow screens; responsive alignment centers the last tile. At wider widths all three tiles sit in one row. The r10 observation reports no clipping and no horizontal overflow at any reviewed width. No spacing issue remains in this static slice.

### Pillar 6: Experience Design (4/4)

The story intentionally represents only the ordinary `tracked-ready` fixture. It presents the “Ready” status in text, count values with labels, and a clear boundary that this fixture does not establish host readiness. It contains no operative controls; the copy assigns real selection, authorization, database reads, refresh and remediation to the mounted route ([shared presenter](../../../lib/threadline/operator_surface/live/coverage_live/components.ex#L14), [story](../../../examples/threadline_phoenix/storybook/operations/coverage_readiness.story.exs#L21)). The phase evidence also keeps the static story separate from mounted-route proof and scopes its claims to the fixture ([scope limits](258-COVERAGE-EVIDENCE.md#comparability-and-scope-limits)).

Loading, error, empty and authorization states are not represented here by design and remain outside this bounded static review. No interaction capture, keyboard/screen-reader audit, alternate browser/theme check, contrast calculation or human-comprehension study was performed; this is not a comprehensive accessibility audit.

---

## Files Audited

- `AGENTS.md`
- `brand/BRAND.md`, `brand/brand.json`, `brand/assets/README.md`
- `.planning/phases/258-present-coverage-readiness-with-honest-evidence/258-01-PLAN.md`, `258-01-SUMMARY.md`, `258-02-PLAN.md`, `258-VALIDATION.md`, `258-COVERAGE-EVIDENCE.md`
- `lib/threadline/operator_surface/live/coverage_live/components.ex`
- `examples/threadline_phoenix/storybook/operations/coverage_readiness.story.exs`
- `examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/fixtures.ex`
- `lib/threadline/operator_surface/style/01_tokens.css`, `02_base_shell.css`, `08_overlays_motion.css`, `09_responsive.css`
- All 12 selected r10 top, metadata and verdict captures at 320, 375, 768 and 1280 px; r10 story observation, process/source and served-assets receipts
