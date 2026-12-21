# Phase 254: Scope the Core Investigation Stories - Context

**Gathered:** 2026-11-15
**Status:** Ready for planning
**Source:** PRD Express Path (`.planning/phases/254-scope-the-core-investigation-stories/254-PRD.md`)

<domain>
## Phase Boundary

Create `.planning/phases/254-scope-the-core-investigation-stories/254-STORY-MAP.md`, a concise, source-backed planning map for the existing Acme #4521 Support investigation. Map the five supported steps and classify Storybook reuse candidates. Do not implement stories or change runtime UI behavior in this phase.

</domain>

<decisions>
## Implementation Decisions

### Investigation map
- Use `job.acme-4521-investigation`, its ordinary Acme #4521 fixture and the existing route/job/state inventory as the source of truth.
- Trace Home → Timeline → Transaction → History drawer → Row history, including the relevant audience, actor/access context, domain meaning, route/state, expected outcome and existing mounted evidence.
- Produce a phase-local map that links to existing inventory identities; do not create a second app-wide registry or repeat the completed inventory.

### Story selection
- Identify only high-value compositions that faithfully reuse production renderers with low churn.
- Record the production-renderer reuse rationale or exclusion reason for each relevant step; do not force five full-page stories or duplicate LiveView page markup.
- Bind each proposed story to audience/actor, access context, domain meaning, route or flow step, fixture and represented state.
- Record unsupported or unassessed states accurately.

### Review lens and boundaries
- Judge the complete task for purpose, hierarchy, Threadline vocabulary, cognitive load, content density, responsive composition and outcome.
- Preserve Phoenix LiveView/HEEx, example-only PhoenixStorybook, the approved brand and deterministic ordinary data.
- Keep static Storybook composition evidence separate from mounted proof of routing, authorization, query/focus behavior, persistence and mutation.
- Phase 254 maps only. Phase 255 owns static-story and visual changes; no production UI, routes, public API, permissions, database behavior or functionality change in this phase.
- Do not pull in unrelated SEED-008 items, introduce dependencies or add CI jobs. Do not reopen v1.48, call Retention's ordinary scroll or resolved ID/Outcome allocation a defect, or claim automated review proves human comprehension.

### the agent's Discretion
- Select a concise, reviewable table layout and cite the precise source locations discovered during planning.
- Choose how to show unsupported/unassessed states without copying the full inventory.

</decisions>

<canonical_refs>
## Canonical References

**Downstream agents MUST read these before planning or implementing.**

### Milestone scope and constraints
- `.planning/REQUIREMENTS.md` — approved v1.49 requirements and boundaries.
- `.planning/ROADMAP.md` — Phase 254 goal and success criteria.
- `.planning/MILESTONE-ARC.md` — approved milestone scope, multi-milestone UI horizon and review loop.
- `AGENTS.md` — Phoenix, Storybook, brand and verification constraints.

### Existing job and behavior evidence
- `examples/threadline_phoenix/e2e/support/operator-journey-inventory.json` — current job, routes, states, scenarios and fixture mapping.
- `examples/threadline_phoenix/e2e/tests/operator-timeline-investigation-flow.spec.ts` — existing mounted investigation journey and behavior proof.
- `examples/threadline_phoenix/storybook/operations/retention.story.exs` — example of production-component reuse and explicit static-story proof limits.
- `examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs` — existing Storybook composition and contract checks.
- `examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts` — existing representative Storybook browser smoke.
- `.planning/milestones/v1.48-phases/253-inclusive-integration-docs-package-and-release-readiness/253-UI-REVIEW.md` — latest UI dispositions; use current evidence and preserve resolved/intentional findings.

### Brand
- `brand/BRAND.md` — approved brand, voice and interface direction.
- `brand/brand.json` — machine-readable brand source.
- `brand/assets/README.md` — authoritative assets and fonts.

</canonical_refs>

<specifics>
## Specific Ideas

- Keep the Storybook set smaller than the five-step mounted journey if a step has no useful faithful static composition; explain the reason in the map.
- Use Accrue's task-first lesson as a review method only: a complete catalog or green check does not establish that the whole operator task is coherent.
- Reuse real ordinary product data in this pilot. Keep any long-content stress example separate.

</specifics>

<deferred>
## Deferred Ideas

- Story implementation and visual iteration (Phase 255).
- Mounted journey, focused accessibility/responsive checks and matched visual evidence (Phase 256).
- Other user jobs/screens/states and the rest of the SEED-008 backlog for later UI milestones.
- Persistence/connection safety unless later evidence proves a material failure that should reprioritize it.

</deferred>

---

*Phase: 254-scope-the-core-investigation-stories*
*Context gathered: 2026-11-15 via PRD Express Path*
