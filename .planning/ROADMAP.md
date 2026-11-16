# Roadmap: Threadline

## Milestones

- [x] **v1.48 Threadline Admin: brand and complete journeys** — Completed and closed; six phases (248–253), 34/34 requirements. [Archive](milestones/v1.48-ROADMAP.md), [audit](milestones/v1.48-MILESTONE-AUDIT.md), [closeout](milestones/v1.48-CLOSEOUT.md).
- [x] **v1.49 Storybook-led Core Investigation UI** — Completed 2026-11-16; three phases (254–256), 7/7 requirements, no unsatisfied requirements or broken flows. Non-blocking visual/evidence warnings and three approved carry-forwards remain explicit. [Archive](milestones/v1.49-ROADMAP.md), [audit](milestones/v1.49-MILESTONE-AUDIT.md).
- [ ] **v1.50 Storybook Brand Foundation and Coverage Readiness** — Approved two-phase rolling milestone (257–258), six requirements. Phase 257 completed 2026-11-16 with three verified plans and both requirements complete. Phase 258 has two verified plans and is ready to execute. This is a planning milestone, not a package release.

Earlier milestones and their archives are recorded in [MILESTONES](MILESTONES.md).

## Overview

Make the example PhoenixStorybook a trustworthy place to review the approved Threadline identity, then add one missing supported operator job: Coverage readiness. Establish the actual served source and assets before diagnosing appearance; correct only reproduced defects through existing shared production styles. Add a deterministic static Coverage composition only where production presentation can be shared faithfully. Mounted LiveView and existing tests retain ownership of live behavior. This is one bounded increment in the continuing UI program.

Scope is the [six milestone requirements](REQUIREMENTS.md). Use the [upstream sanity check](research/2026-11-16-v150-storybook-upstream-sanity-check.md), [canonical operator journey inventory](../examples/threadline_phoenix/e2e/support/operator-journey-inventory.json), [approved brand](../brand/BRAND.md), and [research and verification policy](conventions/research-verification-and-efficiency.md). Exports and Retention already have stories; do not substitute them for the missing Coverage job or infer current defects from November 15 captures that predate the preview/overlay cleanup.

## Phases

Sequential numbering continues after archived Phase 256. Phase 257 is complete. Phase 258 is planned and ready to execute.

- [x] **Phase 257: Trust and Brand the Served Storybook Preview** - Review current served examples with known assets and render conditions, and apply the approved identity through shared production styles. (completed 2026-11-16)
- [ ] **Phase 258: Present Coverage Readiness with Honest Evidence** - Add one faithful static Coverage job slice, preserve mounted behavior, and bind focused visual and regression proof to the final candidate.

## Phase Details

### Phase 257: Trust and Brand the Served Storybook Preview

**Goal**: Maintainers can review current Threadline Storybook content in the approved identity and distinguish reproduced rendering defects from stale screenshot reports.
**Depends on**: Nothing in this milestone; v1.49 Phases 254–256 and the bounded preview/overlay quick cleanup are complete.
**Requirements**: PREVIEW-01, BRAND-01
**Success Criteria** (what must be TRUE):
  1. A maintainer can inspect the reported Storybook examples against a recorded checkout, served CSS/JS/font identities, route, viewport, zoom and theme; each report is classified from the current render, with pre-cleanup captures retained only as historical reports.
  2. Threadline preview content visibly uses the approved Familjen Grotesk heading, Geist reading/table and IBM Plex Mono identifier/code roles, with actual font loading established in the served Storybook document.
  3. Threadline content renders the approved dark/light brand roles through shared production style owners; explicit operation/status words remain readable, and PhoenixStorybook's tooling chrome remains recognizable.
**Plans**: 257-01 (2 tasks, Wave 1); 257-02 (2 tasks, Wave 2, depends on 257-01); 257-03 (3 tasks, Wave 3, depends on 257-01 and 257-02).
**UI hint**: yes

**Planning constraints**: Reuse existing embedded fonts/assets and inspect the approved-brand token parity contract before any shared-style correction. Diagnose current reported pages, including Exports, before widening changes. Keep the runtime token system and optional Phoenix/example-only Storybook boundary. Collect necessary before evidence before edits; Phase 258 owns consolidated final-source evidence and milestone regression acceptance.

### Phase 258: Present Coverage Readiness with Honest Evidence

