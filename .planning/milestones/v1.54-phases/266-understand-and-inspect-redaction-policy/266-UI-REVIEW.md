# Phase 266 — UI Review

**Audited:** 2026-11-20
**Baseline:** Approved 266-UI-SPEC.md and Threadline brand/design-system contract
**Source baseline:** Product UI as of ecad6bb6 plus the reviewed Phase 266 Redaction story delta in 630205b6. Unrelated Phase 265 Actor History changes were excluded.
**Screenshots:** Not captured — code-only audit; browser/foreground limits are consumed and the live Chrome review is a separate handoff.
**Interaction captures:** off (workflow.ui_interaction_capture is false)

Rendered color and typography, 390×844 / 1440×900 layout and the 1280px transition, keyboard/focus operation, and browser accessibility were not freshly verified. Scores are based on source only and should be revisited during the existing live review.

## Pillar Scores

| Pillar | Score | Key Finding |
|--------|-------|-------------|
| 1. Copywriting | 3/4 | Exact scope/state copy is preserved, but the same match outcome has inconsistent section and row labels. |
| 2. Visuals | 3/4 | The screen stories now use the themed surface and document the expanded ordinary view; rendered output remains unverified. |
| 3. Color | 2/4 | Screen backgrounds now use the Threadline theme, but Signal Cyan remains a decorative success animation. |
| 4. Typography | 2/4 | The page lede and error alerts use the 12px label role where the contract calls for 16px body copy. |
| 5. Spacing | 3/4 | Spacing is token-based, though panels are 16px apart against the contract's 24px related-section spacing. |
| 6. Experience Design | 3/4 | Static outcome content is now accessible while its controls remain inert; keyboard/browser behavior was not freshly verified. |

**Overall: 16/24**

## Top 3 Priority Fixes

1. **Use body-sized explanatory copy** — the page lede and unavailable/invalid-schema alert text inherit the 12px label treatment — use the contract's 16px body size and 25px line height for paragraphs, retaining 12px for labels.
2. **Remove the decorative Signal Cyan sweep** — the success state uses the brand's correlation color for an unrelated animation described as “trust restored” — remove the sweep or use the labeled semantic success treatment.
3. **Normalize match labels** — the match section, row chip, and summary use three variants of configured/deployed wording — align the two short labels while preserving the distinct summary text.

## Detailed Findings

### Pillar 1: Copywriting (3/4)

- **WARNING — Match label varies by location.** The status heading says “Config matches deployed,” the row chip says “Deployed matches config,” and the posture heading says “Configured policy matches deployed trigger policy” (lib/threadline/operator_surface/live/policy_redaction_live.ex:22, :24, :471, :574). The meanings are recoverable in context, but the reversed/shortened labels add comparison work. Align the section and row wording.
- The exact current-trigger scope sentence remains adjacent to the summary (lib/threadline/operator_surface/live/policy_redaction_live.ex:501), and no-policy, unavailable, and invalid-schema remain distinct (:470, :450, :438). The guide describes the authorized task, recovery, and limits without claiming that Storybook performs them (examples/threadline_phoenix/storybook/user_flows/operator_redaction_inspection.story.exs:20).

### Pillar 2: Visuals (3/4)

- **RESOLVED — Screen stories use the app surface.** All six Redaction screen stories now pass surface="theme"; the wrapper's transparent override no longer applies. This addresses source-level surface selection, but the dark/light rendered appearance remains unverified.
- **RESOLVED — The expanded ordinary view is disclosed.** ordinary.story.exs documents that it opens table details to show field comparisons and that the mounted route starts collapsed. The curated story no longer implies that its expansion is the live initial state.
- Source hierarchy is sensible: title/lede, schema and refresh controls, posture summary, then status sections and native details. This is not a fresh rendered composition check.

### Pillar 3: Color (2/4)

- **RESOLVED — Screen stories select the themed surface.** Each Redaction screen now uses surface="theme" with theme_mode="storybook", leaving the selected dark/light Threadline background in place. This is source evidence only; the actual surface balance was not rendered or captured.
- **WARNING — Signal Cyan is decorative.** The success message gets a ::after sweep in --tl-color-signal, described in CSS as a “trust restored” animation (lib/threadline/operator_surface/style/09_responsive.css:69, :85, :90). The brand reserves Signal Cyan for correlation and says accents mark their assigned meaning rather than decorate. Remove the sweep or use a labeled semantic success treatment.
- Status words accompany the warning/success classes in the renderer (policy_redaction_live.ex:193, :210, :510, :515); color is not the only status cue.

