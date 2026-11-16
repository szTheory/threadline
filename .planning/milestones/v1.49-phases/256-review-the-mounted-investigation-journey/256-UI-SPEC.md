---
phase: "256"
slug: "review-the-mounted-investigation-journey"
status: verified
shadcn_initialized: false
preset: none
created: "2026-11-15"
---

# Phase 256 — UI Design Contract

> Review the existing mounted `job.acme-4521-investigation` journey: Home → Timeline → Transaction → History drawer → Row history. Keep this slice to visual review and bounded corrections that are visible in the mounted flow. Do not create another journey, new state catalog, or broad Admin redesign.

---

## Design System

| Property | Value |
|----------|-------|
| Tool | Manual — project-owned Threadline design system; no shadcn |
| Preset | Not applicable |
| Component library | In-repository `Threadline.OperatorSurface.UI` Phoenix components, packaged with `threadline@1.2.0` |
| Icon library | Existing Threadline inline icon component; add no decorative icons for this review |
| Font | Geist for reading, Familjen Grotesk for headings, IBM Plex Mono for IDs and exact values |

The approved source is [brand/BRAND.md](../../../brand/BRAND.md), [brand/brand.json](../../../brand/brand.json), [brand/tokens.json](../../../brand/tokens.json), and [brand/assets/README.md](../../../brand/assets/README.md). Dark is the default and light is a complete theme. Keep brand tokens and production styles as the source of truth; do not migrate or rename the design-token system in this phase.

### Component Inventory

Enumerated by `rg -n '^    def (detail_header|ref|full_value|value|card|stack|kv)\(' lib/threadline/operator_surface/ui/page.ex lib/threadline/operator_surface/ui/display.ex` — 7 components — `threadline@1.2.0` — 2026-11-15.

This source-backed list names existing components relevant to the selected journey. It is non-exhaustive, not a closed allowlist.

| Component | Import path | Notes |
|-----------|-------------|-------|
| `detail_header/1` | `Threadline.OperatorSurface.UI.Page` | Existing detail heading and metadata composition. |
| `card/1` | `Threadline.OperatorSurface.UI.Display` | Existing card surface; preserve production framing. |
| `stack/1` | `Threadline.OperatorSurface.UI.Display` | Existing section and content grouping. |
| `kv/1` | `Threadline.OperatorSurface.UI.Display` | Existing semantic key/value list and responsive behavior. |
| `ref/1` | `Threadline.OperatorSurface.UI.Display` | Existing references, copy affordance and full-value behavior. |
| `value/1` | `Threadline.OperatorSurface.UI.Display` | Existing exact-value and redaction-safe rendering. |
| `full_value/1` | `Threadline.OperatorSurface.UI.Display` | Existing disclosure for values that need one. |

The mounted screen owners remain `StartLive`, `TimelineLive`, `TransactionLive`, `RowHistoryLive`, and `RowHistoryComponent`; Storybook is only a static companion and is not evidence for their route behavior.

---

## Spacing Scale

Use the existing 4px-based scale for any new, local spacing decision. Retain spacing already owned by production components, including existing 12px, 20px, and 40px tokens; do not normalize tokens across the application.

| Token | Value | Usage |
|-------|-------|-------|
| xs | 4px | Inline labels and icon gaps |
| sm | 8px | Compact metadata and paired values |
| md | 16px | Content gutter and card padding |
| lg | 24px | Separation of related sections |
| xl | 32px | Separation of page context and detail content |
| 2xl | 48px | Major separation when already present in the owner |
| 3xl | 64px | Page-level separation only; not added to this compact journey |

Exceptions: none for new spacing. Preserve existing mounted layout and responsive rules; add no arbitrary spacing values or Storybook-only layout fixes to production views.

---

## Typography

Keep the four existing role sizes and two weights. Any value-size correction is conditional on the mounted surface reproducing the reviewed mismatch below.

| Role | Size | Weight | Line Height |
|------|------|--------|-------------|
| Body and descriptions | 16px Geist | Regular (400) | 1.55 |
| Metadata labels | 12px Geist | Semibold (600) | 1.2 |
| Page and section headings | 28px Familjen Grotesk | Semibold (600) | 1.2 |
| IDs and exact values | 13px IBM Plex Mono | Regular (400) | 1.5 |

