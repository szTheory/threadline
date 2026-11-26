---
phase: 268-fail-closed-scoped-background-export-history-and-downloads
plan: "01"
subsystem: api
tags: [elixir, phoenix-liveview, ecto, postgres, export, authorization]

# Dependency graph
requires: []
provides:
  - Fail-closed scoped Export history and protected-download access
  - Preserved nil-scope actor ownership and scoped synchronous export contracts
  - Integration guidance for background jobs without persisted scope identity
affects: [Export, operator authorization, integration contracts]

# Plan commit ledger (#3968)
commits: 9
plan_head_before: 7ffc51f3e5a5ae8e3f6bd71c071586b8729b29ce
plan_head_after: b6c26667e0e136e56d031e6c5cda6d1522be20c8

# Actuals (#2632), chars/4 over the six planned implementation/test/docs files
actuals:
  tokens: 6245
  tasks: 3
  commits: 9

# Tech tracking
tech-stack:
  added: []
  patterns:
    - Scope checks run in the shared history read path before repository resolution.
    - Protected background downloads return the existing opaque not-found response before lookup or storage access.
key-files:
  created: []
  modified:
    - lib/threadline/operator_surface/live/export_status_live.ex
    - test/threadline/operator_surface/live/export_status_live_test.exs
    - lib/threadline/operator_surface/controllers/export_controller.ex
    - test/threadline/operator_surface/controllers/export_controller_test.exs
    - guides/integration-contracts.md
    - test/threadline/integration_contracts_doc_contract_test.exs
key-decisions:
  - "Either non-nil LiveView scope makes background history unavailable; nil scope remains explicitly unscoped even when a callback is configured."
  - "A non-nil HTTP scope receives the existing opaque 404 before repository, UUID, or storage work; unscoped actor-owned delivery remains unchanged."
  - "Scope persistence, worker and queue changes, schemas, routes, public APIs, and scoped async exports remain outside this plan."
patterns-established:
  - "Guard the shared fetch_jobs path so initial mount, manual refresh, and timer refresh use the same scope rule."
  - "Use observable repository and storage tripwires with positive controls for authorization-order tests."
requirements-completed: [EXP-06]
coverage:
  - id: D1
    description: Scoped Export history is hidden before repository access and offers a scoped synchronous alternative without a refresh action.
    requirement: EXP-06
    verification:
      - kind: integration
        ref: "MIX_ENV=test DB_HOST=127.0.0.1 DB_PORT=5433 MIX_TEST_PARTITION=26802 mix test test/threadline/operator_surface/live/export_status_live_test.exs --only phase268 — 13 selected, 0 failures (35 discovered, 22 excluded)"
        status: pass
    human_judgment: false
  - id: D2
    description: Scoped background downloads fail closed before job lookup or storage access while unscoped ownership and scoped synchronous formats remain protected.
    requirement: EXP-06
    verification:
      - kind: integration
        ref: "MIX_ENV=test DB_HOST=127.0.0.1 DB_PORT=5433 MIX_TEST_PARTITION=26803 mix test test/threadline/operator_surface/controllers/export_controller_test.exs --only phase268 — 18 selected, 0 failures (32 discovered, 14 excluded)"
        status: pass
    human_judgment: false
  - id: D3
    description: The integration guide and contract test describe missing persisted scope identity, scoped denial, nil-scope behavior, and synchronous alternatives.
    requirement: EXP-06
    verification:
      - kind: unit
        ref: "MIX_ENV=test DB_HOST=127.0.0.1 DB_PORT=5433 MIX_TEST_PARTITION=26804 mix test test/threadline/integration_contracts_doc_contract_test.exs — 9 tests, 0 failures"
        status: pass
      - kind: other
        ref: "mix verify.format — pass"
        status: pass
    human_judgment: false

# Metrics
duration: "not measured"
completed: 2026-11-26
status: complete
---

# Phase 268 Plan 01: Scoped Background Export History and Downloads Summary

**Scoped Export sessions now fail closed before background history reads or downloads, while unscoped actor-owned jobs and scoped synchronous formats remain available.**

## Performance

- **Duration:** Not measured; the plan start timestamp was not captured.
- **Started:** Not recorded.
- **Completed:** 2026-11-26
- **Tasks:** 3
- **Files modified:** 6 planned implementation, test, and guide files.

## Accomplishments

