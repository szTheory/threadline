---
phase: "255"
slug: "storybook-the-core-investigation"
status: approved
shadcn_initialized: false
preset: none
created: "2026-11-15"
reviewed_at: "2026-11-15"
---

# Phase 255 — UI Design Contract

> Visual and content contract for one static PhoenixStorybook excerpt of the ordinary Acme #4521 Support investigation. The installed PhoenixStorybook version is 1.2.0.

---

## Design System

| Property | Value |
|----------|-------|
| Tool | Manual — project-owned Threadline design system; no shadcn |
| Preset | Not applicable |
| Component library | In-repository `Threadline.OperatorSurface.UI` Phoenix components, packaged with `threadline@1.2.0` |
| Icon library | Existing Threadline inline icon component; no decorative icons in this excerpt |
| Font | Geist for reading, Familjen Grotesk for headings, IBM Plex Mono for IDs and exact values |

---

## Component Inventory

Enumerated by `rg -n '^    def (detail_header|ref|full_value|value|card|stack|kv)\(' lib/threadline/operator_surface/ui/page.ex lib/threadline/operator_surface/ui/display.ex` — 7 components — `threadline@1.2.0` — 2026-11-15.

This is a source-backed list of the existing renderers used or available to this composition, not a closed allowlist. The version is resolved from the root `mix.exs` `@version`, not a dependency range.

| Component | Import path | Notes |
|-----------|-------------|-------|
| `detail_header/1` | `Threadline.OperatorSurface.UI.Page` | Use for the Audit Transaction title and keyed metadata; it emits a semantic header and heading. |
| `card/1` | `Threadline.OperatorSurface.UI.Display` | Use the existing card surface for the bounded excerpt; do not create a new page frame. |
| `stack/1` | `Threadline.OperatorSurface.UI.Display` | Use existing section spacing for the header and change excerpt. |
| `kv/1` | `Threadline.OperatorSurface.UI.Display` | Use its `<dl>`, `<dt>`, and `<dd>` structure for metadata and before/after values. |
| `ref/1` | `Threadline.OperatorSurface.UI.Display` | Render `walk-acme-4521-close` as the canonical correlation reference. Keep its existing script-gated copy/full-value behavior. |
| `value/1` | `Threadline.OperatorSurface.UI.Display` | Render presentation tokens for exact before/after values, including the existing `[REDACTED]` token treatment. |
| `full_value/1` | `Threadline.OperatorSurface.UI.Display` | Use only when the selected shared value renderer needs its existing full-value disclosure; do not hide the short ordinary reply unnecessarily. |

---

## Spacing Scale

The composition's selectable spacing scale is exactly 4, 8, 16, 24, 32, 48, and 64px. Use these values for new spacing decisions in the Storybook composition:

| Existing token / reserved step | Value | Usage |
|-------------------------------|-------|-------|
| `--tl-space-1` | 4px | Inline label/value and operation/table gaps |
| `--tl-space-2` | 8px | Compact metadata and before/after pair spacing |
| `--tl-space-4` | 16px | Page gutter and card padding |
| `--tl-space-6` | 24px | Separation between the transaction identity block and Audit Changes |
| `--tl-space-8` | 32px | Separation between page context and the record excerpt |
| `--tl-space-12` | 48px | Major break between independent top-level story groups; unused inside this compact excerpt |
| Reserved step | 64px | Page-level separation outside the excerpt; unused inside this compact excerpt |

Use the matching existing Threadline token where available. Existing production component internals retain their source-owned spacing, including values outside this selectable scale. Do not override shared component spacing merely to conform to the composition scale. The 64px step is reserved and unused here, so no new spacing token is required.

---

## Typography

Use exactly the existing four sizes and two weights shown here. Preserve the shared component typography rather than adding local overrides.

| Role | Size | Weight | Line Height |
|------|------|--------|-------------|
| Body and description | 16px Geist | Regular (400) | 1.55 |
| Metadata labels | 12px Geist | Regular (400) | 1.2 |
| Transaction and section headings | 28px Familjen Grotesk | Semibold (600) | 1.2 |
| IDs and exact values | 13px IBM Plex Mono | Regular (400) | 1.5 |

Hierarchy is carried by the 28px record heading and 16px reading copy first, with metadata labels secondary through their compact role and muted treatment. Exact IDs use IBM Plex Mono and tabular numerals; the canonical correlation alone receives the reserved Signal Cyan accent. Keep these source-defined sizes and distinguish the roles through their existing typeface, color, labels, and placement rather than introducing local font-size overrides.

