---
phase: "266"
slug: "understand-and-inspect-redaction-policy"
status: approved
reviewed_at: "2026-11-20"
shadcn_initialized: false
preset: none
created: "2026-11-20"
---

# Phase 266 — UI Design Contract

> Visual and interaction contract for the existing read-only Redaction inspection job.

## Design System

| Property | Value |
|----------|-------|
| Tool | Manual — project-owned Threadline Operator Surface design system |
| Preset | Not applicable; no shadcn preset |
| Component library | Threadline Phoenix LiveView / HEEx function components |
| Icon library | `Threadline.OperatorSurface.Components.Icon` (project-owned inline SVG) |
| Font | Geist for reading and tables; Familjen Grotesk for headings; IBM Plex Mono for schema, table, and field names |

The project is Elixir/Phoenix LiveView, not React. `components.json`, shadcn, Radix, and third-party component registries are not part of this phase. Reuse the existing production renderer and shared components; do not introduce a library or parallel UI layer.

## Component Inventory

Enumerated by `find lib/threadline/operator_surface/ui lib/threadline/operator_surface/components -type f -name '*.ex' -print | sort` — 10 components — threadline@1.2.0 — 2026-11-20.

> Inventory is enumerated from the project-owned production component source. This is a non-exhaustive known-good list, not a closed allowlist.

Independent filesystem cross-check: `rg --files lib/threadline/operator_surface/ui lib/threadline/operator_surface/components | rg '\.ex$' | wc -l` returned 10; it agrees with the primary enumeration. The package version is `@version "1.2.0"` in `mix.exs`.

| Component | Import path | Notes |
|-----------|-------------|-------|
| Page shell and header | `Threadline.OperatorSurface.UI.Page.shell/1`, `Threadline.OperatorSurface.UI.Page.page_header/1` | Shared theme, navigation, page title, and lede for the existing screen. |
| Key/value summary | `Threadline.OperatorSurface.UI.Display.kv/1` | Use for the existing compact inspection counts; keep labels and values explicit. |
| Icon | `Threadline.OperatorSurface.Components.Icon.icon/1` | Decorative cue beside a labeled link; never an icon-only action. |
| Redaction screen renderer | `Threadline.OperatorSurface.Live.PolicyRedactionLive.render/1` | Source of truth for the screen and state stories. Extract only the smallest shared presentation boundary needed to render deterministic Storybook data. |

The source set also includes `UI.Actions`, `UI.Data`, `UI.Form`, `UI.Overlay`, `Components.Logo`, `Components.SurfaceHeader`, and `Components.UnsupportedView`; consult the live exports and `DESIGN-SYSTEM.md` when a screen need falls outside the examples above.

## Phase 266 Task Contract

- **Job:** An authorized administrator compares the host application's configured redaction policy with current deployed database trigger definitions at `/audit/policy/redaction`.
- **Hierarchy:** Keep the current `Redaction policy` page title, schema picker, `Refresh policy inspection` action, summary/status, and per-status sections. Put configured-versus-deployed meaning and the inspection-limit sentence close to the summary, before table-level detail.
- **Primary visual anchor:** The configured-versus-deployed comparison rows within the per-status sections. Keep their status heading and count visible above the detail; retain the existing shared table and row presentation.
- **Scope sentence:** Preserve the current exact copy: “This inspection compares current deployed trigger definitions only. It does not establish whether historical audit rows or downstream exports were redacted.”
- **Source labels:** Keep “Configured: host application policy. Deployed: current database trigger definition.” so the two columns have an explicit source.
- **Status meaning:** Keep `Redaction drift detected`, `Could not inspect`, `Configured policy matches deployed trigger policy`, and `No configured policy to compare` distinct. A zero-count category is not an absent policy, an unreadable deployment, or an invalid schema.
- **Storybook:** Add a native Redaction screen/state example rendered through the production presentation and a named `operator_redaction_inspection` flow guide. Keep Storybook purpose, fixture provenance, source/proof links, and static/read-only caveats in its normal story documentation, outside `.threadline-ui`.
- **Story states:** The ordinary deterministic fixture includes configured tables and readable comparison detail, including any zero-count categories needed to show their explanatory copy. Give no-configured-policy, unreadable-deployment, invalid-schema, and refresh-in-flight appearances distinct state stories only where their operator meaning differs. Do not put sensitive-value canaries or long/boundary stress data in the ordinary fixture.
- **Static boundary:** Storybook examples describe the operator job; they do not establish authorization, routing, database reads, refresh behavior, focus behavior, or mutations. Keep those claims with mounted owners.
- **Canonical links:** Story documentation points to `route.redaction`, `job.operator-redaction-inspection`, and `proof-redaction-1` / `proof-redaction-2` in `examples/threadline_phoenix/e2e/support/operator-journey-inventory.json`. Add fixture and story source references to that same inventory; do not create another registry.
- **Explicit exclusions:** Do not change policy semantics/SQL, capture behavior, route or public API contracts, historical-row behavior, or downstream-export behavior. Do not imply compliance, historical scrubbing, or confirmed data leakage.

