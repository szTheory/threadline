---
phase: 271-coverage-verdicts-are-true
verified: 2026-12-29T16:30:00Z
status: gaps_found
score: 13/15 must-haves verified
covered_files:
  - ".planning/phases/271-coverage-verdicts-are-true/271-01-PLAN.md"
  - ".planning/phases/271-coverage-verdicts-are-true/271-01-SUMMARY.md"
  - ".planning/phases/271-coverage-verdicts-are-true/271-02-PLAN.md"
  - ".planning/phases/271-coverage-verdicts-are-true/271-02-SUMMARY.md"
  - ".planning/phases/271-coverage-verdicts-are-true/271-03-PLAN.md"
  - ".planning/phases/271-coverage-verdicts-are-true/271-03-SUMMARY.md"
  - ".planning/phases/271-coverage-verdicts-are-true/271-04-PLAN.md"
  - ".planning/phases/271-coverage-verdicts-are-true/271-04-SUMMARY.md"
  - "CHANGELOG.md"
  - "GLOSSARY.md"
  - "examples/threadline_phoenix/e2e/tests/operator-accessibility.spec.ts"
  - "examples/threadline_phoenix/e2e/tests/operator-coverage-readiness.spec.ts"
  - "examples/threadline_phoenix/e2e/tests/operator-features.spec.ts"
  - "examples/threadline_phoenix/e2e/tests/operator-motion.spec.ts"
  - "examples/threadline_phoenix/e2e/tests/operator-responsive-mobile-first.spec.ts"
  - "examples/threadline_phoenix/e2e/tests/operator-route-states.spec.ts"
  - "examples/threadline_phoenix/e2e/tests/operator-screenshot-regression.spec.ts"
  - "examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts"
  - "examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/fixtures.ex"
  - "examples/threadline_phoenix/storybook/components/display/badge.story.exs"
  - "examples/threadline_phoenix/storybook/groups/app_shell.story.exs"
  - "examples/threadline_phoenix/storybook/sections/coverage_table.story.exs"
  - "examples/threadline_phoenix/storybook/sections/coverage_verdict.story.exs"
  - "examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs"
  - "examples/threadline_phoenix/test/threadline_phoenix_web/walkthrough_evidence_test.exs"
  - "guides/domain-reference.md"
  - "guides/operator-surface.md"
  - "guides/production-checklist.md"
  - "lib/mix/tasks/threadline.health.coverage.ex"
  - "lib/mix/tasks/threadline.policy.show.ex"
  - "lib/mix/tasks/threadline.verify_coverage.ex"
  - "lib/threadline/health.ex"
  - "lib/threadline/health/coverage_schemas.ex"
  - "lib/threadline/health/finding.ex"
  - "lib/threadline/health/legacy_key_findings.ex"
  - "lib/threadline/health/trigger_catalog.ex"
  - "lib/threadline/health/trigger_findings.ex"
  - "lib/threadline/health/verdict.ex"
  - "lib/threadline/operator_surface/components/surface_header.ex"
  - "lib/threadline/operator_surface/coverage/on_mount.ex"
  - "lib/threadline/operator_surface/coverage/snapshot.ex"
  - "lib/threadline/operator_surface/live/coverage_live.ex"
  - "lib/threadline/operator_surface/live/coverage_live/components.ex"
  - "lib/threadline/operator_surface/live/evidence_live.ex"
  - "lib/threadline/operator_surface/live/policy_redaction_live.ex"
  - "lib/threadline/operator_surface/live/timeline_live.ex"
  - "lib/threadline/operator_surface/live/timeline_live/helpers.ex"
  - "lib/threadline/operator_surface/live/transaction_live.ex"
  - "lib/threadline/operator_surface/presentation.ex"
  - "lib/threadline/operator_surface/stress_fixtures.ex"
  - "lib/threadline/operator_surface/style/02_base_shell.css"
  - "lib/threadline/operator_surface/style/03_page_home.css"
  - "lib/threadline/operator_surface/style/06b_layout_tables.css"
  - "lib/threadline/operator_surface/style/09_responsive.css"
  - "lib/threadline/storage_schema.ex"
  - "test/fixtures/operator_surface/route-inventory.json"
  - "test/fixtures/operator_surface/source-surface-checklist.json"
  - "test/fixtures/style/README.md"
  - "test/fixtures/style/operator_surface.css"
  - "test/partition_weights.txt"
  - "test/partition_weights_latest.txt"
  - "test/partition_weights_min.txt"
  - "test/support/doc_contract.ex"
  - "test/threadline/doc_spec_coverage_contract_test.exs"
  - "test/threadline/health/verdict_agreement_test.exs"
  - "test/threadline/health/verdict_test.exs"
  - "test/threadline/health_test.exs"
  - "test/threadline/operator_surface/copy_contract_test.exs"
  - "test/threadline/operator_surface/coverage/denied_access_test.exs"
  - "test/threadline/operator_surface/coverage_doc_contract_test.exs"
  - "test/threadline/operator_surface/coverage_mix_test.exs"
  - "test/threadline/operator_surface/live/coverage_live_test.exs"
  - "test/threadline/operator_surface/live/evidence_live_test.exs"
  - "test/threadline/operator_surface/live/policy_redaction_live_test.exs"
  - "test/threadline/operator_surface/live/timeline_live_test.exs"
  - "test/threadline/operator_surface/policy_show_mix_test.exs"
  - "test/threadline/operator_surface/rendered_output_contract_test.exs"
  - "test/threadline/operator_surface/style_byte_lock_test.exs"
  - "test/threadline/operator_surface/surface_header_test.exs"
  - "test/threadline/operator_surface/transaction_live_test.exs"
  - "test/threadline/public_surface_contract_test.exs"
  - "test/threadline/verify_coverage_task_test.exs"