---

## Color

The 60/30/10 split is a composition guide, not a requirement to fill the accent budget. Preserve Threadline's restrained brand use of color and its dark-default, full light-theme palette.

| Role | Value | Usage |
|------|-------|-------|
| Dominant (60%) | Dark `Threadline Black` `#0B1020`; light `Paper` `#F7F9FC` | Story background, inherited from `.threadline-ui`. |
| Secondary (30%) | Dark `Graphite` `#141B2D` (raised `#1B253A`); light `Card White` `#FFFFFF` (raised `#EEF3FA`) | Existing card and panel surfaces only. |
| Accent (10% allocation) | Dark `Signal Cyan` `#4EDFD1`; light `Signal Cyan` `#0B6F67` | Use sparingly, only for the canonical correlation reference `walk-acme-4521-close`; do not fill the allocation decoratively. |
| Destructive | Not present | The excerpt has no destructive action. Do not add destructive controls or status styling. |

Accent reserved for: the correlation ID only. Preserve existing focus colors if the shared reference component renders a focusable copy control (`Thread Blue` `#4F8CFF` dark, `Thread Blue Deep` `#1557C0` light); focus color is not a status. If operation words appear, keep their words visible and use only the existing semantic tokens: Insert (dark `#5AE0A2` on `#10332B`; light `#136C47` on `#DDF2E8`), Update (dark `#8DB4FF` on `#14284F`; light `#1557C0` on `#DDE9FB`), and Redacted (dark `#F6C86B` on `#3A2A0A`; light `#8A5512` on `#FBEFD2`). Never encode operation or redaction meaning by color alone.

---

## Copywriting Contract

| Element | Copy |
|---------|------|
| Page title | `Acme #4521 Support investigation` |
| Page description | `Transaction · populated ordinary fixture` |
| Detail heading | `Audit Transaction` |
| Change group heading | `Audit Changes` |
| Metadata labels | `Ticket`, `Audit Action`, `Actor`, `Correlation` |
| Primary CTA | None — this is a read-only static excerpt. Do not add page-level action buttons. |
| Existing reference control label | `Copy correlation id` when the shared `UI.Display.ref/1` renders its script-gated control. Do not show a success claim or add story-specific clipboard behavior. |
| Empty state heading/body | Not represented — this page always renders its complete, populated two-change fixture. Do not add an empty variant here. |
| Error state | Not represented — the page does not load or submit data. Do not add a simulated error. |
| Destructive confirmation | None — there are no destructive actions. |

Use the exact ordinary values: ticket `Acme #4521`; Audit Action `ticket_replied_and_closed`; Actor `closer@acme.example.com`; Correlation `walk-acme-4521-close`; the `ticket_replies` insert has `body` from `(absent)` to `Thanks — we're closing this out.` and `internal_note_body` from `(absent)` to `[REDACTED]`; the `tickets` update has `status` from `open` to `closed`. Show the operation words `INSERT` and `UPDATE`, plus `Before` and `After`; the shared production styling may render operation words uppercase. Never include the internal note text or its seed canary.

The Storybook page documentation must state: “Transaction and reply IDs are resolved at runtime and are omitted here; the canonical correlation is the stable reference shown.” It must also state that this static composition does not establish route, authorization, query, database, clipboard, focus, or mutation behavior.

---

## Story Composition Contract

