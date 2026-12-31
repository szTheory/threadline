---
phase: 273-consistent-rules-and-a-test-for-missing-stories
plan: 09
subsystem: ui
tags: [liveview, phx-update, disclosures, playwright, dialyzer, storybook]

requires:
  - phase: 273-05
    provides: "Results wording on the screens this plan captured"
  - phase: 273-06
    provides: "The preview-control rule used to judge the story captures"
  - phase: 273-08
    provides: "The story coverage check that runs in the gate"
provides:
  - "Disclosures that stay as the operator left them across coverage polls and the join patch"
  - "A full local gate on the branch, with the pre-existing browser races fixed"
affects: [274, 275, 276]

actuals:
  tokens: 373570
  basis: touched
  tasks: 3
  commits: 17
commits: 17
plan_head_before: 94965de378840c76f28ca85efc923970b8912a01
plan_head_after: 17df7a3a1824bc5ae88635689da3450370437c94

tech-stack:
  added: []
  patterns:
    - "A disclosure whose content never changes under one id takes phx-update=ignore; a changed value gets a new id"
    - "A disclosure the server can change keeps its open state in the LiveView; the details element sends the toggle and its summary asks it to (DisclosureEvents), so no press is dropped"
    - "A form inside such a disclosure is its own component with a literal root, so a toggle leaves it untouched"

key-files:
  created:
    - lib/threadline/operator_surface/disclosure_events.ex
    - lib/threadline/operator_surface/live/timeline_live/disclosures.ex
    - test/threadline/operator_surface/disclosure_patch_test.exs
    - test/threadline/operator_surface/live/disclosure_state_test.exs
  modified:
    - lib/threadline/operator_surface/components/surface_header.ex
    - lib/threadline/operator_surface/ui/display.ex
    - lib/threadline/operator_surface/live/timeline_live.ex
    - lib/threadline/operator_surface/live/timeline_live/filters.ex
    - lib/threadline/operator_surface/live/timeline_live/record_lookup.ex
    - lib/threadline/operator_surface/live/transaction_live.ex
    - lib/threadline/operator_surface/live/policy_redaction_live.ex
    - lib/threadline/health/capture_decision.ex
    - lib/threadline/health/finding_fix.ex
    - examples/threadline_phoenix/e2e/tests/operator.spec.ts
    - examples/threadline_phoenix/e2e/tests/operator-timeline-investigation-flow.spec.ts
    - examples/threadline_phoenix/e2e/tests/operator-accessibility.spec.ts
    - examples/threadline_phoenix/e2e/tests/operator-screenshots.spec.ts
    - examples/threadline_phoenix/e2e/tests/operator-prove-mobile.spec.ts
    - examples/threadline_phoenix/e2e/tests/operator-route-states.spec.ts
    - examples/threadline_phoenix/e2e/tests/operator-earned-flows.spec.ts
    - examples/threadline_phoenix/e2e/tests/operator-motion.spec.ts
    - examples/threadline_phoenix/e2e/tests/operator-features.spec.ts
    - examples/threadline_phoenix/e2e/tests/operator-component-contracts.spec.ts
    - examples/threadline_phoenix/e2e/tests/operator-find-mobile.spec.ts
    - examples/threadline_phoenix/e2e/tests/operator-home-nav-mobile.spec.ts
    - examples/threadline_phoenix/e2e/tests/operator-phase-135-uat.spec.ts
    - examples/threadline_phoenix/e2e/tests/operator-phase-175-uat.spec.ts
    - examples/threadline_phoenix/e2e/tests/operator-phase-178-uat.spec.ts
    - examples/threadline_phoenix/e2e/tests/operator-responsive-mobile-first.spec.ts
    - examples/threadline_phoenix/e2e/tests/operator-transaction-evidence.spec.ts
    - examples/threadline_phoenix/priv/static/assets/storybook.js
    - CHANGELOG.md

key-decisions:
  - "Full-value ids are a hash of scope, label and value; a caller's own id is kept and that element takes patches"
  - "The lookup form is skipped on a toggle by change tracking, not held with phx-change, so D-04 (explicit Apply only) stands"
  - "The details element, not its summary, sends a toggle: LiveView drops a click on an element awaiting its reply while the browser toggles it anyway"
  - "An inert link in a Storybook preview is not marked aria-disabled, so it looks as enabled as the mounted control"

requirements-completed: [SWP-02]