covered_digest: "v5:sha256:8335a3d306ccd12182bc49176153061ef635e8b80ef2dbbfdc6a78bb0ca0b8e4"
behavior_unverified: 0
overrides_applied: 0
gaps:
  - truth: "A table with a disabled trigger, key drift, a duplicate trigger or a shared capture function never shows as Covered and its schema never shows as Ready (roadmap criterion 2, COV-02)"
    status: partial
    reason: "A partition with a second Threadline trigger (its own beside the parent's clone, or clones from two levels) records every write twice, yet reads Covered and its schema reads Ready. verify_coverage exits 0 with 'findings: none'. Reproduced on PostgreSQL 16, including by running the capture command the Coverage page offers on each Not covered row."
    artifacts:
      - path: "lib/threadline/health/trigger_catalog.ex"
        issue: "identification_predicate/0 keeps only t.tgparentid = 0, so duplicate detection never sees a cloned trigger"
      - path: "lib/threadline/health/trigger_findings.ex"
        issue: "duplicate_findings/1 groups declared triggers only; switched_off_clones covers disabled clones, not extra ones"
    missing:
      - "Count every Threadline row trigger on a physical relation, clones included, and report :duplicate_capture_trigger on a relation with more than one (own plus clone, or clones from two levels)"
      - "Carry that finding to every partitioned table above the relation, as switched-off clones already are"
      - "Make the finding's fix name a trigger that can be dropped. A clone cannot be dropped on its own, and the current duplicate_message would name the clone as the extra, because the canonical name is the partition's own"
      - "Red-first tests for an audited table attached as a partition, capture added to parent and partition, and the multi-level tree; add the case to the agreement matrix"
      - "Guide and CHANGELOG line for the new finding case"
---

# Phase 271: Coverage Verdicts Are True Verification Report

**Phase Goal:** An operator can trust every Coverage verdict, and only permitted users receive coverage data
**Verified:** 2026-12-29T16:30:00Z at `1bbccbf78`
**Status:** gaps_found
**Re-verification:** No, initial verification

## Goal Achievement

One BLOCKER. The page, header and Mix task agree with each other, but in one
duplicate-trigger shape all three are wrong in the same way.

### Observable Truths

