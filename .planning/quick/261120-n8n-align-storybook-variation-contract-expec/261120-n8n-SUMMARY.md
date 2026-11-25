---
phase: quick-261120-n8n
plan: 01
subsystem: testing
tags: [phoenix_storybook, exunit, phoenix]
requires:
  - phase: 265
    provides: Existing ordered Storybook variation implementations
provides:
  - Pager and Empty State expected-ID lists aligned with their existing stories
affects: [Phase 266 tracer, Storybook contract test owner]
tech-stack:
  added: []
  patterns: [explicit ordered Storybook variation contracts]
key-files:
  created:
    - .planning/quick/261120-n8n-align-storybook-variation-contract-expec/261120-n8n-SUMMARY.md
  modified:
    - examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs
key-decisions:
  - "Keep the authorized change limited to the two expected-ID lists and leave existing story implementations untouched."
  - "Halt completion when the full owner exposes additional mismatches outside the authorized scope."
requirements-completed: []
coverage:
  - id: D1
    description: "Pager and Empty State expected variation IDs match their existing story implementations."
    verification:
      - kind: integration
        ref: "examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs#StorybookStoriesTest"
        status: fail
    human_judgment: false
duration: 8m
completed: 2026-11-20
status: halted
commits: 1
plan_head_before: 253142f7c2d5d7a15ececaee6b902c6540faf8d1
plan_head_after: 85bfc44d02e55e2b9fa40eafd6d13d0770a073ed
audit_acknowledged:
  milestone: v1.54
  at: 2026-11-22
  status: halted
---

# Quick 261120-n8n Plan 01: Storybook Variation Contract Summary

**The Pager and Empty State contracts now expect their existing variations; the Storybook owner stops on two additional stale expectation lists.**

## Performance

- **Duration:** 8 minutes
- **Started:** 2026-11-20T21:54:25Z
- **Completed:** 2026-11-20T22:02:26Z
- **Tasks:** 1 attempted; acceptance halted at the owner gate
- **Source files modified:** 1

## Accomplishments

- Added `actor_single_page` to the Pager expected IDs, in the order declared by the story. Its assertion passed in the owner run.
- Added `visible_scope` and `outside_window` to the Empty State expected IDs, in the order declared by the story. Its assertion passed in the owner run.
- Compared the edited test file to its pre-task byte snapshot: exactly those two literals changed. Both story implementation files remained byte-identical.

## Task Commits

1. **Task 1: Align the two explicit variation lists** - `85bfc44d` (`test`)

## Verification

- Targeted `mix format --check-formatted test/threadline_phoenix_web/storybook_stories_test.exs`: passed.
- Full Storybook owner command, run once from `examples/threadline_phoenix` with the prepared isolated Hex, dependency, build, and PostgreSQL 5433 environment:

  ```sh
  HEX_HOME="$TMPDIR/threadline-v154-hex" MIX_DEPS_PATH="$TMPDIR/threadline-v154-example-deps" MIX_BUILD_PATH="$TMPDIR/threadline-v154-example-build" DB_HOST=127.0.0.1 DB_PORT=5433 mix test test/threadline_phoenix_web/storybook_stories_test.exs
  ```

  Result: exit status 2; 43 tests, 2 failures. The corrected Pager and Empty State assertions passed before later entries in their owner loops failed.
- Remaining failures are outside the authorized edits:
  - `SegmentedControlStory` expects `[default, alternate_selected, long_labels, actor_history_window]`; its implementation also has `actor_history_window_max`.
  - `ErrorStateStory` expects `[generic_error, long_error]`; its implementation also has `invalid_actor_reference`.
- The run used Elixir 1.17.3 on OTP 27 and PostgreSQL 16.14 through port 5433. No package installation, lockfile change, Storybook preview launch, browser launch, or port 5432 probe occurred. The Elixir 1.15 floor and the existing nonblocking `idna` advisory remain unchanged.

## Deviations from Plan

No scope changes were made. The plan is halted because the required full Storybook owner still fails on the two additional pre-existing variation mismatches above. No retry was made, and no other expectations or story implementations were changed.

## Known Blockers

- The owner gate remains red on the two additional variation contracts. The parent must decide their next handling; this quick task does not modify them, clear the Phase 266 tracer blocker, or update STATE.md/WINDOWS.md.

## Self-Check: PASSED
