---
phase: 270-review-one-evidence-snapshot-and-its-proof-history
reviewed: 2026-12-08T04:21:08Z
depth: standard
files_reviewed: 18
files_reviewed_list:
  - examples/threadline_phoenix/e2e/support/operator-journey-inventory.json
  - examples/threadline_phoenix/e2e/support/operator-route-evidence.test.ts
  - examples/threadline_phoenix/e2e/tests/operator-route-states.spec.ts
  - examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/evidence_fixtures.ex
  - examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/evidence_preview.ex
  - examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/retention_preview.ex
  - examples/threadline_phoenix/storybook/screens/evidence/capability_disabled.story.exs
  - examples/threadline_phoenix/storybook/screens/evidence/no_match.story.exs
  - examples/threadline_phoenix/storybook/screens/evidence/ordinary.story.exs
  - examples/threadline_phoenix/storybook/screens/evidence/read_failure.story.exs
  - examples/threadline_phoenix/storybook/user_flows/_.index.exs
  - examples/threadline_phoenix/storybook/user_flows/evidence_first_review.story.exs
  - examples/threadline_phoenix/storybook/user_flows/evidence_repeat_review.story.exs
  - examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs
  - examples/threadline_phoenix/test/threadline_phoenix_web/walkthrough_evidence_test.exs
  - lib/threadline/operator_surface/live/evidence_live.ex
  - lib/threadline/operator_surface/live/retention_history_live/components.ex
  - test/threadline/operator_surface/live/evidence_live_test.exs
findings:
  critical: 0
  warning: 0
  info: 0
  total: 0
  necessity: 0
status: clean
---

# Phase 270: Code Review Report

**Reviewed:** 2026-12-08T04:21:08Z
**Depth:** standard
**Files Reviewed:** 18
**Status:** clean

## Summary

Re-reviewed the committed Phase 270 changes from the initial reference-return regression through candidate `e65589c7`, including fixes `b2185883`, `6a5299a6`, `9dd2d800`, `dfce76c0`, and `e65589c7`. Scope includes the original 16 source files and the two Retention source owners changed by the static-navigation fix. Review used committed blobs and phase commit diffs; unrelated dirty worktree changes were excluded. Cross-references covered the seeded reference and manifest, shared reference formatter, shell/header, action link forwarding, unsupported-state component, and proof projection.

All five prior findings are resolved in the inspected source. No additional bug, security, robustness, or necessity finding was established in this scope. All reviewed files meet quality standards. No issues found.

`clean` is the source-review disposition only. The single authorized Playwright invocation failed during Chromium launch before the test body or page setup. Keyboard operation, focus visibility, both rendered themes, and 320-CSS-pixel layout remain unverified by that invocation. The allowance remains consumed; no retry is authorized. See [270-03-BROWSER-RECEIPT.md](270-03-BROWSER-RECEIPT.md). This re-review launched no app, browser, Playwright process, or tests and does not convert the launch failure into a behavior pass. Previously reported focused test results remain attributed to [270-REVIEW-FIX.md](270-REVIEW-FIX.md).

## Narrative Findings (AI reviewer)

No remaining findings.

### Disposition of the previous findings

| Previous finding | Source disposition and evidence at the reviewed candidate |
| --- | --- |
| CR-01 — incomplete seeded-reference expectation | Resolved by `9dd2d800`. `examples/threadline_phoenix/e2e/tests/operator-route-states.spec.ts:1159-1163` expects the complete run, organization slug, and organization ID. Lines 1196-1198 read and parse the selected card's exact serialized value; lines 1208 and 1219 reuse those bytes for history/latest URL comparisons. This agrees with `examples/threadline_phoenix/lib/threadline_phoenix/demo/seed/retention_tail.ex:194-198` and the manifest's deterministic organization construction. |
| CR-02 — long-reference assertion contradicts truncation | Resolved by `dfce76c0`. `examples/threadline_phoenix/e2e/tests/operator-route-states.spec.ts:1229-1237` checks the full value in `title`, `data-tl-copy`, and the full-value disclosure, while expecting 15 visible characters on each side of the ellipsis. That matches the default `Presentation.ref/2` / `truncate_middle/3` path and the non-inline `UI.Display.ref/1` rendering in the committed shared component. The assertions were inspected, not executed. |
| CR-03 — stale claim-boundary assertion | Resolved by `e65589c7`. `examples/threadline_phoenix/e2e/tests/operator-route-states.spec.ts:1099-1106` checks the snapshot-only, purge-completion, capture, absence-of-other-activity, and recorded-history boundaries present in `lib/threadline/operator_surface/live/evidence_live.ex:130-135`. |
| CR-04 — static scenes navigate to mounted routes | Resolved by `b2185883`. `EvidenceLive.presentation/1` forwards `static_preview` to the workflow summary, results, and unsupported component (`lib/threadline/operator_surface/live/evidence_live.ex:122-150`). History, subject filter, support, latest-return, and export links bind `inert` to that flag at lines 209-240 and 475-488. `UnsupportedView` already forwards the flag to its return link. `examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/retention_preview.ex:38` now passes the flag into the Retention presentation, whose Evidence handoff uses it at `lib/threadline/operator_surface/live/retention_history_live/components.ex:52-56`. `UI.Actions.link/1` forwards global attributes into `Phoenix.Component.link/1`. Mounted callers retain the false default. The added render contract inspects application-route links across all four Evidence screens and both flows. |
| WR-01 — repeated main/navigation IDs | Resolved by `6a5299a6`. `examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/evidence_preview.ex:11-21` declares and forwards `id_prefix`. The first flow supplies distinct `evidence-first-select` and `evidence-first-history` prefixes at lines 92 and 102; the repeat flow supplies distinct latest/history/return prefixes at lines 61, 71, and 81. The shared wrapper forwards those prefixes into the shell, which derives its main, skip-target, panel, and heading IDs from them. The added render contract requires unique document IDs and each Evidence scene's own main/skip pair. |

The presentation extraction retains the existing proof projection and provenance allowlist. Fixtures keep private actor, detail, and provenance canaries outside rendered rows. Static read failure suppresses Retry; disabled capability remains distinct from read failure and no match. The return-to-latest path serializes the selected reference and URI-encodes query parameters rather than broadening to the whole subject family.

The canonical inventory and its source-owner contracts connect the four screens and two flows to the existing Evidence job, route, and Offboarded Co scenario. Their static-presentation limitations remain explicit. No structural pre-pass or external-reviewer evidence was supplied. No necessity finding met the repository-evidence requirement.

Review-only checks included committed-diff whitespace inspection. Product source was not modified. No disposable processes, clients, or resources were created, so no task-owned cleanup remains.

---

_Reviewed: 2026-12-08T04:21:08Z_
_Reviewer: the agent (gsd-code-reviewer)_
_Depth: standard_
