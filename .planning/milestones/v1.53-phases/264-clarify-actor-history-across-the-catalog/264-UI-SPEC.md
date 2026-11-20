# Phase 264 UI Contract — Actor History

## Design intent

The page should answer three operator questions in order: **which actor is this, what activity am I seeing, and where should I go next?** Treat Actor History as a focused investigation surface. Use Threadline's approved brand sources and Impeccable craft guidance; do not add decorative brand treatment or invent a new visual language.

## Information hierarchy

1. Keep the `Actor activity` page title and Timeline breadcrumb as orientation.
2. Present actor kind and ID as the subject. Keep the ID copyable and readable when it is long.
3. Make selected time window and visible host scope explicit. Say that the list shows transactions for the selected window and visible scope.
4. Describe the transaction count as the number currently shown/loaded, not a total, unless the query provides a total. Make pagination discoverable when more results can be loaded.
5. Give the window selector a visible and accessible label that communicates ranges (1 hour, 24 hours, 7 days, 30 days). Show its selected state independently of color.
6. In populated state, group each transaction's summary, time, ID, and inspect action so an operator can scan before opening it. Keep AuditTransaction and AuditChange terminology distinct; do not imply that the route lists standalone AuditActions.
7. In empty states, distinguish “no transactions are visible for this actor in the host scope” from “no transactions in this selected window.” Explain the most recent transaction visible in this scope when available and provide only supported recovery actions.
8. Keep an invalid actor reference visually and semantically distinct from an empty result. Offer a direct path back to Timeline.

## Components and catalog contract

- Reuse production Page Header, Detail Header, Segmented Control, Ref, Empty State, Error State, transaction summary, and Pager components where applicable.
- If the inline `ActorLive` composition blocks faithful static rendering, extract presentational pieces into an internal shared production component and have both LiveView and Storybook call it. Keep data fetching, authorization, scope, pagination state, and navigation in the mounted route.
- Update existing focused component stories with actor-relevant variations only where they teach a reusable production pattern. Add a named Actor History group story only if the assembled elements form a coherent pattern. Add separate screen stories for ordinary activity, no recorded activity, activity outside the selected window, and invalid reference where each can be truthfully represented.
- Add a distinct user-flow guide with a fictional actor; do not fake clicks, database reads, authorization, window persistence, or navigation in static markup.
- Put fixture provenance, route/job links, and preview limitations in PhoenixStorybook documentation, outside Threadline's themed wrapper.

## Visual and responsive contract

- Follow `brand/BRAND.md`, `brand/brand.json`, and `brand/assets/README.md` for semantic roles, type, spacing, and assets. Avoid arbitrary one-off colors, badges, shadows, or backgrounds.
- Keep the preview canvas transparent. Threadline surfaces should use approved raised/base roles only where the product composition requires them.
- Follow the live PhoenixStorybook mode selector. Before diagnosing a mismatch, inspect the selected preference, root class, and computed Threadline surface tokens.
- At 320px, keep actor ID, selected window, count, actions, and transaction rows within the viewport without root horizontal overflow. Long IDs may wrap or use the existing copyable reference treatment.
- At 1280px, use the available width for readable scan lines and sensible content measure. Do not inflate type or whitespace beyond the brand scale.
- Use existing icon assets. Icons support a text label; no icon-only control is introduced by this slice.

## Interaction and accessibility

- Preserve the current supported window options and route behavior. Do not imply that a chosen window is URL-persisted when it is LiveView state only.
- Preserve keyboard access and visible focus for window selection, pagination, actor/transaction copy, transaction links, and Timeline pivots.
- Expose the selected window state programmatically, retain semantic headings and status roles for empty/error states, and never communicate the result only through color or icon shape.
- Static stories establish composition only. Mounted owners establish route behavior, host authorization, scope, query, pagination, and navigation.

## Review evidence

Review the live Storybook route in the currently running checkout. Capture matched before/after evidence only after a trustworthy live baseline exists. Bind evidence to source, story/route, fixture/state, theme, viewport, and zoom. Use 320px and 1280px with both Storybook modes for this changed slice; reuse existing mounted keyboard and route owners rather than creating a catalog-wide matrix.
