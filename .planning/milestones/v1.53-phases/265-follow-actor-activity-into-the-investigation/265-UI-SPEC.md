# Phase 265 UI Contract — Mounted Actor Investigation

## Task sequence

1. Identify the actor and the visible scope, window, and currently shown count.
2. Choose a transaction from its summary and open it.
3. Follow the transaction's actor reference back to Actor History.
4. Return to Timeline through the actor-filtered action and confirm the actor kind and ID remain applied.

The window remains LiveView state; the URL must not suggest otherwise. The mounted route remains responsible for reads, authorization, scope, pagination, and navigation.

## Responsive and theme acceptance

- Check the live mounted Actor History route at 320px and 1280px in explicit light and dark modes.
- Keep actor kind/ID, visible scope, selected window, count, transaction rows, copy action, and navigation within the viewport. Root horizontal overflow must stay within 1 CSS pixel.
- Use the existing Threadline theme picker and verify the root's selected theme before measuring. Do not infer theme from a screenshot or from the PhoenixStorybook shell.

## Keyboard and status acceptance

- Window choices expose the selected state programmatically and respond to Enter/Space.
- Actor ID copy, available pager controls, transaction links, and Timeline pivots retain native keyboard semantics and visible focus.
- Status and empty results use their semantic roles and readable text; color does not carry the only state signal.
- Verify clipboard behavior with the controlled in-page clipboard fixture, not the native clipboard.

## Evidence boundary

Use mounted browser tests for route transitions and keyboard behavior, the actor LiveView test for active pagination, and the canonical inventory for ownership. Keep screenshots and traces disabled for the focused local browser owner. PhoenixStorybook remains the visual iteration surface; static stories do not establish mounted behavior.
