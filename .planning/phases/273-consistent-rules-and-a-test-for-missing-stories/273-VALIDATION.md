---
phase: 273
slug: consistent-rules-and-a-test-for-missing-stories
status: draft
nyquist_compliant: false
created: 2026-12-31
---

# Phase 273 Validation

| Success criterion | Req | Proof | Plan |
|---|---|---|---|
| 1. One rule for screen states, one for preview controls | SWP-01 | `operator_ui_rules_doc_contract_test.exs`; preview tests for the static_preview sweep | 06 |
| 2. Copy and stories follow the glossary | SWP-02 | Updated LiveView tests; banned-word check in the render walker | 05 |
| 2. Saved-result title is 24px from the token scale | SWP-04 | `style_contract_test.exs`, style byte lock | 07 |
| 3. Only writer statuses; coherent records | SWP-03 | Fixture and demo-seed coherence tests | 07 |
| 4. Missing story or stale pending entry fails a test | CAT-01 | `storybook_coverage_test.exs`, four failure modes on made-up inputs, one temporary real component | 08 |
| 5. Every story renders in both themes at 390px | CAT-05 | `operator-storybook-render.spec.ts` with an injected-fault self-check | 01 |

| Carried item | Proof | Plan |
|---|---|---|
| Messages offer a command only where the page does (W-a) | `finding_message_holds_test.exs`, one case per hold kind and by-hand reason | 02 |
| Following a message never doubles records (W-b) | `fix_matrix_messages_test.exs` runs every printed command; executed-command floor | 03 |
| No fix starts storing a hidden value (W-d, W-c) | Matrix with the unmask allowance removed; generator-body reader test | 04 |
| Overlap sentence says what to do (W-e) | Coverage LiveView and message tests | 04 |
| Partitions within 480 s | Weight rows in three files; measured partition times | 03 |
| Disclosures stay as left across a refresh (D-16) | Server tests sending the refresh message; one mobile browser test past a real poll | 09 |
| Small deferred items (D-18) | Vendored asset equality test; updated tests | 07 |

## Decision coverage

| Decisions | Plan |
|---|---|
| D-04, D-05 | 05 |
| D-01, D-02, D-03 | 06 |
| D-06, D-07, D-08, D-09, D-18 | 07 |
| D-10, D-11, D-12 | 08 |
| D-13, D-15 | 01 |
| D-14 | 01 (no allowlist, themes), 05 (banned words) |
| D-16 | 09 |
| D-17 | 02, 03, 04 |

## Sampling

Every behaviour change is red first. After each task run that task's `<verify>` commands. Plans 02-04 run the coverage fix matrices before they finish. Plan 09 runs the phase gate.

## Phase gate

- `DB_PORT=5433 mix ci.all` (includes the partitioned suite, the example app and the browser lane).
- `DB_PORT=5433 mix verify.example_browser operator-storybook-render.spec.ts --project=mobile-chromium`, wall time recorded.
- No file under a `*-snapshots` directory changed. The only accepted browser failures are the eight known image comparisons.
- Database: `docker compose -p threadline-273` on port 5433, never 5432.

No manual-only verification. Visual captures are taken and inspected by the executor in plan 09.

Judgement calls the maintainer may want to overturn: D-02, D-07, D-11, D-13.