coverage:
  - id: D1
    description: "The phone navigation and full values stay as the operator left them across page patches"
    verification:
      - kind: unit
        ref: "test/threadline/operator_surface/disclosure_patch_test.exs"
        status: pass
      - kind: e2e
        ref: "examples/threadline_phoenix/e2e/tests/operator.spec.ts#phone navigation opened before the view joins stays open"
        status: pass
      - kind: e2e
        ref: "examples/threadline_phoenix/e2e/tests/operator.spec.ts#a full value opened before the view joins stays open"
        status: pass
    human_judgment: false
  - id: D2
    description: "Look up a record, More filters and Redaction rows stay as left across a coverage refresh, and still open by themselves as before"
    verification:
      - kind: integration
        ref: "test/threadline/operator_surface/live/disclosure_state_test.exs"
        status: pass
      - kind: e2e
        ref: "examples/threadline_phoenix/e2e/tests/operator.spec.ts#opened disclosures stay open past a coverage poll"
        status: pass
    human_judgment: false
  - id: D3
    description: "A table picked while Look up a record opens stays picked, and the form still submits"
    verification:
      - kind: e2e
        ref: "examples/threadline_phoenix/e2e/tests/operator.spec.ts#a table picked while Look up a record opens stays picked"
        status: pass
    human_judgment: false
  - id: D7
    description: "A disclosure closed and reopened before the reply arrives ends open"
    verification:
      - kind: e2e
        ref: "examples/threadline_phoenix/e2e/tests/operator.spec.ts#a disclosure reopened before the reply arrives stays open"
        status: pass
    human_judgment: false
  - id: D4
    description: "An inert link in a screen preview looks enabled and goes nowhere"
    requirement: "SWP-02"
    verification:
      - kind: e2e
        ref: "examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts#an inert link in a screen preview looks enabled and goes nowhere"
        status: pass
    human_judgment: false
  - id: D5
    description: "Changed screens and stories captured at 1440x900 and 390x844 in light and dark and inspected; no preview says Evidence"
    requirement: "SWP-02"
    verification:
      - kind: manual_procedural
        ref: "agent review of captures kept outside the repository"
        status: pass
    human_judgment: false
  - id: D6
    description: "The full local gate runs to the end on the final commit"
    verification:
      - kind: other
        ref: "DB_PORT=5433 mix ci.all"
        status: pass
    human_judgment: false

duration: 403min
completed: 2026-12-31
status: complete
---

# Phase 273 Plan 09: Disclosures stay open, and the phase closes Summary

**Operator-opened disclosures now survive the 30-second coverage poll and the join patch, and the branch passes the full local gate after fixing defects the gate and browser lane exposed.**

## Performance

- **Duration:** 403 minutes of active work, much of it full test runs
- **Tasks:** 3
- **Commits:** 17
- **Completed:** 2026-12-31

## Accomplishments

- Phone navigation and full values ignore patches under stable ids.
- Look up a record, More filters and Redaction rows are held by the LiveView.
- One browser test opens four disclosures and waits past a real poll. It failed without the fix on the first three; the full value is on a streamed list, so a separate pre-join test shows that one.
- Every browser failure 273-07 recorded is explained, as are those later full runs turned up. Two that did not reproduce are recorded as open.
- 57 page loads in 14 browser specs now wait for the join before the page is used.

## Task Commits

1. **Before Task 1: browser races** - `a8e65d8d1` (test)
2. **Task 1: unchanging disclosures ignore the patch** - `69a97b223` (feat)
3. **Task 2: the LiveView holds the state** - `6c11a6068` (feat)
4. **Task 3: browser proof** - `44f85ef96` (test)
5. **Fixes found while closing** - `380bf8dc2`, `cb790a2b6`, `b4b7de693`, `3779ecbe6`, `6fbc52b01`, `b44e56d34`, `49c181455`, `706a10003`, `da9c74757`, `26e3be42e`, `9f297e5e2`, `369b7bf8a`, `17df7a3a1`

## Browser failures

| Test | On origin/main | Cause | Outcome |
|---|---|---|---|
| keeps export and retention journeys readable | fails, both projects | product defect: the join patch closed a phone menu opened before it | fixed in `69a97b223`; test unchanged |
| admin investigation and governance surfaces; ticket_replies row history; accessibility-tree evidence | 4 of 24 runs | test clicked before the view joined | `a8e65d8d1`; 48 of 48 repeats |
| retention dense state keeps context | 5 of 15 runs | join replaced the row being measured | `706a10003`; 30 of 30 repeats |
| Phase251 retained-context recovery | fails in the latest origin/main CI run | already fixed earlier on this branch (`2ac8fc601`) | no change here |
| restores URL-backed filters | not affected; the defect came with Task 2 | product defect: the lookup's open reply undid a picked table | `49c181455`, `da9c74757` |
| keeps keyboard-only filters and route transitions | not affected; the defect came with Task 2 | product defect: a quick second press was dropped | `26e3be42e` |
| binds full-value copy metadata and export anchors | fails with a slow join | test tabbed to a button still disabled until the view joined | `9f297e5e2` |
| copy button copies the full visible reference | reproduces: the join removes the toast | test clicked before the view joined | `17df7a3a1` |
| stress toast motion collapses | reproduces: the closed toast comes back | test clicked before the view joined | `17df7a3a1` |
| Retention confirmation focus and cancel | not reproduced | unknown | failed once, passed on retry, then 50 repeats; in deferred-items.md |
| drawer preview clipboard feedback | not reproduced | unknown | failed once, then 3 of 3 per project; in deferred-items.md |

## Verification

`DB_PORT=5433 mix ci.all` on `17df7a3a1` exited 0:

