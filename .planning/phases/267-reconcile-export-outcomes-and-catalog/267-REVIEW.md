---
phase: 267-reconcile-export-outcomes-and-catalog
reviewed: 2026-11-26T01:20:55Z
depth: standard
files_reviewed: 10
files_reviewed_list:
  - lib/threadline/operator_surface/live/export_status_live.ex
  - test/threadline/operator_surface/live/export_status_live_test.exs
  - examples/threadline_phoenix/storybook/components/data/export_job_history.story.exs
  - examples/threadline_phoenix/storybook/screens/exports/denied.story.exs
  - examples/threadline_phoenix/storybook/components/data/_.index.exs
  - examples/threadline_phoenix/storybook/user_flows/operator_export_status.story.exs
  - examples/threadline_phoenix/storybook/user_flows/_.index.exs
  - examples/threadline_phoenix/e2e/support/operator-journey-inventory.json
  - examples/threadline_phoenix/e2e/support/operator-route-evidence.test.ts
  - examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs
findings:
  critical: 0
  warning: 1
  info: 0
  total: 1
  necessity: 0
status: issues_found
---

# Phase 267: Code Review Report

**Reviewed:** 2026-11-26T01:20:55Z  
**Depth:** standard  
**Files Reviewed:** 10  
**Status:** issues_found

## Summary

Reviewed the changed Export presentation, native stories, indexes, inventory relationships and affected test contracts. Traced the shared job renderer, readiness predicates, fixture identities, Storybook wrapper, host capability gate and protected download controller. One robustness issue remains in the new component preview: its controls invoke real product routes despite the stated static-preview boundary. No authorization bypass or data-loss defect was identified in this scope.

This was a source-only review. No servers, browsers, database connections or runtime suites were started, and existing execution receipts were not treated as proof that unexamined behavior is correct. Test changes were assessed for reliability. Necessity review found no evidence-backed findings. The separate loading/error repetition and fixed-theme visual observations were not promoted to correctness findings: the former is preserved state presentation, and the latter belongs to the UI contract review.

## Narrative Findings (AI reviewer)

## Warnings

### WR-01: Static Export component preview invokes real product navigation and downloads

**Classification:** WARNING  
**File:** `examples/threadline_phoenix/storybook/components/data/export_job_history.story.exs:34-38`  
**Related lines:** `examples/threadline_phoenix/storybook/components/data/export_job_history.story.exs:51-56,64-69`

**Issue:** The new story says its preview does not navigate or download a file (lines 21–23), but its template renders the unmodified production component with the fixture's real `/audit` base path. The production renderer creates normal actor and source-search anchors and a `target="_blank"` download anchor (`lib/threadline/operator_surface/live/export_status_live/components.ex:57,67-74,107`). The shared wrapper only adds containers and styles; it does not neutralize these controls (`examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/wrapper.ex:14-26`). PhoenixStorybook's installed component renderer defaults to an inline `:div` container and likewise does not suppress those anchors.

Consequently, activating a preview link leaves the catalog or requests `/audit/exports/download/<job-id>`. This is not necessarily a harmless missing fixture URL: the ordinary fixture uses `operation_id("export/completed-downloadable")` (`examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/fixtures.ex:436-447`), and the demo seed creates that same UUID with a real file (`examples/threadline_phoenix/lib/threadline_phoenix/demo/seed/exports.ex:20-31,145-146`). An authorized demo administrator can therefore request the seeded export from this purportedly static component example. The download controller still checks ownership and availability; this finding is about the preview boundary, not an authorization bypass.

**Fix:** Neutralize product links in the story while retaining the production component and readable preview content. Follow the existing Redaction `static_preview` convention: add an internal optional preview attribute to the shared history component, apply `inert` only to its product anchors in that mode, and enable it in both story variations. Keep ordinary mounted defaults unchanged. Do not make the entire history subtree inert, which would remove its explanatory content from accessibility inspection. Extend the focused render contract to assert that preview actor, source-search and download anchors cannot be activated, while the mounted ready-history owner still asserts a usable download link.

---

_Reviewed: 2026-11-26T01:20:55Z_  
_Reviewer: the agent (gsd-code-reviewer)_  
_Depth: standard_
