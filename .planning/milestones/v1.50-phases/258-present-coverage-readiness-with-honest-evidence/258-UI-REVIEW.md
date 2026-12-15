# Phase 258 — UI Review

**Audited:** 2026-11-17

**Baseline:** Approved Threadline Brand v1.0 and abstract 6-pillar standards; no phase UI-SPEC.md is present.

**Screenshots:** Reviewed the selected saved r12 top, metadata and verdict captures at 320, 375, 768 and 1280 CSS px (12 frames). No new captures were made.

**Interaction captures:** off (workflow.ui_interaction_capture=false).

This re-audit selects `p02-final-coverage-20261117-r12`. Its process/source receipt binds the Storybook route to revision `a1323cf24e76109645f0cab54c90af9baffd6159`, which includes the heading-role change in commit `51ec39cb`; the receipt recorded no dirty source paths. The r12 run reports two focused browser cases passed and 41 runner helper checks passed. This audit did not launch an app, browser or test.

The exact-served-assets receipt records the authored Threadline theme as dark and the Threadline inline CSS as an exact local match: 129,680 bytes, SHA-256 `bc34124a17f98852214644d91e47062250aeebb9ecd26cd1425c5b70ab927477`. The current source hashes for [08_overlays_motion.css](../../../lib/threadline/operator_surface/style/08_overlays_motion.css#L584) (`fb57ab1b8b76fc6da5c3ce632a3b5cc1ce4f99814ab0785df1615b991e863137`) and [09_responsive.css](../../../lib/threadline/operator_surface/style/09_responsive.css#L610) (`2cfdf8770baf24ba188a15386a98ee45eeaf36ebc2544422708bdb332a685a0d) match that packet. All four served approved WOFF2 faces matched local bytes: Familjen Grotesk 400–700 `5c2a822104a1c4d658b6f070043548efbe19243aff2aab567494877056527f17`, Geist 400–700 `9b6f5ff45b278c744b5f379a2c4ecbaf858a842b8eaf82ac8d21b699ca16c608`, IBM Plex Mono 400 `c36f509c0a8f9f85f29cb44bc8701d8a9e0b14c499e77a884f789ead7093a7ac`, and IBM Plex Mono 500 `a76f53ca6612e7b3828eec2311098675b7f9849ae4169a8bcef6302aec02a6c0`. PhoenixStorybook separately reported system mode with a light system scheme; the authored preview remained dark.

The observation receipt records 10/10 verdict text targets showable at every width, zero clipping ancestors, and zero document horizontal overflow. The metadata block fits fully in the Storybook scrollport at all four widths. The hidden-status negative control passed at 1280 px; it was not run at the other widths. Each viewport used DPR 1, CSS zoom 1 and visual viewport scale 1; managed-browser chrome zoom was not observable and is not inferred.

| CSS viewport | Top frame | Metadata frame | Verdict frame | Verdict in initial view |
|---:|---|---|---|---|
| 320 × 900 | [top](artifacts/after/p02-final-coverage-20261117-r12-coverage-story-320-top-png) | [metadata](artifacts/after/p02-final-coverage-20261117-r12-coverage-story-320-metadata-png) | [verdict](artifacts/after/p02-final-coverage-20261117-r12-coverage-story-320-png) | No; reachable by scrolling |
| 375 × 900 | [top](artifacts/after/p02-final-coverage-20261117-r12-coverage-story-375-top-png) | [metadata](artifacts/after/p02-final-coverage-20261117-r12-coverage-story-375-metadata-png) | [verdict](artifacts/after/p02-final-coverage-20261117-r12-coverage-story-375-png) | No; reachable by scrolling |
| 768 × 900 | [top](artifacts/after/p02-final-coverage-20261117-r12-coverage-story-768-top-png) | [metadata](artifacts/after/p02-final-coverage-20261117-r12-coverage-story-768-metadata-png) | [verdict](artifacts/after/p02-final-coverage-20261117-r12-coverage-story-768-png) | Yes |
| 1280 × 900 | [top](artifacts/after/p02-final-coverage-20261117-r12-coverage-story-1280-top-png) | [metadata](artifacts/after/p02-final-coverage-20261117-r12-coverage-story-1280-metadata-png) | [verdict](artifacts/after/p02-final-coverage-20261117-r12-coverage-story-1280-png) | Yes |

Receipts: [observation](artifacts/after/p02-final-coverage-20261117-r12-coverage-story-observation-json), [process and source](artifacts/after/p02-final-coverage-20261117-r12-operations-coverage-readiness-process-and-source-json), and [served CSS and font assets](artifacts/after/p02-final-coverage-20261117-r12-operations-coverage-readiness-inline-assets-json).

---

## Pillar Scores

| Pillar | Score | Key Finding |
|--------|-------|-------------|
| 1. Copywriting | 3/4 | Clear scope copy, but the required shared heading says “1 expected gaps” and keeps labels the brand glossary discourages. |
| 2. Visuals | 3/4 | The verdict is clear and reachable; it falls below the initial 320/375 px view. Advisory only; no clipping or overflow was found. |
| 3. Color | 4/4 | Dark neutral surfaces dominate; green is limited to the readiness signal and accompanied by text. |
| 4. Typography | 3/4 | Familjen is now selected for both Coverage headings, but the story’s standalone h2 still lacks explicit approved size and weight. |
| 5. Spacing | 4/4 | Token spacing keeps the count tiles balanced and the mobile 2+1 wrap centered, with no measured overflow. |
| 6. Experience Design | 4/4 | The fixed story is inert, identifies its fixture, and leaves real reads and actions to the mounted route. |

**Overall: 21/24**

No blocker was found. Copywriting, visuals and typography findings are **WARNINGS**; none break completion of the static story’s stated task.

---

## Top 3 Priority Fixes

1. **Raise the verdict in the mobile first view (advisory)** — at 320 and 375 px, the first viewport ends in the story context before the verdict — shorten repeated heading/context copy or move the preview higher while retaining the fixture and operational boundary.
2. **Apply the full heading role to the story h2** — its current rule selects Familjen but leaves the rest to browser defaults — use the approved size, weight, line-height and tracking, and extend the source contract to protect those declarations.
3. **Reconcile the shared verdict copy through its contract** — “1 expected gaps excluded” is grammatically awkward and “Covered”/“Expected gaps” conflicts with the glossary — update the shared presenter, its exact-copy tests and the vocabulary together when that shared wording contract changes.

---

## Detailed Findings

### Pillar 1: Copywriting (3/4)

**WARNING —** The story uses plain language to name the static fixture, explain the `schema_migrations` gap, state that its counts do not describe the host database, and identify the mounted Coverage route as owner of selection, authorization, reads, refresh and remediation ([story copy](../../../examples/threadline_phoenix/storybook/operations/coverage_readiness.story.exs#L9), [visible boundary](../../../examples/threadline_phoenix/storybook/operations/coverage_readiness.story.exs#L31)). Route/job and fixture/state references remain explicit and readable in the metadata frames at each width.

The shared verdict’s exact heading is “Ready for tracked tables in public: 3 covered, 1 expected gaps excluded.” Its singular count paired with “gaps” is awkward, and “Covered” / “Expected gaps” use words the approved glossary discourages for the “Audited table” concept ([shared wording and labels](../../../lib/threadline/operator_surface/live/coverage_live/components.ex#L23), [brand glossary](../../../brand/brand.json#L668)). The plan explicitly preserves the shared renderer wording and classes ([Plan 01 contract](258-01-PLAN.md#L92), [required heading](258-01-PLAN.md#L96)); changing it in this static slice would break that contract. This is a bounded copy-quality warning, not a task blocker.

### Pillar 2: Visuals (3/4)

**WARNING — advisory hierarchy only.** At 320 and 375 px the top frames show Storybook chrome, the page title and multi-line setup before the preview; the verdict is below the initial viewport. At 768 and 1280 px the top frames include the full verdict. Separate verdict frames show the complete 3/0/1 card at all widths, with the 2+1 count wrap centered on mobile and all three tiles in one row at wider widths ([responsive count alignment](../../../lib/threadline/operator_surface/style/09_responsive.css#L614)).

This is not clipping or an acceptance failure: the r12 receipt shows 10/10 targets showable at every width, zero clipping ancestors and 0 px horizontal overflow, and the route/job/fixture metadata fits the scrollport after scrolling. The first-view hierarchy remains a reasonable polish target because the primary readiness result is not immediately visible on the two narrowest screens.

### Pillar 3: Color (4/4)

**PASS —** In the authored preview, the dark base is the largest field, raised verdict/count surfaces form the secondary plane, and success green is confined to the status stripe/chip and its matching status role. The readiness chip also says “Ready for tracked tables,” so color is not the sole status cue ([surface palette](../../../lib/threadline/operator_surface/style/01_tokens.css#L59), [success tokens](../../../lib/threadline/operator_surface/style/01_tokens.css#L99), [verdict surface and status stripe](../../../lib/threadline/operator_surface/style/08_overlays_motion.css#L544)). This is a visual 60/30/10-style role check, not a pixel-area measurement. The exact served CSS receipt confirms the current token stylesheet bytes; no separate contrast calculation was performed.

### Pillar 4: Typography (3/4)

**WARNING —** The r10 finding that both Coverage headings inherited Geist is resolved. The shared verdict heading selects `--tl-font-heading`, the approved token resolves first to Threadline Familjen Grotesk, and the served Familjen WOFF2 bytes exactly match the local asset ([verdict rule](../../../lib/threadline/operator_surface/style/08_overlays_motion.css#L584), [heading token](../../../lib/threadline/operator_surface/style/01_tokens.css#L16), [heading size and weight tokens](../../../lib/threadline/operator_surface/style/01_tokens.css#L24), [brand heading role](../../../brand/brand.json#L482), [served-font receipt](artifacts/after/p02-final-coverage-20261117-r12-operations-coverage-readiness-inline-assets-json)). The new source contract verifies the heading-family declaration and rejects its removal or replacement ([source contract](../../../examples/threadline_phoenix/e2e/support/operator-route-evidence.test.ts#L984)).

One role is still only partially specified: `.tl-coverage-readiness-story > h2` selects the right family, but its rule sets no font size, line-height, weight or tracking ([story h2](../../../examples/threadline_phoenix/storybook/operations/coverage_readiness.story.exs#L23), [CSS rule](../../../lib/threadline/operator_surface/style/09_responsive.css#L610)). The approved heading role is Familjen Grotesk, 28 px, weight 600, line-height 1.2 and -0.01em tracking ([brand role](../../../brand/brand.json#L482), [size/weight tokens](../../../lib/threadline/operator_surface/style/01_tokens.css#L24)); the story h2 therefore falls back to browser heading defaults instead of declaring the full role. The verdict title itself uses the title-size and strong-weight tokens. No other font-family deviation was found in this slice.

### Pillar 5: Spacing (4/4)

**PASS —** The verdict uses the shared spacing scale for its 12 px internal gap, 16 px panel padding, and 8 px count gaps/padding ([verdict layout](../../../lib/threadline/operator_surface/style/08_overlays_motion.css#L544), [count layout](../../../lib/threadline/operator_surface/style/08_overlays_motion.css#L601), [spacing tokens](../../../lib/threadline/operator_surface/style/01_tokens.css#L5)). Each tile’s 120 px minimum lets two fit on the narrow screens; the third wraps below and centers under the first two. The receipt confirms no horizontal overflow or clipping at 320, 375, 768 or 1280 px. No arbitrary spacing override was found in the reviewed Coverage rules.

### Pillar 6: Experience Design (4/4)

**PASS —** This page intentionally presents only the deterministic `tracked-ready` fixture and has no operative controls. It states that the fixture does not establish host readiness, and keeps schema selection, real reads, refresh and remediation with the mounted route ([story boundary](../../../examples/threadline_phoenix/storybook/operations/coverage_readiness.story.exs#L31), [operational scope](../../../examples/threadline_phoenix/storybook/operations/coverage_readiness.story.exs#L34)). The story and mounted route share the production presenter; the r12 observation confirms status, heading, counts, next-step copy and boundary text remain showable. The fixed static slice does not model loading, error, empty or authorization states, which remain outside this story’s contract. No interaction states were captured because workflow interaction capture is off. No human-comprehension claim is made.

---

## Files Audited

- `AGENTS.md`
- `brand/BRAND.md`, `brand/brand.json`
- `.planning/phases/258-present-coverage-readiness-with-honest-evidence/258-01-PLAN.md`, `258-02-PLAN.md`, `258-01-SUMMARY.md`, `258-02-SUMMARY.md`, `258-COVERAGE-EVIDENCE.md`, and prior `258-UI-REVIEW.md`
- `examples/threadline_phoenix/storybook/operations/coverage_readiness.story.exs`
- `examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/wrapper.ex`
- `examples/threadline_phoenix/e2e/support/operator-route-evidence.test.ts`
- `lib/threadline/operator_surface/live/coverage_live/components.ex`
- `lib/threadline/operator_surface/style/01_tokens.css`, `02_base_shell.css`, `03_page_home.css`, `08_overlays_motion.css`, and `09_responsive.css`
- The selected r12 process/source, served-assets and observation receipts, and all 12 saved top, metadata and verdict screenshots linked above
