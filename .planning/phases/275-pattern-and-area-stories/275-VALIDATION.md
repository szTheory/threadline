---
phase: 275
slug: pattern-and-area-stories
status: draft
nyquist_compliant: false
created: 2026-12-31
---

# Phase 275 Validation

| Success criterion (CAT-03) | Proof | Plan |
|---|---|---|
| 1. Normal, empty, loading, error and long cases shown where they can happen | `storybook_area_states_test.exs`: state id and words per case; completeness over `StorybookCoverage.components()` | 01-04 |
| 2. A case that cannot happen has its reason stated | `{:cannot, reason}` rows; blank reason fails | 01-04 |
| 3. No pattern or area pending | No-pending-275 assertion; `storybook_coverage_test.exs` | 04 |
| 3. Shared production components | Omission test (a story must declare or reference the component, preview modules followed) | 01-04 |
| 3. Both themes and 390px | `operator-storybook-render.spec.ts` (reads stories from disk, presses each state); catalog check at 320, 375 and 1280 | 01-04 |
| Story data agrees with itself (274 lesson) | `counts` entries, duplicate-id check, `storybook_fixture_coherence_test.exs` | 01-04 |
| Mounted screens unchanged by preview switches | `static_preview_controls_test.exs` and existing operator surface tests | 02, 03 |

## Decision coverage

| Decisions | Plan |
|---|---|
| D-01, D-02, D-03 | 01 (built), 02-04 (rows) |
| D-04, D-05, D-08 | 01-04 |
| D-06 | 02, 03 |
| D-07 | 02 |
| D-09, D-10 | 01-04 |

## Sampling

Rows are red before the story state that satisfies them. After each task run its `<verify>`
commands. Browser runs are filtered with `-g` until the phase gate. A `-g` filter that selects no
test is a failure of the gate, not a pass: record the number of tests each filtered run executed.

## Phase gate (end of 275-04)

- `DB_PORT=5433 mix ci.all`.
- Both Storybook specs unfiltered; wall time of the render spec recorded (limit 4 minutes, from
  Phase 273 D-13).
- No file under a `*-snapshots` directory changed. The only accepted browser failures are the known
  image comparisons; a new or changed failure is a regression.
- `mix format --check-formatted` and `mix credo --strict` in the root and the example app.
- Database: `docker compose -p threadline-275` on port 5433, never 5432.

## Known limits

- The table holds the words of a state, not how it looks. The executor looks at the retained 320 and
  1280px captures of each new page in both themes; no manual-only verification.
- `counts` covers numbers of two or more in captions. A wrong claim made without a number still
  needs review.

Judgement calls the maintainer may want to overturn: see "Decided autonomously" in `275-CONTEXT.md`.
