---
phase: 268-fail-closed-scoped-background-export-history-and-downloads
verified: 2026-12-06T00:42:33Z
source_refreshed: 2026-12-06T00:42:33Z
status: passed
score: 7/7 must-haves verified
covered_files:
  - .planning/phases/268-fail-closed-scoped-background-export-history-and-downloads/268-01-PLAN.md
  - .planning/phases/268-fail-closed-scoped-background-export-history-and-downloads/268-01-SUMMARY.md
  - guides/integration-contracts.md
  - lib/threadline/operator_surface/auth.ex
  - lib/threadline/operator_surface/controllers/export_controller.ex
  - lib/threadline/operator_surface/export_auth_plug.ex
  - lib/threadline/operator_surface/live/export_status_live.ex
  - lib/threadline/operator_surface/live/export_status_live/components.ex
  - lib/threadline/query/export_reads.ex
  - test/threadline/integration_contracts_doc_contract_test.exs
  - test/threadline/operator_surface/controllers/export_controller_test.exs
  - test/threadline/operator_surface/exports_doc_contract_test.exs
  - test/threadline/operator_surface/live/export_status_live_test.exs
covered_digest: "v4:sha256:a15e7993cd46340926c102b2c17171187a165ec6ec36207ae0d1d4afa479703c"
behavior_unverified: 0
overrides_applied: 0
human_verification: []
re_verification:
  previous_status: passed
  previous_score: 7/7
  gaps_closed: []
  gaps_remaining: []
  regressions: []
decision_coverage:
  honored: 0
  total: 0
  not_honored: []
  skipped: true
  reason: no trackable decisions
---

# Phase 268: Fail closed scoped background export history and downloads

## 2026-12-05 current-source verification

The reviewed [Export LiveView](../../../../lib/threadline/operator_surface/live/export_status_live.ex) now composes the shared loading, empty and failure renderers. Its scope guard still runs before repository resolution and clears background history in scoped sessions. The [controller](../../../../lib/threadline/operator_surface/controllers/export_controller.ex) still returns the existing opaque not-found response before looking up or delivering a scoped background job. Fresh mounted and controller tests cover both scope guards, same-actor and nil-scope controls, scoped synchronous formats, and malformed Evidence context. The integration contract still documents the scope-persistence boundary.

EXP-06 remains satisfied. This check retains the previous scope, controller, authorization, export-read and guide owners. It adds the published-behavior Export docs test used in the focused rerun. The November report below records the original receipts.

### Fresh closeout receipts

- On isolated PostgreSQL port 5433, `mix verify.test` passed all 109 tests across the Export LiveView, Export Controller, Export docs contract and integration contract owners.
- In the example app, the Storybook story-render owner passed all 46 tests. The independent Node route and catalog owner passed all 20 tests.
- Repository formatting and whitespace checks passed. This refresh uses direct local test results and an independent source review. It does not claim a fresh full suite, mounted browser journey or hosted CI run.

## November verification baseline

The following report records the original November verification. Its source paths and story layout reflect that point in time.


**Phase Goal:** Scoped operator sessions cannot list or download actor-owned background exports that have no persisted scope identity, while unscoped actor-owned exports and scope-aware synchronous downloads retain their existing behavior.
**Verified:** 2026-11-26T05:20:26Z
**Status:** passed  
**Re-verification:** Yes — bounded current-source refresh after extracting the scoped-history presentation into a shared production fragment.

**Current-source refresh:** Inspected the working-tree diff against `6909e6bc`. The scoped branch now calls `Components.scoped_history_unavailable/1`; the component retains a status message, the mounted Timeline navigation and scoped CSV/JSON/NDJSON guidance. Its `static_preview` option defaults to false and is used only to make catalog links inert. The scope predicate, repository short-circuit, state clearing, polling suppression, queue denial and Evidence input validation are unchanged. The updated mounted assertions check the new copy and retain the no-job/no-refresh protections. The parent directly observed a fresh selected mounted run with 13 tests passing; raw task logs were removed during cleanup and were not independently reread by this verifier. The controller and integration-guide owners did not change, so their prior passing receipts remain applicable. No tests, services, browser or database operations were launched for this refresh. The canonical fingerprint now includes the shared component.

## Goal Achievement

### Observable Truths

The five roadmap success criteria and the plan's additional must-haves are covered by these seven non-duplicated truths.

