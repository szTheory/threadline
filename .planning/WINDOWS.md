---
schema_version: 1
open_count: 0
waived_count: 40
fixed_count: 30
total_count: 70
last_updated: 2026-11-20T23:15:13.226Z
---

# Broken Windows Ledger

> Cross-phase defect register. With `workflow.windows_enforce` enabled, `/gsd-ship` blocks while `open_count > 0`.
> Waive with `gsd-tools windows waive <id> "<reason>"` (reason required).
> Mark fixed with `gsd-tools windows fixed <id>`.

| id | phase | kind | file | line | description | status | reason | recorded_at | resolved_at |
|----|-------|------|------|------|-------------|--------|--------|-------------|-------------|
| 1 | 198 | unrun-verify | .github/workflows/flake-detection.yml |  | GREEN-11: the two-dispatch dedup demonstration (two runs writing to one ci-flake issue) could not be run -- workflow_dispatch requires the workflow on the remote default branch and plan 198-06 is forbidden to push. Classifier logic proven locally against four real captured logs; the live dedup path is unrun. | fixed |  | 2026-08-28T02:00:11.304Z | 2026-10-26T00:36:45.519Z |
| 2 | 198 | deviation | test/threadline/phase06_nyquist_ci_contract_test.exs |  | Pre-existing CONTRIBUTING.md List 1 drift (only-in-jobs=[verify-capture, verify-mechanical]) leaves this file red. Deferred and explicitly unowned in 198-TRIAGE.md; out of 198-06 scope, not auto-fixed. | fixed |  | 2026-08-28T02:00:18.816Z | 2026-08-28T14:32:17.826Z |
| 3 | 198 | deviation | .planning/phases/198-green-bringup/deferred-items.md |  | mix ci.all fails at verify.example (examples/threadline_phoenix DemoContractTest) - pre-existing, unrelated to storage_schema defect class, out of 198-12 scope | fixed |  | 2026-08-28T14:31:57.746Z | 2026-10-26T00:37:03.743Z |
| 4 | 198 | deviation | .planning/phases/198-green-bringup/198-13-SUMMARY.md |  | GREEN-07 not verified this run — local commits unpushed by explicit orchestrator constraint; origin/main CI still red on last observed run 33138291361 | fixed |  | 2026-08-28T14:45:38.316Z | 2026-10-26T00:37:03.814Z |
| 5 | 198 | deviation | .github/workflows/branch-protection.yml | 27 | CR-03 (WARNING, carried-forward): permissions: contents: read means the classic-protection-not-stacking check (block c) can't distinguish a real 403 (no admin scope) from a genuine absence, so it is unfalsifiable in CI; passed locally only because the operator token carries admin. | fixed |  | 2026-08-28T14:45:45.225Z | 2026-10-26T00:37:03.883Z |
| 6 | 198 | deviation | bin/verify-branch-protection | 95 | CR-04 (WARNING, carried-forward): the check-runs API call (block b) needs checks: read, same missing-scope root cause as CR-03; any API failure yields an empty EMITTED_COUNT which the pipeline treats as pass. Fails closed today so benign, but rests on the same fragile foundation. | fixed |  | 2026-08-28T14:45:47.085Z | 2026-10-26T00:37:03.956Z |
| 7 | 198 | deviation | .github/rulesets/main.json |  | CR-05 (WARNING, carried-forward): the checked-in ruleset snapshot is never diffed against live GitHub state, so a bypass_actor added via the UI or enforcement flipped to evaluate would pass all three verify-branch-protection blocks silently -- directly undermines the accepted merge lock predicated on bypass_actors: []. | waived | routed to v1.48 per 246-DEBT-REGISTER.md#W7 | 2026-08-28T14:45:48.828Z | 2026-10-26T00:37:04.029Z |
| 8 | 198 | deviation | .planning/phases/198-green-bringup/198-17-SUMMARY.md |  | verify.example_browser (desktop-chromium+mobile-chromium, full/unbounded) surfaces 28 pre-existing failures across 14 unrelated tests (find-mobile, phase-135/173/175/177-uat, screenshot-regression, screenshots, register) that CI's maxFailures:5 ceiling was masking -- previously invisible because the ceiling always aborted at the first 5. Unrelated to and not caused by this plan's 2-line fix (198-17); out of 198-17 scope; needs a follow-up gap-closure plan before the browser lane's next CI run can conclude success. | fixed |  | 2026-08-28T17:31:39.078Z | 2026-10-26T00:37:04.102Z |
| 9 | 198 | deviation | examples/threadline_phoenix/e2e/tests/operator-accessibility.spec.ts | 655 | New discovery (plan 198-27): mobile-chromium-only focus flake on #stress-dropdown-button (opens stress rendered widgets test), out of scope for 198-27's declared files, unassigned cluster, needs follow-up diagnosis | waived | Not reproduced: the browser lane has run at exactly the 8 screenshot failures since phase 201, with this test passing on both projects (246-DEBT-REGISTER.md#W9) | 2026-08-28T22:34:01.414Z | 2026-10-26T00:37:04.175Z |
| 10 | 198 | deviation | examples/threadline_phoenix/e2e/tests/operator-accessibility.spec.ts | 565 | New discovery (plan 198-28 post-merge re-validation): Exports queue Expired/File-unavailable text not found on both projects, likely seed-state shape changed by 198-25's exports seed rewrite; out of scope for 198-28's declared files, unassigned cluster, needs follow-up diagnosis | fixed |  | 2026-08-28T23:00:49.827Z | 2026-10-26T00:37:04.249Z |
| 11 | 198 | deviation | examples/threadline_phoenix/e2e/tests/operator-prove-mobile.spec.ts | 38 | New discovery (plan 198-28 post-merge re-validation): exports dense state Expired/File-unavailable text not found on both projects, same shape as operator-accessibility.spec.ts:565 discovery, likely seed-state shape changed by 198-25's exports seed rewrite; out of scope for 198-28's declared files, unassigned cluster, needs follow-up diagnosis | fixed |  | 2026-08-28T23:00:55.589Z | 2026-10-26T00:37:04.328Z |
| 12 | 198 | deviation | examples/threadline_phoenix/e2e/tests/operator-accessibility.spec.ts | 565 | CORRECTS entry #10: root cause established (plan 198-28 Task 3) — NOT a demo-seed content change (demo/seed/exports.ex was not touched by any plan this round). Actual cause: fix(198-25) commit e6f3cd5d changed the completed-expired export job's rendered label from Expired to Export expired (lowercase e), breaking this test's /Expired\|File unavailable/ regex (capital E). Still out of scope for 198-28's declared files; needs follow-up plan to update the regex/assertion to match the corrected canonical copy. | fixed |  | 2026-08-28T23:20:26.077Z | 2026-10-26T00:37:04.410Z |
| 13 | 198 | deviation | examples/threadline_phoenix/e2e/tests/operator-prove-mobile.spec.ts | 38 | CORRECTS entry #11: same root cause as entry #12 (fix(198-25) commit e6f3cd5d's Expired to Export expired label change broke this file's /Expired\|File unavailable/ regex, capital E). Not a seed-content change. Still out of scope for 198-28's declared files; needs follow-up plan to update the assertion. | fixed |  | 2026-08-28T23:20:32.409Z | 2026-10-26T00:37:04.482Z |
| 14 | 198 | deviation | examples/threadline_phoenix/e2e/tests/operator-screenshot-regression.spec.ts | 108 | dense Timeline screenshot (both projects) left open per plan 198-28's Task 2 decision (no baseline regeneration). Diff spans the whole page layout (header + rows), not a single volatile field; visually consistent with the baseline predating multiple accumulated UI changes across prior phases, not this round's changes. Not maskable. See .planning/audits/198-round4-playwright.md cluster reconciliation. | waived | routed to SEED-008 per 246-DEBT-REGISTER.md#W14 | 2026-08-28T23:20:39.892Z | 2026-10-26T00:37:04.559Z |
| 15 | 198 | deviation | examples/threadline_phoenix/e2e/tests/operator-screenshot-regression.spec.ts | 115 | row-history drawer screenshot (both projects) left open per plan 198-28's Task 2 decision. Genuinely improved: locator was fixed from the full-viewport drawer container to the bounded .tl-drawer panel (desktop diff dropped from ratio 0.53 to 0.19, width now matches), but a residual height/content diff remains, not resolvable without baseline regeneration. See .planning/audits/198-round4-playwright.md. | waived | routed to SEED-008 per 246-DEBT-REGISTER.md#W15 | 2026-08-28T23:20:46.296Z | 2026-10-26T00:37:04.631Z |
| 16 | 198 | deviation | examples/threadline_phoenix/e2e/tests/operator-screenshot-regression.spec.ts | 127 | Exports screenshot (both projects) left open per plan 198-28's Task 2 decision. The getByRole assertion-rot cause was fixed (exact: true); the residual screenshot diff is a legitimate, already-shipped visual change from this round's own fix(198-25) e6f3cd5d (Expired -> Export expired label), which Task 2 explicitly forbids resolving via baseline regeneration. See .planning/audits/198-round4-playwright.md. | waived | routed to SEED-008 per 246-DEBT-REGISTER.md#W16 | 2026-08-28T23:20:53.239Z | 2026-10-26T00:37:04.704Z |
| 17 | 198 | deviation | examples/threadline_phoenix/e2e/tests/operator-screenshot-regression.spec.ts | 136 | Retention screenshot (both projects) left open per plan 198-28's Task 2 decision. Diff render shows a different retention-run row count/order between expected and received -- seeded retention-run history that varies with real pruner execution timing, not a single volatile field a mask locator can cover. Not resolvable without a seed-determinism fix (architectural, out of scope) or baseline regeneration (forbidden). See .planning/audits/198-round4-playwright.md. | waived | routed to SEED-008 per 246-DEBT-REGISTER.md#W17 | 2026-08-28T23:20:59.854Z | 2026-10-26T00:37:04.777Z |
| 18 | 198 | deviation | examples/threadline_phoenix/test/threadline_phoenix/demo_reset_test.exs | 56 | CI-only ExUnit.TimeoutError (60000ms) at demo_reset_test.exs:69 -- System.cmd shells out to a MIX_ENV=prod mix demo.reset that must cold-compile the example app and deps before reaching the DEMO_ALLOW_RESET guard, with no @tag timeout budget. Sole blocker between current state and GREEN-04 on measured CI run 33253587315. Passes locally (warm _build/prod, 109 tests 0 failures). Not fixed in 198-29 (documentation-only files_modified); candidate for a round-5 plan. | fixed |  | 2026-08-29T13:12:34.726Z | 2026-10-26T00:37:04.848Z |
| 19 | 198 | deviation | examples/threadline_phoenix/e2e/tests/operator-responsive-mobile-first.spec.ts | 577 | Un-inventoried CI-only Playwright failure on run 33253587315: getByRole('heading', {name: 'Row history', exact: true}) not found at operator-responsive-mobile-first.spec.ts:475 (helper), reached from :587/:584. Appears in no row of .planning/audits/198-round4-playwright.md (grep -c returns 0). Root cause NOT established -- diagnosis requires source outside 198-29's documentation-only files_modified. Candidate for a round-5 plan. | fixed |  | 2026-08-29T13:12:40.719Z | 2026-10-26T00:37:04.920Z |
| 20 | 198 | deviation | examples/threadline_phoenix/e2e/tests/operator-accessibility.spec.ts | 565 | SETTLES entry #10/#12 (round 5): plan 198-31 fixed the /Expired\|File unavailable/ regex, re-anchoring it to /Export expired\|File unavailable/ (commit 82a517a0), matching the canonical Presentation.export_status_label/2 copy. Local re-run passed both projects (198-31-SUMMARY.md). Not a demo-seed content change; entries #10/#12's original text is unmodified per this ledger's append-only rule. | fixed |  | 2026-08-30T21:16:10.521Z | 2026-10-26T00:37:04.993Z |
| 21 | 198 | deviation | examples/threadline_phoenix/e2e/tests/operator-prove-mobile.spec.ts | 38 | SETTLES entry #11/#13 (round 5): plan 198-31 fixed the /Expired\|File unavailable/ regex, re-anchoring it to /Export expired\|File unavailable/ (commit 82a517a0), same cause and fix as entry #20 (accessibility spec). Local re-run passed both projects (198-31-SUMMARY.md). Entries #11/#13's original text is unmodified per this ledger's append-only rule. | fixed |  | 2026-08-30T21:16:16.948Z | 2026-10-26T00:37:05.071Z |
| 22 | 198 | deviation | examples/threadline_phoenix/test/threadline_phoenix/demo_reset_test.exs | 56 | SETTLES entry #18 (round 5): plan 198-30 moved the cold MIX_ENV=prod mix compile out of the per-test ExUnit timeout budget into a setup_all block (commit 1fe99275), eliminating the 60000ms ExUnit.TimeoutError this entry recorded. Measured cold compile=30.3s, warm=0.73s, warm guard-only mix demo.reset=0.748s (comfortably inside the 60000ms default; no @tag timeout: needed). Local mix verify.example = 109/0 twice, per D-01 a readiness signal only -- the measured-CI re-run is plan 198-37's concern, not proven closed here. Entry #18's original text is unmodified per this ledger's append-only rule. | fixed |  | 2026-08-30T21:16:24.387Z | 2026-10-26T00:37:05.142Z |
| 23 | 198 | deviation | examples/threadline_phoenix/e2e/tests/operator-responsive-mobile-first.spec.ts | 577 | SETTLES entry #19 (round 5): plan 198-31 established the cause (the shared expectOperatorChrome helper's mobile-nav-toggle click firing the row-history drawer's own phx-click-away, row_history_component.ex, dismissing the drawer and navigating away before the Row history heading assertion runs), confirmed by direct standalone reproduction outside the harness, and fixed at cause test-side with a scoped exerciseMobileNav opt-out for the row-history route (commit 887198c6). This was a fix at cause, not an honest halt -- no lib/ file was touched. Local re-run passed both projects across 3 repeated runs (.planning/audits/198-round5-playwright.md, 198-31-SUMMARY.md coverage D2). Entry #19's original text is unmodified per this ledger's append-only rule. | fixed |  | 2026-08-30T21:16:31.136Z | 2026-10-26T00:37:05.212Z |
| 24 | 198 | deviation | .planning/STATE.md |  | state.advance-plan parsed legacy body position and required reconciliation to Plan 53 of 55 | waived | Obsolete process record: a GSD bookkeeping reconciliation for a closed phase; no code defect (246-DEBT-REGISTER.md#W24) | 2026-09-09T22:11:55.348Z | 2026-10-26T00:37:05.283Z |
| 25 | 198 | deviation | .planning/STATE.md |  | Canonical state.advance-plan incremented stale prose position to 2 of 65; reconciled prose to structured 66 of 66 progress | waived | Obsolete process record: a GSD bookkeeping reconciliation for a closed phase; no code defect (246-DEBT-REGISTER.md#W25) | 2026-09-10T22:19:12.757Z | 2026-10-26T00:37:05.360Z |
| 26 | 199 | deviation | test/threadline/operator_surface/operator_surface_fixture_contract_test.exs |  | Plan verify used unsupported mix test -x flag; execution used --max-failures 1 for RED and the unmodified targeted command for final GREEN verification | waived | Obsolete process record: the plan command was corrected at execution time; no code defect (246-DEBT-REGISTER.md#W26) | 2026-09-11T04:40:32.551Z | 2026-10-26T00:37:05.437Z |
| 27 | 199 | deviation | .planning/ROADMAP.md |  | roadmap.update-plan-progress could not write the legacy Phase 199 0/TBD row; executor reconciled the checklist and progress row to 4/14 In Progress from live PLAN/SUMMARY counts | waived | Obsolete process record: roadmap bookkeeping for an archived phase (246-DEBT-REGISTER.md#W27) | 2026-09-11T04:42:10.923Z | 2026-10-26T00:37:05.508Z |
| 28 | 199 | deviation | test/threadline/removed_artifact_contract_test.exs |  | Plan 199-09 verify used unsupported mix test -x flag; execution used the same focused file list without -x for valid RED/GREEN and final verification | waived | Obsolete process record: the plan command was corrected at execution time; no code defect (246-DEBT-REGISTER.md#W28) | 2026-09-11T04:53:19.815Z | 2026-10-26T00:37:05.579Z |
| 29 | 199 | deviation | .planning/ROADMAP.md |  | Plan 199-09 roadmap.update-plan-progress could not write the Phase 199 plan checklist/progress row; executor reconciled both to 5/14 In Progress from live PLAN/SUMMARY counts | waived | Obsolete process record: roadmap bookkeeping for an archived phase (246-DEBT-REGISTER.md#W29) | 2026-09-11T04:56:33.631Z | 2026-10-26T00:37:05.649Z |
| 30 | 199 | deviation | test/threadline/clean_checkout_contract_test.exs |  | Plan 199-10 replaced unsupported mix test -x verification syntax with --max-failures 1 on the installed Mix version | waived | Obsolete process record: the plan command was corrected at execution time; no code defect (246-DEBT-REGISTER.md#W30) | 2026-09-11T05:08:59.068Z | 2026-10-26T00:37:05.720Z |
| 31 | 199 | deviation | bench/audit_capture_bench.exs |  | Plan 199-10 formatted newly-owned benchmark entrypoints when child-aware formatter coverage exposed drift | fixed |  | 2026-09-11T05:08:59.148Z | 2026-10-26T00:37:05.795Z |
| 32 | 199 | deviation | .planning/ROADMAP.md |  | Plan 199-10 roadmap.update-plan-progress could not write the legacy Phase 199 plan checklist/progress row; executor reconciled both to 6/14 In Progress from live PLAN/SUMMARY counts | waived | Obsolete process record: roadmap bookkeeping for an archived phase (246-DEBT-REGISTER.md#W32) | 2026-09-11T05:11:30.303Z | 2026-10-26T00:37:05.868Z |
| 33 | 199 | deviation | .planning/ROADMAP.md |  | roadmap.update-plan-progress could not edit the legacy Phase 199 layout; reconciled eight summary-backed plans manually | waived | Obsolete process record: roadmap bookkeeping for an archived phase (246-DEBT-REGISTER.md#W33) | 2026-09-11T14:19:51.495Z | 2026-10-26T00:37:05.941Z |
| 34 | 199 | todo | examples/threadline_phoenix/e2e/critic/label.ts | 708 | Pre-existing pair-label token wiring remains unimplemented outside Plan 199-05 filesystem scope | waived | Obsolete with DEBT-02: critic/label.ts was deleted in C2 (246-DEBT-REGISTER.md#W34) | 2026-09-11T14:38:01.325Z | 2026-10-26T00:37:06.013Z |
| 35 | 199 | deviation | .planning/ROADMAP.md |  | Plan 199-05 roadmap.update-plan-progress could not write the legacy Phase 199 layout; executor reconciled the checklist and progress row to 9/14 from live summaries | waived | Obsolete process record: roadmap bookkeeping for an archived phase (246-DEBT-REGISTER.md#W35) | 2026-09-11T14:38:55.777Z | 2026-10-26T00:37:06.084Z |
| 36 | 199 | deviation | .planning/ROADMAP.md |  | roadmap.update-plan-progress returned missing_phase_details; Plan 199-11 and 11/14 progress were reconciled manually | waived | Obsolete process record: roadmap bookkeeping for an archived phase (246-DEBT-REGISTER.md#W36) | 2026-09-11T15:05:01.279Z | 2026-10-26T00:37:06.155Z |
| 37 | 199 | deviation | test/fixtures/operator_surface/critic-scores/.gitkeep |  | Created the exact critic-scores destination parent after the fifth literal git mv initially found it absent. | waived | Obsolete with DEBT-02: the critic-scores directory was deleted in C4 (246-DEBT-REGISTER.md#W37) | 2026-09-11T15:27:46.709Z | 2026-10-26T00:37:06.225Z |
| 38 | 199 | deviation | test/threadline/operator_surface/operator_surface_fixture_contract_test.exs |  | Adapted the live corpus validator to mechanical_floors, synthetic-set non-vacuity, suffixed scorecards, and veto-ordering semantics. | waived | Obsolete with DEBT-02: the mechanical floor and scorecard corpus were removed in C3b and C4 (246-DEBT-REGISTER.md#W38) | 2026-09-11T15:27:46.846Z | 2026-10-26T00:37:06.298Z |
| 39 | 199 | deviation | .planning/phases/199-decouple/199-08-PLAN.md |  | Replaced unsupported mix test -x verification flag with --max-failures 1. | waived | Obsolete process record: the plan command was corrected at execution time; no code defect (246-DEBT-REGISTER.md#W39) | 2026-09-11T15:27:46.980Z | 2026-10-26T00:37:06.370Z |
| 40 | 199 | deviation | .planning/refute/transcripts/refute.veto-ordering.off-token-accent.json |  | Restored pre-existing untracked scorecard and refute outputs moved physically by directory git mv to their original planning paths. | waived | Obsolete with DEBT-02: the refute corpus is gone and .planning/refute no longer exists (246-DEBT-REGISTER.md#W40) | 2026-09-11T15:27:47.126Z | 2026-10-26T00:37:06.443Z |
| 41 | 199 | deviation | .planning/ROADMAP.md |  | Plan 199-08 roadmap.update-plan-progress returned missing_phase_details; executor reconciled the checklist and summary-backed progress row to 12/14. | waived | Obsolete process record: roadmap bookkeeping for an archived phase (246-DEBT-REGISTER.md#W41) | 2026-09-11T15:30:08.403Z | 2026-10-26T00:37:06.520Z |
| 42 | 199 | unmet-truth | test/threadline/dialyzer_ignore_contract_test.exs | 32 | Full-build Dialyzer remains red because the sealed 22-file warning-origin set exceeds Plan 199-13's 14-file authority | fixed |  | 2026-09-11T15:42:53.646Z | 2026-10-26T00:37:06.604Z |
| 43 | 199 | unrun-verify | .planning/phases/199-decouple/199-13-PLAN.md |  | Task 2 unused-filter verification was not run because Task 1 tripped the mandatory re-planning gate | waived | Obsolete process record: the re-planned 199 plans ran and the phase verified 40/40 (246-DEBT-REGISTER.md#W43) | 2026-09-11T15:42:53.810Z | 2026-10-26T00:37:06.679Z |
| 44 | 199 | deviation | .planning/ROADMAP.md |  | Plan 199-13 roadmap.update-plan-progress returned missing_phase_details; executor marked the plan halted and Plan 199-14 blocked without increasing the 12/14 complete count. | waived | Obsolete process record: roadmap bookkeeping for an archived phase (246-DEBT-REGISTER.md#W44) | 2026-09-11T15:43:16.489Z | 2026-10-26T00:37:06.751Z |
| 45 | 199 | deviation | .planning/ROADMAP.md | 510 | roadmap.update-plan-progress could not update Phase 199; Plan 199-15 checklist row was marked manually. | waived | Obsolete process record: roadmap bookkeeping for an archived phase (246-DEBT-REGISTER.md#W45) | 2026-09-11T18:05:30.592Z | 2026-10-26T00:37:06.824Z |
| 46 | 199 | deviation | .planning/STATE.md |  | state.advance-plan used stale pre-replan 14-plan position; executor reconciled Current Position to runnable Plan 16 of 21 after Plan 199-15 completion. | waived | Obsolete process record: a GSD bookkeeping reconciliation for a closed phase (246-DEBT-REGISTER.md#W46) | 2026-09-11T18:06:20.458Z | 2026-10-26T00:37:06.896Z |
| 47 | 199 | deviation | .planning/phases/199-decouple/199-17-SUMMARY.md |  | Temporary named Node tests were required to make source-verifier RED evidence machine-classifiable. | waived | Obsolete process record: throwaway RED scaffolding; the slice verifier is contract-tested at HEAD (246-DEBT-REGISTER.md#W47) | 2026-09-11T18:46:58.670Z | 2026-10-26T00:37:06.967Z |
| 48 | 199 | deviation | .planning/ROADMAP.md |  | Roadmap progress required manual reconciliation after the SDK returned missing_phase_details. | waived | Obsolete process record: roadmap bookkeeping for an archived phase (246-DEBT-REGISTER.md#W48) | 2026-09-11T18:46:58.760Z | 2026-10-26T00:37:07.038Z |
| 49 | 199 | deviation | .planning/ROADMAP.md |  | Reconciled Phase 199 Plan 19 roadmap progress manually after roadmap.update-plan-progress returned missing_phase_details | waived | Obsolete process record: roadmap bookkeeping for an archived phase (246-DEBT-REGISTER.md#W49) | 2026-09-11T19:27:17.503Z | 2026-10-26T00:37:07.108Z |
| 50 | 199 | deviation | .github/workflows/ci.yml |  | Temporary exact measurement-branch push trigger added for the cold run and removed after evidence collection | waived | Obsolete process record: the trigger was removed after evidence collection (246-DEBT-REGISTER.md#W50) | 2026-09-11T20:29:40.961Z | 2026-10-26T00:37:07.179Z |
| 51 | 199 | deviation | test/threadline/ci_topology_contract_test.exs |  | Tracer workflow-header matcher corrected to follow the established two-line roster contract | waived | Obsolete process record: an in-plan correction, already applied (246-DEBT-REGISTER.md#W51) | 2026-09-11T20:29:41.049Z | 2026-10-26T00:37:07.251Z |
| 52 | 199 | deviation | .planning/ROADMAP.md |  | Plan 199-14 roadmap progress and next-plan position reconciled manually after roadmap.update-plan-progress returned missing_phase_details | waived | Obsolete process record: roadmap bookkeeping for an archived phase (246-DEBT-REGISTER.md#W52) | 2026-09-11T20:30:32.770Z | 2026-10-26T00:37:07.322Z |
| 53 | 199 | deviation | test/threadline/main_ci_observer_contract_test.exs |  | Plan 199-21 formatted two pre-existing contract files exposed by the planning-free aggregate format gate. | fixed |  | 2026-09-11T21:44:55.050Z | 2026-10-26T00:37:07.393Z |
| 54 | 199 | deviation | test/threadline/removed_artifact_contract_test.exs |  | Plan 199-21 removed hidden physical planning dereferences and supplied clean-clone npm/dev-PLT prerequisites required by the exact aggregate. | waived | Obsolete process record: an in-plan change, already applied (246-DEBT-REGISTER.md#W54) | 2026-09-11T21:44:55.155Z | 2026-10-26T00:37:07.462Z |
| 55 | 199 | deviation | mix.exs |  | Plan 199-21 aligned local aggregate Dialyzer environment and browser projects with the committed CI topology. | waived | Obsolete process record: an in-plan change, already applied (246-DEBT-REGISTER.md#W55) | 2026-09-11T21:44:55.260Z | 2026-10-26T00:37:07.533Z |
| 56 | 199 | deviation | examples/threadline_phoenix/e2e/tests/operator-prove-mobile.spec.ts | 130 | Plan 199-21 fixed cross-scroll-state browser geometry sampling without relaxing the ordering assertion. | fixed |  | 2026-09-11T21:44:55.367Z | 2026-10-26T00:37:07.603Z |
| 57 | 199 | deviation | .planning/ROADMAP.md |  | Plan 199-21 roadmap.update-plan-progress returned missing_phase_details; executor reconciled the final checklist and 21/21 completion row manually. | waived | Obsolete process record: roadmap bookkeeping for an archived phase (246-DEBT-REGISTER.md#W57) | 2026-09-11T21:45:35.919Z | 2026-10-26T00:37:07.675Z |
| 58 | 200 | deviation | test/threadline/guide_graph_contract_test.exs |  | Guide graph resolver omitted repository-local resources and underscores in normalized anchors | fixed |  | 2026-09-12T11:57:02.663Z | 2026-09-12T11:57:17.853Z |
| 59 | 200 | deviation | guides/getting-started-saas.md |  | Adopt landing omitted three assigned guide routes required by the exact graph | fixed |  | 2026-09-12T11:57:02.743Z | 2026-09-12T11:57:17.929Z |
| 60 | 200 | deviation | mix.exs |  | Generated ExDoc did not ship the README theme-aware logo assets | fixed |  | 2026-09-12T11:57:02.821Z | 2026-09-12T11:57:18.005Z |
| 61 | 200 | unrun-verify | lib/threadline/operator_surface/mechanical_checker.ex | 729 | Repository-wide verify.format is blocked by a pre-existing formatting defect from Plan 200-16; Plan 200-13 owned files pass format checks | waived | Obsolete with DEBT-02: mechanical_checker.ex was deleted in C3b (246-DEBT-REGISTER.md#W61) | 2026-09-12T12:02:55.570Z | 2026-10-26T00:37:07.745Z |
| 62 | 201 | deviation | examples/threadline_phoenix/e2e/tests/operator-screenshot-regression.spec.ts | 108 | Plan 201-05 gate amendment: the browser lane's 8 screenshot-regression failures (cases 108 dense-Timeline, 115 row-history, 136 Exports, 145 Retention, each on desktop-chromium and mobile-chromium) are PROVEN pre-existing, not a Phase 201 regression. Measured both ways: at phase HEAD the lane is 82 passed / 8 failed, and with Phase 201's five LiveView modules reverted to fecfe684 the identical 8 fail and the same 2 Home cases pass. Phase 201's entire production delta is 21 deleted data-earned-flow/data-persona/data-jtbd attribute lines and nothing else, which cannot alter raster output. Baselines last written in 180-04 (799c7d6e) and left byte-identical (hashes sealed in .planning/audits/201-rendered-output-evidence.md). The plan's original verify clause demanded a fully green lane, unsatisfiable without the baseline regeneration the same plan prohibits; it is amended to an exact non-regression gate pinning this 8-failure set, Home passing, immutable PNG hashes, and all 82 behavior/a11y/responsive cases green. Supersedes nothing; complements open entries 8, 14, 15. Also corrected: the clause invoked `playwright test` directly, which starts no app server and yields 45 spurious ~50ms invalid-URL failures; the lane must run via mix verify.example_browser / run-e2e.sh. | waived | routed to SEED-008 per 246-DEBT-REGISTER.md#W62 | 2026-09-21T00:00:00.000Z | 2026-10-26T00:37:07.820Z |
| 63 | 202 | unrun-verify | .planning/phases/202-release-0-10-0/202-05-PLAN.md |  | Plan 202-05 holds at Task 1: mix ci.all and mix verify.release both RED at 0.9.0; three born-red causes (dialyzer MixProject unknown_function, 29 mix docs warnings, hardcoded ~> 0.9.0 in release_artifact_contract_test.exs:345) block the publish | fixed |  | 2026-09-22T15:39:03.519Z | 2026-10-26T00:37:07.893Z |
| 64 | 235 | deviation | guides/getting-started-saas.md |  | Adopt landing links added to route the stability and supported-table guides into the tested guide graph. | waived | Obsolete process record: an in-plan doc change, already applied (246-DEBT-REGISTER.md#W64) | 2026-10-07T00:50:08.368Z | 2026-10-26T00:37:07.965Z |
| 65 | 243 | skipped-test | examples/threadline_phoenix/e2e/tests/operator-page-capture.spec.ts | 434 | Legacy reference capture is skipped in receipt-bound evidence mode to keep accepted Phase 238 snapshots read-only. | waived | Intentional read-only evidence mode skips the legacy snapshot recapture; fresh route-capture produced the required full-shell evidence. | 2026-10-11T03:34:46.995Z | 2026-10-11T03:35:02.460Z |
| 66 | 243 | deviation | examples/threadline_phoenix/e2e/support/operator-candidate-review.ts |  | Historical generated asset drift is disclosed while candidate local assets remain strictly verified. | fixed |  | 2026-10-11T03:34:47.109Z | 2026-10-11T03:35:02.236Z |
| 67 | 243 | deviation | test/partition_weights.txt |  | Candidate identity now includes the required sorted CI partition-weight inventory. | fixed |  | 2026-10-11T03:34:47.219Z | 2026-10-11T03:35:02.350Z |
| 68 | 259 | deviation | examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts |  | Fixed the undefined captureState browser-helper reference exposed by the overlay baseline before browser interaction. | fixed |  | 2026-11-17T18:52:39.215Z | 2026-11-17T18:52:55.276Z |
| 69 | 266 | deviation | examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs | 1475 | The Storybook variation contract mismatch was cleared by ID-based Empty State and Error State assertions plus the complete expected-ID lists; the full owner passed (43 tests, 0 failures). | fixed | Quick 261120-o20, commit 9c316c0e | 2026-11-20T21:26:11.615Z | 2026-11-20T22:41:08Z |
| 70 | 266 | deviation | test/threadline/operator_surface/live/policy_redaction_live_test.exs | 210 | The new configured zero-count cases selected `public`; existing deployed trigger rows from other fixtures invalidated two exact-table assertions before the zero-count copy checks ran (20 tests, 2 failures). The existing `support` schema helper provides an isolated test path; the maintainer authorized one final mounted owner run after this correction. | fixed | Final attempt authorized; do not retry on failure. | 2026-11-20T22:57:42Z | 2026-11-20T23:15:13.226Z |
| 84 | 266 | test-run | test/threadline/operator_surface/fonts_test.exs; test/threadline/operator_surface/style_contract_test.exs; test/threadline/operator_surface/style_byte_lock_test.exs; test/threadline/operator_surface/copy_contract_test.exs |  | One bounded focused root contract retest after updating the intentional CSS golden, type contracts, and obsolete Redaction copy assertion. Elixir/OTP and formatting checked; uses isolated DB_PORT=5433. | failed | The focused invocation ran 91 tests; 3 stale style selectors failed. The selected Storybook and Redaction copy contracts passed. Corrected the selector contracts and will run only the 3 affected tests. | 2026-11-22T18:07:49Z |  |
| 85 | 266 | test-run | examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs | 3314 | One selected reusable Redaction table-list variation test after adding empty-rule unreadable and multiple-trigger cases; no full Storybook owner. Format, inventory JSON, and isolated DB_PORT=5433 checked before invocation. | fixed | `DB_HOST=127.0.0.1 DB_PORT=5433 mix test test/threadline_phoenix_web/storybook_stories_test.exs:3314` passed: 49 tests loaded, 1 selected test passed, 48 excluded. | 2026-11-22T18:07:49Z | 2026-11-22T18:08:11Z |
| 86 | 266 | test-run | test/threadline/operator_surface/style_contract_test.exs | 315, 1171, 1812 | Selected retests for the three selector-contract failures from #84 after updating grouped-selector expectations. DB_PORT=5433, format and diff checked before invocation. | failed | Two selectors passed; the grouped selector still wasn't found because comments were included in the parsed selector list. The helper now strips CSS comments before parsing; one bounded targeted retest follows. | 2026-11-22T18:10:34Z |  |
| 87 | 266 | test-run | test/threadline/operator_surface/style_contract_test.exs | 315, 1171, 1812 | Final targeted retest of the three selector contracts after teaching the grouped-selector parser to skip CSS comments; DB_PORT=5433, formatting and diff checked before invocation. | fixed | `DB_HOST=127.0.0.1 DB_PORT=5433 mix test test/threadline/operator_surface/style_contract_test.exs:315 test/threadline/operator_surface/style_contract_test.exs:1171 test/threadline/operator_surface/style_contract_test.exs:1812` passed: 59 tests loaded, 3 selected passed, 56 excluded. | 2026-11-22T18:12:38Z | 2026-11-22T18:13:00Z |
| 88 | 266 | test-run | examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs | 3314 | Selected retest of the Redaction table-list component after adding excluded-only and replacement-only mismatch variations; does not run the full Storybook owner. DB_PORT=5433, format, inventory JSON and diff checked before invocation. | fixed | `MIX_ENV=test DB_HOST=127.0.0.1 DB_PORT=5433 mix test test/threadline_phoenix_web/storybook_stories_test.exs:3314` passed: 49 tests loaded, 1 selected test passed, 48 excluded. | 2026-11-22T18:14:43Z | 2026-11-22T18:15:21Z |
| 89 | 266 | test-run | examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs | 3314 | One selected table-list retest after independent review found that unreadable rows with no configured rules needed to state the app's actual field handling. The assertion now requires that state and still excludes an empty comparison matrix. Format, inventory JSON, diff and DB_PORT=5433 checked before invocation. | fixed | `MIX_ENV=test DB_HOST=127.0.0.1 DB_PORT=5433 mix test test/threadline_phoenix_web/storybook_stories_test.exs:3314` passed: 49 tests loaded, 1 selected test passed, 48 excluded. | 2026-11-22T18:20:14Z | 2026-11-22T18:20:55Z |
| 90 | 266 | test-run | test/threadline/operator_surface/live/policy_redaction_live_test.exs | 313, 497 | Focused schema/recheck selection was first invoked with unsupported `--grep`; runtime rejected the option before any test started. Toolchain, formatting, and DB_PORT=5433 preflight had passed. | failed | `MIX_ENV=test DB_HOST=127.0.0.1 DB_PORT=5433 mix test ... --grep ...` exited before ExUnit: Mix 1.17.3 reports `--grep : Unknown option`; no tests ran. Corrected to the documented `file:line` selectors for #91. | 2026-11-22T22:23:06Z |  |
| 91 | 266 | test-run | test/threadline/operator_surface/live/policy_redaction_live_test.exs | 313, 497 | One selected mounted run for changed recheck and immediate schema selection after correcting the unsupported selector. Uses isolated DB_PORT=5433; excludes the full mounted owner. | failed | `MIX_ENV=test DB_HOST=127.0.0.1 DB_PORT=5433 mix test test/threadline/operator_surface/live/policy_redaction_live_test.exs:313 test/threadline/operator_surface/live/policy_redaction_live_test.exs:497` ran 20 tests, 1 selected passed, 1 failed, 18 excluded. The failure was a stale expected unavailable-alert title; no LiveView form recovery ID was present. | 2026-11-22T22:23:06Z |  |
| 92 | 266 | test-run | test/threadline/operator_surface/live/policy_redaction_live_test.exs | 313, 497 | Bounded retest after switching the unavailable-title assertion to its stable alert label and adding a form recovery ID. Uses isolated DB_PORT=5433; excludes the full mounted owner. | failed | The selected run loaded 20 tests; the retry case still failed because the stale expected paragraph flattened markup around the schema into one string. The schema picker case passed. Updated the check to assert the message and schema fragments independently before #93. | 2026-11-22T22:23:06Z |  |
| 93 | 266 | test-run | test/threadline/operator_surface/live/policy_redaction_live_test.exs | 313, 497, 511 | Final targeted mounted run after updating the stale copy assertions; includes the actual “Check again” click case. | fixed | `MIX_ENV=test DB_HOST=127.0.0.1 DB_PORT=5433 mix test test/threadline/operator_surface/live/policy_redaction_live_test.exs:313 test/threadline/operator_surface/live/policy_redaction_live_test.exs:497 test/threadline/operator_surface/live/policy_redaction_live_test.exs:511` passed: 20 tests loaded, 3 selected passed, 17 excluded. | 2026-11-22T22:23:06Z | 2026-11-22T22:23:06Z |
| 94 | 266 | test-run | test/threadline/operator_surface/live/policy_redaction_live_test.exs | 511 | Follow-up after review found the prior passing click case still asserted a removed phrase. Updated the contract to the current Recording setup result and reran only that mounted case. | fixed | `MIX_ENV=test DB_HOST=127.0.0.1 DB_PORT=5433 mix test test/threadline/operator_surface/live/policy_redaction_live_test.exs:511` passed: 20 tests loaded, 1 selected passed, 19 excluded. | 2026-11-22T22:28:22Z | 2026-11-22T22:28:22Z |
| 95 | 266 | test-run | examples/threadline_phoenix/e2e/tests/operator-route-states.spec.ts | 252 | One authorized desktop Chromium invocation intended to observe both themes, 390×844 and 1280×900, accessible names, and keyboard-visible focus. Isolated test DB on PostgreSQL 16.14; retry disabled; no screenshot. | failed | `MIX_ENV=test MIX_TEST_PARTITION=2662201 DB_HOST=127.0.0.1 DB_PORT=5433 THREADLINE_E2E_PORT=4111 ... CI= mix verify.example_browser --project=desktop-chromium --grep 'Redaction policy comparison stays safe, keyboard-operable, and responsive' --output=.../playwright-results operator-route-states.spec.ts` compiled and seeded the isolated app, then stopped in the bundled E2E support gate before Playwright: 40/41 support tests passed; `semantic inventory additions preserve the established voting identities and reasons` rejected the current inventory digest (`expected 419c4f…`, `actual 4654fb…`). Zero browser cases ran. The runner shut down its server; its dedicated database was dropped and the pre-existing ignored export was restored byte-for-byte. A later source comparison found only the two required Redaction test titles changed, with voting and reasons unchanged; the pinned digest was updated to the current value but not rerun. No retry was started. | 2026-11-22T23:01:41Z |  |
| 96 | 266 | test-run | examples/threadline_phoenix/e2e/tests/operator-route-states.spec.ts | 252 | Authorized bounded desktop Chromium follow-up after #95's reviewed inventory digest update. Fresh partition 2662202, DB_PORT=5433, free port 4111, retries disabled, no screenshot. | failed | E2E support tests passed 41/41. Playwright stopped before page load because Chromium headless shell SIGTRAP'd at MachPortRendezvousServer with Permission denied (1100) under the default sandbox; no browser assertions ran. This was a browser-launch restriction, not an application result. Runner stopped; its dedicated DB was removed, export checksum remained the original `00a9f93014f9f00dde8dc69eecd48b409251279c5fc84b0e070f6001bc9097ca`, and port 4111 was free. | 2026-11-22T23:23:00Z |  |
| 97 | 266 | test-run | examples/threadline_phoenix/e2e/tests/operator-route-states.spec.ts | 252 | Authorized bounded desktop Chromium follow-up with sandbox escalation after #96 could not launch Chromium. Fresh partition 2662203, DB_PORT=5433, port 4111, retries disabled, no screenshot. | failed | Support tests passed 41/41 and the browser reached the Redaction page. The selected assertion failed because `public.posts` was expected to show exclusion/replacement copy, while `config/test.exs` intentionally configures `posts` with `mask: []` and the page correctly renders `No fields are excluded or replaced.` The stale test expectation was corrected; no product change was made for this failure. Runner stopped; its dedicated DB was removed, export checksum remained original, and port 4111 was free. | 2026-11-22T23:25:24Z |  |
| 98 | 266 | test-run | examples/threadline_phoenix/e2e/tests/operator-route-states.spec.ts | 252 | Authorized bounded desktop Chromium run after correcting #97's stale assertion. Fresh partition 2662204, DB_PORT=5433, port 4111, retries disabled, no screenshot. | fixed | `MIX_ENV=test MIX_TEST_PARTITION=2662204 DB_HOST=127.0.0.1 DB_PORT=5433 THREADLINE_E2E_PORT=4111 TMPDIR=<isolated-temp-dir> CI= mix verify.example_browser --project=desktop-chromium --grep 'Redaction policy comparison stays safe, keyboard-operable, and responsive' --output=<isolated-temp-dir>/playwright-results operator-route-states.spec.ts` passed the support suite (41/41) and one selected Playwright case. It observed dark/light computed theme scheme/background, accessible names for the page heading/theme buttons/refresh, alert role and issue text, 390x844 and 1280x900 with no horizontal overflow, Tab focus on refresh with visible 2px outline/2px offset, and Enter activation. No screenshot or 1440x900 observation; this does not establish a full browser, accessibility, mounted, Storybook, root-suite, zoom or clipboard pass. The server stopped, dedicated DB is absent, port 4111 is free, and the ignored export retains its original SHA-256. | 2026-11-22T23:27:21Z |  |
| 99 | 266 | test-run | test/threadline/operator_surface/live/policy_redaction_live_test.exs; test/threadline/operator_surface/style_byte_lock_test.exs | 398; 66, 74, 90, 125 | Bounded combined test invocation for the comparison-warning assertion and CSS byte lock. The line selector excluded style-lock cases; the selected mounted case exposed a stale combined-result title assertion. | failed | MIX_ENV=test DB_HOST=127.0.0.1 DB_PORT=5433 mix test test/threadline/operator_surface/style_byte_lock_test.exs test/threadline/operator_surface/live/policy_redaction_live_test.exs:398 loaded 35 tests, failed one selected mounted case at the pre-existing expectation "Field rules differ", and excluded 34. The four style-lock tests did not run because the file:line selector applied to both files. No browser test ran. The title expectation was corrected to the current combined outcome, "Some field rules need review". | 2026-11-23T00:32:55.056Z |  |
| 100 | 266 | test-run | test/threadline/operator_surface/live/policy_redaction_live_test.exs; test/threadline/operator_surface/style_byte_lock_test.exs | 398; 66, 74, 90, 125 | Focused retry after correcting run 99 title expectation. Four selected style byte-lock checks passed; the selected mounted case exposed one more stale summary-copy assertion. | failed | MIX_ENV=test DB_HOST=127.0.0.1 DB_PORT=5433 mix test test/threadline/operator_surface/style_byte_lock_test.exs:66 test/threadline/operator_surface/style_byte_lock_test.exs:74 test/threadline/operator_surface/style_byte_lock_test.exs:90 test/threadline/operator_surface/style_byte_lock_test.exs:125 test/threadline/operator_surface/live/policy_redaction_live_test.exs:398 loaded 35 tests; four selected style byte-lock checks passed; the selected mounted test failed at the stale expectation "Couldn't compare field rules" and 30 tests were excluded. Updated the assertion to the current combined summary copy. No browser test ran. | 2026-11-23T00:33:59.247Z |  |
| 101 | 266 | test-run | test/threadline/operator_surface/live/policy_redaction_live_test.exs; test/threadline/operator_surface/style_byte_lock_test.exs | 398; 66, 74, 90, 125 | Four selected style byte-lock checks passed; the selected mounted case exposed HTML escaping in the updated copy assertion. | failed | MIX_ENV=test DB_HOST=127.0.0.1 DB_PORT=5433 mix test test/threadline/operator_surface/style_byte_lock_test.exs:66 test/threadline/operator_surface/style_byte_lock_test.exs:74 test/threadline/operator_surface/style_byte_lock_test.exs:90 test/threadline/operator_surface/style_byte_lock_test.exs:125 test/threadline/operator_surface/live/policy_redaction_live_test.exs:398 loaded 35 tests; four selected style byte-lock checks passed; the mounted test failed because the expected apostrophe was unescaped while LiveView HTML contains &#39;; 30 tests were excluded. Corrected the expected HTML entity. No browser test ran. | 2026-11-23T00:34:53Z |  |
| 102 | 266 | test-run | test/threadline/operator_surface/live/policy_redaction_live_test.exs; test/threadline/operator_surface/style_byte_lock_test.exs | 398; 66, 74, 90, 125 | The four selected style byte-lock checks passed; the selected mounted combined-state case exposed a link expectation belonging to the separate no-trigger scenario. | failed | MIX_ENV=test DB_HOST=127.0.0.1 DB_PORT=5433 mix test test/threadline/operator_surface/style_byte_lock_test.exs:66 test/threadline/operator_surface/style_byte_lock_test.exs:74 test/threadline/operator_surface/style_byte_lock_test.exs:90 test/threadline/operator_surface/style_byte_lock_test.exs:125 test/threadline/operator_surface/live/policy_redaction_live_test.exs:398 loaded 35 tests; the four selected CSS byte-lock checks passed; the mounted test failed because it expected the no-trigger coverage link in a schema where the unreadable table already has a trigger; 30 tests were excluded. The separate no-trigger case retains the link assertion. No browser test ran. | 2026-11-23T00:37:07Z |  |
| 103 | 266 | test-run | test/threadline/operator_surface/live/policy_redaction_live_test.exs; test/threadline/operator_surface/style_byte_lock_test.exs | 398; 66, 74, 90, 125 | The four selected style byte-lock checks passed; the selected mounted case exposed an unescaped apostrophe in a rendered warning label assertion. | failed | MIX_ENV=test DB_HOST=127.0.0.1 DB_PORT=5433 mix test test/threadline/operator_surface/style_byte_lock_test.exs:66 test/threadline/operator_surface/style_byte_lock_test.exs:74 test/threadline/operator_surface/style_byte_lock_test.exs:90 test/threadline/operator_surface/style_byte_lock_test.exs:125 test/threadline/operator_surface/live/policy_redaction_live_test.exs:398 loaded 35 tests; four selected style byte-lock checks passed; the mounted test failed because LiveView escaped the apostrophe in “Rules from your app’s configuration” as &#39;; 30 tests were excluded. Corrected the expected HTML. No browser test ran. | 2026-11-23T00:38:21Z |  |
| 104 | 266 | test-run | test/threadline/operator_surface/live/policy_redaction_live_test.exs; test/threadline/operator_surface/style_byte_lock_test.exs | 398; 66, 74, 90, 125 | Bounded final retest after correcting stale copy assertions; selected mounted Redaction case and four CSS byte-lock checks passed. | fixed | MIX_ENV=test DB_HOST=127.0.0.1 DB_PORT=5433 mix test test/threadline/operator_surface/style_byte_lock_test.exs:66 test/threadline/operator_surface/style_byte_lock_test.exs:74 test/threadline/operator_surface/style_byte_lock_test.exs:90 test/threadline/operator_surface/style_byte_lock_test.exs:125 test/threadline/operator_surface/live/policy_redaction_live_test.exs:398 passed: 35 tests loaded, 5 selected passed (the mounted case and four CSS byte-lock checks), 30 excluded. Preflight passed git diff --check, inventory JSON validation, focused format checks, and DB_PORT=5433 readiness. No browser test ran; #95–98 browser limits remain unchanged. | 2026-11-23T00:38:52Z | 2026-11-23T00:38:52Z |

````json
[
  {
    "id": 1,
    "kind": "unrun-verify",
    "phase": "198",
    "file": ".github/workflows/flake-detection.yml",
    "line": null,
    "description": "GREEN-11: the two-dispatch dedup demonstration (two runs writing to one ci-flake issue) could not be run -- workflow_dispatch requires the workflow on the remote default branch and plan 198-06 is forbidden to push. Classifier logic proven locally against four real captured logs; the live dedup path is unrun.",
    "status": "fixed",
    "reason": "",
    "recorded_at": "2026-08-28T02:00:11.304Z",
    "resolved_at": "2026-10-26T00:36:45.519Z"
  },
  {
    "id": 2,
    "kind": "deviation",
    "phase": "198",
    "file": "test/threadline/phase06_nyquist_ci_contract_test.exs",
    "line": null,
    "description": "Pre-existing CONTRIBUTING.md List 1 drift (only-in-jobs=[verify-capture, verify-mechanical]) leaves this file red. Deferred and explicitly unowned in 198-TRIAGE.md; out of 198-06 scope, not auto-fixed.",
    "status": "fixed",
    "reason": "",
    "recorded_at": "2026-08-28T02:00:18.816Z",
    "resolved_at": "2026-08-28T14:32:17.826Z"
  },
  {
    "id": 3,
    "kind": "deviation",
    "phase": "198",
    "file": ".planning/phases/198-green-bringup/deferred-items.md",
    "line": null,
    "description": "mix ci.all fails at verify.example (examples/threadline_phoenix DemoContractTest) - pre-existing, unrelated to storage_schema defect class, out of 198-12 scope",
    "status": "fixed",
    "reason": "",
    "recorded_at": "2026-08-28T14:31:57.746Z",
    "resolved_at": "2026-10-26T00:37:03.743Z"
  },
  {
    "id": 4,
    "kind": "deviation",
    "phase": "198",
    "file": ".planning/phases/198-green-bringup/198-13-SUMMARY.md",
    "line": null,
    "description": "GREEN-07 not verified this run — local commits unpushed by explicit orchestrator constraint; origin/main CI still red on last observed run 33138291361",
    "status": "fixed",
    "reason": "",
    "recorded_at": "2026-08-28T14:45:38.316Z",
    "resolved_at": "2026-10-26T00:37:03.814Z"
  },
  {
    "id": 5,
    "kind": "deviation",
    "phase": "198",
    "file": ".github/workflows/branch-protection.yml",
    "line": 27,
    "description": "CR-03 (WARNING, carried-forward): permissions: contents: read means the classic-protection-not-stacking check (block c) can't distinguish a real 403 (no admin scope) from a genuine absence, so it is unfalsifiable in CI; passed locally only because the operator token carries admin.",
    "status": "fixed",
    "reason": "",
    "recorded_at": "2026-08-28T14:45:45.225Z",
    "resolved_at": "2026-10-26T00:37:03.883Z"
  },
  {
    "id": 6,
    "kind": "deviation",
    "phase": "198",
    "file": "bin/verify-branch-protection",
    "line": 95,
    "description": "CR-04 (WARNING, carried-forward): the check-runs API call (block b) needs checks: read, same missing-scope root cause as CR-03; any API failure yields an empty EMITTED_COUNT which the pipeline treats as pass. Fails closed today so benign, but rests on the same fragile foundation.",
    "status": "fixed",
    "reason": "",
    "recorded_at": "2026-08-28T14:45:47.085Z",
    "resolved_at": "2026-10-26T00:37:03.956Z"
  },
  {
    "id": 7,
    "kind": "deviation",
    "phase": "198",
    "file": ".github/rulesets/main.json",
    "line": null,
    "description": "CR-05 (WARNING, carried-forward): the checked-in ruleset snapshot is never diffed against live GitHub state, so a bypass_actor added via the UI or enforcement flipped to evaluate would pass all three verify-branch-protection blocks silently -- directly undermines the accepted merge lock predicated on bypass_actors: [].",
    "status": "waived",
    "reason": "routed to v1.48 per 246-DEBT-REGISTER.md#W7",
    "recorded_at": "2026-08-28T14:45:48.828Z",
    "resolved_at": "2026-10-26T00:37:04.029Z"
  },
  {
    "id": 8,
    "kind": "deviation",
    "phase": "198",
    "file": ".planning/phases/198-green-bringup/198-17-SUMMARY.md",
    "line": null,
    "description": "verify.example_browser (desktop-chromium+mobile-chromium, full/unbounded) surfaces 28 pre-existing failures across 14 unrelated tests (find-mobile, phase-135/173/175/177-uat, screenshot-regression, screenshots, register) that CI's maxFailures:5 ceiling was masking -- previously invisible because the ceiling always aborted at the first 5. Unrelated to and not caused by this plan's 2-line fix (198-17); out of 198-17 scope; needs a follow-up gap-closure plan before the browser lane's next CI run can conclude success.",
    "status": "fixed",
    "reason": "",
    "recorded_at": "2026-08-28T17:31:39.078Z",
    "resolved_at": "2026-10-26T00:37:04.102Z"
  },
  {
    "id": 9,
    "kind": "deviation",
    "phase": "198",
    "file": "examples/threadline_phoenix/e2e/tests/operator-accessibility.spec.ts",
    "line": 655,
    "description": "New discovery (plan 198-27): mobile-chromium-only focus flake on #stress-dropdown-button (opens stress rendered widgets test), out of scope for 198-27's declared files, unassigned cluster, needs follow-up diagnosis",
    "status": "waived",
    "reason": "Not reproduced: the browser lane has run at exactly the 8 screenshot failures since phase 201, with this test passing on both projects (246-DEBT-REGISTER.md#W9)",
    "recorded_at": "2026-08-28T22:34:01.414Z",
    "resolved_at": "2026-10-26T00:37:04.175Z"
  },
  {
    "id": 10,
    "kind": "deviation",
    "phase": "198",
    "file": "examples/threadline_phoenix/e2e/tests/operator-accessibility.spec.ts",
    "line": 565,
    "description": "New discovery (plan 198-28 post-merge re-validation): Exports queue Expired/File-unavailable text not found on both projects, likely seed-state shape changed by 198-25's exports seed rewrite; out of scope for 198-28's declared files, unassigned cluster, needs follow-up diagnosis",
    "status": "fixed",
    "reason": "",
    "recorded_at": "2026-08-28T23:00:49.827Z",
    "resolved_at": "2026-10-26T00:37:04.249Z"
  },
  {
    "id": 11,
    "kind": "deviation",
    "phase": "198",
    "file": "examples/threadline_phoenix/e2e/tests/operator-prove-mobile.spec.ts",
    "line": 38,
    "description": "New discovery (plan 198-28 post-merge re-validation): exports dense state Expired/File-unavailable text not found on both projects, same shape as operator-accessibility.spec.ts:565 discovery, likely seed-state shape changed by 198-25's exports seed rewrite; out of scope for 198-28's declared files, unassigned cluster, needs follow-up diagnosis",
    "status": "fixed",
    "reason": "",
    "recorded_at": "2026-08-28T23:00:55.589Z",
    "resolved_at": "2026-10-26T00:37:04.328Z"
  },
  {
    "id": 12,
    "kind": "deviation",
    "phase": "198",
    "file": "examples/threadline_phoenix/e2e/tests/operator-accessibility.spec.ts",
    "line": 565,
    "description": "CORRECTS entry #10: root cause established (plan 198-28 Task 3) — NOT a demo-seed content change (demo/seed/exports.ex was not touched by any plan this round). Actual cause: fix(198-25) commit e6f3cd5d changed the completed-expired export job's rendered label from Expired to Export expired (lowercase e), breaking this test's /Expired|File unavailable/ regex (capital E). Still out of scope for 198-28's declared files; needs follow-up plan to update the regex/assertion to match the corrected canonical copy.",
    "status": "fixed",
    "reason": "",
    "recorded_at": "2026-08-28T23:20:26.077Z",
    "resolved_at": "2026-10-26T00:37:04.410Z"
  },
  {
    "id": 13,
    "kind": "deviation",
    "phase": "198",
    "file": "examples/threadline_phoenix/e2e/tests/operator-prove-mobile.spec.ts",
    "line": 38,
    "description": "CORRECTS entry #11: same root cause as entry #12 (fix(198-25) commit e6f3cd5d's Expired to Export expired label change broke this file's /Expired|File unavailable/ regex, capital E). Not a seed-content change. Still out of scope for 198-28's declared files; needs follow-up plan to update the assertion.",
    "status": "fixed",
    "reason": "",
    "recorded_at": "2026-08-28T23:20:32.409Z",
    "resolved_at": "2026-10-26T00:37:04.482Z"
  },
  {
    "id": 14,
    "kind": "deviation",
    "phase": "198",
    "file": "examples/threadline_phoenix/e2e/tests/operator-screenshot-regression.spec.ts",
    "line": 108,
    "description": "dense Timeline screenshot (both projects) left open per plan 198-28's Task 2 decision (no baseline regeneration). Diff spans the whole page layout (header + rows), not a single volatile field; visually consistent with the baseline predating multiple accumulated UI changes across prior phases, not this round's changes. Not maskable. See .planning/audits/198-round4-playwright.md cluster reconciliation.",
    "status": "waived",
    "reason": "routed to SEED-008 per 246-DEBT-REGISTER.md#W14",
    "recorded_at": "2026-08-28T23:20:39.892Z",
    "resolved_at": "2026-10-26T00:37:04.559Z"
  },
  {
    "id": 15,
    "kind": "deviation",
    "phase": "198",
    "file": "examples/threadline_phoenix/e2e/tests/operator-screenshot-regression.spec.ts",
    "line": 115,
    "description": "row-history drawer screenshot (both projects) left open per plan 198-28's Task 2 decision. Genuinely improved: locator was fixed from the full-viewport drawer container to the bounded .tl-drawer panel (desktop diff dropped from ratio 0.53 to 0.19, width now matches), but a residual height/content diff remains, not resolvable without baseline regeneration. See .planning/audits/198-round4-playwright.md.",
    "status": "waived",
    "reason": "routed to SEED-008 per 246-DEBT-REGISTER.md#W15",
    "recorded_at": "2026-08-28T23:20:46.296Z",
    "resolved_at": "2026-10-26T00:37:04.631Z"
  },
  {
    "id": 16,
    "kind": "deviation",
    "phase": "198",
    "file": "examples/threadline_phoenix/e2e/tests/operator-screenshot-regression.spec.ts",
    "line": 127,
    "description": "Exports screenshot (both projects) left open per plan 198-28's Task 2 decision. The getByRole assertion-rot cause was fixed (exact: true); the residual screenshot diff is a legitimate, already-shipped visual change from this round's own fix(198-25) e6f3cd5d (Expired -> Export expired label), which Task 2 explicitly forbids resolving via baseline regeneration. See .planning/audits/198-round4-playwright.md.",
    "status": "waived",
    "reason": "routed to SEED-008 per 246-DEBT-REGISTER.md#W16",
    "recorded_at": "2026-08-28T23:20:53.239Z",
    "resolved_at": "2026-10-26T00:37:04.704Z"
  },
  {
    "id": 17,
    "kind": "deviation",
    "phase": "198",
    "file": "examples/threadline_phoenix/e2e/tests/operator-screenshot-regression.spec.ts",
    "line": 136,
    "description": "Retention screenshot (both projects) left open per plan 198-28's Task 2 decision. Diff render shows a different retention-run row count/order between expected and received -- seeded retention-run history that varies with real pruner execution timing, not a single volatile field a mask locator can cover. Not resolvable without a seed-determinism fix (architectural, out of scope) or baseline regeneration (forbidden). See .planning/audits/198-round4-playwright.md.",
    "status": "waived",
    "reason": "routed to SEED-008 per 246-DEBT-REGISTER.md#W17",
    "recorded_at": "2026-08-28T23:20:59.854Z",
    "resolved_at": "2026-10-26T00:37:04.777Z"
  },
  {
    "id": 18,
    "kind": "deviation",
    "phase": "198",
    "file": "examples/threadline_phoenix/test/threadline_phoenix/demo_reset_test.exs",
    "line": 56,
    "description": "CI-only ExUnit.TimeoutError (60000ms) at demo_reset_test.exs:69 -- System.cmd shells out to a MIX_ENV=prod mix demo.reset that must cold-compile the example app and deps before reaching the DEMO_ALLOW_RESET guard, with no @tag timeout budget. Sole blocker between current state and GREEN-04 on measured CI run 33253587315. Passes locally (warm _build/prod, 109 tests 0 failures). Not fixed in 198-29 (documentation-only files_modified); candidate for a round-5 plan.",
    "status": "fixed",
    "reason": "",
    "recorded_at": "2026-08-29T13:12:34.726Z",
    "resolved_at": "2026-10-26T00:37:04.848Z"
  },
  {
    "id": 19,
    "kind": "deviation",
    "phase": "198",
    "file": "examples/threadline_phoenix/e2e/tests/operator-responsive-mobile-first.spec.ts",
    "line": 577,
    "description": "Un-inventoried CI-only Playwright failure on run 33253587315: getByRole('heading', {name: 'Row history', exact: true}) not found at operator-responsive-mobile-first.spec.ts:475 (helper), reached from :587/:584. Appears in no row of .planning/audits/198-round4-playwright.md (grep -c returns 0). Root cause NOT established -- diagnosis requires source outside 198-29's documentation-only files_modified. Candidate for a round-5 plan.",
    "status": "fixed",
    "reason": "",
    "recorded_at": "2026-08-29T13:12:40.719Z",
    "resolved_at": "2026-10-26T00:37:04.920Z"
  },
  {
    "id": 20,
    "kind": "deviation",
    "phase": "198",
    "file": "examples/threadline_phoenix/e2e/tests/operator-accessibility.spec.ts",
    "line": 565,
    "description": "SETTLES entry #10/#12 (round 5): plan 198-31 fixed the /Expired|File unavailable/ regex, re-anchoring it to /Export expired|File unavailable/ (commit 82a517a0), matching the canonical Presentation.export_status_label/2 copy. Local re-run passed both projects (198-31-SUMMARY.md). Not a demo-seed content change; entries #10/#12's original text is unmodified per this ledger's append-only rule.",
    "status": "fixed",
    "reason": "",
    "recorded_at": "2026-08-30T21:16:10.521Z",
    "resolved_at": "2026-10-26T00:37:04.993Z"
  },
  {
    "id": 21,
    "kind": "deviation",
    "phase": "198",
    "file": "examples/threadline_phoenix/e2e/tests/operator-prove-mobile.spec.ts",
    "line": 38,
    "description": "SETTLES entry #11/#13 (round 5): plan 198-31 fixed the /Expired|File unavailable/ regex, re-anchoring it to /Export expired|File unavailable/ (commit 82a517a0), same cause and fix as entry #20 (accessibility spec). Local re-run passed both projects (198-31-SUMMARY.md). Entries #11/#13's original text is unmodified per this ledger's append-only rule.",
    "status": "fixed",
    "reason": "",
    "recorded_at": "2026-08-30T21:16:16.948Z",
    "resolved_at": "2026-10-26T00:37:05.071Z"
  },
  {
    "id": 22,
    "kind": "deviation",
    "phase": "198",
    "file": "examples/threadline_phoenix/test/threadline_phoenix/demo_reset_test.exs",
    "line": 56,
    "description": "SETTLES entry #18 (round 5): plan 198-30 moved the cold MIX_ENV=prod mix compile out of the per-test ExUnit timeout budget into a setup_all block (commit 1fe99275), eliminating the 60000ms ExUnit.TimeoutError this entry recorded. Measured cold compile=30.3s, warm=0.73s, warm guard-only mix demo.reset=0.748s (comfortably inside the 60000ms default; no @tag timeout: needed). Local mix verify.example = 109/0 twice, per D-01 a readiness signal only -- the measured-CI re-run is plan 198-37's concern, not proven closed here. Entry #18's original text is unmodified per this ledger's append-only rule.",
    "status": "fixed",
    "reason": "",
    "recorded_at": "2026-08-30T21:16:24.387Z",
    "resolved_at": "2026-10-26T00:37:05.142Z"
  },
  {
    "id": 23,
    "kind": "deviation",
    "phase": "198",
    "file": "examples/threadline_phoenix/e2e/tests/operator-responsive-mobile-first.spec.ts",
    "line": 577,
    "description": "SETTLES entry #19 (round 5): plan 198-31 established the cause (the shared expectOperatorChrome helper's mobile-nav-toggle click firing the row-history drawer's own phx-click-away, row_history_component.ex, dismissing the drawer and navigating away before the Row history heading assertion runs), confirmed by direct standalone reproduction outside the harness, and fixed at cause test-side with a scoped exerciseMobileNav opt-out for the row-history route (commit 887198c6). This was a fix at cause, not an honest halt -- no lib/ file was touched. Local re-run passed both projects across 3 repeated runs (.planning/audits/198-round5-playwright.md, 198-31-SUMMARY.md coverage D2). Entry #19's original text is unmodified per this ledger's append-only rule.",
    "status": "fixed",
    "reason": "",
    "recorded_at": "2026-08-30T21:16:31.136Z",
    "resolved_at": "2026-10-26T00:37:05.212Z"
  },
  {
    "id": 24,
    "kind": "deviation",
    "phase": "198",
    "file": ".planning/STATE.md",
    "line": null,
    "description": "state.advance-plan parsed legacy body position and required reconciliation to Plan 53 of 55",
    "status": "waived",
    "reason": "Obsolete process record: a GSD bookkeeping reconciliation for a closed phase; no code defect (246-DEBT-REGISTER.md#W24)",
    "recorded_at": "2026-09-09T22:11:55.348Z",
    "resolved_at": "2026-10-26T00:37:05.283Z"
  },
  {
    "id": 25,
    "kind": "deviation",
    "phase": "198",
    "file": ".planning/STATE.md",
    "line": null,
    "description": "Canonical state.advance-plan incremented stale prose position to 2 of 65; reconciled prose to structured 66 of 66 progress",
    "status": "waived",
    "reason": "Obsolete process record: a GSD bookkeeping reconciliation for a closed phase; no code defect (246-DEBT-REGISTER.md#W25)",
    "recorded_at": "2026-09-10T22:19:12.757Z",
    "resolved_at": "2026-10-26T00:37:05.360Z"
  },
  {
    "id": 26,
    "kind": "deviation",
    "phase": "199",
    "file": "test/threadline/operator_surface/operator_surface_fixture_contract_test.exs",
    "line": null,
    "description": "Plan verify used unsupported mix test -x flag; execution used --max-failures 1 for RED and the unmodified targeted command for final GREEN verification",
    "status": "waived",
    "reason": "Obsolete process record: the plan command was corrected at execution time; no code defect (246-DEBT-REGISTER.md#W26)",
    "recorded_at": "2026-09-11T04:40:32.551Z",
    "resolved_at": "2026-10-26T00:37:05.437Z",
    "milestone": "v1.41"
  },
  {
    "id": 27,
    "kind": "deviation",
    "phase": "199",
    "file": ".planning/ROADMAP.md",
    "line": null,
    "description": "roadmap.update-plan-progress could not write the legacy Phase 199 0/TBD row; executor reconciled the checklist and progress row to 4/14 In Progress from live PLAN/SUMMARY counts",
    "status": "waived",
    "reason": "Obsolete process record: roadmap bookkeeping for an archived phase (246-DEBT-REGISTER.md#W27)",
    "recorded_at": "2026-09-11T04:42:10.923Z",
    "resolved_at": "2026-10-26T00:37:05.508Z",
    "milestone": "v1.41"
  },
  {
    "id": 28,
    "kind": "deviation",
    "phase": "199",
    "file": "test/threadline/removed_artifact_contract_test.exs",
    "line": null,
    "description": "Plan 199-09 verify used unsupported mix test -x flag; execution used the same focused file list without -x for valid RED/GREEN and final verification",
    "status": "waived",
    "reason": "Obsolete process record: the plan command was corrected at execution time; no code defect (246-DEBT-REGISTER.md#W28)",
    "recorded_at": "2026-09-11T04:53:19.815Z",
    "resolved_at": "2026-10-26T00:37:05.579Z",
    "milestone": "v1.41"
  },
  {
    "id": 29,
    "kind": "deviation",
    "phase": "199",
    "file": ".planning/ROADMAP.md",
    "line": null,
    "description": "Plan 199-09 roadmap.update-plan-progress could not write the Phase 199 plan checklist/progress row; executor reconciled both to 5/14 In Progress from live PLAN/SUMMARY counts",
    "status": "waived",
    "reason": "Obsolete process record: roadmap bookkeeping for an archived phase (246-DEBT-REGISTER.md#W29)",
    "recorded_at": "2026-09-11T04:56:33.631Z",
    "resolved_at": "2026-10-26T00:37:05.649Z",
    "milestone": "v1.41"
  },
  {
    "id": 30,
    "kind": "deviation",
    "phase": "199",
    "file": "test/threadline/clean_checkout_contract_test.exs",
    "line": null,
    "description": "Plan 199-10 replaced unsupported mix test -x verification syntax with --max-failures 1 on the installed Mix version",
    "status": "waived",
    "reason": "Obsolete process record: the plan command was corrected at execution time; no code defect (246-DEBT-REGISTER.md#W30)",
    "recorded_at": "2026-09-11T05:08:59.068Z",
    "resolved_at": "2026-10-26T00:37:05.720Z",
    "milestone": "v1.41"
  },
  {
    "id": 31,
    "kind": "deviation",
    "phase": "199",
    "file": "bench/audit_capture_bench.exs",
    "line": null,
    "description": "Plan 199-10 formatted newly-owned benchmark entrypoints when child-aware formatter coverage exposed drift",
    "status": "fixed",
    "reason": "",
    "recorded_at": "2026-09-11T05:08:59.148Z",
    "resolved_at": "2026-10-26T00:37:05.795Z",
    "milestone": "v1.41"
  },
  {
    "id": 32,
    "kind": "deviation",
    "phase": "199",
    "file": ".planning/ROADMAP.md",
    "line": null,
    "description": "Plan 199-10 roadmap.update-plan-progress could not write the legacy Phase 199 plan checklist/progress row; executor reconciled both to 6/14 In Progress from live PLAN/SUMMARY counts",
    "status": "waived",
    "reason": "Obsolete process record: roadmap bookkeeping for an archived phase (246-DEBT-REGISTER.md#W32)",
    "recorded_at": "2026-09-11T05:11:30.303Z",
    "resolved_at": "2026-10-26T00:37:05.868Z",
    "milestone": "v1.41"
  },
  {
    "id": 33,
    "kind": "deviation",
    "phase": "199",
    "file": ".planning/ROADMAP.md",
    "line": null,
    "description": "roadmap.update-plan-progress could not edit the legacy Phase 199 layout; reconciled eight summary-backed plans manually",
    "status": "waived",
    "reason": "Obsolete process record: roadmap bookkeeping for an archived phase (246-DEBT-REGISTER.md#W33)",
    "recorded_at": "2026-09-11T14:19:51.495Z",
    "resolved_at": "2026-10-26T00:37:05.941Z",
    "milestone": "v1.41"
  },
  {
    "id": 34,
    "kind": "todo",
    "phase": "199",
    "file": "examples/threadline_phoenix/e2e/critic/label.ts",
    "line": 708,
    "description": "Pre-existing pair-label token wiring remains unimplemented outside Plan 199-05 filesystem scope",
    "status": "waived",
    "reason": "Obsolete with DEBT-02: critic/label.ts was deleted in C2 (246-DEBT-REGISTER.md#W34)",
    "recorded_at": "2026-09-11T14:38:01.325Z",
    "resolved_at": "2026-10-26T00:37:06.013Z",
    "milestone": "v1.41"
  },
  {
    "id": 35,
    "kind": "deviation",
    "phase": "199",
    "file": ".planning/ROADMAP.md",
    "line": null,
    "description": "Plan 199-05 roadmap.update-plan-progress could not write the legacy Phase 199 layout; executor reconciled the checklist and progress row to 9/14 from live summaries",
    "status": "waived",
    "reason": "Obsolete process record: roadmap bookkeeping for an archived phase (246-DEBT-REGISTER.md#W35)",
    "recorded_at": "2026-09-11T14:38:55.777Z",
    "resolved_at": "2026-10-26T00:37:06.084Z",
    "milestone": "v1.41"
  },
  {
    "id": 36,
    "kind": "deviation",
    "phase": "199",
    "file": ".planning/ROADMAP.md",
    "line": null,
    "description": "roadmap.update-plan-progress returned missing_phase_details; Plan 199-11 and 11/14 progress were reconciled manually",
    "status": "waived",
    "reason": "Obsolete process record: roadmap bookkeeping for an archived phase (246-DEBT-REGISTER.md#W36)",
    "recorded_at": "2026-09-11T15:05:01.279Z",
    "resolved_at": "2026-10-26T00:37:06.155Z",
    "milestone": "v1.41"
  },
  {
    "id": 37,
    "kind": "deviation",
    "phase": "199",
    "file": "test/fixtures/operator_surface/critic-scores/.gitkeep",
    "line": null,
    "description": "Created the exact critic-scores destination parent after the fifth literal git mv initially found it absent.",
    "status": "waived",
    "reason": "Obsolete with DEBT-02: the critic-scores directory was deleted in C4 (246-DEBT-REGISTER.md#W37)",
    "recorded_at": "2026-09-11T15:27:46.709Z",
    "resolved_at": "2026-10-26T00:37:06.225Z",
    "milestone": "v1.41"
  },
  {
    "id": 38,
    "kind": "deviation",
    "phase": "199",
    "file": "test/threadline/operator_surface/operator_surface_fixture_contract_test.exs",
    "line": null,
    "description": "Adapted the live corpus validator to mechanical_floors, synthetic-set non-vacuity, suffixed scorecards, and veto-ordering semantics.",
    "status": "waived",
    "reason": "Obsolete with DEBT-02: the mechanical floor and scorecard corpus were removed in C3b and C4 (246-DEBT-REGISTER.md#W38)",
    "recorded_at": "2026-09-11T15:27:46.846Z",
    "resolved_at": "2026-10-26T00:37:06.298Z",
    "milestone": "v1.41"
  },
  {
    "id": 39,
    "kind": "deviation",
    "phase": "199",
    "file": ".planning/phases/199-decouple/199-08-PLAN.md",
    "line": null,
    "description": "Replaced unsupported mix test -x verification flag with --max-failures 1.",
    "status": "waived",
    "reason": "Obsolete process record: the plan command was corrected at execution time; no code defect (246-DEBT-REGISTER.md#W39)",
    "recorded_at": "2026-09-11T15:27:46.980Z",
    "resolved_at": "2026-10-26T00:37:06.370Z",
    "milestone": "v1.41"
  },
  {
    "id": 40,
    "kind": "deviation",
    "phase": "199",
    "file": ".planning/refute/transcripts/refute.veto-ordering.off-token-accent.json",
    "line": null,
    "description": "Restored pre-existing untracked scorecard and refute outputs moved physically by directory git mv to their original planning paths.",
    "status": "waived",
    "reason": "Obsolete with DEBT-02: the refute corpus is gone and .planning/refute no longer exists (246-DEBT-REGISTER.md#W40)",
    "recorded_at": "2026-09-11T15:27:47.126Z",
    "resolved_at": "2026-10-26T00:37:06.443Z",
    "milestone": "v1.41"
  },
  {
    "id": 41,
    "kind": "deviation",
    "phase": "199",
    "file": ".planning/ROADMAP.md",
    "line": null,
    "description": "Plan 199-08 roadmap.update-plan-progress returned missing_phase_details; executor reconciled the checklist and summary-backed progress row to 12/14.",
    "status": "waived",
    "reason": "Obsolete process record: roadmap bookkeeping for an archived phase (246-DEBT-REGISTER.md#W41)",
    "recorded_at": "2026-09-11T15:30:08.403Z",
    "resolved_at": "2026-10-26T00:37:06.520Z",
    "milestone": "v1.41"
  },
  {
    "id": 42,
    "kind": "unmet-truth",
    "phase": "199",
    "file": "test/threadline/dialyzer_ignore_contract_test.exs",
    "line": 32,
    "description": "Full-build Dialyzer remains red because the sealed 22-file warning-origin set exceeds Plan 199-13's 14-file authority",
    "status": "fixed",
    "reason": "",
    "recorded_at": "2026-09-11T15:42:53.646Z",
    "resolved_at": "2026-10-26T00:37:06.604Z",
    "milestone": "v1.41"
  },
  {
    "id": 43,
    "kind": "unrun-verify",
    "phase": "199",
    "file": ".planning/phases/199-decouple/199-13-PLAN.md",
    "line": null,
    "description": "Task 2 unused-filter verification was not run because Task 1 tripped the mandatory re-planning gate",
    "status": "waived",
    "reason": "Obsolete process record: the re-planned 199 plans ran and the phase verified 40/40 (246-DEBT-REGISTER.md#W43)",
    "recorded_at": "2026-09-11T15:42:53.810Z",
    "resolved_at": "2026-10-26T00:37:06.679Z",
    "milestone": "v1.41"
  },
  {
    "id": 44,
    "kind": "deviation",
    "phase": "199",
    "file": ".planning/ROADMAP.md",
    "line": null,
    "description": "Plan 199-13 roadmap.update-plan-progress returned missing_phase_details; executor marked the plan halted and Plan 199-14 blocked without increasing the 12/14 complete count.",
    "status": "waived",
    "reason": "Obsolete process record: roadmap bookkeeping for an archived phase (246-DEBT-REGISTER.md#W44)",
    "recorded_at": "2026-09-11T15:43:16.489Z",
    "resolved_at": "2026-10-26T00:37:06.751Z",
    "milestone": "v1.41"
  },
  {
    "id": 45,
    "kind": "deviation",
    "phase": "199",
    "file": ".planning/ROADMAP.md",
    "line": 510,
    "description": "roadmap.update-plan-progress could not update Phase 199; Plan 199-15 checklist row was marked manually.",
    "status": "waived",
    "reason": "Obsolete process record: roadmap bookkeeping for an archived phase (246-DEBT-REGISTER.md#W45)",
    "recorded_at": "2026-09-11T18:05:30.592Z",
    "resolved_at": "2026-10-26T00:37:06.824Z",
    "milestone": "v1.41"
  },
  {
    "id": 46,
    "kind": "deviation",
    "phase": "199",
    "file": ".planning/STATE.md",
    "line": null,
    "description": "state.advance-plan used stale pre-replan 14-plan position; executor reconciled Current Position to runnable Plan 16 of 21 after Plan 199-15 completion.",
    "status": "waived",
    "reason": "Obsolete process record: a GSD bookkeeping reconciliation for a closed phase (246-DEBT-REGISTER.md#W46)",
    "recorded_at": "2026-09-11T18:06:20.458Z",
    "resolved_at": "2026-10-26T00:37:06.896Z",
    "milestone": "v1.41"
  },
  {
    "id": 47,
    "kind": "deviation",
    "phase": "199",
    "file": ".planning/phases/199-decouple/199-17-SUMMARY.md",
    "line": null,
    "description": "Temporary named Node tests were required to make source-verifier RED evidence machine-classifiable.",
    "status": "waived",
    "reason": "Obsolete process record: throwaway RED scaffolding; the slice verifier is contract-tested at HEAD (246-DEBT-REGISTER.md#W47)",
    "recorded_at": "2026-09-11T18:46:58.670Z",
    "resolved_at": "2026-10-26T00:37:06.967Z",
    "milestone": "v1.41"
  },
  {
    "id": 48,
    "kind": "deviation",
    "phase": "199",
    "file": ".planning/ROADMAP.md",
    "line": null,
    "description": "Roadmap progress required manual reconciliation after the SDK returned missing_phase_details.",
    "status": "waived",
    "reason": "Obsolete process record: roadmap bookkeeping for an archived phase (246-DEBT-REGISTER.md#W48)",
    "recorded_at": "2026-09-11T18:46:58.760Z",
    "resolved_at": "2026-10-26T00:37:07.038Z",
    "milestone": "v1.41"
  },
  {
    "id": 49,
    "kind": "deviation",
    "phase": "199",
    "file": ".planning/ROADMAP.md",
    "line": null,
    "description": "Reconciled Phase 199 Plan 19 roadmap progress manually after roadmap.update-plan-progress returned missing_phase_details",
    "status": "waived",
    "reason": "Obsolete process record: roadmap bookkeeping for an archived phase (246-DEBT-REGISTER.md#W49)",
    "recorded_at": "2026-09-11T19:27:17.503Z",
    "resolved_at": "2026-10-26T00:37:07.108Z",
    "milestone": "v1.41"
  },
  {
    "id": 50,
    "kind": "deviation",
    "phase": "199",
    "file": ".github/workflows/ci.yml",
    "line": null,
    "description": "Temporary exact measurement-branch push trigger added for the cold run and removed after evidence collection",
    "status": "waived",
    "reason": "Obsolete process record: the trigger was removed after evidence collection (246-DEBT-REGISTER.md#W50)",
    "recorded_at": "2026-09-11T20:29:40.961Z",
    "resolved_at": "2026-10-26T00:37:07.179Z",
    "milestone": "v1.41"
  },
  {
    "id": 51,
    "kind": "deviation",
    "phase": "199",
    "file": "test/threadline/ci_topology_contract_test.exs",
    "line": null,
    "description": "Tracer workflow-header matcher corrected to follow the established two-line roster contract",
    "status": "waived",
    "reason": "Obsolete process record: an in-plan correction, already applied (246-DEBT-REGISTER.md#W51)",
    "recorded_at": "2026-09-11T20:29:41.049Z",
    "resolved_at": "2026-10-26T00:37:07.251Z",
    "milestone": "v1.41"
  },
  {
    "id": 52,
    "kind": "deviation",
    "phase": "199",
    "file": ".planning/ROADMAP.md",
    "line": null,
    "description": "Plan 199-14 roadmap progress and next-plan position reconciled manually after roadmap.update-plan-progress returned missing_phase_details",
    "status": "waived",
    "reason": "Obsolete process record: roadmap bookkeeping for an archived phase (246-DEBT-REGISTER.md#W52)",
    "recorded_at": "2026-09-11T20:30:32.770Z",
    "resolved_at": "2026-10-26T00:37:07.322Z",
    "milestone": "v1.41"
  },
  {
    "id": 53,
    "kind": "deviation",
    "phase": "199",
    "file": "test/threadline/main_ci_observer_contract_test.exs",
    "line": null,
    "description": "Plan 199-21 formatted two pre-existing contract files exposed by the planning-free aggregate format gate.",
    "status": "fixed",
    "reason": "",
    "recorded_at": "2026-09-11T21:44:55.050Z",
    "resolved_at": "2026-10-26T00:37:07.393Z",
    "milestone": "v1.41"
  },
  {
    "id": 54,
    "kind": "deviation",
    "phase": "199",
    "file": "test/threadline/removed_artifact_contract_test.exs",
    "line": null,
    "description": "Plan 199-21 removed hidden physical planning dereferences and supplied clean-clone npm/dev-PLT prerequisites required by the exact aggregate.",
    "status": "waived",
    "reason": "Obsolete process record: an in-plan change, already applied (246-DEBT-REGISTER.md#W54)",
    "recorded_at": "2026-09-11T21:44:55.155Z",
    "resolved_at": "2026-10-26T00:37:07.462Z",
    "milestone": "v1.41"
  },
  {
    "id": 55,
    "kind": "deviation",
    "phase": "199",
    "file": "mix.exs",
    "line": null,
    "description": "Plan 199-21 aligned local aggregate Dialyzer environment and browser projects with the committed CI topology.",
    "status": "waived",
    "reason": "Obsolete process record: an in-plan change, already applied (246-DEBT-REGISTER.md#W55)",
    "recorded_at": "2026-09-11T21:44:55.260Z",
    "resolved_at": "2026-10-26T00:37:07.533Z",
    "milestone": "v1.41"
  },
  {
    "id": 56,
    "kind": "deviation",
    "phase": "199",
    "file": "examples/threadline_phoenix/e2e/tests/operator-prove-mobile.spec.ts",
    "line": 130,
    "description": "Plan 199-21 fixed cross-scroll-state browser geometry sampling without relaxing the ordering assertion.",
    "status": "fixed",
    "reason": "",
    "recorded_at": "2026-09-11T21:44:55.367Z",
    "resolved_at": "2026-10-26T00:37:07.603Z",
    "milestone": "v1.41"
  },
  {
    "id": 57,
    "kind": "deviation",
    "phase": "199",
    "file": ".planning/ROADMAP.md",
    "line": null,
    "description": "Plan 199-21 roadmap.update-plan-progress returned missing_phase_details; executor reconciled the final checklist and 21/21 completion row manually.",
    "status": "waived",
    "reason": "Obsolete process record: roadmap bookkeeping for an archived phase (246-DEBT-REGISTER.md#W57)",
    "recorded_at": "2026-09-11T21:45:35.919Z",
    "resolved_at": "2026-10-26T00:37:07.675Z",
    "milestone": "v1.41"
  },
  {
    "id": 58,
    "kind": "deviation",
    "phase": "200",
    "file": "test/threadline/guide_graph_contract_test.exs",
    "line": null,
    "description": "Guide graph resolver omitted repository-local resources and underscores in normalized anchors",
    "status": "fixed",
    "reason": "",
    "recorded_at": "2026-09-12T11:57:02.663Z",
    "resolved_at": "2026-09-12T11:57:17.853Z",
    "milestone": "v1.41"
  },
  {
    "id": 59,
    "kind": "deviation",
    "phase": "200",
    "file": "guides/getting-started-saas.md",
    "line": null,
    "description": "Adopt landing omitted three assigned guide routes required by the exact graph",
    "status": "fixed",
    "reason": "",
    "recorded_at": "2026-09-12T11:57:02.743Z",
    "resolved_at": "2026-09-12T11:57:17.929Z",
    "milestone": "v1.41"
  },
  {
    "id": 60,
    "kind": "deviation",
    "phase": "200",
    "file": "mix.exs",
    "line": null,
    "description": "Generated ExDoc did not ship the README theme-aware logo assets",
    "status": "fixed",
    "reason": "",
    "recorded_at": "2026-09-12T11:57:02.821Z",
    "resolved_at": "2026-09-12T11:57:18.005Z",
    "milestone": "v1.41"
  },
  {
    "id": 61,
    "kind": "unrun-verify",
    "phase": "200",
    "file": "lib/threadline/operator_surface/mechanical_checker.ex",
    "line": 729,
    "description": "Repository-wide verify.format is blocked by a pre-existing formatting defect from Plan 200-16; Plan 200-13 owned files pass format checks",
    "status": "waived",
    "reason": "Obsolete with DEBT-02: mechanical_checker.ex was deleted in C3b (246-DEBT-REGISTER.md#W61)",
    "recorded_at": "2026-09-12T12:02:55.570Z",
    "resolved_at": "2026-10-26T00:37:07.745Z",
    "milestone": "v1.41"
  },
  {
    "id": 62,
    "kind": "deviation",
    "phase": "201",
    "file": "examples/threadline_phoenix/e2e/tests/operator-screenshot-regression.spec.ts",
    "line": 108,
    "description": "Plan 201-05 gate amendment: the browser lane's 8 screenshot-regression failures (cases 108 dense-Timeline, 115 row-history, 136 Exports, 145 Retention, each on desktop-chromium and mobile-chromium) are PROVEN pre-existing, not a Phase 201 regression. Measured both ways: at phase HEAD the lane is 82 passed / 8 failed, and with Phase 201's five LiveView modules reverted to fecfe684 the identical 8 fail and the same 2 Home cases pass. Phase 201's entire production delta is 21 deleted data-earned-flow/data-persona/data-jtbd attribute lines and nothing else, which cannot alter raster output. Baselines last written in 180-04 (799c7d6e) and left byte-identical (hashes sealed in .planning/audits/201-rendered-output-evidence.md). The plan's original verify clause demanded a fully green lane, unsatisfiable without the baseline regeneration the same plan prohibits; it is amended to an exact non-regression gate pinning this 8-failure set, Home passing, immutable PNG hashes, and all 82 behavior/a11y/responsive cases green. Supersedes nothing; complements open entries 8, 14, 15. Also corrected: the clause invoked `playwright test` directly, which starts no app server and yields 45 spurious ~50ms invalid-URL failures; the lane must run via mix verify.example_browser / run-e2e.sh.",
    "status": "waived",
    "reason": "routed to SEED-008 per 246-DEBT-REGISTER.md#W62",
    "recorded_at": "2026-09-21T00:00:00.000Z",
    "resolved_at": "2026-10-26T00:37:07.820Z",
    "milestone": "v1.41"
  },
  {
    "id": 63,
    "kind": "unrun-verify",
    "phase": "202",
    "file": ".planning/phases/202-release-0-10-0/202-05-PLAN.md",
    "line": null,
    "description": "Plan 202-05 holds at Task 1: mix ci.all and mix verify.release both RED at 0.9.0; three born-red causes (dialyzer MixProject unknown_function, 29 mix docs warnings, hardcoded ~> 0.9.0 in release_artifact_contract_test.exs:345) block the publish",
    "status": "fixed",
    "reason": "",
    "recorded_at": "2026-09-22T15:39:03.519Z",
    "resolved_at": "2026-10-26T00:37:07.893Z",
    "milestone": "v1.41"
  },
  {
    "id": 64,
    "kind": "deviation",
    "phase": "235",
    "file": "guides/getting-started-saas.md",
    "line": null,
    "description": "Adopt landing links added to route the stability and supported-table guides into the tested guide graph.",
    "status": "waived",
    "reason": "Obsolete process record: an in-plan doc change, already applied (246-DEBT-REGISTER.md#W64)",
    "recorded_at": "2026-10-07T00:50:08.368Z",
    "resolved_at": "2026-10-26T00:37:07.965Z",
    "milestone": "v1.45"
  },
  {
    "id": 65,
    "kind": "skipped-test",
    "phase": "243",
    "file": "examples/threadline_phoenix/e2e/tests/operator-page-capture.spec.ts",
    "line": 434,
    "description": "Legacy reference capture is skipped in receipt-bound evidence mode to keep accepted Phase 238 snapshots read-only.",
    "status": "waived",
    "reason": "Intentional read-only evidence mode skips the legacy snapshot recapture; fresh route-capture produced the required full-shell evidence.",
    "recorded_at": "2026-10-11T03:34:46.995Z",
    "resolved_at": "2026-10-11T03:35:02.460Z",
    "milestone": "v1.46"
  },
  {
    "id": 66,
    "kind": "deviation",
    "phase": "243",
    "file": "examples/threadline_phoenix/e2e/support/operator-candidate-review.ts",
    "line": null,
    "description": "Historical generated asset drift is disclosed while candidate local assets remain strictly verified.",
    "status": "fixed",
    "reason": "",
    "recorded_at": "2026-10-11T03:34:47.109Z",
    "resolved_at": "2026-10-11T03:35:02.236Z",
    "milestone": "v1.46"
  },
  {
    "id": 67,
    "kind": "deviation",
    "phase": "243",
    "file": "test/partition_weights.txt",
    "line": null,
    "description": "Candidate identity now includes the required sorted CI partition-weight inventory.",
    "status": "fixed",
    "reason": "",
    "recorded_at": "2026-10-11T03:34:47.219Z",
    "resolved_at": "2026-10-11T03:35:02.350Z",
    "milestone": "v1.46"
  },
  {
    "id": 68,
    "kind": "deviation",
    "phase": "259",
    "file": "examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts",
    "line": null,
    "description": "Fixed the undefined captureState browser-helper reference exposed by the overlay baseline before browser interaction.",
    "status": "fixed",
    "reason": "",
    "recorded_at": "2026-11-17T18:52:39.215Z",
    "resolved_at": "2026-11-17T18:52:55.276Z",
    "milestone": "v1.51"
  },
  {
    "id": 69,
    "kind": "deviation",
    "phase": "266",
    "file": "examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs",
    "line": 1475,
    "description": "The Storybook variation contract mismatch was cleared by ID-based Empty State and Error State assertions plus the complete expected-ID lists; the full owner passed (43 tests, 0 failures).",
    "status": "fixed",
    "reason": "Quick 261120-o20, commit 9c316c0e",
    "recorded_at": "2026-11-20T21:26:11.615Z",
    "resolved_at": "2026-11-20T22:41:08Z",
    "milestone": "v1.54"
  },
  {
    "id": 70,
    "kind": "deviation",
    "phase": "266",
    "file": "test/threadline/operator_surface/live/policy_redaction_live_test.exs",
    "line": 210,
    "description": "The new configured zero-count cases selected `public`; existing deployed trigger rows from other fixtures invalidated two exact-table assertions before the zero-count copy checks ran (20 tests, 2 failures). The existing `support` schema helper provides an isolated test path; the maintainer authorized one final mounted owner run after this correction.",
    "status": "fixed",
    "reason": "Final attempt authorized; do not retry on failure.",
    "recorded_at": "2026-11-20T22:57:42Z",
    "resolved_at": "2026-11-20T23:15:13.226Z",
    "milestone": "v1.54"
  },
  {
    "id": 71,
    "kind": "test-run",
    "phase": "266",
    "file": "test/threadline/operator_surface/style_byte_lock_test.exs",
    "line": null,
    "description": "One bounded run of the named stylesheet byte-lock owner, authorized by Plan 266-04 after the Redaction CSS change; DB_PORT=5433, runtime/toolchain and formatting checked before invocation.",
    "status": "fixed",
    "reason": "DB_PORT=5433 mix test test/threadline/operator_surface/style_byte_lock_test.exs passed: 15 tests, 0 failures.",
    "recorded_at": "2026-11-21T21:25:15Z",
    "milestone": "v1.54"
  },
  {
    "id": 72,
    "kind": "test-run",
    "phase": "266",
    "file": "examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs",
    "line": 3278,
    "description": "One selected Redaction stories contract covering trigger-missing handoff, actual field-rule mismatch and uncomparable rules; DB_PORT=5433, compile, formatting, and inventory syntax checked before invocation.",
    "status": "failed",
    "reason": "The product copy rendered; the assertion expected an escaped apostrophe inside static HEEx text. Corrected the assertion to match the literal HTML text; no product defect found.",
    "recorded_at": "2026-11-21T21:26:18Z",
    "milestone": "v1.54"
  },
  {
    "id": 73,
    "kind": "test-run",
    "phase": "266",
    "file": "examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs",
    "line": 3278,
    "description": "One bounded retest of the selected Redaction mismatch/missing-trigger/uncomparable-story contract after correcting an HTML-escaping assertion. The prior failed invocation is recorded at #72; this is not a rerun of the full Storybook owner.",
    "status": "failed",
    "reason": "A second stale assertion still expected the older handoff sentence without the word 'page'; the rendered source correctly says 'The Audit coverage page shows how to set up recording.' Correct the assertion to match the current sentence. No product defect found.",
    "recorded_at": "2026-11-21T21:29:26Z",
    "milestone": "v1.54"
  },
  {
    "id": 74,
    "kind": "test-run",
    "phase": "266",
    "file": "examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs",
    "line": 3278,
    "description": "Final targeted Redaction mismatch/missing-trigger/uncomparable-story contract check after aligning the remaining stale assertion with current handoff copy; DB_PORT=5433 and formatting checked before invocation. The previous two invocations are recorded at #72 and #73.",
    "status": "fixed",
    "reason": "DB_PORT=5433 mix test test/threadline_phoenix_web/storybook_stories_test.exs:3278 passed: 48 tests loaded, 1 selected test passed, 47 excluded.",
    "recorded_at": "2026-11-21T21:30:23Z",
    "milestone": "v1.54"
  },
  {
    "id": 75,
    "kind": "test-run",
    "phase": "266",
    "file": "examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs",
    "line": null,
    "description": "One selected invocation for the Redaction ordinary screen and Redaction task guide contracts at lines 3128 and 3691; DB_PORT=5433, compile, format, inventory syntax and diff checked before invocation. Does not run the full Storybook owner.",
    "status": "failed",
    "reason": "The ordinary story contract passed; the guide contract expected a generator command in the prose, but the guide intentionally describes the action in task language while table-specific live pages provide the exact command. Correct the assertion to the current action wording.",
    "recorded_at": "2026-11-21T21:31:28Z",
    "milestone": "v1.54"
  },
  {
    "id": 76,
    "kind": "test-run",
    "phase": "266",
    "file": "examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs",
    "line": 3691,
    "description": "Final selected Redaction task-guide contract check after replacing an obsolete command-string expectation with the guide's plain-language recovery action; DB_PORT=5433 and formatting checked before invocation. Prior selected run is recorded at #75.",
    "status": "failed",
    "reason": "The next assertion expected the migration command in the task guide. The guide intentionally describes the task in plain language; the exact command is in the production mismatch recovery. Removed the stale assertion.",
    "recorded_at": "2026-11-21T21:31:51Z",
    "milestone": "v1.54"
  },
  {
    "id": 77,
    "kind": "test-run",
    "phase": "266",
    "file": "examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs",
    "line": 3691,
    "description": "Final focused task-guide contract retest after removing the obsolete implementation-command assertion; user-facing migration steps remain expressed as an action. DB_PORT=5433 and formatting checked before invocation.",
    "status": "failed",
    "reason": "The next guide assertions still used prior wording for the schema and read-failure recovery. Updated them to the current 'selected schema' and 'check cannot read' phrasing.",
    "recorded_at": "2026-11-21T21:32:32Z",
    "milestone": "v1.54"
  },
  {
    "id": 78,
    "kind": "test-run",
    "phase": "266",
    "file": "examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs",
    "line": 3691,
    "description": "One bounded Redaction flow-guide check after aligning all remaining old copy assertions with the current recovery language; DB_PORT=5433 and formatting checked before invocation.",
    "status": "fixed",
    "reason": "DB_PORT=5433 mix test test/threadline_phoenix_web/storybook_stories_test.exs:3691 passed: 48 tests loaded, 1 selected test passed, 47 excluded.",
    "recorded_at": "2026-11-21T21:33:08Z",
    "milestone": "v1.54"
  },
  {
    "id": 79,
    "kind": "test-run",
    "phase": "266",
    "file": "examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs",
    "line": 3314,
    "description": "One selected table-list variation contract after the maintainer's final Redaction copy and timestamp feedback; Elixir/OTP, formatting, inventory JSON and isolated DB_PORT=5433 availability checked before invocation. Does not run the full Storybook owner.",
    "status": "failed",
    "reason": "Story compilation stopped before the selected ExUnit test because the nine-table fixture attempted to generate a trigger for a table with no explicit capture option. The fixture now enables store_changed_from for that table and passes the option to the trigger builder; no product behavior defect established. The bounded retest is recorded at #80.",
    "recorded_at": "2026-11-22T17:44:07Z",
    "milestone": "v1.54"
  },
  {
    "id": 80,
    "kind": "test-run",
    "phase": "266",
    "file": "examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs",
    "line": 3314,
    "description": "Bounded retest of the table-list variation contract after adding valid store_changed_from capture configuration to the no-field-rule fixture; example formatting, inventory JSON and diff check passed before invocation. DB_PORT=5433; no full owner.",
    "status": "failed",
    "reason": "The selected contract reached rendering but expected stale wording for an uncomparable trigger; production output correctly says 'This database trigger uses an unsupported language.' The stale assertion is aligned before the bounded final run at #81.",
    "recorded_at": "2026-11-22T17:46:04Z",
    "milestone": "v1.54"
  },
  {
    "id": 81,
    "kind": "test-run",
    "phase": "266",
    "file": "examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs",
    "line": 3314,
    "description": "Final selected table-list variation contract after matching its uncomparable-trigger expectation to production warning copy; example format, inventory JSON and diff check passed before invocation. DB_PORT=5433; no full owner.",
    "status": "failed",
    "reason": "The story rendered the mismatch at the reusable component boundary, but the contract still expected a page-level summary that is intentionally not rendered by that component. Updated it to assert the mismatch cell treatment; the bounded final run is recorded at #82.",
    "recorded_at": "2026-11-22T17:46:37Z",
    "milestone": "v1.54"
  },
  {
    "id": 82,
    "kind": "test-run",
    "phase": "266",
    "file": "examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs",
    "line": 3314,
    "description": "Final selected table-list variation contract after aligning mismatch proof to the reusable list's actual rendering boundary; formatting, inventory JSON and diff check passed before invocation. DB_PORT=5433; no full owner.",
    "status": "fixed",
    "reason": "DB_PORT=5433 mix test test/threadline_phoenix_web/storybook_stories_test.exs:3314 passed: 49 tests loaded, 1 selected test passed, 48 excluded.",
    "recorded_at": "2026-11-22T17:47:11Z",
    "milestone": "v1.54"
  },
  {
    "id": 83,
    "kind": "test-run",
    "phase": "266",
    "file": "test/threadline/operator_surface/fonts_test.exs; test/threadline/operator_surface/style_contract_test.exs; test/threadline/operator_surface/style_byte_lock_test.exs; test/threadline/operator_surface/copy_contract_test.exs",
    "line": null,
    "description": "One focused root contract invocation for current type, CSS, stylesheet-byte-lock and operator-copy changes; Elixir/OTP, root formatting and isolated DB_PORT=5433 checked before invocation. Excludes mounted Redaction owner and full root suite.",
    "status": "failed",
    "reason": "The intentional Redaction CSS change made the checked-in rendered stylesheet golden and hash pins stale; other failures still expect the removed decorative success animation and the former comparison-result banner. Invocation ran 91 tests with 8 failures. Updating the golden and stale contracts before one bounded focused retest.",
    "recorded_at": "2026-11-22T17:53:14Z",
    "milestone": "v1.54"
  },
  {
    "id": 84,
    "kind": "test-run",
    "phase": "266",
    "file": "test/threadline/operator_surface/fonts_test.exs; test/threadline/operator_surface/style_contract_test.exs; test/threadline/operator_surface/style_byte_lock_test.exs; test/threadline/operator_surface/copy_contract_test.exs",
    "line": null,
    "description": "One bounded focused root contract retest after updating the intentional CSS golden, type contracts, and obsolete Redaction copy assertion. Elixir/OTP and formatting checked; uses isolated DB_PORT=5433.",
    "status": "failed",
    "reason": "The focused invocation ran 91 tests; 3 stale style selectors failed. The selected Storybook and Redaction copy contracts passed. Corrected the selector contracts and will run only the 3 affected tests.",
    "recorded_at": "2026-11-22T18:07:49Z",
    "milestone": "v1.54"
  },
  {
    "id": 85,
    "kind": "test-run",
    "phase": "266",
    "file": "examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs",
    "line": 3314,
    "description": "One selected reusable Redaction table-list variation test after adding empty-rule unreadable and multiple-trigger cases; no full Storybook owner. Format, inventory JSON, and isolated DB_PORT=5433 checked before invocation.",
    "status": "fixed",
    "reason": "DB_HOST=127.0.0.1 DB_PORT=5433 mix test test/threadline_phoenix_web/storybook_stories_test.exs:3314 passed: 49 tests loaded, 1 selected test passed, 48 excluded.",
    "recorded_at": "2026-11-22T18:07:49Z",
    "milestone": "v1.54"
  },
  {
    "id": 86,
    "kind": "test-run",
    "phase": "266",
    "file": "test/threadline/operator_surface/style_contract_test.exs",
    "line": "315, 1171, 1812",
    "description": "Selected retests for the three selector-contract failures from #84 after updating grouped-selector expectations. DB_PORT=5433, format and diff checked before invocation.",
    "status": "failed",
    "reason": "Two selectors passed; the grouped selector still wasn't found because comments were included in the parsed selector list. The helper now strips CSS comments before parsing; one bounded targeted retest follows.",
    "recorded_at": "2026-11-22T18:10:34Z",
    "milestone": "v1.54"
  },
  {
    "id": 87,
    "kind": "test-run",
    "phase": "266",
    "file": "test/threadline/operator_surface/style_contract_test.exs",
    "line": "315, 1171, 1812",
    "description": "Final targeted retest of the three selector contracts after teaching the grouped-selector parser to skip CSS comments; DB_PORT=5433, formatting and diff checked before invocation.",
    "status": "fixed",
    "reason": "DB_HOST=127.0.0.1 DB_PORT=5433 mix test test/threadline/operator_surface/style_contract_test.exs:315 test/threadline/operator_surface/style_contract_test.exs:1171 test/threadline/operator_surface/style_contract_test.exs:1812 passed: 59 tests loaded, 3 selected passed, 56 excluded.",
    "recorded_at": "2026-11-22T18:12:38Z",
    "milestone": "v1.54"
  },
  {
    "id": 88,
    "kind": "test-run",
    "phase": "266",
    "file": "examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs",
    "line": 3314,
    "description": "Selected retest of the Redaction table-list component after adding excluded-only and replacement-only mismatch variations; does not run the full Storybook owner. DB_PORT=5433, format, inventory JSON and diff checked before invocation.",
    "status": "fixed",
    "reason": "MIX_ENV=test DB_HOST=127.0.0.1 DB_PORT=5433 mix test test/threadline_phoenix_web/storybook_stories_test.exs:3314 passed: 49 tests loaded, 1 selected test passed, 48 excluded.",
    "recorded_at": "2026-11-22T18:14:43Z",
    "milestone": "v1.54"
  },
  {
    "id": 89,
    "kind": "test-run",
    "phase": "266",
    "file": "examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs",
    "line": 3314,
    "description": "One selected table-list retest after independent review found that unreadable rows with no configured rules needed to state the app's actual field handling. The assertion now requires that state and still excludes an empty comparison matrix. Format, inventory JSON, diff and DB_PORT=5433 checked before invocation.",
    "status": "fixed",
    "reason": "MIX_ENV=test DB_HOST=127.0.0.1 DB_PORT=5433 mix test test/threadline_phoenix_web/storybook_stories_test.exs:3314 passed: 49 tests loaded, 1 selected test passed, 48 excluded.",
    "recorded_at": "2026-11-22T18:20:14Z",
    "milestone": "v1.54"
  },
  {
    "id": 90,
    "kind": "test-run",
    "phase": "266",
    "file": "test/threadline/operator_surface/live/policy_redaction_live_test.exs",
    "line": "313, 497",
    "description": "Focused schema/recheck selection was first invoked with unsupported --grep; runtime rejected the option before any test started. Toolchain, formatting, and DB_PORT=5433 preflight had passed.",
    "status": "failed",
    "reason": "MIX_ENV=test DB_HOST=127.0.0.1 DB_PORT=5433 mix test ... --grep ... exited before ExUnit: Mix 1.17.3 reports --grep : Unknown option; no tests ran. Corrected to documented file:line selectors for #91.",
    "recorded_at": "2026-11-22T22:23:06Z",
    "milestone": "v1.54"
  },
  {
    "id": 91,
    "kind": "test-run",
    "phase": "266",
    "file": "test/threadline/operator_surface/live/policy_redaction_live_test.exs",
    "line": "313, 497",
    "description": "One selected mounted run for changed recheck and immediate schema selection after correcting the unsupported selector. Uses isolated DB_PORT=5433; excludes the full mounted owner.",
    "status": "failed",
    "reason": "MIX_ENV=test DB_HOST=127.0.0.1 DB_PORT=5433 mix test test/threadline/operator_surface/live/policy_redaction_live_test.exs:313 test/threadline/operator_surface/live/policy_redaction_live_test.exs:497 ran 20 tests, 1 selected passed, 1 failed, 18 excluded. Failure was a stale expected unavailable-alert title; the form also lacked a LiveView recovery ID.",
    "recorded_at": "2026-11-22T22:23:06Z",
    "milestone": "v1.54"
  },
  {
    "id": 92,
    "kind": "test-run",
    "phase": "266",
    "file": "test/threadline/operator_surface/live/policy_redaction_live_test.exs",
    "line": "313, 497",
    "description": "Bounded retest after switching the unavailable-title assertion to its stable alert label and adding a form recovery ID. Uses isolated DB_PORT=5433; excludes the full mounted owner.",
    "status": "failed",
    "reason": "The selected run loaded 20 tests; the retry case still failed because the stale expected paragraph flattened markup around the schema into one string. The schema picker case passed. Updated the check to assert the message and schema fragments independently before #93.",
    "recorded_at": "2026-11-22T22:23:06Z",
    "milestone": "v1.54"
  },
  {
    "id": 93,
    "kind": "test-run",
    "phase": "266",
    "file": "test/threadline/operator_surface/live/policy_redaction_live_test.exs",
    "line": "313, 497, 511",
    "description": "Final targeted mounted run after updating the stale copy assertions; includes the actual Check again click case.",
    "status": "fixed",
    "reason": "MIX_ENV=test DB_HOST=127.0.0.1 DB_PORT=5433 mix test test/threadline/operator_surface/live/policy_redaction_live_test.exs:313 test/threadline/operator_surface/live/policy_redaction_live_test.exs:497 test/threadline/operator_surface/live/policy_redaction_live_test.exs:511 passed: 20 tests loaded, 3 selected passed, 17 excluded.",
    "recorded_at": "2026-11-22T22:23:06Z",
    "resolved_at": "2026-11-22T22:23:06Z",
    "milestone": "v1.54"
  },
  {
    "id": 94,
    "kind": "test-run",
    "phase": "266",
    "file": "test/threadline/operator_surface/live/policy_redaction_live_test.exs",
    "line": 511,
    "description": "Follow-up after review found the prior passing click case still asserted a removed phrase. Updated the contract to the current Recording setup result and reran only that mounted case.",
    "status": "fixed",
    "reason": "MIX_ENV=test DB_HOST=127.0.0.1 DB_PORT=5433 mix test test/threadline/operator_surface/live/policy_redaction_live_test.exs:511 passed: 20 tests loaded, 1 selected passed, 19 excluded.",
    "recorded_at": "2026-11-22T22:28:22Z",
    "resolved_at": "2026-11-22T22:28:22Z",
    "milestone": "v1.54"
  },
  {
    "id": 95,
    "kind": "test-run",
    "phase": "266",
    "file": "examples/threadline_phoenix/e2e/tests/operator-route-states.spec.ts",
    "line": 252,
    "description": "One authorized desktop Chromium invocation for current Redaction theme, viewport, accessible-name and keyboard-focus evidence. Uses fresh numeric test partition 2662201 on DB_PORT=5433, free port 4111, retry disabled and no screenshot; the focused Playwright case did not start.",
    "status": "failed",
    "reason": "MIX_ENV=test MIX_TEST_PARTITION=2662201 DB_HOST=127.0.0.1 DB_PORT=5433 THREADLINE_E2E_PORT=4111 TMPDIR=<isolated-temp-dir> CI= mix verify.example_browser --project=desktop-chromium --grep 'Redaction policy comparison stays safe, keyboard-operable, and responsive' --output=<isolated-temp-dir>/playwright-results operator-route-states.spec.ts compiled and seeded the isolated app, then failed in the required npm test:unit pre-gate before Playwright. Support tests: 40 passed, 1 failed; semantic inventory identity digest expected 419c4f6da386f15d0b65b3dae3ae109c59769c8ea0930e016c82357be75475d7, got 4654fbd7785d344952f801e08faa9373c731395c72a34499703081ab575d679b. Zero browser cases ran. Server stopped, dedicated database dropped with zero connections, and the ignored export was restored with its original SHA-256. Later source comparison found only the two required Redaction test titles changed, with voting/reasons unchanged; the pinned digest was updated but not rerun. Invocation limit consumed; no retry.",
    "recorded_at": "2026-11-22T23:01:41Z",
    "milestone": "v1.54"
  },
  {
    "id": 96,
    "kind": "test-run",
    "phase": "266",
    "file": "examples/threadline_phoenix/e2e/tests/operator-route-states.spec.ts",
    "line": "252",
    "description": "Authorized bounded desktop Chromium follow-up after #95's reviewed inventory digest update. Fresh partition 2662202, DB_PORT=5433, free port 4111, retries disabled, no screenshot.",
    "status": "failed",
    "reason": "E2E support tests passed 41/41. Playwright stopped before page load because Chromium headless shell SIGTRAP'd at MachPortRendezvousServer with Permission denied (1100) under the default sandbox; no browser assertions ran. This was a browser-launch restriction, not an application result. Runner stopped; its dedicated DB was removed, export checksum remained the original 00a9f93014f9f00dde8dc69eecd48b409251279c5fc84b0e070f6001bc9097ca, and port 4111 was free.",
    "recorded_at": "2026-11-22T23:23:00Z",
    "milestone": "v1.54"
  },
  {
    "id": 97,
    "kind": "test-run",
    "phase": "266",
    "file": "examples/threadline_phoenix/e2e/tests/operator-route-states.spec.ts",
    "line": "252",
    "description": "Authorized bounded desktop Chromium follow-up with sandbox escalation after #96 could not launch Chromium. Fresh partition 2662203, DB_PORT=5433, port 4111, retries disabled, no screenshot.",
    "status": "failed",
    "reason": "Support tests passed 41/41 and the browser reached the Redaction page. The selected assertion failed because public.posts was expected to show exclusion/replacement copy, while config/test.exs intentionally configures posts with mask: [] and the page correctly renders 'No fields are excluded or replaced.' The stale test expectation was corrected; no product change was made for this failure. Runner stopped; its dedicated DB was removed, export checksum remained original, and port 4111 was free.",
    "recorded_at": "2026-11-22T23:25:24Z",
    "milestone": "v1.54"
  },
  {
    "id": 98,
    "kind": "test-run",
    "phase": "266",
    "file": "examples/threadline_phoenix/e2e/tests/operator-route-states.spec.ts",
    "line": "252",
    "description": "Authorized bounded desktop Chromium run after correcting #97's stale assertion. Fresh partition 2662204, DB_PORT=5433, port 4111, retries disabled, no screenshot.",
    "status": "fixed",
    "reason": "MIX_ENV=test MIX_TEST_PARTITION=2662204 DB_HOST=127.0.0.1 DB_PORT=5433 THREADLINE_E2E_PORT=4111 TMPDIR=<isolated-temp-dir> CI= mix verify.example_browser --project=desktop-chromium --grep 'Redaction policy comparison stays safe, keyboard-operable, and responsive' --output=<isolated-temp-dir>/playwright-results operator-route-states.spec.ts passed the support suite (41/41) and one selected Playwright case. It observed dark/light computed theme scheme/background, accessible names for the page heading/theme buttons/refresh, alert role and issue text, 390x844 and 1280x900 with no horizontal overflow, Tab focus on refresh with visible 2px outline/2px offset, and Enter activation. No screenshot or 1440x900 observation; this does not establish a full browser, accessibility, mounted, Storybook, root-suite, zoom or clipboard pass. The server stopped, dedicated DB is absent, port 4111 is free, and the ignored export retains its original SHA-256.",
    "recorded_at": "2026-11-22T23:27:21Z",
    "milestone": "v1.54"
  },
  {
    "id": 99,
    "kind": "test-run",
    "phase": "266",
    "file": "test/threadline/operator_surface/live/policy_redaction_live_test.exs; test/threadline/operator_surface/style_byte_lock_test.exs",
    "line": "398; 66, 74, 90, 125",
    "description": "Bounded combined test invocation for the comparison-warning assertion and CSS byte lock. The line selector excluded style-lock cases; the selected mounted case exposed a stale combined-result title assertion.",
    "status": "failed",
    "reason": "MIX_ENV=test DB_HOST=127.0.0.1 DB_PORT=5433 mix test test/threadline/operator_surface/style_byte_lock_test.exs test/threadline/operator_surface/live/policy_redaction_live_test.exs:398 loaded 35 tests, failed one selected mounted case at the pre-existing expectation \"Field rules differ\", and excluded 34. The four style-lock tests did not run because the file:line selector applied to both files. No browser test ran. The title expectation was corrected to the current combined outcome, \"Some field rules need review\".",
    "recorded_at": "2026-11-23T00:32:55.056Z",
    "milestone": "v1.54"
  },
  {
    "id": 100,
    "kind": "test-run",
    "phase": "266",
    "file": "test/threadline/operator_surface/live/policy_redaction_live_test.exs; test/threadline/operator_surface/style_byte_lock_test.exs",
    "line": "398; 66, 74, 90, 125",
    "description": "Focused retry after correcting run 99 title expectation. Four selected style byte-lock checks passed; the selected mounted case exposed one more stale summary-copy assertion.",
    "status": "failed",
    "reason": "MIX_ENV=test DB_HOST=127.0.0.1 DB_PORT=5433 mix test test/threadline/operator_surface/style_byte_lock_test.exs:66 test/threadline/operator_surface/style_byte_lock_test.exs:74 test/threadline/operator_surface/style_byte_lock_test.exs:90 test/threadline/operator_surface/style_byte_lock_test.exs:125 test/threadline/operator_surface/live/policy_redaction_live_test.exs:398 loaded 35 tests; four selected style byte-lock checks passed; the selected mounted test failed at the stale expectation \"Couldn't compare field rules\" and 30 tests were excluded. Updated the assertion to the current combined summary copy. No browser test ran.",
    "recorded_at": "2026-11-23T00:33:59.247Z",
    "milestone": "v1.54"
  },
  {
    "id": 101,
    "kind": "test-run",
    "phase": "266",
    "file": "test/threadline/operator_surface/live/policy_redaction_live_test.exs; test/threadline/operator_surface/style_byte_lock_test.exs",
    "line": "398; 66, 74, 90, 125",
    "description": "Four selected style byte-lock checks passed; the selected mounted case exposed HTML escaping in the updated copy assertion.",
    "status": "failed",
    "reason": "MIX_ENV=test DB_HOST=127.0.0.1 DB_PORT=5433 mix test test/threadline/operator_surface/style_byte_lock_test.exs:66 test/threadline/operator_surface/style_byte_lock_test.exs:74 test/threadline/operator_surface/style_byte_lock_test.exs:90 test/threadline/operator_surface/style_byte_lock_test.exs:125 test/threadline/operator_surface/live/policy_redaction_live_test.exs:398 loaded 35 tests; four selected style byte-lock checks passed; the mounted test failed because the expected apostrophe was unescaped while LiveView HTML contains &#39;; 30 tests were excluded. Corrected the expected HTML entity. No browser test ran.",
    "recorded_at": "2026-11-23T00:34:53Z",
    "milestone": "v1.54"
  },
  {
    "id": 102,
    "kind": "test-run",
    "phase": "266",
    "file": "test/threadline/operator_surface/live/policy_redaction_live_test.exs; test/threadline/operator_surface/style_byte_lock_test.exs",
    "line": "398; 66, 74, 90, 125",
    "description": "The four selected style byte-lock checks passed; the selected mounted combined-state case exposed a link expectation belonging to the separate no-trigger scenario.",
    "status": "failed",
    "reason": "MIX_ENV=test DB_HOST=127.0.0.1 DB_PORT=5433 mix test test/threadline/operator_surface/style_byte_lock_test.exs:66 test/threadline/operator_surface/style_byte_lock_test.exs:74 test/threadline/operator_surface/style_byte_lock_test.exs:90 test/threadline/operator_surface/style_byte_lock_test.exs:125 test/threadline/operator_surface/live/policy_redaction_live_test.exs:398 loaded 35 tests; the four selected CSS byte-lock checks passed; the mounted test failed because it expected the no-trigger coverage link in a schema where the unreadable table already has a trigger; 30 tests were excluded. The separate no-trigger case retains the link assertion. No browser test ran.",
    "recorded_at": "2026-11-23T00:37:07Z",
    "milestone": "v1.54"
  },
  {
    "id": 103,
    "kind": "test-run",
    "phase": "266",
    "file": "test/threadline/operator_surface/live/policy_redaction_live_test.exs; test/threadline/operator_surface/style_byte_lock_test.exs",
    "line": "398; 66, 74, 90, 125",
    "description": "The four selected style byte-lock checks passed; the selected mounted case exposed an unescaped apostrophe in a rendered warning label assertion.",
    "status": "failed",
    "reason": "MIX_ENV=test DB_HOST=127.0.0.1 DB_PORT=5433 mix test test/threadline/operator_surface/style_byte_lock_test.exs:66 test/threadline/operator_surface/style_byte_lock_test.exs:74 test/threadline/operator_surface/style_byte_lock_test.exs:90 test/threadline/operator_surface/style_byte_lock_test.exs:125 test/threadline/operator_surface/live/policy_redaction_live_test.exs:398 loaded 35 tests; four selected style byte-lock checks passed; the mounted test failed because LiveView escaped the apostrophe in “Rules from your app’s configuration” as &#39;; 30 tests were excluded. Corrected the expected HTML. No browser test ran.",
    "recorded_at": "2026-11-23T00:38:21Z",
    "milestone": "v1.54"
  },
  {
    "id": 104,
    "kind": "test-run",
    "phase": "266",
    "file": "test/threadline/operator_surface/live/policy_redaction_live_test.exs; test/threadline/operator_surface/style_byte_lock_test.exs",
    "line": "398; 66, 74, 90, 125",
    "description": "Bounded final retest after correcting stale copy assertions; selected mounted Redaction case and four CSS byte-lock checks passed.",
    "status": "fixed",
    "reason": "MIX_ENV=test DB_HOST=127.0.0.1 DB_PORT=5433 mix test test/threadline/operator_surface/style_byte_lock_test.exs:66 test/threadline/operator_surface/style_byte_lock_test.exs:74 test/threadline/operator_surface/style_byte_lock_test.exs:90 test/threadline/operator_surface/style_byte_lock_test.exs:125 test/threadline/operator_surface/live/policy_redaction_live_test.exs:398 passed: 35 tests loaded, 5 selected passed (the mounted case and four CSS byte-lock checks), 30 excluded. Preflight passed git diff --check, inventory JSON validation, focused format checks, and DB_PORT=5433 readiness. No browser test ran; #95–98 browser limits remain unchanged.",
    "recorded_at": "2026-11-23T00:38:52Z",
    "resolved_at": "2026-11-23T00:38:52Z",
    "milestone": "v1.54"
  }
]
````
