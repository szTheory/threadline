# Requirements: Threadline

**Milestone:** v1.55 Export lifecycle source/catalog reconciliation
**Defined:** 2026-11-25
**Core Value:** Every row mutation that matters is captured durably and linked to who did it and why — without the developer having to remember to opt in.

## v1 Requirements

### Export meaning and catalog

- [ ] **EXP-05:** An operator can distinguish ready, unavailable, and denied export outcomes and tell whether download is permitted from the production status presentation.
- [ ] **STORY-04:** A maintainer can inspect export job history as a distinct PhoenixStorybook component story rendered through current production components and deterministic fixtures.
- [ ] **STORY-05:** A maintainer can inspect export status as a distinct PhoenixStorybook flow story whose static-preview limits are clear and which does not simulate navigation or download behavior.
- [ ] **TRACE-02:** Both Export stories are registered in the existing Storybook indexes and linked through the canonical journey inventory to their job, route, state, fixture, source, and proof owner.
- [ ] **VERIFY-02:** Current-source contracts detect either planned story missing even if its inventory row is also absent, and the story owner verifies both stories render through production sources.

## Future Requirements

- Restore the planned Actor History catalog only after its current shared renderer, fixtures, and story dependencies are reconciled as a complete task slice.
- Restore the planned Redaction catalog only with production presentation that truthfully distinguishes the planned states.
- Re-triage the remaining SEED-008 operator-UI backlog against current jobs and proof; do not regenerate historical screenshot baselines without current source-bound evidence.

## Out of Scope

| Feature | Reason |
|---------|--------|
| Reopening v1.52, v1.53, or v1.54 or changing their archived verdicts | Their closeout records remain historical; current proof belongs to a fresh successor scope. |
| Restoring the backup branch wholesale | It mixes the planned Export stories with unrelated shared UI, CSS, fixtures, inventory, tests, and incomplete Actor History code. |
| Changing export generation, persistence, authorization policy, route contracts, protected downloads, or public APIs | The selected task is outcome meaning and catalog fidelity; existing runtime contracts remain authoritative. |
| Actor History and Redaction implementation | Each requires separate production work and is carried forward as a task-coherent candidate. |
| Broad design-system changes, full-catalog screenshot matrices, new dependencies, or a Fablebook/React migration | No evidence supports this additional scope. |
| Package release, tag, push, or publication | This is a local planning and product-quality milestone. |

## Traceability

| Requirement | Phase | Status |
|-------------|-------|--------|
| EXP-05 | Phase 267 | Pending |
| STORY-04 | Phase 267 | Pending |
| STORY-05 | Phase 267 | Pending |
| TRACE-02 | Phase 267 | Pending |
| VERIFY-02 | Phase 267 | Pending |

**Coverage:** 5/5 v1 requirements mapped exactly once to Phase 267; no orphaned or duplicated requirements. All remain pending implementation and verification.

---
*Requirements defined: 2026-11-25*
*Last updated: 2026-11-25 after selection of v1.55 Export lifecycle source/catalog reconciliation.*