| # | Truth | Status | Evidence |
|---|-------|--------|----------|
| 1 | No Threadline table appears among gaps or counts, default or dedicated storage (COV-01) | VERIFIED | Own probe: dedicated schema gives `[]` / `:empty`; `public` storage with all seven names lists none, and a trigger on an own table yields no finding. Same names in a host schema are listed |
| 2 | Disabled, drifted, duplicate or shared triggers never read Covered or Ready; page, header and task agree (COV-02, COV-03) | FAILED | Plain tables, shared functions, faulty parents and switched-off clones read Needs a fix. A duplicate on a partition reads Covered and Ready (see Gaps Summary) |
| 3 | A failed inspection reads Couldn't check, never Ready; a shown result names its schema and time (COV-04) | VERIFIED | `Snapshot.failed/3` keeps rows only for the same schema; tests for first failure, refresh, poll, malformed config and changed schema pass |
| 4 | Every schema offered in the Coverage selector opens, including mixed case (COV-07) | VERIFIED | Probe: every `available/1` entry validates (`p_Mixed`, `a.b`); lowercased, 64-byte, NUL and system names are not found |
| 5 | A user without coverage permission sees no coverage data and runs no coverage catalog query (COV-08) | VERIFIED | `denied_access_test.exs` drives 13 routes and forced events with a query and telemetry probe and a positive control; passes. Read per D-18: Redaction keeps its own permission |
| 6 | A partition of a faulty parent needs a fix, and a switched-off partition fails its parents (D-03, CR-01) | VERIFIED | `Verdict.build/5` and `switched_off_clones/1`; agreement matrix passes |
| 7 | `verify_coverage` prints the page's states and result, fails only for listed tables or a failed inspection, no crash on a listed expected gap (D-07, D-08) | VERIFIED | Code read; `verdict_agreement_test.exs` and `verify_coverage_task_test.exs` pass |
| 8 | `trigger_coverage/1` keeps its three statuses (D-05) | VERIFIED | `health.ex` `classify/4` |
| 9 | No unsafe name appears inside a command (D-14) | VERIFIED | `copy_safe_identifier?/1` is anchored with `\A...\z`; tests pass |
| 10 | At 390px the header result stays visible and only the schema name truncates | VERIFIED | Browser spec, both Chromium projects, passed |
| 11 | Timeline suggestions come only from a successful permitted snapshot; otherwise no claim (D-17) | VERIFIED | `timeline_live/helpers.ex` `audited_tables/1`, `coverage_known?/1`; tests pass |
| 12 | Results hides "Check coverage" without coverage permission (D-18) | VERIFIED | `evidence_live.ex`; tests pass |
| 13 | Storybook, example tests and browser specs show the shipped wording | VERIFIED | `mix verify.example` 198/0; coverage browser spec 20 passed; story renders the production component |
| 14 | Guides and CHANGELOG tell an upgrader what changed and what to do (D-19) | VERIFIED | `CHANGELOG.md` Unreleased has Required action before Changed and Fixed |
| 15 | `mix ci.all` and the example browser lane pass, or each failure is shown identical on the base commit | UNCERTAIN (WARNING) | Not re-run in full at HEAD. Compile, format, Credo, Dialyzer, focused tests and example suite pass. 271-04 reports browser failures without a base comparison. Decision: no human input needed; the gap-closure plan ends with both gates |

**Score:** 13/15 truths verified (0 present, behavior-unverified)

### Deferred Items

None. No later phase covers duplicate detection. Phase 272 covers cause, fix and
recheck for findings that already exist.

### Required Artifacts

| Artifact | Status | Details |
|----------|--------|---------|
| `lib/threadline/health/verdict.ex` | VERIFIED | Hidden, LiveView-free, used by all surfaces |
| `lib/threadline/health/coverage_schemas.ex` | VERIFIED | Bind-parameter lookup with length, NUL and UTF-8 guards |
| `lib/threadline/operator_surface/components/surface_header.ex` | VERIFIED | Result text, title, separate schema span |
| `test/threadline/health/verdict_test.exs`, `verdict_agreement_test.exs` | VERIFIED | Real PostgreSQL; no partition-duplicate case |
| `test/threadline/operator_surface/coverage/denied_access_test.exs` | VERIFIED | Has a positive control |
| `CHANGELOG.md`, `operator-coverage-readiness.spec.ts` | VERIFIED | |

### Key Link Verification

`verify.key-links` reports 0 of 7 because it searches for file paths and Elixir
uses module aliases. Each was checked by hand.

| From | To | Status | Details |
|------|----|--------|---------|
| `snapshot.ex` | `verdict.ex` | WIRED | `Verdict.fetch/2` |
| `threadline.verify_coverage.ex` | `verdict.ex` | WIRED | `Verdict.fetch/2` |
| `on_mount.ex` | `snapshot.ex` | WIRED | `Snapshot.load/3` on mount and poll |
| `coverage_live.ex` | `coverage_schemas.ex` | WIRED | `validate/2`, `available/1` |
| `surface_header.ex` | Snapshot | WIRED | Reads status, counts, time and error from the `coverage` assign |
| `timeline_live.ex` | `on_mount.ex` assign | WIRED | `@threadline_coverage` |
| `coverage_verdict.story.exs` | `coverage_live/components.ex` | WIRED | `&Components.coverage_verdict/1` |

### Data-Flow Trace (Level 4)

| Artifact | Data | Source | Status |
|----------|------|--------|--------|
| Coverage page and header chip | Snapshot | `Verdict.fetch/2`, live catalog queries | FLOWING |
| Timeline suggestions | `snapshot.entries` | Same permitted snapshot | FLOWING |
| Mix task report | Verdict | `Verdict.fetch/2` | FLOWING |

### Behavioral Spot-Checks

