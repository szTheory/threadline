# Phase 260 — UI Review

**Audited:** 2026-11-19  
**Baseline:** Abstract six-pillar standards and the approved Threadline brand in [`brand/BRAND.md`](../../../brand/BRAND.md). A `260-UI-SPEC.md` is present in this worktree but remains `draft`; it was not treated as an approved contract.  
**Scope:** The Phase 260 Storybook sample of individual production components and meaningful variations. This review does not claim coverage of the complete Admin UI or its mounted routes and journeys.  
**Screenshots:** Retained responsive “after” evidence reviewed; no new captures were made.  
**Interaction captures:** off (workflow.ui_interaction_capture is false)

---

## Pillar Scores

| Pillar | Score | Key Finding |
|--------|-------|-------------|
| 1. Copywriting | 4/4 | Operator-specific labels and distinct empty/error messages; preview limits are explicit. |
| 2. Visuals | 2/4 | On narrow Storybook viewports, long documentation pushes component previews below the first screen. |
| 3. Color | 3/4 | The sampled UI uses the approved palette and semantic tokens, with two light-theme signal overrides hardcoded outside the token catalog. |
| 4. Typography | 2/4 | A CSS rule references an undefined caption token, and a responsive title uses an unscaled clamp value. |
| 5. Spacing | 4/4 | Layout spacing is token-led on a consistent 4px base; the only local sizing values found bound a Toast preview. |
| 6. Experience Design | 4/4 | Component variations cover important states and disclose where previews stop short of mounted behavior. |

**Overall: 19/24**

---

## Top 3 Priority Fixes

1. **Bring the component preview into the first mobile viewport** — browsing a component currently starts with documentation rather than the component — shorten repeated provenance and static-preview notes or place their detail after the preview while keeping the information available.
2. **Reconcile the type scale** — the undefined `--tl-font-size-caption` can cause inherited sizing, and the raw responsive clamp bypasses the named scale — define the missing semantic token and map the responsive title to a named role.
3. **Tokenize the light signal text color** — the hardcoded correlation color can drift from the approved light theme — introduce an explicit light signal-text token with the intended contrast value and use it in both light selectors.

---

## Detailed Findings

### Pillar 1: Copywriting (4/4)