- Root suite: 4869 tests and 32 properties, 0 failures, 3 excluded.
- Example app: 235 tests, 0 failures. Dialyzer: 0 errors. Retention slice: 17 tests, 0 failures.
- Browser lane: 1025 passed, 71 skipped, 0 failed, 0 flaky.

The image comparisons are outside that lane. Run alone, exactly eight fail: dense Timeline, row-history drawer, Exports readiness and Retention safety on both projects. These are the known eight. No baseline was added or changed. No rerun was needed for a load timeout.

Races were reproduced with a held or slowed join, on this branch and on an `origin/main` copy: the export button (same failure on both), the copy toast (removed by the join on both) and the stress toast (reappears on both).

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] A full value dropped its caller's id**
- **Found during:** Task 3, by the Storybook Full Value spec.
- **Fix:** A caller's id is kept and that element takes patches. **Commit:** `380bf8dc2`

**2. [Rule 1 - Bug] Inert preview links were unreadable**
- **Found during:** the capture review. The primary "Download export" preview drew white text on a washed-out fill. The script is the same on origin/main.
- **Fix:** Dropped the `aria-disabled` mark in the example's `storybook.js`. **Commit:** `cb790a2b6`

**3. [Rule 3 - Blocking] New test files had no partition weight**
- **Fix:** Added to all three inventories as uncalibrated local estimates. **Commit:** `b4b7de693`

**4. [Rule 3 - Blocking] Dialyzer reported 11 errors from Phases 272 and 273**
- **Issue:** `CaptureDecision.reasons/2` declared a two-key map while its caller passes the whole entry; `regenerate_fix/3` used `||` over a nil-or-string value. Plans 273-01 to 273-08 did not run Dialyzer.
- **Fix:** Widened one spec and wrote one `case`. No behavior change. **Commit:** `3779ecbe6`

**5. [Rule 1 - Bug] Task 2 put space around two summary labels**
- **Issue:** Three specs match More filters with an anchored expression and could not find it.
- **Fix:** Label written tight against its tags, with a library test. **Commit:** `6fbc52b01`

**6. [Rule 1 - Bug] Task 2 lost a picked table when the lookup opened**
- **Issue:** The new open event's reply patched the lookup form and put the empty select back. Reproduced with LiveView's latency simulator. More filters and the coverage poll were probed and do not reset values.
- **Fix:** The form is its own component with a literal `<form>` root, so a patch that only opens or closes the disclosure skips it. **Commits:** `49c181455`, `da9c74757`
- **Tried and dropped:** a `phx-change` (the D-04 contract forbids it on the Timeline), then `phx-update="ignore"` (`49c181455`), which also dropped the server's echo after a failed submit and failed the Start page test. No test was changed to get past either.

**7. [Rule 1 - Bug] Task 2 dropped a quick second press**
- **Found during:** the first full gate, which passed with this test flaky on its first attempt.
- **Issue:** LiveView ignores a click on an element still waiting for its reply, but the browser toggles the disclosure anyway, so closing and reopening quickly ended closed. All three server-held disclosures did it.
- **Fix:** New `DisclosureEvents`: the `<details>` sends the event and the summary only asks it to. A browser test under latency failed on all three before the change. **Commit:** `26e3be42e`
- **Expectations updated:** the `timeline.filters` receipt, three inventory entries, and the plan's own tests, which now follow the summary to the element that sends.

**8. [Rule 3 - Blocking] A temp directory left by an earlier run failed a contract test**
- **Fix:** Temp names now include the time. **Commit:** `b44e56d34`

### Other differences

- **Captures:** the checklist's `impeccable shot` cannot sign in and the plan limits the browser to the mix task, so a temporary spec took them and was deleted.
- **Redaction deep link:** the plan names one. The mounted page has none; only the story attribute `open_policy_details` opens rows from outside, and it still does.
- **Updated expectations:** render receipts `row_history.shell` and `timeline.filters` were re-pinned after confirming the new markup was the only cause. The Timeline browse contract now asserts `open={@open?}` and the expression behind it.

## Issues Encountered

- A first capture run hung on a wrong join selector. I stopped my own process.
- I stopped three of my own gate runs early once their failures were known (missing weights; anchored matcher; Start page lookup).
- A retried test hides a real defect. The lane that exposed deviation 6 and the gate that exposed deviation 7 both exited 0 with flaky tests. Each flaky test was traced, and the gate was run again.
- I started the whole root suite by mistake while picking a few test files, and stopped that process.

## Known limits

- A server-held disclosure clicked before the view joins is still closed by the join patch. So is a copy toast, and a toast closed before the join comes back; both also happen on origin/main.
- The Coverage fix row, which this plan did not change, still drops a quick second press; in deferred-items.md.
- Hosted CI has not run: the branch is not pushed.
- Items found in the review and left alone are in deferred-items.md: literal backticks in the Redaction hint, two Exports cards saying the same thing, and a result titled with its status.

## Known Stubs

None.

## User Setup Required

None.

## Self-Check: PASSED

The four created files and all 17 commits exist, and the coverage block classifies with no errors.
