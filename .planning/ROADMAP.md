# Roadmap: Threadline

## Milestones

- 🚧 **v1.58 Full operator coverage** — Phases 271–277, started 2026-12-29. [Requirements](REQUIREMENTS.md).
- ✅ **v1.57 Evidence review** — Completed locally 2026-12-08; Phase 270 delivered the exact-reference Evidence review flow and production-rendered Storybook coverage. Audit status: `tech_debt`, with no requirement, integration, or flow blockers. [Archive](milestones/v1.57-ROADMAP.md) · [Audit](milestones/v1.57-MILESTONE-AUDIT.md).
- ✅ **v1.56 Redaction inspection correctness** — Completed locally 2026-12-05. [Archive](milestones/v1.56-ROADMAP.md).
- ✅ **v1.55 Export lifecycle reconciliation and scoped-access safety** — Completed locally 2026-12-05. [Archive](milestones/v1.55-ROADMAP.md).
- ✅ **v1.54 Redaction inspection task craft** — Completed locally 2026-11-22 and archived 2026-11-23. [Archive](milestones/v1.54-ROADMAP.md).

Earlier milestone history is indexed in [MILESTONES](MILESTONES.md). The ranked candidate set and selection rules are in [MILESTONE-ARC](MILESTONE-ARC.md).

## Completed phases

<details>
<summary>✅ v1.57 Evidence review — completed 2026-12-08</summary>

- [x] **Phase 270: Review one Evidence snapshot and its proof history** — 3/3 plans complete; verification passed 6/6 requirements. The authorized browser owner passed 1/1 with retries disabled. The audit records four non-blocking owner/evidence issues and no requirement, integration, or flow blockers.

See the [phase records](milestones/v1.57-phases/270-review-one-evidence-snapshot-and-its-proof-history/), [requirements](milestones/v1.57-REQUIREMENTS.md), and [audit](milestones/v1.57-MILESTONE-AUDIT.md) for scope and limits. The synthetic local snapshot does not establish a real purge. No full suite, hosted CI, production behavior, or release is claimed.

</details>

<details>
<summary>✅ Prior completed milestones</summary>

Phase details and evidence limits remain in each milestone archive: [v1.56](milestones/v1.56-ROADMAP.md), [v1.55](milestones/v1.55-ROADMAP.md), [v1.54](milestones/v1.54-ROADMAP.md), and the [milestone index](MILESTONES.md).

</details>

## Overview

v1.58 makes every operator screen job work end to end and say only what is true, and puts every shared component, pattern, screen and real state into Storybook, kept that way by a test. Coverage comes first because its verdict problems are bugs adopters can hit. The omission test and the story render check come before the catalog work, so each later phase closes named gaps and is checked as it goes. The milestone runs autonomously with maintainer feedback at the end, and includes no Hex publish.

## Phases

- [x] **Phase 271: Coverage Verdicts Are True** - Coverage never reports Ready or Covered when it is not, on the page, in the header and in the Mix task.
- [x] **Phase 272: Coverage Gaps Lead to Their Fix** - Each table that needs attention states its cause and fix, and the operator can check again.
- [x] **Phase 273: Consistent Rules and a Test for Missing Stories** - Resolve the leftover sweep and make missing or broken stories fail automatically.
- [x] **Phase 274: Primitive Stories** - Every shared primitive shows each variant, size and state it supports.
- [x] **Phase 275: Pattern and Area Stories** - Every reused pattern and area shows the cases that can happen to it.
- [ ] **Phase 276: Screen Stories** - Every operator screen has a story for each situation that changes the operator's conclusion or next step.
- [ ] **Phase 277: Operator Job Walkthroughs** - Every operator screen job has a flow from entry through decision to outcome.

## Phase Details

### v1.58 Full operator coverage

