---
phase: 276
name: Screen Stories
status: ready-for-planning
gathered: 2027-01-01
mode: autonomous
requirements: [CAT-04]
---

# Phase 276 Context

## Goal

A maintainer can review every operator screen in each situation an operator can meet (ROADMAP
Phase 276, criteria 1-4).

## Starting point (read from the code on 2027-01-01)

- `storybook_coverage_manifest.ex` has three `pending(276)` screens: Row history under a
  transaction, Row history, and Actor history.
- `StorybookCoverage` sees that a screen folder holds a story, not which situations it shows.
- Screen stories rebuild page markup by hand, and some draw what no screen draws:
  - Transaction stories title the page with the ticket; the mounted page says "Transaction", and
    has an actor link, request and table facts the stories leave out.
  - `transaction_unavailable` omits the page header the mounted page keeps.
  - Timeline stories with `filters={%{}}` print "Last 24 hours (default)", which the mounted page
    never prints (it redirects to a from/to address first). All Timeline stories are support-scoped.
  - `exports/no_access` prints an "Exports" header above the unavailable view; the mounted page
    draws the view alone.
- Whole situations have no screen story: transaction not found, deletion recorded, export
  details, Exports opened from Timeline or Results, Results list, records to delete on Start a
  cleanup, Redaction not turned on, and more (matrix below).
- `ActorLive` has no failed-read state, so a failed read crashes the page.

<domain>
## Boundary

Screen stories and their fixtures, one test that holds the situations, the product defects listed
below, and the component extraction in hidden modules needed so a story draws the page the screen
draws. No new public API, route, config key or dependency. No visual redesign. Walkthroughs are
Phase 277.
</domain>

<decisions>
## Implementation Decisions

Autonomous run: these are our recommendations, taken without confirmation.

### A screen story draws the mounted page

- **D-01:** A screen story renders the page below the app header through the same function
  component the LiveView's `render/1` calls. It passes assigns; it does not retype page markup.
  Existing: `CoverageLive.Page.body`, `EvidenceLive.presentation`,
  `PolicyRedactionLive.inspection`, `Components.retention_page`, `Components.start_cleanup_page`.
  New, `@doc false`, with `static_preview`: `TransactionLive.page`, `ActorLive.page`,
  `RowHistoryLive.header`, `ExportStatusLive.page`, and `RetentionHistoryLive.Components.prune_modal`
  (moved from the LiveView). The mounted DOM stays as it is apart from the D-07 changes.
- **D-02:** Timeline is not extracted. Its parts are already public, and stream handling is the
  risk in moving it. The preview calls `Filters.results_feedback`, the change list, the pager and
  `results_empty` under the conditions `TimelineLive.render/1` uses, always passes a from/to
  window as the mounted page does, and is scoped only when asked.
- **D-03:** A new `page` component the omission test reports as having no story gets a
  `{:exempt}` manifest entry ("the whole page; its screen stories draw it"). The area completeness
  check leaves exempt components out. Where a sections story already reaches it, add it to that
  area's row instead. `prune_modal` joins the Start a cleanup area row and section story.

### The test that holds the situations

- **D-04:** `test/threadline_phoenix_web/storybook_screen_states_test.exs` holds one row per
  operator screen (`screen_folders/0`). A row answers each kind `normal`, `empty`, `loading`,
  `error`, `denied`, `missing`, `long`, `scoped` with state ids or `{:cannot, reason}`, and may
  hold further states that match no kind.
- **D-05:** Each state is
  `%{id, story, words, from: {module, function}, proof: {mounted test file, test name}}`.
  The test fails unless:
  - the story exists and its rendered text holds every word;
  - `from` names a function defined in that library module (the mounted path that produces it);
  - the proof file drives a mounted screen (`live(`), holds a test of that exact name, and every
    word appears inside a positive `assert` of that test (a `refute` does not count);
  - no two states of one screen have the same words;
  - every file under `storybook/screens/` belongs to exactly one state.
  Where no mounted test asserts the words, write or extend one. This is the guard against a state
  the product cannot reach.