The 12px/600 metadata labels use the current shared `--tl-weight-strong` production style. They are sentence-case transaction field keys such as `Ticket`, `Audit Action`, `Actor`, and `Correlation`, not the Brand's uppercase navigation-group or column-head label role. Keep these keys in title case and preserve the existing component-owned styling. The candidate mismatch from Phase 255 concerns metadata **values** rendering at 12px where the excerpt contract specifies 13px, not the size, weight, or capitalization of field labels.

Use tabular numerals for timestamp and numeric columns. Keep exact identifiers and field names monospace. Do not introduce font files, type scales, or weights in this phase.

---

## Color

The 60/30/10 split describes the restrained palette; do not fill the accent allocation decoratively. Keep operation and redaction meaning in visible words as well as their existing semantic tokens.

| Role | Value | Usage |
|------|-------|-------|
| Dominant (60%) | Dark `#0B1020`; light `#F7F9FC` | Existing application background |
| Secondary (30%) | Dark `#141B2D`; light `#FFFFFF` (`#EEF3FA` raised) | Existing cards, panels and rows |
| Accent (10%) | Dark Signal Cyan `#4EDFD1`; light Signal Cyan `#0B6F67` | Reserved for the canonical correlation reference when that treatment is confirmed in the mounted journey |
| Destructive | Not present | The selected read-only journey adds no destructive control |

Accent reserved for: `walk-acme-4521-close` only. Existing focus and link colors stay Thread Blue `#4F8CFF` in dark and Thread Blue Deep `#1557C0` in light. Never use Stitch Blue as text or color-only operation/status cues.

The approved light Signal Cyan is `#0B6F67`, while the current system-theme signal token is `#0F8F85` in `01_tokens.css`. Treat any correction as a narrow candidate only if the selected mounted correlation treatment needs it. Do not change global semantic tokens as part of a general brand migration; if a bounded correction cannot preserve other owners, record the mismatch and defer it.

---

## Copywriting Contract

| Element | Copy |
|---------|------|
| Existing primary Home action | `Open the timeline` — preserve its current label and destination |
| Existing record-history action | `Open row history` — preserve its current label and destination |
| Empty state | No new empty-state copy; the selected Acme #4521 fixture is populated. Preserve existing Home lookup empty/validation copy. |
| Error state | No simulated error copy; preserve existing mounted error and unavailable-state copy. |
| Destructive confirmation | None — no destructive action is part of this journey. |

