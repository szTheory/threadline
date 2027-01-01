---
phase: 274-primitive-stories
verified: 2027-01-01T01:57:11Z
status: gaps_found
score: 4/6 must-haves verified
covered_files:
  - .planning/phases/274-primitive-stories/274-01-PLAN.md
  - .planning/phases/274-primitive-stories/274-01-SUMMARY.md
  - .planning/phases/274-primitive-stories/274-02-PLAN.md
  - .planning/phases/274-primitive-stories/274-02-SUMMARY.md
  - .planning/phases/274-primitive-stories/274-03-PLAN.md
  - .planning/phases/274-primitive-stories/274-03-SUMMARY.md
  - examples/threadline_phoenix/e2e/support/operator-journey-inventory.json
  - examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts
  - examples/threadline_phoenix/lib/threadline_phoenix_web/router.ex
  - examples/threadline_phoenix/priv/static/assets/css/storybook.css
  - examples/threadline_phoenix/storybook/components/actions/button.story.exs
  - examples/threadline_phoenix/storybook/components/actions/link.story.exs
  - examples/threadline_phoenix/storybook/components/data/_.index.exs
  - examples/threadline_phoenix/storybook/components/data/data_state.story.exs
  - examples/threadline_phoenix/storybook/components/data/data_table.story.exs
  - examples/threadline_phoenix/storybook/components/data/empty_state.story.exs
  - examples/threadline_phoenix/storybook/components/data/error_state.story.exs
  - examples/threadline_phoenix/storybook/components/data/loading_state.story.exs
  - examples/threadline_phoenix/storybook/components/data/stale_banner.story.exs
  - examples/threadline_phoenix/storybook/components/display/_.index.exs
  - examples/threadline_phoenix/storybook/components/display/badge.story.exs
  - examples/threadline_phoenix/storybook/components/display/card.story.exs
  - examples/threadline_phoenix/storybook/components/display/icon.story.exs
  - examples/threadline_phoenix/storybook/components/display/inline_copy.story.exs
  - examples/threadline_phoenix/storybook/components/display/logo.story.exs
  - examples/threadline_phoenix/storybook/components/display/ref.story.exs
  - examples/threadline_phoenix/storybook/components/display/stat_tile.story.exs
  - examples/threadline_phoenix/storybook/components/display/value.story.exs
  - examples/threadline_phoenix/storybook/components/forms/_.index.exs
  - examples/threadline_phoenix/storybook/components/forms/input_control.story.exs
  - examples/threadline_phoenix/storybook/components/guides/actions_display_page.story.exs
  - examples/threadline_phoenix/storybook/components/guides/forms.story.exs
  - examples/threadline_phoenix/storybook/components/overlays/drawer.story.exs
  - examples/threadline_phoenix/storybook/components/page/_.index.exs
  - examples/threadline_phoenix/storybook/components/page/detail_header.story.exs
  - examples/threadline_phoenix/storybook/components/page/page_header.story.exs
  - examples/threadline_phoenix/storybook/components/page/pager.story.exs
  - examples/threadline_phoenix/storybook/components/page/shell.story.exs
  - examples/threadline_phoenix/storybook/components/page/surface_header.story.exs
  - examples/threadline_phoenix/storybook/components/page/toolbar.story.exs
  - examples/threadline_phoenix/storybook/components/page/unsupported_view.story.exs
  - examples/threadline_phoenix/test/support/storybook_coverage_manifest.ex
  - examples/threadline_phoenix/test/threadline_phoenix_web/storybook_primitive_states_test.exs
  - examples/threadline_phoenix/test/threadline_phoenix_web/storybook_route_test.exs
  - examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs
  - lib/threadline/operator_surface/components/icon.ex
  - lib/threadline/operator_surface/components/logo.ex
  - lib/threadline/operator_surface/components/surface_header.ex
  - lib/threadline/operator_surface/components/unsupported_view.ex
  - lib/threadline/operator_surface/ui/actions.ex
  - lib/threadline/operator_surface/ui/data.ex
  - lib/threadline/operator_surface/ui/display.ex
  - lib/threadline/operator_surface/ui/form.ex
  - lib/threadline/operator_surface/ui/overlay.ex
  - lib/threadline/operator_surface/ui/page.ex
  - lib/threadline/operator_surface/unsupported.ex