- **D-06:** Data agrees with itself. Totals printed on a screen have `counts` selectors, no screen
  story repeats an element id, and stories of one scenario (Acme ticket 4521: Timeline,
  Transaction, Row history, Actor history) take ids, actor and times from the same fixture
  functions, which the test asserts. Rendering helpers shared with the area test move to
  `test/support/`.

A situation is reported by a control inside an area (record lookup error, saved search errors)
where it does not change the screen: the row may point at the area state as
`{:area, story, state id}`, which the area test already holds.

### Product defects taken (D-07)

Each is fixed with a mounted test first. Wording is in `276-UI-SPEC.md`.

| # | Screen | Defect |
|---|---|---|
| a | Actor history | A failed read crashes the page. New page-level "unavailable" state with Retry |
| b | Actor history | "+ 1 tables"; "Widen the time window" offered when 30 days is already selected |
| c | Results | An invalid link is headed "No results yet" |
| d | Results | A result with no reference is titled with its status, repeating the chip |
| e | Audit cleanup | A failed history read talks about "saved results" |
| f | Start a cleanup, Audit cleanup | Messages say "prune", "retention runtime" and "preview", and name a control that is not there |
| g | Exports | "No identifiable actor" gives no next step and offers a refresh that cannot help |
| h | Exports | "Export access needed" names `export_authorize_fn` and "the export surface" |
| i | Exports | Two cards say the same thing after Results or Timeline; one reads "Ready to queue" with no queue button. The summary card goes |
| j | Timeline | The 10,000-row warning reads as if the list were cut and tells an operator to run a Mix command; two messages print backticks |
| k | Timeline | A saved-search delete error stays in Search tools after "Keep saved search" |
| l | Row history | A record with no history says to choose a later point |
| m | Row history | An unmapped table says to configure "the auth plug" |
| n | Redaction | A configured table that does not exist advises a rerun that fails |

`CHANGELOG.md` gets an Unreleased entry: an upgrader can see these.

Data defects in stories, taken with the screen stories:

- Finished exports carry `expires_at` as the library writes it, dated from today so a ready export
  is not expired, and export details show Expires. `RecordCoherence` learns the rule.
- Saved results on Audit cleanup are dated to cleanups that are in the log shown with them.

### Stays deferred (D-08)

Log in this phase's `deferred-items.md`; none of these misleads an operator about what happened or
what to do, or each needs a wider change:

- Redaction hint backticks (string shared with `mix threadline.policy.show`).
- "Large export — will stream in chunks" (jargon, no wrong claim).
- Cleanup history mid-word wrapping and the Search tools column shift at desktop width.
- The unreachable "Last 24 hours (default)" line in the library.
- Coverage fix row and held disclosures pressed before a reply or the join (behaviour, not wording).
- Disabled-trigger finding message and `details.statements` (command line and public contract; the
  Coverage page prints neither).
- Partition drift judged against its own config entry; hand-edited capture functions (verdict
  design).
- Invalid actor and transaction-not-found using `error_state` with a page header, not
  `tl-page-state` (convention, same next action).
- Scoped actor rows reading "Changes unavailable" (deliberate, tested).
- Seven route evidence unit tests that no script runs; toast, filter-chip and `signal` style
  leftovers; LiveView 1.0 lane.

### Form

- **D-09:** One `:page` story per situation in the screen's folder (`DESIGN-SYSTEM.md`). Registering
  one is 275 D-08: `def doc`, `source_doc` naming the fixtures and the mounted path,
  `theme_mode="storybook"`, index entry with a natural name, inventory `sourceRef`, no
  `href="/audit..."` and no server event in a preview, controls enabled-looking and inert. Folder
  names match screen titles: "Actor activity", "Row history" (top level, and nested under
  Transactions).
- **D-10:** Extend fixtures; reuse the area story's fixture for the same situation. Invented
  ReplyDock data. "Results", never "Evidence".
- **D-11:** Home stays exempt: `StartLive` redirects, and `start_live_test.exs` holds the redirect.
  After this phase the manifest has no `pending` entry.

