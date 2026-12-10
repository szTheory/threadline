---
phase: 269
phase_name: "Redaction inspection correctness"
project: "Threadline"
generated: "2026-12-07"
counts:
  decisions: 1
  lessons: 1
  patterns: 1
  surprises: 1
missing_artifacts:
  - "269-UAT.md"
---

# Phase 269 learnings

## Decisions

Require a unique generated operation boundary and matching complete exclusion
lists before presenting a deployed redaction policy. Preserve the distinction
between genuine drift and an unreadable definition.

**Rationale:** A confident verdict requires evidence about both operation arms.
**Source:** [Phase plan](269-01-PLAN.md) and [summary](269-01-SUMMARY.md).

## Lessons

Equal aggregate occurrences can conceal incompatible INSERT and UPDATE policies.

**Context:** The negative fixture kept each aggregate occurrence unchanged while
moving exclusions between the branches. The verification asserted an unreadable
result and the absence of a deployed policy.
**Source:** [Behavioral verification](269-VERIFICATION.md).

## Patterns

Build parser regression input from the production generator and assert explicit
expected results through the pure report boundary. Prove a matching baseline
before changing a single invariant in the negative case.

**When to use:** A parser inspects generated artifacts and its behavior can be
proved without booting the app or querying a database.
**Source:** [Phase plan](269-01-PLAN.md) and [test quality audit](269-VERIFICATION.md).

## Surprises

An UPDATE boundary check initially accepted a nested primary-key ELSE after
the outer separator was removed.

**Impact:** The review added a negative control for the exact outer boundary.
The focused test detected the earlier false match before the correction passed.
**Source:** [Review-fix verification](269-01-SUMMARY.md#verification).
