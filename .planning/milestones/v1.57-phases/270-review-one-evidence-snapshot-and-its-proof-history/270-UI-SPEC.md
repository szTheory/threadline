---
phase: "270"
slug: "review-one-evidence-snapshot-and-its-proof-history"
status: approved
shadcn_initialized: false
preset: none
created: "2026-12-07"
reviewed_at: "2026-12-07"
---

# Phase 270 — UI Design Contract

> Visual and interaction contract for the selected Evidence review task. The approved [phase context](270-CONTEXT.md), [requirements](../../REQUIREMENTS.md), current [brand guide](../../../brand/BRAND.md), and [Storybook review learnings](../../ui-reviews/2026-12-07-storybook-journey-learnings.md) are authoritative.

## Design System

| Property | Value |
|----------|-------|
| Tool | Manual, repository-native Threadline Operator Surface |
| Preset | Not applicable; no shadcn preset |
| Component library | Local `Phoenix.Component` functions and Phoenix LiveView/HEEx |
| Icon library | `Threadline.OperatorSurface.Components.Icon`; reuse existing icons |
| Font | Geist for body and tables, Familjen Grotesk for headings, IBM Plex Mono for references |

The phase uses the current PhoenixStorybook and shared production presenters. Do not add React, a Fablebook adapter, a new dependency, a parallel inventory, or a broad redesign. Dark is the default theme; light remains a complete supported theme.

## Component Inventory

Enumerated by `rg --files lib/threadline/operator_surface/ui lib/threadline/operator_surface/components | wc -l` — 10 components — threadline@1.2.0 — 2026-12-07.

Cross-check: `find lib/threadline/operator_surface/ui lib/threadline/operator_surface/components -type f -name '*.ex' | wc -l` — 10 files; counts agree. The package version is the project version in `mix.exs`. This is a source inventory of the hand-authored design system, not a third-party package export list. It is non-exhaustive and is not a closed allowlist.

| Component | Import path | Notes |
|-----------|-------------|-------|
| Actions | `Threadline.OperatorSurface.UI.Actions` | Use semantic links for Evidence navigation and existing button variants for real actions. |
| Data | `Threadline.OperatorSurface.UI.Data` | Reuse the distinct no-data and error states. Do not collapse a failed read into no results. |
| Display | `Threadline.OperatorSurface.UI.Display` | Use existing status badges, alerts, key/value presentation, and exact-reference copy. |
| Form | `Threadline.OperatorSurface.UI.Form` | Known-good project component; this phase adds no form controls. |
| Overlay | `Threadline.OperatorSurface.UI.Overlay` | Existing tooltip and clipboard feedback patterns; keep feedback inside the owning preview. |
| Page | `Threadline.OperatorSurface.UI.Page` | Reuse the app shell, page header, and responsive page structure. |
| Icon | `Threadline.OperatorSurface.Components.Icon` | Use existing history and navigation glyphs only. |
| Logo | `Threadline.OperatorSurface.Components.Logo` | Keep the current theme-aware brand lockup. |
| Surface header | `Threadline.OperatorSurface.Components.SurfaceHeader` | Reuse where the shared shell calls for it. |
| Unsupported view | `Threadline.OperatorSurface.Components.UnsupportedView` | Use the existing host-capability-disabled presentation. It is distinct from host authorization denial. |

## Phase Interaction Contract

### Task path

1. Start at Retention's existing **Review evidence** handoff. It selects the `retention_run` subject; the reviewer selects the exact Offboarded Co retention-run reference in Evidence latest.
2. Present one selected record with its subject, exact reference, recorded time, status, verdict, and only the existing summary and provenance presentation. Keep the subject and reference visible as the identity of the record.
3. **View proof history** opens history for that same subject and exact reference. **Back to latest for Retention run** returns to latest for that same pair. The repeat walkthrough starts from the selected-reference URL and follows the same path.

Preserve `/evidence` and its existing `subject`, `subject_ref_json`, and `mode` query keys. History navigation and return-to-latest must keep the same `subject` and exact `subject_ref_json`; the return uses `mode=latest`, not an unfiltered subject listing. Human-facing copy may say **Retention run** while the query value remains `retention_run`.

Use one useful action at each step: the Retention handoff, **View proof history** on the selected result, and the return-to-latest link in history. Keep the record reference copyable through the existing reference component, with its specific accessible name **Copy subject ref** and a readable full value. Do not add a second generic CTA, an inert control, or a route that drops the selected reference.