- The LiveView checks both general and Export-specific scope before repository resolution or query, clears job state, stops history polling, and shows a Timeline path to scoped CSV, JSON, and NDJSON.
- The protected download controller returns the existing `404 Export not found` for scoped requests before repo resolution, UUID parsing, job lookup, or storage access.
- Mounted and controller tests retain unscoped actor ownership and scoped synchronous filtering; the integration contract now explains that background jobs do not persist host scope identity.

## Task Commits

Task 1 — Deny scoped history:

- `4dd2b3ff` — test(268-01): deny scoped export history access (RED)
- `aa80c163` — fix(268-01): block scoped export history reads (GREEN)
- `e718979a` — test(268-01): exercise export scope refresh denial
- `b6c26667` — test(268-01): assert scoped history hides job details

Task 2 — Block scoped downloads:

- `64261688` — test(268-01): prove scoped export download denial (RED)
- `c5ccc5a2` — fix(268-01): deny scoped background downloads (GREEN)
- `5465cb4a` — test(268-01): pair nil and scoped download controls

Task 3 — Lock the integration contract:

- `b335e397` — test(268-01): lock scoped export integration contract (RED)
- `e3135c4a` — docs(268-01): document scoped background export limits (GREEN)

The measured nine plan commits span `plan_head_before` `7ffc51f3e5a5ae8e3f6bd71c071586b8729b29ce` through `plan_head_after` `b6c26667e0e136e56d031e6c5cda6d1522be20c8`. The execution-summary writeback is separate from that count.

## Verification

- Task 1 final selected owner: partition `26802`, **13 selected tests, 0 failures (35 discovered, 22 excluded)**. Covers both scope assigns on mount and refresh, same-ActorRef hiding, no repository query, no job metadata or queue-ready summary, no scoped polling, scoped queue denial, nested/list Evidence query rejection, actorless and empty history, and unscoped actor-owned history.
- Task 2 final selected owner: partition `26803`, **18 selected tests, 0 failures (32 discovered, 14 excluded)**. Covers an unscoped positive control followed by the same job under scope, no lookup or storage callback, opaque 404 for malformed scoped IDs, unscoped ownership/readiness/expiry/storage protections, anonymous actor denial, and scoped CSV/JSON/NDJSON filtering.
- Task 3 final documentation owner: partition `26804`, **9 tests, 0 failures**. Covers the persisted-scope limitation, nil-scope semantics, synchronous alternatives, and existing authorization fallback contracts.
- `mix verify.format`: passed after the final planned source and test changes.
- `git diff --check`: passed.
- No full root suite, browser, screenshot, hosted CI workflow, Storybook server/preview, port-4100 preview, release, push, or publish was run. The bounded Storybook contract test file is recorded separately below. No direct connection or readiness probe targeted port 5432; selected test DB connections targeted `127.0.0.1:5433`.
- Read-only capacity checks on the selected database endpoint reported 94 free connections before the final owner runs. The test helper created and migrated task-owned partitions as needed.

### TDD evidence

- **Task 1 RED:** the owner discovered 35 tests, excluded 23, and ran 12 selected tests; three scoped behavior assertions failed. **GREEN:** those 12 selected tests passed after the guard, then again after refresh, hidden-metadata, and scoped-context wording refinements. A review follow-up then reproduced the Evidence query crash in a 13-test selection (35 discovered, 22 excluded); the non-binary guard made all 13 pass.
- **Task 2 RED:** the owner discovered 33 tests, excluded 15, and ran 18 selected tests; three assertions failed on scoped denial, malformed-ID handling, and source order. An earlier green receipt also selected 18 of 33. After pairing the nil-scope and scoped checks against the same job ID, 17 of 32 discovered tests were selected and passed. Code review then found the anonymous-actor regression was untagged; tagging it selected 18 tests, and the final owner passed with 32 discovered and 14 excluded.
- **Task 3 RED:** the documentation owner ran 9 tests; the new assertion failed because the scope-identity guidance was absent. After adding the guide text, a first run exposed a line-wrap-sensitive test assertion; whitespace normalization fixed the assertion and the final 9-case owner passed.

## Files Created/Modified

