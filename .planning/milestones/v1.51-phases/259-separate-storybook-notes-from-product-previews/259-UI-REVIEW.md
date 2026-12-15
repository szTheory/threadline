# Phase 259 — UI Review

**Audited:** 2026-11-19
**Baseline:** Approved Phase 259 design contract plus Threadline's standing Storybook catalog requirements
**Screenshots:** Captured — reused Phase 259 final after-state artifacts; no recapture
**Interaction captures:** off

## Scope and Evidence Limits

- The reviewed after-state is the reviewfix-20261117 capture set. Its receipts bind the 14 story routes to source revision af16adba, served assets, and the local app on port 4231. The Phase 259 review-fix report records 728 matching source digest comparisons for that revision.
- Coverage has explicit initial-scroll captures at 320×900 and 375×900 in both native Storybook light and dark modes. The product preview stays dark. Device scale factor, visual viewport scale, and CSS zoom are 1; the status and complete heading fit at scroll top; document width has no overflow. Browser chrome zoom is unobservable and is not inferred.
- The other story captures show 320×900 and 1280×900 scenes, with responsive receipts covering 320, 375, 768, and 1280 widths. Many are deliberate lower-content views rather than first paint: for example, Data Display records the Storybook scroll container at 1309px before the lower-content capture and 1484px after it. These images do not establish the catalog's initial viewport or first-view hierarchy.
- The current worktree is later than the audited snapshot (31a11ef6, with Phase 260/261 work). This review scores the source-bound Phase 259 snapshot, not the later checkout. The generic interaction-capture workflow was off; existing Phase 259 Modal and Drawer open-state images were inspected, but they prove local preview states only.

## Pillar Scores

| Pillar | Score | Key Finding |
|--------|-------|-------------|
| 1. Copywriting | 2/4 | WARNING: several component and state docs name fixture families but omit canonical fixture or proof references. |
| 2. Visuals | 2/4 | WARNING: the page titled “Button” presents a large transaction composition with many unrelated primitives. |
| 3. Color | 4/4 | PASS: the product preview keeps its dark brand theme across both native Storybook shell modes. |
| 4. Typography | 4/4 | PASS: measured Coverage heading metrics match the approved responsive type contract. |
| 5. Spacing | 4/4 | PASS: existing spacing tokens and narrow count reflow are retained without document overflow. |
| 6. Experience Design | 2/4 | WARNING: a static Data Display scene exposes an active route link and an enabled no-op download button. |

**Overall: 18/24**

## Top 3 Priority Fixes

1. **Remove or correct Data Display's static route and download affordances** — “Open” leaves the story through a route built from placeholder row keys, while “Download current view” is enabled but inert — render a visibly non-operative sample or link only from a mounted story using a real supported fixture.
2. **Split the Button mega-story into native component stories** — the current page makes the button examples hard to find among unrelated controls and state samples — create individually named component stories and keep cohesive groups in separate stories. Phase 260/261 already carry this catalog work.
3. **Complete canonical provenance in native story documentation** — readers cannot trace several component/state examples to their fixture or proof — add the canonical fixture/source/proof references for each story, and explicitly state when a route or job does not apply.

## Detailed Findings

### Pillar 1: Copywriting (2/4)

- **WARNING — Provenance is incomplete in multiple component/state story docs.** The approved contract asks each story to keep route/job/fixture identifiers, provenance, and static limits in PhoenixStorybook documentation (259-UI-SPEC.md:90). Coverage meets this with the exact required summary and mounted-route ownership note (operations/coverage_readiness.story.exs:7-12). The Button and Data Display docs instead refer to the Fixtures module, StressFixtures, and ugly-case names without canonical fixture, source, or proof references (primitives/button.story.exs:8-26; data_display/data_table.story.exs:8-26). Foundation, Forms, States, and several overlay docs use similar family-level provenance. Add traceable identifiers or an explicit component-only/no-route statement plus the relevant fixture references.
- **PASS — Coverage copy is accurate and matches the contract.** The visible summary says the example is static and not a host DB read; its expanded native documentation names the ordinary tracked-ready fixture, expected migration-history gap, and mounted /coverage owners. The 320/375 captures show the short summary before the verdict, without a duplicate Storybook note inside the product preview.

### Pillar 2: Visuals (2/4)