## Spacing Scale

Declared values (multiples of 4), using the existing operator-surface scale:

| Token | Value | Usage |
|-------|-------|-------|
| xs | 4px | Icon/text gap and tight inline spacing |
| sm | 8px | Label/control gaps and compact grouping |
| md | 16px | Default component padding and row spacing |
| lg | 24px | Separation between related sections |
| xl | 32px | Major page grouping |
| 2xl | 48px | Large page-level break |
| 3xl | 64px | Page-level spacing when needed, composed from existing 48px and 16px tokens |

Exceptions: Existing stylesheet aliases at 12px, 20px, and 40px remain valid where the production component already uses them. Reuse `--tl-space-*`; do not add or rename global spacing tokens for this slice.

## Typography

Use exactly these four sizes and two weights for this task: the existing 12px label, 13px dense-data, 16px body, and 28px heading roles. Current Redaction section titles use the 28px heading token.

| Role | Size | Weight | Line Height |
|------|------|--------|-------------|
| Labels — Geist | 12px | SemiBold (600) | 1.2 |
| Section and page headings — Familjen Grotesk | 28px | SemiBold (600) | 1.2 |
| Body and controls — Geist | 16px | Regular (400) | 1.55 |
| Dense data / identifiers — Geist or IBM Plex Mono | 13px | Regular (400) | 1.4 Geist; 1.5 IBM Plex Mono |

Keep schema, table, field, and replacement identifiers in IBM Plex Mono; do not wrap away part of an identifier or hide the full value. Use sentence case for headings and reserve all-caps labels for the existing 12px label role where already present.

## Color

Treat the 60/30/10 split as a surface-balance guide. The percentages below are not a new palette: the approved brand's measured shares and semantic roles remain authoritative.

| Role | Value | Usage |
|------|-------|-------|
| Dominant (~60%) | Dark default: Threadline Black `#0B1020`; light: Paper `#F7F9FC` | Main page background. The brand specifies approximately 62% dark / 64% light. |
| Secondary (~30%) | Dark: Graphite `#141B2D`; light: Card White `#FFFFFF` | Sections, rows, and raised content surfaces. The brand specifies approximately 24% dark / 22% light. |
| Accent (≤10%) | Dark: Thread Blue `#4F8CFF`; light: Thread Blue Deep `#1557C0` | Use the existing link, focus, selection, and primary-action roles. The brand palette allocates about 3%. |
| Destructive | None for this read-only job | There are no destructive actions or destructive confirmations in Phase 266. |

Accent reserved for: links, visible keyboard-focus rings, selected schema/control state, and the primary `Refresh policy inspection` action. Keep status meaning in words; color only reinforces the written status. Use warning/success tokens only with their existing explicit labels, not as a color-only signal. Do not use Stitch Blue `#4781E6` for text or controls; it is the logo thread color.

Dark is the default theme; light is a complete theme. Apply the matching tokens from `brand/BRAND.md`, `brand/brand.json`, and the functional operator stylesheet. Storybook must follow its selected mode on the live document root as well as component sandboxes; check the saved Storybook mode and `html.psb` / `html.psb:dark` before treating a dark appearance as a theme defect.

## Copywriting Contract

| Element | Copy |
|---------|------|
| Primary CTA | `Refresh policy inspection` |
| Schema action | `Apply schema` |
| Empty state heading | `No configured policy to compare` |
| Empty state body | `No configured redaction policies were found for this inspection.` |
| Zero-count categories | Preserve the current section headings with `(0)` and exact explanations: `No redaction drift detected.`, `All configured tables introspected.`, and `No matching deployed policy rows yet.` |
| Unavailable state | Heading `Policy inspection unavailable`; body `Policy inspection is unavailable for schema {schema}. Retry the inspection before treating policy as matched.` |
| Invalid-schema state | Preserve `Could not load redaction policy for {schema}: {message}. Choose a schema from the list or use public schema.` and the `Use public schema` recovery link. |
| Destructive confirmation | None — this job is read-only. |

