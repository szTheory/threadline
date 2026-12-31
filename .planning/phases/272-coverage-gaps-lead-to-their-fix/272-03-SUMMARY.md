---
phase: 272-coverage-gaps-lead-to-their-fix
plan: 03
subsystem: ui
tags: [phoenix-storybook, playwright, liveview, coverage, browser-specs]
status: complete

requires:
  - phase: 272-01
    provides: Remediation rows, Health.FixCommand, Check again
  - phase: 272-02
    provides: Not covered fixes, warnings, page-held disclosures, announcement
provides:
  - 16 Coverage screen stories and one walkthrough, rendering the mounted page body
  - Browser proof of copy, apply, Check again and a fix that stays open through a poll
affects: [coverage, storybook, browser-specs, timeline, surface-header]

actuals:
  tokens: 34700
  tasks: 3
  commits: 6

commits: 6
plan_head_before: 97b797e186ab1bd73688391f778ff3b326302d5c
plan_head_after: 8f7341a9483934a4bbda9177947e45b103cbf088

tech-stack:
  added: []
  patterns:
    - "CoverageLive.Page is the one page body for the mounted view and the Storybook preview"
    - "Storybook snapshots are built with Verdict.build and the inspection's own finding constructors"
    - "A browser spec waits for the LiveView to connect before it clicks, fills or submits"

key-files:
  created:
    - lib/threadline/operator_surface/live/coverage_live/page.ex
    - examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/coverage_preview.ex
    - examples/threadline_phoenix/storybook/screens/coverage/
    - examples/threadline_phoenix/storybook/user_flows/coverage_fix.story.exs
  modified:
    - lib/threadline/health/trigger_findings.ex
    - lib/threadline/operator_surface/live/coverage_live.ex
    - examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/fixtures.ex
    - examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/wrapper.ex
    - examples/threadline_phoenix/storybook/sections/coverage_table.story.exs
    - examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs
    - examples/threadline_phoenix/e2e/tests/operator-coverage-readiness.spec.ts

key-decisions:
  - "One Storybook story per Coverage situation, as D-18 and the UI-SPEC ask, not one state page per screen"
  - "The poll closing native disclosures elsewhere is recorded as a deferred product defect, not fixed here"

requirements-completed: [COV-05, COV-06]

coverage:
  - id: D1
    description: "Screens, Coverage shows the 16 situations, each rendering the page body the mounted view renders"
    requirement: "COV-05"
    verification:
      - kind: integration
        ref: "examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs"
        status: pass
      - kind: automated_ui
        ref: "examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts Coverage catalog entries"
        status: pass
    human_judgment: false
  - id: D2
    description: "One walkthrough goes from the verdict through the fix to Check again with identical rows"
    requirement: "COV-06"
    verification:
      - kind: integration
        ref: "storybook_stories_test.exs#the Coverage walkthrough goes from the verdict through the fix to Check again"
        status: pass
    human_judgment: false
  - id: D3
    description: "In a browser, the copied SQL turns capture back on and Check again shows Ready"
    requirement: "COV-06"
    verification:
      - kind: e2e
        ref: "operator-coverage-readiness.spec.ts#the copied SQL turns capture back on, and Check again shows Ready"
        status: pass
    human_judgment: false
  - id: D4
    description: "A fix opened by keyboard stays open through Check again and a poll"
    requirement: "COV-06"
    verification:
      - kind: e2e
        ref: "operator-coverage-readiness.spec.ts#a fix opened by keyboard stays open through Check again and a poll"
        status: pass
    human_judgment: false
  - id: D5
    description: "Fix rows, the warning and the walkthrough fit and read correctly at 1440 and 390 wide in both themes"
    requirement: "COV-05"
    verification:
      - kind: automated_ui
        ref: "operator-storybook.spec.ts catalog overflow checks at 320, 375 and 1280"
        status: pass
      - kind: manual_procedural
        ref: "captures at 1440x900 and 390x844, both themes, inspected by the executor"
        status: pass
    human_judgment: false
  - id: D6
    description: "mix ci.all exits 0"
    verification:
      - kind: integration
        ref: "DB_PORT=5433 mix ci.all"
        status: fail
    human_judgment: true
    rationale: "No single run exited 0 on this machine under outside load. Every failing test passed alone or fails the same way on the phase base, but a clean machine or CI still has to show the green exit."