- `lib/threadline/operator_surface/live/export_status_live.ex` — scope guard, non-refreshable state, and polling suppression.
- `test/threadline/operator_surface/live/export_status_live_test.exs` — mounted denial, no-query, refresh, and compatibility coverage.
- `lib/threadline/operator_surface/controllers/export_controller.ex` — early scoped-request not-found guard.
- `test/threadline/operator_surface/controllers/export_controller_test.exs` — lookup/storage tripwires, same-job controls, retained download cases, and three-format scope filtering.
- `guides/integration-contracts.md` — background scope limitation and synchronous alternative.
- `test/threadline/integration_contracts_doc_contract_test.exs` — durable documentation assertions.

## Decisions Made

- Nil scope remains explicitly unscoped, even when `scope_query_fn` is configured; callback presence alone does not grant or deny job access.
- ActorRef remains distinct from host scope. Since jobs do not persist scope identity, scoped sessions cannot safely inspect their history or retrieve their files.
- No schema, worker, queue, route, public API, dependency, or async-scope capability changed.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Test contract bug] Made the guide assertion insensitive to Markdown line wrapping**
- **Found during:** Task 3 (integration contract)
- **Issue:** The guide text matched the intended contract but a line break made a new `String.contains?/2` assertion fail.
- **Fix:** Normalize whitespace in the guide text before asserting the contract phrases.
- **Files modified:** `test/threadline/integration_contracts_doc_contract_test.exs`
- **Verification:** The exact documentation owner passed with 9 tests and 0 failures; `mix verify.format` passed.
- **Committed in:** `e3135c4a` (together with the guide update)

**Total deviations:** 1 auto-fixed (Rule 1).
**Impact on plan:** The fix corrected a brittle assertion; product scope and implementation stayed as approved.

## Review Follow-Up

The independent source review identified two warnings and one pre-existing malformed-input crash, all fixed before final verification:

- Tagged the anonymous-owned download denial regression so the `--only phase268` controller selection includes the non-identifiable ActorRef case.
- Suppressed the queue-oriented workflow summary in scoped sessions, including when valid Timeline or Evidence context is carried to Export. Scoped Timeline links and the scoped-history guidance remain available.
- Restricted Evidence `subject_ref_json` decoding to string values; nested-map and list-shaped values now render the existing invalid-context state. Added both malformed shapes to the mounted regression owner and recorded T-268-04 in the phase threat register.
- Re-ran the LiveView owner: 13 selected tests passed (35 discovered, 22 excluded). Re-ran the controller owner: 18 selected tests passed (32 discovered, 14 excluded). `mix verify.format` and `git diff --check` passed after these changes.
- Final bounded regression gates also passed: the complete LiveView test file (35 tests), the Phase 267 Storybook contract file (47 tests; existing fixture-module redefinition warnings), and the independent route/source inventory owner (19 tests). These were local file-level checks; no full root suite or browser run was started.
- A fresh standard source review is clean. Its disposition ledger records all three earlier findings as fixed; the final verifier can use the receipts above without rerunning unchanged selected owners.

These review follow-ups are separate from the nine plan commits recorded above. The final independent review and phase goal verification are recorded in their own artifacts.

## Issues Encountered

- The first capacity query used the local OS role and failed because that role is absent in PostgreSQL; the follow-up used the test configuration's `postgres` role over `127.0.0.1:5433` and succeeded. The initial target partition database did not yet exist; the test helper created it during the selected owner run.
- An initial detached-shell test wrapper returned `nice(5) failed` without test output. The actual selected owners were then run in managed sessions with complete output logs and exit statuses.
- `mix deps.check` in the dev environment reported a pre-existing metadata mismatch: locked `phoenix_pubsub` 2.3.0 did not satisfy the local Phoenix dependency's `~> 2.4` declaration. `MIX_ENV=test mix deps.check` reported that the task was unavailable. No dependency changes were made; all selected test owners and canonical formatting passed.

## User Setup Required

None — no external service configuration is required.

## Next Phase Readiness

The EXP-06 implementation, focused evidence, cross-phase regression owners, and independent source/security review are complete. The remaining phase gate is the goal-backward verifier; after it passes, continue the v1.55 audit and keep the pending Storybook handoff visible as a milestone boundary. This execution did not start milestone closeout or touch the port-4100 preview.

## Self-Check: PASSED

- All six planned implementation, test, and guide files exist.
- All nine task commits are ancestors of the current plan head.
- The persisted ledger confirms nine plan commits between `plan_head_before` and `plan_head_after`.

---
*Phase: 268-fail-closed-scoped-background-export-history-and-downloads*
*Completed: 2026-11-26*
