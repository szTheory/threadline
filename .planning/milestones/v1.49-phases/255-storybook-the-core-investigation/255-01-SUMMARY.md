---
phase: 255-storybook-the-core-investigation
plan: "01"
subsystem: ui
tags: [phoenixstorybook, storybook, playwright, postgres]

# Dependency graph
requires:
  - phase: 254-scope-the-core-investigation-stories
    provides: Approved Acme #4521 story selection, journey inventory and bounded proof limits
provides:
  - Static ordinary Acme #4521 transaction story using production renderers
  - Pure fixture, exact rendered contracts and canonical inventory references
  - Retained 767/768/769px Storybook preview geometry test and scoped tablet correction
affects: [Phase 256 mounted investigation review, Storybook responsive preview layout]

# Actuals (#2632)
actuals:
  tokens: 10965
  tasks: 2
  commits: 3
commits: 3
plan_head_before: d0fd036d030b07f45f4da1f4e012e85b5140e884
plan_head_after: a1a8df798a0395af4eb82d10a73f4246d8ddb763

# Tech tracking
tech-stack:
  added: []
  patterns:
    - Static PhoenixStorybook page composed from a deterministic ordinary fixture and production components
    - Measured, wrapper-scoped responsive override for a static preview that has no live navigation

key-files:
  created:
    - examples/threadline_phoenix/storybook/patterns/acme_4521_transaction.story.exs
  modified:
    - examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/fixtures.ex
    - examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs
    - examples/threadline_phoenix/e2e/support/operator-journey-inventory.json
    - examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts
    - lib/threadline/operator_surface/style/09_responsive.css
    - .planning/phases/255-storybook-the-core-investigation/255-VALIDATION.md

key-decisions:
  - "Keep the story static and source-linked; omit generated transaction/reply IDs, private data and runtime behavior claims."
  - "At the 768px shell breakpoint, use one column only on the Storybook preview wrapper; preserve the live application shell grid."
  - "Use numeric test partition 255 for nested precommit because Incident Replay's disposable-database guard accepts only the base test name or numeric suffixes."

patterns-established:
  - "Storybook geometry checks measure the preview root and direct content child and retain JSON before assertions."
  - "Responsive rules for the static Storybook wrapper are scoped by data-threadline-storybook-preview."

requirements-completed: [STORY-01, STORY-03]

# Coverage metadata
coverage:
  - id: D1
    description: "Reviewable static Acme #4521 transaction excerpt with exact ordinary fixture values and canonical source links."
    requirement: STORY-01
    verification:
      - kind: unit
        ref: "examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs — 14 tests"
        status: pass
      - kind: other
        ref: "Focused jq inventory-reference assertion"
        status: pass
    human_judgment: false
  - id: D2
    description: "Storybook preview fills its available content width around the 768px shell breakpoint."
    requirement: STORY-03
    verification:
      - kind: e2e
        ref: "Playwright: Acme #4521 transaction preview uses full Storybook content width at the shell breakpoint"
        status: pass
    human_judgment: false

# Metrics
duration: 74min
completed: 2026-11-15
status: complete
---

# Phase 255 Plan 01: Storybook the Core Investigation Summary

**The ordinary Acme #4521 transaction excerpt is reviewable through production Storybook components, and its preview fills the available width at 767–769px without changing the live shell.**

## Performance

- **Duration:** about 74 minutes
- **Started:** 2026-11-15T18:48:00Z (task-owned environment preparation)
- **Completed:** 2026-11-15T20:02:55Z
- **Tasks:** 2
- **Files modified:** 7 plan files (6 source files and the validation record); GSD state, roadmap and requirement tracking were updated separately

## Accomplishments

- Added a deterministic ordinary Acme #4521 fixture projection and one static PhoenixStorybook :page composed from the shared production renderers. The page keeps the exact metadata, two selected changes, three fields, redaction value and static-proof limits.
- Added rendered contracts for both wrapper themes, exact output, safety boundaries and inventory links; linked the story from the existing Storybook resource and Transaction route entries.
- Measured the served preview before changing CSS. At 768px, the two-column live shell grid gave the Storybook wrapper a 488px content area but placed its direct child in a 240px track. A preview-only one-column rule corrected that mismatch; final direct-child widths matched available content at 767/768/769px (735/488/489px).
- Kept the complete journey, mounted behavior, general responsive/accessibility acceptance and four width backstops with Phase 256.

## Task Commits

1. **Task 1: Render the complete ordinary Transaction excerpt** — 8970466c (test), 0fd33d60 (feat)
2. **Task 2: Measure and correct the Storybook breakpoint preview** — a1a8df79 (fix)

**Plan metadata:** final documentation/state commit follows this summary.

## Files Created/Modified

- examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/fixtures.ex — stable ordinary Acme #4521 projection without generated IDs or private note content.
- examples/threadline_phoenix/storybook/patterns/acme_4521_transaction.story.exs — static production-component story with exact approved copy and inventory proof references.
- examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs — deterministic, rendered, safety and inventory-link contracts.
- examples/threadline_phoenix/e2e/support/operator-journey-inventory.json — source references from the existing Storybook resource and Transaction route.
- examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts — one selected desktop-Chromium measurement at 767/768/769px, retaining JSON before width assertions.
- lib/threadline/operator_surface/style/09_responsive.css — a one-column rule scoped to the static Storybook preview wrapper and its direct content child.
- .planning/phases/255-storybook-the-core-investigation/255-VALIDATION.md — executed check statuses, geometry receipts, runner setup outcomes and the numeric precommit partition.

## Decisions Made

- Kept the approved content as one static excerpt; it does not claim route, authorization, database, clipboard, focus, mutation or human-comprehension behavior.
- Changed only the preview wrapper's tablet grid after the captured baseline proved that the inherited shell reserved an unused sidebar track.
- Used a numeric MIX_TEST_PARTITION=255 for nested precommit. The prescribed named partition created a database name rejected by the existing Incident Replay safety regex; the corrected full suite passed.

## Verification

- Root mix verify.format passed after the source changes; the successful nested mix precommit also ran formatting on the committed final source.
- Focused Storybook ExUnit passed 14 tests before Task 2 commit and was included in the final 152-test precommit run.
- The inventory jq -e assertion passed. Direct Playwright --list selected exactly one case before baseline and after the CSS correction.
- Selected geometry baseline: 767px 735/735px, 768px 488/240px, 769px 489/241px (root content/direct child). Final-source check: 767px 735/735px, 768px 488/488px, 769px 489/489px; one test passed with retries disabled.
- Nested example mix precommit, using the task-owned PostgreSQL 15.17 instance and numeric partition 255, completed with exit 0: 152 tests, 0 failures. Its earlier named-partition attempt produced 4 Incident Replay child-command failures because the current disposable-database guard allows only threadline_phoenix_test or a numeric suffix. The initial receipt is preserved. Transient Postgrex/cleanup errors at test startup occur before test_helper.exs creates and migrates the partition database; that helper then restarts :threadline so cleanup reconnects to the migrated schema. The corrected complete suite passed, leaving no residual failure.
- All browser runner invocations, including setup failures before Playwright, are documented in 255-VALIDATION.md; logs and geometry JSON remain in ignored examples/threadline_phoenix/tmp/phase-255/. The default Playwright failure screenshot/trace was generated automatically for the intentionally failing baseline; no manual capture, real zoom, native clipboard, foreground interaction, full/default browser lane or hosted dispatch was used.
- PostgreSQL was stopped after verification, and workflow.use_worktrees is restored to true. Package manifests and locks are unchanged.

## Deviations from Plan

### Corrected the nested precommit partition precondition

The plan's initial validation command used MIX_TEST_PARTITION=threadline255, but that value makes the safety-checked database name threadline_phoenix_testthreadline255; four Incident Replay smoke subprocesses correctly reject it. Updated only the validation command to use unique numeric partition 255, then ran the full nested precommit once with that accepted name. It passed all 152 tests. No unrelated safety code was changed.

### Browser setup receipts

Four early runner invocations did not reach Playwright: process inspection was first denied by the sandbox; an in-repository temporary directory caused one Node path-containment unit test to fail; another invocation again lacked escalation; and an escalated attempt carried an unsupported screenshot option. Each failure and its resolution is retained in the ignored proof directory and recorded in the validation file. The exact one-case baseline and final-source run then completed, yielding the geometry evidence above.

## Issues Encountered

- The baseline exposed the conditional layout defect at 768px, and the final selected check passed after the wrapper-only correction.
- The first nested precommit invocation used an incompatible named database partition and failed four unrelated smoke subprocesses. The approved numeric partition corrected that environment precondition; the final run passed. No remaining test failure is known.
- The state progress recalculation skipped this repository's bespoke progress block. STATE.md was hand-checked and reconciled to Phase 255 plan 1/1 ready for verification, with Phase 256 left not started.

## User Setup Required

None.

## Next Phase Readiness

The selected static story, focused contracts, inventory references and breakpoint proof are ready for the parent's bounded source/security and story-purpose/hierarchy/vocabulary/density review. Phase 256 still owns the mounted investigation journey, keyboard/accessibility and comprehensive responsive/visual evidence. No local app or PostgreSQL service remains running.

## Self-Check: PASSED

All six plan source files, the updated validation record and this summary exist. The Task 1 red, Task 1 implementation and Task 2 commits are ancestors of HEAD.

---
Phase: 255-storybook-the-core-investigation
Completed: 2026-11-15
