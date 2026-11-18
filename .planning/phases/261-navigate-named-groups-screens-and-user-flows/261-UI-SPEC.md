---
phase: "261"
slug: "navigate-named-groups-screens-and-user-flows"
status: approved
shadcn_initialized: false
preset: none
created: "2026-11-18"
reviewed_at: "2026-11-18"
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

These values apply only to Threadline product previews. PhoenixStorybook's native shell keeps its own color modes. The percentages are the approved brand's approximate reference mix, not a new screen-area target; this phase does not change token distribution.

| Role | Value | Usage |
|------|-------|-------|
| Dominant (dark) | Threadline Black `#0B1020` (62%) | Existing product-preview background |
| Secondary (dark) | Graphite `#141B2D` (24%) | Existing product cards and panels |
| Foreground (dark) | Fog `#D7DEEA` (8%) | Existing primary text |
| Accent (dark) | Thread Blue `#4F8CFF` | Existing product links, focus, selection, and primary buttons |
| Divider (dark) | Slate Line `#23304A` (3%) | Existing dark-theme dividers |
| Dominant (light) | Paper `#F7F9FC` (64%) | Existing product-preview background |
| Secondary (light) | Card White `#FFFFFF` (22%) | Existing product cards and panels |
| Foreground (light) | Ink `#0F1728` (8%) | Existing primary text |
| Accent (light) | Thread Blue Deep `#1557C0` | Existing product links, focus, selection, and primary buttons |
| Divider (light) | Hairline `#C9D3E2` (3%) | Existing light-theme dividers |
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

Applicable state considerations resolved: 21 explicit, 0 backstop, 0 unresolved; 0 unclassified. Computed with the GSD UI-consideration probe from the six authored catalog surfaces below. The catalog's native shell and product preview are separate elements; no custom shell loading/error UI is introduced.

| Category | Element(s) | Status | Resolution / Reason |
|----------|------------|--------|---------------------|
| Catalog navigation — loading | Native Storybook sidebar links | ✅ explicit | Catalog links use PhoenixStorybook's native behavior; route/browser contracts open each registered story and assert its expected page title. No custom shell loading state is added. |
| Catalog navigation — error | Native Storybook sidebar links | ✅ explicit | The source contract rejects missing/incorrect story owners, and the browser contract confirms every linked story route renders. No custom shell error state is added. |
| Catalog navigation — overflow | Storybook sidebar and story pages | ✅ explicit | Responsive browser review at 320px, 375px, and 1280px at 100% zoom confirms catalog labels and content remain reachable without horizontal page overflow. |
| Catalog navigation — long text | Storybook labels and identifiers | ✅ explicit | Long labels, route/job/fixture IDs, and story links wrap or remain reachable in the native shell and docs area at the three review widths. |
| Coverage verdict — overflow | Coverage story | ✅ explicit | The Coverage story remains within the viewport at 320px, 375px, and 1280px while its static fixture notes remain in PhoenixStorybook documentation. |
| Coverage verdict — long text | Verdict and expected gap | ✅ explicit | The tracked-ready verdict, count labels, and expected `schema_migrations` gap remain readable in the first view at 320px and 375px; details remain available in native documentation. |
| Screen states — empty | Exports and Retention | ✅ explicit | Each supported empty fixture is a separate named story using the production empty-state renderer. |
| Screen states — loading | Exports and Retention | ✅ explicit | Each supported loading fixture is a separate named story using the production loading renderer; no live query is claimed. |
| Screen states — error | Exports and Retention | ✅ explicit | Each supported error fixture is a separate named story using the production error renderer; no live retry is claimed. |
| Screen states — populated | Exports and Retention | ✅ explicit | The ordinary fixture has a separate story using the current shared production history renderer. |
| Screen states — partial | Exports and Retention | ✅ explicit | The existing partial fixture has its own story and preserves its missing metadata fields; it is not presented as a live partial result. |
| Screen states — overflow | Exports and Retention | ✅ explicit | The existing long-text fixture is inspected at 320px, 375px, and 1280px; content remains within the native page and product preview. |
| Screen states — zero/one/many | Exports and Retention | ✅ explicit | The zero, ordinary one-item, and many-item fixtures remain distinct stories with visible rows and counts matching fixture sources. |
| Story documentation — overflow | Screen route/job/fixture notes | ✅ explicit | Native PhoenixStorybook documentation remains within the viewport at the three review widths. |
| Story documentation — long text | Story headings, IDs, and limitations | ✅ explicit | Long identifiers and prose wrap in PhoenixStorybook documentation; no annotation is moved into the product preview. |
| Named groups — overflow | Six recurring component compositions | ✅ explicit | Each named group is reviewed independently at the three widths using its existing production composition. |
| Named groups — long text | Group fixture labels and references | ✅ explicit | Long fixture labels and IDs remain readable or reachable within the responsive product preview. |
| Acme flow — loading | Static flow overview and native links | ✅ explicit | The flow overview is deterministic documentation; its native links resolve to registered story or mounted owners. It adds no dynamic loading behavior. |
| Acme flow — error | Static flow overview and native links | ✅ explicit | Story contracts verify its linked story owners, and mounted owner references are checked against the canonical inventory. It adds no simulated error or retry behavior. |
| Acme flow — overflow | Flow steps and route links | ✅ explicit | The ordered steps and links remain within the native documentation area at the three review widths. |
| Acme flow — long text | Actor, fixture, and proof references | ✅ explicit | Long source and proof identifiers remain readable or reachable at the three review widths. |

---

## Registry Safety

| Registry | Blocks Used | Safety Gate |
|----------|-------------|-------------|
| None | None | Not applicable — no external component registry is used |

---

## Checker Sign-Off

- [x] Dimension 1 Copywriting: PASS
- [x] Dimension 2 Visuals: PASS
- [x] Dimension 3 Color: PASS
- [x] Dimension 4 Typography: PASS
- [x] Dimension 5 Spacing: PASS
- [x] Dimension 6 Registry Safety: PASS
- [x] Dimension 7 Inventory Provenance: PASS

**Approval:** approved 2026-11-18. Independent GSD UI checker returned PASS on all seven dimensions.
