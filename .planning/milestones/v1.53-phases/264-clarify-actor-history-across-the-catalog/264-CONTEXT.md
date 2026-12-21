# Phase 264 Context — Clarify Actor History Across the Catalog

**Milestone:** v1.53 Actor History task craft  
**Phase goal:** Make the existing Actor History job understandable across its production presentation and native Storybook catalog levels.  
**Scope authority:** The maintainer approved continuing the task-first UI program and the recommended Actor History slice. The current checkout and its running preview are the working surface; no worktree switch is needed.

## User job and current surface

The canonical journey inventory names `job.operator-actor-inspection`: “Inspect one actor’s committed changes in a selected time window,” at `/actors/:kind/:id`. The mounted owner is `Threadline.OperatorSurface.Live.ActorLive`.

The route accepts the supported actor kinds, defaults to 24 hours, and offers 1 hour, 24 hours, 7 days, and 30 days. Its header presents actor kind/ID, selected window, the count currently shown, and whether the data is scoped. The populated state summarizes AuditTransactions and links to transaction detail. Empty history distinguishes no transactions visible in the current host scope from no transactions in the selected window; invalid actor references have a separate error state. The Timeline pivot encodes actor kind and ID. The selected window is LiveView state and is not encoded in the URL.

The inventory already records route/source/state/proof owners for actor history, but there are no Actor History screen stories or actor-history fixture references. Existing mounted evidence includes actor lifecycle, actor/correlation Timeline pivots, ordinary non-empty history, state boundaries, and keyboard controls. Reuse the applicable owners rather than building a parallel story registry or simulating live behavior.

## Decisions carried into the phase

- Review actor identity, visible scope, selected window, result count, transaction summaries, and next actions together. Do not imply full lifetime history when a window or host scope limits results.
- Preserve the distinction between no transactions visible in the host scope, no transactions in the selected window, and invalid/unmatched actor references. The scoped query cannot establish whether transactions exist outside the host's visible scope, so copy must not claim that it can.
- Treat an AuditTransaction as a group of AuditChanges; do not imply this route lists semantic AuditActions. Keep the existing supported actor type and ID visible and copyable.
- Keep the live header and activity rendering shared with Storybook. Extract a focused production presentation module only where the present inline LiveView composition prevents faithful catalog stories; keep database/query state in `ActorLive`.
- Use deterministic fictional fixture values. A story shows static presentation only; it does not establish authorization, organization scope, database reads, pagination, or navigation.
- Check existing component stories first. Add actor-specific variations where they clarify production component usage; add a named group only if the pieces form a useful cohesive pattern. Give actor screen states and the flow guide separate native story entries.
- Apply the approved brand and Impeccable judgment to hierarchy, density, copy, responsive behavior, and accessibility. Use existing icons unless review demonstrates a concrete recognition gap; no custom SVG work is planned.
- Keep public API, auth policy, organization scope, query meaning, and route contract stable unless a proven task blocker requires a separately recorded scope update.

## Source and proof anchors

- Canonical inventory: `examples/threadline_phoenix/e2e/support/operator-journey-inventory.json`, entries `route.actor` and `job.operator-actor-inspection`.
- Production page: `lib/threadline/operator_surface/live/actor_live.ex`.
- Shared presentation: `lib/threadline/operator_surface/presentation.ex` and existing `Threadline.OperatorSurface.UI` page/data/display components.
- Storybook fixtures: `examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/fixtures.ex`.
- Existing catalog component stories: Page Detail Header, Segmented Control, Pager, Empty State, Error State, and Display Ref.
- Mounted proof owners: `operator-timeline-investigation-flow.spec.ts`, `operator-route-states.spec.ts`, `operator-features.spec.ts`, and `operator-accessibility.spec.ts`, as mapped by the inventory.

## Phase boundary

Phase 264 owns actor-context language, shared presentational composition, focused component/group/screen stories, fixture provenance, and inventory traceability. The mounted end-to-end task and final responsive/keyboard acceptance are Phase 265. Do not expand this phase to Redaction, unrelated `SEED-008` rows, the entire catalog, dependency work, or package/release activity.