The component sample uses task-specific labels such as “Refresh Timeline,” “Review Audit Action,” and “Prune old Audit Changes”; the icon button has an explicit accessible name. The empty-history and filtered-results messages explain different conditions and next steps. Error copy points operators to retry and check the relevant logs. The `Cancel` labels appear in modal/drawer dismissal contexts, not as generic page actions. See [`button.story.exs`](../../../examples/threadline_phoenix/storybook/components/actions/button.story.exs#L43), [`empty_state.story.exs`](../../../examples/threadline_phoenix/storybook/components/data/empty_state.story.exs#L41), and [`error_state.story.exs`](../../../examples/threadline_phoenix/storybook/components/data/error_state.story.exs#L41).

The stories distinguish fixture examples from live host operations, so labels such as refresh and prune do not falsely promise that the static preview issued a request. No copy fix is indicated for this sample.

### Pillar 2: Visuals (2/4)

**WARNING.** The retained 320px captures for Button, Input, Data Table, and Tooltip show long PhoenixStorybook documentation ahead of the component area. In the Button capture the sample only begins near the lower edge; the Input, Data Table, and Tooltip previews are not visible in the first captured viewport. The wide Data Table capture also shares the canvas with source code, reducing room for a dense table. This makes the component catalog slower to scan even though the captured responsive cases reported no horizontal overflow.

Evidence reviewed includes `artifacts/after/p260-09-task3-final-r6-20261118-components-actions-button-320-light-png`, `...components-forms-input-320-light-png`, `...components-data-data-table-320-light-png`, `...components-overlays-tooltip-320-light-png`, and `...components-data-data-table-1280-light-png`. Keep the component sample visually primary on phones, and give dense previews a wider or collapsible source pane on desktop. The approved palette and component treatments are otherwise recognizable in the retained dark/light views.

### Pillar 3: Color (3/4)

**WARNING.** The sampled style system is largely token-based: dark and light surfaces, text, borders, accent, and semantic status colors are defined in [`01_tokens.css`](../../../lib/threadline/operator_surface/style/01_tokens.css#L42), with light values defined separately at [lines 192–217](../../../lib/threadline/operator_surface/style/01_tokens.css#L192). The screenshots show neutral surfaces carrying most of the area, with blue actions/focus and semantic status colors used as accents; there is no broad primary-color wash.

The source scan found 99 color declarations in the canonical token file and two additional hardcoded `#0B6F67` values in [`08_overlays_motion.css`](../../../lib/threadline/operator_surface/style/08_overlays_motion.css#L480). Those overrides differ from the light `--tl-color-signal: #0F8F85` token. A distinct signal-text value may be needed for contrast, but it should be named in the token system rather than repeated inline.

### Pillar 4: Typography (2/4)

**WARNING.** The type families and core role values follow the approved brand: Geist for body text, Familjen Grotesk for headings, IBM Plex Mono for identifiers, with 12px labels, 13px dense text, 16px body, and 28px headings in [`01_tokens.css`](../../../lib/threadline/operator_surface/style/01_tokens.css#L15). The implementation has additional role aliases and a 32px display size. More concretely, [`04_controls.css`](../../../lib/threadline/operator_surface/style/04_controls.css#L357) refers to `--tl-font-size-caption`, which is not defined in the token catalog, and [`09_responsive.css`](../../../lib/threadline/operator_surface/style/09_responsive.css#L610) applies a raw `clamp(1.25rem, 5.8vw, 1.5rem)` to the coverage verdict title. Define the caption role and route that responsive title through a named token so component samples keep a predictable hierarchy.

### Pillar 5: Spacing (4/4)

The spacing tokens in [`01_tokens.css`](../../../lib/threadline/operator_surface/style/01_tokens.css#L5) use 4px increments from 4px through 48px; layout and control spacing reference those tokens. The only arbitrary-looking Storybook dimensions found are the Toast preview’s local width and minimum height, bounded against the viewport in [`toast.story.exs`](../../../examples/threadline_phoenix/storybook/components/overlays/toast.story.exs#L38). These size the showcase fixture rather than introduce a competing product spacing scale. No spacing fix is indicated in the audited sample.

### Pillar 6: Experience Design (4/4)

The sample exposes populated, loading, empty, error, and stale data-panel states; button and icon-button stories include actual disabled attributes. The empty and error stories use distinct, actionable copy. The modal story provides local open/close controls and a destructive confirmation example, while explicitly stating that host authorization, deletion, and mounted focus are outside this static preview. See [`data_panel.story.exs`](../../../examples/threadline_phoenix/storybook/components/data/data_panel.story.exs#L40), [`icon_button.story.exs`](../../../examples/threadline_phoenix/storybook/components/actions/icon_button.story.exs#L45), and [`modal.story.exs`](../../../examples/threadline_phoenix/storybook/components/overlays/modal.story.exs#L16).

That boundary is appropriate for this individual-component catalog: its static stories do not imply database reads, route changes, or destructive operations. Interaction screenshots were not captured because the workflow setting is off; this pillar is assessed from the story code and the phase’s retained browser verification evidence. The phase verification records 57/57 browser cases passing across the captured viewport/theme combinations. No experience-design defect was found in this sample.

---

## Files Audited

- Phase 260 plans and summaries `260-01` through `260-09`, plus [`260-VERIFICATION.md`](260-VERIFICATION.md) and [`260-VALIDATION.md`](260-VALIDATION.md).
- Component stories: `actions/button.story.exs`, `actions/icon_button.story.exs`, `data/data_panel.story.exs`, `data/empty_state.story.exs`, `data/error_state.story.exs`, `data/data_table.story.exs`, `forms/input.story.exs`, `overlays/modal.story.exs`, `overlays/tooltip.story.exs`, and `overlays/toast.story.exs`.
- Storybook preview wrapper and docs CSS: `examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/wrapper.ex`, `examples/threadline_phoenix/priv/static/assets/css/storybook.css`.
- Operator Surface styles: `01_tokens.css`, `04_controls.css`, `08_overlays_motion.css`, and `09_responsive.css`.
- Approved brand: `brand/BRAND.md`, `brand/brand.json`, and `brand/assets/README.md`.
- Retained Phase 260 responsive “after” screenshots under `artifacts/after/`.
