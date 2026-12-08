---
phase: 270-review-one-evidence-snapshot-and-its-proof-history
plan: "01"
subsystem: ui
tags: [evidence, phoenix-liveview, phoenix-storybook, exunit]
requires: []
provides:
  - Mounted Evidence history and latest navigation preserve the exact selected subject reference.
  - A shared production Evidence presentation supports the mounted page and deterministic static stories.
  - Four distinct static Evidence screen states cover populated, no-match, read-failure, and capability-disabled views.
affects: [270-02, 270-03, evidence, storybook-catalog]
actuals:
  tokens: 6773
  tasks: 2
  commits: 4
commits: 4
plan_head_before: 172b188884c3b810e8709db540ae966270fff92e
plan_head_after: e39862c4701810b7fd6a50ef9d59b1fd20c67ed2
tech-stack:
  added: []
  patterns:
    - Shared LiveView function component used by mounted routes and static Storybook screens.
    - Explicit static-preview state hides controls that cannot perform an action.
key-files:
  created:
    - examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/evidence_fixtures.ex
    - examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/evidence_preview.ex
    - examples/threadline_phoenix/storybook/screens/evidence/ordinary.story.exs
    - examples/threadline_phoenix/storybook/screens/evidence/no_match.story.exs
    - examples/threadline_phoenix/storybook/screens/evidence/read_failure.story.exs
    - examples/threadline_phoenix/storybook/screens/evidence/capability_disabled.story.exs
  modified:
    - lib/threadline/operator_surface/live/evidence_live.ex
    - test/threadline/operator_surface/live/evidence_live_test.exs
    - examples/threadline_phoenix/test/threadline_phoenix_web/walkthrough_evidence_test.exs
    - examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs
key-decisions:
  - "Keep repository reads, request parsing, host capability checks, and real Retry in the mounted LiveView; static stories call only the shared presentation and use deterministic fixtures."
  - "Project fixture records through the same allowlisted Evidence row presenter used by mounted results, so detail, actor identifiers, and arbitrary provenance values remain absent."
  - "The read-failure static state omits Retry and its imperative copy because it cannot perform a read."
requirements-completed: [EVID-01, EVID-02, EVID-03, EVID-04, EVID-05]
coverage:
  - id: D1
    description: "Retention handoff leads to exact Evidence selection; proof history returns to latest for the same reference with a bounded snapshot claim."
    requirement: EVID-03
    verification:
      - kind: unit
        ref: "test/threadline/operator_surface/live/evidence_live_test.exs#history and return to latest preserve the exact selected subject reference"
        status: pass
      - kind: integration
        ref: "examples/threadline_phoenix/test/threadline_phoenix_web/walkthrough_evidence_test.exs#WALK-04-01 retention_run evidence and empty offboarded-co timeline"
        status: pass
    human_judgment: false
  - id: D2
    description: "Four separate Evidence stories render the production presentation from deterministic, safely projected fixtures."
    requirement: EVID-04
    verification:
      - kind: unit
        ref: "examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs#Evidence screen stories share safe production presentation across separate static states"
        status: pass
    human_judgment: false
duration: 41min
completed: 2026-12-07
status: complete
---

# Phase 270 Plan 01: Evidence Snapshot Presentation Summary

**Mounted Evidence now preserves the selected reference through history and return, and four static screens share the production Evidence presentation.**

## Performance

- **Duration:** 41 min
- **Started:** 2026-12-07T21:03:35-05:00 (first retained RED report)
- **Completed:** 2026-12-07T21:44:20-05:00
- **Tasks:** 2
- **Implementation/test files modified:** 10

## Accomplishments

- Fixed the mounted latest-return link to retain `subject`, the exact `subject_ref_json`, and `mode=latest`; the Retention walkthrough now distinguishes its generic subject handoff from selecting the seeded Offboarded Co reference.
- Kept the `Proven` claim bounded to the recorded snapshot and explicitly excluded independent proof of purge completion, complete capture, or absence of other activity.
- Extracted `EvidenceLive.presentation/1` and the safe `presentation_row/1` projection for use by the mounted page and static Storybook fixtures.
- Added separate ordinary, no-match, read-failure, and capability-disabled screen stories. The read-failure preview omits Retry and does not imply that a read was attempted.

## Task Commits

1. **Task 1: Preserve the selected Evidence reference through history and return**
   - `4dfead64` — `test(270-01): add failing Evidence reference-return regression`
   - `887ede93` — `fix(270-01): preserve exact Evidence reference on return`
2. **Task 2: Render truthful Evidence screen states from production components**
   - `103023d7` — `test(270-01): add failing Evidence presentation contract`
   - `e39862c4` — `feat(270-01): add production-backed Evidence stories`

**Plan metadata:** The summary and deferred-items ledger are committed separately; planning state and roadmap updates remain orchestrator-owned.

## TDD Gate Compliance

