---
phase: 275-pattern-and-area-stories
verified: 2027-01-01T07:42:43Z
status: gaps_found
score: 7/9 must-haves verified
covered_files: [".planning/phases/275-pattern-and-area-stories/275-01-PLAN.md",".planning/phases/275-pattern-and-area-stories/275-01-SUMMARY.md",".planning/phases/275-pattern-and-area-stories/275-02-PLAN.md",".planning/phases/275-pattern-and-area-stories/275-02-SUMMARY.md",".planning/phases/275-pattern-and-area-stories/275-03-PLAN.md",".planning/phases/275-pattern-and-area-stories/275-03-SUMMARY.md",".planning/phases/275-pattern-and-area-stories/275-04-PLAN.md",".planning/phases/275-pattern-and-area-stories/275-04-SUMMARY.md","examples/threadline_phoenix/e2e/support/operator-journey-inventory.json","examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts","examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/coverage_preview.ex","examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/evidence_fixtures.ex","examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/fixtures.ex","examples/threadline_phoenix/priv/static/assets/css/storybook.css","examples/threadline_phoenix/storybook/components/overlays/row_history_drawer.story.exs","examples/threadline_phoenix/storybook/components/page/detail_header.story.exs","examples/threadline_phoenix/storybook/groups/app_shell.story.exs","examples/threadline_phoenix/storybook/groups/clipboard_feedback.story.exs","examples/threadline_phoenix/storybook/groups/timeline_filters.story.exs","examples/threadline_phoenix/storybook/sections/_.index.exs","examples/threadline_phoenix/storybook/sections/audit_changes.story.exs","examples/threadline_phoenix/storybook/sections/audit_cleanup.story.exs","examples/threadline_phoenix/storybook/sections/cleanup_history.story.exs","examples/threadline_phoenix/storybook/sections/coverage_check.story.exs","examples/threadline_phoenix/storybook/sections/coverage_page.story.exs","examples/threadline_phoenix/storybook/sections/coverage_table.story.exs","examples/threadline_phoenix/storybook/sections/coverage_verdict.story.exs","examples/threadline_phoenix/storybook/sections/delete_saved_search.story.exs","examples/threadline_phoenix/storybook/sections/export_job_details.story.exs","examples/threadline_phoenix/storybook/sections/export_job_history.story.exs","examples/threadline_phoenix/storybook/sections/exports/error.story.exs","examples/threadline_phoenix/storybook/sections/field_comparison.story.exs","examples/threadline_phoenix/storybook/sections/redaction_inspection.story.exs","examples/threadline_phoenix/storybook/sections/results_page.story.exs","examples/threadline_phoenix/storybook/sections/saved_evidence.story.exs","examples/threadline_phoenix/storybook/sections/search_tools.story.exs","examples/threadline_phoenix/storybook/sections/start_cleanup.story.exs","examples/threadline_phoenix/storybook/sections/timeline_header.story.exs","examples/threadline_phoenix/storybook/sections/timeline_record_lookup.story.exs","examples/threadline_phoenix/storybook/sections/timeline_results.story.exs","examples/threadline_phoenix/test/support/record_coherence.ex","examples/threadline_phoenix/test/support/storybook_coverage_manifest.ex","examples/threadline_phoenix/test/threadline_phoenix_web/storybook_area_states_test.exs","examples/threadline_phoenix/test/threadline_phoenix_web/storybook_fixture_coherence_test.exs","examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs","lib/threadline/operator_surface/live/export_status_live.ex","lib/threadline/operator_surface/live/export_status_live/components.ex","lib/threadline/operator_surface/live/timeline_live/filters.ex","lib/threadline/operator_surface/live/timeline_live/saved_search_modal.ex","lib/threadline/operator_surface/style/06a_layout_primitives.css","lib/threadline/operator_surface/style/07b_detail_panels.css","lib/threadline/operator_surface/ui/overlay.ex","test/fixtures/operator_surface/route-inventory.json","test/fixtures/operator_surface/source-surface-checklist.json","test/fixtures/style/README.md","test/fixtures/style/operator_surface.css","test/threadline/operator_surface/static_preview_controls_test.exs","test/threadline/operator_surface/style_byte_lock_test.exs"]
covered_digest: "v5:sha256:eb3f189561af48f6c99cc9ce6b6be51d199193855d8cd42f9919a36e57716b30"
behavior_unverified: 0
overrides_applied: 0
gaps:
  - truth: "No story stages a case the mounted surface cannot produce (ROADMAP criterion 2, second half)"
    status: failed
    reason: "Three sets of states are listed in the case table as a real normal, loading, error or long case, and the product never draws them."
    artifacts:
      - path: "examples/threadline_phoenix/storybook/sections/export_job_history.story.exs"
        issue: "The 'Loading the history' state is never drawn: ExportStatusLive.mount/3 reads the jobs before the first render. The only caveat is in source_doc, which the Storybook page does not show."
      - path: "examples/threadline_phoenix/storybook/sections/timeline_header.story.exs"
        issue: "The 'default_window' state passes an empty filter map. The mounted Timeline redirects to from/to before it renders, so it shows filled date fields and 'Time window 24h', never blank fields with 'Last 24 hours (default)'."
      - path: "examples/threadline_phoenix/test/threadline_phoenix_web/storybook_area_states_test.exs"
        issue: "The Toast notifications row points normal, error and long at 'Export ready', 'Export failed' and a long export message. The product raises only the two clipboard toasts. The stories predate this phase."
    missing:
      - "Export history: mark loading as cannot (the jobs are read before the page is drawn) and drop the staged state; decide the same for sections/exports/loading"
      - "Timeline header: draw the default as the mounted page does (a from/to pair 24 hours apart, showing 'Time window 24h')"
      - "Toast notifications: point normal and error at the clipboard toasts, rule out long (the two messages are fixed), and remove or clearly mark the invented notification stories"
  - truth: "Every stated cannot-happen reason is true of the code (D-02, ROADMAP criterion 2, first half)"
    status: failed
    reason: "Three reason strings describe behaviour the mounted surface does not have."
    artifacts:
      - path: "examples/threadline_phoenix/test/threadline_phoenix_web/storybook_area_states_test.exs"
        issue: "Timeline header, empty: 'The header always states a time window, the last 24 hours when none is chosen'. With /audit/timeline?table=tickets the header shows only 'Table tickets' and the list includes rows from May 2026."
      - path: "examples/threadline_phoenix/test/threadline_phoenix_web/storybook_area_states_test.exs"
        issue: "Detail header, error: 'row history and actor history report a failed read below it'. ActorLive.mount/3 has no rescue or failed-read state; a failed read crashes the LiveView."
      - path: "examples/threadline_phoenix/test/threadline_phoenix_web/storybook_area_states_test.exs"
        issue: "Filter form, empty: 'A blank form is the normal start'. The mounted Timeline starts with From and To filled."
    missing:
      - "Timeline header: 'The header always draws its title, the search form and the Active filters line, so it is never empty.'"
      - "Detail header: 'The header has no error form. Row history reports a failed read below it; actor history has no failed-read state, so no header is drawn.'"
      - "Filter form: 'Every field is optional, so a blank field is not a separate empty state.'"
