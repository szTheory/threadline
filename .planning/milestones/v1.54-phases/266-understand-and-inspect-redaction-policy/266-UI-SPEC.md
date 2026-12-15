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

## Maintainer Review Amendment — 2026-11-22

The maintainer's scan of the ordinary state found a redundant schema-only block,
matching-table heading/count, and green success panel. Keep the ordinary screen focused
on the configured redaction rules. Do not render an all-clear alert or repeat success
as another group label. Show only statuses that need review or change the next action;
put those affected tables before the ordinary matching rules. Show schema selection in
the mounted page only when there is a real choice, and qualify table names so the scope
travels with each item. Static ordinary stories do not render a fixed schema value or
inert selector. This supersedes the positive-match cue and standalone schema display
requirements below. Do not create a general schema inventory without a separate,
source-supported operator job.

## Maintainer Review Amendment — 2026-11-21

The initial live review found that the approved content and component arrangement still
read as crowded and unclear. This amendment supersedes the original hierarchy, control,
and copy decisions below where they conflict. Redesign the existing Redaction job inside
the approved Threadline brand and shared component system: make the job obvious, group
the result before its table details, use a consistent type and spacing scale, make counts
legible, and give refresh a clear priority over related links. Hide a schema control when
only one valid schema is available; when several are available, apply a selection as soon
as it changes. Keep one concise explanation of what the check covers and what it does not.

The PhoenixStorybook flow page must present a useful guide on first view rather than an
empty canvas. Keep story provenance and operational caveats concise and separate from
the product's visible copy. Preserve authorization, current-trigger-only limits, the
distinct no-policy/unavailable/invalid-schema outcomes, mounted zero-count proof, and
ordinary-fixture separation. Do not change policy SQL, semantics, routes, or public APIs.

### First-time task and language amendment — 2026-11-21

The maintainer's follow-up review shows that visual hierarchy alone is insufficient:
the job, terminology, count scope, and recovery path must agree across the route,
canonical inventory, screen, and flow guide. This amendment supersedes earlier exact
copy and zero-count presentation decisions where they conflict. The amended sections
above and Plan 266-04 are authoritative for the current implementation.

- **Job and timing:** Before relying on new audit history, compare the field rules your
  app uses with those installed on Threadline triggers for tables your app has set up
  Threadline to record. The page checks on entry and after schema selection. Use
  `Check again` after changing those rules or installing a Threadline migration. Do not
  show a `Last checked` timestamp; it does not change the operator's next decision.
- **Scope and result:** Explain that the schema is for your app's tables, not Threadline's
  audit storage. Count only tables your app has set up Threadline to record in that
  schema. A match means the compared field rules agree. It does not prove recording is
  enabled, cover every database table, or change older records or exports.
- **Field language:** Call the page `Audit field rules`; describe the two effects as
  `Excluded from audit history` and `Replaced before recording`. In a mismatch, identify
  the app's redaction settings and Threadline trigger rules. Avoid “filter rules,” “app
  settings,” and vague “database rules.”
- **Statuses:** Keep different field rules, a missing trigger, a trigger Threadline
  cannot compare, a failed comparison, no tables set up for recording, and an unavailable
  schema distinct. Show mismatches and table-specific reasons without requiring discovery.
  Global comparison failure may suggest checking database access; per-table copy should
  direct the operator to the table's specific reason and a supported recovery. A missing
  trigger is not a parsed policy mismatch; do not claim a leak.
- **Density:** Render only table groups with results. Do not show empty zero-count
  sections or duplicate helper sentences. Keep zero-count behavior proved through direct
  mounted assertions rather than requiring visually noisy empty buckets.
- **Navigation:** Drop generic Evidence and history links. Offer Coverage only where a
  missing trigger makes capture status the direct next task. Static previews should
  describe that live-only next step as plain text, not style it as an active link.
- **Action grouping:** Keep the `Check again` explanation visually grouped with that
  button; it explains when the page runs automatically and when rechecking adds value.
- **Storybook:** A story is a fixed example with inert controls. Identify that plainly at
  the top of the native story description. The job guide explains the real task, and its
  action labels match the visible product controls.

### Maintainer review amendment — 2026-11-22

