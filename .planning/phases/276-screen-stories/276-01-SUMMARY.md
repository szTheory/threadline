---
phase: 276-screen-stories
plan: 01
subsystem: ui
tags: [phoenix-liveview, operator-surface, copy, redaction, phoenix-storybook, exunit]
requires:
  - phase: 275-pattern-and-area-stories
    provides: area states test that holds the words of each story state
provides:
  - "Actor activity shows an unavailable state with Retry when a read fails"
  - "Corrected words and states for the 276-CONTEXT D-07 defects (a-n)"
  - "CHANGELOG Unreleased entries for upgraders"
affects: [276-02, 276-03, 276-04, storybook-coverage, operator-surface]
actuals:
  tokens: 112000
  basis: touched
  tasks: 2
  commits: 2
commits: 2
plan_head_before: 90d08a7caafedeb18a9e773657c65ae17c7abefd
plan_head_after: 83aac703521864b21e00cf63c473a6dd510f9375
tech-stack:
  added: []
  patterns:
    - "A screen's reads go through one safe_read wrapper that returns {:error, :unavailable}, with a retry event honoured only in that state"
key-files:
  created:
    - .planning/phases/276-screen-stories/deferred-items.md
  modified:
    - lib/threadline/operator_surface/live/actor_live.ex
    - lib/threadline/operator_surface/live/evidence_live.ex
    - lib/threadline/operator_surface/live/export_status_live.ex
    - lib/threadline/operator_surface/live/export_status_live/components.ex
    - lib/threadline/operator_surface/live/retention_history_live.ex
    - lib/threadline/operator_surface/live/retention_history_live/components.ex
    - lib/threadline/operator_surface/live/row_history_component.ex
    - lib/threadline/operator_surface/live/row_history_view.ex
    - lib/threadline/operator_surface/live/timeline_live.ex
    - lib/threadline/operator_surface/live/timeline_live/filters.ex
    - lib/threadline/operator_surface/live/timeline_live/helpers.ex
    - lib/threadline/operator_surface/presentation.ex
    - lib/threadline/operator_surface/unsupported.ex
    - lib/threadline/policy/redaction_presenter.ex
    - guides/operator-surface.md
    - CHANGELOG.md
    - test/fixtures/operator_surface/route-inventory.json
    - test/fixtures/operator_surface/source-surface-checklist.json
key-decisions:
  - "A window change now reads activity presence too, so an empty window reached that way also says when the actor was last active."
  - "Keeping a saved search clears its error only when a delete dialog is open, so a save or correction error stays in Search tools."
  - "The no-history message replaces only the before-the-first-record result, so a deleted or readable snapshot is never hidden."
requirements-completed: []
coverage:
  - id: D1
    description: "A failed actor read shows Actor activity unavailable with Retry instead of crashing (D-07 a)"
    requirement: CAT-04
    verification:
      - kind: integration
        ref: "test/threadline/operator_surface/live/actor_live_test.exs#ActorLiveReadFailureTest"
        status: pass
    human_judgment: false
  - id: D2
    description: "Actor rows say 1 table, and a 30 day empty window no longer says to widen it (D-07 b)"
    requirement: CAT-04
    verification:
      - kind: unit
        ref: "test/threadline/operator_surface/presentation_test.exs"
        status: pass
      - kind: integration
        ref: "test/threadline/operator_surface/live/actor_live_test.exs"
        status: pass
    human_judgment: false
  - id: D3
    description: "An invalid Results link reads Link not recognized, and a result with no reference is titled by its reference (D-07 c, d)"
    requirement: CAT-04
    verification:
      - kind: integration
        ref: "test/threadline/operator_surface/live/evidence_live_test.exs"
        status: pass
    human_judgment: false
  - id: D4
    description: "Audit cleanup and Start a cleanup messages say cleanup and estimate, and name no missing control (D-07 e, f)"
    requirement: CAT-04
    verification:
      - kind: integration
        ref: "test/threadline/operator_surface/live/retention_history_live_test.exs"
        status: pass
      - kind: unit
        ref: "test/threadline/operator_surface/copy_contract_test.exs#Retention source locks the current destructive-flow labels and state copy"
        status: pass
    human_judgment: false
  - id: D5
    description: "Exports says what to do when the user is unknown or lacks access, and shows one context card (D-07 g, h, i)"
    requirement: CAT-04
    verification:
      - kind: integration
        ref: "test/threadline/operator_surface/live/export_status_live_test.exs"
        status: pass
      - kind: integration
        ref: "test/threadline/operator_surface/gating_test.exs"
        status: pass
    human_judgment: false
  - id: D6
    description: "Timeline states the download limit, hides it with exports off, and quotes the unknown table name (D-07 j)"
    requirement: CAT-04
    verification:
      - kind: integration
        ref: "test/threadline/operator_surface/live/timeline_live_test.exs"
        status: pass
      - kind: automated_ui
        ref: "DB_PORT=5433 mix verify.example_browser -g <changed screens> (32 passed)"
        status: pass
    human_judgment: false
  - id: D7
    description: "Keep saved search after a failed delete leaves no error in Search tools (D-07 k)"
    requirement: CAT-04
    verification:
      - kind: integration
        ref: "test/threadline/operator_surface/live/timeline_live_test.exs#TimelineLiveActorBackedTest"
        status: pass
    human_judgment: false
  - id: D8
    description: "Row history reads plainly for a record with no changes and for a table that is not set up (D-07 l, m)"
    requirement: CAT-04
    verification:
      - kind: integration
        ref: "test/threadline/operator_surface/live/row_history_live_test.exs"
        status: pass
      - kind: unit
        ref: "test/threadline/operator_surface/row_history_component_test.exs"
        status: pass
    human_judgment: false
  - id: D9
    description: "A configured redaction table that is not in the database no longer advises a rerun (D-07 n)"
    requirement: CAT-04
    verification:
      - kind: integration
        ref: "test/threadline/policy/redaction_presenter_catalog_test.exs"
        status: pass
      - kind: integration
        ref: "test/threadline/operator_surface/live/policy_redaction_live_test.exs"
        status: pass
    human_judgment: false
  - id: D10
    description: "Area and component stories quote the new words"
    requirement: CAT-04
    verification:
      - kind: integration
        ref: "examples/threadline_phoenix/test/threadline_phoenix_web/storybook_area_states_test.exs"
        status: pass
    human_judgment: false
  - id: D11
    description: "CHANGELOG Unreleased entries tell an upgrader what changed"
    requirement: CAT-04
    verification: []
    human_judgment: true
    rationale: "No test reads the new prose for clarity or completeness; it needs an agent review."