---

# Phase 275: Pattern and Area Stories Verification Report

**Phase Goal:** A maintainer can see how each reused pattern and area behaves in the cases that can happen to it
**Verified:** 2027-01-01T07:42:43Z
**Status:** gaps_found
**Re-verification:** No, initial verification

The catalog, the completeness test and the library changes hold up. The two gaps are about honesty of a few states and reason strings. All are small edits in the example app; none needs a library change.

## Goal Achievement

### Observable Truths

| # | Truth | Status | Evidence |
|---|-------|--------|----------|
| 1 | Each reused pattern and area shows its normal, empty, loading, error and long-content cases wherever those can happen (criterion 1) | VERIFIED | 26 rows in the case table; 175 Storybook ExUnit tests pass; every area story was rendered and read. Warnings W3 to W6. |
| 2 | No story stages a case the mounted surface cannot produce (criterion 2) | FAILED | Export history loading, Timeline header default, toast notifications. |
| 3 | Every stated cannot-happen reason is true (criterion 2, D-02) | FAILED | Three false reason strings. |
| 4 | The pending gap list holds no pattern or area, and an area component with no row fails the suite (criterion 3) | VERIFIED | `waiting == []` passes; dropping any of the 22 rows that names a non-primitive component fails with `no_row`. |
| 5 | Added stories render the production components and pass both themes at 390px (criterion 3) | VERIFIED | 25 changed stories, every state button pressed, light and dark: 326 checks, 0 sideways scrolls, 0 page errors. Hand-written markup is limited to wrappers and slot buttons whose words match the LiveView. |
| 6 | No caption or printed total states a count its preview does not show (D-03) | VERIFIED | `counts` checks pass; the capped cleanup list draws the 40 rows it states. |
| 7 | Every cleanup record drawn is one a writer leaves (D-07) | VERIFIED | Fixture coherence tests pass, including the four failure causes. The rule was made stricter, not looser. |
| 8 | Search tools and the delete dialog are drawn in place, inert, and take no focus or scroll | VERIFIED | Focus stays on BODY, scroll stays 0, no `aria-modal`, no `phx-*` event bindings in any preview. |
| 9 | Mounted pages are unchanged except for the intended wrapping | VERIFIED | Diff review below; 500 library operator-surface tests pass. |