## Screen matrix

"has" = a story exists and gets a row entry; "new" = write it. `{:cannot}` reasons must be true of
the code; if one is false, draw the state.

| Screen (folder) | Has | New | Cannot, and why |
|---|---|---|---|
| Timeline (`timeline`) | busy shift, several changes, long identifiers, no matches, first run, search unavailable | filters need correction, unknown table, window ahead of the data, more than 10,000 rows, support view | loading (read before drawing); denied (mount redirects); missing (addresses no record) |
| Transaction (`transactions`) | reply and close, carrier scan, integer user id, long identifiers, redacted, unavailable | not found, deletion recorded, no captured field changed, no row-level changes, filters not restored, support view | loading; denied (mount redirects) |
| Row history under a transaction (`transactions/row_history`) | - | record history, unavailable | other drawer states are the shared drawer, shown under Row history |
| Row history (`row_history`) | - | record history, no history, deleted at that time, not yet created at that time, invalid time, unavailable, table not set up, key can't be read, long key | loading |
| Actor activity (`actor_history`) | - | activity, never active, quiet window, quiet 30 days, invalid reference, unavailable, support view, long actor id, older pages | loading; denied (mount redirects) |
| Coverage (`coverage`) | all 17 | none expected | loading; scoped (coverage has its own permission, not a row scope) |
| Results (`evidence`) | cleanup completed, still running, long reference, not found, could not load, not turned on | saved results, one run's history, none yet, invalid link, failed cleanup | loading; scoped |
| Redaction (`redaction`) | policy matches, missing trigger, partial, no policy, unavailable, schema unavailable | not turned on, long names | loading; scoped |
| Exports (`exports`) | ready, preparing and failed, file unavailable, none, can't load, no access, support view, long | signed-in user unknown, from Timeline, from Timeline with invalid filters, from Results, queued, could not queue, details: ready, preparing, failed, file unavailable, export unavailable | loading (jobs are read before drawing) |
| Audit cleanup (`retention`) | latest finished, with failure, queued, none, history can't load, not turned on, long | running, loading, automatic cleanup off, not running, saved results, saved results can't load, already running | scoped |
| Start a cleanup (`retention/start_cleanup`) | estimating, nothing to delete | records to delete, estimate failed, confirm, name did not match, start refused | empty is "nothing to delete"; off or not running redirect to Audit cleanup; denied is the Audit cleanup view |

### Claude's Discretion

Story, state and fixture names; helper layout; where the table lives if the test file grows large.
Add a situation the matrix missed when the code shows one; drop one the code cannot produce and
give the reason in the row.

### Decided autonomously

Calls the maintainer may want to overturn:

- **D-01:** library refactor (five hidden components) so stories cannot drift, rather than more
  hand-built previews.
- **D-05:** every state bound to a mounted assertion, including the 17 Coverage ones.
- **D-07:** fixing fourteen defects in a stories phase, and removing the Exports summary card
  outright.
- **D-07:** the new words for each message (`276-UI-SPEC.md`).
- **D-08:** what stays deferred.
- Dating export fixtures from today, so their printed dates move.
- Form-level errors inside a control count as area states, not screen stories.
</decisions>

<canonical_refs>
- `.planning/conventions/operator-ui-review-checklist.md`, `DESIGN-SYSTEM.md` (screen states),
  `GLOSSARY.md`, `brand/BRAND.md`
- `examples/threadline_phoenix/test/threadline_phoenix_web/storybook_area_states_test.exs`
- `examples/threadline_phoenix/test/support/storybook_coverage.ex`, `storybook_coverage_manifest.ex`
- `.planning/phases/275-pattern-and-area-stories/275-CONTEXT.md`, `275-VERIFICATION.md`,
  `deferred-items.md`
- `.planning/phases/273-consistent-rules-and-a-test-for-missing-stories/deferred-items.md`,
  `.planning/phases/274-primitive-stories/deferred-items.md`
</canonical_refs>

<deferred>
## Deferred Ideas

Walkthrough flows (Phase 277). The D-08 list.
</deferred>
