---
phase: "257"
slug: "trust-and-brand-the-served-storybook-preview"
status: approved
shadcn_initialized: false
preset: none
created: "2026-11-16"
reviewed_at: "2026-11-16T17:06:51Z"
---

# Phase 257 — UI Design Contract

> Visual and interaction contract for checking the current PhoenixStorybook preview against Threadline's approved identity. This phase validates existing content and rendering; it does not redesign or complete the Storybook catalog.

---

## Design System

| Property | Value |
|----------|-------|
| Tool | Manual, repository-owned Threadline OperatorSurface tokens and scoped CSS; PhoenixStorybook is the preview tool. |
| Preset | None. |
| Component library | No external component library; existing UI is implemented with Phoenix.Component and HEEx. |
| Icon library | No external library; existing source-owned inline SVG icons. |
| Font | Familjen Grotesk for headings; Geist for reading, tables and labels; IBM Plex Mono for identifiers and code. PhoenixStorybook chrome keeps its own styling. |

### Component Inventory

Enumerated by `rg --files lib/threadline/operator_surface/components lib/threadline/operator_surface/ui | sort` — 10 repository-owned UI source modules (not an installed package export count) — Threadline workspace package@1.2.0 (`mix.exs`) — 2026-11-16.

| Component / owner | Import path | Existing role in this phase |
|-------------------|-------------|-----------------------------|
| Actions | `Threadline.OperatorSurface.UI.Actions` | Existing buttons, links and copy affordances; preserve current illustrative behavior. |
| Data | `Threadline.OperatorSurface.UI.Data` | Existing tables and data, empty, loading and error projections. |
| Display | `Threadline.OperatorSurface.UI.Display` | Existing headings, refs, cards, code and status presentation. |
| Form | `Threadline.OperatorSurface.UI.Form` | Existing field, label, help, error and choice rendering. |
| Overlay | `Threadline.OperatorSurface.UI.Overlay` | Existing modal/disclosure presentation and close behavior. |
| Page | `Threadline.OperatorSurface.UI.Page` | Existing page headers, toolbar and pager. |
| Icon | `Threadline.OperatorSurface.Components.Icon` | Existing inline SVG icon source. |
| Logo | `Threadline.OperatorSurface.Components.Logo` | Existing approved light/dark brand lockups; no logo redesign. |
| SurfaceHeader | `Threadline.OperatorSurface.Components.SurfaceHeader` | Existing product-surface header. |
| UnsupportedView | `Threadline.OperatorSurface.Components.UnsupportedView` | Existing unsupported-state presentation. |

This is a source-backed pointer list, not a closed allowlist or a request to expand the component catalog. The preview wrapper remains `ThreadlinePhoenixWeb.Storybook.Wrapper.threadline_preview/1`, which scopes `Threadline.OperatorSurface.Style.css/0` inside `.threadline-ui`.

---

## Spacing Scale

The declared core spacing scale is **4, 8, 16, 24, 32, 48 and 64px**. Reuse existing tokens where available; this phase does not add tokens or require a new `--tl-space-64` property. The current `01_tokens.css` also defines 12px, 20px and 40px spacing values. Preserve those unchanged as existing component-specific values where used; they are outside the declared core scale and do not establish a second scale.

Exceptions: existing 12px, 20px and 40px component-specific values only.

---

## Typography

Use the existing operator-surface roles backed by `brand/tokens.json`. The values below are render expectations, not a typography redesign. Use regular (400) and semibold (600) only for the roles in this phase. The cover/display treatment is outside this preview scope.

| Role | Size | Weight | Line height | Family |
|------|------|--------|-------------|--------|
| Body | 16px | 400 | 1.55 | Geist |
| Dense text / table | 13px | 400 | 1.4 | Geist |
| Label | 12px | 600 | 1.2 | Geist |
| Heading | 28px | 600 | 1.2 | Familjen Grotesk |
| Identifier / code | 13px | 400 | 1.5 | IBM Plex Mono |

Figures in columns retain tabular numerals. Source token and embedded-font byte checks prove the declared assets and mapping; browser proof must separately establish served-font loading and computed roles. A Latin-subset font check does not establish coverage for every glyph.

---

## Color

Use the signed-off brand roles and their approximate coverage shares. The percentages below are source guidance for Threadline surfaces; do not impose a new 60/30/10 layout or apply these colors to PhoenixStorybook chrome.

| Role | Dark | Light | Usage |
|------|------|-------|-------|
| Dominant | Threadline Black `#0B1020` (~62%) | Paper `#F7F9FC` (~64%) | Threadline content background. |
| Secondary | Graphite `#141B2D` (~24%) | Card White `#FFFFFF` (~22%) | Threadline rows, cards and panels. |
| Accent | Thread Blue `#4F8CFF` (~3%) | Thread Blue Deep `#1557C0` (~3%) | Links, focus rings, selection and primary controls. |
| Destructive / danger | `#FF8585` | `#A33434` | Destructive or error meaning, with explicit words and labels. |