### Pillar 4: Typography (2/4)

- **WARNING — Explanatory copy uses label typography.** The page lede maps to --tl-font-size-label and --tl-line-label (lib/threadline/operator_surface/style/03_page_home.css:281). The shared alert rule gives invalid-schema and unavailable messages the same 12px/1.2 treatment (lib/threadline/operator_surface/style/05_feedback.css:121). The UI-SPEC assigns ledes and explanatory/error paragraphs 16px body text at 1.55 line height; these task and recovery messages are therefore visually secondary.
- **WARNING — Host schema value is 12px.** The Redaction summary uses UI.Display.kv for Host schema (lib/threadline/operator_surface/live/policy_redaction_live.ex:505), and its shared value style sets 12px mono (lib/threadline/operator_surface/style/08_overlays_motion.css:467). The contract asks for 13px IBM Plex Mono for schema/table/field identifiers. Scope a Redaction override instead of changing all key/value components without review.
- Page/section headings use the declared 28px/600 role and table names use monospace. Font loading and rendered metrics were not checked.

### Pillar 5: Spacing (3/4)

- **WARNING — Result sections are tighter than the contract.** Shared .tl-section panels use margin-bottom: var(--tl-space-4), or 16px (lib/threadline/operator_surface/style/06_layout_primitives.css:395). The UI-SPEC declares 24px between related sections. Consider a 24px Redaction section gap if the live review confirms the groups feel crowded.
- The inspected controls, headers, and details use existing spacing tokens (lib/threadline/operator_surface/style/03_page_home.css:294; lib/threadline/operator_surface/style/07_find_detail.css:407, :466, :519); no arbitrary Redaction spacing was found. Actual rhythm was not measured.

### Pillar 6: Experience Design (3/4)

- **RESOLVED — Static outcome content remains accessible.** no-policy, unavailable, and invalid-schema stories no longer put inert on the whole preview; they pass static_preview=true to the production component, matching ordinary/drift/partial. The focused Storybook contract now checks for no inert ancestor plus inert forms/buttons/links and their expected counts. The tests were not run in this audit.
- **WARNING — Keyboard and browser accessibility are source-only here.** The live markup associates Host schema and the native select, uses native details/summary, and marks errors role="alert" (lib/threadline/operator_surface/live/policy_redaction_live.ex:203, :419, :450); shared styles define :focus-visible on controls and summaries (lib/threadline/operator_surface/style/02_base_shell.css:43). No keyboard/browser accessibility pass was run.
- Refresh feedback, retry guidance, and schema recovery are represented in source and guide. This code-only review does not assert a mounted behavior defect.

## Files Audited

- AGENTS.md; 266-UI-SPEC.md; 266-CONTEXT.md; 266-01/02/03-SUMMARY.md; 266-01/02/03-PLAN.md; 266-PRESENTATION-REVIEW.md
- lib/threadline/operator_surface/live/policy_redaction_live.ex
- examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/wrapper.ex
- examples/threadline_phoenix/storybook/screens/redaction/*.story.exs
- examples/threadline_phoenix/storybook/user_flows/operator_redaction_inspection.story.exs
- examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs (Redaction delta only)
- lib/threadline/operator_surface/style/01_tokens.css, 02_base_shell.css, 03_page_home.css, 05_feedback.css, 06_layout_primitives.css, 07_find_detail.css, 08_overlays_motion.css, 09_responsive.css
- brand/BRAND.md; brand/brand.json; brand/assets/README.md; DESIGN-SYSTEM.md

## Follow-up Verification

The focused Redaction Storybook follow-up passed after this source review: 2 selected state/story tests passed, 45 were excluded. The independent code reviewer found no issues in the final Redaction-only delta. This does not establish rendered light/dark balance, typography, viewport wrapping, keyboard focus, or browser accessibility; those remain part of the maintainer's live Chrome review.

## Superseded finding — 2026-11-22

The earlier warning about a small standalone host-schema value no longer applies to the
ordinary Redaction screen: that block has been removed, and table identifiers now
include the schema. The new ordinary-state markup was served, but a fresh visual audit
could not run because Chrome automation was unavailable and the local screenshot tool
could not launch a browser. Existing visual findings outside that schema block remain
unverified until the pending live review.
