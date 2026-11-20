---
phase: "262"
slug: "understand-export-outcomes-across-the-catalog"
status: approved
shadcn_initialized: false
preset: none
created: "2026-11-19"
---

# Phase 262 — UI Design Contract

> Contract for the export-status slice. Use Threadline's signed-off brand and existing shared production UI; this is not a new design system.

## Design System

| Property | Value |
|----------|-------|
| Tool | Threadline Operator Surface: local design tokens and Phoenix LiveView components |
| Preset | Not applicable; no external component registry |
| Component library | Threadline.OperatorSurface (in-repository HEEx components) |
| Icon library | Existing `Threadline.OperatorSurface.Components.Icon`; no icon additions in this phase |
| Font | Geist for UI/body, Familjen Grotesk for headings, IBM Plex Mono for IDs/code |

## Component Inventory

Enumerated by `rg --files lib/threadline/operator_surface/components | wc -l` — 4 component modules — Threadline.OperatorSurface@<version unresolved: local source is not a separately versioned package> — 2026-11-19.

This is a non-exhaustive list of local, known-good components for this slice, not an allowlist.

| Component | Import path | Notes |
|-----------|-------------|-------|
| Export job history | `Threadline.OperatorSurface.Live.ExportStatusLive.Components.job_history/1` | Shared production renderer for job status, scope, timestamps, source search, and allowed download |
| Data state | `Threadline.OperatorSurface.UI.Data.data_state/1` | Existing loading, empty, unavailable, and permission state family; supply export-specific copy where the component contract permits |
| Display references | `Threadline.OperatorSurface.UI.Display.ref/1` | Actor and filter values with exact accessible/copy representations |
| Icon | `Threadline.OperatorSurface.Components.Icon.icon/1` | Existing small action/state glyphs; pair status meaning with explicit text |

## Spacing Scale

For new or changed spacing in this phase, use the existing 8px rhythm drawn from Threadline's 4px token scale. Keep unchanged production spacing intact unless live review shows a concrete problem.

| Token | Value | Usage |
|-------|-------|-------|
| xs | 4px | Status marker and icon gap |
| sm | 8px | Compact control and chip spacing |
| md | 16px | Job surface padding |
| lg | 24px | State and section separation |
| xl | 32px | Major page grouping |
| 2xl | 48px | Page-level breathing room where existing layout uses it |

Existing export rows currently use the approved `--tl-space-3` token (12px) for internal gaps. Preserve those unchanged uses; do not add new 12px spacing in this slice. Any changed/new spacing uses the values above.

## Typography

Use the current brand font files and existing export token roles; no new font or arbitrary size.

Status labels use tracked/semibold text and a status marker; metadata uses regular text and tabular numerals. Their roles remain distinct even though their sizes differ by only 1px.

| Role | Size | Weight | Line Height |
|------|------|--------|-------------|
| Status labels | 12px | 600 | 1.2 |
| Metadata | 13px | 400 | 1.4 |
| Body and job summary | 16px | 400 | 1.55 |
| Page/state heading | 28px | 600 | 1.2 |

## Color

Keep the page background dominant, job surfaces secondary, and brand accent sparse. Status hues reinforce the label and never carry meaning alone.

| Role | Dark | Light | Usage |
|------|------|-------|-------|
| Dominant (about 60%) | Threadline Black `#0B1020` | Paper `#F7F9FC` | Product page background |
| Secondary (about 30%) | Graphite `#141B2D` | Card White `#FFFFFF` | Job groups and raised job rows |
| Primary text | Fog `#D7DEEA` | Ink `#0F1728` | Headings, labels, job summaries |
| Accent (under 10%) | Thread Blue `#4F8CFF` | Thread Blue Deep `#1557C0` | Primary download, keyboard focus, links, selected filter affordances |
| Dividers | Slate Line `#23304A` | Hairline `#C9D3E2` | Borders and quiet separators |
| Failed/denied | Existing danger semantic token | Existing danger semantic token | Always paired with explicit “Failed” or access wording |
| Expired | Existing warning semantic token | Existing warning semantic token | Always paired with “Expired” wording and a next step |
| Ready | Existing success semantic token | Existing success semantic token | Always paired with “Ready to download” wording |
| Processing | Existing info semantic token | Existing info semantic token | Always paired with “Queued” or “Processing” wording |

