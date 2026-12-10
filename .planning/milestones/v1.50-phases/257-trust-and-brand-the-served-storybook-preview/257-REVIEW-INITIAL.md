---
phase: 257-trust-and-brand-the-served-storybook-preview
reviewed: 2026-11-16T20:22:23Z
depth: standard
files_reviewed: 6
files_reviewed_list:
  - examples/threadline_phoenix/e2e/run-e2e.sh
  - examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts
  - examples/threadline_phoenix/storybook/overlays/modal.story.exs
  - examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs
  - lib/threadline/operator_surface/style/06_layout_primitives.css
  - test/threadline/operator_surface/style_contract_test.exs
findings:
  critical: 0
  warning: 1
  info: 0
  total: 1
  necessity: 0
status: issues_found
---

# Phase 257: Code Review Report

**Reviewed:** 2026-11-16T20:22:23Z  
**Depth:** standard  
**Files Reviewed:** 6  
**Status:** issues_found  
**Source:** `dea047300c076ac28dbc17495eb0bc1dfa8771f4`, compared with planning baseline `9761e181`.

## Summary

Reviewed the six changed source files and their relevant production, Storybook, test-runner and design-contract boundaries. The scope resolver returned `degraded` (`phase-range`, `no-task-commit-rows`); its explicit six-file union was used, with no missing or outside-union files.

The Foundation body-size correction and Modal variation payload address their recorded causes. The Modal keeps the exact safe assignments, real dismiss paths and unwired destructive action. No product correctness or security defect was found in these edits. One warning affects the reliability of the new browser acceptance gate: its Data Table and Exports observations can pass without the required visible states. The existing UI-review recommendations are contextual design feedback on unchanged story content and are not duplicated as code findings.

No product tests, apps or browsers were run during this review. The warning follows directly from the collector and assertion control flow; no synthetic browser failure is claimed. The necessity rubric was read; no necessity finding was established.

## Narrative Findings (AI reviewer)

## Warnings

### WR-01: Required table and export state visibility is recorded but not asserted

**Classification:** WARNING  
**File:** `examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts:978–995`  
**Related locations:** `:391–425`, `:577–604`, `:1048–1060`  
**Issue:** The Data Table branch serializes the four panel projections without asserting their count, expected state text or visibility; the Exports branch similarly accepts any number of scenes, including zero. The shared layout gate only asserts document overflow and an empty clipping list. A required panel hidden with `display:none` produces no rendered range rectangles, so `textRects.some(...)` is false and contributes no clipping failure. Removing a lower state also contributes no target and no failure. The remaining wrapper and page marker can still satisfy the representative-case checks. This allows the new gate to pass after visible loading/empty/error/partial content disappears, contrary to the explicit failure conditions in Plan 03 Task 02 and the UI-SPEC's state backstops. Existing source/render-string contracts do not prove CSS visibility.

**Fix:** In these existing route branches, assert the exact intended panel/scene set and the relevant populated, loading, empty and error wording using current stable IDs or labels, then assert the required content has a visible box and rendered text at each sampled width. Preserve intended offscreen vertical content by scrolling its actual owner before checking reachability; preserve the table's legitimate horizontal scroll. Add a bounded negative control showing that hiding or removing one required state fails the new assertion. Keep raw receipts as diagnostics, with visibility assertions deciding acceptance.

---

_Reviewed: 2026-11-16T20:22:23Z_  
_Reviewer: gsd-code-reviewer_  
_Depth: standard_