The primary visual anchor is the selected Evidence record: the **Proven** verdict and exact subject reference lead, followed by recorded time and safe summary/provenance. The Evidence scope supports that anchor; it does not compete with it as a second summary grid.

### Disclosure and claim boundary

- Show the selected subject, exact reference, recorded time, status, verdict, and the existing summary/provenance projection. Use the current safe provenance summary; do not expose arbitrary `EvidenceRecord.detail`, extra provenance values, or actor identifiers.
- Keep status and verdict labels explicit and use existing status words with their semantic color. Color never replaces the label.
- State that **Proven** applies only to the recorded snapshot. It does not independently establish purge completion, complete capture, or absence of other activity.
- Treat Offboarded Co only as the existing retention boundary fixture. Do not describe it as an account departure, general retention proof, purge verification, or capture-completeness proof.
- If writer or entrypoint metadata is shown, identify it as caller-overridable recorded metadata, not verified or authenticated identity.

### PhoenixStorybook catalog

- Add a production-rendered Evidence screen with distinct **populated**, **no match**, **read failure**, and **host capability disabled** stories. Keep the four examples separately selectable and truthful.
- Add distinct first-time and repeat-review flow stories. The first-time flow shows the Retention handoff, then selecting the Offboarded Co record in latest Evidence, then opening its proof history and returning to that same reference. The repeat flow begins at the selected-reference URL.
- Link the stories from the existing canonical journey inventory and preserve its route, scenario, fixture, and proof references. Do not create another registry.
- Static stories establish fixed presentation only. They do not simulate host routing, authorization, database reads, or successful retry. Omit Retry from the static read-failure story; keep the real Retry control on the mounted Evidence route. Authentication denial remains a host route result and is not a static Evidence state.
- Keep mounted Evidence owners as the proof boundary for host authorization, current query behavior, distinct no-match/read-failure/host-disabled outcomes, exact subject/reference navigation, and the real Retry control.
- Keep loading not applicable: the current route has no rendered loading state. Do not add a spinner or loading story for this phase.
- Use deterministic ordinary Offboarded Co data for the happy path. Keep long-reference stress data separate from ordinary business data. Use the Threadline theme wrapper and named stories nested by catalog level.

### Responsive and accessible behavior

- Reflow the complete task at 320 CSS pixels without horizontal page overflow. Let long references wrap with `overflow-wrap: anywhere`; preserve the complete value through the existing copy affordance and full-value access on hover and keyboard focus. Keep the complete value readable when scripts are disabled.
- Preserve the existing minimum control target. Do not shrink the copy or navigation controls to fit. Keep a visible 2px theme-aware focus ring and make every real link and control keyboard operable in task order.
- Use the existing responsive layout and shared production components. At narrow widths, stack labels and values and allow action links to wrap. Do not add a dense metadata grid or use ellipsis as the only way to read a reference.
- Render both supported themes in Storybook. Apply the Threadline theme wrapper to product UI and let theme styles follow the selected Storybook document root state; do not depend only on the page sandbox class.
- Do not use middle-dot separators in interface copy or Storybook examples.

## Spacing Scale

Use this phase's 8-point spacing scale for phase-owned layout gaps. Existing shared components retain their established internal spacing. The listed values map to existing tokens; compose 64px from two 32px tokens without adding a new token.

| Token | Value | Usage |
|-------|-------|-------|
| `--tl-space-1` | 4px | Icon and inline-label gap |
| `--tl-space-2` | 8px | Compact control and card spacing |
| `--tl-space-4` | 16px | Default body and record spacing |
| `--tl-space-6` | 24px | Separate record sections |
| `--tl-space-8` | 32px | Major screen grouping |
| `--tl-space-12` | 48px | Page-level separation |
| Two `--tl-space-8` gaps | 64px | Rare page-level break |

Exceptions: none. All values are multiples of four.

## Typography

Use exactly these four sizes and two weights in this phase. Keep the existing font roles and line-height tokens.

| Role | Size | Weight | Line Height |
|------|------|--------|-------------|
| Labels and status text | 12px | Semibold (600) | 1.2 |
| Exact references and IDs | 13px | Regular (400) | 1.5 |
| Body, record summary, and metadata | 16px | Regular (400) | 1.55 |
| Page and section headings | 28px | Semibold (600) | 1.2 |

Use Geist for body/metadata, IBM Plex Mono for exact references, and Familjen Grotesk for headings. Do not introduce 500-weight text or a display size for this task.

## Color