Use **Audit field rules** as the operator-facing label. “Filtering rules” can sound like
query filters that select audit records, while this screen describes whether individual
fields are omitted or replaced before recording. Keep internal `redaction` route and
fixture identifiers stable.

The list is a simple `Tables` section: each schema-qualified table name appears once,
followed by only the field-rule groups it actually uses. Do not repeat a “Table” label,
create side-by-side exclusion/replacement columns, or hide rows behind disclosures. Put
tables with a mismatch or unreadable trigger rules before matching tables. Keep the
matching comparison details quiet; show the shared warning panel only for outcomes that
need attention. A table with no field rules gets a short neutral line.

Remove `Last checked` from all outcomes. The route checks on entry and explicit refresh;
the WebSocket updates the LiveView after a server event but does not poll the database.
The timestamp was metadata with no action value, so removing it must not be described as
continuous refresh.

Add a native component story for the production table list with excluded-only,
replacement-only, mixed, no-rule, many-table, mixed-result, and empty-schema examples.
Keep routine fictional business data separate from long-list stress fixtures. Add a
warning-panel variation to the shared Alert component story.

Reconcile route-specific language and proof through the existing `route.redaction` /
`job.operator-redaction-inspection` entry in
`examples/threadline_phoenix/e2e/support/operator-journey-inventory.json`. The durable
cross-catalog method is in
`../../conventions/operator-language-and-journey-curation.md`.

### Follow-up Storybook notes amendment — 2026-11-21

The maintainer found the prior Storybook provenance paragraph difficult to scan. Keep the
canonical route, job, fixture, proof references, and static-data limit in the native
Storybook description, but present them as short labeled references rather than a long
implementation narrative. Keep those IDs and fixture names out of the product screen and
flow instructions. Describe the live boundary in plain terms: the live page checks
administrator access and empty-result behavior; the static preview does not read live
database rules or prove access. Flow steps should use the same visible action labels as the
screen.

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

- **Job:** An authorized admin compares their app's field rules with current rules on Threadline triggers before relying on new audit history.
- **Hierarchy:** Lead with `Audit field rules`. In the ordinary state, show each table's field handling directly without an all-clear panel or matching-table heading/count. Put any issue summary and affected rows before the ordinary matching rules. Keep comparison tables for mismatches or rules Threadline cannot compare.
- **Primary visual anchor:** The configured field handling by schema-qualified table name. Differences and table-specific reasons should already be visible; do not make the operator expand a healthy row.
- **Scope:** When more than one audited-table schema is available, keep the live selector. Otherwise, identify scope in table names such as `public.delivery_attempts`; do not show a fixed schema-only block. Keep broader caveats in exceptional states where they change a decision. A field-rule match does not prove audit recording is enabled or affect existing records or exports.
- **Source labels:** In a mismatch, use `Your app's field rules` and `Threadline trigger rules`. Describe excluded fields as `Excluded from audit history` and masked fields as `Replaced before recording`.
- **Status meaning:** Keep field-rule differences, a missing trigger, trigger rules Threadline cannot compare, a failed comparison, no tables set up for recording, and an unavailable schema distinct. Do not show empty status groups or imply a leak.
- **Storybook:** Add a native Redaction screen/state example rendered through the production presentation and a named `operator_redaction_inspection` flow guide. Keep Storybook purpose, fixture provenance, source/proof links, and static/read-only caveats in its normal story documentation, outside `.threadline-ui`.
- **Story states:** The ordinary deterministic fixture uses a clearly identified fictional delivery-service app. Give no-table, missing-trigger, uncomparable-trigger-rules, failed-comparison, and unavailable-schema outcomes distinct stories. Do not put sensitive-value canaries or long/boundary stress data in the ordinary fixture.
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

Use the shared semantic type scale. Keep the page title, overall result, table-group labels, body copy, metadata, and identifiers visibly distinct without making every section title a headline. The final type sizes and spacing must be checked in the live review; source rules alone do not prove the hierarchy reads well.