### Phase 271: Coverage Verdicts Are True
**Goal**: An operator can trust every Coverage verdict, and only permitted users receive coverage data
**Depends on**: Nothing
**Requirements**: COV-01, COV-02, COV-03, COV-04, COV-07, COV-08
**Success Criteria** (what must be TRUE):
  1. On both the default and a dedicated storage schema, none of Threadline's own tables appears among the operator's gaps or gap counts.
  2. A table with a disabled trigger, key drift, a duplicate trigger or a shared capture function never shows as Covered and its schema never shows as Ready; the Coverage page, the header indicator and `mix threadline.verify_coverage` give the same verdict for the same database.
  3. When inspection fails the operator sees "Couldn't check", never Ready, and any result shown names the schema and time it belongs to.
  4. Every schema offered in the selector opens, including mixed-case names.
  5. A user without coverage permission sees no coverage data or object names on any surface, and their request runs no catalog query.
**Plans**: 4/4 plans complete

Plans:
- [x] 271-01-PLAN.md — One shared verdict: page, header and verify_coverage agree
- [x] 271-02-PLAN.md — Every offered schema opens; Couldn't check and stale results
- [x] 271-03-PLAN.md — Coverage data only for permitted users
- [x] 271-04-PLAN.md — Storybook, browser specs, guides, CHANGELOG and full gate
**UI hint**: yes

### Phase 272: Coverage Gaps Lead to Their Fix
**Goal**: An operator can go from a coverage gap to its cause, apply the fix outside the UI, and confirm the result
**Depends on**: Phase 271
**Requirements**: COV-05, COV-06
**Success Criteria** (what must be TRUE):
  1. Each table that needs attention states its cause and a fix, or, where none is proven safe, what to do by hand or change first. A fix is copyable and matches that cause; the UI runs no migration or fix itself.
  2. Warnings are visible on the page while the schema can still show Ready.
  3. After applying a fix the operator can check again from the page and sees the updated verdict.
  4. A Covered table leads to its Timeline.
  5. Storybook shows the new Coverage screen situations and a walkthrough from verdict through fix to recheck (this is the Coverage share of CAT-04 and FLOW-01).
**Plans**: 3/3 plans complete
- [x] 272-01-PLAN.md
- [x] 272-02-PLAN.md
- [x] 272-03-PLAN.md
**UI hint**: yes

### Phase 273: Consistent Rules and a Test for Missing Stories
**Goal**: The catalog has one set of rules, truthful wording and data, and checks that fail when a story is missing or broken
**Depends on**: Phase 272
**Requirements**: SWP-01, SWP-02, SWP-03, SWP-04, CAT-01, CAT-05
**Success Criteria** (what must be TRUE):
  1. The UI review checklist and DESIGN-SYSTEM.md give one non-contradicting rule for screen states and one for preview controls.
  2. Operator-visible copy and stories follow GLOSSARY.md, including "Results" wherever "Evidence" was used with that meaning, and the saved-result identifier title renders at 24px from the token scale.
  3. Fixtures and demo data show only statuses the library can write, and each scenario's records agree with one another.
  4. Adding a shared component, declared variant or operator screen without a story or stated exemption fails a test; today's gaps are listed by name as pending, and a pending entry whose story now exists also fails the test.
  5. An automated check renders every story in both themes at 390px width and fails on a render error or horizontal overflow.
**Plans**: 9/9 plans complete
- [x] 273-01-PLAN.md
- [x] 273-02-PLAN.md
- [x] 273-03-PLAN.md
- [x] 273-04-PLAN.md
- [x] 273-05-PLAN.md
- [x] 273-06-PLAN.md
- [x] 273-07-PLAN.md
- [x] 273-08-PLAN.md
- [x] 273-09-PLAN.md
**UI hint**: yes

### Phase 274: Primitive Stories
**Goal**: A maintainer can inspect everything each shared primitive supports
**Depends on**: Phase 273
**Requirements**: CAT-02
**Success Criteria** (what must be TRUE):
  1. Each shared primitive has a Storybook entry with every supported variant, size and state separately inspectable.
  2. The pending gap list contains no primitive or primitive variant, and each remaining exemption states its reason.
  3. Every added primitive story passes the both-themes and 390px check.
