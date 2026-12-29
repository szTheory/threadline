---
phase: "271"
slug: coverage-verdicts-are-true
status: draft
nyquist_compliant: false
created: 2026-12-29
---

# Phase 271 - Validation

All database tests run on real PostgreSQL on port 5433 (`DB_PORT=5433 mix test ...`). Test paths are relative to `test/threadline/`.

| Req | Behavior | Tests | Plan |
|-----|----------|-------|------|
| COV-01 | No Threadline tables as gaps, dedicated and public storage | `health/verdict_test.exs`, `health_test.exs` | 01 |
| COV-02 | Error findings never read Covered or Ready, incl. partitions, dotted schema, odd names | `health/verdict_test.exs`, `health/verdict_agreement_test.exs` | 01 |
| COV-03 | Page, header and `verify_coverage` agree | `health/verdict_agreement_test.exs`, `verify_coverage_task_test.exs`, `operator_surface/surface_header_test.exs` | 01 |
| COV-04 | Couldn't check, stale captions, no exception text | `operator_surface/live/coverage_live_test.exs`, `operator_surface/surface_header_test.exs` | 02 |
| COV-07 | Every offered schema opens; unsafe names not copyable | `operator_surface/live/coverage_live_test.exs`, `operator_surface/coverage_mix_test.exs` | 02 |
| COV-08 | Denied user: no data, no catalog query | `operator_surface/coverage/denied_access_test.exs`, `operator_surface/live/timeline_live_test.exs`, `operator_surface/live/evidence_live_test.exs` | 03 |

Phase gate (plan 04): `DB_PORT=5433 mix ci.all` and `DB_PORT=5433 mix verify.example_browser`.

No manual-only verification. Visual checks at 390px and 1440px in both themes are done by the executor with screenshots.

Every confirmed defect in `271-CONTEXT.md` (1-10) gets a red test committed before its fix: 1, 2, 4, 5, 6, 7 in plan 01; 3, 8, 10 in plan 02; 9 in plan 03.
