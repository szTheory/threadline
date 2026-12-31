---
phase: 273-consistent-rules-and-a-test-for-missing-stories
plan: 06
subsystem: ui
tags: [storybook, static-preview, design-system, doc-contract]

requires:
  - phase: 273-01
    provides: "The render check that opens every story"
  - phase: 273-05
    provides: "Results wording in the stories this plan changes"
provides:
  - "One rule for screen states and one for preview controls, held by a doc contract test"
  - "Static previews that show the controls their screens have, enabled-looking and inert"
  - "A test that fails a page story holding a host link or event name outside inert"
affects: [273-07, 273-09, 276]

actuals:
  tokens: 92000
  basis: touched
  tasks: 2
  commits: 3
commits: 3
plan_head_before: 7476971d38e5f98a223a71938cba278b8337080f
plan_head_after: eaae89c77b7ac9f234ecd13330f3663bc012a7a6

tech-stack:
  added: []
  patterns:
    - "A preview test renders a component mounted and as a preview and compares controls by name and disabled state"

key-files:
  created:
    - test/threadline/operator_ui_rules_doc_contract_test.exs
    - test/threadline/operator_surface/static_preview_controls_test.exs
  modified:
    - DESIGN-SYSTEM.md
    - .planning/conventions/operator-ui-review-checklist.md
    - lib/threadline/operator_surface/live/evidence_live.ex
    - lib/threadline/operator_surface/live/row_history_view.ex
    - lib/threadline/operator_surface/live/transaction_live.ex
    - lib/threadline/operator_surface/live/timeline_live/filters.ex
    - lib/threadline/operator_surface/live/timeline_live/changes.ex
    - lib/threadline/operator_surface/live/timeline_live/record_lookup.ex
    - lib/threadline/operator_surface/live/export_status_live/components.ex
    - examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/retention_preview.ex
    - examples/threadline_phoenix/storybook/sections/exports/long_text.story.exs
    - examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs
    - examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts

key-decisions:
  - "A preview destination a story passes on purpose still moves within Storybook, and the export search still filters locally; neither reaches a host"
  - "The Search tools button in a preview names no drawer, since a preview renders none"
  - "The retention read error gets its Refresh button through the story wrapper's slot, so the curated inventory control stays where it was"

patterns-established:
  - "A preview renders the control; it drops the event binding, not the element"

requirements-completed: [SWP-01]

coverage:
  - id: D1
    description: "The checklist and DESIGN-SYSTEM.md give one rule for screen states and one for preview controls"
    requirement: "SWP-01"
    verification:
      - kind: unit
        ref: "test/threadline/operator_ui_rules_doc_contract_test.exs (3 tests)"
        status: pass
    human_judgment: false
  - id: D2
    description: "Library previews show the mounted screen's controls, enabled unless the real one is disabled, with nothing acting"
    requirement: "SWP-01"
    verification:
      - kind: unit
        ref: "test/threadline/operator_surface/static_preview_controls_test.exs (19 tests)"
        status: pass
    human_judgment: false
  - id: D3
    description: "Story compositions show the Refresh, Retry and Open timeline controls of their read errors"
    requirement: "SWP-01"
    verification:
      - kind: integration
        ref: "storybook_stories_test.exs#read error previews keep the controls their screens have"
        status: pass
      - kind: e2e
        ref: "DB_PORT=5433 mix verify.example_browser operator-storybook.spec.ts (441 passed, 3 skipped)"
        status: pass
      - kind: automated_ui
        ref: "DB_PORT=5433 mix verify.example_browser operator-storybook-render.spec.ts --project=mobile-chromium (148 passed)"
        status: pass
    human_judgment: false
  - id: D4
    description: "No page story links into the host app or sends an event"
    requirement: "SWP-01"
    verification:
      - kind: integration
        ref: "storybook_stories_test.exs#no page story links into the host app or sends an event"
        status: pass
    human_judgment: false

duration: 69min
completed: 2026-12-31
status: complete
---

# Phase 273 Plan 06: One rule for screen states and preview controls Summary

**The review checklist now points at one DESIGN-SYSTEM rule, and static previews show the controls their screens have, enabled-looking and inert, instead of dropping or disabling them.**

