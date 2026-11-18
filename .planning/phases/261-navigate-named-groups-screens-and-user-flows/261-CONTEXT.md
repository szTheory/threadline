# Phase 261: Navigate Named Groups, Screens, and User Flows - Context

**Gathered:** 2026-11-18  
**Status:** Ready for planning

<domain>
## Phase Boundary

Deliver the higher catalog levels that remain after Phase260: browse named component groups, supported operation screens and their meaningful independent states, and the existing Acme #4521 investigation as a user-flow overview. Reconcile all existing authored Storybook entries into a labeled, nested catalog and update the existing journey inventory and proof references. Keep every Storybook explanation in PhoenixStorybook's normal presentation and every `.threadline-ui` preview limited to production-rendered Threadline UI.

This phase does not change product routes, APIs, authorization, persistence, database behavior, exports, retention, package behavior, or Threadline's public component API. It does not add screens or user flows that are not supported by the current route and journey inventory, and it does not claim that static stories perform mounted behavior.

</domain>

<decisions>
## Implementation Decisions

### Catalog hierarchy and story ownership
- **D-01:** Use the native PhoenixStorybook hierarchy to expose Foundations, Components (with component-family folders and any retained guide pages), States, Groups, Screens/Areas, and User Flows as distinct review levels. Each authored entry has one clear review purpose. Keep the existing PhoenixStorybook shell and controls recognizable.
- **D-02:** Give each of the six current recurring component assemblies its own named, focused story. Reconcile the overlapping `operator_groups` and `operator_patterns` galleries by production responsibility so the same six compositions are not duplicated. Move the Acme #4521 flow overview into User Flows; retain its transaction visual excerpt as a separately labeled screen-level entry and link it from the flow.
- **D-03:** Present Coverage, Exports, Retention, and the Acme transaction excerpt as distinct supported screen/area entries. Where Exports or Retention currently render several states at once, make each independent static state separately navigable at the screen level, keeping shared production renderers and deterministic fixture owners. Retain Coverage's existing single tracked-ready static verdict and its component-level verdict story.
- **D-04:** The Acme #4521 flow overview documents only supported steps, actors, route ownership, fixture identities, and proof links from the canonical inventory. Link to Storybook screen entries and mounted route/browser owners. Label the transaction composition as an excerpt and name unrepresented steps/screens; do not draw new product screens or simulate navigation, authorization, database reads, focus, downloads, refresh, or mutation.

### Traceability and presentation
- **D-05:** Keep `examples/threadline_phoenix/e2e/support/operator-journey-inventory.json` as the sole canonical route/job/scenario/actor/state/fixture/renderer/proof inventory. Update its existing Storybook routes, anchors, source owners and limitations alongside any story moves or splits. Do not create a second story or job registry.
- **D-06:** Use PhoenixStorybook's own documentation fields for story purpose, relationships, provenance, fixture details, and limitations. `.threadline-ui` wrappers contain only actual Threadline components and compositions. Reuse the approved brand system without redesigning PhoenixStorybook chrome.
- **D-07:** Verify the changed catalog hierarchy, links, state entries, production renderer ownership, and static/live boundary through existing contracts and browser checks. Bind visual evidence to current sources, stories, fixtures, theme, viewport and zoom at narrow and desktop sizes. Continue using isolated task-owned services; shared PostgreSQL 5432 and browser port 4100 remain stopped. Do not rerun the historical full root suite without a relevant reason.

### The agent's Discretion
- Choose the exact PhoenixStorybook paths, folder labels/order, story module names, and internal helpers that best express the agreed hierarchy.
- If the existing PhoenixStorybook page API cannot express a screen's states as variations, use distinct focused native page stories under that screen's folder and link them from the screen overview.
- Determine the supported Acme journey step list and honest omissions from the existing inventory and mounted owners; preserve distinctions between fixture, static renderer, database proof, and mounted behavior proof.

### Reviewed Todos
- The todo matcher returned `Run the local gate on its own ephemeral Postgres (bin/with-test-postgres)` with a 0.5 score because of a generic `its` keyword and `ci` area match. It is unrelated to Storybook catalog structure and is not folded into this phase.

</decisions>

<canonical_refs>
## Canonical References

**Downstream planners and implementers MUST read these before planning or implementing.**

### Phase scope and decisions
- `.planning/ROADMAP.md` §Phase 261 and Complete Current-Catalog Migration — goal, acceptance criteria, and all authored-story migration owners.
- `.planning/REQUIREMENTS.md` — CAT-01, CAT-03, TRACE-01, LIVE-01, VERIFY-01 and explicit non-goals.
- `.planning/PROJECT.md` — catalog strategy, zero-human-verification policy, and standing UI constraints.
- `.planning/STATE.md` — current milestone, completed prior phases, environment stops, and maintainer's request to continue without a milestone review pause through Phase261.
- `.planning/research/2026-11-17-storybook-catalog-architecture.md` — native Storybook taxonomy, component variation convention, and traceability recommendation.
- `.planning/phases/260-browse-individual-components-and-meaningful-variations/260-COMPONENT-RECONCILIATION.md` — exact component, state, fixture, and screen ownership after Phase260.
- `.planning/conventions/research-verification-and-efficiency.md` — evidence, verification, attribution, and local service defaults.

