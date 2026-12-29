---
phase: 271-coverage-verdicts-are-true
verified: 2026-12-29T17:41:11Z
status: passed
score: 15/15 must-haves verified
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
  - "guides/upgrading-to-0.11.md"
  - "lib/mix/tasks/threadline.health.coverage.ex"
  - "lib/mix/tasks/threadline.policy.show.ex"
  - "lib/mix/tasks/threadline.verify_coverage.ex"
  - "lib/threadline/health.ex"
  - "lib/threadline/health/coverage_schemas.ex"
  - "lib/threadline/health/expected_gaps.ex"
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
  - "test/threadline/operator_surface/presentation_test.exs"
  - "test/threadline/operator_surface/rendered_output_contract_test.exs"
  - "test/threadline/operator_surface/style_byte_lock_test.exs"
  - "test/threadline/operator_surface/surface_header_test.exs"
  - "test/threadline/operator_surface/transaction_live_test.exs"
  - "test/threadline/public_surface_contract_test.exs"
  - "test/threadline/verify_coverage_task_test.exs"
covered_digest: "v5:sha256:d670aad67ffbdd75fcfc9c516ad9b3531c9a14580a9d6a47ca66610f784a23d7"
behavior_unverified: 0
overrides_applied: 0
re_verification:
  previous_status: gaps_found
  previous_score: 13/15
  gaps_closed:
    - "A table with a disabled trigger, key drift, a duplicate trigger or a shared capture function never shows as Covered and its schema never shows as Ready (roadmap criterion 2, COV-02)"
    - "mix ci.all and the example browser lane pass (previously uncertain)"
  gaps_remaining: []
  regressions: []
---

# Phase 271: Coverage Verdicts Are True Verification Report

**Phase Goal:** An operator can trust every Coverage verdict, and only permitted users receive coverage data
**Verified:** 2026-12-29T17:41:11Z at `034f2a37e`
**Status:** passed
**Re-verification:** Yes, after gap closure (`916d55e31`, `2bdd2caa7`)

## Goal Achievement

The duplicate-capture gap on partitions is closed. No generated partition tree
read a doubled table as Covered, or its schema as Ready. Three warnings or notes
remain; none changes a verdict.

### Observable Truths

| # | Truth | Status | Evidence |
|---|-------|--------|----------|
| 1 | No Threadline table appears among gaps or counts, default or dedicated storage (COV-01) | VERIFIED | Regression: health and verdict tests pass; partition rows also drop storage-owned tables |
| 2 | Disabled, drifted, duplicate or shared triggers never read Covered or Ready; page, header and task agree (COV-02, COV-03) | VERIFIED | Cloned triggers are counted. All three earlier reproductions have tests; agreement matrix and random-tree probe pass |
| 3 | A failed inspection reads Couldn't check, never Ready; a shown result names its schema and time (COV-04) | VERIFIED | Regression: page and header tests pass; the new capture placement runs inside the same rescue |
| 4 | Every schema offered in the Coverage selector opens, including mixed case (COV-07) | VERIFIED | Regression: health and page tests pass; selector code unchanged |
| 5 | A user without coverage permission sees no coverage data and runs no coverage catalog query (COV-08) | VERIFIED | `denied_access_test.exs` passes, including its positive control |
| 6 | A partition of a faulty parent needs a fix, and a switched-off partition fails its parents (D-03, CR-01) | VERIFIED | Tests pass; random trees with disabled and replica-only copies agree with recorded rows |
| 7 | `verify_coverage` prints the page's states and result, fails only for listed tables or a failed inspection (D-07, D-08) | VERIFIED | Task and agreement tests pass, including a partition captured twice |
| 8 | `trigger_coverage/1` keeps its three statuses (D-05) | VERIFIED | `health.ex` change only moves the expected-gap list to `expected_gaps.ex` |
| 9 | No unsafe name appears inside a command (D-14) | VERIFIED | The command is withheld for unsafe names; new `DROP TRIGGER` text quotes identifiers; tests pass |
| 10 | At 390px the header result stays visible and only the schema name truncates | VERIFIED | Header untouched; browser lane passed in `mix ci.all` (reported, below) |
| 11 | Timeline suggestions come only from a successful permitted snapshot (D-17) | VERIFIED | `timeline_live_test.exs` passes |
| 12 | Results hides "Check coverage" without coverage permission (D-18) | VERIFIED | `evidence_live_test.exs` passes |
| 13 | Storybook, example tests and browser specs show the shipped wording | VERIFIED | Unchanged wording still covered by `mix ci.all`. The two new row variants have no story (Anti-Patterns) |
| 14 | Guides and CHANGELOG tell an upgrader what changed and what to do (D-19) | VERIFIED | Required action entry for partition duplicates; three guides updated; contract tests pass |
| 15 | `mix ci.all` and the example browser lane pass | VERIFIED | Passed at `2bdd2caa7` per the launching agent and `271-REVIEW-FIX.md` (browser lane 825 passed, 69 skipped, 2 passed on retry). Not re-run by this pass. Later commits change planning documents only |

**Score:** 15/15 truths verified (0 present, behavior-unverified)

### Deferred Items

None.

### Advisory (New Scope, Unevidenced)

None.

### Required Artifacts

| Artifact | Status | Details |
|----------|--------|---------|
| `lib/threadline/health/trigger_catalog.ex` | VERIFIED | `partition_triggers/1` reads declared and cloned triggers |
| `lib/threadline/health/trigger_findings.ex` | VERIFIED | `inherited_duplicate/2`; findings reach every ancestor |
| `lib/threadline/health/verdict.ex` | VERIFIED | `place_capture/3` sets `capture_via` and `captured_below` |
| `lib/threadline/health/expected_gaps.ex` | VERIFIED | Shared by `Health` and `Verdict` |
| `lib/threadline/operator_surface/presentation.ex` | VERIFIED | Withholds the command and writes the drops |
| `test/threadline/health/verdict_test.exs`, `verdict_agreement_test.exs` | VERIFIED | Real PostgreSQL; assert records per write |