| Role | Size | Weight | Line Height |
|------|------|--------|-------------|
| Labels — Geist | 12px | SemiBold (600) | 1.2 |
| Page and task headings — Familjen Grotesk | Existing heading token | SemiBold (600) | 1.2 |
| Body and controls — Geist | 16px | Regular (400) | 1.55 |
| Dense data / identifiers — Geist or IBM Plex Mono | 13px | Regular (400) | 1.4 Geist; 1.5 IBM Plex Mono |

Keep schema, field, and replacement identifiers in IBM Plex Mono; use body typography for schema-qualified table names so they read as list headings rather than code. Do not wrap away part of an identifier or hide the full value. Use sentence case for headings and reserve all-caps labels for the existing 12px label role where already present.

## Color

Treat the 60/30/10 split as a surface-balance guide. The percentages below are not a new palette: the approved brand's measured shares and semantic roles remain authoritative.

| Role | Value | Usage |
|------|-------|-------|
| Dominant (~60%) | Dark default: Threadline Black `#0B1020`; light: Paper `#F7F9FC` | Main page background. The brand specifies approximately 62% dark / 64% light. |
| Secondary (~30%) | Dark: Graphite `#141B2D`; light: Card White `#FFFFFF` | Sections, rows, and raised content surfaces. The brand specifies approximately 24% dark / 22% light. |
| Accent (≤10%) | Dark: Thread Blue `#4F8CFF`; light: Thread Blue Deep `#1557C0` | Use the existing link, focus, selection, and primary-action roles. The brand palette allocates about 3%. |
| Destructive | None for this read-only job | There are no destructive actions or destructive confirmations in Phase 266. |

Accent reserved for: links, visible keyboard-focus rings, selected schema/control state, and the primary `Check again` action. Keep status meaning in words; color only reinforces the written status. Use warning/success tokens only with their existing explicit labels, not as a color-only signal. Do not use Stitch Blue `#4781E6` for text or controls; it is the logo thread color.

Dark is the default theme; light is a complete theme. Apply the matching tokens from `brand/BRAND.md`, `brand/brand.json`, and the functional operator stylesheet. Storybook must follow its selected mode on the live document root as well as component sandboxes; check the saved Storybook mode and `html.psb` / `html.psb:dark` before treating a dark appearance as a theme defect.

## Copywriting Contract

| Element | Copy |
|---------|------|
| Page title | `Audit field rules` |
| Primary CTA | `Check again`; the page also checks on entry and after schema selection |
| Schema control | Hide when the selected schema is the only choice; offer the current valid schema and any available alternatives |
| Overall result | Show a status only when the result needs review or changes the next action; do not add a celebratory all-clear panel |
| No tables | `No tables are set up for audit history in <schema>`; tell operators who expected tables to check app capture rules |
| Unavailable comparison | Say the page could not read installed trigger rules, that this does not show whether Threadline is recording changes, and offer retry/database-access guidance |
| Unavailable schema | Explain that the link may be mistyped or stale because the schema was removed, and offer available schema choices. If none are available, tell the operator to check the database connection and where the app's tables are installed; do not assume `public` is the right recovery |
| Destructive confirmation | None — this job is read-only. |

Keep no-table, missing-trigger, different-rules, trigger-rules-cannot-be-compared, unavailable-comparison, and unavailable-schema states distinct, with the supported next action for each. The result scope and limits are part of the operator's decision, not a compliance or historical-data claim.

## Interaction and Accessibility

- Keep `Schema of your app's tables` programmatically associated with the native select. A selection applies immediately. Keep `Check again` as the separately named refresh action.
- Keep each table and its field handling visible in the list; do not require a disclosure to find a configured rule. Tab reaches the schema picker, refresh action, and any available contextual links. Show the approved visible focus ring in both themes.
- Keep errors announced through the existing `role="alert"` regions. Preserve clear status words and the `Your app's field rules` / `Threadline trigger rules` labels; no issue may rely on color alone. A healthy match is implicit and should not be promoted to a success alert.
- Keep table row headers scoped and the existing data labels available when the responsive table stacks into labeled cards. Long schema/table/field values must remain readable and available without page-level horizontal clipping.
- Review the affected task at 390×844 (narrow) and 1440×900 (wide) as representative viewports. Preserve the existing responsive transition: labeled card rows below the 1280px desktop breakpoint and the dense table at/above it.
- Review dark and light modes, keyboard-only completion, visible focus, accessible labels/status, and the complete inspection task. Storybook screenshots are static visual examples; mounted LiveView/browser owners remain responsible for routing, authorization, database reads, refresh, and focus behavior.

