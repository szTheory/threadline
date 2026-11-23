---
phase: 266-understand-and-inspect-redaction-policy
plan: "04"
subsystem: ui
tags: [phoenix-liveview, phoenixstorybook, redaction, operator-language, ux]

requires:
  - phase: 266-03
    provides: Native Redaction screens and task guide connected to the canonical journey inventory
provides:
  - Redaction result copy and recovery aligned with the operator's decision and actual comparison scope
  - Storybook-only copy removed from product output and the Redaction select caret refined
  - Durable first-time comprehension and cross-catalog language/JTBD curation guidance
affects: [phase-266-verification, v1.54-closeout, operator-ui-backlog]

tech-stack:
  added: []
  patterns: [first-time operator review against canonical route/job/state/fixture/proof inventory]

key-files:
  created:
    - .planning/conventions/operator-language-and-journey-curation.md
    - .planning/phases/266-understand-and-inspect-redaction-policy/266-MAINTAINER-REVIEW.md
    - GLOSSARY.md
    - examples/threadline_phoenix/storybook/screens/redaction/_.index.exs
    - examples/threadline_phoenix/storybook/screens/redaction/many_tables.story.exs
    - examples/threadline_phoenix/storybook/screens/redaction/rules_differ.story.exs
  modified:
    - lib/threadline/operator_surface/live/policy_redaction_live.ex
    - lib/threadline/operator_surface/style/09_responsive.css
    - test/fixtures/style/operator_surface.css
    - test/fixtures/style/README.md
    - test/threadline/operator_surface/style_byte_lock_test.exs
    - test/threadline/operator_surface/live/policy_redaction_live_test.exs
    - examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/fixtures.ex
    - examples/threadline_phoenix/storybook/user_flows/operator_redaction_inspection.story.exs
    - examples/threadline_phoenix/e2e/support/operator-journey-inventory.json
    - examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs
    - .planning/conventions/operator-language-and-journey-curation.md
    - .planning/phases/266-understand-and-inspect-redaction-policy/266-MAINTAINER-REVIEW.md
    - .planning/phases/266-understand-and-inspect-redaction-policy/266-REVIEW.md
    - .planning/v1.54-MILESTONE-AUDIT.md
    - .planning/STATE.md
    - .planning/ROADMAP.md

key-decisions:
  - "Describe the job as confirming that installed Threadline triggers use the host app's field rules for tables set up for recording in the selected schema."
  - "Keep a global inability to read trigger rules distinct from a per-table inability to compare them; provide supported recovery for missing, differing, and uncomparable rules."
  - "Reconcile user-facing terms, operator jobs, supported actors, and task flows through the existing journey inventory; promote only high-signal, source-supported shared terms to GLOSSARY.md."
  - "At the first Plan 266-04 checkpoint, the latest renderer was served but presentation review remained pending. The maintainer later accepted the Redaction presentation on 2026-11-22; no exact viewport, theme, keyboard, focus, or browser-accessibility result is inferred."

requirements-completed: [RED-01, RED-02, RED-03, RED-04, RED-05]
requirements-pending: []
duration: "not fully measured"
completed: 2026-11-21
status: complete
---

# Phase 266 Plan 04: Redaction Comprehension and Presentation Corrections

Plan 266-04 translated the maintainer's first-use feedback into source changes and
durable review guidance. The current page explains why to compare installed trigger
rules, what configured tables the count covers, when a check runs, what a match means,
and how to recover when inspection finds a missing or differing trigger or cannot
compare its rules. The design remains limited to the existing read-only Redaction job.

## Accomplishments

- Reframed product copy around the host application's field rules and installed
  Threadline triggers, with distinct global-read and per-table-compare failure states.
- Clarified the table denominator and current-rule evidence boundary; preserved the
  separate trigger-coverage job, authorization, policy semantics, no-leak behavior,
  and historical/export limitations.
- Added supported table-specific migration recovery and improved the invalid-schema,
  no-table, and partial-inspection guidance.
- Kept the subordinate recheck and timing guidance on the live page, removed that
  unavailable action and all Storybook-only instructions from fixed screen previews,
  and refined the schema picker with a theme-aware inset caret.
