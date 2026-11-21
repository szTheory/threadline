---
phase: 266-understand-and-inspect-redaction-policy
reviewed: 2026-11-21T01:17:06Z
depth: standard
reviewed_commit: 20b1d57c93328c169c715243d829e193c9313f6b
diff_base: f12e0bb84c7740a72de109a50972ee77a0f5151f
scope_source: explicit-parent-commit-range
files_reviewed: 14
files_reviewed_list:
  - examples/threadline_phoenix/e2e/support/operator-journey-inventory.json
  - examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/fixtures.ex
  - examples/threadline_phoenix/storybook/screens/_.index.exs
  - examples/threadline_phoenix/storybook/screens/redaction/drift.story.exs
  - examples/threadline_phoenix/storybook/screens/redaction/invalid_schema.story.exs
  - examples/threadline_phoenix/storybook/screens/redaction/no_policy.story.exs
  - examples/threadline_phoenix/storybook/screens/redaction/ordinary.story.exs
  - examples/threadline_phoenix/storybook/screens/redaction/partial.story.exs
  - examples/threadline_phoenix/storybook/screens/redaction/unavailable.story.exs
  - examples/threadline_phoenix/storybook/user_flows/_.index.exs
  - examples/threadline_phoenix/storybook/user_flows/operator_redaction_inspection.story.exs
  - examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs
  - lib/threadline/operator_surface/live/policy_redaction_live.ex
  - test/threadline/operator_surface/live/policy_redaction_live_test.exs
findings:
  critical: 1
  warning: 2
  info: 0
  total: 3
  necessity: 0
status: issues_found
---

# Phase 266: Code Review Report

**Reviewed:** 2026-11-21T01:17:06Z
**Depth:** standard
**Files reviewed:** 14
**Status:** issues_found

## Summary

Reviewed the committed Phase 266 source changes, including the interleaved approved Storybook contract cleanup, from the parent-specified inclusive implementation start through the recorded closeout commit. Frozen Git objects were used for changed files and their committed callees so pre-existing uncommitted Actor History/shared UI edits did not silently enter the candidate. Planning artifacts and dependency locks were excluded from source findings. The three plan summaries were read for intended behavior and evidence boundaries.

The evaluation-scope resolver with `--phase 266 --since fd44ab6a` returned only the mounted-test commit and omitted the other recorded task commits. The parent's explicit commit range and the three summaries provided the review scope; this report does not describe that incomplete resolver result as complete phase coverage.

The renderer extraction preserves the existing mounted authorization gate, safe unavailable/invalid outcomes, escaped HEEx values, and configured-category explanations. No new policy or database semantics defect was established. The committed catalog/test snapshot nevertheless depends on uncommitted source, and blanket inertness makes the comparison tables unavailable to ordinary catalog inspection. No tests, browser checks, screenshots, service changes, or database commands were run for this review. The previously reported owner passes describe the dirty active worktree, not an independently checked clean checkout of the reviewed commit. Runtime theme, viewport, focus, and accessibility acceptance remains pending.

## Narrative Findings (AI reviewer)

## Critical Issues

### CR-01: BLOCKER — committed Storybook contracts require uncommitted Actor History stories

**File:** `examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs:3314`

**Issue:** The new Redaction guide contract unconditionally asserts the Actor History screen index entry at lines 3314–3315 and flow entry at lines 3320–3321. Neither entry exists in the committed screen/flow indexes at the reviewed revision: their only relevant entries are the older catalog entries and the newly committed Redaction entries. The expected-ID changes at lines 489, 499, 1430, and 1436 similarly require `actor_single_page`, `actor_history_window`, `actor_history_window_max`, `visible_scope`, `outside_window`, and `invalid_actor_reference`, while the committed Pager, Segmented Control, Empty State, and Error State stories still declare their earlier lists. The shared helper asserts exact list equality at line 3432, so these committed contracts fail against the committed stories. The missing entries and variants are supplied by pre-existing unstaged Phase 265 work, which explains why the active worktree can pass while this snapshot cannot reproduce its required gate.

**Fix:** Reconcile the candidate with its actual prerequisites before accepting a commit-bound owner receipt. Integrate the separately owned prerequisite stories/index changes through their own authorized commits, preserving their ownership, or make the Redaction contracts depend only on catalog entries actually present in the candidate and preserve optional pre-existing entries with an explicit supported boundary. Do not silently stage unrelated Phase 265 changes or remove existing working-tree variants to obtain a pass. Verify the resulting candidate's required owner under the existing run authority and identify the complete source snapshot used.

## Warnings

### WR-01: WARNING — new screen theme inputs are unsupported by the committed wrapper

**File:** `examples/threadline_phoenix/storybook/screens/redaction/ordinary.story.exs:29`

**Issue:** All six new Redaction screens pass `theme_mode="storybook" surface="transparent"`, but the committed `Wrapper.threadline_preview/1` declares only `theme`, `class`, and global rest attributes (`storybook/wrapper.ex:7–10`) and renders `data-tl-theme={@theme}` with its default fixed to dark (`:14`). Neither new input is consumed to select a theme or surface. The unstaged wrapper diff adds the missing inputs and mode/surface data attributes, so the current live preview can behave differently from the reviewed commit. The source-only assertion that the story contains `theme_mode="storybook"` does not detect that the committed callee ignores the requested behavior. A clean candidate therefore cannot establish the promised light/dark catalog presentation from these inputs.

**Fix:** Integrate the separately owned wrapper/theme prerequisite explicitly, or change these stories to an already supported wrapper contract. Bind the theme contract to rendered wrapper output and the actual root-mode stylesheet behavior; merely asserting the caller's source attribute is insufficient. Keep the maintainer's requested live review and existing browser limits intact.

### WR-02: WARNING — inert screen canvases prevent opening the policy comparison details

**File:** `examples/threadline_phoenix/storybook/screens/redaction/ordinary.story.exs:29`

**Issue:** The `inert` attribute is forwarded by the wrapper to the ancestor of the complete inspection. The production comparison rows use closed `<details>` elements (`policy_redaction_live.ex:191`) and place all Left out, Redacted, Replacement, Configured, and Deployed values in their hidden detail body (`:209–234`). An inert ancestor prevents the native summary controls from being activated, leaving those comparison tables closed and inaccessible during catalog inspection. The same construction appears in the drift and partial screen stories. Consequently the main configured-versus-deployed content is present in HTML assertions but cannot be opened by a maintainer using the live story. The current test positively asserts blanket inertness (`storybook_stories_test.exs:2950`) without checking whether the meaningful fixture fields are exposed in the initial static view.

**Fix:** Preserve the static/no-request boundary while making the comparison content inspectable. Either expose an explicit production presentation option that starts details open in read-only stories, or disable only request/navigation controls while retaining native disclosure operation. Do not attach fake LiveView handlers or treat static interaction as mounted routing, database, refresh, authorization, or focus proof. Add a focused rendered contract for the chosen initial visibility/disclosure boundary.

---

_Reviewer: gsd-code-reviewer_
_Depth: standard; necessity rubric applied, no necessity findings_
_Source and test review only; no fresh runtime acceptance claim_
