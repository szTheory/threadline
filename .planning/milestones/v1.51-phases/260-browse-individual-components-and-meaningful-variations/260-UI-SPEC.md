---
phase: "260"
slug: "browse-individual-components-and-meaningful-variations"
status: draft
shadcn_initialized: false
preset: none
created: "2026-11-18"
---

# Phase 260 — UI Design Contract

> Visual and interaction contract for the component and variation level of the PhoenixStorybook catalog. The catalog documents existing Threadline UI; it does not add product behavior.

## Design System

| Property | Value |
|----------|-------|
| Tool | First-party Threadline Phoenix.Component/HEEx functions and existing operator-surface CSS; PhoenixStorybook 1.2.0 hosts examples and docs. |
| Preset | Not applicable. |
| Component library | `Threadline.OperatorSurface.UI` modules (`Actions`, `Display`, `Form`, `Data`, `Page`, `Overlay`) and shared production renderers; no third-party component library. |
| Icon library | Existing first-party `Threadline.OperatorSurface.Components.Icon` for product previews; PhoenixStorybook owns shell iconography. Add no icon dependency. |
| Font | Familjen Grotesk for Threadline headings, Geist for body and dense text, IBM Plex Mono for IDs and code. Do not style PhoenixStorybook's shell. |

This is an Elixir/Phoenix project, not React; the shadcn initialization and registry gates do not apply. PhoenixStorybook remains in the example/dev/test boundary. The approved `brand/` identity and existing production token owners remain authoritative.

## Component Inventory

Could not enumerate: Threadline's components are hand-authored Phoenix.Component/HEEx functions, not an installed design-system package with an export catalog; PhoenixStorybook 1.2.0 is a story host, not a product component package.

Catalog baseline, separately enumerated by `rg --files examples/threadline_phoenix/storybook | rg '\.story\.exs$' | sort` — 14 current story source files — PhoenixStorybook@1.2.0 from `examples/threadline_phoenix/mix.lock` — 2026-11-18. This is the story-page baseline, not a count of product components.

The following source families are known examples, not a closed allowlist. Use the existing production function and fixture owners; do not copy their markup into new components.

| Component family | Import path | Notes |
|------------------|-------------|-------|
| Actions | `Threadline.OperatorSurface.UI.Actions.button/1`, `icon_button/1`, `link/1` | Buttons and links; keep labels and disabled semantics from the production functions. |
| Display | `Threadline.OperatorSurface.UI.Display` | Badge, alert, divider, spinner, avatar, card, stack, cluster, stat tile, ref, key/value, and code examples. |
| Forms | `Threadline.OperatorSurface.UI.Form` | Labels, help/error text, inputs, fields, field groups, radio, switch, and combobox. |
| Data and states | `Threadline.OperatorSurface.UI.Data` | Data table, empty/error/loading states, stale banner, typed data-state variants, and data panel. Preserve distinct permission, no-data, unavailable, redacted, and pruned meanings. |
| Page controls | `Threadline.OperatorSurface.UI.Page` | Page headers, pager, toolbar, detail header, tabs, and segmented control. |
| Overlays | `Threadline.OperatorSurface.UI.Overlay` | Modal, drawer, toast, reconnect banner, tooltip, popover, dropdown, and accordion. Any Storybook-only open/close affordance remains clearly local. |
| Coverage verdict | `Threadline.OperatorSurface.Live.CoverageLive.Components.coverage_verdict/1` | Shared production renderer; retain its existing route/fixture proof owner. |

The current story-source paths are enumerated by the catalog-baseline command above. Component family names and behavior remain grounded in `lib/threadline/operator_surface/ui/*.ex`, the shared Coverage renderer, and the phase roadmap; the phase plan must reconcile the component sources actually present rather than treating this non-exhaustive list as complete.

## Spacing Scale

For changes to actual Threadline preview UI, use the existing scale only. PhoenixStorybook shell spacing belongs to PhoenixStorybook and is unchanged.

| Token | Value | Usage |
|-------|-------|-------|
| `--tl-space-1` | 4px | Small inline gaps |
| `--tl-space-2` | 8px | Compact control and variation-content gaps |
| `--tl-space-4` | 16px | Default component spacing |
| `--tl-space-6` | 24px | Section separation within one component preview |
| `--tl-space-8` | 32px | Larger separation where the existing component uses it |
| `--tl-space-12` | 48px | Major separation where the existing component uses it |