- Updated the task guide and canonical journey entry so visible copy, actions, states,
  actor/access constraints, fixture, and proof references agree.
- Captured the maintainer's high-signal comprehension feedback and the reusable
  cross-catalog curation method in the phase review, project glossary, and planning
  convention. The route/job/state/fixture/proof inventory remains the only catalog.

## Verification

- Focused Storybook drift/partial owner: exit 0, 1 selected, 47 excluded.
- Focused Storybook no-policy/unavailable/invalid-schema owner: exit 0, 1 selected,
  47 excluded. The task-guide owner passed in the preceding selected run; its source
  did not change afterward.
- Root and example `mix format --check-formatted` checks passed for the changed Elixir
  owners; `git diff --check` and `jq empty` on the canonical journey inventory passed.
- The style fixture SHA-256 matches the recorded golden. Its full byte-lock Mix test was
  not run because the shared worktree dependency link does not match the root lock; the
  rendered digest was previously regenerated with the documented CSS assembly order.
- The independent source-level Redaction review passed before the maintainer's final
  screenshot feedback. The small follow-up fixes below were checked by focused tests;
  their visual effect still needs the pending Chrome review.
- Follow-up source changes were checked with three selected Redaction Storybook owners
  (3 selected, 45 excluded, 0 failures) and the operator stylesheet byte-lock test
  (15 tests, 0 failures). The first two bounded Storybook attempts exposed stale test
  expectations for the removed preview action; those assertions now distinguish fixed
  preview output from the still-functional live control. The final selected run passed.
- The server-build-path compile surfaced one unused pattern binding in the unsupported
  trigger-language branch. Renaming it to an underscore binding removed the warning;
  `mix compile --warnings-as-errors` passed. This identifier-only cleanup does not change
  rendered output and did not trigger another preview restart.
- The root dependency directories were synchronized to their existing locked versions
  with `mix deps.get --check-locked`; no lockfile changed. The first Hex cache write to
  the machine-local cache was denied, so the locked packages were fetched using a
  temporary task-local Hex cache. The tracked example-only `idna` advisory remains as
  previously recorded.
- At the Nov 21 plan-completion checkpoint the verifier retained `human_needed` because
  the revised mounted schema-change/recheck behavior lacked a current receipt. The Nov 22
  closeout addendum below records the later accepted presentation and selected receipts;
  it closes RED-05 at that bounded scope while retaining the mounted-owner and
  keyboard/focus limits. Forbidden full mounted, full Storybook, root-suite, and broad
  browser owners were not rerun.

## Live Review Boundary at the First Plan 266-04 Checkpoint (Superseded for Design Review)

The first additional restart loaded the earlier Plan 266-04 source and returned HTTP 200.
After the follow-up changes, the maintainer authorized one more restart. The latest source
was compiled into the running server's build path and loaded by that restart; read-only
requests for the ordinary, drift, and flow stories all return HTTP 200. The fixed screen
stories omit the static-only banner, fourth-wall cue, and disabled refresh control. The
task guide still names “Check again” as an operator recovery step. These HTTP checks
establish served source only. At that checkpoint, Chrome review remained pending because
the browser-control host was unavailable. The maintainer later accepted the presentation
on 2026-11-22; that acceptance closes design review without establishing exact viewport,
theme, keyboard, focus, browser-accessibility, or mounted runtime results.

Startup ran the existing export-cleanup UPDATE against `threadline.threadline_export_jobs`
for running rows older than its cutoff, setting them to failed/Abandoned and updating the
expiry and timestamps. The log did not report the affected-row count. No follow-up database
query or mutation was made. A further restart would repeat that automatic cleanup with an
unknown affected-row count, so the port-4100 process remains running. At this checkpoint
RED-05 and visual UAT remained pending; the later acceptance supersedes the design-review
status, while current mounted interaction evidence remains open.

## Remaining

- The maintainer accepted the Redaction presentation on 2026-11-22; no further design
  iteration was requested. Selected mounted schema/recheck cases and the bounded desktop
  Chromium Redaction case now pass. See the final browser-runner record below for exact
  viewport, theme, keyboard, focus and semantic-accessibility scope; it does not claim
  screenshots, 1440×900, a full accessibility audit, or a full owner/suite pass.
