---
phase: "261"
slug: "navigate-named-groups-screens-and-user-flows"
status: draft
shadcn_initialized: false
preset: none
created: "2026-11-18"
---

# Phase 261 — UI Design Contract

> The catalog follows PhoenixStorybook's native presentation. Threadline styling applies only inside actual product component previews.

---

## Design System

| Property | Value |
|----------|-------|
| Tool | none — no shadcn or third-party component registry |
| Preset | not applicable |
| Component library | Local `Threadline.OperatorSurface.UI` HEEx components; PhoenixStorybook 1.2.0 for story and folder presentation |
| Icon library | Existing PhoenixStorybook Font Awesome index icons; no new icon set |
| Font | PhoenixStorybook's current native font for catalog documentation; approved Familjen Grotesk, Geist, and IBM Plex Mono only in Threadline product previews |

### Navigation contract

- Use six clearly labeled top-level folders: **Foundations**, **Components**, **States**, **Groups**, **Screens**, and **User Flows**.
- Nest component stories under their existing family folders. Put any retained broad migration guides inside Components as documentation, not as competing galleries.
- Give each of the six recurring component assemblies one named story under Groups. Do not duplicate those compositions under a separate Patterns folder.
- Give each supported screen/area its own folder under Screens. Give independent Exports and Retention fixture states distinct, named PhoenixStorybook page entries within those folders; never render all states together in one page.
- Put the Acme #4521 overview under User Flows. Keep its static transaction excerpt separately discoverable under Screens and link to it from the overview.
- Use concise story titles that name the reviewed object or state. Story docs carry route, job, fixture, provenance, renderer, proof, and limitation references. Their text stays outside `.threadline-ui`.
- Navigation uses normal PhoenixStorybook links and keyboard behavior. Do not add custom catalog controls, product buttons, shell CSS, or fake interactions.

### Screen and flow content contract

- Coverage remains one focused tracked-ready fixture screen plus its separate verdict component story. Its docs identify the expected `schema_migrations` gap and clearly state that mounted Coverage owns selection, authorization, database reads, refresh, and remediation.
- Exports and Retention stories reuse their current shared production renderers and the fixture state already assigned to each story. Preserve the existing loading, empty, denied, error, and populated cases individually where their current fixture owners support them.
- The Acme #4521 overview is a short, ordered route/step index based on the canonical inventory. It names the audience/actor, stable scenario and fixture IDs, supported screen links, mounted proof owners, and omitted/unrepresented screens. The transaction card stays an excerpt; no story implies live navigation or data access.
- At 320px and 375px, catalog prose and identifiers wrap within the native document area. At 1280px, headings, links, and preview boundaries remain clear. Review at 100% zoom in the current Storybook light and dark shell modes; use the product's existing dark/light preview themes without changing their design.

---

## Component Inventory

Enumerated by `rg -c '^\s*def [a-z_]+\(assigns\)' lib/threadline/operator_surface/ui/{actions,data,display,form,overlay,page}.ex` — 49 local HEEx renderer entry points — threadline@1.2.0 — 2026-11-18.

The inventory is source-derived, not an external package export allowlist. Screen-level renderers remain with their owners: `CoverageLive.Components.coverage_verdict/1`, `ExportStatusLive.Components.job_history/1`, `RetentionHistoryLive.Components.run_history/1`, and `RetentionHistoryLive.Components.retention_preview/1`.

| Component family | Import path | Use in this phase |
|-----------|-------------|-------|
| Actions | `Threadline.OperatorSurface.UI.Actions` | Existing links and controls only inside product-rendered examples |
| Data | `Threadline.OperatorSurface.UI.Data` | Existing loading, empty, error, state, table, and panel renderers |
| Display | `Threadline.OperatorSurface.UI.Display` | Existing cards, labels, metadata, and values in component groups/screens |
| Forms | `Threadline.OperatorSurface.UI.Form` | Existing field/filter composition in named groups |
| Overlays | `Threadline.OperatorSurface.UI.Overlay` | Existing static overlay composition where its group owns it |
| Page | `Threadline.OperatorSurface.UI.Page` | Existing headers, toolbars, pagers, tabs, and page controls |

---

## Spacing Scale

Use the existing product spacing tokens for Threadline-rendered content. Storybook docs and navigation use the existing PhoenixStorybook styles; do not add a second spacing system or shell overrides.

| Token | Value | Usage |
|-------|-------|-------|
| xs | 4px | Inline icon and label gaps in product previews |
| sm | 8px | Compact product-control spacing |
| md | 16px | Default product-content spacing |
| lg | 24px | Product section spacing |
| xl | 32px | Product composition layout gaps |
| 2xl | 48px | Major product section breaks |
| 3xl | 64px | Page-level product spacing |