## Judgement call to confirm

D-02 narrows a v1.57 maintainer correction: a preview no longer drops controls it cannot act on. CONTEXT marks it as a judgement call the maintainer may want to overturn. It is implemented as written. The reason recorded there is that CAT-04 needs a story to match its screen.

## Performance

- **Duration:** about 69 min, mostly test and browser runs
- **Started:** 2026-12-31T11:36:25Z
- **Completed:** 2026-12-31T12:45:24Z
- **Tasks:** 2 of 2
- **Files modified:** 24

## Task Commits

1. **Task 1 (tracer): one rule, applied to the Results load error** - `12c017e46` (fix)
2. **Task 2: the preview sweep** - `289fedfc4` (fix)
3. **Task 2: the one story with live host links** - `eaae89c77` (fix)

The tracer gate ran in auto mode: Task 1's verify command was run again after its commit (2171 tests, 0 failures) before Task 2 began.

## Every `static_preview` branch, against the rule

"ok" means the preview already showed the screen's controls, enabled-looking and inert.

| Where | Branch | Verdict |
|---|---|---|
| `components/surface_header.ex` | brand, coverage chip, nav links, display preferences form | ok, all `inert` |
| `ui/page.ex` shell | passes the flag to the header | ok |
| `ui/overlay.ex` drawer | no scrim, focus trap or Escape binding in a preview | ok, no control dropped |
| `evidence_live.ex` | breadcrumbs, navigation, footer and action links | ok, `inert` |
| `evidence_live.ex` `read_failure` | Retry and "Try again." dropped | fixed |
| `policy_redaction_live.ex` | schema form without `phx-change`, links `inert` | ok |
| `coverage_live/page.ex`, `rows.ex` | refresh, schema form, row links, fix block copy | ok; `disabled` follows the real condition; `<details>` toggles natively |
| `timeline_live/filters.ex` `filter_form` | `method="dialog"`, Apply as `type="button"`, Reset `inert` | ok |
| `filters.ex` `results_error`, `results_empty` | stand-in button rendered `disabled` | fixed |
| `filters.ex` Search tools | button left out | fixed |
| `filters.ex` `filter_chip` | remove link had `aria-disabled="true"`, styled as disabled | fixed |
| `timeline_live/record_lookup.ex` | "Open record history" `disabled` under `editable_preview` | fixed |
| `timeline_live/changes.ex` | "Open transaction" dropped unless `preview_transaction_links` | fixed; the attribute is removed |
| `row_history_view.ex` Close | dropped with no preview destination | fixed, stand-in button |
| `row_history_view.ex` Retry row history | dropped | fixed |
| `row_history_view.ex` invalid time | hint sentence and "View latest snapshot" dropped | fixed |
| `row_history_view.ex` saved changes | plain text instead of links | fixed, `inert` links |
| `row_history_view.ex` snapshot time form | `phx-change` off, `inert` | ok |
| `transaction_live.ex` change rows | "Row history" dropped with no preview destination | fixed, `inert` link |
| `transaction_live.ex` load error | stories could not show Retry or the next-step sentence | fixed; the component takes `static_preview`, three stories pass it |
| `transaction_live.ex` paging bindings | off in a preview | ok |
| `export_status_live/components.ex` job history | search field stayed `hidden` in stories without the script | fixed |
| `export_status_live/components.ex` job detail | "Exports" breadcrumb not `inert` | fixed |
| `export_status_live/components.ex` notices and job links | `inert` | ok |
| `retention_history_live/components.ex` | button standing in for a link, `inert` breadcrumbs and links | ok |
| `storybook/retention_preview.ex` | read-error story had no "Refresh cleanup history" | fixed |
| `storybook/sections/exports/long_text.story.exs` | rendered without `static_preview`; its job link was live | fixed |

## Screens whose markup changed

For plan 09 to capture. Measured by rendering all 144 story files before and after and comparing. All paths are under `/dev/storybook/`.

