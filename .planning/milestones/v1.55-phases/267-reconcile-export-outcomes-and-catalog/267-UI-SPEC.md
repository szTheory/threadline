---
phase: "267"
slug: "reconcile-export-outcomes-and-catalog"
status: draft
shadcn_initialized: false
preset: none
created: "2026-11-25"
---

# Phase 267 — UI Design Contract

> Visual and interaction contract for reconciling the existing Export job-history presentation and its component and flow stories.

---

## Design System

| Property | Value |
|----------|-------|
| Tool | Phoenix LiveView / HEEx and PhoenixStorybook; no shadcn or React |
| Preset | None; use the approved brand and existing tokens |
| Component library | Repository-owned `Threadline.OperatorSurface` components |
| Icon library | Existing `Threadline.OperatorSurface.Components.Icon`; example app resolves Heroicons 0.5.7 |
| Font | Geist for UI, Familjen Grotesk for headings, IBM Plex Mono for IDs and copied values |

Phase scope is limited to `job.operator-export-status`: clarify ready and unavailable job-history outcomes, and show denied access through the Export-specific capability fallback. The `/exports` route, host authorization, refresh/download behavior, and public contracts remain authoritative. Do not redesign the lifecycle or add a job status.

The `/exports` screen's primary visual anchor is its job history: show the page heading, then the readiness-grouped job list. Within each row, make the written status and only the permitted action easy to scan. Omit the job-derived success summary for ready history, the generic “No downloads ready” summary for empty or unavailable history, and any summary that only repeats group counts or row actions. Keep an exception/processing summary only when it adds a useful next step the affected row does not provide. The empty state stands alone; do not repeat its “No export jobs” meaning in a second summary. Preserve incoming Timeline or Evidence context guidance when it explains a distinct action.

### Component Inventory

Enumerated by `find lib/threadline/operator_surface/ui -maxdepth 1 -type f -name '*.ex' -print | sort | wc -l` — 6 component modules — threadline@1.2.0 — 2026-11-25.

Cross-check: `rg --files lib/threadline/operator_surface/ui | rg '\.ex$' | wc -l` also reports 6 files. This is a source-module inventory, not a closed list of component functions.

| Component | Import path | Notes |
|-----------|-------------|-------|
| Export job history | `Threadline.OperatorSurface.Live.ExportStatusLive.Components.job_history/1` | Shared production renderer; show supported `ready` and `unavailable` variations only. |
| Export capability fallback | `Threadline.OperatorSurface.Components.UnsupportedView.unsupported_view/1` with `Threadline.OperatorSurface.Unsupported.export_denied_descriptor/1` | The mounted `/exports` denial uses this Export-specific copy and fallback. It has no job rows and is separate from job readiness. |
| Generic unauthorized specimen | `Threadline.OperatorSurface.UI.Data.data_state/1` | Existing generic `reason={:unauthorized}` story uses audit-data capability copy; it is not the mounted Export denial. |
| Empty state | `Threadline.OperatorSurface.UI.Data.empty_state/1` | Existing zero-job state; do not use it to represent denied access. |
| Reference and key/value display | `Threadline.OperatorSurface.UI.Display.ref/1`, `kv/1` | Preserve existing actor and filter-value presentation. |

This is a non-exhaustive list of known-good source components. Use the current production component APIs and existing deterministic fixtures; do not introduce a parallel renderer or registry.

---

## Spacing Scale

Use the existing four-point base with the main scale below. Keep job rows compact and align row content to the established production layout.

| Token | Value | Usage |
|-------|-------|-------|
| xs | 4px | Icon gaps, inline padding |
| sm | 8px | Compact element spacing |
| md | 16px | Default element spacing |
| lg | 24px | Section padding |
| xl | 32px | Layout gaps |
| 2xl | 48px | Major section breaks |
| 3xl | 64px | Page-level spacing |

Exceptions: preserve existing 12px, 20px, and 40px tokens where the production job-row and metadata rhythm already uses them; add no arbitrary spacing values.

---

## Typography

