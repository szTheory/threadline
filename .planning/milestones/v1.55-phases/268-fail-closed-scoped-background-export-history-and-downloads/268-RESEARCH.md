---
phase: 268-fail-closed-scoped-background-export-history-and-downloads
researched: 2026-11-26
confidence: high
---

# Phase 268 Research: Fail Closed Scoped Background Export History and Downloads

## User Constraints

- A non-nil `threadline_scope` or `threadline_export_scope` prevents the Export LiveView from querying or rendering background job history.
- The scoped history message directs operators to scoped synchronous CSV, JSON, or NDJSON downloads; it does not offer a refresh action that cannot resolve the limitation.
- A non-nil request `threadline_scope` makes the protected background download return the existing `404 Export not found` response, including when the ActorRef matches the job owner.
- Retain the current ActorRef ownership, readiness, expiry, and storage checks for unscoped downloads.
- Preserve scoped synchronous exports, which continue applying `threadline_scope` and `scope_query_fn`.
- A configured `scope_query_fn` with `scope: nil` remains unscoped as documented; do not use callback presence alone to deny background-job access.
- Keep scoped background-job creation disabled.
- Add mounted tests for same-ActorRef scoped history and download denial, plus unscoped regression behavior and no-query/no-delivery ordering.
- Update the integration documentation to state that background jobs have no persisted scope and are unavailable to scoped sessions.
- Do not add a scope column, serialize opaque host scope values, alter queue or worker inputs, change public API/route contracts, or implement scoped asynchronous export support.
- The agent's Discretion: choose the smallest existing LiveView state/render pattern, the most reliable no-query proof in the existing test setup, and task grouping that keeps failure evidence local.
- Safely enabling scoped background exports requires a stable host-owned scope identity, persisted and checked at job creation/list/download, and worker-time scope re-resolution with the host query predicate. Existing legacy jobs have no scope to recover and require conservative handling.
- JWT/OAuth, an agent-facing CLI/API, and LLM repair authority remain future direction recorded in `.planning/seeds/SEED-261125-gbu-llm-agent-cli-and-api.md`.

## Finding and Recommendation

The current background-job path uses ActorRef as its only ownership boundary. ActorRef identifies the initiating actor, not the current host scope. `ExportJob` does not persist a scope identity, so Threadline cannot prove that a generated file belongs to a scoped request. **Recommended implementation:** fail closed before the LiveView job query and before the protected download fetch/delivery when the corresponding current scope is non-nil. Preserve the existing unscoped behavior. Treat full scope-aware async export as a separate design requiring a stable host-owned identity and worker-side scope re-resolution.

This affects adopters that authorize scoped Export access and can reuse an identifiable ActorRef across scopes. The example host currently denies Export capability to scoped support operators; that limits example-host reachability but does not remove the generic integration risk.

## Verified Source Facts

- `Auth.on_mount/4` assigns `threadline_scope` from `authorize_fn` results; `:ok`/`true` map to nil, while `{:ok, scope}` retains its value. Export capability authorization similarly assigns `threadline_export_scope` (`lib/threadline/operator_surface/auth.ex:97-145,242-271`).
- `ExportAuthPlug.call/2` assigns the current request scope from the export or general authorization callback (`lib/threadline/operator_surface/export_auth_plug.ex:22-54`).
- `ExportStatusLive.mount/3` calls `fetch_jobs/1`. The current query filters `ExportJob` by `actor_ref` only, then reads from the repository (`lib/threadline/operator_surface/live/export_status_live.ex:28-46,384-409`). Existing enqueue code already refuses background creation when either scope is non-nil (`:74-86`).
- The LiveView currently renders generic read errors with a Refresh action and renders job history when present (`lib/threadline/operator_surface/live/export_status_live.ex:208-241`). Use a distinct scope-unavailable branch or equivalent copy without a retry affordance.
- `ExportController.download/2` fetches by UUID, then checks ActorRef ownership before delivery. It returns the existing 404 on ownership mismatch (`lib/threadline/operator_surface/controllers/export_controller.ex:28-68`). A scope guard can short-circuit before DB lookup and storage delivery.
- Synchronous export dispatch passes both `threadline_scope` and `threadline_scope_query_fn` into `ExportReads` (`lib/threadline/operator_surface/controllers/export_controller.ex:169-205`).
- `ExportJob` persists status, query params, actor reference, file/error/timestamp fields, but no scope field (`lib/threadline/governance/export_job.ex:12-22`).
- The integration contract explicitly says a configured `scope_query_fn` with `scope: nil` remains unscoped and is not called; this supports unscoped admins on mounts that also configure the callback (`guides/integration-contracts.md:224-234`). Do not deny merely because the callback is configured.

## Existing Test Owners and Patterns

