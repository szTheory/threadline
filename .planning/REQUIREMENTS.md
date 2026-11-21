# v1.54 Requirements: Redaction inspection task craft

**Milestone:** v1.54 Redaction inspection task craft  
**Status:** Active  
**Operator job:** Compare configured redaction policy with deployed database behavior at `/audit/policy/redaction`.

This milestone closes a catalog and proof gap in an existing read-only operator job. Current source already has distinct empty-category copy; this scope does not claim a policy defect, data leak, or compliance gap.

## v1 Requirements

### Inspection clarity

- [x] **RED-01**: An operator can tell what the current configured-versus-deployed inspection establishes, distinguish configured zero-count categories from unavailable or invalid outcomes, and see that historical audit rows and downstream exports are outside the inspection's claim. Review current labels and hierarchy first; change copy only when the review identifies concrete ambiguity.

### Storybook task coverage

- [x] **RED-02**: PhoenixStorybook presents a native Redaction screen/state story using the production renderer and an ordinary deterministic policy fixture, with meaningful states separately named where their outcomes differ.
- [x] **RED-03**: PhoenixStorybook presents a native Redaction user-flow guide linked to the canonical route/job/fixture/proof inventory; Storybook documentation stays outside `.threadline-ui`, and static examples are identified as read-only.

### Mounted behavior and data boundaries

- [x] **RED-04**: The mounted Redaction owner asserts configured-schema zero-count headings and their exact explanatory copy while retaining distinct authorization, no-policy, unreadable-deployment, invalid-schema, and no-leak proof. Ordinary policy fixtures remain separate from sensitive-value canaries and stress data.

### Affected-job presentation

- [ ] **RED-05**: The affected Redaction task is reviewed against the approved Threadline brand and design system for clear hierarchy, light/dark presentation, keyboard operation, accessibility, responsive layout, and completion of the operator's inspection task; use mounted owners for routing, authorization, data reads, refresh, focus, or mutation claims.

## Future Requirements

- Continue the operator catalog job by job, selecting Evidence, Coverage, or another supported task only when current inventory and proof-owner evidence supports a bounded slice.
- Add adopter-led ordinary scenarios, integrations, broader responsive catalog work, and measured performance or dependency-footprint work when a concrete job, request, or measurement justifies them.

## Out of Scope

- Policy semantics, policy SQL, capture behavior, or a public API/route contract change.
- Historical-row scrubbing or claims about downstream exports, legal/compliance outcomes, or data-leak remediation.
- Broad Acme/Globex renames, React/Fablebook migration, speculative adapters, a parallel catalog registry, or a full-catalog screenshot sweep.
- Dependency updates or release-train advisory work; keep these separate from v1.54.

## Traceability

| Requirement | Phase | Verification |
| --- | --- | --- |
| RED-01 | Phase 266 | Plan 266-03 presentation review and flow guide; no-policy copy and task limits verified |
| RED-02 | Phase 266 | Plan 266-02 Storybook owner — 46 tests, 0 failures |
| RED-03 | Phase 266 | Plan 266-03 Storybook owner — 47 tests, 0 failures; canonical journey guide served with HTTP 200 |
| RED-04 | Phase 266 | Plan 266-01 mounted owner — 20 tests, 0 failures |
| RED-05 | Phase 266 | Pending |

Coverage: 5/5 v1 requirements map exactly once to Phase 266; no orphaned or duplicate ownership. RED-01 through RED-04 are complete with their plan-level evidence. RED-05 remains pending the explicitly requested live Chrome presentation review; no visual, theme, responsive, focus, or browser accessibility result is claimed before that review.