Use exactly these four sizes and two weights. Apply tabular numerals to timestamps and counts. Keep IDs and database-like values in IBM Plex Mono; never let a long ID push the download action out of view.

| Role | Size | Weight | Line Height |
|------|------|--------|-------------|
| Label / metadata | 12px Geist | 600 | 1.2 |
| Dense job content and IDs | 13px Geist / IBM Plex Mono | 400 | 1.4 / 1.5 |
| Body | 16px Geist | 400 | 1.55 |
| Heading | 28px Familjen Grotesk | 600 | 1.2 |

Weights: regular 400 and semibold 600 only. Use sentence case except existing 12px tracked navigation/column labels. Do not use display typography in these dense status stories.

---

## Color

| Role | Value | Usage |
|------|-------|-------|
| Dominant (60%) | Dark `#0B1020` Threadline Black; light `#F7F9FC` Paper | Primary surface, following the selected Storybook color mode |
| Secondary (30%) | Dark `#141B2D` Graphite; light `#FFFFFF` Card White | Job rows, cards, and grouped content |
| Accent (10%) | Dark `#4F8CFF` Thread Blue; light `#1557C0` Thread Blue Deep | Links, focus rings, selection, and the ready-only primary download action |
| Destructive | Dark `#FF8585`; light `#A33434` | Destructive actions only; none are introduced by this phase |

Accent reserved for: the `Download export` action when the job is ready, existing links, and keyboard focus/selection. Status words carry the meaning; status colors only reinforce them. Use Signal Cyan only for correlation IDs under existing tokens. Do not use the logo's Stitch Blue for control or text color.

The component story uses the selected PhoenixStorybook mode (`html.psb` / `html.psb:dark`) through the shared wrapper; do not hard-code dark mode or rely only on sandbox classes. Standalone component canvas stays transparent. Any screen example that needs an app background uses the shared wrapper's explicit themed surface.

---

## Copywriting Contract

| Element | Copy |
|---------|------|
| Primary CTA | `Download export` — show only for a ready job; its presence communicates that download is permitted. |
| Empty state heading | `No export jobs` |
| Empty state body | `Start an export from Timeline to see its status here.` Keep the existing `Open timeline` route action. |
| Error state | `Export history could not be loaded. Your saved jobs are unchanged; try refreshing this page.` Keep the existing `Refresh export history` recovery action. |
| Export denial | Preserve the descriptor title `Export access needed` and body verbatim: ``You do not have access to exports. The export surface exists; your account needs `export_authorize_fn` approval.`` In this example, show the existing `Try instead` command (`mix threadline.export --dry-run`) and `Back to Timeline` action. These do not authorize a file download. |
| Destructive confirmation | None — these stories add no destructive action. |

Outcome wording and boundaries:

- **Ready:** readiness group `Ready to hand off`; keep the lifecycle chip as `Completed`; show `Download export` only when `Presentation.export_downloadable?/1` is true.
- **Unavailable:** readiness group `Unavailable`; for the existing completed-without-file fixture, show `File unavailable` and no download link. Preserve the literal job lifecycle label; it is not the readiness label.
- **Denied:** use the mounted Export fallback (`Unsupported.export_denied_descriptor/1` through `UnsupportedView.unsupported_view/1`) with its full title/body and existing `Try instead` command and `Back to Timeline` action. Denial permits no export download, has no job rows, and is not an `Unavailable` group, empty-job state, or job status. The existing generic unauthorized specimen uses audit-data copy and is not this route fallback.
- Keep `ActorRef` as the job's recorded actor reference; never conflate it with the person viewing the operator UI.

---

## UI Considerations

The UI consideration probe found 12 applicable cases across the job history, denied state, and flow guide. All are resolved: 6 have explicit acceptance criteria, 6 use concrete responsive backstops, and none are unresolved or unclassified.

