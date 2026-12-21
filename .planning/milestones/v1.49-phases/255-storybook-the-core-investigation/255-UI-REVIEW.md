# Phase 255 — UI Review

**Audited:** 2026-11-15  
**Baseline:** Approved `255-UI-SPEC.md`, with `brand/` v1.0 as the identity source  
**Screenshots:** Not captured (code-only audit; the ignored proof set has breakpoint geometry JSON, not page screenshots)  
**Interaction captures:** off (`workflow.ui_interaction_capture=false`)

This review did not launch an app, test, browser, real zoom, clipboard action, or foreground UI. The scores assess the static Storybook composition against its contract and the source-owned styles. They do not assess the full operator task.

---

## Pillar Scores

| Pillar | Score | Key Finding |
|--------|-------|-------------|
| 1. Copywriting | 4/4 | Exact approved copy and values; static behavior limits are documented. |
| 2. Visuals | 2/4 | The required header/correlation focal pair is not reinforced; correlation is last in metadata and has no distinct styling. |
| 3. Color | 2/4 | Correlation stays muted instead of using the reserved Signal Cyan accent; the light signal token also differs from the contract. |
| 4. Typography | 3/4 | The three non-correlation metadata values render at 12px, while the contract specifies 13px for exact values. |
| 5. Spacing | 4/4 | Composition uses shared stack and key/value styles; no local spacing values were added. |
| 6. Experience Design | 3/4 | Static scope is respected, but mounted behavior, content reflow, and operator comprehension remain unproven. |

**Overall: 18/24**

---

## Top 3 Priority Fixes

1. **Make the correlation reference the specified visual anchor** — it currently inherits muted text and appears after Ticket, Audit Action, and Actor — apply a correlation-specific style through the shared renderer using the approved dark and light values, and place the reference where it reads with the Audit Transaction heading.
2. **Align metadata value typography with the contract** — Ticket, Audit Action, and Actor are all exact values but inherit 12px from `tl-kv__value` — update the shared metadata value role to the specified 13px IBM Plex Mono without adding story-local overrides.
3. **Complete the Phase 256 evidence** — this review has no page screenshots or mounted interaction evidence — capture matched whole-page dark/light views and content behavior at narrow and shell-breakpoint widths, then review the mounted journey, keyboard/accessibility behavior, and operator comprehension.

---

## Detailed Findings

### Pillar 1: Copywriting (4/4)

- **PASS:** The page title, description, detail heading, change heading, labels, operation words, and ordinary values match the contract. `INSERT`, `UPDATE`, `Before`, `After`, and `[REDACTED]` remain text labels. The fixture excludes the private note and generated row/transaction IDs. See `examples/threadline_phoenix/storybook/patterns/acme_4521_transaction.story.exs:8-26,38-50,54-84` and `examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/fixtures.ex:91-117`.
- **PASS:** The story documentation says IDs resolve at runtime and explicitly disclaims route, authorization, query, database, clipboard, focus, and mutation behavior. It makes no copy-success claim. The existing test source asserts those documentation markers and rejects a `Copied` message at `examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs:452-485`.
- No generic CTA, empty-state, or error copy is needed for this always-populated static excerpt; adding those variants would conflict with the contract.

### Pillar 2: Visuals (2/4)

- **WARNING:** The contract names `Audit Transaction` paired with the correlation reference as the first scan point. The story puts Correlation fourth, after Ticket, Audit Action, and Actor, and the reference has no distinct visual treatment. The structure is at `examples/threadline_phoenix/storybook/patterns/acme_4521_transaction.story.exs:41-51`; the ordering weakens the required focal pair.
- **WARNING:** No whole-page screenshot was available, so rendered scale, card density, alignment, and dark/light hierarchy are unverified. The retained geometry receipt measures the preview root and its direct child only. It cannot confirm the actual transaction excerpt is balanced or that its values remain visible.
- The source does provide a deliberate semantic order: page context, record heading and metadata, then Audit Changes (`examples/threadline_phoenix/storybook/patterns/acme_4521_transaction.story.exs:36-56`). The focal point and rendered treatment still need correction/evidence.

### Pillar 3: Color (2/4)

- **WARNING:** The story passes `kind="correlation"`, but `UI.Display.ref/1` renders the value as `.tl-secondary-ref` without a kind-specific class, and the shared `.tl-secondary-ref` style sets `color: var(--tl-color-muted)`. The correlation therefore does not receive the reserved Signal Cyan accent. See `examples/threadline_phoenix/storybook/patterns/acme_4521_transaction.story.exs:45-50`, `lib/threadline/operator_surface/ui/display.ex:171-190`, and `lib/threadline/operator_surface/style/06_layout_primitives.css:625-645`.
- **WARNING:** The contract and approved brand specify light Signal Cyan `#0B6F67` (`255-UI-SPEC.md:88-91`, `brand/BRAND.md:352-354`), while the existing light-theme token is `#0F8F85` (`lib/threadline/operator_surface/style/01_tokens.css:192-216`). If the correlation accent is enabled through that token, it will still miss the approved light value.
- The story adds **0** direct hex/RGB colors and uses the existing semantic operation modifiers for Insert and Update (`examples/threadline_phoenix/storybook/patterns/acme_4521_transaction.story.exs:63-66`). The dominant background and surfaces remain token-owned; no decorative accent use was introduced.