| # | Truth | Status | Evidence |
|---|---|---|---|
| 1 | A non-nil host scope or export scope prevents mounted background-history reads before repo resolution/query and prevents job metadata from rendering, including for the same ActorRef. | ✓ VERIFIED | [fetch_jobs/1](../../../../lib/threadline/operator_surface/live/export_status_live.ex#L395) checks both scope assigns through [scoped_session?/1](../../../../lib/threadline/operator_surface/live/export_status_live.ex#L452) before repo resolution. The selected LiveView owner passed 13 tagged tests (35 discovered, 22 excluded); the complete LiveView file also passed 35 tests. |
| 2 | Scoped history explains that background exports are unavailable, offers scoped synchronous CSV/JSON/NDJSON, and has no futile refresh control. | ✓ VERIFIED | The mounted scoped branch calls the shared [scoped_history_unavailable/1 fragment](../../../../lib/threadline/operator_surface/live/export_status_live/components.ex#L17). The fresh selected LiveView receipt covers its updated scoped guidance, absence of job metadata, refresh and queue-ready copy, and correct refresh-handler denial. |
| 3 | A scoped HTTP request receives the existing opaque 404 before a matching-ActorRef job lookup or storage delivery. | ✓ VERIFIED | [ExportController.download/2](../../../../lib/threadline/operator_surface/controllers/export_controller.ex#L29) returns not-found on non-nil request scope before lookup. The selected controller owner passed 18 tagged tests (32 discovered, 14 excluded), including same-job positive/negative controls and lookup/storage tripwires. |
| 4 | Non-string Evidence subject_ref_json query values render the existing invalid-context state instead of raising. | ✓ VERIFIED | [parse_evidence_subject_ref/1](../../../../lib/threadline/operator_surface/live/export_status_live.ex#L629) sends only binaries to Jason and returns a validation error for other values. The selected LiveView owner covers both nested-map and list query forms; those cases were added after the review reproduced the prior crash. |
| 5 | Nil scope remains explicitly unscoped with a configured callback; identifiable actors retain their own history/downloads, while other or absent actors retain denial behavior. | ✓ VERIFIED | Production scope predicates use non-nil checks. The selected LiveView and controller owners retain nil-scope tripwire/ownership controls, anonymous-actor denial, and unscoped download protections; both selections passed. |
| 6 | Scoped synchronous CSV, JSON and NDJSON remain filtered through the existing host scope, and scoped background creation remains disabled. | ✓ VERIFIED | Existing controller dispatch still passes scope and scope_query_fn to ExportReads; the selected controller owner exercises all three formats. The selected LiveView owner exercises scoped creation denial for both scope assigns. |
| 7 | Integration guidance and its contract test explain that job scope is not persisted, without adding schema, queue, worker, route or public API changes. | ✓ VERIFIED | [guides/integration-contracts.md](../../../../guides/integration-contracts.md) describes the limitation and synchronous alternative; its existing contract owner passed 9 tests. The phase diff contains no schema, queue, worker, route or public API changes. |

**Score:** 7/7 truths verified (0 present, behavior-unverified).

### Required Artifacts

The verify.artifacts check passed all six declared artifacts; each exists and is substantive.

| Artifact | Expected | Status | Details |
|---|---|---|---|
| lib/threadline/operator_surface/live/export_status_live.ex | Shared fail-closed history path and scoped state | ✓ VERIFIED | Both scope checks precede repository resolution; scoped state has distinct guidance and suppresses queue-ready copy. |
| lib/threadline/operator_surface/controllers/export_controller.ex | Protected download scope guard | ✓ VERIFIED | Non-nil request scope exits through the existing not-found response before lookup/delivery. |
| test/threadline/operator_surface/live/export_status_live_test.exs | Mounted denial and compatibility proof | ✓ VERIFIED | Tagged tests cover scope, ordering, refresh, malformed query shapes, nil-scope, and actor behavior. |
| test/threadline/operator_surface/controllers/export_controller_test.exs | Download denial and synchronous compatibility proof | ✓ VERIFIED | Tagged tests include lookup/storage tripwires, anonymous denial, and three scoped formats. |
| guides/integration-contracts.md | Host scope persistence limitation | ✓ VERIFIED | The existing integration guide states background scope is not persisted and documents the synchronous alternative. |
| test/threadline/integration_contracts_doc_contract_test.exs | Durable guide assertions | ✓ VERIFIED | The existing owner asserts the scope limitation, nil-scope behavior and synchronous alternatives. |

**Artifacts:** 6/6 verified.

The added `live/export_status_live/components.ex` fragment is substantive and wired from the mounted scoped branch. It renders no job rows or actions, defaults to active mounted navigation, and does not own scope resolution or repository access. The new static screen and its catalog proof are covered separately by Phase 267.

### Key Link Verification

The verify.key-links check passed all four declared links.

| From | To | Via | Status | Details |
|---|---|---|---|---|
| lib/threadline/operator_surface/auth.ex | lib/threadline/operator_surface/live/export_status_live.ex | Scope assignments checked in shared fetch_jobs/1 | ✓ WIRED | The non-nil host and export-specific scope assigns are read by the shared path. |
| lib/threadline/operator_surface/export_auth_plug.ex | lib/threadline/operator_surface/controllers/export_controller.ex | Assigned request scope checked before job fetch/delivery | ✓ WIRED | The download guard reads threadline_scope before lookup. |
| lib/threadline/operator_surface/controllers/export_controller.ex | lib/threadline/query/export_reads.ex | Synchronous dispatch passes scope-aware options | ✓ WIRED | The current dispatch retains scope and scope_query_fn. |
| test/threadline/integration_contracts_doc_contract_test.exs | guides/integration-contracts.md | Existing documentation assertions | ✓ WIRED | The contract owner reads and asserts the guide. |

**Wiring:** 4/4 connections verified.

The additional mounted-state → shared-fragment connection was directly inspected: `:scoped_unavailable` selects `Components.scoped_history_unavailable` with the resolved `base_path`.

### Data-Flow Trace (Level 4)

| Path | Source and boundary | Status |
|---|---|---|
| Scoped background history | Either non-nil scope → `fetch_jobs/1` returns scoped-unavailable before `resolve_repo/1` → `assign_jobs/2` clears jobs/groups/counts → shared status fragment | VERIFIED — intentional no-read path, covered by selected mounted scope and refresh assertions |
| Unscoped identifiable-actor history | Resolved repo → actor-owned Ecto query → jobs/groups/counts → job history renderer | FLOWING — production query is unchanged; selected actor/nil-scope controls remain active |
| Protected download and synchronous export | Request scope guard precedes job lookup/delivery; synchronous dispatcher retains host scope options | VERIFIED — source unchanged since prior controller receipts |

### Requirements Coverage

| Requirement | Status | Blocking Issue |
|---|---|---|
| EXP-06: An operator with a non-nil host or export scope cannot list or download background export jobs; unscoped actor-owned behavior remains available. | ✓ SATISFIED | — |

**Coverage:** 1/1 requirements satisfied.

### Verification Evidence and Limits

- Current affected owner: root `MIX_ENV=test DB_HOST=127.0.0.1 DB_PORT=5433 MIX_TEST_PARTITION=261126wy7c mix test test/threadline/operator_surface/live/export_status_live_test.exs --only phase268` passed 13 selected tests (35 discovered, 22 excluded), as directly observed by the parent. The current assertions exercise the shared fragment through mounted scoped views. Raw task logs were removed during cleanup; this verifier received the exact invocation/result and inspected current source and tests, rather than independently inspecting raw output.
- Unchanged phase owners retain their prior receipts: controller 18 selected tests passed (32 discovered, 14 excluded); integration-guide contract 9 tests passed. The initial non-empty selections and receipts are recorded in 268-01-SUMMARY.md; those sources and tests are unchanged by this extraction.
- Historical bounded regression receipts: complete LiveView file 35 passed; Storybook owner 47 passed with existing fixture-module redefinition warnings; route/source owner 19 passed. They support unchanged contracts and do not claim to exercise the newly extracted fragment or new catalog state. Phase 267 records the current catalog/render receipts separately.
- The parent observed `MIX_ENV=test mix verify.format` and `git diff --check` passing after the source edits. The earlier independent standard source review is recorded in 268-REVIEW-DISPOSITION.md; this refresh inspected the bounded extraction and updated assertions for regressions.
- No full root suite, browser, screenshot, hosted CI workflow, Storybook server/preview, port-4100 preview, release, push, or publish was run. Test database access used only 127.0.0.1:5433; no connection or readiness probe targeted port 5432.

### Decision Coverage

The canonical decision-coverage query skipped with “No trackable decisions in CONTEXT.md.” Its automatic count is 0/0, not a claim that context was absent. The existing scope, ordering, nil-scope, opaque-404 and synchronous-compatibility decisions remain represented by the inspected unchanged guards and the active selected owners.

### Test Quality Audit

| Owner | Linked requirement | Strongest assertion | Verdict |
|---|---|---|---|
| Mounted Export owner | EXP-06 | Real same-ActorRef persisted rows, independent scope assignments, repo tripwire, repeated refresh and explicit forbidden output | SUFFICIENT — changed scoped helper still asserts concrete guidance and absence of private jobs/actions |
| Controller owner | EXP-06 | Lookup/storage tripwires with positive controls, exact opaque response, ownership and scoped-format values | SUFFICIENT — unchanged owner retains prior passing receipt |
| Integration-guide contract | EXP-06 | Specific integration limitation and supported alternatives | SUFFICIENT — unchanged documentation contract |

No new disabled or circular requirement test was introduced. `xit(` matches inside Elixir `on_exit` calls are cleanup hooks. Expected scope/copy assertions are authored values; they are not generated from production output.

### Probe Execution

Not applicable: this phase declares no runnable probe script or PASS-marker contract. No probe was substituted for mounted or controller evidence.

### Anti-Patterns Found

None in the bounded extraction and test diff. No unresolved TBD/FIXME/XXX marker, hollow production fragment or bypass of the scoped no-read branch was found. The prior review's fixed findings remain recorded in its disposition.

### Advisory (New Scope, Unevidenced)

None.

### Human Verification Required

None — every Phase 268 claim is behaviorally covered by the selected local owners or the checked source-bound documentation contract. The separate milestone design-feedback handoff is outside this phase and remains governed by its existing preview stop.

### Gaps Summary

**No gaps found.** Phase goal achieved. Ready to complete Phase 268; this does not archive or close milestone v1.55.