- **WARNING — The “Button” story lacks a button-focused visual hierarchy.** The captured 1280px scene (artifacts/after/reviewfix-20261117-primitive-1280-after-png) is titled “Button” but shows a full transaction page with primary/secondary/danger actions, status badges, a warning, a card/reference, spinner, stat tile, and pager. The source composes these in one preview (primitives/button.story.exs:32-90). This conflicts with the standing catalog rule for individual component stories and distinct group/screen stories (AGENTS.md:196-208), and the dense preview pushes the button examples into a page-level composition. Split the components into named stories; retain only a focused button variation set on this page.
- **Evidence limit:** only Coverage is captured at the initial scroll position in both shell modes. The remaining route captures intentionally inspect content lower in the story, so they support component readability and responsive behavior but not a claim that every story has a strong first paint.

### Pillar 3: Color (4/4)

- **PASS — Product and documentation-shell colors stay distinct.** Coverage screenshots show the Threadline preview dark in both native Storybook light and dark modes. The preview uses dark surfaces, readable light text, and a semantic ready indicator; the shell's cyan/purple controls remain PhoenixStorybook chrome. The Phase 259 CSS uses semantic tokens for verdict surfaces and status stripes (08_overlays_motion.css:544-639). The color scan's only authored literal in these styles is the brand's Signal Cyan correlation color (08_overlays_motion.css:481,486); no unintended accent spread was found.

### Pillar 4: Typography (4/4)

- **PASS — Coverage's rendered heading matches the approved metrics.** The shared title declares the Familjen heading role, strong weight, line height, and local tracking (08_overlays_motion.css:584-592); the ≤480px rule preserves the approved clamp (09_responsive.css:610-618). Final receipts measure 20px at 320px, 21.75px at 375px, and 28px at 768/1280px, with weight 600, line-height 1.2, and matching -0.01em tracking. The embedded Familjen, Geist, and IBM Plex Mono assets have matching served and local hashes in the Coverage inline-assets receipt.

### Pillar 5: Spacing (4/4)

- **PASS — The reviewed responsive layouts retain the existing spacing system.** The Coverage verdict uses the established --tl-space-* tokens and moves the third count card onto its own centered row at narrow widths. The 320/375 Coverage receipts report scrollWidth equal to clientWidth; the Data Display receipt records its table wrapper as intentional local horizontal scrolling, with no document-level overflow. The existing 12px space token is inherited and unchanged, as allowed by the UI contract.

### Pillar 6: Experience Design (2/4)

- **WARNING — Static product scenes still present operative-looking controls.** Data Display renders an enabled “Download current view” button with no event or destination (data_display/data_table.story.exs:89) and an “Open” anchor whose target uses fixture row keys such as row-1 (data_display/data_table.story.exs:31-62,122). The 320px capture shows the active “Open” link. A click can leave the static example for a route with a placeholder key, while the download button has no action. Replace these with non-operative samples or move navigation/download claims to mounted, fixture-backed stories. Other stories also show action-labeled controls, but their docs identify those as visual examples; the Data Display route link is the concrete navigation defect.
- **PASS — Static/live boundaries and state examples are otherwise explicit.** Coverage, Export, Retention, Modal, and Drawer documentation distinguish fixture rendering and local visibility controls from mounted authorization, data reads, refresh, downloads, focus, and mutations. Data State, Data Display, Export, and Retention include distinct loading, empty, error, unavailable, permission, and stale projections. The existing open Modal/Drawer images show local preview states only; no claim of mounted focus or host behavior is made from them.

## Files Audited

- Phase contract and records: 259-UI-SPEC.md, 259-SOURCE-AUDIT.md, 259-REVIEW-FIX.md, and 259-01 through 259-04 plans/summaries.
- Source snapshot at af16adba: examples/threadline_phoenix/storybook/operations/coverage_readiness.story.exs; primitives/button.story.exs; data_display/data_table.story.exs; forms/field.story.exs; states/data_state.story.exs; foundations/index.story.exs; overlays/disclosures.story.exs, drawer.story.exs, and modal.story.exs; groups/operator_groups.story.exs; patterns/operator_patterns.story.exs and acme_4521_transaction.story.exs; operations/exports.story.exs and retention.story.exs.
- Source and proof owners at af16adba: examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs; examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts; examples/threadline_phoenix/e2e/support/operator-route-evidence.test.ts; examples/threadline_phoenix/e2e/support/operator-journey-inventory.json.
- Shared design owners: lib/threadline/operator_surface/style/08_overlays_motion.css; lib/threadline/operator_surface/style/09_responsive.css; lib/threadline/operator_surface/live/coverage_live/components.ex; examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/wrapper.ex; examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/fixtures.ex.
- Visual evidence: the reviewfix-20261117 after-state screenshots, responsive-layout receipts, Coverage observation, process/source receipts, and inline-asset receipts under artifacts/after/.
- Brand baseline: brand/BRAND.md, brand/brand.json, and brand/assets/README.md.
