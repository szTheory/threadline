---
phase: "271"
slug: "coverage-verdicts-are-true"
status: draft
shadcn_initialized: false
preset: none
created: "2026-12-29"
---

# Phase 271 — UI Design Contract

> States, labels and copy for true coverage results. No layout redesign, no new tokens.
> Phase 272 owns causes, fix commands, warnings and Timeline links.
> Operator words come from `GLOSSARY.md`. Never "verdict" in operator copy.

## Design System

| Property | Value |
|----------|-------|
| Tool | none (shadcn not applicable: Phoenix LiveView/HEEx) |
| Preset | not applicable |
| Component library | in-repo `Threadline.OperatorSurface.UI.*` |
| Icon library | `Threadline.OperatorSurface.Components.Icon` |
| Font | existing `--tl-font-*` tokens |

## Component Inventory

Enumerated by `grep -hE "^\s*def [a-z_]+\(assigns\)" lib/threadline/operator_surface/ui/*.ex lib/threadline/operator_surface/components/*.ex | wc -l` — 57 components — threadline@2.0.0 — 2026-12-29.

Non-exhaustive. This phase needs only these:

| Component | Use |
|-----------|-----|
| `UI.Display.card`, `badge`, `cluster` | Summary card and its status badge |
| `UI.Display.alert` (`title`, `error` / `warning`) | Couldn't check, stale |
| `.tl-chip`, `.tl-table--coverage`, `.tl-empty` | Table states, header chip, empty |
| `Components.UnsupportedView` | No permission |

## Spacing, Typography, Color (existing, unchanged)

Spacing: `--tl-space-1/2/3/4/6/8` = 4, 8, 12, 16, 24, 32px. No exceptions.

| Role | Size | Weight | Line height |
|------|------|--------|-------------|
| Body | 16px | 400 | 1.55 |
| Small (next step, chip) | 13px | 400 | 1.4 |
| Label | 12px | 600 | 1.2 |
| Heading, counts | 28px | 600 | 1.2 |

| Role | Dark / light | Usage |
|------|--------------|-------|
| Dominant (60%) | `#0B1020` / `#F7F9FC` | Page background |
| Secondary (30%) | `#141B2D` / `#FFFFFF` | Card, table surface |
| Accent (10%) | `#4F8CFF` / `#1557C0` | Primary button, links, focus ring only |
| Status: success | `#5AE0A2` / `#136C47` | Ready, Covered |
| Status: warning | `#F6C86B` / `#8A5512` | Couldn't check, Expected gap, No tables found |
| Status: danger | `#FF8585` / `#A33434` | Not ready, Needs a fix, Not covered |

Word first, color second. No destructive action in this phase.

## Table states

Row order: Needs a fix, Not covered, Expected gap, Covered. Column headings unchanged.

| STATUS chip | Variant | SOURCE | Actions |
|-------------|---------|--------|---------|
| `Needs a fix` | danger | `trigger problem` | Hint `Run the coverage check`. No Add capture. |
| `Not covered` | danger | `missing trigger` | Existing `Add capture`, unchanged |
| `Expected gap` | warning | `config` or `baseline` | `Does not block Ready` |
| `Covered` | success | `trigger present` | Existing `View activity`, unchanged |

- An error finding wins over Expected gap. A partition of a faulty parent reads `Needs a fix`.
- Warnings never change a state and are not shown in this phase.

## Schema status

Summary counts, in order: `Covered`, `Needs a fix`, `Not covered`, `Expected gaps`.

| Status | Page badge (variant) | Header chip | Chip class |
|--------|----------------------|-------------|------------|
| Ready | `Ready` (success) | `{schema}: Ready` | muted |
| Not ready | `Not ready` (danger) | `{schema}: Not ready (N tables)`; `(1 table)` | warning |
| Couldn't check | `Couldn't check` (warning) | `{schema}: Couldn't check` | warning |
| No tables found | no summary card | `{schema}: No tables found` | warning |
| Not inspected | none | `Coverage not inspected` | warning |

N counts Needs a fix plus Not covered. `Ready for tracked tables` is removed.

## Copywriting Contract