duration: not measured (two sessions)
completed: 2026-12-30
---

# Phase 272 Plan 03: Coverage in Storybook and the browser Summary

Every Coverage situation and the fix walkthrough now render the real page body in Storybook, and the browser proves that the copied SQL turns capture back on.

**Open before landing:** `mix ci.all` has not exited 0 in one run. See Gate results.

## Task Commits

| Task | Commit | What |
|------|--------|------|
| 1 | db6fc3936 | feat: 16 Coverage stories, the walkthrough, shared page body |
| 2 | 0072238c7 | test: the fix loop in the browser, specs updated for the new page |
| 2 | dc9c605cb | test: Exports focus and row-history drawer specs wait for the connection |
| 3 | 9a8f319a5 | fix: a type spec Dialyzer reports as too wide |
| 3 | 6db8e7279 | test: Timeline route handoff spec waits for the connection |
| 3 | 8f7341a94 | test: reconnect-banner and record-lookup specs wait for the connection |

## Gate results

Port 5433. Load average on the 18-core machine ran from 30 to 160 because of other programs.

**`mix ci.all` run 1, at 9a8f319a5: exit 1, in the browser step only.**

| Stage | Result |
|-------|--------|
| format, credo, deps audit, repo hygiene, compile, xref, no-optional, bench compile | pass |
| root tests | 32 properties, 3654 tests, 0 failures, 3 excluded |
| `verify.threadline` | pass |
| example app tests | 201 tests, 0 failures |
| Dialyzer | 0 errors; slice 17 tests, 0 failures, 16 excluded |
| browser support unit tests | 41 of 41 |
| browser step (aborts at 5 failures) | 401 passed, 5 failed, 3 flaky, 6 skipped, 519 not run |

**`mix ci.all` run 2, at 8f7341a94: stopped by the executor** during the root tests, after 60 s timeouts in 11 files. Those 11 files then passed alone: 169 tests, 0 failures. No timeout or test was changed.

**Browser step without the 5-failure abort** (`CI=true`, desktop and phone, at 6db8e7279): 854 passed, 6 failed, 5 flaky (passed on retry), 69 skipped, 57.5 min. All 12 Coverage specs passed on both projects.

| Failed spec | Projects | What it was |
|-------------|----------|-------------|
| `operator-component-contracts:405` | desktop, phone | Race with page connect. Fails the same way on phase base 086728600. Fixed in 8f7341a94; passes on both |
| `operator-motion:374` | phone | Same race. Passed alone; hardened in 8f7341a94 |
| `operator-prove-mobile:83` | phone | Load. Failed once alone, then passed 5 of 5; passes on the base |
| `operator-screenshots:90` | phone | Load. Passed alone |
| `operator.spec:62` | phone | Load. Passed alone |

Flaky in that run: `operator-earned-flows:1074` and `:1302`, `operator.spec:62` (desktop), `operator-accessibility:539` and `operator-motion:473` (phone).

**Parts the CI step skips** (without `CI`): route capture passed 1 of 1. The image comparisons fail 8 of 8 here and 8 of 8 on the phase base. The Exports and Timeline images are byte-identical to the base ones; the Retention and row-history images differ only in live times and record ids. No baseline was touched.

**After the last commit:** contract tests that read the browser specs 127 of 127, browser support unit tests 41 of 41, format clean, operator inventory unchanged.

## Links

Start the example app (`mix phx.server` in `examples/threadline_phoenix`, pointed at a database); it listens on port 4740.

