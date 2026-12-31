---
phase: 273-consistent-rules-and-a-test-for-missing-stories
reviewed: 2026-12-31T21:13:40Z
depth: standard
files_reviewed: 93
files_reviewed_list:
  - CHANGELOG.md
  - DESIGN-SYSTEM.md
  - examples/threadline_phoenix/WALKTHROUGH.md
  - examples/threadline_phoenix/e2e/playwright.config.ts
  - examples/threadline_phoenix/e2e/tests/operator-accessibility.spec.ts
  - examples/threadline_phoenix/e2e/tests/operator-component-contracts.spec.ts
  - examples/threadline_phoenix/e2e/tests/operator-earned-flows.spec.ts
  - examples/threadline_phoenix/e2e/tests/operator-features.spec.ts
  - examples/threadline_phoenix/e2e/tests/operator-find-mobile.spec.ts
  - examples/threadline_phoenix/e2e/tests/operator-home-nav-mobile.spec.ts
  - examples/threadline_phoenix/e2e/tests/operator-motion.spec.ts
  - examples/threadline_phoenix/e2e/tests/operator-phase-135-uat.spec.ts
  - examples/threadline_phoenix/e2e/tests/operator-phase-175-uat.spec.ts
  - examples/threadline_phoenix/e2e/tests/operator-phase-178-uat.spec.ts
  - examples/threadline_phoenix/e2e/tests/operator-prove-mobile.spec.ts
  - examples/threadline_phoenix/e2e/tests/operator-responsive-mobile-first.spec.ts
  - examples/threadline_phoenix/e2e/tests/operator-route-states.spec.ts
  - examples/threadline_phoenix/e2e/tests/operator-screenshots.spec.ts
  - examples/threadline_phoenix/e2e/tests/operator-storybook-render.spec.ts
  - examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts
  - examples/threadline_phoenix/e2e/tests/operator-timeline-investigation-flow.spec.ts
  - examples/threadline_phoenix/e2e/tests/operator-transaction-evidence.spec.ts
  - examples/threadline_phoenix/e2e/tests/operator.spec.ts
  - examples/threadline_phoenix/lib/threadline_phoenix/demo/seed/exports.ex
  - examples/threadline_phoenix/lib/threadline_phoenix/demo/seed/retention_runs.ex
  - examples/threadline_phoenix/lib/threadline_phoenix/demo/seed/retention_tail.ex
  - examples/threadline_phoenix/lib/threadline_phoenix_web/controllers/page_controller.ex
  - examples/threadline_phoenix/lib/threadline_phoenix_web/controllers/page_html.ex
  - examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/fixtures.ex
  - examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/retention_preview.ex
  - examples/threadline_phoenix/priv/static/assets/css/storybook.css
  - examples/threadline_phoenix/priv/static/assets/storybook.js
  - examples/threadline_phoenix/test/support/record_coherence.ex
  - examples/threadline_phoenix/test/support/storybook_coverage.ex
  - examples/threadline_phoenix/test/support/storybook_coverage_manifest.ex
  - examples/threadline_phoenix/test/threadline_phoenix/demo_seed_coherence_test.exs
  - examples/threadline_phoenix/test/threadline_phoenix_web/storybook_coverage_test.exs
  - examples/threadline_phoenix/test/threadline_phoenix_web/storybook_fixture_coherence_test.exs
  - examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs
  - examples/threadline_phoenix/test/threadline_phoenix_web/vendored_assets_test.exs
  - guides/domain-reference.md
  - guides/operator-surface.md
  - guides/upgrading-to-0.11.md
  - lib/threadline/health/capture_decision.ex
  - lib/threadline/health/capture_function.ex
  - lib/threadline/health/capture_setup.ex
  - lib/threadline/health/finding_fix.ex
  - lib/threadline/health/fix_sql.ex
  - lib/threadline/health/key_drift_findings.ex
  - lib/threadline/health/trigger_findings.ex
  - lib/threadline/health/verdict.ex
  - lib/threadline/operator_surface/components/surface_header.ex
  - lib/threadline/operator_surface/coverage/by_hand.ex
  - lib/threadline/operator_surface/coverage/remediation.ex
  - lib/threadline/operator_surface/disclosure_events.ex
  - lib/threadline/operator_surface/live/evidence_live.ex
  - lib/threadline/operator_surface/live/export_status_live.ex
  - lib/threadline/operator_surface/live/export_status_live/components.ex
  - lib/threadline/operator_surface/live/policy_redaction_live.ex
  - lib/threadline/operator_surface/live/row_history_view.ex
  - lib/threadline/operator_surface/live/timeline_live.ex
  - lib/threadline/operator_surface/live/timeline_live/changes.ex
  - lib/threadline/operator_surface/live/timeline_live/disclosures.ex
  - lib/threadline/operator_surface/live/timeline_live/filters.ex
  - lib/threadline/operator_surface/live/timeline_live/record_lookup.ex
  - lib/threadline/operator_surface/live/transaction_live.ex
  - lib/threadline/operator_surface/presentation.ex
  - lib/threadline/operator_surface/style/01_tokens.css
  - lib/threadline/operator_surface/style/08b_feedback_motion.css
  - lib/threadline/operator_surface/ui/display.ex
  - lib/threadline/policy/redaction_presenter.ex
  - test/support/coverage_fix_messages.ex
  - test/threadline/clean_checkout_contract_test.exs
  - test/threadline/health/finding_message_holds_test.exs
  - test/threadline/health/trigger_findings_test.exs
  - test/threadline/health/verdict_test.exs
  - test/threadline/operator_surface/copy_contract_test.exs
  - test/threadline/operator_surface/coverage/fix_matrix_messages_test.exs
  - test/threadline/operator_surface/disclosure_patch_test.exs
  - test/threadline/operator_surface/live/disclosure_state_test.exs
  - test/threadline/operator_surface/live/evidence_live_test.exs
  - test/threadline/operator_surface/live/export_status_live_test.exs
  - test/threadline/operator_surface/live/policy_redaction_live_test.exs
  - test/threadline/operator_surface/policy_show_mix_test.exs
  - test/threadline/operator_surface/rendered_output_contract_test.exs
  - test/threadline/operator_surface/static_preview_controls_test.exs
  - test/threadline/operator_surface/style_byte_lock_test.exs
  - test/threadline/operator_surface/style_contract_test.exs
  - test/threadline/operator_surface/surface_header_test.exs
  - test/threadline/operator_surface/timeline_browse_doc_contract_test.exs
  - test/threadline/operator_ui_rules_doc_contract_test.exs
  - test/threadline/planning_independence_contract_test.exs
  - test/threadline/query/row_key_composite_test.exs
