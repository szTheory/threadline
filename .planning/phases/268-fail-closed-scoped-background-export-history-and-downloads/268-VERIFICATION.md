---
phase: 268-fail-closed-scoped-background-export-history-and-downloads
verified: 2026-11-26T04:23:33Z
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
  - lib/threadline/query/export_reads.ex
  - test/threadline/integration_contracts_doc_contract_test.exs
  - test/threadline/operator_surface/controllers/export_controller_test.exs
  - test/threadline/operator_surface/live/export_status_live_test.exs
covered_digest: "v4:sha256:d704adea9ccc28a53189669c2207673a0558ddd062996927f657f8a487b9826f"
behavior_unverified: 0
overrides_applied: 0
human_verification: []
---

# Phase 268: Fail closed scoped background export history and downloads

**Phase Goal:** Scoped operator sessions cannot list or download actor-owned background exports that have no persisted scope identity, while unscoped actor-owned exports and scope-aware synchronous downloads retain their existing behavior.
**Verified:** 2026-11-26T04:23:33Z  
**Status:** passed  
**Re-verification:** No — initial verification.

## Goal Achievement

### Observable Truths

The five roadmap success criteria and the plan's additional must-haves are covered by these seven non-duplicated truths.

| # | Truth | Status | Evidence |
|---|---|---|---|
| 1 | A non-nil host scope or export scope prevents mounted background-history reads before repo resolution/query and prevents job metadata from rendering, including for the same ActorRef. | ✓ VERIFIED | [fetch_jobs/1](../../../lib/threadline/operator_surface/live/export_status_live.ex#L395) checks both scope assigns through [scoped_session?/1](../../../lib/threadline/operator_surface/live/export_status_live.ex#L452) before repo resolution. The selected LiveView owner passed 13 tagged tests (35 discovered, 22 excluded); the complete LiveView file also passed 35 tests. |
| 2 | Scoped history explains that background exports are unavailable, offers scoped synchronous CSV/JSON/NDJSON, and has no futile refresh control. | ✓ VERIFIED | Production guidance is rendered in the scoped state at [export_status_live.ex](../../../lib/threadline/operator_surface/live/export_status_live.ex#L86). The selected LiveView owner asserts scoped guidance, absence of refresh and queue-ready copy, and correct refresh-handler denial. |
| 3 | A scoped HTTP request receives the existing opaque 404 before a matching-ActorRef job lookup or storage delivery. | ✓ VERIFIED | [ExportController.download/2](../../../lib/threadline/operator_surface/controllers/export_controller.ex#L29) returns not-found on non-nil request scope before lookup. The selected controller owner passed 18 tagged tests (32 discovered, 14 excluded), including same-job positive/negative controls and lookup/storage tripwires. |
| 4 | Non-string Evidence subject_ref_json query values render the existing invalid-context state instead of raising. | ✓ VERIFIED | [parse_evidence_subject_ref/1](../../../lib/threadline/operator_surface/live/export_status_live.ex#L629) sends only binaries to Jason and returns a validation error for other values. The selected LiveView owner covers both nested-map and list query forms; those cases were added after the review reproduced the prior crash. |
| 5 | Nil scope remains explicitly unscoped with a configured callback; identifiable actors retain their own history/downloads, while other or absent actors retain denial behavior. | ✓ VERIFIED | Production scope predicates use non-nil checks. The selected LiveView and controller owners retain nil-scope tripwire/ownership controls, anonymous-actor denial, and unscoped download protections; both selections passed. |
| 6 | Scoped synchronous CSV, JSON and NDJSON remain filtered through the existing host scope, and scoped background creation remains disabled. | ✓ VERIFIED | Existing controller dispatch still passes scope and scope_query_fn to ExportReads; the selected controller owner exercises all three formats. The selected LiveView owner exercises scoped creation denial for both scope assigns. |
| 7 | Integration guidance and its contract test explain that job scope is not persisted, without adding schema, queue, worker, route or public API changes. | ✓ VERIFIED | [guides/integration-contracts.md](../../../guides/integration-contracts.md) describes the limitation and synchronous alternative; its existing contract owner passed 9 tests. The phase diff contains no schema, queue, worker, route or public API changes. |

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

### Key Link Verification

The verify.key-links check passed all four declared links.

| From | To | Via | Status | Details |
|---|---|---|---|---|
| lib/threadline/operator_surface/auth.ex | lib/threadline/operator_surface/live/export_status_live.ex | Scope assignments checked in shared fetch_jobs/1 | ✓ WIRED | The non-nil host and export-specific scope assigns are read by the shared path. |
| lib/threadline/operator_surface/export_auth_plug.ex | lib/threadline/operator_surface/controllers/export_controller.ex | Assigned request scope checked before job fetch/delivery | ✓ WIRED | The download guard reads threadline_scope before lookup. |
| lib/threadline/operator_surface/controllers/export_controller.ex | lib/threadline/query/export_reads.ex | Synchronous dispatch passes scope-aware options | ✓ WIRED | The current dispatch retains scope and scope_query_fn. |
| test/threadline/integration_contracts_doc_contract_test.exs | guides/integration-contracts.md | Existing documentation assertions | ✓ WIRED | The contract owner reads and asserts the guide. |

**Wiring:** 4/4 connections verified.

### Requirements Coverage

| Requirement | Status | Blocking Issue |
|---|---|---|
| EXP-06: An operator with a non-nil host or export scope cannot list or download background export jobs; unscoped actor-owned behavior remains available. | ✓ SATISFIED | — |

**Coverage:** 1/1 requirements satisfied.

### Verification Evidence and Limits

- Phase owners: LiveView 13 selected tests passed (35 discovered, 22 excluded); controller 18 selected tests passed (32 discovered, 14 excluded); integration-guide contract 9 tests passed. The non-empty counts and receipts are recorded in 268-01-SUMMARY.md.
- Bounded regression owners: complete LiveView test file, 35 tests passed; Storybook contract test file, 47 tests passed with existing fixture-module redefinition warnings; route/source inventory owner, 19 tests passed. These checks are recorded as local file-level regressions, not a full suite or browser run.
- mix verify.format and git diff --check passed. The independent standard source review is clean; its three prior findings are recorded as fixed in 268-REVIEW-DISPOSITION.md.
- No full root suite, browser, screenshot, hosted CI workflow, Storybook server/preview, port-4100 preview, release, push, or publish was run. Test database access used only 127.0.0.1:5433; no connection or readiness probe targeted port 5432.

### Anti-Patterns Found

None. The fresh source review found no remaining correctness, security or maintainability findings.

### Human Verification Required

None — every Phase 268 claim is behaviorally covered by the selected local owners or the checked source-bound documentation contract. The separate milestone design-feedback handoff is outside this phase and remains governed by its existing preview stop.

### Gaps Summary

**No gaps found.** Phase goal achieved. Ready to complete Phase 268; this does not archive or close milestone v1.55.