- Add one static PhoenixStorybook `:page` story in the existing `Patterns` branch. Follow the installed 1.2.0 API: implement `render/1` and leave `navigation/0` empty. Do not use a child-LiveView `:example` story.
- Use the existing `Storybook.Wrapper.threadline_preview/1` and `preview_section/1`. Default the preview to `dark`; keep the same content compatible with the wrapper's existing `light` theme. Do not add a theme selector or new theme mechanism.
- Keep one narrow composition: the page heading and description, one production detail header with the four metadata rows, and one two-change value excerpt. Use the shared card/stack/kv primitives for grouping and density. This is not a replacement application shell, route screen, timeline, drawer, or broad catalog.
- Primary visual anchor: the `Audit Transaction` record header paired with the canonical Correlation reference `walk-acme-4521-close`. Make this identity pair the first scan point; place `Audit Changes` beneath it as supporting content. Do not add decorative graphics or alter the bounded story scope.
- Keep hierarchy explicit: page context first; `Audit Transaction` as the record-level heading; `Audit Action`, `Actor`, and `Correlation` as separate metadata; `Audit Changes` below. Do not collapse the transaction and action into one label. The Actor shown is the seeded event actor, not the authenticated support operator viewing the story.
- Group the values into two Audit Changes: an `Insert` on `ticket_replies` and an `Update` on `tickets`. Use the existing `Presentation.operation_label/1` and `operation_modifier/1` semantics for visible operation words and their semantic colors. For each selected field, keep its field label and the `Before` and `After` labels visible. Do not rely on arrows, operation color, or redaction color to convey meaning.
- Use the existing Threadline text, surface, border, operation, and value tokens. Do not introduce decorative graphics, a new icon, a timeline thread, new CSS tokens, or new component markup that duplicates a production renderer.
- Render ordinary fixture projection data only. Do not use stress/group fixtures, the seed canary, the original internal note, fabricated UUIDs, or fixed reply/transaction primary keys. Put the fixture/job/story references in the story documentation and connect the story path to the existing `resource.storybook` entry and journey inventory; do not create a second coverage ledger.
- The static page may show the existing correlation copy control if `UI.Display.ref/1` renders it. It must not add event handlers, navigation, forms, route links, database reads, query state, authentication, mutations, or clipboard-success text. The component's visible `Copy` label is not evidence that copying succeeded.

### Responsive composition

Use the shared `tl-kv` responsive rules: stack each key above its value below 768px; use the existing two-column key/value layout at 768px and wider. Keep the overall composition one column at every width. Let correlation IDs and exact values wrap (`overflow-wrap:anywhere`); do not clip them, truncate them outside the shared reference renderer, or introduce horizontal scrolling. Keep the internal note marker legible in both themes. Phase 256 owns measured responsive checks and matched visual evidence; this contract specifies the intended reflow only.

Layout risk to resolve in planning: at 768px and wider, `09_responsive.css` makes `.threadline-ui` a two-column shell grid, while the Storybook wrapper uses that root without a live sidebar. Require a focused rendered-width/layout check first; this CSS observation alone does not establish that the current preview fails. If the check shows the story constrained to the shell's first track, add only a wrapper-scoped grid placement/reset for `data-threadline-storybook-preview`, preserving the live application shell and avoiding a new frame or token.

### Accessibility semantics

- Keep one page-context heading followed by the production `detail_header` heading and a subordinate `Audit Changes` heading.
- Use the shared key/value `<dl>` structure so metadata and fields have visible `<dt>` labels associated with `<dd>` values.
- Keep `Before` and `After` labels visible next to values; keep `Insert`, `Update`, and `[REDACTED]` text present regardless of semantic color.
- Pass the explicit accessible label `Copy correlation id` to the existing reference renderer. Do not assert the copy status in this static story.
- Do not add decorative icon-only controls, custom keyboard behavior, or `phx-*` event attributes.

---

## Acceptance and Proof Boundaries

The phase contract is satisfied when the single Patterns page:

1. Renders the exact populated ordinary Acme #4521 selection above with a deterministic fixture projection and the shared production header, reference, and value renderers.
2. Shows the two Audit Changes and their selected before/after values with the approved domain vocabulary and redaction-safe marker, in the hierarchy and theme contract above.
3. Carries `job.acme-4521-investigation`, `scenario.acme-4521-investigation`, `route.transaction` / journey step 2, the ordinary fixture references `fixture-manifest-ticket`, `fixture-manifest-correlation`, `fixture-seed-action`, supporting data-contract owners `proof-4521-db` and `proof-4521-action`, source/proof references `source-transaction-4`, `source-txn-state-populated`, `proof-txn-state-populated`, `source-txn-state-identity`, and `proof-txn-state-identity`, the authenticated read-only organization-scoped support audience, the event Actor, and the populated state in its Storybook documentation. Link the story to the existing inventory and keep unsupported/unassessed state dispositions there.
4. Omits generated transaction and reply IDs while documenting that runtime owners resolve them; contains no repository/seed invocation, fake route behavior, duplicate production markup, dependency, CI job, stress story, or expanded screen set. The rendered static contract has unique document IDs and no story-defined `phx-submit` or `phx-click` attributes.
5. Keeps visible meaning intact in dark and light themes and allows the selected values to reflow without clipping, subject to Phase 256's separate responsive verification.

This page can prove its static output, unique document IDs, absence of story-defined LiveView event attributes, fixture determinism, story metadata linkage, and that it renders the chosen shared components. It cannot prove the real transaction/reply ID resolution, database persistence, host authentication or organization authorization, route/query behavior, navigation, focus return, keyboard/accessibility behavior, responsive acceptance, clipboard completion, mutation behavior, or human comprehension. Phase 256 owns mounted journey and source-bound responsive/accessibility/visual evidence; the static story does not replace those owners.