Preserve the current short state copy unless the task review identifies a concrete ambiguity. Keep no configured policy, configured zero-count categories, unreadable deployment, and invalid schema distinguishable. The inspection-limit and source-label copy in the task contract are part of the operator's result, not a compliance or historical-data claim.

## Interaction and Accessibility

- Keep the `Host schema` label programmatically associated with the native select; submit with `Apply schema`. Keep `Refresh policy inspection` as a separately named button.
- Keep row details as native keyboard-operable disclosures. Tab reaches the schema picker, its submit action, refresh, disclosure summaries, and available contextual links; Enter/Space operates the native controls. Show the approved visible focus ring in both themes.
- Keep errors announced through the existing `role="alert"` regions. Preserve clear status words and the existing configured/deployed field labels; no result may rely on color alone.
- Keep table row headers scoped and the existing data labels available when the responsive table stacks into labeled cards. Long schema/table/field values must remain readable and available without page-level horizontal clipping.
- Review the affected task at 390×844 (narrow) and 1440×900 (wide) as representative viewports. Preserve the existing responsive transition: labeled card rows below the 1280px desktop breakpoint and the dense table at/above it.
- Review dark and light modes, keyboard-only completion, visible focus, accessible labels/status, and the complete inspection task. Storybook screenshots are static visual examples; mounted LiveView/browser owners remain responsible for routing, authorization, database reads, refresh, and focus behavior.

## UI Considerations

Applicable state considerations: 17 total, 14 resolved / explicit, 3 dismissed / reason, 0 unresolved, 0 backstop. These are design-contract resolutions, not implementation or test results.

| Category | Element(s) | Status | Resolution / Reason |
|----------|------------|--------|---------------------|
| empty | E1 result list (`list-collection`) | resolved / explicit | Preserve each zero-row section's `(0)` heading and exact helper text: “No redaction drift detected.”, “All configured tables introspected.”, and “No matching deployed policy rows yet.” `empty_section_label/2` uses the distinct no-configured-policy body when there are no configured tables; zero-count categories never imply absent policy. |
| loading | E1 result list (`list-collection`) | resolved / explicit | During refresh, the existing `Refresh policy inspection` control shows `Inspecting policy…` and is disabled by `phx-disable-with`; current result content remains available while the request is in flight. Static pending stories remain labeled visual-only. |
| error | E1 result list (`list-collection`) | resolved / explicit | Keep `Policy inspection unavailable`, `Could not inspect`, `Redaction drift detected` for missing-trigger drift, and `Configured policy matches deployed trigger policy` distinct. Failed or unreadable inspection never reads as a match; the unavailable state gives retry guidance. |
| populated | E1 result list (`list-collection`) | resolved / explicit | The ordinary deterministic policy fixture shows configured and deployed values side by side, with their source labels, explicit status words, and expandable per-table detail through `PolicyRedactionLive.render/1`. |
| partial | E1 result list (`list-collection`) | resolved / explicit | Keep a table that cannot be introspected under `Could not inspect`; partial introspection never reads as a full match. |
| overflow | E1 result list (`list-collection`) | resolved / explicit | Retain the production responsive layout: labeled card rows below 1280px and the dense table at or above 1280px. Keep all row labels and values available without clipping at the affected-job review widths of 390×844 and 1440×900. |
| zero-one-many | E1 result list (`list-collection`) | resolved / explicit | Keep section counts accurate at zero, one, and many. At zero, retain the `(0)` heading and the matching helper text instead of replacing it with a generic empty state. |
| empty | E2 schema form and control (`form`, `interactive-control`) | dismissed / reason | `schema_options/2` always includes `public` and the selected schema, so the selector has no empty-options state. Unavailable data and invalid schema are separate inspection outcomes. |
| loading | E2 schema form and control (`form`, `interactive-control`) | resolved / explicit | Schema selection patches the URL; it has no separate empty form or loading screen. The inspection result owns its own unavailable and refresh states. |
| error | E2 schema form and control (`form`, `interactive-control`) | resolved / explicit | Preserve the exact invalid-schema copy: `Could not load redaction policy for {schema}: {message}. Choose a schema from the list or use public schema.` Keep the `Use public schema` recovery link. |
| partial | E2 schema form and control (`form`, `interactive-control`) | dismissed / reason | This single-select form has no partial-field state. Preserve its form error as the invalid-schema outcome. |
| long-text | E2 schema form and control (`form`, `interactive-control`) | resolved / explicit | Keep long schema values readable and reflowing without clipping. Rendered schema and error values remain escaped text through the HEEx renderer. |
| loading | E3 refresh control (`interactive-control`) | resolved / explicit | Keep the existing `phx-disable-with="Inspecting policy…"` feedback on `Refresh policy inspection` during an in-flight refresh. |
| error | E3 refresh control (`interactive-control`) | resolved / explicit | Announce inspection failure in the existing unavailable `role="alert"` state with retry guidance; do not show an unavailable result as matched. |
| long-text | E3 refresh control (`interactive-control`) | dismissed / reason | This fixed-label button has no user-supplied long-text value. Long content belongs to the result list or scope note. |
| overflow | E4 inspection scope note (`static-content`) | resolved / explicit | Keep the complete inspection-limit sentence available and allow it to wrap/reflow at narrow widths without clipping, including both historical-row and downstream-export limits. |
| long-text | E4 inspection scope note (`static-content`) | resolved / explicit | Preserve the exact sentence: “This inspection compares current deployed trigger definitions only. It does not establish whether historical audit rows or downstream exports were redacted.” Allow wrapping without hiding either limit. |