findings:
  critical: 1
  warning: 2
  info: 3
  total: 6
  necessity: 0
status: issues_found
---

# Phase 273: Code Review Report

**Reviewed:** 2026-12-31T21:13:40Z
**Depth:** standard, with call chains traced for the message and hint rules
**Files Reviewed:** 93
**Status:** issues_found

## Summary

`git diff origin/main..HEAD` outside `.planning/`, at `63eb55e5d`.

One blocker: the Redaction hint gives wrong advice for every covered partition of a table with redaction rules, and that branch never asks the holds this phase added.

No defect found in these areas:

- **Server-held disclosure state.** A client event can change only the two Timeline names or a table listed on the Redaction page. The state is per LiveView process.
- **`phx-update="ignore"`.** A full value's id is a hash of scope, label and value, so a changed value is a new element. The phone menu's ignored element holds only a fixed summary.
- **Connect-wait sweep.** It adds waits and removes no assertion. The click lost before the join is already in `deferred-items.md`.
- **Vacuous passes.** The missing-story test and the message sweep have count floors. A failing assertion in a `setup_all` `on_exit` does fail the run (checked with a small ExUnit script).

Deferred items already recorded are not repeated.

**Run:** `redaction_presenter_catalog_test`, `capture_function_test`, `trigger_findings_test` and `finding_message_holds_test` (95 tests, 0 failures), plus probe scripts against PostgreSQL 16. **Not run:** the full suite and browser tests.

**Not read:** `.story.exs` files, JSON and CSS fixtures, partition weight files, the vendored LiveView client, the changes to `coverage_fix_matrix.ex` and `coverage_fix_scenarios.ex`, and the bodies of `capture_function_test.exs` and `redaction_presenter_catalog_test.exs`.

## Narrative Findings (AI reviewer)

## Critical Issues

### CR-01: The Redaction hint says to add capture to a parent that already covers the partition

**File:** `lib/threadline/health/capture_decision.ex:318-334`, `lib/threadline/health/finding_fix.ex:64-72`, `lib/threadline/policy/redaction_presenter.ex:103-113`

**Issue:** `parent_to_cover/2` decides that a row is Not covered from `context.setup.declared`. That map leaves out the trigger copies PostgreSQL clones onto partitions. A partition that records through its parent's trigger has no declared trigger, so it is treated as uncovered. The clones do appear in the redaction report (`redaction_presenter.ex:121-137` filters only `tgisinternal`), and `rerun_advice/2` takes the parent branch before the by-hand rules and the holds.

Reproduced on PostgreSQL 16 with partitioned `probe.events`, partition `probe.events_eu`, and per-table capture on the parent that masks `secret`:

| Config | Coverage rows | Redaction hint for `probe.events_eu` |
|---|---|---|
| still masks the parent | both Covered, no findings | `Fix: Add capture to probe.events to cover this partition.` |
| mask dropped | both Covered, no findings | the same sentence |

In the second case the parent's own row correctly says `First add secret to mask: or exclude: ... or the command would store it unmasked.` The partition row beside it sends the operator to generate capture for that parent, with no warning.

**Harm:**

- Under a masked or excluded partitioned table, each partition without its own matching `:trigger_capture` entry shows an instruction that is false. Following it changes nothing, so the drift never clears.
- With a dropped mask, following the partition row stores `secret` in clear. This is the outcome the hold on the parent row exists to prevent.
- It contradicts Coverage, and the CHANGELOG line that the hint no longer advises a rerun that would store a hidden column.