covered_digest: "v5:sha256:1758f5608a632f60dd9fc62e8023e78062971a6a4458af781fb2106cc9f373ff"
behavior_unverified: 0
overrides_applied: 0
gaps:
  - truth: "Story previews say only what their data supports"
    status: failed
    reason: "stat_tile variation with_detail shows 'Rows reported deleted 22,854' over 'From 3 completed cleanups.' The three completed cleanups account for 18,654 rows. The other 4,200 come from the failed cleanup (Fixtures.operations_retention(:many))."
    artifacts:
      - path: "examples/threadline_phoenix/storybook/components/display/stat_tile.story.exs"
        issue: "The detail sentence counts only completed runs, but total_deleted sums every finished run, including the failed one"
      - path: "examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts"
        issue: "Pins the wrong string for with_detail"
    missing:
      - "Make the sentence match the total, for example 'From 3 completed cleanups and 1 that failed.'"
      - "Update the pinned text in the browser spec"
  - truth: "Each shared primitive has a Storybook entry with every supported variant, size and state separately inspectable"
    status: partial
    reason: "UI.Page.toolbar/1 has an optional actions slot with its own template branch (:if @actions != []). All three toolbar previews pass it, no other story renders the toolbar, and the states test has no row for it. CONTEXT D-02 counts slots as states. No operator screen mounts this component."
    artifacts:
      - path: "examples/threadline_phoenix/storybook/components/page/toolbar.story.exs"
        issue: "No variation without the actions slot"
      - path: "examples/threadline_phoenix/test/threadline_phoenix_web/storybook_primitive_states_test.exs"
        issue: "No row for the toolbar without actions"
    missing:
      - "One toolbar variation with no actions slot, and a states-test row for it"
      - "Append the new id wherever toolbar ids are listed in order (D-08)"
---

# Phase 274: Primitive Stories Verification Report

**Phase Goal:** A maintainer can inspect everything each shared primitive supports
**Verified:** 2027-01-01T01:57:11Z
**Status:** gaps_found
**Re-verification:** No, initial verification

## Goal Achievement

The phase goal is met apart from two small defects. Both are cheap to fix: one sentence in one
story, and one missing variation.

### Observable Truths

| # | Truth | Status | Evidence |
|---|-------|--------|----------|
| 1 | Each shared primitive has a Storybook entry with every supported variant, size and state separately inspectable (SC1) | FAILED (partial) | All 12 missing entries exist and every declared `values:` variant is passed by some variation. One slot state is shown nowhere: the toolbar without actions. |
| 2 | Story previews say only what their data supports (CONTEXT UI decisions, D-05) | FAILED | `stat_tile` `with_detail`, see Gaps Summary. |
| 3 | No primitive or primitive variant is pending, and each exemption states its reason (SC2) | VERIFIED | No `pending(274` line remains in the manifest. Remaining pending lines belong to 275 and 276. Every exemption has a non-blank reason, and the D-06 exclusions are listed with reasons in the states test. |
| 4 | Every added primitive story passes both themes and 390px (SC3) | VERIFIED | Ran `operator-storybook-render.spec.ts` on mobile-chromium: 160 passed, including all 12 new primitive stories. |
| 5 | A new icon name or data-state reason with no variation fails a test (274-01) | VERIFIED | Added one to a scratch copy of the library source: the states test failed. The same holds for a new input type, unavailable descriptor, coverage result, one-word display choice and value class. |
| 6 | The added states are held by a test (D-02, 274-03) | VERIFIED | Dropped variations in memory. Added variations in edited stories fail the states test when removed. Some older states (disabled button, table with no rows, null reference, detail header actions) are held by the ordered id list or the browser spec instead. One new state is held by nothing, see warning 1. |

**Score:** 4/6 truths verified

### Required Artifacts

| Artifact | Status | Details |
|----------|--------|---------|
| `storybook_primitive_states_test.exs` | VERIFIED | 52 tests, 0 failures, reads library sources for its lists |
| 12 new `*.story.exs` files | VERIFIED | Render the production component, load, and pass the phone check |
| `storybook_coverage_manifest.ex` | VERIFIED | Phase 274 pending lines removed |
| `verify.artifacts` on the three plans | VERIFIED | All pass |

### Key Link Verification

