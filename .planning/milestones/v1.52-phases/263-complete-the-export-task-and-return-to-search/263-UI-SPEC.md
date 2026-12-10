---
phase: "263"
slug: "complete-the-export-task-and-return-to-search"
status: approved
created: "2026-11-19"
---

# Phase 263 — UI Design Contract

> Contract for the mounted export task. Reuse the approved Threadline brand and the existing production export renderer; do not introduce a new visual system.

## Surface and Design System

| Property | Value |
|----------|-------|
| Mode | Operate — complete an export task and return to its search |
| Tool | Threadline Operator Surface: Phoenix LiveView and local design tokens |
| Existing component | `ExportStatusLive.Components.job_history/1` |
| Status typography | 12px semibold label with explicit words and the existing marker |
| Job text | Existing 16px body and 13px metadata roles; no new type scale |
| Color | Existing success, info, warning and danger semantic tokens; labels remain sufficient without hue |
| Layout | Preserve shared job row and action placement; make only evidence-backed responsive corrections |
| Dependencies/icons | Existing components and icon paths only |

## Task Contract

1. Starting from a committed Timeline search, the existing export action creates an export scoped to the visible filters.
2. A queued result communicates that the job is being prepared; the ready job shows `Ready to download` and the permitted `Download export` link.
3. Expired, unavailable, failed, denied and invalid-source outcomes remain separately worded. Unavailable, expired and failed rows do not offer a download link.
4. Returning from the export row reopens the exact committed Timeline query and filter scope.

## Accessibility and Responsive Acceptance

| Dimension | Acceptance |
|-----------|------------|
| Widths | 320px and 1280px, 900px viewport height |
| Themes | Explicit Light and Dark selections through the mounted theme control |
| Overflow | `document.documentElement.scrollWidth - clientWidth <= 1` on the export route |
| Status meaning | Visible words include `Ready to download` and `Export expired`; status is not conveyed only by semantic color. The completed-but-missing-file label `Download unavailable` is covered by Phase 262's production-renderer and component tests because the seeded mounted queue has no missing-file row. |
| Actions | Keyboard traversal reaches the ready download and source-return links; neither expired nor unavailable groups expose the download action |
| Focus | Focused controls remain fully visible and have a visible focus indicator |
| Behavior | Download path returns an attachment; return link preserves the committed query exactly |

No 200% real-zoom, screenshot, native clipboard, or whole-catalog claim belongs to this contract. Browser automation is bounded to existing E2E owners and a disposable test partition on port 5433. The live PhoenixStorybook stays available on port 4100; it is a separate static presentation surface.

## Proof Ownership

- Mounted behavior and exact query return: `operator-route-states.spec.ts`.
- Support-user denial: `operator-features.spec.ts`.
- Keyboard, themes, viewport, and overflow: `operator-accessibility.spec.ts`.
- Dense mobile and no-download boundaries: `operator-prove-mobile.spec.ts`.
- Story source/fixture boundaries remain in `storybook_stories_test.exs`; they do not prove mounted behavior.

