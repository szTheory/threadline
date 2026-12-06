# Phase 268: Fail closed scoped background export history and downloads — Context

**Gathered:** 2026-11-26
**Status:** Ready for planning
**Source:** PRD Express Path (`268-PRD.md`)

<domain>
## Phase Boundary

Close the scoped-session access path to actor-owned background Export jobs that have no persisted scope identity. Scoped LiveView sessions cannot list job history; scoped protected-download requests cannot retrieve generated files. Preserve unscoped actor-owned jobs and scope-aware synchronous downloads. This phase adds no scope persistence or async-scope support.

</domain>

<decisions>
## Implementation Decisions

### Scoped history and download behavior
- A non-nil `threadline_scope` or `threadline_export_scope` prevents the Export LiveView from querying or rendering background job history.
- The scoped history message directs operators to a scoped synchronous CSV, JSON, or NDJSON download; it does not offer a refresh action that cannot resolve the limitation.
- A non-nil request `threadline_scope` makes the protected background download return the existing `404 Export not found` response, including when the ActorRef matches the job owner.
- Retain the current ActorRef ownership, readiness, expiry, and storage checks for unscoped downloads.

### Compatibility and proof
- Preserve scoped synchronous exports, which continue applying `threadline_scope` and `scope_query_fn`.
- A configured `scope_query_fn` with `scope: nil` remains unscoped as documented; do not use callback presence alone to deny background-job access.
- Keep scoped background-job creation disabled.
- Add mounted tests for same-ActorRef scoped history and download denial, plus unscoped regression behavior and no-query/no-delivery ordering.
- Update the integration documentation to state that background jobs have no persisted scope and are unavailable to scoped sessions.

### Scope boundary
- Do not add a scope column, serialize opaque host scope values, alter queue or worker inputs, change public API/route contracts, or implement scoped asynchronous export support.
- The agent's Discretion: choose the smallest existing LiveView state/render pattern, the most reliable no-query proof in the existing test setup, and task grouping that keeps failure evidence local.

</decisions>

<canonical_refs>
## Canonical References

### Requirements and phase scope
- `.planning/REQUIREMENTS.md` — EXP-06 and the current v1.55 traceability map.
- `.planning/ROADMAP.md` — Phase 268 goal, success criteria, and explicit scope boundary.
- `.planning/phases/268-fail-closed-scoped-background-export-history-and-downloads/268-PRD.md` — source finding, acceptance criteria, locked scope, and provenance.

### Production behavior and existing proof
- `lib/threadline/operator_surface/live/export_status_live.ex` — Export history reads, scope-gated queueing, and current job-state rendering.
- `lib/threadline/operator_surface/auth.ex` — mount-time `threadline_scope` and `threadline_export_scope` assignment.
- `lib/threadline/operator_surface/export_auth_plug.ex` — HTTP request authorization and scope assignment.
- `lib/threadline/operator_surface/controllers/export_controller.ex` — background download ownership and scope-aware synchronous export dispatch.
- `lib/threadline/governance/export_job.ex` — persisted ExportJob fields; no scope identity.
- `test/threadline/operator_surface/live/export_status_live_test.exs` — mounted history and existing scoped queue-denial cases.
- `test/threadline/operator_surface/controllers/export_controller_test.exs` — protected download, actor ownership, and scoped synchronous export cases.
- `guides/integration-contracts.md` — host scope contract and current background download contract.

</canonical_refs>

<specifics>
## Specific Ideas

Use the existing not-found contract to avoid disclosing whether a job exists. Source review should confirm the scoped guard happens before a background-job read or storage delivery. Keep the default scope semantics aligned with the documented example where admins return `:ok` while a scope callback remains configured.

</specifics>

<deferred>
## Deferred Ideas

- Safely enabling scoped background exports requires a stable host-owned scope identity, persisted and checked at job creation/list/download, and worker-time scope re-resolution with the host query predicate. Existing legacy jobs have no scope to recover and require conservative handling.
- JWT/OAuth, an agent-facing CLI/API, and LLM repair authority remain future direction recorded in `.planning/seeds/SEED-261125-gbu-llm-agent-cli-and-api.md`.

</deferred>

---

*Phase: 268-fail-closed-scoped-background-export-history-and-downloads*
*Context gathered: 2026-11-26 via PRD Express Path*