Exceptions: none. Existing 12px, 20px, and 40px values remain inherited and unchanged; do not introduce them as new spacing choices. Although 64px fits the approved 4px increment scale, no 64px token is currently defined; do not add one for this phase.

## Typography

Use these existing Threadline roles only inside Threadline-rendered previews. PhoenixStorybook's sidebar, headings, description text, and native controls keep their own styling.

| Role | Size | Weight | Line Height |
|------|------|--------|-------------|
| Dense text and IDs | 13px | 400 | 1.4 for Geist; 1.5 for IBM Plex Mono |
| Body | 16px | 400 | 1.55 |
| Label | 12px | 600 | 1.2 |
| Heading | 28px | 600 | 1.2; Familjen Grotesk with -0.01em tracking |

Do not add font sizes, weights, or a new typography scale for Storybook navigation. Long variation labels and IDs may wrap in their available native surfaces; do not truncate a value in a way that changes its meaning.

## Color

The 60/30/10 terms describe role groupings; preserve the signed-off palette and its documented dark-theme shares (62/24/8/3/3). Use current Threadline tokens only inside product-rendered previews. Keep PhoenixStorybook's light and dark shell modes native and recognizable.

| Role | Value | Usage |
|------|-------|-------|
| Dominant dark surface (60% role) | Threadline Black `#0B1020` | Existing dark product-preview background. |
| Secondary dark surfaces (30% role) | Graphite `#141B2D`, Slate Line `#23304A` | Existing cards, rows, and dividers; Slate Line never serves as a control's only boundary. |
| Text on dark | Fog `#D7DEEA`; secondary Steel Lift `#A3AFC2` | Existing text contrast roles. |
| Accent (10% role) | Thread Blue `#4F8CFF` | Actual Threadline links, visible focus rings, selection, and primary actions only. |
| Light preview surfaces | Paper `#F7F9FC`, Card White `#FFFFFF`, Ink `#0F1728`, Hairline `#C9D3E2`, Thread Blue Deep `#1557C0` | Preserve the existing light-theme component examples and semantic contrast pairings. |
| Destructive | Existing semantic token only | Existing destructive preview samples; never wire a destructive action to the host. |

Accent reserved for actual Threadline links, focus rings, selection, and primary actions. Stitch Blue `#4781E6` is the logo thread only, never text, links, or controls. Do not target PhoenixStorybook shell selectors, recolor its navigation, or add global theme rules.

## Copywriting Contract

| Element | Copy |
|---------|------|
| Primary CTA | None. Component examples are documentation previews; they must not imply that the host app is being changed. |
| Empty state heading | Preserve the production fixture's “No audit changes yet” or the distinct “No changes match these filters” heading. |
| Empty state body | Preserve the matching production text, including “Audit Changes appear after captured database transactions.” and “Clear a filter or widen the time range.” Do not merge empty history with filtered no-results. |
| Error state | Preserve the existing production wording: “Could not load audit data” with “Retry, then check logs.”; the unavailable state says it is not a permissions issue and directs operators to retry and check logs. |
| Destructive confirmation | Keep the existing “Prune records permanently” preview inert. Storybook-local open/close controls do not perform retention or claim mounted focus behavior. |

At component level, use short PhoenixStorybook-native descriptions/notes to identify the component and what each variation demonstrates. Give each meaningful variation a stable ID and its own concise description/note/anchor. Keep component ownership in the component story; do not make every value a separate top-level sidebar entry. Story purpose, IDs, fixture provenance, and operational caveats stay in native Storybook documentation outside `.threadline-ui`; the wrapper contains only actual Threadline UI.

## Phase-Specific Preview Contract