- Carry the multiple-exclusion presenter finding forward as a separate parser
  investigation; do not change it in this phase. Do not start another milestone or
  publish, push, tag, or release.

## Follow-up: static schema presentation and peer navigation

After the authorized restart, the maintainer found that the schema field on the static
Drift story looked interactive but would not open. Static Redaction stories now render the
schema as read-only text; Invalid Schema also lists available schema names as text. The
real mounted selector is unchanged. Compact links to all six screen outcomes appear above
each Redaction story description.

The focused Ordinary and Drift/Partial Storybook cases passed; Invalid Schema passed in a
targeted rerun after its existing test expectations were aligned with the read-only markup.
The changed renderer compiles with warnings treated as errors. Story descriptions reload
from source, but the earlier running process still returned the old inert select because
the loaded Threadline dependency module was not hot-reloaded.

The maintainer later granted standing task-scoped restart authorization with no
per-restart prompts. One restart loaded the current renderer from the authoritative
checkout on port 4100. Read-only HTTP checks returned 200 for all six Redaction screen
stories and confirmed peer links, read-only schema values, and available schema names on
Invalid Schema. Startup logged the existing export-cleanup UPDATE on isolated port 5433;
the affected-row count was not reported and no follow-up query was made. These checks
verify served source only. Live Chrome review was still pending at this checkpoint; the
maintainer later accepted the design review on 2026-11-22 without a new runtime receipt.

## Follow-up: separate redaction review from recording setup

The maintainer recognized that a missing trigger and different installed field rules are
two different jobs with different recovery. The production renderer now keeps missing-trigger
tables out of the Redaction mismatch groups and presents them in a separate recording-setup
handoff to the existing Audit coverage job. Installed-rule differences remain directly
visible in Redaction. This is a focused handoff between existing jobs; it does not add a
route or fold trigger installation into the Redaction flow.

The latest source is served at `127.0.0.1:4100`. Chrome showed both the `Rules differ` and
`Trigger missing` outcomes; the latter explains that new changes will not be recorded and
points to Audit coverage. The changed screen was checked in Storybook light and dark modes,
then returned to light. The updated renderer compiled with warnings as errors, and the
selected mismatch, trigger-missing, and guide Storybook contracts passed. Formatting,
inventory syntax, and `git diff --check` passed. Do not infer a fresh mounted proof of the
updated recovery markup: the mounted owner remains exhausted under its existing run limit.
The maintainer's final rendered review is the remaining boundary before phase closeout.

## Follow-up: LiveView freshness and timestamps — 2026-11-22

The maintainer noted that LiveView uses a WebSocket and suggested the page could refresh
automatically, making a “Last checked” timestamp unnecessary. The timestamp had already
been removed from Redaction states. Source inspection confirms the page fetches on entry,
when the selected schema changes, and when the operator chooses “Check again”; it has no
polling timer or PubSub subscription that refreshes the database comparison in the
background. A connected socket alone does not query PostgreSQL or guarantee fresh results.

Keep the timestamp out because it does not help choose the next action and could imply a
freshness guarantee the page does not provide. Preserve the explicit recheck for operators
who change capture rules or apply a trigger migration while the page is open. The durable
cross-catalog rule is recorded in
[`operator-language-and-journey-curation.md`](../../../conventions/operator-language-and-journey-curation.md).
No product behavior changed for this observation. At this checkpoint, the current-source
browser review remained pending and the active Storybook preview remained available on
port 4100. The later acceptance closes the design review only. A subsequently authorized
narrow mounted window verifies the changed schema/recheck transitions; keyboard/focus
evidence remains open.

## Follow-up: remove the redundant table-list divider — 2026-11-22

The maintainer spotted an extra horizontal rule between the Redaction page introduction
and the “Tables” heading. It came from the page header's bottom border; the list heading
and each table-row divider already provide structure. Removed only the header border and
kept its padding so the intro-to-list spacing and all state content remain unchanged.

The Impeccable layout scan returned no findings after the edit. The source stylesheet was
compiled with warnings as errors, and the stylesheet golden plus both hash pins were
regenerated. The authoritative Storybook restarted on port 4100; its Ordinary route returns
HTTP 200 and the served page-header CSS no longer contains the border. This confirms the
updated source is served, not the browser's rendered appearance. No tests were run. The
maintainer later accepted the Redaction presentation on 2026-11-22. The acceptance does
not establish exact browser layout, theme, keyboard/focus, accessibility, or mounted
interaction results. Startup repeated the existing export-cleanup
UPDATE; its affected-row count was not logged and no follow-up database query was made.