Use the brand's 60/30/10 surface-role allocation. These are role proportions, not a requirement to fill the full accent allowance; the approved brand describes its current background/card/accent use as approximately 62/24/3 in dark and 64/22/3 in light.

| Role | Value | Usage |
|------|-------|-------|
| Dominant (60%) | Dark `#0B1020` Threadline Black; light `#F7F9FC` Paper | App/page background |
| Secondary (30%) | Dark `#141B2D` Graphite; light `#FFFFFF` Card White | Evidence scope and record surfaces |
| Accent (10% maximum) | Dark `#4F8CFF` Thread Blue; light `#1557C0` Thread Blue Deep | Reserved for named navigation links, the focused-control ring, and the selected subject/reference indication |
| Destructive | Not used | This review task has no destructive action |

Accent reserved for: **Review evidence**, **View proof history**, **Back to latest for Retention run**, visible focus rings, and the selected subject/reference indication. Use existing semantic status colors with written labels for Evidence verdicts and read failures. Stitch Blue `#4781E6` is for the logo thread, not text, links, or controls.

## Copywriting Contract

| Element | Copy |
|---------|------|
| Primary CTA | **Review evidence** on the existing Retention handoff. On a selected record use **View proof history**; in history use **Back to latest for Retention run**. |
| Empty state heading | **No Threadline evidence for this selection** |
| Empty state body | **No evidence was recorded for this subject and reference. This does not establish whether other activity occurred. Check the exact reference or return to Retention to choose another run.** |
| Read-failure state | Heading: **Evidence unavailable**. Body: **The read failed for this selection. Retry the read; no empty result is implied.** The mounted route has the real **Retry** control; the static Storybook story does not. |
| Host-capability-disabled state | Heading: **Evidence unavailable**. Body: **This capability is unavailable in this support lane. This is not a permissions issue. Use `mix threadline.evidence.show` or the `Threadline.Evidence` API instead.** |
| Claim boundary | **Proven applies only to the recorded snapshot. It does not independently establish purge completion, complete capture, or absence of other activity.** |
| Destructive confirmation | None. This phase contains review and navigation only. |

Use calm, exact operator language. Avoid “tamper-proof,” compliance claims, “verified identity,” and middle-dot separators.

## UI Considerations

Applicable state considerations resolved: 7 covered, 1 dismissed with a reason, 0 backstop, 0 unresolved. The probe used explicit element classifications for the Evidence result list, record summary, exact-reference control, and latest/history navigation.

| Category | Element(s) | Status | Resolution / Reason |
|----------|------------|--------|---------------------|
| Empty | Evidence result list | ✅ covered | Use the separate no-match story and the Copywriting Contract's exact empty-state explanation; never imply that no match proves no other activity. |
| Loading | Results, reference control, navigation | dismissed | The current Evidence route has no rendered loading state. Add no spinner, skeleton, or loading story. |
| Error | Evidence read and result list | ✅ covered | Keep read failure separate from no match, state that no empty result is implied, and expose Retry only on the mounted route. |
| Populated | Latest record and proof history | ✅ covered | Show the selected Offboarded Co snapshot with only approved fields; keep the existing returned proof-history order and one relevant action. |
| Partial | Optional summary/provenance fields | ✅ covered | Use the existing safe fallback when recorded provenance is absent. A failed read renders the distinct unavailable state, not a partial list; hide arbitrary detail and provenance extras. |
| Overflow | Result cards, references, and navigation | ✅ covered | Wrap content within its container at 320 CSS pixels; keep labels aligned and do not create horizontal page scrolling. |
| Zero-one-many | Latest result and history entries | ✅ covered | Zero uses the no-match state, one uses the selected record layout, and multiple proof entries repeat the same readable structure without an invented count. |
| Long text | Exact reference, summary, and action labels | ✅ covered | Wrap long values and labels; retain the full exact reference on hover/focus and through existing copy behavior, including the scripts-disabled rendering. |

## Registry Safety

| Registry | Blocks Used | Safety Gate |
|----------|-------------|-------------|
| shadcn official | None | Not applicable; this is a Phoenix project with a local component system |
| Third-party registries | None | None declared; no registry blocks enter this contract |

## Checker Sign-Off

- [x] Dimension 1 Copywriting: PASS
- [x] Dimension 2 Visuals: PASS
- [x] Dimension 3 Color: PASS
- [x] Dimension 4 Typography: PASS
- [x] Dimension 5 Spacing: PASS
- [x] Dimension 6 Registry Safety: PASS
- [x] Dimension 7 Inventory Provenance: PASS

**Approval:** approved 2026-12-07