Accent reserved for: Thread Blue / Thread Blue Deep for links, focus, selection and primary controls; Signal Cyan for correlation IDs; Iris for code keywords and selected saved-view meaning only; Stitch Blue `#4781E6` for the logo thread only. Insert, Update, Delete and Redacted remain written words; their semantic colors supplement those words and do not replace them. Hairline / Slate Line divide space and are not text colors. Keep PhoenixStorybook header, sidebar, toolbar, search and other tool chrome recognizable and outside the `.threadline-ui` brand scope.

Record Threadline `data-tl-theme` and PhoenixStorybook toolbar/color mode separately; they are independent controls. Compare like-for-like mode pairs. Dark remains the default Threadline theme; both dark and light are valid preview themes.

---

## Copywriting Contract

Phase 257 adds no user-facing product copy or live workflow actions. Preserve the current story and fixture wording while checking rendering; these static examples do not establish real data, authorization, downloads or destructive behavior.

| Element | Copy / rule |
|---------|-------------|
| Primary CTA | None added. Preserve existing illustrative labels such as “Download current view”; do not claim the static control performs a download. |
| Empty state heading | “No audit changes yet” |
| Empty state body | “Audit changes appear after captured database transactions.” |
| Error state | “Could not load audit data” with “Retry, then check logs.” Preserve the existing next-step wording. |
| Field error example | “Choose a valid retention policy before confirming.” Keep the error adjacent to its field as currently authored. |
| Destructive confirmation | No live destructive action added. In the isolated inert Modal example preserve “Prune retention window permanently?”, exact-text value “default”, and “Prune records permanently”; the action remains unwired. |

Use Threadline's calm, plain domain language and preserve explicit operation/status words. Do not rename public route, module or API identifiers as part of visual validation.

---

## UI Considerations

Applicable state considerations resolved: 7 backstop, 1 dismissed, 0 unresolved. These are bounded render checks for existing stories and fixtures, not claims that the browser has already passed.

| Category | Element(s) | Status | Resolution / Reason |
|----------|------------|--------|---------------------|
| populated | Data Table, Exports | 🧪 backstop | Inspect the existing representative populated content and visible status words on the current served routes; bind captures to route, fixture/state, source and asset identity. |
| empty | Data Table, Exports | 🧪 backstop | Preserve the existing empty projection and its copy; confirm the relevant content is visible in the served story. |
| loading | Data Table, Exports | 🧪 backstop | Keep loading visibly distinct from empty and error using the existing projection; this does not prove a live request lifecycle. |
| error | Data Table, Field, Exports | 🧪 backstop | Check existing error copy and field adjacency; this does not prove retry, server recovery or persistence behavior. |
| partial | Data Table | 🧪 backstop | Preserve null/previous values and redacted fields as explicit values; do not normalize or imply data that is absent. |
| overflow | Data Table, Field, Foundations, Operator Groups, Exports, Modal | 🧪 backstop | Inspect relevant content locally for clipping, overlap and usable table overflow at existing representative widths 320, 375, 768 and 1280px. A root scroll-width check alone is insufficient. |
| long-text | Data Table, Field, Foundations, Operator Groups, Exports, Modal | 🧪 backstop | Inspect existing long identifiers, non-ASCII sample text and long field content for legibility and local clipping. Do not claim every glyph is covered by the embedded Latin subset. |
| zero-one-many | Data Table | dismissed | Review the existing zero and populated examples only. Phase 257 adds no one-item variant and makes no one-item or singular/plural layout claim. |

Overlay contract: the dedicated Modal example may show its open state over its own canvas and must retain a clear trigger and close path. Operator Groups remains a normal page without an unrelated blocking overlay. Compare the served route and source revision before treating older captures as current defects. The Patterns composite's always-open modal is outside this phase unless current-source evidence ties it to a reported blocker.

### Evidence boundary

- Match the current checkout and actual serving process to the browser target before classifying an older screenshot. Record the route, served CSS/JS/font identity, fixture/state, Threadline theme, PhoenixStorybook toolbar mode, viewport and zoom.
- Capture the relevant visible content and inspect the element/container where clipping could occur. Do not infer a reviewed state from wrapper dimensions or content below the captured viewport.
- For font proof, await `document.fonts.ready`, explicitly load the approved family/weight combinations, inspect non-empty matching loaded `FontFace` entries, and check computed family roles on representative heading, reading/table and identifier content. `document.fonts.check()` alone is not proof that the intended face exists or rendered.
- Reuse the existing Storybook browser owner and token/font contracts. Keep source token/font proof distinct from browser-render proof, and static Storybook output distinct from mounted LiveView route, authorization, lifecycle and interaction behavior.
- Report only observed routes, modes, widths and states. This phase does not establish broad catalog coverage, all viewport/zoom combinations, comprehensive accessibility, every glyph, or operator comprehension.

---

## Registry Safety

| Registry | Blocks Used | Safety Gate |
|----------|-------------|-------------|
| None | None | Not applicable; no shadcn or third-party registry is used. |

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
