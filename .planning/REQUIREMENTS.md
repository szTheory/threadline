# Milestone v1.51 Requirements: PhoenixStorybook Catalog Structure and Granularity

**Status:** Scope selected from the maintainer's completed v1.50 design review on 2026-11-17. The maintainer asked for autonomous continuation through ordinary GSD planning and implementation, and directed systematic catalog work across this and later UI milestones.

## Goal

Make the example PhoenixStorybook a useful catalog at several levels: individual production components with inspectable variations, named component groups, supported screens/areas, and user flows. Keep Storybook-owned descriptions and fixture notes in Storybook's presentation, and reserve Threadline theme styling for actual Threadline UI.

## Requirements

### Catalog structure

- [x] **CAT-01:** A maintainer can navigate a coherent hierarchy from individual components and their meaningful variations to named component groups, supported screens/areas, and user flows. Each entry has one clear review purpose; unrelated component families and state families are not combined in one showcase page.
- [x] **CAT-02:** Every existing component family shown in the current catalog has an independently browsable component story or a recorded source-backed reason it does not have a standalone component story. Meaningful component states/variants have distinct PhoenixStorybook variation IDs, descriptions/notes, and anchors so they can be inspected and linked separately without generating a flat sidebar entry for every value.
- [x] **CAT-03:** Each current named component group and supported screen/area is presented as a distinct, focused story. Independent operator screen states are separately inspectable at an appropriate level. Existing complete user-flow examples remain clearly identified as flows and link back to the relevant screen/job entries.

### Storybook and product presentation boundary

- [x] **META-01:** Storybook purpose, limitations, route/job/fixture identifiers, provenance, and static-fixture caveats render in PhoenixStorybook's normal presentation. Threadline's `.threadline-ui` theme wrapper contains only Threadline-rendered components/compositions; no Storybook annotation is styled as product UI.
- [x] **COVERAGE-01:** The Coverage story presents its production verdict promptly in the first view at the existing 320px and 375px review widths. Its route/job/fixture details and static/live limitations remain available in normal PhoenixStorybook presentation without displacing the verdict. The production heading keeps its approved explicit type metrics.

### Traceability and behavioral boundary

- [x] **TRACE-01:** Every catalog entry that represents a supported job, route, scenario, actor, state, or fixture is linked through the existing `operator-journey-inventory.json`; no parallel catalog or job/state registry is introduced. Story routes and proof references reflect the reorganized entries.
- [x] **LIVE-01:** Storybook examples remain deterministic, static, and faithful to shared production components. They do not simulate host authorization, database reads/results, routing/query state, refresh, downloads, focus behavior, or mutations; mounted owners retain those claims.
- [x] **VERIFY-01:** Existing story/component contracts, Storybook route/browser checks, and affected mounted owners are updated and reused to protect the new hierarchy and behavior boundary. Final visual review is bound to current source, story route, fixture/state, theme, viewport, and zoom; limits are explicit. No new recurring CI lane or dependency is added without evidence.

## Future requirements

- Continue connecting any remaining or newly supported UI surfaces to their jobs, states, domain terms, fixtures, and complete flows across later milestones. v1.51 does not imply the overall UI catalog or product is complete.
- Continue to rank the remaining persistence/connection safety, measured performance, adopter integration, and dependency candidates from current evidence.

## Out of scope

- Changing production route behavior, public APIs, authorization, persistence, capture, refresh, downloads, or package behavior to make a Storybook example easier to render.
- Public component package or public Storybook deployment; PhoenixStorybook and LiveView remain in the example/dev/test boundary.
- React or speculative Fablebook migration, new dependencies, PhoenixStorybook chrome redesign, or a new parallel story/job/state registry.
- Reopening or rewriting the v1.50 archived requirements, audit, phase status, six verifier flags, or source evidence.
- Unrelated SEED-008 UI changes, PgBouncer/restore work, measured performance campaign, integration expansion, package-version changes, remote push, or release publication.

## Traceability

| Requirement | Phase | Status |
| --- | --- | --- |
| CAT-01 | Phase 261 | Complete |
| CAT-02 | Phase 260 | Complete |
| CAT-03 | Phase 261 | Complete |
| META-01 | Phase 259 | Complete |
| COVERAGE-01 | Phase 259 | Complete |
| TRACE-01 | Phase 261 | Complete |
| LIVE-01 | Phase 261 | Complete |
| VERIFY-01 | Phase 261 | Complete |

Coverage: 8/8 requirements map exactly once across Phases 259–261; no orphaned or duplicate ownership. The roadmap explicitly covers migration of all 14 current authored stories. Per-phase checks protect each delivered increment; Phase 261 owns final whole-catalog traceability and acceptance.
