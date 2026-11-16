# v1.49 Requirements: Storybook-led Core Investigation UI

**Status:** Approved for planning and execution by the maintainer on 2026-11-15. This is a planning milestone, not a package-version promise. v1.48 remains complete and closed.

## Goal

Make one existing Support investigation coherent to review visually across its complete route journey, using PhoenixStorybook to explore improvements while leaving supported product behavior stable.

## v1 Requirements

### Investigation mapping

- [x] **INV-01**: A maintainer can trace the `job.acme-4521-investigation` task through its existing Home, Timeline, Transaction, History drawer and Row history steps using the current route/job/state inventory, canonical ordinary Acme #4521 fixture, audience, actor/access context, domain meaning and expected outcome.
- [x] **INV-02**: The investigation map identifies which compositions can reuse production UI faithfully and records a reason for each excluded step or state; it does not duplicate the whole-app inventory or force five full-page stories.

### Storybook review

- [x] **STORY-01**: PhoenixStorybook includes a bounded set of deterministic, read-only examples for the highest-value render compositions in the core investigation wherever they can faithfully reuse production renderers without substantial extraction or duplicate markup.
- [x] **STORY-02**: Each included example is connected to the investigation job and identifies its audience/actor, access context, domain meaning, route or flow step, fixture and represented state using the existing inventory as the coverage ledger.
- [x] **STORY-03**: A maintainer can use the represented examples to review task purpose, hierarchy, Threadline vocabulary, content density and responsive composition across the selected investigation; ordinary product data stays distinct from any long-content stress case.

### Behavior and evidence

- [x] **VERIFY-01**: The existing mounted Home → Timeline → Transaction → History drawer → Row history journey continues to prove the supported route, query, return and focus behavior after visual changes; static Storybook examples make no claim to prove those behaviors.
- [x] **EVIDENCE-01**: Changed owners have focused keyboard/accessibility and responsive checks, and matched visual evidence is attributable to the source revision, route/state, fixture, container, viewport, theme and zoom; the review records findings and explicit proof limits without claiming human comprehension.

## Future Requirements

- Systematic Storybook coverage for other supported jobs, routes, screens, states, actors and domain language across later UI milestones.
- Additional coherent task slices selected from the existing route/job inventory and maintainer feedback; do not set an arbitrary screen quota or finish date.
- Revisit deferred SEED-008 findings when a later milestone's selected flow and evidence make them directly relevant.
- A separate persistence/connection-safety preflight only if evidence promotes it ahead of the UI program.

## Out of Scope

- Reopening v1.48 or changing the approved brand, Phoenix LiveView/HEEx implementation, public APIs, authorization, database behavior or operator workflow unless a specific pilot blocker is proven and separately scoped.
- React migration, speculative Fablebook adoption/adapter, public Storybook distribution, new dependency, duplicated screen implementation, live database stories, or fake navigation, access, query, focus or mutation behavior.
- Repeating the whole-app inventory, broad rebrand/catalog rebuild, wholesale cleanup of SEED-008, unrelated retention/export/safety fixes, package publication, or a new CI job/giant screenshot matrix.
- Treating Retention mobile scrolling or its resolved ID/Outcome allocation as a defect. The 640px-host summary compression remains an unattributed review lead unless current matched evidence establishes impact.

## Traceability

| Requirement | Phase | Status |
| --- | --- | --- |
| INV-01 | Phase 254 | Complete |
| INV-02 | Phase 254 | Complete |
| STORY-01 | Phase 255 | Complete |
| STORY-02 | Phase 254 | Complete |
| STORY-03 | Phase 255 | Complete |
| VERIFY-01 | Phase 256 | Complete |
| EVIDENCE-01 | Phase 256 | Complete |
