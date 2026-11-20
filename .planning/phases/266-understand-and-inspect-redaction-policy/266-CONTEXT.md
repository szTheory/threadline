# Phase 266: Understand and Inspect Redaction Policy - Context

**Gathered:** 2026-11-20
**Status:** Ready for planning

<domain>
## Phase Boundary

Complete the existing read-only `/audit/policy/redaction` operator job with clear configured-versus-deployed meaning and inspection limits, production-rendered native PhoenixStorybook screen/state and flow examples, direct mounted proof for configured-schema zero-count explanations, and affected-job presentation review. Do not change policy semantics, SQL, capture behavior, route or public API contracts, or extend into historical-row or downstream-export claims. Dependency advisory work remains separate from this phase; the approved Plug and LiveView patch is complete, its named audit has no blocking findings, and example-only idna remains nonblocking.

</domain>

<decisions>
## Implementation Decisions

### Operator language and hierarchy
- Start with the current production labels and page hierarchy; keep copy that already communicates its state accurately.
- Change wording only when the task review finds a concrete ambiguity. Preserve the distinction among configured zero-count categories, no configured policy, unreadable deployment, and invalid schema.
- State that inspection compares current deployed trigger definitions and does not establish whether historical audit rows or downstream exports were redacted.

### PhoenixStorybook screen and flow
- Use native PhoenixStorybook organization: an ordinary Redaction screen/state example and separately named examples for meaningful state distinctions, plus a named user-flow guide.
- Render the shared production presentation. Keep story purpose, fixture provenance, source links, and static/read-only limitations in PhoenixStorybook documentation outside `.threadline-ui`.
- Link route, job, fixture, state, and proof references through the existing canonical operator journey inventory; do not create a parallel registry.
- Static examples explain the operator task but do not claim authorization, routing, database reads, refresh, focus behavior, or mutations.

### Mounted proof and fixtures
- Extend the existing mounted LiveView owner with exact assertions for configured-schema zero-count headings and their explanatory copy.
- Preserve admin-only authorization, no-policy behavior, unreadable deployment, invalid-schema recovery, and existing no-leak canaries.
- Use deterministic ordinary policy data for the normal screen. Keep sensitive-value canaries and long/boundary stress cases separate from ordinary task fixtures.

### Affected-job visual review
- Apply the approved `brand/` sources and existing shared production components; prioritize task clarity, hierarchy, and clear status over decorative changes.
- Review the changed Redaction task across light and dark presentation, keyboard use, accessible non-color cues and focus, and supported narrow and wide layouts. Keep mounted claims with mounted owners and avoid full-catalog review.

### the agent's Discretion
- Choose the smallest production-renderer reuse or extraction that follows current operator component patterns.
- Name and group Storybook entries according to the existing catalog conventions, separating only states with materially different operator meaning.
- Select bounded affected-job evidence that fits existing run limits; do not renew consumed test, browser, zoom, clipboard, foreground, or retry windows.

</decisions>

<code_context>
## Existing Code Insights

### Reusable Assets
- Production screen and renderer: `Threadline.OperatorSurface.Live.PolicyRedactionLive` in `lib/threadline/operator_surface/live/policy_redaction_live.ex`.
- Mounted owner: `test/threadline/operator_surface/live/policy_redaction_live_test.exs`; existing route-state/browser owner: `examples/threadline_phoenix/e2e/tests/operator-route-states.spec.ts`.
- Canonical route/job/state/fixture/proof mapping: `examples/threadline_phoenix/e2e/support/operator-journey-inventory.json`, entry `route.redaction` / `job.operator-redaction-inspection`.
- Existing PhoenixStorybook screen and flow patterns include Coverage, Export, and the newly added Actor History stories; use native stories and the shared fixture/presentation boundary.

### Established Patterns
- Host authorization remains authoritative; PhoenixStorybook fixtures are static and cannot prove host authorization or mounted route behavior.
- Keep Storybook notes in PhoenixStorybook's normal documentation presentation, outside Threadline's `.threadline-ui` wrapper.
- Keep ordinary fictional examples separate from sensitive-data canaries, stress fixtures, and boundary states.
- Use current Threadline brand files as authority. Do not import a speculative React/Fablebook path.

### Integration Points
- `PolicyRedactionLive.render/1` and its existing section/status presentation.
- The mounted ExUnit owner and the existing mounted desktop/mobile Playwright route-state owner.
- PhoenixStorybook screen and user-flow directories, shared fixtures, and the canonical inventory contract.

</code_context>

<specifics>
## Specific Ideas

- Preserve the existing exact explanations “All configured tables introspected.” and “No matching deployed policy rows yet.” unless review shows they are ambiguous in context.
- Treat this as a direct-proof and catalog gap, not a missing-copy assertion, policy defect, or confirmed leak.
- Keep the current PhoenixStorybook server on port 4100 and isolated PostgreSQL on port 5433; never use port 5432 or start a duplicate preview.

</specifics>

<deferred>
## Deferred Ideas

- Evidence, Coverage, Retention, adopter-led scenario expansion, broader catalog work, and measured performance or dependency-footprint changes remain for later evidence-led slices.
- The Plug and LiveView advisory/version patch remains outside this phase and is complete. The named dependency audit has no blocking findings; the example-only idna finding remains nonblocking under the Elixir 1.15 support floor.

</deferred>
