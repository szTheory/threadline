---
phase: 274
slug: primitive-stories
status: draft
nyquist_compliant: false
created: 2026-12-31
---

# Phase 274 Validation

| Success criterion (CAT-02) | Proof | Plan |
|---|---|---|
| 1. Every primitive has an entry | `storybook_coverage_test.exs`, pending lines removed | 01, 02 |
| 1. Every variant, size and state separately inspectable | `storybook_primitive_states_test.exs` (source-read lists for icons, data-state reasons, input types, ref kinds); Phase260 browser checks for edited stories | 01, 02, 03 |
| 2. No primitive left pending; exemptions have reasons | No-pending-274 assertion; the omission test's blank-reason check | 03 |
| 3. Every added story passes both themes and 390px | `operator-storybook-render.spec.ts` (reads stories from disk); catalog check at 320, 375 and 1280 | 01, 02, 03 |

## Decision coverage

| Decisions | Plan |
|---|---|
| D-01, D-02, D-03, D-07 | 01, 02 |
| D-04 | 01 |
| D-05, D-08 | 03 |
| D-06 | 02, 03 |

## Sampling

State rows are red before the story or variation that satisfies them. After each task run its `<verify>` commands. The browser runs are filtered with `-g` until the phase gate.

## Phase gate (end of 274-03)

- `DB_PORT=5433 mix ci.all`.
- Both Storybook specs unfiltered; wall time of the render spec recorded (limit 4 minutes, from Phase 273 D-13).
- No file under a `*-snapshots` directory changed. The only accepted browser failures are the known image comparisons; a new failure or a changed one is a regression.
- Database: `docker compose -p threadline-274` on port 5433, never 5432.

The executor looks at the retained 1280 and 320px captures of each new page in both themes. No manual-only verification.

Judgement calls the maintainer may want to overturn: D-02, D-04, D-05, D-06.
