# Roadmap: Threadline

## Milestones

- [x] **v1.48 Threadline Admin: brand and complete journeys** — Completed and closed; six phases (248–253), 36 plan contributions, 34/34 requirements. PR #105 merged as `b9dba172`; repair PR #107 merged as `5fcac23`. [Archive](milestones/v1.48-ROADMAP.md), [audit](milestones/v1.48-MILESTONE-AUDIT.md), [closeout](milestones/v1.48-CLOSEOUT.md). The natural v1.2.0 handoff passed REL-01 and Hex publication, package verification, smoke test and distribution sync. Current main `7ebb3149` passed all 22 applicable checks; nine Flake Detection iterations passed and closed #90.
- [ ] **v1.49 Storybook-led Core Investigation UI** — Active planning milestone; Phases 254–256. Pilot one complete Support investigation in PhoenixStorybook with low functional churn. This is not a package-version promise or completion of the wider UI program.

Earlier milestones and their archives are recorded in [MILESTONES](MILESTONES.md).

## Rolling Horizon

1. **v1.49 — Core investigation pilot:** review the Acme #4521 Support job across Home → Timeline → Transaction → History drawer → Row history. Use its existing ordinary fixture, route/job/state inventory and mounted journey; add only static stories that faithfully reuse production renderers without substantial extraction or duplicate markup.
2. **v1.50 and later — Continuing UI program:** systematically connect supported Storybook screens and states to jobs-to-be-done, actors, domain language, fixtures and complete user flows. Select a bounded slice from remaining inventory and maintainer feedback at each milestone. Keep functional/API churn low. At each milestone close, pause for the maintainer's review, complete bounded `$gsd-quick` feedback cleanup, then continue. A milestone close does not mean the full UI program is complete.
3. **Later, evidence-triggered — Persistence and connection safety:** test restore transaction grouping and Retention/Export coordination through PgBouncer. Promote this ahead of UI only if a bounded check proves material data or cleanup failure. A confirmed restore-key fix that changes the published additive-only 1.x storage contract requires a deliberate 2.0 migration.
4. **Then — Measured performance and scale:** refresh supported-PostgreSQL trigger-on/off benchmarks and measure timeline/retention workloads before proposing optimization or public defaults.
5. **Later/triggered — Ecosystem integrations or dependency work:** use a concrete adopter job to prioritize Sigra/Mailglass integrations; prune dependencies only when consumer-footprint or security evidence supports the change.

## Phases

**v1.49 — Storybook-led Core Investigation UI**

- [x] **Phase 254: Scope the Core Investigation Stories** - Trace the existing Acme #4521 Support task against the route/job/state inventory and decide which compositions can be represented faithfully in Storybook. (completed 2026-11-15)
- [x] **Phase 255: Storybook the Core Investigation** - Add or refine a bounded static story set that uses production renderers to review the task's hierarchy, vocabulary, density and responsive layout. (completed 2026-11-15)
- [x] **Phase 256: Review the Mounted Investigation Journey** - Preserve the real mounted flow and produce focused, source-bound behavioral, accessibility, responsive and visual evidence. (completed 2026-11-15)

## Phase Details

### Phase 254: Scope the Core Investigation Stories
**Goal**: A maintainer can inspect a precise, source-backed map of the complete core Support investigation and understand which parts are suitable for faithful Storybook review.
**Depends on**: Nothing (first phase)
**Requirements**: INV-01, INV-02, STORY-02
**Success Criteria** (what must be TRUE):
  1. The maintainer can follow `job.acme-4521-investigation` through Home, Timeline, Transaction, History drawer and Row history, with the ordinary Acme #4521 fixture, audience, actor/access context, domain meaning and intended outcome identified from the existing inventory.
  2. Each selected step or composition is marked as a candidate for production-renderer reuse or explicitly excluded with a reason, without repeating the whole-app inventory or requiring five duplicate page stories.
  3. Each proposed Storybook example is tied to its job, route or flow step, fixture and represented state, while unsupported or unassessed states remain explicit.