### Key Link Verification

| From | To | Status | Details |
|------|----|--------|---------|
| `verdict.ex` | `trigger_findings.ex` | WIRED | `run_with_all/1` returns partition findings and declared triggers by ancestor |
| `trigger_findings.ex` | `trigger_catalog.ex` | WIRED | `partition_triggers/1` |
| `snapshot.ex` | `coverage_live.ex` table | WIRED | `entries` carries `capture_via` and `captured_below` |
| `coverage_live.ex` | `presentation.ex` | WIRED | `coverage_remediation/2` receives `captured_below` |

Links checked in the previous pass are in unchanged files or pass their tests.

### Data-Flow Trace (Level 4)

| Artifact | Data | Source | Status |
|----------|------|--------|--------|
| Coverage table partition rows | `capture_via`, `captured_below` | Live catalog queries through `Verdict.fetch/2` | FLOWING |

### Behavioral Spot-Checks

All database work used throwaway PostgreSQL containers on port 5433, removed
afterwards.

| Behavior | Command | Result | Status |
|----------|---------|--------|--------|
| Coverage, verdict, task, page and permission tests (PostgreSQL 16) | `DB_PORT=5433 mix test <13 files>` | 403 tests, 0 failures | PASS |
| Health, documentation and surface contracts | `DB_PORT=5433 mix test <files>` | 343 tests, 0 failures | PASS |
| Source size and repository hygiene | `DB_PORT=5433 mix test <3 files>` | 102 tests, 0 failures | PASS |
| Support floor and latest lane | health, task, page and presentation tests on PostgreSQL 15.19 and 18.6 | 242 tests, 0 failures on each | PASS |
| Random partition trees, PostgreSQL 16 | own probe: 810 trees, 394 with a doubled write | No doubled table read Covered or Ready | PASS |
| The same probe on PostgreSQL 15.19 and 18.6 | 120 trees each | No verdict disagreed with the recorded rows | PASS |
| Follow each finding's statements, one at a time | same probe | Every tree ended with no findings and no doubled or lost write | PASS |
| Follow what the Coverage page offers | same probe, generator triggers only, 300 trees | One record per write in every tree | PASS |

Probe shapes: two to four levels, siblings, two schemas, own and hand-named
triggers, disabled, replica-only, always and `ONLY` states, and expected gaps.
Ground truth was the number of `audit_changes` rows per insert. A table above a
doubled partition with no trigger of its own reads Not covered or Expected gap,
which the probe accepts.

### Probe Execution

No probe scripts are declared by this phase. Not applicable.

### Requirements Coverage

| Requirement | Status | Evidence |
|-------------|--------|----------|
| COV-01 | SATISFIED | Truth 1 |
| COV-02 | SATISFIED | Truth 2 |
| COV-03 | SATISFIED | Truths 2 and 7 |
| COV-04 | SATISFIED | Truth 3 |
| COV-07 | SATISFIED | Truth 4 |
| COV-08 | SATISFIED | Truth 5 |

No orphaned requirements.

### Decision Coverage

All trackable CONTEXT.md decisions are honored by shipped artifacts (19/19).

### Test Quality Audit

| Test File | Linked Req | Skipped | Circular | Assertion Level | Verdict |
|-----------|------------|---------|----------|-----------------|---------|
| `health/verdict_test.exs` | COV-02 | 0 | No | Behavioral (runs the fix text, counts rows) | OK |
| `health/verdict_agreement_test.exs` | COV-02, 03 | 0 | No | Behavioral | OK |
| `presentation_test.exs` | COV-02 | 0 | No | Value | OK |

**Disabled tests on requirements:** 0. **Circular patterns:** 0.
**Insufficient assertions:** 0.

### Anti-Patterns Found

No debt markers or new skipped tests in the gap commits.

| File | Pattern | Severity | Impact |
|------|---------|----------|--------|
| `coverage_table.story.exs` | No story or browser check shows the "Add capture to the table above" row or the parent with `DROP TRIGGER` text, including at 390px | WARNING | Catalog gap for two new row variants. Tests cover their text; the hint style wraps anywhere |
| `trigger_findings.ex` | In a tree of three or more levels with a switched-off trigger, a leaf's `ENABLE` statement can name a copy that another finding drops | INFO | Run as one migration it fails and rolls back. One statement at a time it converges. Verdicts stay truthful. Candidate for Phase 272 |
| `health.ex` | A hand-written trigger outside the `threadline_audit_` prefix that calls the capture function reads Not covered, so the page offers capture that doubles it | INFO | The double is then reported as Needs a fix. Predates this phase; not specific to partitions |
| `policy_redaction_live.ex` | Selector can offer dotted or hyphenated schemas it cannot open (deferred in CONTEXT) | INFO | Outside the Coverage selector |
| `threadline.verify_coverage.ex` | A database failure in `validate_schema!/2` raises without the "couldn't check" text | INFO | Still exits non-zero |
| `on_mount.ex` | IN-01: more catalog queries per page load, cost unmeasured | INFO | Deferred by the review fix |

### Human Verification Required

None.

### Gaps Summary

No gaps. A partition with its own trigger beside an inherited one, and clones
from two levels, now read Needs a fix on the partition and on every partitioned
table above it. The page no longer offers capture that would create that state.

---

_Verified: 2026-12-29T17:41:11Z_
_Verifier: Claude (gsd-verifier)_