- http://localhost:4740/dev/storybook/user_flows/coverage_fix
- http://localhost:4740/dev/storybook/screens/coverage/all_recorded
- http://localhost:4740/dev/storybook/screens/coverage/with_warning
- http://localhost:4740/dev/storybook/screens/coverage/not_recorded
- http://localhost:4740/dev/storybook/screens/coverage/no_primary_key
- http://localhost:4740/dev/storybook/screens/coverage/partitioned_not_recorded
- http://localhost:4740/dev/storybook/screens/coverage/partition_needs_fix
- http://localhost:4740/dev/storybook/screens/coverage/capture_off
- http://localhost:4740/dev/storybook/screens/coverage/recorded_twice
- http://localhost:4740/dev/storybook/screens/coverage/key_changed
- http://localhost:4740/dev/storybook/screens/coverage/shared_capture
- http://localhost:4740/dev/storybook/screens/coverage/long_names
- http://localhost:4740/dev/storybook/screens/coverage/couldnt_check
- http://localhost:4740/dev/storybook/screens/coverage/earlier_results
- http://localhost:4740/dev/storybook/screens/coverage/no_tables
- http://localhost:4740/dev/storybook/screens/coverage/schema_not_found
- http://localhost:4740/dev/storybook/screens/coverage/not_enabled
- http://localhost:4740/dev/storybook/sections/coverage_table
- http://localhost:4740/dev/storybook/sections/coverage_verdict
- http://localhost:4740/dev/storybook/components/page/page_header

## Changed operator strings in phase 272

This plan changed no string on the mounted page. From plans 01 and 02:

- `Refresh coverage` is now `Check again`; while it runs, `Checking…`.
- Columns are `TABLE`, `STATUS`, `DETAILS`.
- Next step when not Ready: `Apply each fix outside Threadline, then select Check again.`
- Not covered: `No capture, so changes aren't recorded.`, with `Add capture`.
- Warnings: a `Warning` chip, `Optional fix`, and `N table(s) has/have a warning. It does/They do not block Ready.`
- Copy controls: `Copy SQL for schema.table`, `Copy command for schema.table`.
- Partitioned table: `Changes are listed under each partition.`
- Causes, preconditions and follow-ups: the table in `272-CONTEXT.md` and the lists in `272-01-SUMMARY.md` and `272-02-SUMMARY.md`.

New in Storybook: the walkthrough `Fix a table that isn't recorded` and the 16 story names in `screens/coverage/_.index.exs`.

## Review checklist

Format, credo, deps audit and the checklist's test files passed in run 1. Copy, vocabulary, page-level states, one scenario per flow and ordinary data hold.

Two departures:

- One story per situation instead of one state page per screen (D-18, matching the other screens).
- Static previews keep inert copy controls and links, as other previews do.

Cosmetic, left as is: in the narrower Storybook frame `Expected gap` wraps inside its chip; long partition names wrap inside the TABLE column; long SQL identifiers wrap mid-word at 390 px (the copied text is unaffected).

## Deviations from Plan

**1. [Rule 1 - Bug in test] Specs acted before the LiveView connected.** The join patch closed a disclosure or the form submitted nothing. Each now waits for `phx-connected` (dc9c605cb, 6db8e7279, 8f7341a94). No assertion was removed for this.

**2. [Rule 3 - Blocking] Existing assertions followed the new markup** (0072238c7). The command is now its own copy control, so `operator-responsive-mobile-first` checks that the control copies the shown text and fits the screen, in place of checking that two elements do not overlap. One evidence digest in `operator-ci-evidence.test.ts` was re-pinned for a renamed test title.

## Issues Encountered

**A coverage poll closes open disclosures elsewhere.** Every 30 s the header poll patches the page and closes native `details` the server renders closed. Confirmed for Timeline "Look up a record" and "More filters" and the phone navigation menu. It predates this phase. Details and fix options: `deferred-items.md`.

## Not verified

- A single green `mix ci.all`, and the browser step after 8f7341a94 as one run.
- The `Checking…` label in a real browser.
- The port 4740 links themselves; captures used the test server.
- Whether the poll also closes redaction rows and full-value disclosures.
- The light-theme lane (`mix verify.example_browser_light`), which the plan did not ask for.

## Known Stubs

None.

## Self-Check: PASSED

The six commits are ancestors of HEAD, the created files exist, and the coverage block classifies with no errors. D6 is left for a person or CI: `mix ci.all` has not exited 0.