## UI Considerations

Applicable state considerations: 17 total, 14 resolved / explicit, 3 dismissed / reason, 0 unresolved, 0 backstop. These are design-contract resolutions, not implementation or test results.

| Category | Element(s) | Status | Resolution / Reason |
|----------|------------|--------|---------------------|
| empty | E1 result list (`list-collection`) | resolved / explicit | Show one no-table summary when the app has no tables set up for Threadline recording in the selected schema. Hide empty result groups. |
| loading | E1 result list (`list-collection`) | resolved / explicit | During refresh, `Check again` shows `Checking rules…` and is disabled by `phx-disable-with`; static stories do not simulate a pending request. |
| error | E1 result list (`list-collection`) | resolved / explicit | Keep a failed comparison, trigger rules Threadline cannot compare, a missing trigger, and different field rules distinct. A failure never reads as a match. |
| populated | E1 result list (`list-collection`) | resolved / explicit | The ordinary fixture compares the app's capture rules with installed trigger rules through the shared production renderer. |
| partial | E1 result list (`list-collection`) | resolved / explicit | Keep trigger rules Threadline cannot compare distinct from a missing trigger and different field rules; show the specific reason and supported recovery in the table detail. |
| overflow | E1 result list (`list-collection`) | resolved / explicit | Retain the production responsive layout: labeled card rows below 1280px and the dense table at or above 1280px. Keep all row labels and values available without clipping at the affected-job review widths of 390×844 and 1440×900. |
| zero-one-many | E1 result list (`list-collection`) | resolved / explicit | Keep counts readable and scoped to tables the app has set up Threadline to record. Omit zero-count result groups. |
| empty | E2 schema form and control (`form`, `interactive-control`) | resolved / explicit | Hide the selector when there is one choice; if the current valid schema differs from the sole table-bearing schema, show both so the operator can switch. |
| loading | E2 schema form and control (`form`, `interactive-control`) | resolved / explicit | Schema selection patches the URL; it has no separate empty form or loading screen. The inspection result owns its own unavailable and refresh states. |
| error | E2 schema form and control (`form`, `interactive-control`) | resolved / explicit | Show the unavailable URL schema and the available schema choices. Do not force a return to `public`. |
| partial | E2 schema form and control (`form`, `interactive-control`) | dismissed / reason | This single-select form has no partial-field state. Preserve its form error as the invalid-schema outcome. |
| long-text | E2 schema form and control (`form`, `interactive-control`) | resolved / explicit | Keep long schema values readable and reflowing without clipping. Rendered schema and error values remain escaped text through the HEEx renderer. |
| loading | E3 refresh control (`interactive-control`) | resolved / explicit | Keep `phx-disable-with="Checking rules…"` feedback on `Check again` during refresh. |
| error | E3 refresh control (`interactive-control`) | resolved / explicit | Announce a failed comparison in the existing `role="alert"` state with retry guidance; do not show it as matched. |
| long-text | E3 refresh control (`interactive-control`) | dismissed / reason | This fixed-label button has no user-supplied long-text value. Long content belongs to the result list or scope note. |
| overflow | E4 inspection scope note (`static-content`) | resolved / explicit | Keep the full scope statement readable at narrow widths, including limits around enabled recording, existing audit records, and exports. |
| long-text | E4 inspection scope note (`static-content`) | resolved / explicit | Keep the statement short enough to scan while naming which tables are counted and what a match does not establish. |

Evidence and owner mapping: current renderer evidence is `PolicyRedactionLive.render/1` and its `schema_options/3`, `policy_refresh/1`, `render_invalid_schema/1`, and `redaction_policy_summary/1` helpers. Mounted proof requirement RED-04 retains zero-count copy, authorization, no-table, uncomparable-trigger, invalid-schema, and no-leak proof. Affected-job review requirement RED-05 is bounded by the existing 390×844 and 1440×900 viewports and the 1280px card/table transition. These are source contracts, not claims of live visual proof.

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
