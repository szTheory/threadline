# Phase 265 Context — Follow Actor Activity Into the Investigation

## Goal

Prove the mounted operator task from Actor History to a relevant transaction, back to Actor History, and into Timeline with the actor filter intact. Confirm the changed Actor History slice remains usable by keyboard at phone and desktop widths in both supported themes.

## Approved scope

- Requirements: FLOW-01 and A11Y-01 from `.planning/REQUIREMENTS.md`.
- Surface: existing `job.operator-actor-inspection` and `/audit/actors/:kind/:id` route.
- Keep login, host scope, organization authorization, query meaning, cursor behavior, and route/query contracts unchanged.
- Reuse `ActorLive`, the existing transaction actor link, and the canonical Timeline actor pivot. Extend existing proof owners at the seam they can observe.
- Use deterministic demo data already present in the task-owned database. Static PhoenixStorybook stories remain presentation examples and do not prove mounted behavior.
- Limit viewport/theme checks to the changed Actor History route. Do not add a catalog-wide matrix or a recurring CI lane.

## Evidence from current owners

- `ActorLive` renders the actor window controls, transaction rows, cursor pager, and actor-filtered Timeline link. It owns the host-provided scope and page/window state.
- Transaction detail links a recorded actor reference back to that actor's route.
- Existing `Phase251 Home and actor lifecycle` reaches Actor History and Timeline but does not open a transaction from the actor list.
- `operator-route-states.spec.ts` proves Timeline actor pivots retain only the actor filters. `actor_live_test.exs` exercises a 51-row page and next-page loading.
- The actor route exposes the selected window with `aria-pressed`; `UI.Page.pager` uses native buttons. The browser proof must check visible focus and keyboard activation for available controls.

## Decisions and limits

- Add one focused mounted browser owner for the complete actor → transaction → actor → Timeline path and its changed-slice viewport/theme/keyboard checks.
- Reuse the existing 51-row LiveView case to establish that an available Actor History pager control is a native enabled button; do not invent a new production page size just to force pagination in the small demo fixture.
- Update stale browser assertions only when the current production label proves the expectation wrong. Any product behavior or public route change requires a separate scope update first.
- Do not reset the running development database. Its fictional demo records were added through the idempotent seed task for the mounted check.
