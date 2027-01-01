---
phase: 273-consistent-rules-and-a-test-for-missing-stories
verified: 2026-12-31T22:20:12Z
status: passed
score: 7/7 must-haves verified
covered_files: [".planning/phases/273-consistent-rules-and-a-test-for-missing-stories/273-01-PLAN.md", ".planning/phases/273-consistent-rules-and-a-test-for-missing-stories/273-01-SUMMARY.md", ".planning/phases/273-consistent-rules-and-a-test-for-missing-stories/273-02-PLAN.md", ".planning/phases/273-consistent-rules-and-a-test-for-missing-stories/273-02-SUMMARY.md", ".planning/phases/273-consistent-rules-and-a-test-for-missing-stories/273-03-PLAN.md", ".planning/phases/273-consistent-rules-and-a-test-for-missing-stories/273-03-SUMMARY.md", ".planning/phases/273-consistent-rules-and-a-test-for-missing-stories/273-04-PLAN.md", ".planning/phases/273-consistent-rules-and-a-test-for-missing-stories/273-04-SUMMARY.md", ".planning/phases/273-consistent-rules-and-a-test-for-missing-stories/273-05-PLAN.md", ".planning/phases/273-consistent-rules-and-a-test-for-missing-stories/273-05-SUMMARY.md", ".planning/phases/273-consistent-rules-and-a-test-for-missing-stories/273-06-PLAN.md", ".planning/phases/273-consistent-rules-and-a-test-for-missing-stories/273-06-SUMMARY.md", ".planning/phases/273-consistent-rules-and-a-test-for-missing-stories/273-07-PLAN.md", ".planning/phases/273-consistent-rules-and-a-test-for-missing-stories/273-07-SUMMARY.md", ".planning/phases/273-consistent-rules-and-a-test-for-missing-stories/273-08-PLAN.md", ".planning/phases/273-consistent-rules-and-a-test-for-missing-stories/273-08-SUMMARY.md", ".planning/phases/273-consistent-rules-and-a-test-for-missing-stories/273-09-PLAN.md", ".planning/phases/273-consistent-rules-and-a-test-for-missing-stories/273-09-SUMMARY.md", "CHANGELOG.md", "DESIGN-SYSTEM.md", "examples/threadline_phoenix/WALKTHROUGH.md", "examples/threadline_phoenix/e2e/playwright.config.ts", "examples/threadline_phoenix/e2e/tests/operator-accessibility.spec.ts", "examples/threadline_phoenix/e2e/tests/operator-component-contracts.spec.ts", "examples/threadline_phoenix/e2e/tests/operator-earned-flows.spec.ts", "examples/threadline_phoenix/e2e/tests/operator-features.spec.ts", "examples/threadline_phoenix/e2e/tests/operator-find-mobile.spec.ts", "examples/threadline_phoenix/e2e/tests/operator-home-nav-mobile.spec.ts", "examples/threadline_phoenix/e2e/tests/operator-motion.spec.ts", "examples/threadline_phoenix/e2e/tests/operator-phase-135-uat.spec.ts", "examples/threadline_phoenix/e2e/tests/operator-phase-175-uat.spec.ts", "examples/threadline_phoenix/e2e/tests/operator-phase-178-uat.spec.ts", "examples/threadline_phoenix/e2e/tests/operator-prove-mobile.spec.ts", "examples/threadline_phoenix/e2e/tests/operator-responsive-mobile-first.spec.ts", "examples/threadline_phoenix/e2e/tests/operator-route-states.spec.ts", "examples/threadline_phoenix/e2e/tests/operator-screenshots.spec.ts", "examples/threadline_phoenix/e2e/tests/operator-storybook-render.spec.ts", "examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts", "examples/threadline_phoenix/e2e/tests/operator-timeline-investigation-flow.spec.ts", "examples/threadline_phoenix/e2e/tests/operator-transaction-evidence.spec.ts", "examples/threadline_phoenix/e2e/tests/operator.spec.ts", "examples/threadline_phoenix/lib/threadline_phoenix/demo/seed/exports.ex", "examples/threadline_phoenix/lib/threadline_phoenix/demo/seed/retention_runs.ex", "examples/threadline_phoenix/lib/threadline_phoenix/demo/seed/retention_tail.ex", "examples/threadline_phoenix/lib/threadline_phoenix_web/controllers/page_controller.ex", "examples/threadline_phoenix/lib/threadline_phoenix_web/controllers/page_html.ex", "examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/fixtures.ex", "examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/retention_preview.ex", "examples/threadline_phoenix/priv/static/assets/css/storybook.css", "examples/threadline_phoenix/priv/static/assets/phoenix_live_view.esm.js", "examples/threadline_phoenix/priv/static/assets/storybook.js", "examples/threadline_phoenix/storybook/components/display/card.story.exs", "examples/threadline_phoenix/storybook/components/page/page_header.story.exs", "examples/threadline_phoenix/storybook/screens/retention/_.index.exs", "examples/threadline_phoenix/storybook/screens/retention/partial.story.exs", "examples/threadline_phoenix/storybook/screens/transactions/transaction_unavailable.story.exs", "examples/threadline_phoenix/storybook/sections/audit_changes.story.exs", "examples/threadline_phoenix/storybook/sections/exports/long_text.story.exs", "examples/threadline_phoenix/storybook/sections/exports/many.story.exs", "examples/threadline_phoenix/storybook/sections/timeline_results.story.exs", "examples/threadline_phoenix/storybook/sections/transaction_summary.story.exs", "examples/threadline_phoenix/storybook/user_flows/audit_cleanup/evidence_first_review.story.exs", "examples/threadline_phoenix/test/support/record_coherence.ex", "examples/threadline_phoenix/test/support/storybook_coverage.ex", "examples/threadline_phoenix/test/support/storybook_coverage_manifest.ex", "examples/threadline_phoenix/test/threadline_phoenix/demo_seed_coherence_test.exs", "examples/threadline_phoenix/test/threadline_phoenix_web/storybook_coverage_test.exs", "examples/threadline_phoenix/test/threadline_phoenix_web/storybook_fixture_coherence_test.exs", "examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs", "examples/threadline_phoenix/test/threadline_phoenix_web/vendored_assets_test.exs", "guides/domain-reference.md", "guides/operator-surface.md", "guides/upgrading-to-0.11.md", "lib/threadline/health/capture_decision.ex", "lib/threadline/health/capture_function.ex", "lib/threadline/health/capture_setup.ex", "lib/threadline/health/finding_fix.ex", "lib/threadline/health/fix_sql.ex", "lib/threadline/health/key_drift_findings.ex", "lib/threadline/health/trigger_findings.ex", "lib/threadline/health/verdict.ex", "lib/threadline/operator_surface/components/surface_header.ex", "lib/threadline/operator_surface/coverage/by_hand.ex", "lib/threadline/operator_surface/coverage/remediation.ex", "lib/threadline/operator_surface/disclosure_events.ex", "lib/threadline/operator_surface/live/evidence_live.ex", "lib/threadline/operator_surface/live/export_status_live.ex", "lib/threadline/operator_surface/live/export_status_live/components.ex", "lib/threadline/operator_surface/live/policy_redaction_live.ex", "lib/threadline/operator_surface/live/row_history_view.ex", "lib/threadline/operator_surface/live/timeline_live.ex", "lib/threadline/operator_surface/live/timeline_live/changes.ex", "lib/threadline/operator_surface/live/timeline_live/disclosures.ex", "lib/threadline/operator_surface/live/timeline_live/filters.ex", "lib/threadline/operator_surface/live/timeline_live/record_lookup.ex", "lib/threadline/operator_surface/live/transaction_live.ex", "lib/threadline/operator_surface/presentation.ex", "lib/threadline/operator_surface/style/01_tokens.css", "lib/threadline/operator_surface/style/08b_feedback_motion.css", "lib/threadline/operator_surface/ui/display.ex", "lib/threadline/policy/redaction_presenter.ex", "test/fixtures/operator_surface/route-inventory.json", "test/fixtures/operator_surface/source-surface-checklist.json", "test/fixtures/style/README.md", "test/fixtures/style/operator_surface.css", "test/partition_weights.txt", "test/partition_weights_latest.txt", "test/partition_weights_min.txt", "test/support/coverage_fix_matrix.ex", "test/support/coverage_fix_messages.ex", "test/support/coverage_fix_scenarios.ex", "test/threadline/clean_checkout_contract_test.exs", "test/threadline/health/capture_function_test.exs", "test/threadline/health/finding_message_holds_test.exs", "test/threadline/health/trigger_findings_test.exs", "test/threadline/health/verdict_test.exs", "test/threadline/operator_surface/copy_contract_test.exs", "test/threadline/operator_surface/coverage/fix_matrix_messages_test.exs", "test/threadline/operator_surface/disclosure_patch_test.exs", "test/threadline/operator_surface/live/disclosure_state_test.exs", "test/threadline/operator_surface/live/evidence_live_test.exs", "test/threadline/operator_surface/live/export_status_live_test.exs", "test/threadline/operator_surface/live/policy_redaction_live_test.exs", "test/threadline/operator_surface/policy_show_mix_test.exs", "test/threadline/operator_surface/rendered_output_contract_test.exs", "test/threadline/operator_surface/static_preview_controls_test.exs", "test/threadline/operator_surface/style_byte_lock_test.exs", "test/threadline/operator_surface/style_contract_test.exs", "test/threadline/operator_surface/surface_header_test.exs", "test/threadline/operator_surface/timeline_browse_doc_contract_test.exs", "test/threadline/operator_ui_rules_doc_contract_test.exs", "test/threadline/planning_independence_contract_test.exs", "test/threadline/policy/redaction_presenter_catalog_test.exs", "test/threadline/query/row_key_composite_test.exs"]
covered_digest: "v5:sha256:737453a8111c06b4b71c9e6b55b827eeb6f9efc095d4cf89978d50672f804928"
behavior_unverified: 0
overrides_applied: 0
decision_coverage:
  honored: 18
  total: 18
  not_honored: []