All database work used a throwaway PostgreSQL 16 container on port 5433,
removed afterwards.

| Behavior | Command | Result | Status |
|----------|---------|--------|--------|
| Ten coverage test files | `DB_PORT=5433 mix test <files>` | 285 tests, 0 failures | PASS |
| Contract, operator surface, health and policy tests | `DB_PORT=5433 mix test <files>` | 1856 tests, 0 failures, 1 excluded | PASS |
| Example app | `DB_PORT=5433 mix verify.example` | 198 tests, 0 failures | PASS |
| Coverage browser spec | `DB_PORT=5433 CI=true mix verify.example_browser operator-coverage-readiness.spec.ts` | 20 passed | PASS |
| Static checks | strict compile, `mix format --check-formatted`, `mix verify.credo`, `mix verify.dialyzer` | clean, 0 Dialyzer errors | PASS |
| Attach an audited table as a partition | own probe | 2 audit rows for 1 insert; `:ready`, both `:covered` | FAIL |
| Run the page's offered command on parent and partition | own probe | 2 audit rows for 1 insert; `result: Ready`, `findings: none`, exit 0 | FAIL |
| Triggers on two levels of a three-level tree | own probe | 2 audit rows for 1 insert; `:ready` | FAIL |

### Probe Execution

No probe scripts are declared by this phase. Not applicable.

### Requirements Coverage

| Requirement | Status | Evidence |
|-------------|--------|----------|
| COV-01 | SATISFIED | Truth 1 |
| COV-02 | BLOCKED | Truth 2. `REQUIREMENTS.md` marks it Complete; it should stay open until the gap closes |
| COV-03 | SATISFIED | All surfaces read one result (truths 2, 7) |
| COV-04 | SATISFIED | Truth 3 |
| COV-07 | SATISFIED | Truth 4 |
| COV-08 | SATISFIED | Truth 5 |

No orphaned requirements.

### Decision Coverage

All trackable CONTEXT.md decisions are honored by shipped artifacts (19/19).
WR-02's fix narrows D-17 wording to tables whose trigger still records.

### Test Quality Audit

| Test File | Linked Req | Skipped | Circular | Assertion Level | Verdict |
|-----------|------------|---------|----------|-----------------|---------|
| `health/verdict_test.exs`, `verdict_agreement_test.exs` | COV-01, 02, 03 | 0 | No | Behavioral | Misses the partition-duplicate shape |
| `live/coverage_live_test.exs`, `surface_header_test.exs` | COV-04, 07 | 0 | No | Value and behavioral | OK |
| `coverage/denied_access_test.exs`, `timeline_live_test.exs`, `evidence_live_test.exs` | COV-08 | 0 | No | Behavioral | OK |

**Disabled tests on requirements:** 0. **Circular patterns:** 0.
**Insufficient assertions:** 0.

### Anti-Patterns Found

No debt markers or new skipped tests in the phase diff. The source size contract
passes.

| File | Pattern | Severity | Impact |
|------|---------|----------|--------|
| `coverage_live.ex` | A Not covered partition offers its own "Add capture" (deferred to 272) | WARNING | It is one route into the truth 2 gap |
| `policy_redaction_live.ex` | Selector can offer dotted or hyphenated schemas it cannot open (deferred in CONTEXT) | INFO | Outside the Coverage selector |
| `threadline.verify_coverage.ex` | A database failure in `validate_schema!/2` raises without the "couldn't check" text; untested | INFO | Still exits non-zero |
| `on_mount.ex` | IN-01: more catalog queries per page load, cost unmeasured | INFO | Deferred by the review fix |

### Human Verification Required

None. Every item was checked or decided by automation.

### Gaps Summary

`271-REVIEW-FIX.md` noted this from reading the code and left it unreproduced.
It is real.

Reproduction, in an empty schema:

1. Create a table partitioned by list and one partition of it.
2. Open Coverage. Both rows read Not covered, and each offers
   `mix threadline.gen.triggers --tables ...`.
3. Apply both. PostgreSQL clones the parent's trigger onto the partition, which
   now also has its own.
4. Insert one row. `audit_changes` gets two rows.
5. Coverage, the header and `verify_coverage` report Ready, with both tables
   Covered and no findings.

Attaching an already audited table as a partition reaches the same state, which
is a likely step when an existing table is partitioned. Duplicate detection
predates this phase, but criterion 2 names duplicate triggers and this phase
now states Ready with authority. It is the same blind spot CR-01 closed for
switched-off clones.

---

_Verified: 2026-12-29T16:30:00Z_
_Verifier: Claude (gsd-verifier)_
