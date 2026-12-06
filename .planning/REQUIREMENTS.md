# Requirements: Threadline

**Milestone:** v1.56 Redaction inspection correctness
**Defined:** 2026-12-05
**Core value:** Operators can trust what Threadline reports about installed audit capture rules.

## Redaction inspection

- [ ] **RED-INSPECT-01** — When the deployed trigger was generated from the configured exclusion policy, inspection reports a match and preserves the full exclusion set for zero, one, or multiple excluded fields. Cover supported trigger forms with and without `store_changed_from`.
- [ ] **RED-INSPECT-02** — Inspection still reports actual differences between configured and deployed field rules as drift. Ambiguous, malformed, or unsupported definitions remain unreadable rather than being reported as a match.
- [ ] **RED-INSPECT-03** — The existing presenter test suite covers the reproduced failure using Threadline-generated trigger SQL, plus matching, drift, and unreadable controls. The regression runs without a database.

## Scope boundary

This milestone changes inspection of installed definitions. Trigger generation and execution, stored audit records, migrations, authorization, public interfaces, and catalog redesign are outside scope. CLI/API exploration remains dormant. Evidence review is the next UI candidate.

## Traceability

| Requirement | Phase | Status |
| --- | --- | --- |
| RED-INSPECT-01 | 269 | Pending |
| RED-INSPECT-02 | 269 | Pending |
| RED-INSPECT-03 | 269 | Pending |

The [reproduction and scope](phases/269-redaction-inspection-correctness/269-CONTEXT.md) record the starting evidence.