- `test/threadline/operator_surface/live/export_status_live_test.exs` has mounted coverage for scoped enqueue denial (`573-609`) and actor-owned history visibility/filtering (`611-648`). Add same-ActorRef scoped-session history denial to this owner. The current export test router supports setting `:test_operator_scope` and `:test_allow_exports` to exercise general and export-specific scopes.
- `test/threadline/operator_surface/controllers/export_controller_test.exs` owns `/audit/exports/download/:job_id`: valid delivery is covered at `522-549`, mismatched ActorRef denial at `622-647`, and scoped synchronous exports at `874-885`. Add a matching-ActorRef request with non-nil server-auth scope and assert 404/no storage delivery. Preserve existing unscoped delivery proof.
- Add a `:phase268` tag to new tests if needed so focused owners can select the new cases without running unrelated tests. Source-order review should confirm the LiveView scope check precedes repo resolution/query and the controller check precedes fetch/delivery.
- Docs owner: `guides/integration-contracts.md`, adjacent to the actor-owned background download contract at `332-336`.

## Standard Stack and Implementation Pattern

- Keep the guard in the existing LiveView `fetch_jobs/1` path so initial mount and scheduled refresh share the same fail-closed behavior.
- Keep the HTTP guard in `ExportController.download/2`, using the scope assigned by `ExportAuthPlug`; do not infer access from a hidden link or the LiveView.
- Use the existing `404 Export not found` response for scoped downloads, and avoid touching the storage adapter on that path.
- Use existing HTML/LiveView state patterns and current repository test helpers. No dependency, schema, queue, worker, or router change is warranted.

## Common Pitfalls

- Guarding only the rendered link still leaves the protected route directly callable.
- Keeping actor equality without checking request scope leaves same-ActorRef cross-scope disclosure.
- Filtering only by current scope is impossible because old jobs contain no scope identity; denying scoped history/download is the bounded safe behavior.
- Checking only `threadline_scope` in the LiveView misses export-specific scopes. Checking only `threadline_export_scope` misses general host scope.
- Treating the presence of `scope_query_fn` as scoped would break documented unscoped admins; `scope: nil` is deliberately unscoped.
- Reusing the generic history-read error message would suggest refresh can resolve a policy restriction.
- A 404 test that only checks the response may miss a storage adapter call; retain source-order review or an observable no-delivery assertion.

## Validation Architecture

The claim is mounted request behavior, so use the existing LiveView and controller integration owners. Add precise same-ActorRef scope cases and unscoped regressions, then run only the tagged Phase 268 tests in a fresh partition on the task-owned PostgreSQL port 5433. Follow with the source-contract/format checks and review the affected owner files. The 5432 stop remains absolute; do not run a default database readiness command.

The prior Phase 267 receipts are useful owner-path references, not fresh Phase 268 proof. No test, app, or database suite was run while producing this research.

## Spec-less Edge Probe and Dispositions

The phase has no `SPEC.md`, so the required spec-less edge probe ran against EXP-06 and returned four generic unresolved categories: adjacency, empty/null input, ordering, and concurrency. The planning output must retain these as explicit assumptions/dispositions rather than silently dropping them:

- **Adjacency:** the requirement is a binary authorization decision; no adjacent/overlapping range semantics exist in this phase. Keep this as a flagged non-applicable assumption and do not invent one.
- **Empty/null:** `scope: nil` stays explicitly unscoped per `integration-contracts.md:226-231`; an absent/non-identifiable ActorRef continues to make history unavailable and downloads not-found. Verify the existing actorless cases remain covered.
- **Ordering:** preserve the existing `inserted_at DESC` query for unscoped history. Tie ordering is not strengthened by this phase; it cannot affect the pre-query scoped denial.
- **Concurrency:** each HTTP request and LiveView mount uses the scope resolved for that authorization event. No cross-request mutable scope or worker guarantee is added; jobs created unscoped remain unavailable from scoped reads/downloads.

The first edge-probe shell wrapper produced the complete report but then failed because zsh treats `status` as a read-only special variable. Its task-owned temporary input was removed; a corrected wrapper reran the same probe with exit code 0. No source or test files were touched by either invocation.

## Research Execution Note

The first researcher attempt accidentally invoked bare `pg_isready`, which defaults to the prohibited shared port 5432. The agent reported it was a readiness-only probe and ran no SQL queries or mutations; it later reported 5433 accepting, but that check is not used as evidence here and was not repeated. The agent was stopped before completing a research artifact. This note was reconstructed from the completed independent security and compatibility reports plus direct source/test reads. Preserve the explicit 5432 stop.

## Project Constraints (from AGENTS.md)

- Preserve the three-layer model and keep `ActorRef` distinct from operator identity.
- Authorization/scope remain host-owned; do not introduce a policy DSL or public API without a deliberate decision.
- Use canonical verification entrypoints and exact selected tests; launch app/test work in managed background sessions.
- Before a DB-backed check, verify the intended isolated DB, port, and capacity; never contact shared port 5432. Keep test attempts, partitions, and receipts attributable.
- Do not query the export-cleanup table merely to count rows. Do not alter or restart the stopped port-4100 Storybook preview.
- Zero human verification by default; use mounted tests and independent review for the behavior and judgment claims.