| Stories | What changes on screen |
|---|---|
| `screens/timeline/busy_shift`, `first_run`, `long_identifiers`, `no_matches`, `search_unavailable`, `several_changes_one_transaction` | "Search tools" appears; "Open record history" is enabled. `busy_shift` and `long_identifiers` gain "Open transaction". `first_run`, `no_matches` and `search_unavailable` enable their empty or error action |
| `screens/transactions/carrier_scan`, `integer_user_id`, `long_identifiers`, `redacted_values`, `reply_and_close` | "Row history" appears, and the record ID line goes where the mounted screen leaves it out |
| `screens/transactions/transaction_unavailable`, `sections/transaction_summary` | "Retry" and the next-step sentence |
| `sections/audit_changes` | "Row history" on rows that lacked it; "Retry" and "Open timeline" on the load error |
| `sections/timeline_results`, `sections/timeline_record_lookup` | Actions enabled |
| `screens/evidence/could_not_load` | "Retry" and "Try again." |
| `screens/retention/error` | "Refresh cleanup history" |
| `screens/exports/file_unavailable`, `long_ids_and_filters`, `preparing_and_failed`, `ready_to_download`, `sections/export_job_history`, `sections/exports/many`, `long_text` | The export search field is shown |
| `components/overlays/row_history_drawer` | Close on every variation, linked changes, Retry, "View latest snapshot" and the time hint |
| `components/page/active_filters`, `groups/timeline_filters` | Filter remove controls no longer look disabled; "Search tools" in the group |
| `user_flows/acme_4521_investigation`, `user_flows/operator_export_status` | The changes above, inside the flow |

No mounted screen's controls or copy changed, so there is no CHANGELOG line. The rendered-output contract passed with no pin moved.

## Verification

Task 1's tests were red before the change (3 of 5). The sweep tests were red before the library changes (12 of 18), as were the two load error and refresh checks and the all-stories guard.

| Run | Result |
|---|---|
| Task 1 verify command | 2171 tests, 0 failures (run twice) |
| `mix test test/threadline/operator_surface/` | 2146 tests, 0 failures |
| Render check, mobile | 148 passed |
| `operator-storybook.spec.ts` | 441 passed, 3 skipped |
| `storybook_stories_test.exs` | 65 tests, 0 failures |
| `mix verify.example` | 204 tests, 0 failures |
| format, credo, `compile --warnings-as-errors`, source size contract | pass |
| `mix test` (whole root suite) | 4849 tests and 32 properties, 0 failures, 3 excluded |

After the `long_text` story change, the render check (148 passed) and the export cases of the behaviour spec (36 passed) were run again; the whole behaviour spec was not.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 2 - Missing check] A story that renders without `static_preview` passes a branch sweep**
- **Found during:** Task 2, comparing story renders
- **Issue:** `sections/exports/long_text` omitted the attribute, so its job link pointed into the host app
- **Fix:** passed the attribute and added a test that renders every page story
- **Commit:** `eaae89c77`

**2. [Rule 1 - Old expectations] Tests that asserted the old rule**
- **Found during:** Task 2
- **Issue:** `storybook_stories_test.exs` required a disabled "Retry search", one "Row history" link in the Acme flow, and no Retry or "View latest snapshot" in two drawer variations
- **Fix:** each now requires the control to be present, enabled and bound to nothing; the flow test requires the transaction step's link to be live and the drawer context's to be `inert`. The browser spec's "Row history" click is scoped to the transaction step, since there are now two links
- **Commit:** `289fedfc4`

**Total deviations:** 2. **Impact:** one more story fixed than the plan named; no public API or dependency change.

## Threat Model

T-273-14 is mitigated: no preview control carries an event or navigation binding, checked per component and over every page story. No new package (T-273-SC).

## Issues Encountered

`deferred-items.md`: the year-boundary item is marked resolved (`7476971d3`), and one item is added for a style rule that now matches nothing.

## Limits

- The preview test compares components. A story composed without a whole part its screen has (a pager, a drawer, a modal) is not caught; that match is CAT-04 (Phase 276).
- The all-stories test reads page stories for host links and event names, not component story variations.
- No screenshots were captured (plan 09). No screenshot baseline changed.
- `mix ci.all`, Dialyzer and the dependency audit were not run.

## Known Stubs

None.

## User Setup Required

None.

## Self-Check: PASSED

- All three task commits are on the branch and both new test files are present.
- `uat.classify-coverage`: 4 entries, 4 auto-covered, no errors.