---

# Phase 273: Consistent Rules and a Test for Missing Stories Verification Report

**Phase Goal:** The catalog has one set of rules, truthful wording and data, and checks that fail when a story is missing or broken.
**Verified:** 2026-12-31, at head `884185e77` (same as PR #131).
**Status:** passed, with warnings.
**Re-verification:** No, initial verification.

## Goal Achievement

### Observable Truths

Truths 1 to 5 are the roadmap success criteria. Truths 6 and 7 are the two added items (D-16, D-17).

| # | Truth | Status | Evidence |
|---|-------|--------|----------|
| 1 | Checklist and DESIGN-SYSTEM.md give one rule for screen states and one for preview controls | VERIFIED | The checklist links to `DESIGN-SYSTEM.md` and the old competing sentences are gone. `operator_ui_rules_doc_contract_test.exs` pins both and passes. |
| 2 | Copy and stories follow GLOSSARY.md, "Results" for "Evidence", 24px saved-result title | VERIFIED | Scan of operator copy and stories finds no "Evidence" in that meaning outside the dev-only stress harness. Computed style in Chromium is `24px 400 anywhere` on two stories and 24px on real `/audit/evidence`. Two older glossary words remain (W5). |
| 3 | Fixtures and demo data show only statuses the library writes, and records agree | VERIFIED | `storybook_fixture_coherence_test.exs` and `demo_seed_coherence_test.exs` pass. Changing a queued cleanup fixture to `pending` fails the first. "Agree" is judged by the D-08 field rules (see W6). |
| 4 | A missing story fails a test; gaps are listed as pending; a stale pending entry fails | VERIFIED | Ten injected faults each failed the test with a named message (table below). It runs on every PR through `mix verify.example`. |
| 5 | Every story is rendered in both themes at 390px and fails on render error or overflow | VERIFIED | Eight injected faults each failed the check (table below). The mobile browser lane on PR #131 passed. |
| 6 | Disclosures stay open across a coverage poll | VERIFIED | Real-poll browser test passes. With the old view code it fails for phone navigation, Look up a record and More filters; the before-join test fails for the full value. An opened Redaction row also stays open past a real poll, with or without the change, so its server-held state rests on `disclosure_state_test.exs`. |
| 7 | Messages and Redaction hint print a `mix threadline.gen.triggers` command only where the Coverage page does | VERIFIED, one hint exception (W2) | Own sweep of 537 matrix setups: 121 message commands, all on the matching Coverage row. 5 hint commands, 4 on the row. Disabling the holds fails 13 of 32 tests in `finding_message_holds_test.exs`. |

**Score:** 7/7 truths verified (0 present, behavior-unverified).

### Falsification: missing-story test (truth 4)

Run in a throwaway copy. Baseline 22 tests, 0 failures.

| Injected fault | Result |
|---|---|
| New component with `attr`, no story | fails, names `UI.Display.probe_chip/1` |
| New component with no `attr` | fails, names `UI.Display.probe_bare/1` |
| New variant value on `badge` | fails |
| New operator route | fails, names `Live.CoverageLive :probe` |
| New shared module | fails in CI order (compile, then test) |
| Story added for a pending primitive | fails as now covered |
| Story added for a pending screen | fails as now covered |
| Exemption with a blank reason | fails |
| Manifest entry that matches nothing | fails |
| New pattern drawn only by screens, with no story | fails, names `Filters.probe_area/1` |

### Falsification: render check (truth 5)

A healthy probe story passed first.

| Injected fault | Result |
|---|---|
| Component variation that raises | fails (non-200) |
| Page story that raises | fails (non-200) |
| No preview root | fails |
| 700px-wide content | fails in both themes |
| Overflow in dark only | fails in the dark pass only |
| Preview pinned to one theme | fails |
| "Evidence" in a preview | fails |
| Story that does not compile | lane fails at compile |

### Required Artifacts and Key Links

`verify.artifacts` passes for all nine plans. `verify.key-links` cannot match these links, which are behavioral and not literal paths, so they were checked by hand or by the runs above.

| Link | Status |
|---|---|
| Render spec reads every `*.story.exs` from disk; runs on mobile-chromium only | WIRED |
| Coverage test reads story ASTs and `/audit` routes from the router | WIRED |
| Health messages and Coverage page share `CaptureDecision` holds and sentences | WIRED |
| Redaction hint asks `FindingFix.rerun_advice` | WIRED |
| Lookup, More filters and Redaction rows report toggles to server-held state | WIRED |
| Checklist links to DESIGN-SYSTEM.md | WIRED |
| Saved-result title uses `--tl-font-size-subtitle` | WIRED |

### Behavioral Spot-Checks

| Check | Result | Status |
|---|---|---|
| 11 focused library test files (messages, matrix commands, hints, disclosures, previews, docs, copy, style) | 753 tests, 0 failures | PASS |
| 5 example-app test files (coverage, coherence, seed, vendored client, stories) | 97 tests, 0 failures | PASS |
| Disclosure browser tests and two extra probes | 7 passed | PASS |
| PR #131 browser lanes, desktop and mobile | passed (mobile 583 passed, 39 skipped) | PASS |
| PR #131 `Build and test (latest)` | first attempt: 1 timeout in the 1060 tests of partition 4; rerun passed | PASS (W1) |

The full suite was not rerun locally. PR #131 covers it.

### Requirements Coverage

| Requirement | Status | Evidence |
|---|---|---|
| SWP-01 | SATISFIED | Truth 1 |
| SWP-02 | SATISFIED | Truth 2, with W5 |
| SWP-03 | SATISFIED | Truth 3, with W6 |
| SWP-04 | SATISFIED | Truth 2 |
| CAT-01 | SATISFIED | Truth 4 |
| CAT-05 | SATISFIED | Truth 5 |
| COV-05 (Phase 272, listed by plans 02 to 04) | SATISFIED | Truth 7 |

No Phase 273 requirement is left unclaimed.

### Decision Coverage

All trackable CONTEXT.md decisions are honored by shipped artifacts (18/18). D-18 small items are present, no version file changed, and CHANGELOG has the Unreleased entries.

### Test Quality and Anti-Patterns

No `TBD`, `FIXME`, `XXX` or `TODO` in added lines. The only new skips are two project conditions (mobile-only tests). No circular or disabled tests carry a requirement. The style golden is a snapshot, so the 24px result was checked separately in a browser.

## Warnings

**W1. One CI test timed out once on the head commit.** On the first attempt, `test/threadline/operator_surface/stress_router_test.exs:479` passed the 180 s limit in `Build and test (latest)`. A rerun of the job passed, and all PR #131 checks are now green. The phase does not change that test. It takes 28.9 s locally on this branch and 27.9 and 28.1 s with `origin/main` library code. It can block an unrelated PR if it recurs.

**W2. One Redaction hint offers a command its Coverage row does not yet show.** Setup `key override_without_index: copy` (a `primary_key:` override with no unique index, plus a hand-added trigger). The hint says to run `mix threadline.gen.triggers --tables fix_matrix.orders`, with the index SQL at the start of the migration and the trigger removal at the end. The row shows only the index SQL, and the command after it is applied. The key finding message for that table prints no command. Following the hint as written was tested: it migrates, each write is recorded once, and the report then matches. D-17 speaks of finding messages and defines "would show" by the by-hand reasons and holds, both empty here, so this is not counted as a gap. If the hint must follow the row's order exactly, change `FindingFix.rerun_advice`.

**W3. A plain rerun hint appears for a configured table that does not exist.** There is no Coverage row for it. The migration fails loudly and nothing is stored or lost. Already in `deferred-items.md`.

**W4. No repository test asserts page and message command agreement across the matrix.** `fix_matrix_messages_test.exs` checks for harm (less, twice or hidden values). Agreement is asserted only on chosen cases. It holds today (truth 7), and adding the assertion to the sweep would keep it so.

**W5. Two words from the glossary's avoid list remain, both older than this phase.**
- `evidence_live.ex:490` says "No recorded provenance metadata." The library always writes provenance, so only a row written outside it shows this.
- Row history says "snapshot" ("View snapshot at", "Selected snapshot") for the row's state at a time. That is a different meaning from the saved-result term the list sits under.

**W6. Some demo and fixture records are still not true to life.**
- The offboard cleanup's saved results (queued in February, running in May, completed at seed time) name a run that is not in the seeded cleanup history.
- Completed export fixtures lack `expires_at`, and the demo's failed export has a free-text error (both in `deferred-items.md`).

**W7. The render check does not see content clipped inside a preview** (review IN-03). D-13 does not ask for it.

**W8. Open items an operator or integrator could meet**, all recorded or known:
- Some hand edits to a capture function (before-values, `NEW`/`OLD` fields) are still read as generator-written. An offered command would replace such a function, including anything the edit hid. W-c covers only `=` and `INSERT` values.
- A tool that runs only a switched-off finding's `details.statements` records each write twice where another trigger is on.
- Server-held disclosures opened before the view joins can still close.
- LiveView 1.0 is allowed by the package but the disclosure behavior is not tested on it.

## Human Verification

N/A. Everything in the success criteria was checked by test or browser run.

## Gaps Summary

No gaps. Rules, wording, data, both new checks and both added items hold in the code.

---

_Verifier: Claude (gsd-verifier)_
