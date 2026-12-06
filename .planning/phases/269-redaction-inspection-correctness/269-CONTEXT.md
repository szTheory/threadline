# Phase 269 — Redaction inspection correctness

**Scope selected:** 2026-12-05

## Reproduced behavior

A database-free run called `TriggerSQL.install_function_for_table/2` for the same table with `store_changed_from: true` and zero, one, then two excluded fields. Each generated definition and its matching configuration were passed to `RedactionPresenter.build_report/2`.

| Configured exclusions | Reported status |
| --- | --- |
| Zero | `:config_matches_deployed` |
| One | `:config_matches_deployed` |
| Two | `:could_not_introspect` |

The two-exclusion case reported “Deployed trigger SQL contained ambiguous redaction fragments.” This reproduces an inspection false negative. The experiment compared definitions and did not execute a trigger or establish a capture failure.

## Delivery boundary

Start with the existing presenter owner and generator-backed regression fixtures. Check each supported generated form where the exclusion policy is valid. Retain distinct drift and unreadable outcomes and the existing safeguards for unsupported or genuinely ambiguous definitions. A database or browser run is unnecessary for the pure comparison regression. Shared port 5432 remains off limits.

- [Original finding](../../seeds/SEED-009-redaction-presenter-multiple-exclusions.md)
- [Presenter](../../../lib/threadline/policy/redaction_presenter.ex)
- [Trigger SQL generator](../../../lib/threadline/capture/trigger_sql.ex)
- [Presenter tests](../../../test/threadline/policy/redaction_presenter_test.exs)