| From | To | Status | Details |
|------|----|--------|---------|
| states test | `components/icon.ex` | WIRED | `verify.key-links` reports "not referenced" because the path is built from a base variable. A new icon name fails the test, so the link is real. |
| `unsupported_view.story.exs` | `unsupported.ex` | WIRED | Same literal-path limit. The story calls `Unsupported.descriptor/1` and `export_denied_descriptor`. |
| journey inventory | storybook files | WIRED | `verify.key-links` passes |
| browser spec variation order | stories | WIRED | `verify.key-links` passes |

### Behavioral Spot-Checks

| Behavior | Command | Result | Status |
|----------|---------|--------|--------|
| Story state, coverage, stories and route tests | `mix test` on the four files, scratch database on 5433 | 145 tests, 0 failures | PASS |
| Every story renders at 390px in both themes | `mix verify.example_browser operator-storybook-render.spec.ts --project=mobile-chromium` | 160 passed | PASS |
| New pages have no sideways scroll at 1280 and 390, and icon names sit beside their glyphs | Screenshots and DOM measurement of a locally served test build | No overflow; all five icon grids pair correctly | PASS |

Not re-run here: `mix ci.all` and the full browser lanes. The PR's CI runs them; the SUMMARY's
pass counts are not used as evidence in this report.

### Test Quality Audit

| Test File | Linked Req | Skipped | Circular | Verdict |
|-----------|-----------|---------|----------|---------|
| `storybook_primitive_states_test.exs` | CAT-02 | 0 | No, expected lists come from library source | OK, with the limits in warnings 1 and 5 |
| `storybook_coverage_test.exs`, `storybook_stories_test.exs`, `storybook_route_test.exs` | CAT-02 | 0 | No | OK |
| `operator-storybook.spec.ts` | CAT-02 | 0 | Partly: pinned preview text is copied from the stories, so it proves consistency, not truth (gap 1) | WARNING |

The `examples` diff against `origin/main` shows no weakened assertion. The two removed `flunk`
clauses were planned, and one optional pager variation became required.

### Requirements Coverage

| Requirement | Status | Evidence |
|-------------|--------|----------|
| CAT-02 | BLOCKED until the gaps close | Truths 1 and 2. `REQUIREMENTS.md` already marks it Complete. |

### Anti-Patterns Found

No `TBD`, `FIXME` or `XXX` marker and no skipped or focused test in the files this phase changed.

### Warnings (not gaps)

1. `surface_header` `long_schema_name` is described as "shortened before the result". At a
   1280px window the name is shown whole; it is shortened at 390px and 320px. No test fails if
   this variation is removed.
2. `drawer`: all three previews open with the panel already in place, with motion allowed.
   "Open filters without animation" differs from the default only when closing.
3. `shell` "Times shown in the reader's time zone" contains no time. Only the selected Local
   toggle differs.
4. The `empty_state` story's source note says its words are the ones mounted screens use.
   "No changes have been captured for this record." is not in the library, and the Timeline's
   retry button says "Retry search", not "Try again".
5. The states test's source patterns miss a new display choice with a two-word label and a new
   hyphenated value class such as `tl-value--big-int`.
6. Every `data_table` preview passes `tl-table--compact`, as the mounted screens do. The
   component's default, roomier density is not shown.
7. The toast entry never shows a toast without a title. The titleless clipboard form is visible
   only on the `groups/clipboard_feedback` page.
8. `unsupported_view` is never shown with `icon={nil}`. No caller passes it.

Warnings 6 to 8 are cheap to close alongside gap 2.

Already logged in `deferred-items.md`: literal backticks in the export-access message, the empty
navigation column of a shell with no base path, no style rule for `stat_tile` `signal`, and the
lower-case "Show full record id".

### Decision Coverage

All trackable CONTEXT.md decisions are honored by shipped artifacts (8/8).

### Human Verification Required

None.

### Gaps Summary

1. **Stat tile sentence contradicts its own number.** The fixture's runs are failed (4,200),
   completed (312), completed (18,342) and completed (0). The tile shows their sum, 22,854, but
   says it comes from the 3 completed cleanups. A maintainer reading the story would conclude
   that a failed cleanup's rows are not counted, which is the opposite of what the fixture does.
2. **Toolbar without actions cannot be inspected.** This is narrow, and the component is not
   mounted on any screen, but SC1 says every supported state and D-02 names slots. The
   executor's 274-03 summary says older stories outside its list were not re-audited for slot
   states.

Neither gap is deferred to a later phase: 275 and 276 cover areas and screens.

---

_Verified: 2027-01-01T01:57:11Z_
_Verifier: Claude (gsd-verifier)_