| Element | Copy |
|---------|------|
| Primary CTA | `Refresh coverage` (existing) |
| Next step: Ready | none; remove the line |
| Next step: only Not covered | `Add capture to each Not covered table, apply the migration, then select Refresh coverage.` |
| Next step: only Needs a fix | `Run mix threadline.health.coverage to see why tables need a fix.` |
| Next step: both | `Run mix threadline.health.coverage to see why tables need a fix, then add capture to Not covered tables.` |
| Empty state heading | `No tables found` |
| Empty state body | `Schema {schema} has no tables to check. Choose another schema.` |
| Error, no earlier result | Title `Couldn't check {schema}`. Body `There is no result for this schema. Select Refresh coverage to try again.` |
| Stale (refresh failed) | Title `Couldn't check {schema}`. Body `Showing results from {time}. Select Refresh coverage to try again.` |
| Schema not found | Existing copy. For values too long or unprintable: `That schema was not found.` Offer `Use public schema` only if `public` exists. |
| Destructive confirmation | none |

Commands:

- Monospace. Outside `public`, add `--schema=NAME` only if the name passes the copy-safety check.
- Otherwise: `Run mix threadline.health.coverage for schema {name} to see why tables need a fix.`

## Couldn't check and stale

- Never show exception text. Never show another schema's result.
- No earlier result: error alert only (`data-testid="coverage-unavailable"`). No card, counts or rows. Keep the alert, not `tl-page-state`, so the schema picker and Refresh stay.
- Failed refresh: warning alert, then the last card, counts and rows for the same schema. Badge reads `Couldn't check`; omit the next-step line and the header-meta checked label.
- `{time}` is `<time datetime title>` with `Presentation.human_time/1`, so the Local/UTC setting applies.
- If the last result had no tables, show the alert only.

## Header chip

| Situation | `title` |
|-----------|---------|
| Result | `Schema {schema}, checked {time}. Other schemas were not checked.` |
| Stale | `Couldn't check schema {schema}. Last result: {time}.` |
| No result | `Couldn't check schema {schema}. No result yet.` |
| Not inspected | `No schema has been checked.` |

- `{time}` in `title` is UTC and says so.
- Remove the `stale (last checked Ns ago)` span.
- At 390px the result text stays fully visible. Only the schema name may truncate. The current whole-chip ellipsis (`32vw`) must not hide the result.

## Timeline

| Situation | Table suggestions | Unknown-table message |
|-----------|-------------------|-----------------------|
| Permitted, checked | `public` tables that are Covered or Needs a fix | Existing copy, unchanged, only when the filter schema is `public` or blank |
| Filter on another schema | same | none |
| No permission, or check failed or stale | empty | none |

Free-text filtering always works. No permission or error notice on Timeline.

## No permission

| Surface | Behavior |
|---------|----------|
| Coverage page | Existing `coverage_unavailable` page state, unchanged |
| Header, navigation | No coverage chip or Coverage item |
| Results | Hide `Check coverage` |

## UI Considerations

Applicable state considerations resolved: 5 covered, 2 backstop, 0 unresolved, 1 dismissed.

| Category | Element(s) | Status | Resolution / Reason |
|----------|------------|--------|---------------------|
| empty | table, header | covered | A schema with no tables reads `No tables found`, never `Ready`. |
| error | card, header | covered | A failed check reads `Couldn't check`; `Ready` appears nowhere. |
| partial | stale card and table | covered | Old rows stay only with their schema and checked time. |
| populated | table | covered | Needs a fix rows sort first. |
| zero-one-many | header chip | covered | `(1 table)` and `(N tables)`. |
| overflow | table with four counts and many rows | backstop | Check 390px and 1440px, both themes. |
| long-text | header chip, card title | backstop | A 63-byte schema name at 390px keeps the result visible, with no page scroll. |
| loading | page | dismissed | The check is synchronous; old content stays until replaced. |

## Registry Safety

Not applicable: no registry, no third-party blocks, no new dependency.

## Checker Sign-Off

- [ ] Dimension 1 Copywriting: PASS
- [ ] Dimension 2 Visuals: PASS
- [ ] Dimension 3 Color: PASS
- [ ] Dimension 4 Typography: PASS
- [ ] Dimension 5 Spacing: PASS
- [ ] Dimension 6 Registry Safety: PASS
- [ ] Dimension 7 Inventory Provenance: PASS

**Approval:** pending