Evidence and owner mapping: current renderer evidence is `PolicyRedactionLive.render/1` and its `schema_options/2`, `policy_refresh/1`, `render_invalid_schema/1`, `redaction_policy_summary/1`, and `empty_section_label/2` helpers. Mounted proof requirement RED-04 calls for configured-schema zero-count headings and exact helper copy while retaining distinct authorization, no-policy, unreadable-deployment, invalid-schema, and no-leak proof. Affected-job review requirement RED-05 is bounded by the existing 390×844 and 1440×900 viewports and the 1280px card/table transition. These are contract targets; this spec does not claim the required future assertions already exist or pass.

## Registry Safety

| Registry | Blocks Used | Safety Gate |
|----------|-------------|-------------|
| None — no shadcn or third-party registry | None | Not applicable; no registry blocks are declared or included. |

## Source Decisions

| Source | Decisions Used |
|--------|---------------|
| `.planning/REQUIREMENTS.md` and `266-CONTEXT.md` | Existing read-only job; preserve accurate current copy; configured zero-count versus absent/unreadable/invalid states; native Storybook task coverage; mounted proof; scope limits. |
| `.planning/ROADMAP.md` and `.planning/STATE.md` | One task-coherent Phase 266; keep the completed dependency patch outside this phase, preserve existing preview/database ownership, and bound the affected-job review. |
| `brand/BRAND.md`, `brand/brand.json`, `brand/assets/README.md` | Approved dark/light palette, type families and hierarchy, calm/exact voice, and status words before color. |
| `lib/threadline/operator_surface/style/01_tokens.css` and `DESIGN-SYSTEM.md` | Existing semantic aliases, spacing tokens, typography roles, responsive breakpoint, and shared component boundaries. |
| `test/threadline/brandbook_token_parity_test.exs` | Source inspection confirms the intended parity contract maps approved contrast roles, operation colors, and distinct control/divider edges to both functional theme lanes; this research did not execute the test. |
| `examples/threadline_phoenix/e2e/support/operator-journey-inventory.json` | Canonical `route.redaction`, `job.operator-redaction-inspection`, source refs, state map, and mounted proof owners. |
| `266-RESEARCH.md` | Not present yet; UI contract proceeds from approved context and current source. Planning research can refine implementation details without reopening locked visual/scope decisions. |

## Checker Sign-Off

- [x] Dimension 1 Copywriting: PASS
- [x] Dimension 2 Visuals: PASS
- [x] Dimension 3 Color: PASS
- [x] Dimension 4 Typography: PASS
- [x] Dimension 5 Spacing: PASS
- [x] Dimension 6 Registry Safety: PASS
- [x] Dimension 7 Inventory Provenance: PASS

**Approval:** approved