duration: 55min
completed: 2027-01-01
status: complete
---

# Phase 276 Plan 01: Screen defect fixes Summary

**Actor activity now shows a failed read with Retry, and the D-07 screen messages say what happened and what to do, before any screen story records them.**

## Performance

- **Duration:** about 55 min
- **Started:** about 2027-01-01T09:00Z (database start)
- **Completed:** 2027-01-01
- **Tasks:** 2 of 2
- **Files modified:** 40 across the two task commits

## Accomplishments

- A failed actor read shows "Actor activity unavailable" with Retry on open, window change and paging.
- The D-07 b-n messages and states read as the 276-UI-SPEC says. The three direct downloads are the capped path (`ExportController` `@max_rows`), and the queued export has no cap, so the limit sentence needed no addition.
- The Export workflow summary card is gone in all three cases; the Timeline and Results context cards stay.
- Stories, the operator guide, the CHANGELOG and the tests that quoted old words were updated.

## Task Commits

1. **Task 1: Actor activity and Results** - `80c204088` (fix)
2. **Task 2: words and states on seven screens** - `83aac7035` (fix)

## Decisions Made

See `key-decisions` above.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 3 - Blocking] Regenerated the operator inventory**
- **Found during:** Task 2 red run
- **Issue:** Task 1 added the Retry and Open timeline controls, so `operator_evidence_contract_test.exs` failed after `80c204088` until the inventory declared them.
- **Fix:** `mix run scripts/regenerate_operator_inventory.exs`.
- **Committed in:** `83aac7035`. The Task 1 commit on its own has that one red test.

### Assertions changed on purpose

- `redaction_presenter_catalog_test.exs` had a test saying a missing table "keeps the plain hint". D-07 n makes that the defect, so the test now asserts the new hint.
- Two Timeline tests matched the table name in backticks and now match it in quotation marks.

**Total deviations:** 1 auto-fixed.
**Impact on plan:** none beyond the above.

## Issues Encountered

- The first `refute` for the failed actor read matched CSS class names in the page's inline stylesheet; it now checks elements.

## Checks run

- `mix test test/threadline/operator_surface test/threadline/policy`: 2231 tests, 0 failures. Before the fixes, 32 new or updated Task 2 tests failed. Three new tests are guards that passed before as well (a save error stays, exports off, exactly 10,000 matches).
- Doc, changelog and repo-hygiene contract tests outside those folders: 497 tests, 0 failures.
- Example app `mix test`: 321 tests, 0 failures.
- `mix compile --force --warnings-as-errors`, `mix format --check-formatted` (root and example app) and `mix credo --strict`: clean.
- `DB_PORT=5433 mix verify.example_browser -g` for the changed screens: 32 passed (16 tests on two projects).
- The "not shown when exports are turned off" test was checked by removing the guard: it failed, and passed again with the guard restored.

## Not verified

- Nobody has looked at any changed screen or state rendered. No captures were made.
- No browser test opens the new Actor activity unavailable state, at any width or theme.
- The whole browser lane and its screenshot comparisons were not run. No baseline file changed.
- `mix ci.all`, Dialyzer and the full root `mix test` were not run; the phase gate is at the end of 276-04.
- "Audit cleanup isn't running right now" and "The cleanup couldn't start" answer pruner replies the mounted page cannot be made to receive. Only a source assertion holds them.
- That queued exports have no row cap comes from reading the code, not from a test.
- Only the local Elixir and OTP versions were used.

## Known Stubs

None.

## Next Phase Readiness

The screens are ready for their stories in 276-02 to 276-04. Open items are in `deferred-items.md`.

---
*Phase: 276-screen-stories*
*Completed: 2027-01-01*

## Self-Check: PASSED

Both task commits are ancestors of HEAD, the named files exist, and the coverage block classifies without errors (D11 goes to review by design).