**Plans**: TBD
**UI hint**: yes

### Phase 255: Storybook the Core Investigation
**Goal**: A maintainer can review the most useful parts of the complete Support task in PhoenixStorybook through deterministic examples that remain faithful to production UI.
**Depends on**: Phase 254
**Requirements**: STORY-01, STORY-03
**Success Criteria** (what must be TRUE):
  1. A bounded set of read-only Storybook examples renders the selected investigation compositions using shared production renderers without duplicated screens or substantial behavior refactoring.
  2. The maintainer can assess purpose, hierarchy, Threadline vocabulary, content density and responsive composition across the represented task steps.
  3. Ordinary Acme #4521 data is coherent across examples, and any long-content stress example is clearly separate from ordinary product data.
  4. The examples do not imply that Storybook proves live routing, authorization, query/focus behavior, database results or mutations.
**Plans**: 1/1 plans complete

Plans:
- [x] 255-01-PLAN.md — Render the ordinary Transaction excerpt and measure its Storybook breakpoint width

**UI hint**: yes

### Phase 256: Review the Mounted Investigation Journey
**Goal**: The improved visual slice remains connected to its existing live task behavior, and reviewers can judge the whole journey from matched evidence with honest limits.
**Depends on**: Phase 255
**Requirements**: VERIFY-01, EVIDENCE-01
**Success Criteria** (what must be TRUE):
  1. A support operator can complete the existing mounted Home → Timeline → Transaction → History drawer → Row history journey with its supported route, query, return and focus behavior intact.
  2. Changed owners satisfy focused keyboard/accessibility and responsive checks at the existing relevant widths.
  3. A reviewer can compare matched visual evidence tied to source revision, route/state, fixture, container, viewport, theme and zoom.
  4. An independent whole-task review records findings and proof limits without claiming that automated or agent review establishes human comprehension.
**Plans**: 2/2 plans complete
**Wave 1**
- [x] 256-01-PLAN.md — Complete the ordinary mounted journey and preserve verified baseline captures

**Wave 2** *(blocked on Wave 1 completion)*
- [x] 256-02-PLAN.md — Correct confirmed visual findings and accept matched whole-task evidence
**UI hint**: yes

### Cross-cutting verification

Run cheap formatting, story-fixture/contracts and route-inventory consistency checks first; then the existing Storybook smoke, matched visual review, focused mounted journey/accessibility checks, and existing named gates plus required CI. Reuse existing owners; add no CI job or giant state/viewport matrix. Keep static-rendering evidence separate from mounted behavior proof.

## Progress

| Phase | Plans Complete | Status | Completed |
|-------|----------------|--------|-----------|
| 254. Scope the Core Investigation Stories | 1/1 | Complete    | 2026-11-15 |
| 255. Storybook the Core Investigation | 1/1 | Complete    | 2026-11-15 |
| 256. Review the Mounted Investigation Journey | 2/2 | Complete    | 2026-11-15 |

## Current position

v1.49 remains the active milestone at its maintainer-review boundary. All three phases and requirements are complete; Phase 256 passed the bounded goal verification with 13/13 truths. v1.48 remains complete, merged and closed; its archive preserves verification evidence and limits. The maintainer is next to review the UI and provide feedback. Do not close v1.49 or select a successor before that review.

## Next

**v1.49 maintainer UI review** — review the completed Acme #4521 investigation slice and provide feedback. No phase or milestone selection is pending before that review.

After review, capture the feedback, complete bounded `$gsd-quick` cleanup tasks where appropriate, then scope the next UI milestone in the approved multi-milestone roadmap. This review is a steering loop, not a manual UAT gate for behavior that can be verified automatically. Keep v1.48 closed and do not close v1.49 or select its successor before feedback.