---

## UI Considerations

The UI-consideration probe classified five described surfaces into `static-content`, `interactive-control`, and `list-collection`: 16 applicable element-state considerations, 12 resolved explicitly, 4 resolved with a Phase 256 backstop, 0 dismissed, 0 unclassified, and none unresolved. These acceptance criteria describe this static populated example; existing runtime owners and later stress coverage remain authoritative.

| Surface / state | Status | Verification | Acceptance criterion |
|---|---|---|---|
| Page context / overflow | resolved | backstop | Keep the exact page title and description visible without clipping. Phase 256 verifies the rendered layout at the narrow width and around the 768px shell-grid transition. |
| Page context / long-text | resolved | explicit | Use only the exact ordinary title and description from the Copywriting Contract; add no synthetic long-text fixture or claim about stress content. |
| Transaction metadata / overflow | resolved | backstop | Keep all four metadata rows visible; allow the correlation and actor values to wrap. Phase 256 verifies the rendered layout at the narrow width and around the 768px shell-grid transition. |
| Transaction metadata / long-text | resolved | explicit | Use only the ordinary fixture metadata values; add no stress values. Unusually long metadata remains outside this static example. |
| Copy correlation id / loading | resolved | explicit | The static story has no pending clipboard state or asynchronous data load. Render only the existing shared affordance when enabled; do not invent a loading state. |
| Copy correlation id / error | resolved | explicit | The static story does not perform or claim a copy operation and contains no fabricated copy-failure message. Existing script behavior remains with its component tests and Phase 256 mounted proof. |
| Copy correlation id / long-text | resolved | explicit | Show the exact ordinary correlation `walk-acme-4521-close`; add no unusually long ID. Preserve the shared reference renderer's wrapping and disclosure behavior. |
| Audit Changes / empty | resolved | explicit | Render the one populated fixture projection only; add no empty variant. Empty lookup and route states remain with their existing owners. |
| Audit Changes / loading | resolved | explicit | Render fixture data directly with no data request or pending state. Do not simulate loading; mounted route behavior remains with existing owners. |
| Audit Changes / error | resolved | explicit | Keep this static story free of a data-load or submit failure path. Do not simulate an error; runtime failures remain with existing owners. |
| Audit Changes / populated | resolved | explicit | Render one ticket-reply `Insert` and one ticket `Update`, with actor, action, correlation, and selected before/after values. This is a bounded excerpt and does not claim to enumerate every transaction change. |
| Audit Changes / partial | resolved | explicit | Render the complete selected fixture projection and all three selected fields; do not present missing values as complete data or add placeholders/partial variants. |
| Audit Changes / overflow | resolved | backstop | Keep operation labels, field names, Before/After labels, and selected values visible without clipping. Phase 256 verifies the rendered layout at the narrow width and around the 768px shell-grid transition. |
| Audit Changes / zero-one-many | resolved | explicit | Render exactly two Audit Changes in this story; zero/one/many route states remain with their existing owners and are not additional variants here. |
| Selected values / overflow | resolved | backstop | Keep the exact reply, redaction marker, and status values visible; use the shared wrapping rules. Phase 256 verifies the rendered layout at the narrow width and around the 768px shell-grid transition. |
| Selected values / long-text | resolved | explicit | Use the ordinary reply and other exact fixture values only. Add no stress data and make no claim about unusually long value presentation in this static story. |

---

## Registry Safety

| Registry | Blocks Used | Safety Gate |
|----------|-------------|-------------|
| shadcn / third-party registries | None | Not applicable: this Elixir/Phoenix project has no `components.json`, no shadcn setup, and this phase adds no registry blocks. |

---

## Checker Sign-Off

- [x] Dimension 1 Copywriting: PASS
- [x] Dimension 2 Visuals: PASS
- [x] Dimension 3 Color: PASS
- [x] Dimension 4 Typography: PASS — hierarchy uses the existing font roles, muted metadata, exact-value labels, tabular monospace IDs, and correlation accent; no local size overrides.
- [x] Dimension 5 Spacing: PASS
- [x] Dimension 6 Registry Safety: PASS
- [x] Dimension 7 Inventory Provenance: PASS

**Approval:** approved after the 2026-11-15 UI contract check; one responsive-grid observation remains a conditional implementation check owned by Phase 255 planning.