### Pillar 4: Typography (3/4)

- **WARNING:** The approved roles specify metadata labels at 12px and IDs/exact values at 13px. The shared `tl-kv__value` rule sets every metadata value to the label size, 12px; this affects Ticket, Audit Action, and Actor. The correlation reference itself uses the 13px dense monospace role. See `255-UI-SPEC.md:67-76`, `lib/threadline/operator_surface/style/08_overlays_motion.css:457-468`, and `lib/threadline/operator_surface/style/06_layout_primitives.css:625-635`.
- The composition uses four source-defined sizes (12, 13, 16, 28px) and two weights (400, 600); it adds no local font-size or weight overrides. Page and record headings use the existing heading styles, while values and references use monospace styles.

### Pillar 5: Spacing (4/4)

- **PASS:** The story delegates grouping to `UI.Display.card/stack/kv`; stack gaps are selected through the shared `section` and `stack` variants (`examples/threadline_phoenix/storybook/patterns/acme_4521_transaction.story.exs:39-40,54-57,70-87`). The added responsive CSS only resets the preview shell grid and spans its direct child; it adds no padding, margin, gap, or arbitrary spacing value (`lib/threadline/operator_surface/style/09_responsive.css:244-251`).
- The existing `tl-kv` rules use tokenized gaps/padding and switch from stacked keys to the two-column layout at the shell breakpoint. The recorded geometry confirms wrapper/direct-child widths of 735/735px at 767px, 488/488px at 768px, and 489/489px at 769px. This does not verify inner content spacing or overflow.

### Pillar 6: Experience Design (3/4)

- **PASS within static scope:** The excerpt is populated and read-only by design. It avoids simulated loading/error/empty variants, forms, story-owned events, and navigation. The recorded ExUnit contract asserts the selected values, unique IDs, absence of event attributes/forms/links, and absence of a copy-success claim (`examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs:410-458`). `255-VALIDATION.md:43-55` records the prior focused tests and selected geometry case as passing; this audit did not rerun them.
- **WARNING:** The `Copy correlation id` label and script-gated control are source-present, but no interaction capture or mounted check establishes clipboard success, focus behavior, keyboard use, or accessibility in context. The geometry case measures only the preview root and its direct child at 767/768/769px (`examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts:89-145`).
- **WARNING:** This evidence does not establish inner content wrapping/clipping at those widths, the mounted investigation flow, or whether an operator understands the excerpt. Those broader checks belong to Phase 256 as stated by the contract (`255-UI-SPEC.md:128-154`).

---

## Evidence Limits

- **No page screenshots:** the review cannot establish first-paint layout, rendered contrast, whole-page density, or light-theme appearance.
- **Geometry only:** the retained JSON proves preview-root/direct-child widths at 767/768/769px. It does not measure metadata, change rows, value wrapping, horizontal overflow, or clipping.
- **No mounted flow:** route/query behavior, authorization, focus return, keyboard/accessibility, actual clipboard completion, and mutation behavior remain unverified here.
- **No operator comprehension evidence:** the static composition and source contracts do not show whether support staff can complete or understand the investigation task.

Phase 256 owns the broader mounted, responsive, accessibility, visual, and whole-task evidence.

## Files Audited

- `brand/BRAND.md`
- `brand/brand.json`
- `brand/assets/README.md`
- `.planning/phases/255-storybook-the-core-investigation/255-UI-SPEC.md`
- `.planning/phases/255-storybook-the-core-investigation/255-CONTEXT.md`
- `.planning/phases/255-storybook-the-core-investigation/255-01-PLAN.md`
- `.planning/phases/255-storybook-the-core-investigation/255-01-SUMMARY.md`
- `examples/threadline_phoenix/storybook/patterns/acme_4521_transaction.story.exs`
- `examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/fixtures.ex`
- `examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/wrapper.ex`
- `examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs`
- `examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts`
- `examples/threadline_phoenix/e2e/support/operator-journey-inventory.json`
- `lib/threadline/operator_surface/ui/display.ex`
- `lib/threadline/operator_surface/ui/page.ex`
- `lib/threadline/operator_surface/presentation.ex`
- `lib/threadline/operator_surface/style/01_tokens.css`
- `lib/threadline/operator_surface/style/03_page_home.css`
- `lib/threadline/operator_surface/style/06_layout_primitives.css`
- `lib/threadline/operator_surface/style/07_find_detail.css`
- `lib/threadline/operator_surface/style/08_overlays_motion.css`
- `lib/threadline/operator_surface/style/09_responsive.css`
- `.planning/phases/255-storybook-the-core-investigation/255-VALIDATION.md`
- Ignored geometry receipts: `examples/threadline_phoenix/tmp/phase-255/storybook-geometry-final-current-source.json` and `storybook-geometry-planned-baseline.json`
