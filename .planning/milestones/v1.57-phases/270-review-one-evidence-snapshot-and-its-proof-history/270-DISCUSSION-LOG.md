# Phase 270: Review one Evidence snapshot and its proof history - Discussion Log

> Audit trail only. The approved decisions are captured in CONTEXT.md; this log records how the upstream review scoped them.

**Date:** 2026-12-07
**Phase:** 270-Review one Evidence snapshot and its proof history
**Areas discussed:** Task flow, exact-reference return, recorded-claim boundary, catalog and proof boundary

---

## Task flow

| Option | Description | Selected |
|--------|-------------|----------|
| Use the existing subject-scoped Retention handoff, then select the exact run in Evidence latest | Keeps Retention and Evidence as separate jobs and makes the record choice visible to the reviewer. | ✓ |
| Put the Offboarded Co reference directly into the Retention handoff | Skips the selection step and changes the task boundary between the two screens. | |

**User's choice:** Approved the task-focused v1.57 scope with explicit selection in Evidence.
**Notes:** The first-time Storybook path starts at Retention and shows the selection in Evidence. The repeat path starts from the selected-reference URL.

---

## Exact-reference return

| Option | Description | Selected |
|--------|-------------|----------|
| Return to latest for the same subject and exact reference | Keeps the reviewed run selected after reading its history. | ✓ |
| Return to latest for the whole subject | Drops the selected reference and requires another selection. | |

**User's choice:** Keep exact reference.
**Notes:** This is the user's explicit choice for proof-history return. Keep the current route and query key contract.

---

## Recorded-claim boundary

| Option | Description | Selected |
|--------|-------------|----------|
| Describe Proven as a recorded snapshot claim and state its limits | Preserves the existing summary-only presentation without implying more than the record establishes. | ✓ |
| Present the snapshot as proof of completed purge or complete capture | Extends the claim beyond what this record and its current proof establish. | |

**User's choice:** Approved the v1.57 summary-only scope and the explicit limit on purge, completeness, and other-activity claims.
**Notes:** Offboarded Co is a retention boundary example, not an account-departure lifecycle or general retention guarantee.

---

## Catalog and proof boundary

| Option | Description | Selected |
|--------|-------------|----------|
| Use production-rendered Storybook screen states and distinct walkthroughs, with mounted owners for behavior | Separates visual review from real route authorization, reads, retry, and navigation proof. | ✓ |
| Use static stories as a substitute for mounted route behavior | Would imply authorization, query, read, or recovery behavior that static stories do not perform. | |

**User's choice:** Approved the separate populated, no-match, read-failure, and host-disabled examples, the first-time and repeat walkthroughs, and retained mounted proof for authorization, query behavior, and navigation.
**Notes:** The current Retry remains a mounted control. Static stories omit Retry and do not claim successful recovery. The absent loading state is not applicable.

---

## the agent's Discretion

- Internal fixture helpers, story filenames, and test decomposition, following current production and Storybook patterns.

## Deferred Ideas

- Additional Evidence subjects and broad catalog coverage.
- Typed Evidence detail fields, new retention metrics or policy behavior, API changes, and unrelated operator jobs.
