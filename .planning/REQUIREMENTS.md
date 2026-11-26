# Requirements: Threadline

**Milestone:** v1.55 Export lifecycle reconciliation and scoped-access safety
**Defined:** 2026-11-25
**Core Value:** Every row mutation that matters is captured durably and linked to who did it and why — without the developer having to remember to opt in.

## v1 Requirements

### Export meaning and catalog

- [x] **EXP-05:** An operator can distinguish ready, unavailable, and denied export outcomes and tell whether download is permitted from the production status presentation.
- [x] **STORY-04:** A maintainer can inspect export job history as a distinct PhoenixStorybook component story rendered through current production components and deterministic fixtures.
- [x] **STORY-05:** A maintainer can inspect export status as a distinct PhoenixStorybook flow story whose static-preview limits are clear and which does not simulate navigation or download behavior.
- [x] **TRACE-02:** Both Export stories are registered in the existing Storybook indexes and linked through the canonical journey inventory to their job, route, state, fixture, source, and proof owner.
- [x] **VERIFY-02:** Current-source contracts detect either planned story missing even if its inventory row is also absent, and the story owner verifies both stories render through production sources.
- [ ] **EXP-06:** An operator with a non-nil host or export scope cannot list or download background export jobs; unscoped actor-owned behavior remains available.

## Future Requirements

- Restore the planned Actor History catalog only after its current shared renderer, fixtures, and story dependencies are reconciled as a complete task slice.
- Restore the planned Redaction catalog only with production presentation that truthfully distinguishes the planned states.
- Re-triage the remaining SEED-008 operator-UI backlog against current jobs and proof; do not regenerate historical screenshot baselines without current source-bound evidence.

## Out of Scope

| Feature | Reason |
|---------|--------|
| Reopening v1.52, v1.53, or v1.54 or changing their archived verdicts | Their closeout records remain historical; current proof belongs to a fresh successor scope. |
| Restoring the backup branch wholesale | It mixes the planned Export stories with unrelated shared UI, CSS, fixtures, inventory, tests, and incomplete Actor History code. |
| Persisting tenant scope on background export jobs or enabling scoped asynchronous exports | Existing jobs have no scope identity and workers do not reapply host predicates; the bounded safety slice denies scoped history/download until a separate scope contract is designed. |
| Changing export generation, persistence, public APIs, or route contracts | The selected task is outcome meaning/catalog fidelity plus a fail-closed access guard; no job schema, queue, worker, or public API change is needed. |
| Actor History and Redaction implementation | Each requires separate production work and is carried forward as a task-coherent candidate. |
| Broad design-system changes, full-catalog screenshot matrices, new dependencies, or a Fablebook/React migration | No evidence supports this additional scope. |
| Package release, tag, push, or publication | This is a local planning and product-quality milestone. |

## Traceability

| Requirement | Phase | Status |
|-------------|-------|--------|
| EXP-05 | Phase 267 | Complete |
| STORY-04 | Phase 267 | Complete |
| STORY-05 | Phase 267 | Complete |
| TRACE-02 | Phase 267 | Complete |
| VERIFY-02 | Phase 267 | Complete |
| EXP-06 | Phase 268 | Planned |

**Coverage:** 6/6 v1 requirements map exactly once to Phases 267–268. Phase 267's five requirements are complete and verified; EXP-06 is assigned to Phase 268.

---
*Requirements defined: 2026-11-25*
*Last updated: 2026-11-26 after the milestone integration audit identified a scoped background-export access gap.*