- **Task 1 RED:** `.gsd/tdd-evidence/270-01/red-evidence.json` was classified `RED_EVIDENCE_OK`. The exact mounted return assertion failed because the old link dropped `subject_ref_json` and `mode=latest`; 18 sibling Evidence tests passed. The mounted owner passed after implementation (19 tests, 0 failures).
- **Task 2 RED:** `.gsd/tdd-evidence/270-01/storybook-red-evidence.json` was classified `RED_EVIDENCE_OK`; its complete TAP report is `.gsd/tdd-evidence/270-01/storybook-red.tap`. The named contract failed because `EvidenceLive` did not yet export `presentation/1`.
- **Task 2 GREEN:** Both new Evidence Storybook contract tests passed in the required Storybook owner run. The entire owner reported 52 tests and 4 failures from catalog/test edits outside this plan; details are recorded below and in `deferred-items.md`.

## Verification

- **Passed:** Mounted Evidence owner on port 5433, `operator_phase270_evidence` partition — 19 tests, 0 failures after the presentation extraction.
- **Passed:** Targeted WALK-04-01 walkthrough case on port 5433 — 1 test, 0 failures.
- **Passed:** Scoped formatter checks and `mix verify.format`.
- **Ran with unrelated failures:** Full Evidence walkthrough owner — 3 tests, 1 failure. WALK-04-01 passed; existing WALK-04-02 expects stale Redaction copy that is absent from the current `PolicyRedactionLive` source.
- **Ran with unrelated failures:** Storybook owner — 52 tests, 4 failures. The two new Evidence tests passed. One native-discovery failure includes four new Evidence story paths awaiting Plan 270-02 catalog references and four pre-existing dirty group/section paths. The other three failures are an existing transaction fixture/test mismatch, a dirty group-story allowlist mismatch, and an Acme source-documentation contract mismatch.
- Test and formatter logs, exit statuses, and the full RED reports are retained under `/private/tmp/threadline-v157-phase270/plan01/logs/`. The user’s original Storybook test diff remains preserved and unstaged.

## Preview and Browser Scope

No preview app or browser was started for Plan 01, and no preview URL or readiness state was observed. This plan used mounted ExUnit and static Storybook contracts only; the bounded browser proof is owned by Plan 03. Port 5432 and database reset commands were not used.

## Cleanup

- All managed test sessions exited. A read-only check on port 5433 found no active connections to the two test partitions used for the final owners; those isolated databases remain available for the dependent catalog rerun.
- No app or browser process was started. Temporary TAP formatter and patch scratch files were removed. Required logs, ignored TDD receipts, and the preserved baseline diff remain available.

## Decisions Made

- The mounted LiveView remains the only owner of request parsing, repository reads, host capability checks, and functional retry.
- Static fixtures contain a deterministic Offboarded Co retention reference and use the mounted row projection; arbitrary detail, actor identifiers, and unrecognized provenance values do not reach rendered output.
- The capability-disabled screen uses the existing production unsupported descriptor and is documented as a host capability state, not an authorization denial.

## Deviations from Plan

- For TDD RED capture only, a temporary ExUnit TAP formatter was used because the default Mix output was not a supported classifier format. It changed no project dependency or test logic; both unchanged reports passed the machine classifier.
- The required full Storybook owner exposed current cross-plan catalog incompleteness and three unrelated dirty Storybook assertions. Per the approved scope, only the four Evidence paths are handed to Plan 270-02; unrelated owners were preserved without edits or broad retries.

## Deferred Issues

- Plan 270-02 must add these four authored stories to the canonical `resource.storybook` references: `examples/threadline_phoenix/storybook/screens/evidence/ordinary.story.exs`, `examples/threadline_phoenix/storybook/screens/evidence/no_match.story.exs`, `examples/threadline_phoenix/storybook/screens/evidence/read_failure.story.exs`, and `examples/threadline_phoenix/storybook/screens/evidence/capability_disabled.story.exs`.
- The same current inventory comparison also finds pre-existing dirty stories missing from the canonical references: `storybook/groups/clipboard_feedback.story.exs`, `storybook/groups/toast_notifications.story.exs`, `storybook/sections/audit_changes.story.exs`, and `storybook/sections/transaction_summary.story.exs`.
- The three other Storybook failures are outside Plan 01: `seeded_acme_4521_close_transaction/0` returns a `transaction_id` not included in the dirty test expectation; two dirty group stories are absent from the current test allowlist; and the dirty Acme transaction story documentation violates its existing source-copy assertion.
- WALK-04-02 in the walkthrough owner expects “Compare the configured redaction policy,” while the current source displays “Configured policy matches deployed trigger policy.” This Redaction wording issue is outside the Evidence plan.
- EVID-06 browser proof remains for Plan 03; no visual behavior is claimed by these static story tests.

## Known Stubs

None. Empty groups in the no-match and read-failure fixtures are intentional state inputs, not placeholder UI data.

## Threat Flags

None. This plan adds no route, trust boundary, persistence, credential, or authorization surface.

## Next Phase Readiness

Plan 270-02 can reconcile the canonical Storybook catalog using the four Evidence story paths above and rerun the owner once against the combined intended catalog. Plan 03 retains the single bounded browser proof. No user action is needed to continue the approved autonomous sequence.

---
*Phase: 270-review-one-evidence-snapshot-and-its-proof-history*
*Completed: 2026-12-07*

## Self-Check: PASSED

- Summary and deferred-items files exist at the expected phase paths.
- All four Task 1 and Task 2 commits are ancestors of the current branch head.
