---
phase: 257-trust-and-brand-the-served-storybook-preview
plan: "03"
completed: 2026-11-16
---

# Plan 257-03 summary: repair and prove the safe Modal preview

## Outcome

The dedicated Modal now opens from its Storybook trigger. The `psb-assign` handler requires a `variation_id`; the trigger now assigns the existing `:default` variation with `show: true`. The existing Cancel and `on_cancel` paths still assign `show: false`.

The browser case now targets the component DOM that is actually rendered (`.tl-modal-container` and `role="dialog"`). It proves the entry state is closed, opens the dialog, preserves the exact confirmation value and static disclaimer, and closes by Cancel, Escape, and backdrop click. Each close releases the actual `overflow-hidden` body class and leaves the trigger usable. It measures the open dialog at 320, 375, 768, and 1280px; it stays in the viewport without document overflow or measured local text clipping. The destructive button remains unwired and was never clicked.

The source contract now recognizes the current overlay catalog structure, allows exactly the Modal's three `psb-assign` assignments and their expected variation/value shapes, and checks the destructive button's own source. A synthetic wired-button negative control is rejected without executing an event. Field, Data Table, Exports, Foundation, and Groups needed no Plan 03 story edits. No production overlay API or retention behavior changed.

## Final six-route evidence

The final managed browser run passed all six reported routes against the current candidate and served CSS/font bytes. After code review found that required Data Table and Exports states were recorded but not asserted visible, the existing browser spec gained exact state, text, row-count, and hidden-state negative-control assertions. The corrected six-route retest passed with retries disabled; all required markers rendered at 320, 375, 768, and 1280 CSS pixels. Modal open/close and open-state viewport receipts, final route screenshots, source/asset identities, and each route's observations are linked in [257-PREVIEW-EVIDENCE.md](257-PREVIEW-EVIDENCE.md). The matched Foundation before/after proof remains linked there and in [Plan 02's summary](257-02-SUMMARY.md).

## Verification

| Check | Result |
|---|---|
| Focused Storybook source and route contracts | 18 tests passed. |
| Brand token/font verification | 10 tests passed. |
| `mix verify.format` | Passed after formatting the changed source contract. |
| Focused Modal and Groups browser cases | Passed after correcting a test false positive that matched Storybook's permanent `psb:overflow-hidden` class by substring. |
| Field, Data Table, and Exports browser cases | 3 passed. |
| Open Modal at the four existing viewport widths | Passed with no document overflow or measured local text clipping. |
| Final six-route browser acceptance before code-review correction | 6 passed; Node helper tests 41/41; Playwright retries 0. |
| Final six-route browser acceptance after code-review correction | 6 passed; Node helper tests 41/41; Playwright retries 0. Data Table state panels and all nine Exports scenes passed visible-text checks at four widths; both hidden-state negative controls passed. |

One ordinary-sandbox retest failed before any browser test body because Chromium's Mach bootstrap was denied; the run and its zero-retry result are recorded. The bounded rerun with reviewed browser-launch elevation passed. The earlier false-positive Playwright trace and screenshots were preserved in task-local temporary storage and are explained in the invocation record. Hex emitted a non-blocking expired-auth warning during the earlier browser setup; dependencies resolved from the existing lock and no dependency or lockfile changed. The task-owned example server was stopped after each browser run.

## Commit

- Plan 03 implementation: `99557cf4` (`fix(257-03): restore safe Modal Storybook trigger`).

## Review

The independent code review identified WR-01, a gap in Data Table and Exports visibility assertions. The added assertions and two negative controls resolved it; the independent delta review found no remaining code-review issue ([initial review](257-REVIEW-INITIAL.md), [fix review](257-REVIEW-FIX.md), [disposition](257-REVIEW-DISPOSITION.md)). The independent UI review scored 22/24 and recorded two copy/content recommendations about unchanged Storybook fixtures; those remain outside this phase's render-validation scope ([UI review](257-UI-REVIEW.md)). The security audit and Nyquist validation reports remain separate artifacts ([security](257-SECURITY.md), [validation](257-VALIDATION.md)).

## Handoff

Phase 257's two requirements are supported by current source contracts and the final six-route evidence. Phase 258 remains unplanned. Historical port-4000 process identity, browser chrome zoom, glyph coverage beyond the approved embedded subset, and catalog-wide coverage remain unproven by this phase. No maintainer action is needed for this bounded acceptance.
