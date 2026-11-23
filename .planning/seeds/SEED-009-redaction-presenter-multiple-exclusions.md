---
id: SEED-009-redaction-presenter-multiple-exclusions
status: dormant
planted: 2026-11-22
planted_during: v1.54 closeout audit
trigger_when: when planning a bounded Redaction presenter/parser investigation
scope: small
related: []
audit_acknowledged:
  milestone: v1.54
  at: 2026-11-22
  status: dormant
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
