# Requirements: Threadline v1.58 Full operator coverage

**Defined:** 2026-12-29
**Core Value:** Every row mutation that matters is captured durably and linked to who did it and why — without the developer having to remember to opt in.

## v1 Requirements

### Coverage you can trust

- [x] **COV-01**: An operator never sees Threadline's own tables as their gaps, on the default or a dedicated storage schema.
- [x] **COV-02**: An operator never sees a table as Covered, or a schema as Ready, while that table has an error finding (disabled trigger, key drift, duplicate trigger, shared capture function).
- [x] **COV-03**: The Coverage page, the header indicator and `mix threadline.verify_coverage` agree on the same verdict for the same database.
- [x] **COV-04**: An operator sees "Couldn't check" (never Ready) when inspection fails, and sees which schema and time the shown result belongs to.
- [x] **COV-05**: Each table that needs attention states its cause and the matching copyable fix, or, where no fix is proven safe to run in every environment, says to fix it by hand or what to change first; warnings are visible without blocking Ready.
- [x] **COV-06**: After applying a fix an operator can check again, and a Covered table leads to its Timeline.
- [x] **COV-07**: Every schema offered in the selector opens, including mixed-case names.
- [x] **COV-08**: A user without coverage permission receives no coverage data or object names and causes no catalog query.

### Leftover sweep

- [x] **SWP-01**: The UI review checklist and DESIGN-SYSTEM.md give one non-contradicting rule for screen states and for preview controls.
- [x] **SWP-02**: Operator-visible copy and stories follow GLOSSARY.md (no "Evidence" where "Results" is meant).
- [x] **SWP-03**: Fixtures and demo data show only statuses the library can write, and each scenario's data is coherent.
- [x] **SWP-04**: The saved-result identifier title is sized at 24px on the token scale.

### Catalog coverage

- [x] **CAT-01**: A test fails when a shared component, declared variant or operator screen has neither a story nor a stated exemption.
- [x] **CAT-02**: Every shared primitive has stories showing each variant, size and state it supports.
- [x] **CAT-03**: Every reused pattern and area shows its normal, empty, loading, error and long-content cases where those can happen.
- [x] **CAT-04**: Every operator screen (including Coverage, Actor history, Row history and Results; Home only redirects to Timeline, so it is exempt) has a story for each situation that changes what the operator concludes or does next.
- [x] **CAT-05**: Every story renders without error in both themes and fits a 390px width, checked automatically.

### Operator job walkthroughs

- [ ] **FLOW-01**: Every operator screen job in the journey inventory has a user flow from entry through decision to outcome.
- [ ] **FLOW-02**: Actor history carries the selected actor and time window into transaction detail and back to Timeline.
- [ ] **FLOW-03**: A support user limited by scope sees an honest outcome at each flow step, never data outside the scope.
- [ ] **FLOW-04**: Each flow's claims about live behaviour have a mounted test owner.

## v2 Requirements

- Storage-size view for audit data (size, oldest change, growth)
- CLI/API for LLM agents (SEED-261125-gbu)
- Domain-clear adopter scenarios (SEED-261120-y84)

## Out of Scope

| Feature | Reason |
|---------|--------|
| Running migrations or fixes from the UI | The UI copies commands; the host owns schema changes |
| All-schema coverage dashboard, legacy-key scans on screen | Cost and no demonstrated job |
| New public API or routes beyond what a listed requirement needs | Semver cost |
| Developer install and DBA tuning journeys | Not operator-UI jobs |
| Every theme × width × data combination as separate stories | Unbounded; themes and width are checks (CAT-05) |
| Hex publish | Maintainer's action |

## Traceability

| Requirement | Phase | Status |
|-------------|-------|--------|
| COV-01 | Phase 271 | Complete |
| COV-02 | Phase 271 | Complete |
| COV-03 | Phase 271 | Complete |
| COV-04 | Phase 271 | Complete |
| COV-05 | Phase 272 | Complete |
| COV-06 | Phase 272 | Complete |
| COV-07 | Phase 271 | Complete |
| COV-08 | Phase 271 | Complete |
| SWP-01 | Phase 273 | Complete |
| SWP-02 | Phase 273 | Complete |
| SWP-03 | Phase 273 | Complete |
| SWP-04 | Phase 273 | Complete |
| CAT-01 | Phase 273 | Complete |
| CAT-02 | Phase 274 | Complete |
| CAT-03 | Phase 275 | Complete |
| CAT-04 | Phase 276 | Complete |
| CAT-05 | Phase 273 | Complete |
| FLOW-01 | Phase 277 | Pending |
| FLOW-02 | Phase 277 | Pending |
| FLOW-03 | Phase 277 | Pending |
| FLOW-04 | Phase 277 | Pending |

Coverage: 21/21 v1 requirements mapped, each to exactly one phase.

---
*Requirements defined: 2026-12-29*