### Catalog, domain, and existing proof owners
- `examples/threadline_phoenix/storybook/index.exs` and each nested `index.exs` — current PhoenixStorybook navigation configuration.
- `examples/threadline_phoenix/e2e/support/operator-journey-inventory.json` — canonical jobs, routes, actors, states, scenarios, fixtures, renderer owners, story routes, and proof owners.
- `examples/threadline_phoenix/storybook/groups/operator_groups.story.exs` and `examples/threadline_phoenix/storybook/patterns/operator_patterns.story.exs` — current overlapping recurring assemblies to reconcile.
- `examples/threadline_phoenix/storybook/patterns/acme_4521_transaction.story.exs` — current supported static transaction excerpt.
- `examples/threadline_phoenix/storybook/operations/coverage_readiness.story.exs`, `examples/threadline_phoenix/storybook/operations/exports.story.exs`, and `examples/threadline_phoenix/storybook/operations/retention.story.exs` — screen renderers and current static scenes.
- `examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs` — source ownership and catalog contract checks.
- `examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts` — Storybook navigation, responsive rendering, and static boundary browser checks.
- `examples/threadline_phoenix/e2e/tests/operator-earned-flows.spec.ts` and `examples/threadline_phoenix/e2e/tests/operator-timeline-investigation-flow.spec.ts` — mounted flow owners; inspect the inventory for route-specific owners before making proof claims.
- `examples/threadline_phoenix/lib/threadline_phoenix/demo/manifest.ex`, `examples/threadline_phoenix/lib/threadline_phoenix/demo/seed/anchors.ex`, and `examples/threadline_phoenix/test/threadline_phoenix/demo_contract_test.exs` — Acme #4521 fixture and seeded proof sources.
- `prompts/audit-lib-domain-model-reference.md` — canonical domain terms and ownership boundaries.

### Approved product identity
- `brand/BRAND.md`, `brand/brand.json`, and `brand/assets/README.md` — current approved identity and asset rules; keep application styling distinct from Storybook documentation.

</canonical_refs>

<code_context>
## Existing Code Insights

### Reusable Assets
- The example app uses PhoenixStorybook 1.2.0 natively, including nested folder indexes, page stories, and component variations.
- Production renderers already exist for Coverage, Export job history, Retention history/preview, and each individual component from Phase260; keep those owners instead of copying markup.
- Deterministic screen fixtures are provided by `ThreadlinePhoenixWeb.Storybook.Fixtures`, including the existing operation scene fixtures and the Acme #4521 transaction composition.
- `operator-journey-inventory.json` already records route/job/scenario/fixture/source/proof relationships, including the existing Acme #4521 route sequence and mounted owner limitations.

### Established Patterns
- Component variation IDs and descriptions live within focused PhoenixStorybook component stories. Higher-level pages use native Storybook docs outside the product preview.
- Stories use `ThreadlinePhoenixWeb.Storybook.Wrapper.threadline_preview/1` only for the production-rendered product composition.
- Static fixture stories are deterministic visual documentation; mounted LiveView/browser owners retain claims about authorization, queries, routing, refresh, downloads, focus, and mutations.
- Story source tests and Playwright checks already protect story ownership, route names, preview boundaries, and responsive presentation. Update the current checks rather than creating another registry or recurring CI lane.

### Integration Points
- PhoenixStorybook discovery and labels connect the filesystem stories to `/dev/storybook` navigation.
- Existing story routes and variation anchors connect through `operator-journey-inventory.json` to jobs, scenarios, fixtures, renderer sources, and proof owners.
- `storybook_stories_test.exs`, `operator-storybook.spec.ts`, and the mounted scenario owners protect the catalog boundary after paths and stories are reorganized.

</code_context>

<specifics>
## Specific Ideas

- The maintainer asked for a systematic progression from individual components, to named groups, screens/areas, and user flows, with each level browsable at the granularity appropriate to its purpose.
- The earlier review specifically identified Coverage's Storybook-owned prose inside Threadline styling, a state gallery that placed unrelated cases together, and a button gallery that mixed component families. Those first two levels are now completed by Phases259–260; Phase261 completes the higher catalog levels and whole-catalog navigation.
- Continue autonomously through Phase261 and return one total update afterward; do not pause for the usual milestone-end review between phases. This request does not authorize v1.51 closeout, release, or push.

</specifics>

<deferred>
## Deferred Ideas

- Continue connecting future or newly supported UI surfaces to jobs, states, fixtures, and complete flows in later milestones, as already listed in `.planning/REQUIREMENTS.md`. This phase only reconciles the current catalog and its existing supported examples.
- The unrelated local-gate PostgreSQL todo remains deferred.

</deferred>

---

*Phase: 261-Navigate Named Groups, Screens, and User Flows*
*Context gathered: 2026-11-18*