**Goal**: Maintainers can review one production-faithful static Coverage readiness state and its source-bound evidence while operators retain the existing mounted Coverage workflow.
**Depends on**: Phase 257
**Requirements**: COVERAGE-01, BOUNDARY-01, EVIDENCE-01, VERIFY-01
**Success Criteria** (what must be TRUE):
  1. PhoenixStorybook presents one deterministic, clearly static slice for `job.operator-coverage-readiness` (`/coverage`), with audience, domain purpose, ordinary fixture and represented state linked in the existing journey inventory; its content comes from a production renderer or a small shared presentation extraction.
  2. A reviewer can tell what the static example represents and what it cannot do: schema selection, refresh, authorization, route/query changes, database reads and remediation are never simulated; visible inert controls are disabled or plainly illustrative.
  3. Operators can still use the mounted Coverage route with its existing host authorization, selected-schema/query state, refresh, navigation and truthful readiness/availability outcomes. Existing mounted and browser owners establish affected behavior after any renderer extraction.
  4. A reviewer can inspect focused before/after evidence for the changed preview and Coverage slice, bound to final source and served assets, fixture/state, theme, viewport and zoom, with relevant content visible and local overflow/clipping checked at representative existing widths; unmatched conditions and unproven states are explicit.
  5. The acceptance record distinguishes existing token/font, Storybook contract, mounted-route and browser proofs, with cheap consistency checks preceding longer checks and only missing, distinct proof added. It does not claim broad catalog, viewport/state, accessibility or human-comprehension coverage.
**Plans**: 2 plans

Plans:
**Wave 1**
- [ ] 258-01-PLAN.md — Share the production verdict, serve one static Coverage state, and link its fixture/contracts to the canonical inventory.

**Wave 2** *(blocked on Wave 1 completion)*
- [ ] 258-02-PLAN.md — Bind focused final render and mounted regression evidence to the candidate and prepare independent review.
**UI hint**: yes

**Renderer-fit gate**: Coverage owns its page composition and private render helpers in `CoverageLive`; no public page component is assumed. Phase 258 planning selected a small internal verdict renderer shared by the static story and mounted route. During execution, if this seam requires duplicate screen markup, fake behavior or substantial architecture, stop the story slice with the concrete blocker and keep COVERAGE-01 pending for a scope decision. Do not treat a defer as satisfying the requirement.

**Verification scope**: Reuse existing approved-brand parity/font tests, Storybook stories/route/boundary contracts, Coverage LiveView tests, `operator-storybook.spec.ts`, `operator-coverage-readiness.spec.ts`, and affected existing route/accessibility owners. Select exact affected cases during planning; preserve existing attempt/window/no-retry stops. No app/browser/test/CI invocation is authorized by this roadmap-writing step. Later phase approval covers required checks within its recorded limits; no new permanent CI lane or broad matrix is proposed.

## Progress

| Phase | Plans Complete | Status | Completed |
| --- | --- | --- | --- |
| 257. Trust and Brand the Served Storybook Preview | 3/3 | Complete    | 2026-11-16 |
| 258. Present Coverage Readiness with Honest Evidence | 0/2 | Ready to execute | - |

**Requirement coverage**: 6/6 mapped exactly once; Phase 257 owns two completed requirements and Phase 258 owns four pending requirements. No orphaned or duplicate mappings.

## Boundaries and Review

No new dependency, React/Fablebook migration, whole-catalog rebuild, parallel inventory, Storybook chrome rebrand, public component/customization/login API, runtime-token migration or package version/publication work. Keep routing, authorization, query/database, refresh, download and focus behavior with mounted owners. Unrelated safety/retention/export changes and broad SEED-008 cleanup remain outside this milestone.

The v1.50 roadmap and Phase 257 scope are approved. Phase 257 is complete; Phase 258 is planned and ready for execution. Automate behavior verification and use independent agent review for bounded visual/copy judgment. At milestone close, stop for the maintainer's requested design feedback, capture ad-hoc findings, complete bounded quick cleanup where appropriate, and carry larger items into the rolling backlog. This steering review does not replace automated acceptance or declare the overall UI program complete.

## Rolling Horizon

Continue supported-job/story coverage one coherent slice at a time over several or many milestones. Preserve the live ranking in [MILESTONE-ARC](MILESTONE-ARC.md): persistence/connection safety promotes ahead of UI only on a bounded proof of material failure; performance work begins with measurements; integrations and dependency work require concrete adopter or footprint/security evidence. Existing restore-key compatibility constraints remain unchanged.
