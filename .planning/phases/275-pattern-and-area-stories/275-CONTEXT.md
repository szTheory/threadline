---
phase: 275
name: Pattern and Area Stories
status: ready-for-planning
gathered: 2026-12-31
mode: autonomous
requirements: [CAT-03]
---

# Phase 275 Context

## Goal

A maintainer can see how each reused pattern and area behaves in the cases that can happen to it
(ROADMAP Phase 275).

## Starting point

- `storybook_coverage_manifest.ex` lists 18 `pending(275, ...)` lines: Coverage check result and page,
  the Results page, export details, the Redaction page, the Audit cleanup and Start a cleanup pages,
  four Timeline parts, the two saved-search overlays and field comparison.
- Other areas already have a story, but some cases are missing (long table names, a failed check with
  earlier results, cleanup failure causes, first-run and future-window empty results, and more). The
  omission test cannot see a missing case.
- Phase 274 showed two things a passing test can miss: a caption that disagreed with the total on
  screen, and a state nobody asserted.

<domain>
## Boundary

Stories, the fixtures behind them, one test that holds the cases, and the few preview switches in
hidden modules without which an area cannot be drawn inertly. Screens are Phase 276. No new public
API, route or operator-visible markup, so there is no UI-SPEC.
</domain>

<decisions>
## Implementation Decisions

Autonomous run: these are our recommendations, taken without confirmation.

### The test that holds the cases

- **D-01:** `test/threadline_phoenix_web/storybook_area_states_test.exs` holds one table of areas and
  patterns. A row names the components it speaks for and, for each of `normal`, `empty`, `loading`,
  `error` and `long`, either `{story path, state id, [words on screen]}` (the state id is a section
  `id` or a variation `id`) or `{:cannot, "reason"}`. It fails on a missing case, a blank reason, a
  state id that does not exist, or words that are not in that state. Screen and user-flow stories
  cannot hold a case. When the table is complete it also fails if a non-primitive component from
  `StorybookCoverage.components()` (the stress harness aside) is in no row.
- **D-02:** The reasons for cases that cannot happen live in that table (ROADMAP criterion 2). They
  must be true of the code; the starting set is in the matrix below. If a reason turns out false,
  draw the state instead.
- **D-03:** Story data agrees with itself. Data comes from fixtures, and a screen story and an area
  story of the same situation use the same fixture. A caption (step title, step description,
  variation description) states a count only when the preview shows it: every caption holding a
  number of two or more (digits or words) has a `counts` entry in the table giving the CSS selector
  whose matches equal that number. A total printed inside a preview ("Showing the latest 40
  cleanups") has a `counts` entry too. A story this phase creates has no duplicate element `id`.

### Form

- **D-04:** One `:page` story per area in `storybook/sections/`, its states on one page with the state
  button group (`psb-section-states`), following DESIGN-SYSTEM. Extend the existing section, component
  or group story when there is one. No new `groups/` story, so the exact group list stays.
- **D-05:** Every message, error and label in a story is one the library produces. None is written for
  the story.
- **D-06:** Library changes are limited to hidden modules and leave the mounted DOM as it is:
  `static_preview` (no bindings, no mount commands, inert controls) on `UI.Overlay.modal`,
  `timeline_filter_drawer` and `saved_search_delete_modal`, with an id or id prefix so several states
  fit on one page; a `static_preview` pass-through from `results_feedback` to `results_error`; and the
  inline "Export unavailable" header in `export_status_live.ex` moved into
  `ExportStatusLive.Components.job_unavailable`. Another fixed id that blocks D-03 gets the same
  treatment. No `CHANGELOG.md` entry: nothing an upgrader sees changes.
- **D-07:** The cleanup history shows every failure cause a writer records (`prune_error`,
  `invalid_policy`, `disabled`, `Abandoned`), because each changes what the operator is told.
  `RecordCoherence` learns the exact record each writer leaves. This makes the rule complete, not
  looser.
- **D-08:** Registering a story is the same as 274 D-07: `def doc` (one paragraph for a page story),
  `source_doc` naming the fixtures, `theme_mode="storybook"` on every preview, index entry, an
  inventory `sourceRef` `catalog-path-...` in `e2e/support/operator-journey-inventory.json`, no
  `href="/audit...` and no server event in a preview, controls enabled-looking and inert.
- **D-09:** Found but not ours: log in this phase's `deferred-items.md` (already known: the literal
  backticks in the truncated-export warning).
- **D-10:** Natural state names and the user-facing vocabulary ("Results", never "Evidence" in story
  text). Invented ReplyDock data.

## Case matrix

"-" means `{:cannot}`; the reason follows. No screen has a loading state except export history, the
cleanup history and the cleanup estimate: everything else is read before it is drawn.

