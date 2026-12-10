---
phase: 270
phase_name: "Review one Evidence snapshot and its proof history"
project: "Threadline"
generated: "2026-12-09"
counts:
  decisions: 6
  lessons: 5
  patterns: 4
  surprises: 3
missing_artifacts:
  - "270-UAT.md"
---

# Phase 270 Learnings: Review one Evidence snapshot and its proof history

## Decisions

### Mounted LiveView owns reads, parsing, capability checks and Retry

Static stories call only the shared presentation with deterministic fixtures. Request parsing, repository reads, host capability checks and the real Retry stay in the mounted `EvidenceLive`.

**Rationale:** Static previews must not imply a read, authorization or navigation happened.
**Source:** 270-01-SUMMARY.md

### Fixtures pass through the same allowlisted row presenter as mounted results

Fixture records are projected through `presentation_row/1`, so detail, actor identifiers and arbitrary provenance values never reach rendered output.

**Rationale:** The story cannot show more than production would, and sensitive fields cannot leak through a fixture.
**Source:** 270-01-SUMMARY.md

### Read-failure state omits Retry and its imperative copy

The static read-failure story does not show a Retry control.

**Rationale:** A static preview cannot perform a read, so showing Retry would imply behavior it lacks.
**Source:** 270-01-SUMMARY.md

### Retention's handoff stays subject-scoped

The Retention link selects the `retention_run` subject only. The first-time flow selects the exact Offboarded Co reference in Evidence; the repeat flow starts with that pair already selected. The query value `retention_run` stays while human-facing copy says Retention run.

**Rationale:** Keeps the public route contract unchanged and avoids implying a link the library does not own.
**Source:** 270-02-SUMMARY.md

### Loading is marked not applicable for the Evidence route

The route reads synchronously in `handle_params/3`, so no loading story or retry claim was added.

**Rationale:** Inventory dispositions must match the real source owner, not an assumed state.
**Source:** 270-02-SUMMARY.md

### The Proven claim is bounded to the recorded snapshot

Copy explicitly excludes independent proof of purge completion, complete capture, or absence of other activity.

**Rationale:** Evidence is a host-written attestation, not independent verification.
**Source:** 270-01-SUMMARY.md, 270-VERIFICATION.md

---

## Lessons

### The latest-return link dropped the exact reference

The mounted link back to latest lost `subject_ref_json` and `mode=latest`, so a reviewer returned to the generic subject view. A failing mounted regression test found it before the stories were built.

**Context:** Found in Plan 01 Task 1 RED. The fix preserved `subject`, the exact reference and `mode=latest`.
**Source:** 270-01-SUMMARY.md

### Static scenes kept navigation into mounted routes

Review finding CR-04: Evidence summary and capability-fallback links, and the Retention handoff, still navigated from inside static stories.

**Context:** Fixed by propagating a `static_preview` flag so links are inert, with a render contract across all four screens and both flows.
**Source:** 270-REVIEW-FIX.md

### Repeated scenes in one story page shared document IDs

Review finding WR-01: several Evidence scenes in one flow reused main and navigation IDs.

**Context:** Fixed with a configurable `id_prefix` per scene and checks for unique IDs and skip-link targets.
**Source:** 270-REVIEW-FIX.md

### A browser proof can fail for reasons that are not product failures

The first authorized Playwright run failed at Chromium launch under the sandbox; the next stopped at login because the demo admin did not exist. Neither was an Evidence assertion failure and neither was treated as a product red. The third run passed 1/1.

**Context:** Receipts for every attempt are preserved; the allowance was consumed per attempt, with no automatic retries.
**Source:** 270-03-SUMMARY.md, 270-03-BROWSER-RECEIPT.md

### A static source contract proves paths and links, not behavior

The inventory contract checks story paths and literal relationships. It does not establish Storybook runtime loading, mounted navigation, authorization, reads or focus behavior.

**Context:** Phase verification kept those claims with their mounted and browser owners.
**Source:** 270-02-SUMMARY.md, 270-VERIFICATION.md

---

## Patterns

### One shared production presentation for mounted page and static stories

Extract a function component (`EvidenceLive.presentation/1`) used by both the route and Storybook, with an explicit static-preview state that hides controls that cannot act.

**When to use:** Any operator screen that needs both a mounted route and a faithful catalog story.
**Source:** 270-01-SUMMARY.md

### Source-only inventory contract for flow ownership

Assert story paths, route/job/scenario/fixture links, state disposition and proof ownership from the canonical inventory rather than a parallel registry.

**When to use:** When adding a flow or screen to the Storybook catalog and its ownership links must not drift.
**Source:** 270-02-SUMMARY.md

### RED evidence classified before GREEN

Capture the failing assertion as a machine-classified RED report, then confirm GREEN with the same named owner.

**When to use:** TDD tasks where later reviewers need proof that the test failed for the intended reason.
**Source:** 270-01-SUMMARY.md, 270-02-SUMMARY.md

### Preserve unrelated dirty work and hand it off by name

When a broad owner fails on other people's uncommitted changes, record the exact failing assertions in `deferred-items.md` and do not edit those owners.

**When to use:** Shared worktrees with pre-existing uncommitted work.
**Source:** 270-01-SUMMARY.md, 270-02-SUMMARY.md

---

## Surprises

### Broad owners were already red before the phase started

The Storybook owner reported 52 tests with 4 failures and the source-contract owner 21 tests with 7 failures. All came from pre-existing dirty catalog work and stale locators, not from Evidence.

**Impact:** Phase proof had to rely on focused owners, and broader suites are not claimed green.
**Source:** 270-01-SUMMARY.md, 270-02-SUMMARY.md, 270-VERIFICATION.md

### A stale Redaction assertion failed an Evidence-adjacent owner

WALK-04-02 expects "Compare the configured redaction policy," but the source shows "Configured policy matches deployed trigger policy."

**Impact:** The walkthrough owner had 1 failure outside Evidence; carried as a deferred item.
**Source:** 270-01-SUMMARY.md, deferred-items.md

### `tsx` was declared but not installed, and the shared npm cache was not writable

Installing with the shared cache failed with a permissions error; a task-local cache succeeded and was removed afterward.

**Impact:** Small setup cost, no manifest or lockfile change.
**Source:** 270-02-SUMMARY.md
