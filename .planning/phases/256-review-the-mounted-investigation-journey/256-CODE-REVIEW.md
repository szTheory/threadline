---
phase: 256-review-the-mounted-investigation-journey
reviewed: 2026-11-16T02:19:42Z
depth: standard
files_reviewed: 12
files_reviewed_list:
  - examples/threadline_phoenix/e2e/tests/operator-earned-flows.spec.ts
  - examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts
  - examples/threadline_phoenix/e2e/support/operator-investigation-pair.ts
  - examples/threadline_phoenix/e2e/support/operator-investigation-pair.test.ts
  - examples/threadline_phoenix/e2e/support/operator-route-evidence.test.ts
  - examples/threadline_phoenix/e2e/support/operator-tab-zoom.ts
  - examples/threadline_phoenix/e2e/support/operator-investigation-pair-restart-compatibility.test.ts
  - lib/threadline/operator_surface/live/transaction_live.ex
  - lib/threadline/operator_surface/style/08_overlays_motion.css
  - test/threadline/operator_surface/transaction_live_test.exs
  - test/fixtures/style/operator_surface.css
  - test/threadline/operator_surface/style_byte_lock_test.exs
findings:
  critical: 0
  warning: 0
  info: 0
  total: 0
  necessity: 0
resolved_findings: 1
status: clean
---

# Phase 256: Code Review Report

**Reviewed:** 2026-11-16T02:19:42Z (final follow-up; initial review 01:57:55Z)  
**Depth:** standard  
**Files reviewed:** 12  
**Status:** clean; original warning resolved

## Summary

Reviewed the full Phase 256 source/test scope, including Plan 01's mounted journey and evidence helpers and Plan 02's Transaction correction and restart compatibility. The initial review was against source at `0dc94f9fc3df232e820595dd69872625f2aaae5f` and the explicit file list above. The Transaction change preserves the existing correlation source, full-value copy binding, route builder and conditional rendering, with narrowly scoped styling. No production correctness or security blocker was found. The final follow-up inspected the working-tree corrections in both responsive check owners and confirmed that each now checks required selector presence and element visibility at its actual measured width. WR-01 is resolved, with no unresolved findings. Frontmatter counts describe current unresolved findings; the original warning and intermediate review remain below as history.

The existing custody-bound [256-REVIEW.md](256-REVIEW.md) remains unchanged. This report extends the reviewed scope; it does not replace that immutable mounted-pair judgment artifact. The generated CSS fixture was reviewed through its complete phase delta and a byte comparison with the current ordered source segments; it matches them and its committed hash pin. No application, database, browser or test suite was launched during this source review. `git diff --check` passed. Necessity was assessed using the configured rubric; no necessity finding was supported.

## Narrative Findings (AI reviewer)

### WR-01: Responsive geometry can pass when required content is hidden

**Classification:** WARNING  
**Current disposition:** Resolved by the final source review at 02:19:42Z.  
**File:** `examples/threadline_phoenix/e2e/tests/operator-earned-flows.spec.ts:233`  
**Related file:** `examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts:331`  
**Original issue (historical source at the initial review):** The new responsive checks required only a nonempty combined target list and empty `clippingAncestors`. The collectors at `operator-earned-flows.spec.ts:140-205` and `operator-storybook.spec.ts:184-250` did not reject an essential element with zero layout/text rectangles or `visibility: hidden`. For example, a media rule hiding `.tl-value` at 375px left its DOM text present, returned no painted text rectangles, and produced no clipping entry. Other heading/metadata targets kept the combined list nonempty. The ordinary reply/redaction assertions used `toContainText` outside the width loop (`operator-earned-flows.spec.ts:466-467`, `540-541`; Storybook `:128-135`), so they did not close this gap. The selected checks could therefore remain green while required before/after values disappeared at a supported width. This weakened the claimed responsive visibility regression protection; it was not evidence that the current captured UI had hidden values.