**Score:** 7/9 truths verified (0 present, behavior-unverified)

### Cannot-happen reasons, by area

| Area | Ruled out | Verdict |
|------|-----------|---------|
| Coverage check result, Coverage page, Coverage verdict | loading | True |
| Coverage by table | empty, loading, error | True |
| Redaction page, Results page | loading | True (read synchronously) |
| Saved result row, Cleanup history | empty, loading | True |
| Export details | empty, loading | True |
| Timeline results, Search tools, Row history drawer, Transaction summary, Audit changes | loading | True |
| Delete saved search, Record lookup | empty, loading | True |
| Field comparison | loading, error | True |
| Timeline header | empty | **False** (loading is true) |
| Filter form | empty | **Inaccurate** (loading is true) |
| Detail header | error | **Half false** (loading is true) |
| App shell | empty, loading | True as worded; see W3 |
| Clipboard feedback, Toast notifications | empty, loading | True |
| Export history | nothing ruled out | Loading should be ruled out (gap 1) |
| Audit cleanup page, Start a cleanup | nothing ruled out | Their loading states are real |

### Would the area states test fail if a case were dropped?

Checked by changing the table in memory and rerunning the test module (nothing written to the repo).

| Change | Result |
|--------|--------|
| Unchanged | 24 tests, 0 failures |
| Remove one case key from a row (three tried) | Fails, `missing_case` |
| Remove a whole row, 22 rows with a non-primitive component | Each fails, `no_row` |
| Remove the App shell, Clipboard feedback, Toast notifications or Detail header row | **Passes** (W1) |
| Remove one of the four cleanup failure causes, or one long state of Timeline results | **Passes** (W2) |

### Library diff (`git diff origin/main..HEAD -- lib`)

| File | Change | Mounted effect |
|------|--------|----------------|
| `export_status_live.ex`, `export_status_live/components.ex` | Inline header moved into `job_unavailable/1` with `static_preview` | Same markup |
| `timeline_live/filters.ex` | `static_preview` pass-through; prefixed ids only in previews | Same ids, events and links |
| `timeline_live/saved_search_modal.ex` | `static_preview`, id attribute with the old default | Same |
| `ui/overlay.ex` | `static_preview` on `modal`; `focus_wrap` when mounted | Same attributes |
| `style/06a_layout_primitives.css`, `style/07b_detail_panels.css` | `overflow-wrap: anywhere` on the policy table name and detail header title | The intended wrapping only |

No test was weakened. The byte-lock pins moved with exactly the two CSS declarations, the inventory anchors follow the new source lines, the browser specs only add checks or narrow a locator while keeping its count of one, and `RecordCoherence` gained rules.

### Key Link Verification

| From | To | Status |
|------|----|--------|
| `storybook_area_states_test.exs` | each area story (story, state id, words) | WIRED |
| `storybook_area_states_test.exs` | `StorybookCoverage.components/0` | WIRED |
| `export_status_live.ex` | `Components.job_unavailable` | WIRED |
| `saved_search_modal.ex` | `UI.Overlay.modal` with `static_preview` | WIRED |

### Behavioral Spot-Checks

| Check | Result | Status |
|-------|--------|--------|
| Example app Storybook test files (area states, coverage, stories, fixture coherence, primitive states) | 175 tests, 0 failures | PASS |
| Library `operator_surface/live` plus the three inventory contract tests | 430 tests, 0 failures | PASS |
| Library static preview, byte lock, transaction page tests | 70 tests, 0 failures | PASS |
| Mounted `/audit/timeline` with no parameters | Redirects to from/to; shows "Time window 24h" | Confirms gap 1 |
| Mounted `/audit/timeline?table=tickets` | "Active filters / Table tickets", no window | Confirms gap 2 |
| Full suite and full browser lanes | Not run here; CI on the PR runs them | SKIP (not run) |

Postgres ran in the `threadline-275` compose project on port 5433 and was removed with `down -v`; the local server was stopped.

### Probe Execution

None declared for this phase.

### Requirements Coverage

| Requirement | Source Plan | Status | Evidence |
|-------------|-------------|--------|----------|
| CAT-03 | 275-01 to 275-04 | SATISFIED with the two gaps above | Every pattern and area has a story and a row. |

No orphaned requirement.

### Test Quality Audit

| Test File | Linked Req | Skipped | Circular | Assertion Level | Verdict |
|-----------|------------|---------|----------|-----------------|---------|
| `storybook_area_states_test.exs` | CAT-03 | 0 | No (literal words) | Value | Adequate; limits in W1 and W2 |
| Storybook coverage, stories, fixture coherence tests | CAT-03 | 0 | No | Value | Adequate |
| `static_preview_controls_test.exs` | CAT-03 | 0 | No | Value | Adequate |