| Area (story) | Normal | Empty | Loading | Error | Long |
|---|---|---|---|---|---|
| Coverage check result (`sections/coverage_check`, new) | check succeeded, announcement | check found no tables | - | never checked; earlier results kept | long schema |
| Coverage verdict (`sections/coverage_verdict`) | ready, warnings | no tables | - | couldn't check, earlier results | long schema |
| Coverage by table (`sections/coverage_table`) | existing | - (no table is drawn; the verdict says so) | - | - (a failed check keeps the table; the check result says so) | long names |
| Coverage page (`sections/coverage_page`, new) | not ready | no tables | - | couldn't check; unknown schema, with and without the way back | long names |
| Redaction policy (`sections/redaction_inspection`) | existing | no audited tables | - | unavailable; unknown schema | whole page, long names |
| Results page (`sections/results_page`, new) | saved results; one run's history | none yet; not found | - | invalid link; unavailable | long reference |
| Saved result row (`sections/saved_evidence`) | completed | - (a row is a saved result; none is the page's empty state) | - | failed cleanup | long reference |
| Export history (`sections/export_job_history`, `sections/exports/*`) | existing | no export jobs | loading | could not be loaded; no identifiable user | existing |
| Export details (`sections/export_job_details`, new) | ready; preparing | - (details open one chosen export) | - | failed; file unavailable; export unavailable | long values |
| Cleanup history (`sections/cleanup_history`) | completed; queued; running | - (the page shows "No cleanups recorded" instead) | - (the page loads, not the list) | the four causes | latest 40; long id |
| Audit cleanup page (`sections/audit_cleanup`, new) | scheduled, stopped, off | no cleanups | loading | history failed | long values |
| Start a cleanup (`sections/start_cleanup`, new) | records to delete | nothing to delete | estimating | estimate failed | large count |
| Timeline results (`sections/timeline_results`) | existing | no matches; first run; future window; unknown table | - | search failed | long values; very large search |
| Timeline header (`sections/timeline_header`, new) | default window; filtered | - (a window is always in force) | - | filters need correction | long values |
| Filter form (`groups/timeline_filters`) | existing | - (a blank form is the normal start) | - | needs correction | long values |
| Search tools (`sections/search_tools`, new) | saved searches | no saved searches | - | search needs correction; delete failed | long names |
| Delete saved search (`sections/delete_saved_search`, new) | confirm | - (opens for one chosen search) | - | could not delete; no longer available | long name |
| Record lookup (`sections/timeline_record_lookup`) | existing | - (renders nothing with no audited tables) | - | needs correction | long values |
| Row history drawer (`components/overlays/row_history_drawer`) | existing | empty timeline | - | unavailable | existing |
| Transaction summary (`sections/transaction_summary`) | existing | optional facts absent | - | unavailable | long references |
| Audit changes (`sections/audit_changes`) | existing | no row-level changes | - | unavailable | existing |
| Field comparison (`sections/field_comparison`, new) | insert; update | null, absent, omitted, redacted | - | - (a read failure shows on the transaction) | long text and JSON |
| App shell (`groups/app_shell`) | existing | - (navigation is always there) | - | header says the check failed | long schema |
| Clipboard feedback (`groups/clipboard_feedback`) | existing | - (appears only after a copy) | - | copy failed | long value |
| Toast notifications (`groups/`, `components/overlays/toast`) | existing | - (no message, no toast) | - | error toast | long message |
| Detail header (`groups/`, `components/page/detail_header`) | existing | metadata, no title | - | - (drawn only for a record that was read) | long title |

### Claude's Discretion

Story and state names, fixture shapes, helper layout in the test, and the split of a table row when
one story cannot hold all its cases.

### Decided autonomously

Calls the maintainer may want to overturn:

- **D-01/D-03:** a case table in a test, with a rule for numbers in captions, instead of review.
- **D-04:** new area sections although Coverage, Audit cleanup and Results already have screen
  stories: the area rule and CAT-03 ask for the area itself.
- **D-06:** preview switches in library code, and overlays drawn open and inert in place rather than
  behind an "Open" button, so the both-themes and 390px check sees their content.
- **D-07:** all four failure causes, and the matching change to `RecordCoherence`.
- The "cannot happen" entries in the matrix, above all: no loading state outside exports and cleanup.
</decisions>

<canonical_refs>
- `.planning/conventions/operator-ui-review-checklist.md`, `DESIGN-SYSTEM.md` (screen and state
  conventions), `GLOSSARY.md` (user-facing vocabulary), `brand/BRAND.md` (voice)
- `examples/threadline_phoenix/test/support/storybook_coverage.ex` (what counts as covered: an area
  needs a components, groups or sections story; variant values must be literal, so write
  `cleanup_mode={:scheduled}`, `{:stopped}`, `{:off}`)
- `examples/threadline_phoenix/test/threadline_phoenix_web/storybook_primitive_states_test.exs`
- `.planning/phases/274-primitive-stories/274-CONTEXT.md` and `274-VERIFICATION.md`
</canonical_refs>

<deferred>
## Deferred Ideas

None. Screen stories are Phase 276.
</deferred>
