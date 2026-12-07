# Requirements: Threadline

**Milestone:** v1.57 Evidence review  
**Defined:** 2026-12-07  
**Core value:** Every row mutation that matters is captured durably and linked to who did it and why — without the developer having to remember to opt in.

## v1 Requirements

### Evidence review

- [ ] **EVID-01** — A host-authorized admin can follow Retention's existing **Review evidence** handoff, see that it selects the `retention_run` subject, and choose the specific Offboarded Co record from the Evidence latest view.
- [ ] **EVID-02** — The selected Evidence record presents its subject, exact reference, recorded time, status, verdict, and only the existing summary/provenance fields. Copy explains that **Proven** describes the recorded snapshot and does not independently establish purge completion, capture completeness, or absence of other activity.
- [ ] **EVID-03** — An admin can open proof history for the selected subject and exact reference, return to the latest Evidence view for that same subject and exact reference, and repeat the review from the selected-reference URL.

### Storybook catalog

- [ ] **EVID-04** — PhoenixStorybook contains a production-rendered Evidence screen with separate populated, no-match, read-failure, and host-capability-disabled examples, plus distinct first-time and repeat-review flows linked from the canonical journey inventory. Static fixtures do not simulate mounted routing, authorization, database reads, or successful retry.

### Mounted behavior and accessibility

- [ ] **EVID-05** — Mounted Evidence owners preserve host authorization, current query behavior, exact subject/reference navigation, separate no-match/read-failure/host-disabled outcomes, and the real retry affordance. Authentication denial remains a host route result rather than a static Storybook state.
- [ ] **EVID-06** — The reviewed Evidence task remains keyboard-operable with visible focus, and long references reflow at a 320 CSS-pixel viewport in both supported color themes.

## Future Requirements

- Typed Evidence detail fields or retention counts beyond the current summary projection, after a per-subject display contract is agreed.
- Catalog coverage for other Evidence subjects and additional operator jobs, selected from the canonical journey inventory in later UI slices.

## Out of Scope

| Feature | Reason |
| --- | --- |
| Storage, schema, public API, route-key, role, support-scope, or access-policy changes | The existing Evidence and host authorization contracts remain in place. |
| Automatic Evidence writes or retention-policy behavior | Evidence is host-written; this milestone reviews existing records only. |
| Rendering arbitrary `EvidenceRecord.detail`, provenance extras, or actor IDs | The accepted disclosure boundary keeps these fields hidden; no subject-specific rendering contract exists. |
| A new loading state, simulated route authorization, or successful recovery claim | The current route has no rendered loading state; static stories cannot prove route behavior or retry recovery. |
| Dependency upgrades, release-train integration, unrelated SEED-008 backlog, or general catalog expansion | These are separate lanes or later jobs and do not complete the selected Evidence task. |

## Traceability

The roadmap is approved. All six requirements map to Phase 270.

| Requirement | Phase | Status |
| --- | --- | --- |
| EVID-01 | Phase 270 | Pending |
| EVID-02 | Phase 270 | Pending |
| EVID-03 | Phase 270 | Pending |
| EVID-04 | Phase 270 | Pending |
| EVID-05 | Phase 270 | Pending |
| EVID-06 | Phase 270 | Pending |

**Coverage:**
- v1 requirements: 6 total
- Mapped to phases: 6
- Unmapped: 0

---
*Requirements defined: 2026-12-07*  
*Last updated: 2026-12-07 after v1.57 roadmap approval*
