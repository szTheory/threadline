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

The follow-up repeated the comparison with the generated PL/pgSQL bodies. Global
and per-table triggers reported a match for zero or one exclusion wherever the
generator supports that combination. Both forms reported unreadable for two.
The per-table result was the same with `store_changed_from` on and off. The
generator emits the full exclusion list once per INSERT and UPDATE branch.
The presenter currently looks for adjacent duplicate fragments across the whole
body, so it rejects both branches of a correct two-field policy. The body form
matches what the production query reads from `pg_proc.prosrc`.
[PostgreSQL catalog reference](https://www.postgresql.org/docs/15/catalog-pg-proc.html).

## Delivery boundary

Start with the existing presenter owner and generator-backed regression fixtures.
Include at least one actual generated function body, both supported generator
forms, genuine configured-versus-deployed drift, and a control where INSERT and
UPDATE disagree. Keep agreement between branches meaningful even when aggregate
field counts look valid. Preserve other parser guards. Load the focused ExUnit
file without app startup because the standard root test helper opens and
migrates a PostgreSQL test database.
A browser run is unnecessary for the pure comparison regression. Shared port
5432 remains off limits.

- [Original finding](../../../seeds/SEED-009-redaction-presenter-multiple-exclusions.md)
- [Presenter](../../../../lib/threadline/policy/redaction_presenter.ex)
- [Trigger SQL generator](../../../../lib/threadline/capture/trigger_sql.ex)
- [Presenter tests](../../../../test/threadline/policy/redaction_presenter_test.exs)