The same branch answers when rules are configured on the partition only. Adding capture to the parent never applies them.

**Fix:** Treat a partition under a captured table as covered, and give it its own advice. Returning `nil` from `parent_to_cover/2` alone is not enough: `rerun_advice/2` would then fall through to the plain "Rerun" hint, and the duplicate-trigger finding itself says not to generate capture for such a partition.

```elixir
# capture_decision.ex
# The table above whose trigger PostgreSQL copies onto this partition, or nil.
def inherited_from(context, row) do
  context.setup.parents
  |> ancestors(row)
  |> Enum.find(fn above ->
    context.setup.declared |> Map.get(above, []) |> Enum.any?(&recorded_name?/1)
  end)
end

# parent_to_cover/2: add `and is_nil(inherited_from(context, row))` to not_covered?.

# finding_fix.ex, first branch of rerun_advice/2
above = row not in context.doubled && CaptureDecision.inherited_from(context, row) ->
  {:instead, "Fix: This partition records through the capture of #{elem(above, 0)}.#{elem(above, 1)}. Follow that table's row."}
```

The `doubled` test keeps a partition with a trigger of its own beside the copy on its current advice. Add partition cases to `redaction_presenter_catalog_test.exs` for both configs in the table; it has none today.

## Warnings

### WR-01: The message sweep never runs a command that follows a precondition

**File:** `test/support/coverage_fix_messages.ex:131-133`, `test/support/coverage_fix_messages.ex:205-221`

**Issue:** `waits?/1` is true for any message containing `After that, run `, `Declare one with:` or `Remove primary_key: from this table's`, and `runnable?/1` drops `:waits`. Those commands, and the statements such a message adds to their migration, are never generated, pasted or migrated. D-17 asks for proof that every command any message prints is run. `finding_message_holds_test.exs` compares these messages with the row text but does not run the command. `@command_floor` and `@command_codes` do not show how many were skipped, so a change that turns more messages into `:waits` passes while the floors still hold.

**Fix:** For `:waits`, carry out the step first (the corrected config, or the SQL the message gives), then run the command through the same `perform/5`. If that is out of scope, count the skipped messages, assert the exact number, and state the limit in the moduledoc.

### WR-02: The "page stories send no event" test lets every `JS` command through

**File:** `examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs:4263-4283`

**Issue:** `phx-(?:click|submit|change)="(?!\[)` skips any value that begins with `[`. Every `Phoenix.LiveView.JS` command renders that way, including `JS.push`. `data-tl-toggle`, which carries the push this phase added, is not looked at either. A preview that binds `JS.push("delete")` passes. A scan of the 88 page stories found no such element today, so the gap is latent.

**Fix:** Keep client-only `JS` commands legal and catch pushes:

```elixir
acting =
  ~r/<[^>]+\s(?:href="\/audit|phx-(?:click|submit|change)="(?:(?!\[)|[^"]*&quot;push&quot;)|data-tl-toggle=")[^>]*>/
```

## Info

### IN-01: Typed filter values across the new More filters round trip are untested

**File:** `examples/threadline_phoenix/e2e/tests/operator.spec.ts:166`, `mix.exs:96`

**Issue:** Opening More filters is now a server round trip beside unsubmitted inputs. The diff sent today changes only the `open` attribute in the filter form (checked on LiveView 1.2.18), so typed values should survive. No test types a value and then opens More filters. The lookup test selects an actor kind, but it toggles the lookup, which does not touch the filter form. D-16 also asks for LiveView 1.0, which `mix.exs` allows; the committed locks are 1.2.18 (root) and 1.1.36 (example), and I found no CI step that resolves 1.0.

**Fix:** In the lookup browser test, fill Table or Actor ID, click More filters, wait for the reply and assert the value.

### IN-02: "shows the full run lifecycle" now checks only Failed and Completed

**File:** `examples/threadline_phoenix/e2e/tests/operator-features.spec.ts:139-151`

**Issue:** The demo no longer seeds a queued cleanup (the D-06 deviation recorded in `273-07-SUMMARY.md`), so the `Queued` expectation became `Completed`. A queued row on the real Retention screen is no longer exercised in a browser; `retention_history_live_test.exs` still covers it. The test title claims more than it checks.

**Fix:** None required. If the source inventories allow it, narrow the title.

### IN-03: The render check does not see content clipped inside a preview

**File:** `examples/threadline_phoenix/e2e/tests/operator-storybook-render.spec.ts:69-74`

**Issue:** An element under any ancestor whose `overflow-x` is not `visible` is skipped, and a descendant that clips does not widen the preview. A component that hides long text at 390px passes. This matches D-13 as written, but nothing enforces the UI-SPEC rule that a fix is never by clipping.

**Fix:** Optionally report elements with `overflow-x: hidden` or `clip`, `scrollWidth > clientWidth + 1` and no ellipsis.

---

_Reviewed: 2026-12-31T21:13:40Z_
_Reviewer: Claude (gsd-code-reviewer)_
_Depth: standard_