Exceptions: PhoenixStorybook controls its own shell spacing; no overrides in this phase.

---

## Typography

Catalog documentation retains the native PhoenixStorybook type styles. Actual Threadline previews keep the approved type scale and only these two weights:

| Role | Size | Weight | Line Height |
|------|------|--------|-------------|
| Label | 12px | 600 | 1.2 |
| Dense text and IDs | 13px | 400 | 1.4 text; 1.5 IDs/code |
| Body | 16px | 400 | 1.55 |
| Heading | 28px | 600 | 1.2 |

Display headings are not introduced by this phase. Existing Storybook title and heading rules remain unchanged.

---

## Color

These values apply only to Threadline product previews. PhoenixStorybook's native shell keeps its own color modes.

| Role | Value | Usage |
|------|-------|-------|
| Dominant (dark) | Threadline Black `#0B1020` (62%) | Existing product-preview background |
| Secondary (dark) | Graphite `#141B2D` (24%) | Existing product cards and panels |
| Accent (dark) | Thread Blue `#4F8CFF` | Existing product links, focus, selection, and primary buttons |
| Dominant (light) | Paper `#F7F9FC` (64%) | Existing product-preview background |
| Secondary (light) | Card White `#FFFFFF` (22%) | Existing product cards and panels |
| Accent (light) | Thread Blue Deep `#1557C0` | Existing product links, focus, selection, and primary buttons |
| Destructive | Existing Delete semantic token only | Existing destructive preview content; this phase adds no destructive behavior |

Accent reserved for: the existing product links, focus rings, selection, and primary buttons. Stitch Blue stays logo artwork only. Do not style Storybook notes, provenance, or navigation as Threadline product UI.

---

## Copywriting Contract

| Element | Copy |
|---------|------|
| Catalog hierarchy | `Foundations`, `Components`, `States`, `Groups`, `Screens`, `User Flows` |
| Primary CTA | None added; use native PhoenixStorybook navigation |
| Empty state heading/body | Preserve each existing production renderer's exact copy; no catalog annotation appears in the preview |
| Error state | Preserve each existing production renderer's exact copy and recovery guidance; static examples do not claim a live retry |
| Destructive confirmation | No confirmation target is created. The destructive group is an inert rendering of the existing production components. |
| Flow title | `Acme #4521 Support Investigation` |
| Flow and screen descriptions | Short, factual Storybook documentation that names fixture provenance and static/live limits outside `.threadline-ui` |

Use the approved calm, exact Threadline voice within product UI. Use the PhoenixStorybook documentation voice for catalog navigation and source notes. Keep terms such as Audit Transaction, Audit Change, Audit Action, actor, and correlation distinct as defined by the domain reference.

---

## UI Considerations

Applicable state considerations resolved: 6 covered, 1 backstop, 0 unresolved.

| Category | Element(s) | Status | Resolution / Reason |
|----------|------------|--------|---------------------|
| Navigation hierarchy | Storybook root and nested folders | ✅ covered | Six labeled levels expose Foundations, Components, States, Groups, Screens, and User Flows; each story has one purpose. |
| Empty, loading, denied, error, populated | Exports and Retention fixture scenes | ✅ covered | Every existing supported scene is an independent native page entry using current production renderers and fixture values. |
| Coverage verdict | Coverage screen and verdict component | ✅ covered | Preserve the existing 320px/375px first-view verdict behavior and separately identify its static fixture. |
| Long labels and IDs | Story docs, fixture IDs, route links | 🧪 backstop | Existing browser checks at 320px/375px/1280px assert no horizontal overflow and keep identifiers inside the native document area. |
| Flow completeness | Acme #4521 overview | ✅ covered | The overview links only inventory-supported steps and marks the transaction composition as an excerpt. |
| Documentation boundary | All page and group stories | ✅ covered | Route/job/provenance/limitations stay in PhoenixStorybook docs outside `.threadline-ui`. |
| Live behavior | All static examples | ✅ covered | Static catalog entries claim no routing, authorization, queries, focus, downloads, refresh, or mutations; mounted owners retain those proofs. |

---

## Registry Safety

| Registry | Blocks Used | Safety Gate |
|----------|-------------|-------------|
| None | None | Not applicable — no external component registry is used |

---

## Checker Sign-Off

- [ ] Dimension 1 Copywriting: PASS
- [ ] Dimension 2 Visuals: PASS
- [ ] Dimension 3 Color: PASS
- [ ] Dimension 4 Typography: PASS
- [ ] Dimension 5 Spacing: PASS
- [ ] Dimension 6 Registry Safety: PASS
- [ ] Dimension 7 Inventory Provenance: PASS

**Approval:** pending