**Plans**: 3/3 plans executed
- [x] 274-01-PLAN.md — Display and data primitive stories, and the test that holds their states
- [x] 274-02-PLAN.md — Bare input, unavailable view, surface header and page shell stories
- [x] 274-03-PLAN.md — Missing variants and states in existing stories, then the phase gate
**UI hint**: yes

### Phase 275: Pattern and Area Stories
**Goal**: A maintainer can see how each reused pattern and area behaves in the cases that can happen to it
**Depends on**: Phase 274
**Requirements**: CAT-03
**Success Criteria** (what must be TRUE):
  1. Each reused pattern and area shows its normal, empty, loading, error and long-content cases wherever those can happen.
  2. A case that cannot happen is left out with its reason stated, not staged as an invented state.
  3. The pending gap list contains no pattern or area, and every added story renders the shared production components and passes the both-themes and 390px check.
**Plans**: 4/4 plans executed
**UI hint**: yes

Plans:
- [x] 275-01-PLAN.md — case table test, then Coverage, Redaction and Results areas
- [x] 275-02-PLAN.md — Audit cleanup, Start a cleanup and export areas
- [x] 275-03-PLAN.md — Timeline areas, including Search tools and the delete saved search dialog
- [x] 275-04-PLAN.md — investigation areas and patterns, completeness check and phase gate

### Phase 276: Screen Stories
**Goal**: A maintainer can review every operator screen in each situation an operator can meet
**Depends on**: Phase 275
**Requirements**: CAT-04
**Success Criteria** (what must be TRUE):
  1. Every rendered operator screen (Timeline, Transaction, Row history and its drawer, Actor history, Coverage, Results, Exports, Redaction, Retention, Start a cleanup) has a story for each situation that changes what the operator concludes or does next.
  2. Home renders no page today (it redirects to Timeline), so it appears as a stated exemption with that reason, and the redirect keeps its mounted test.
  3. No screen story shows a state the mounted screen cannot reach.
  4. The omission test passes with an empty pending gap list; only reasoned permanent exemptions remain.
**Plans**: 1/4 plans executed
**UI hint**: yes

Plans:
- [x] 276-01-PLAN.md — screen defects that mislead: actor failed read and misleading messages
- [ ] 276-02-PLAN.md — screen situation test, then Timeline, Transaction, Row history and Actor history
- [ ] 276-03-PLAN.md — Exports, Audit cleanup and Start a cleanup situations
- [ ] 276-04-PLAN.md — Coverage, Results and Redaction, completeness check and phase gate

### Phase 277: Operator Job Walkthroughs
**Goal**: An operator's every screen job can be followed from entry through decision to outcome, within their permitted scope
**Depends on**: Phase 276
**Requirements**: FLOW-01, FLOW-02, FLOW-03, FLOW-04
**Success Criteria** (what must be TRUE):
  1. Every operator screen job in the journey inventory has a Storybook user flow from entry through decision to outcome.
  2. From Actor history, the selected actor and time window carry into transaction detail and back to Timeline in the running app.
  3. A support user limited by scope sees an honest outcome at each flow step and never data outside that scope.
  4. Each flow's claim about live behaviour names a mounted test that exercises it and passes.
**Plans**: TBD
**UI hint**: yes

## Progress

| Phase | Plans Complete | Status | Completed |
|-------|----------------|--------|-----------|
| 271. Coverage Verdicts Are True | 4/4 | Complete    | 2026-12-29 |
| 272. Coverage Gaps Lead to Their Fix | 3/3 | Complete    | 2026-12-31 |
| 273. Consistent Rules and a Test for Missing Stories | 9/9 | Complete    | 2026-12-31 |
| 274. Primitive Stories | 3/3 | Complete    | 2027-01-01 |
| 275. Pattern and Area Stories | 4/4 | Complete    | 2027-01-01 |
| 276. Screen Stories | 1/4 | In Progress | - |
| 277. Operator Job Walkthroughs | 0/TBD | Not started | - |