The area states test checks that words appear in a state, not that the state is one the product can produce. That is why gap 1 passes it.

### Anti-Patterns Found

No `TBD`, `FIXME` or `XXX` marker was added.

### Warnings

| # | Finding | Impact |
|---|---------|--------|
| W1 | Completeness ignores primitives, so the four pattern rows built only from primitives can be deleted with no failure. | Add them to an explicit required-area list. |
| W2 | One entry removed from a list-valued case is not noticed. | D-07's four causes are held by the table only. |
| W3 | App shell rules out empty with a sentence about navigation. The top bar's chip does have "No tables found" and "Coverage not inspected" forms; the `surface_header` primitive story draws both. | The row could point at them instead. |
| W4 | Detail header "empty" is a header with no title. Both mounted uses always pass one. | A component variation, not a product state. |
| W5 | Export details "ready", "failed", "file unavailable" and "long values" omit the "Expires" row. The mounted page draws it for every finished export (confirmed on two seeded jobs). The fixtures keep `expires_at: nil` (predates), likely because a pinned past date would read as expired. | Story differs from the page by one row. |
| W6 | Audit changes has no DELETE example, so the usual route to "No row-level changes captured" is not in the catalog. | See below. |
| W7 | Deleted rows are reported as not captured. Product defect, predates this milestone. | See below. |
| W8 | Actor history has no failed-read state; a failed read crashes the page. Read from the code, not reproduced. Predates. | Log as a product item. |
| W9 | Audit cleanup "saved results" lists results for May 19 and 26 while the cleanup log shows one run on May 27. | Minor fixture coherence. |

The 10 open entries in `deferred-items.md` remain open.

### Deleted rows on the transaction page (reproduced, not a phase 275 must-have)

Reproduced on real Postgres through the mounted page, with a real `DELETE` captured by the trigger.

**What the operator sees:** the breadcrumb and header (actor, capture time, transaction id, "1 table"), "1 audit change", "Deleted from ticket_replies", then a large box reading "No row-level changes captured" / "A database transaction was found, but row-level changes were not captured. Check audit readiness for this table, then return to Timeline." and a "Row history" link. Opening Row history from the same page shows "This row snapshot was deleted at the selected time." with the DELETE in its list, so the two screens contradict each other. A demo-seed delete reads the same. So does a no-op `UPDATE` ("Updated ticket_replies"). In a transaction with an update and a delete, only the delete shows the box.

**Cause:** the triggers store no `data_after`, `changed_fields` or `changed_from` for a delete. `ChangeDiff` returns no field changes for `DELETE` (`lib/threadline/change_diff.ex:166`, a documented contract). `TransactionLive.change_list` prints the audit-fault box for any change whose field list is empty (`lib/threadline/operator_surface/live/transaction_live.ex`, about lines 527 to 532).

**Age:** predates this milestone. Origin tag `v2.0.0` has the same block, message and `ChangeDiff` clause. The block arrived in `1f021754d` (2026-06-04) and took its current wording in `3c0b0a8a3` (2026-06-19). An existing test pins it for a delete (`test/threadline/operator_surface/transaction_live_test.exs`, about lines 729 to 764).

**Smallest correct fix (not applied):** in that one block, branch on the change's operation. For `DELETE`, say the deletion was recorded and point to Row history for earlier values, with no audit-readiness advice. For `UPDATE` with no fields, say no captured field changed. Keep the current diagnostic for any other empty case. Leave `ChangeDiff` unchanged. Update the pinned test, add a DELETE state to Audit changes, and add a CHANGELOG line because operators see the change. The other test of this message (an empty bundle, "Case 3") stays.

## Human Verification

N/A. The checks above were run by machine.

## If a gap is intentional

The export history loading state and the toast stories were both noticed during execution and kept. To accept them, add overrides to this frontmatter with a name and time, then re-verify:

```yaml
overrides:
  - must_have: "No story stages a case the mounted surface cannot produce"
    reason: "{why a shipped but unreachable state belongs in the catalog}"
    accepted_by: "{name}"
    accepted_at: "{ISO timestamp}"
```

### Decision Coverage (warning)

1 decision(s) not found in shipped artifacts:

- **D-09** (Form): Found but not ours: log in this phase's `deferred-items.md`.

This is a soft warning. Checked by hand: D-09 is honoured, since `deferred-items.md` holds the literal-backticks entry and nine others.

---

_Verified: 2027-01-01T07:42:43Z_
_Verifier: Claude (gsd-verifier)_
