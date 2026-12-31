---
phase: "272"
slug: coverage-gaps-lead-to-their-fix
status: draft
nyquist_compliant: false
created: 2026-12-29
---

# Phase 272 - Validation

All database tests run on real PostgreSQL on port 5433 (`DB_PORT=5433 mix test ...`). Test paths are relative to `test/threadline/`.

| Success criterion | Req | Proof | Plan |
|---|---|---|---|
| 1 Cause and copyable fix; UI runs nothing | COV-05 | `operator_surface/live/coverage_fix_loop_test.exs`, `live/coverage_live_test.exs` (row copy, read-only queries), `health/verdict_test.exs` | 01, 02 |
| 2 Warnings visible while Ready | COV-05 | `operator_surface/live/coverage_live_test.exs` | 02 |
| 3 Check again shows the new verdict | COV-06 | fix-loop test; `operator-coverage-readiness.spec.ts` | 01, 02, 03 |
| 4 Covered leads to Timeline | COV-06 | `live/coverage_live_test.exs` (lands on the right schema; partitioned parent) | 01, 02 |
| 5 Stories and walkthrough | COV-05, COV-06 | `storybook_stories_test.exs`, `operator-storybook.spec.ts` | 03 |
| Permission gating holds | - | `operator_surface/coverage/denied_access_test.exs` | 02, 03 |

Red tests are committed before their fix for each gap 1-9 in `272-CONTEXT.md`: 1, 3, 8 in plan 01; 2, 4, 5, 6, 7, 9 in plan 02.

Phase gate (plan 03): `DB_PORT=5433 mix ci.all` and `DB_PORT=5433 mix verify.example_browser`.

No manual-only verification. Visual checks at 390px and 1440px in both themes are done by the executor with screenshots.