- Give each distinct production component or separately meaningful state panel its own focused native PhoenixStorybook component story. One preview contains that component and only the minimum context needed to render it.
- Use native `%Variation{}` entries for related prop/state axes with stable, descriptive IDs, a short description, and a specific note where fixture/state provenance or a preview limitation needs explanation. Native variation anchors must let a maintainer deep-link to the selected variation. Do not create a top-level sidebar entry for each value.
- Use labeled nested folders for the component areas already in the source: `Components / Actions`, `Components / Display`, `Components / Forms`, `Components / Data`, `Components / Page`, and `Components / Overlays`. Keep independently reviewable state panels under a labeled `States` area when they do not belong to one component's variation set. Phase 261 adds the named `Groups`, `Screens / Areas`, and `User Flows` levels; Phase 260 must not absorb them into component previews.
- Keep existing ordinary and stress fixtures owned by `ThreadlinePhoenixWeb.Storybook.Fixtures` and `Threadline.OperatorSurface.StressFixtures`. A preview demonstrates presentation of the selected fixture; it does not create an alternate component implementation or synthetic host behavior.
- Preserve the actual production preview theme for each component. PhoenixStorybook light/dark mode changes only the host shell; it must not silently repaint the Threadline component.
- Check changed component stories at narrow 320px and 375px widths and at a desktop width (1280px). Confirm the component and variation heading/anchor are visible, IDs and long text do not clip, and the document has no horizontal overflow. Include both native PhoenixStorybook shell modes when the changed story is rendered in either shell mode; keep each product preview in its authored Threadline theme.
- Do not add custom shell styles, layout overrides, JavaScript anchor handlers, or behavior shims. PhoenixStorybook owns navigation and variation selection; mounted LiveView owners keep real keyboard focus, routing, authorization, query/data access, refresh, downloads, and mutations.

## UI Considerations

Probe result: **37 applicable considerations; 37 resolved explicitly; 0 backstops; 0 unresolved; 0 unclassified.** The deterministic UI consideration probe covered seven surfaces: catalog navigation, form components, action components, data components, semantic state components, overlay components, and long content. All eight raised categories below are explicit acceptance criteria for the component and variation stories; the plan must map these checks to automated story, contract, and responsive browser owners.

| Category | Surfaces covered by the probe | Status | Verification | Explicit acceptance criterion |
|----------|-------------------------------|--------|--------------|-------------------------------|
| empty | Form, data, semantic-state, and long-content variations | resolved | explicit | Empty history remains distinct from filtered no-results; both retain their production headings, matching body copy, and separately named variation anchors. Empty form/control examples use only production-supported values. |
| loading | Catalog navigation, form, action, data, semantic-state, overlay, and long-content surfaces | resolved | explicit | The production loading component retains its status role and busy state. Component stories remain deterministic and do not simulate route or async loading behavior; mounted owners retain those behaviors. |
| error | Catalog navigation, form, action, data, semantic-state, overlay, and long-content surfaces | resolved | explicit | Error, permission, unavailable, stale, redacted, and pruned states remain distinct, keep their production copy and next steps, and are never merged into a generic error preview. Static component stories do not simulate host failures. |
| populated | Data and semantic-state variations | resolved | explicit | Ordinary populated components render existing deterministic fixtures through shared production functions, with only the minimal context required for that component. |
| partial | Form, data, semantic-state, and long-content variations | resolved | explicit | Null and incomplete values remain distinct from empty strings, zero, unavailable, or redacted values; the variation ID and note identify the represented state. |
| overflow | Catalog navigation, data, semantic-state, and long-content surfaces | resolved | explicit | At 320px, 375px, and 1280px, nested navigation and variation anchors remain discoverable; tables, long IDs, and component content do not clip or create horizontal page overflow. |
| zero-one-many | Data and semantic-state variations | resolved | explicit | Tables, lists, and pagers expose zero, one, and multiple-row cases with correct production counts and no invented records. |
| long-text | All seven surfaces | resolved | explicit | Long labels, errors, identifiers, code, and fixture references retain their exact meaning, wrap or reflow at narrow widths, and are not silently truncated. |

The previews are static and deterministic. A variation may display a production state but must not simulate host authorization, database reads/results, query state, refresh, downloads, focus lifecycle, or mutations. Mounted owners retain those behaviors. If a production component contains mount-time focus or a local interaction, document the static-preview limit and do not treat that preview as evidence of the mounted contract.

## Registry Safety

| Registry | Blocks Used | Safety Gate |
|----------|-------------|-------------|
| None | None | Not applicable; Threadline components are first-party Phoenix.Component/HEEx functions. No shadcn or third-party registry blocks are used. |

## Checker Sign-Off

- [x] Dimension 1 Copywriting: PASS
- [x] Dimension 2 Visuals: PASS
- [x] Dimension 3 Color: PASS
- [x] Dimension 4 Typography: PASS
- [x] Dimension 5 Spacing: PASS
- [x] Dimension 6 Registry Safety: PASS
- [x] Dimension 7 Inventory Provenance: FLAG — the plan must reconcile the complete production component inventory against source; the examples above are not a closed allowlist.

**Approval:** approved with one non-blocking inventory-provenance recommendation; resolve it in planning and execution.