| Category | Element(s) | Status | Resolution / Reason |
|----------|------------|--------|---------------------|
| empty | `job_history` | ✅ explicit | At zero jobs, show the existing Timeline action once and no duplicate summary; denial never renders as an empty job list. |
| loading | `job_history` | ✅ explicit | Preserve the existing polite `Loading export jobs…` state without rendering job rows or implying the static story refreshes. |
| error | `job_history` | ✅ explicit | Preserve the existing read-failure explanation and `Refresh export history` recovery action; do not present this as an empty state. |
| populated | `job_history` | ✅ explicit | Render the production ready group with the Completed lifecycle label and show `Download export` only when `export_downloadable?/1` is true; omit a duplicate success summary. |
| partial | `job_history` | ✅ explicit | Render the completed-without-file fixture in Unavailable, say `File unavailable`, and provide no download link or generic `No downloads ready` summary. |
| zero-one-many | `job_history` | ✅ explicit | Use actual rendered counts and existing singular/plural copy; zero uses the route empty state and one/many use grouped rows without a repeated empty outcome. |
| overflow | `job_history` | ✅ backstop | At 375px and 1280px, long references and metadata wrap or use existing middle-shortening; readiness and lifecycle remain visible, permitted downloads stay reachable, and the component has no horizontal overflow. |
| long-text | `job_history` | ✅ backstop | At 375px and 1280px, long row values wrap or use existing middle-shortening without hiding readiness, lifecycle, or an available download. |
| overflow | `denied_state` | ✅ backstop | At 375px and 1280px, the Export-specific title, complete capability explanation, CLI fallback command, and return action stay within the Threadline surface; no job rows or download action appear. |
| long-text | `denied_state` | ✅ backstop | At 375px and 1280px, the complete Export denial copy and fallback command wrap within the Threadline surface without clipping. |
| overflow | `flow_guide` | ✅ backstop | At 375px and 1280px, guide headings, prose, and links remain within the page surface; the preview adds no fake product controls. |
| long-text | `flow_guide` | ✅ backstop | At 375px and 1280px, guide prose wraps within the page surface and its story links remain visible. |

The flow is a native PhoenixStorybook `:page` documentation story for “Review export jobs, refresh status, download completed output, and return to its search.” Document the example `/exports` route as host-authorized and its export capability as admin-only in that host; do not generalize this host policy to adopters. Update the existing `screens/exports/denied.story.exs` in place to render the same Export-specific `UnsupportedView` and descriptor used by the mounted route, then link it alongside ready and unavailable. The generic audit-data unauthorized specimen is not a substitute for the Export denial.

Create `storybook/components/data/export_job_history.story.exs` with `PhoenixStorybook.Story, :component`, bound to `ExportStatusLive.Components.job_history/1`. Give it two native variation anchors: `ready` from `Fixtures.operations_exports(:ordinary)` and `unavailable` from `Fixtures.operations_exports(:partial)`. Do not add a `denied` variation. Create `storybook/user_flows/operator_export_status.story.exs` with `PhoenixStorybook.Story, :page` and put the flow, source/fixture provenance, limitations, and links in its native documentation. Register the component in `Components.DataIndex`, the flow in `UserFlowsIndex`, and both in the existing Export entry of `operator-journey-inventory.json`.

Both stories are static. The flow page has no fake product controls and states that its preview does not perform live navigation, authorization, refresh, or downloads. Component variation links demonstrate the production affordance only; static rendering does not prove an authorized route, a real file, or a successful download. Keep story descriptions, fixture provenance, and caveats in PhoenixStorybook documentation, outside `.threadline-ui`.

---

## Registry Safety

| Registry | Blocks Used | Safety Gate |
|----------|-------------|-------------|
| None (no shadcn registry) | None | Not applicable; repository-owned Phoenix components and stories only |

---

## Checker Sign-Off

- [x] Dimension 1 Copywriting: PASS
- [x] Dimension 2 Visuals: PASS
- [x] Dimension 3 Color: PASS
- [x] Dimension 4 Typography: PASS
- [x] Dimension 5 Spacing: PASS
- [x] Dimension 6 Registry Safety: PASS
- [x] Dimension 7 Inventory Provenance: PASS

**Approval:** approved by the UI checker after the Export-denial source and exact-copy deltas; the consideration probe covers 12 cases (6 explicit, 6 backstops, none unresolved).