The row status is the primary scan anchor, followed by the selected search scope and then the permitted action. Accent is reserved for the primary permitted download, focus indication, links, and selected filters; it is not a generic status color. Unavailable or invalid context stays distinguishable from permission denial through words and the existing state treatment.

## Copywriting Contract

Prefer the exact export job, selected search, and next allowed action. Keep state copy concise and calm; avoid generic “audit data” when the operator is looking at export history.

| Element | Copy |
|---------|------|
| Primary CTA | `Download export` |
| Secondary return action | `Reopen source search` |
| Empty state heading | `No export jobs` |
| Empty state body | `Start an export from Timeline to see its status here.` |
| Failed job message | `Export failed. Reopen the source search, adjust filters if needed, and queue a new export.` |
| Expired output | `Export expired` plus a clear action to start a new export from the source search |
| Completed but unavailable output | `Download unavailable`; keep it distinct from expired and denied access, and tell the operator to retry or check with an administrator |
| Permission denied | `You can't view export history.` Explain that an administrator can confirm export access; do not expose unrelated `audit:read` copy here |
| Invalid context | State that the saved export has no usable source search and direct the operator to start again from Timeline |
| History read error | `Export history could not be loaded.` Follow with the available retry action; do not imply the saved jobs were lost |
| Destructive confirmation | None in this phase |

Status copy contract:

| Condition | Visible status | Next permitted action |
|-----------|----------------|-----------------------|
| Pending/queued | `Queued` | Wait or refresh status |
| Running | `Processing` | Wait or refresh status |
| Completed and downloadable | `Ready to download` | `Download export` |
| Failed | `Failed` | Reopen the source search and queue a new export |
| Expired | `Export expired` | Start a new export from the source search |
| Artifact unavailable | `Download unavailable` | Retry or check with an administrator; do not present a download action |
| Permission denied | `Export history unavailable to your account` | Ask an administrator to confirm access; do not conflate this with a storage outage |
| Invalid source context | `Source search unavailable` | Return to Timeline and start from a valid committed search |

Keep the project’s distinct `AuditTransaction`, `AuditAction`, `AuditChange`, and export-job meanings intact. Do not describe an export job as a transaction or action.

## UI Considerations

State coverage for this slice; copy is defined in the Copywriting Contract above.

| Category | Element(s) | Status | Resolution / Reason |
|----------|------------|--------|---------------------|
| Empty | Export job collection | ✅ covered | Empty history tells the operator to start an export from Timeline. |
| Loading | Export history | ✅ covered | Loading state remains distinct from empty history and a failed read. |
| Error | Export history read | ✅ covered | Error copy preserves saved-job meaning and identifies the retry action. |
| Populated | Export job collection | ✅ covered | Ready, queued/processing, failed, expired, and unavailable jobs remain individually named. |
| Partial | Export job history and artifact | ✅ covered | Existing jobs can remain visible when a file is unavailable; do not label a denied read as a storage failure. |
| Zero/one/many | Export job groups | ✅ covered | Keep counts accurate and singular/plural copy grammatical using existing fixtures. |
| Long text | Search filters, actor reference, timestamps | ✅ covered | Use existing deterministic long-text fixtures; wrap or truncate only where the full value remains available accessibly. |
| Overflow | Export job row/actions | ✅ covered | Keep actions reachable at 320px; wrap metadata and actions instead of creating root horizontal overflow. |

## Registry Safety

No shadcn or third-party component registry is used. Reuse local components and existing icon paths only.

## Checker Sign-Off

- [x] Dimension 1 Copywriting: PASS
- [x] Dimension 2 Visuals: PASS
- [x] Dimension 3 Color: PASS
- [x] Dimension 4 Typography: PASS
- [x] Dimension 5 Spacing: PASS
- [x] Dimension 6 Registry Safety: PASS
- [ ] Dimension 7 Inventory Provenance: FLAG — internal source has no separate package version

**Approval:** approved 2026-11-19