Keep the ordinary fixture values and vocabulary from [Phase 254's story map](../254-scope-the-core-investigation-stories/254-STORY-MAP.md) and the [operator journey inventory](../../../examples/threadline_phoenix/e2e/support/operator-journey-inventory.json): ticket `Acme #4521`, correlation `walk-acme-4521-close`, actor `closer@acme.example.com`, action `ticket_replied_and_closed`, public reply `Thanks — we're closing this out.`, and `[REDACTED]`. Keep generated transaction and reply IDs runtime-resolved. Do not surface the excluded internal note or its canary. The seeded actor is not the signed-in support operator (`admin@example.com` is only the existing demo login recipe).

---

## Visual Goals and Change Ownership

| Journey surface | Visual contract | Source owner and limit |
|-----------------|-----------------|-----------------------|
| Home → Timeline | Preserve the existing lookup form names, populated result hierarchy, visible operation words, and committed query context. | `StartLive` and `TimelineLive`; no new search, route, or form behavior. |
| Transaction | Primary scan anchor: pair the `Audit Transaction` heading with correlation `walk-acme-4521-close`. Keep transaction, action, actor, event time, and action-recording time in a supporting hierarchy; make its two row changes, exact before/after values, and redaction legible. | `TransactionLive` plus existing `Page`/`Display` renderers and styles. Do not replace private route markup or extract a new page framework. |
| History drawer → Row history | Primary scan anchor: pair the Row History heading with its table and runtime-resolved record identity. Keep the history timeline, selected as-of state, and close/return control legible within the existing drawer. | `RowHistoryLive`, `RowHistoryComponent`, and existing overlay/responsive styles. Preserve dialog semantics and focus return; add no drawer lifecycle or route. |

Across Home, Timeline, Transaction, the drawer, and Row history, preserve a clear step heading and make the selected investigation context recognizable without flattening transaction/action/actor/row identity into one label.

### Bounded candidates from the Phase 255 audit

The [Phase 255 UI review](../255-storybook-the-core-investigation/255-UI-REVIEW.md) found that its static transaction excerpt placed Correlation after three other metadata rows and rendered it muted, although the approved Phase 255 contract paired the correlation with `Audit Transaction` as the visual anchor. It also found non-correlation `tl-kv__value` entries rendering at 12px where that contract specified 13px exact-value text (`08_overlays_motion.css:463–468`). These findings are candidates, not automatic live-route changes:

1. First confirm the same hierarchy or typography issue appears on the mounted Acme #4521 Transaction/History screens. If it only exists in the static story, keep it a story finding and do not change production UI here.
2. If present, correct only the selected journey owner and preserve the word-first hierarchy. The canonical correlation may receive the approved Signal Cyan in both themes; do not promote all references or operation states into accents.
3. Keep 13px exact-value typography scoped to the affected metadata values. Do not change every `tl-kv__value` owner or migrate global tokens without evidence that the broader change is bounded and covered.
4. If these constraints cannot be met with a narrowly owned change, document the finding for the rolling UI program instead of expanding this phase.

Likely source owners, only if a candidate is confirmed: `lib/threadline/operator_surface/ui/display.ex`, `lib/threadline/operator_surface/live/transaction_live.ex`, `lib/threadline/operator_surface/style/06_layout_primitives.css`, `lib/threadline/operator_surface/style/08_overlays_motion.css`, and, only for an isolated theme correction, `lib/threadline/operator_surface/style/01_tokens.css`. `09_responsive.css` is in scope only for a demonstrated clipping/reflow defect on these views. No other screens, global token cleanup, brand asset migration, route/API churn, animation, or new catalog is authorized by this contract.

---

## Interaction and Evidence Contract

### Mounted behavior owners

| Behavior | Existing owner | Required reading of its proof |
|----------|----------------|--------------------------------|
| Home correlation lookup to the committed Timeline filter | `examples/threadline_phoenix/e2e/tests/operator-earned-flows.spec.ts` — `Home correlation lookup lands on Timeline correlation filter` | This currently proves the entry step separately. The `Acme 4521 whole investigation` test begins at Timeline; join/chain these same-scenario owners or extend the existing owner before claiming one continuous Home-to-row-history journey. |
| Seeded Timeline → Transaction → history, exact values, copy keyboard activation, query restoration and safe return | `examples/threadline_phoenix/e2e/tests/operator-earned-flows.spec.ts` — `Acme 4521 whole investigation` | Use the ordinary fixture and runtime-resolved IDs. Keep the canonical transaction-origin history and UI-link return assertions; synthetic correlated-post tests are not Acme #4521 proof. |
| Drawer dialog semantics, keyboard focus and visible focus | `examples/threadline_phoenix/e2e/tests/operator-accessibility.spec.ts` — `keeps row-history drawer dialog semantics and visible focus` | Confirm the selected mounted owner still proves drawer entry/close focus behavior after any visual change. Preserve accessible names and unobscured focus. |
| Keyboard-only Timeline/filter/row/drawer transitions and query-backed route handoffs | `examples/threadline_phoenix/e2e/tests/operator-timeline-investigation-flow.spec.ts` | Supporting behavior owner only; its generated `posts` scenario is synthetic, not the ordinary Acme fixture. |
| Actual 200% browser-zoom row-history reachability | `examples/threadline_phoenix/e2e/tests/operator-earned-flows.spec.ts` — `Timeline-origin row history stays reachable at actual 200% zoom` | Preserve as an independent zoom behavior check; it is not a substitute for matched visual captures at their declared zoom. |

For the ordinary journey, retain real mounted LiveView routing, the existing authenticated demo host and scoped seed. Assert each step's URL/query and visible selected record; preserve keyboard navigation, accessible names, dialog semantics, visible focus, as-of state, close behavior, and safe return to the originating transaction or Timeline query. Do not infer authorization ownership beyond the example host or turn screenshots into behavior evidence.

### Matched visual evidence

Capture matched before/after evidence for the same ordinary `job.acme-4521-investigation` and route state, using the same isolated fixture materialization/history, route and query, application shell/content container, browser/project/version, viewport, DPR, theme, reduced-motion setting, and browser zoom. Capture the five journey checkpoints at the desktop review viewport; add responsive matched captures only for a confirmed changed owner at the narrow and shell-transition widths. Use both dark and light for any changed accent or theme-dependent style. Do not create a cross-product of unrelated states or use stress fixtures as ordinary evidence.

Bind each immutable half to its source revision and SHA-256 source manifest, test-source identity, seeded materialization/history hashes, selected runtime IDs, served CSS/font assets, route/state and query, condition record, screenshot bytes/hash, and capture time. Keep the baseline bytes separate from the implementation revision; do not overwrite either half after review. Preserve the independent review artifact against the exact before/after hashes.

The existing `operator-investigation-pair.ts` is a source-backed starting point: it validates the selected materialization, route/state/browser pairing and screenshot/source hashes. Its current capture contract is fixed to `desktop-chromium`, 1280×900, DPR 1, dark, and records browser zoom as `unverified`. Those receipts alone cannot establish a verified 100% zoom match, light-theme evidence, or narrow/breakpoint evidence. For any new condition, extend the existing receipt narrowly or record an additional immutable condition-specific pair. Set and read back **100% browser zoom** for every visual pair, and require both halves to measure/read back factor `1.0` successfully. The existing isolated zoom helper supports 200%; permit only the smallest extension needed to set and read back factor `1.0`. If 100% cannot be measured/read back, preserve the captures and their limitation, but do not count them as matched EVIDENCE-01 proof.

Responsive review is focused on existing relevant widths: 320/375 CSS px for phone layout and 767/768/769 CSS px around the known shell transition, with 1280 CSS px as the desktop reference. At changed owners, prove that the heading, correlation/actor values, operation and field labels, Before/After values, reply and redaction marker stay visible and reflow without clipping or root horizontal overflow. Keep the existing mounted journey/route checks at their registered viewport set; do not treat preview-root width as inner-content evidence.

### Review and limits

An independent whole-task review should report whether the ordinary task's next step and the hierarchy among transaction, action, actor, correlation, and row changes are visually reviewable. Bind the review to the captured source and evidence hashes and record findings and proof limits. An agent review, browser test, screenshot, contrast-token calculation, or automated accessibility check does not establish human comprehension or complete WCAG conformance.

The Phase 255 review was source/code-only: it had no mounted screenshots, real zoom, keyboard run, or whole-task review. Its retained 767/768/769 geometry measured only the Storybook preview root/direct child. Reuse those findings as inputs, not as Phase 256 visual acceptance. Mounted browser evidence does not by itself prove database integrity, host authorization correctness, all theme/viewport behavior, or operator comprehension; keep those claims with their existing proof owners or mark them unverified.

---

## UI Considerations

Applicable state considerations resolved: 2 covered, 1 backstop, 6 dismissed with scope reason.

| Category | Element(s) | Status | Resolution / Reason |
|----------|------------|--------|---------------------|
| Populated | Timeline, transaction, history drawer, row history | ✅ covered | Review only the existing ordinary populated Acme #4521 result and its two captured changes. |
| Overflow | Query context, identifiers, metadata and exact values | 🧪 backstop | Focused mounted responsive checks at the declared widths; values wrap and remain visible without root horizontal overflow. |
| Empty | Home lookup and result list | dismissed | The phase follows one successful populated ordinary fixture; existing empty-state owner remains authoritative. |
| Loading | Navigation and LiveView controls | dismissed | No new loading variant; preserve existing mounted navigation behavior and pending-state owner. |
| Error | Lookup, Timeline and history | dismissed | No simulated error in this successful journey; retain the existing error-state owners. |
| Partial | Transaction and history data | dismissed | No partial-data fixture or new semantics are introduced in this visual review. |
| Zero-one-many | Changes and history entries | dismissed | The ordinary fixture is already a populated two-change transaction; no count-state sweep is added. |
| Long-text | Stress values and identifiers | dismissed | Keep ordinary and stress fixtures separate; this phase adds no synthetic long-text case. |

---

## Registry Safety

| Registry | Blocks Used | Safety Gate |
|----------|-------------|-------------|
| None | None | Not applicable; no shadcn or third-party registry is used. |

---

## Checker Sign-Off

- [x] Dimension 1 Copywriting: PASS
- [x] Dimension 2 Visuals: PASS
- [x] Dimension 3 Color: PASS
- [x] Dimension 4 Typography: PASS
- [x] Dimension 5 Spacing: PASS
- [x] Dimension 6 Registry Safety: PASS
- [x] Dimension 7 Inventory Provenance: PASS

**Approval:** approved 2026-11-15 after the 7-dimension contract review.