**Fix:** At each measured width, assert that the required semantic content for that checkpoint is present and visible: the heading/identity, operation and field labels, ordinary reply and redaction marker, and the supported before/after values. Include nonzero painted text/element geometry and effective visibility in the measurement checks while preserving intentional closed disclosures and supported vertical scrolling. Require each expected target category rather than only the union's total. Add a bounded negative control that hides a required value at one measured width and confirms rejection; keep this confined to the existing ordinary scenario.

### WR-01 intermediate follow-up — 2026-11-16T02:17:20Z (historical)

**Mounted owner: resolved by source review.** `operator-earned-flows.spec.ts:123-124` sets each measured width and keeps the new checks inside that loop. Lines `246-259` require every selector to be represented and every matched element to be Playwright-visible at that width. Lines `261-269` also reject blank content or missing text rectangles. These checks close the original missing/hidden-content path for this owner.

**Storybook owner: still open.** `operator-storybook.spec.ts:151-303` measures 320, 767, 768 and 769px in sequence and then exits the viewport loop at 769px. The new live presence/visibility assertions at `353-367` execute in the later stored-measurement loop (`322`), with no viewport change there. Consequently each message names its stored `measurement.viewportWidth` while the locator actually checks 769px. The new per-measurement text-rectangle check (`368-372`) catches `display:none`, but `visibility:hidden` retains its layout/text rectangles. A required value hidden only at 767 or 768px can still pass its historical geometry check and all later 769px visibility checks.

**Remaining fix:** Move the Storybook selector presence/visibility assertions into the viewport loop after `setViewportSize` (and before advancing to the next width), or restore each `measurement.viewportWidth` before those live assertions. Retain the stored geometry checks. A bounded negative control using `visibility:hidden` only at a nonfinal measured width would specifically protect this attribution failure.

**Follow-up source identities:** mounted owner SHA-256 `3ee42531d79aac7a95b14eb2d60ab9d38d32327667c4ec6825bcd8033067e637`; Storybook owner SHA-256 `2cf6ea9c4b67101c6f945d9513bf6ef8c1cd71bb4b6daa62c48cf52b2655ed14`. This follow-up ran no tests and does not independently attest the orchestrator's reported browser passes. The custody-bound source and visual review files retain their prior hashes.

### WR-01 final follow-up — 2026-11-16T02:19:42Z

**Disposition: resolved.** The mounted owner remains correct at `operator-earned-flows.spec.ts:123-124`, `246-269`: each live width gets per-selector presence and per-element visibility checks, plus nonblank text and line-box checks. The Storybook owner now places the same live presence/visibility checks inside its width loop, immediately after `setViewportSize` (`operator-storybook.spec.ts:151-168`). Its geometry is collected for that width before advancing (`170-318`), and the later stored-measurement checks still reject missing text line boxes and clipping (`369-377`). Thus `display:none` or `visibility:hidden` on an existing required value at a nonfinal measured width can no longer pass through the originally reported gap. Missing selector categories also produce a failed soft assertion; Playwright soft assertions still fail the test.

**Final source identities:** mounted owner SHA-256 `3ee42531d79aac7a95b14eb2d60ab9d38d32327667c4ec6825bcd8033067e637`; Storybook owner SHA-256 `2ec02833e38d1e5c9c123a9cd095793bac9f47e9f880088869509f4d63a272fb`. No further source issue was found in these corrections. A hidden-value negative control remains useful regression hardening but is not required to resolve the demonstrated control-flow defect. The orchestrator reports final-source selected mounted and Storybook passes; this independent follow-up assesses source and ran no tests. Original `256-REVIEW.md` and `256-UI-REVIEW.md` hashes were checked and remain unchanged.

## Proof limits

This source review does not establish human comprehension, whole-product accessibility, host authorization correctness, database integrity or behavior at unreviewed themes/states. Existing accepted desktop captures and their custody records retain their actual scope. Final responsive-test corrections have their own source identities and bounded execution receipts; this report does not rebind historical screenshots to subsequently edited instrumentation.

---

_Reviewer: independent GSD code-review agent_  
_Depth: standard_