## Closeout verification — 2026-11-22

The maintainer authorized a narrow mounted window for the changed schema and recheck
transitions. Current selected cases verify the immediate schema patch, unavailable/retry
recovery, and the “Check again” click. The first invocation used unsupported Mix
`--grep` syntax and started no tests; the initial selected runs exposed stale copy
assertions. The current-source assertions and LiveView form recovery ID were corrected,
then rechecked with the existing test database on port 5433: lines 313 and 497 passed in
run #93, and line 511 passed separately in run #94. All invocations and outcomes are
recorded in [WINDOWS.md](../../../WINDOWS.md). No full mounted owner, full Storybook owner,
root suite, browser owner, or screenshot run was repeated.

At the post-#94, pre-browser checkpoint, the verifier reported 8/9 must-haves and
`human_needed`. The schema/recheck truth was verified, while RED-05 remained open because
the accepted presentation review and selected server-side tests did not establish exact
viewport/theme or keyboard/focus/browser accessibility behavior. This historical snapshot
was superseded by the accepted presentation and selected #98 browser receipt below; the
final verifier records 9/9 with a retained presentation-acceptance override. The broader
accessibility, viewport and suite limits remain in force.

## Subsequent browser-runner attempts — 2026-11-22

The first authorized invocation (#95) stopped at the E2E inventory identity gate (40/41
support tests passed) before Playwright. Static comparison confirmed only the required
desktop/mobile Redaction title changes, with voting status and reasons unchanged, so the
pinned digest was updated. The next invocation (#96) passed the support suite (41/41),
but Chromium headless shell SIGTRAP'd before page load under the default sandbox. With
the user's renewed bounded-run authorization, #97 launched Chromium and reached the live
page; it exposed a stale `public.posts` test expectation. Test configuration intentionally
uses `mask: []`, so the assertion was corrected to the current no-rules copy without a
product change. The final bounded invocation (#98) passed 41/41 support tests and the one
selected desktop Chromium case. All four invocations and outcomes are recorded in
[WINDOWS.md](../../../WINDOWS.md#95).

The passing case observed dark and light computed color scheme/background; accessible
names for the page heading, theme buttons and refresh; alert role and issue text; 390×844
and 1280×900 viewports without horizontal overflow; Tab reaching the refresh button with
a visible 2px focus outline and 2px offset; and Enter activation. This is a narrow
single-case receipt, not a full accessibility, mounted, Storybook, browser, root-suite,
zoom, clipboard or screenshot pass. It does not establish 1440×900. The app runner
stopped, its isolated database is absent, port 4111 is free, and the ignored export file
retains its original SHA-256. Automatic export-cleanup affected-row count remains unknown;
no query was made against the cleanup table.


## Independent code-review corrections — 2026-11-23

The final scoped code review resolved three findings. For unreadable trigger rows, the
renderer now displays the presenter's curated warning, with a safe generic fallback when
none exists; it does not expose database diagnostics. The Redaction-only unused
`evidence_enabled` input and obsolete schema/related/activity CSS selectors were removed,
while selectors still used by the live schema picker remain. Unused `evidence_enabled`
values were also removed from the two Redaction fixture builders and direct-render test
map. The mounted test checks the warning copy and current HTML escaping, and keeps the
Coverage link assertion in the separate missing-trigger scenario.

Runs #99–103 exposed stale or mis-scoped assertions as recorded in
[WINDOWS.md](../../../WINDOWS.md); they did not establish product regressions. Run #104 then
passed the selected mounted Redaction case and four CSS byte-lock checks (5 selected, 30
excluded), after `git diff --check`, inventory JSON parsing, focused formatting and
DB_PORT=5433 preflight. The final fixture-only dead-field cleanup was checked with source
search, formatting and `git diff --check`; it added no runtime receipt. No browser, full
mounted, full Storybook, root-suite, screenshot, zoom, clipboard or broad accessibility
check was repeated.
