---
phase: 264-clarify-actor-history-across-the-catalog
plan: "01"
status: complete
requirements-completed: [ACT-01, ACT-02, ACT-03, ACT-04, BRAND-01, STORY-01, TRACE-01]
one-liner: "Made Actor History legible across shared components, realistic states, Storybook, and its canonical inventory."
---

# Phase 264 Plan 01 Summary

## Outcome

Actor History now uses one shared production renderer for its actor context, activity states, and transaction rows. The copy distinguishes host-visible scope from the selected time window, counts currently shown transactions, and keeps Audit Transactions, Audit Changes, and Audit Actions separate.

PhoenixStorybook now has focused actor component variations, a named Actor History group, separate ordinary/empty/outside-window/invalid screen stories, and a documentation-only user-flow story. Fixtures remain fictional and each story describes what it does not prove. `route.actor` and `job.operator-actor-inspection` remain the canonical inventory owners.

## Changed paths

- `lib/threadline/operator_surface/live/actor_live.ex`
- `lib/threadline/operator_surface/live/actor_live/components.ex`
- `lib/threadline/operator_surface/presentation.ex`
- `test/threadline/operator_surface/presentation_test.exs`
- `test/threadline/operator_surface/live/actor_live_test.exs`
- `test/threadline/operator_surface/copy_contract_test.exs`
- `examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/fixtures.ex`
- `examples/threadline_phoenix/storybook/components/page/detail_header.story.exs`
- `examples/threadline_phoenix/storybook/components/page/segmented_control.story.exs`
- `examples/threadline_phoenix/storybook/components/display/ref.story.exs`
- `examples/threadline_phoenix/storybook/groups/_.index.exs`
- `examples/threadline_phoenix/storybook/groups/actor_history.story.exs`
- `examples/threadline_phoenix/storybook/screens/_.index.exs`
- `examples/threadline_phoenix/storybook/screens/actors/_.index.exs`
- `examples/threadline_phoenix/storybook/screens/actors/ordinary.story.exs`
- `examples/threadline_phoenix/storybook/screens/actors/never_recorded.story.exs`
- `examples/threadline_phoenix/storybook/screens/actors/outside_window.story.exs`
- `examples/threadline_phoenix/storybook/screens/actors/invalid.story.exs`
- `examples/threadline_phoenix/storybook/user_flows/_.index.exs`
- `examples/threadline_phoenix/storybook/user_flows/operator_actor_inspection.story.exs`
- `examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs`
- `examples/threadline_phoenix/e2e/support/operator-journey-inventory.json`
- `examples/threadline_phoenix/e2e/support/operator-route-evidence.test.ts`
- `examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts`
- `examples/threadline_phoenix/e2e/tests/operator-actor-history-storybook.spec.ts`
- `.planning/phases/264-clarify-actor-history-across-the-catalog/264-CONTEXT.md`
- `.planning/phases/264-clarify-actor-history-across-the-catalog/264-UI-SPEC.md`
- `.planning/phases/264-clarify-actor-history-across-the-catalog/264-01-PLAN.md`

## Verification

- Root focused presentation, mounted Actor History, and copy-contract checks: 78 tests passed, using isolated PostgreSQL on port 5433 and test partition `516266`.
- Example Storybook stories and route checks: 46 tests passed, using port 5433 and fresh partition `516271`. The existing shape-fixture module-redefinition warnings remain.
- Canonical route/inventory evidence: 18 tests passed.
- Live PhoenixStorybook browser check: 1 test passed across the six Actor History group/screen/flow routes, at 320px and 1280px, in light and dark mode. It used the actual Storybook selector and asserted transparent preview surfaces, distinct mode tokens, viewport fit, and no transaction navigation from the static screen stories. Screenshots and traces were disabled.
- Targeted Elixir format checks passed for the changed actor tests and Storybook story tests.

## Limits and handoff

The browser check establishes static story presentation and Storybook mode behavior only. It does not establish mounted authorization, host scope, query behavior, pagination, keyboard navigation, or the actor-to-transaction-to-Timeline task. Those remain Phase 265 work. The preview on port 4100 and isolated PostgreSQL on port 5433 remain running.

The browser owner was split into a dedicated screenshot-disabled spec after the broader file's test loop reloaded stories while resizing. The helper now waits for PhoenixStorybook's mode control to mount before changing it. A proposed blanket `phx-click` assertion was narrowed to the transaction pivot because shared production reference components intentionally retain local copy actions in static previews.

The milestone audit found and corrected an inventory source pointer for the transaction ID copy control, linked the mounted proof to its seeded demo actor, and replaced unsupported loading/partial claims with explicit not-applicable dispositions. The recorded Storybook browser receipt covers six routes; the current owner lists seven, so it does not establish that the added maximum-window story was exercised.
