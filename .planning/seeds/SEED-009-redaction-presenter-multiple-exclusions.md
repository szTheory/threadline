---
id: SEED-009-redaction-presenter-multiple-exclusions
status: closed
planted: 2026-11-22
planted_during: v1.54 closeout audit
trigger_when: when planning a bounded Redaction presenter/parser investigation
scope: small
related: []
closed_on: 2026-12-05
closed_during: v1.56 Phase 269
closed_reason: >-
  Fixed generated exclusion inspection at the actual outer UPDATE boundary. The
  database-free presenter owner covers the supported generated matrix, genuine
  drift, disagreement, and missing-boundary negative control; phase verification
  passed 4/4. See the v1.56 phase summary and verification.
---

# SEED-009: Redaction presenter with multiple excluded fields

## Signal

A database-free check using Threadline's trigger generator and
`RedactionPresenter.build_report/2` matched generated rules with one excluded field but
returned `:could_not_introspect` with two. The two-exclusion result reported ambiguous
fragment repetition although both rule sets came from the same configuration.

## Follow-up

Characterize this with generated fixtures and the existing parser safety proofs before
changing parser behavior. Keep the issue separate from UI requirements, policy SQL, and
dependency decisions. Do not claim a policy mismatch or change report semantics until the
parser behavior is independently understood.

## Provenance

Recorded in `.planning/phases/266-understand-and-inspect-redaction-policy/deferred-items.md`
and carried forward during the v1.54 closeout audit.

## Outcome

**CLOSED.** Phase 269 corrected the parser to distinguish the emitted outer
UPDATE `ELSE` from nested primary-key `ELSE` branches. The focused generated-body
owner passes 22 tests, formatting passes, and the phase verifier passed 4/4.
See [Phase 269 summary](../phases/269-redaction-inspection-correctness/269-01-SUMMARY.md)
and [verification](../phases/269-redaction-inspection-correctness/269-VERIFICATION.md).
