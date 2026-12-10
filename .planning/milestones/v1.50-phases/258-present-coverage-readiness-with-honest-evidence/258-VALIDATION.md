---
phase: "258"
slug: "present-coverage-readiness-with-honest-evidence"
status: validated
nyquist_compliant: true
wave_0_complete: true
created: "2026-11-16"
---

# Phase 258 — Validation Strategy

> Reconciled to the two plans and four tasks. The assigned Nyquist audit completed on 2026-11-17 and found the planned requirement owners covered by the recorded focused checks. Phase-goal verification remains the separate acceptance gate documented in [`258-VERIFICATION.md`](258-VERIFICATION.md). Execution results and limits are recorded in [`258-COVERAGE-EVIDENCE.md`](258-COVERAGE-EVIDENCE.md).

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | Existing ExUnit/Mix contracts and Playwright (`@playwright/test`) |
| **Config files** | Root `mix.exs`; `examples/threadline_phoenix/mix.exs`; `examples/threadline_phoenix/e2e/playwright.config.ts` |
| **Quick run command** | `mix verify.format` |
| **Focused source contract** | `(cd examples/threadline_phoenix && mix test test/threadline_phoenix_web/storybook_stories_test.exs)` |
| **Focused Storybook browser owner** | `mix verify.example_browser --project=desktop-chromium operator-storybook.spec.ts --grep "Phase258 Coverage mounted verdict evidence\|renders the representative operations coverage readiness story" --retries=0` (with the plan's Phase 258 after capture variables) |
| **Full suite command** | `mix ci.all` only if the approved plan or a demonstrated shared impact requires it |
| **Estimated runtime** | Not measured for this phase; retain the existing runner's bounded startup and execution limits. |

## Sampling Rate

- After a task changes a source contract, run the affected existing ExUnit owner.
- After the shared renderer and static story are served, run the focused Storybook browser owner with source and asset identity captured.
- The production presenter extraction always runs the full existing Coverage LiveView file and exact selected mounted browser owners; intended identical markup is not an exemption.
- Before phase verification, run cheap format, story/inventory consistency, and source-contract checks before longer browser checks.
- Do not add a dependency, broad screenshot matrix, recurring CI lane, or package-release work.

## Requirement-to-Verification Map

The exact commands and adjacent observable failure conditions are in the two executable plans. Existing Mix/Node/browser owners are extended; no new verification framework is required.

| Requirement | Existing owner | Planned verification | File exists |
|-------------|----------------|----------------------|-------------|
| COVERAGE-01 | `examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs`; `examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts`; canonical journey inventory | Source contract links the static story, fixture, route/job and production verdict renderer; focused Storybook case renders the static slice with its represented state visible. | Yes; extend existing owners |
| BOUNDARY-01 | Storybook source contract; `test/threadline/operator_surface/live/coverage_live_test.exs` | Assert the story has no simulated schema selection, refresh, route/query, authorization, database, remediation, download, or focus behavior; mounted output retains the existing live boundary. | Yes; extend existing owners |
| EVIDENCE-01 | `examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts` and the phase evidence record | Bind final source and served assets, fixture/state, theme, viewport, and observable zoom status; inspect the verdict content and local clipping at representative existing widths; state unmatched conditions. | Yes; extend existing browser owner |
| VERIFY-01 | `test/threadline/operator_surface/live/coverage_live_test.exs`; `examples/threadline_phoenix/e2e/tests/operator-coverage-readiness.spec.ts`; affected existing route/accessibility owners | Preserve mounted selected-schema, refresh, navigation, authorization, and truthful availability behavior after extraction; add only distinct proof missing from current owners. | Yes |

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Threat Ref | Secure Behavior | Test Type | Automated Command / Owner | File Exists | Status |
|---------|------|------|-------------|------------|-----------------|-----------|---------------------------|-------------|--------|
| 258-01-01 | 01 | 1 | COVERAGE-01, BOUNDARY-01 | T-258-01, T-258-03 | Real mounted before observation precedes extraction; shared presentation and one named inert fixture; correct phase custody. | browser tracer + format | `mix verify.format`; before-mode `operator-storybook.spec.ts --grep "Phase258 Coverage mounted verdict evidence" --retries=0`; after-mode exact new representative Coverage story case through `mix verify.example_browser`. | Existing spec; new cases added by task | Passed; see [Plan 01 summary](258-01-SUMMARY.md). |
| 258-01-02 | 01 | 1 | COVERAGE-01, BOUNDARY-01, VERIFY-01 | T-258-01, T-258-02 | Exact canonical refs, deterministic static boundary, negative controls and preserved mounted lattice. | semantic/source/render + mounted ExUnit | `(cd examples/threadline_phoenix/e2e && ./node_modules/.bin/tsx --test support/operator-route-evidence.test.ts)`; existing example Storybook stories/route tests; `mix verify.test test/threadline/operator_surface/live/coverage_live_test.exs`. | Yes; extend existing owners | Passed; see [Plan 01 summary](258-01-SUMMARY.md). |
| 258-02-01 | 02 | 2 | COVERAGE-01, EVIDENCE-01, VERIFY-01 | T-258-04, T-258-06 | Current served identity and visible/local-content proof at four existing widths; genuine live selected-schema/navigation/availability proof. | source + static browser + mounted browser | `mix verify.format`; approved-brand parity/font owners; story source and semantic inventory owners; selected-schema/navigation and desktop availability owners; r12 Storybook pair with top, metadata, and verdict images after the post-phase heading-token correction. | Yes; new story pair created in 01 | Passed with selected r12 static receipts, 15 Storybook source tests, 15 semantic tests, 10 brand/font tests, and isolated mounted browser results; see [Coverage evidence](258-COVERAGE-EVIDENCE.md). |
| 258-02-02 | 02 | 2 | BOUNDARY-01, EVIDENCE-01, VERIFY-01 | T-258-05 | Honest final receipt selection, preserved invocation/engine annotations, immutable independent review packet. | format + repo hygiene + independent judgment | `mix verify.format`; `mix verify.repo_hygiene`; assigned phase review/validation/goal-verification hooks consume the source-frozen packet. | Existing gates; phase record created by task | Format passed; final repository hygiene passed with 5,372 tracked text files clean and 8 allowlist entries used (0 inert). Code review is clean, security is secured (7/7), and UI review is refreshed to 21/24: the Familjen heading-family issue is resolved; mobile first-view hierarchy and the story heading's undeclared size/weight/line-height/tracking remain advisory. Nyquist audit passed; phase-goal verification is the separate execute-phase acceptance gate. |

## Post-phase heading correction and evidence refresh — 2026-11-17

Quick task [261116-wv2](../../quick/261116-wv2-apply-the-approved-familjen-grotesk-head/261116-wv2-SUMMARY.md) changed only the two Coverage heading font-family declarations and the no-DB source contract. Its format, semantic source-contract, warning-free compile, and diff-whitespace checks passed. Browser capture r11 exited before Playwright startup during sandboxed Chromium installation; no case or capture evidence was produced. Fresh r12 passed both selected cases with retries disabled and 41 runner helper tests, bound the corrected CSS and served fonts to the clean candidate, and recorded all ten targets at four widths. The r11/r12 databases were removed and the dedicated service stopped. The refreshed UI audit is 21/24; the execute-phase goal-verification gate evaluates the final source and evidence candidate.

## Nyquist Audit — 2026-11-17

The focused owners already present in the plan and evidence packet satisfy the four requirement verification maps. No new test was needed: each requirement has an executable source, mounted, or browser owner with a recorded passing run. The original audit did not change implementation source. After the post-phase heading correction, r12 supersedes the earlier static-browser receipts; the existing requirement owners still cover the corrected source and the selected r12 capture.

| Requirement | Behavioral/evidence owner | Recorded result | Audit disposition |
|---|---|---|---|
| COVERAGE-01 | `storybook_stories_test.exs` static fixture/shared-renderer contract; `operator-route-evidence.test.ts`; `operator-storybook.spec.ts` representative static story case | 15 Storybook contract tests and 15 semantic inventory tests passed. The selected r12 browser pair passed with 41 runner helper tests; fixture/state, approved heading-family CSS, and rendered verdict were checked at all four widths. | FILLED |
| BOUNDARY-01 | Storybook contract negative controls; mounted `coverage_live_test.exs`; mounted availability/browser owners | 15 Storybook contract tests and 29 Coverage LiveView tests passed. The selected mounted workflow and desktop availability cases passed; mobile availability was intentionally skipped by its project guard. | FILLED |
| EVIDENCE-01 | `operator-storybook.spec.ts` source-bound r12 capture and retained process/source, served-asset, observation, and screenshot receipts | Two selected browser cases passed with retries disabled. R12 records top, metadata, and verdict views at 320/375/768/1280 px; source/CSS/font identities, theme, scale and observable zoom limits are recorded. | FILLED; no same-route historical static-story before image exists, and no matched whole-page claim is made |
| VERIFY-01 | `coverage_live_test.exs`; selected `operator-coverage-readiness.spec.ts` cases; `operator-route-states.spec.ts` availability case; token/font owners | 29 mounted ExUnit tests, 2 selected mounted browser cases, the desktop availability case, and 10 brand/font tests passed. The prior-phase style contract regression owner also passed 59 tests on isolated PostgreSQL port 55432. | FILLED |

All four task rows have a concrete automated owner and result. The generic regression runner does not resolve this Mix project to a test command, so the affected prior-phase Mix owner was run explicitly; no full-suite pass is inferred. The earlier full root suite failure and default-port uncertainty remain in the invocation ledger. The final selected proof invocations used the task-owned PostgreSQL 15 service on port 55432.

The implementation satisfies the phase's focused test/evidence coverage map; this does not clear the separate machine-generated probe annotations. Four edge rows remain `unclassified` / `unresolved` with null verification, and two descriptor-less transparency prohibitions remain flagged-unverified. They have no wired check descriptors; the concrete product constraints were assessed through the owners above without inventing probe results. `nyquist_compliant: true` means the task-level verification plan has executable owners and recorded outcomes; phase requirements are separately marked complete by the passed goal verification.

## Exact Mounted and Cheap Consistency Owners

| Trigger | Focused existing command |
|---------|--------------------------|
| Shared verdict extraction (mandatory) | `mix verify.test test/threadline/operator_surface/live/coverage_live_test.exs` |
| Selected-schema/refresh/reload/empty and public table-scoped navigation (mandatory) | `mix verify.example_browser --project=desktop-chromium operator-coverage-readiness.spec.ts --grep "Phase251 Coverage selected snapshot\|keeps public covered-row Timeline links scoped by table without table_schema" --retries=0` |
| Invalid input recovery, support unavailability, anonymous host rejection (mandatory) | `mix verify.example_browser --project=desktop-chromium operator-route-states.spec.ts --grep "Phase251 Coverage availability boundaries" --retries=0` |
| Existing approved-brand source proof before final browser batch | `mix verify.test test/threadline/brandbook_token_parity_test.exs test/threadline/operator_surface/fonts_test.exs` |
| New canonical Coverage refs and source declarations | `(cd examples/threadline_phoenix/e2e && ./node_modules/.bin/tsx --test support/operator-route-evidence.test.ts)`; includes relevant mutation controls |

The table's escaped pipes render regex alternation in Markdown; executable commands live verbatim in PLAN.md. Capture IDs in the plans are initial unique run labels. A bounded necessary retest uses a new ID, retains the prior outcome, and never overwrites an artifact. No retry/window limit is renewed by that naming rule.

## Probe Metadata and Review Boundary

The default edge probe returned all four requirement IDs as `unclassified` / `unresolved` with null verification. Plan 01 preserves every row as a flagged assumption. Two descriptor-less transparency prohibitions remain unresolved/flagged-unverified across the plans; their shared serializer projection contains no wired check descriptor. Preserve these annotations through autonomous review and separately assess the concrete product constraints with source, executable proof and independent judgment. No routine human UAT or fabricated engine pass is created by these flags.

## Wave 0 Requirements

Existing infrastructure covers all phase requirements. No framework, dependency, or new test lane is planned.

## Manual-Only Verifications

None identified. Independent visual/copy review may judge the bounded presentation, while automated source, mounted, and browser owners establish behavior. This does not claim human comprehension or broad accessibility coverage.

## Validation Sign-Off

- [x] Every planned task has a concrete automated verification owner or an explicit reason it cannot be automated.
- [x] Cheap consistency and source checks precede longer browser checks.
- [x] Existing attempt, time-window, and no-retry stops are preserved.
- [x] No broad state/viewport matrix, new recurring CI lane, or watch-mode command is added.
- [x] `nyquist_compliant: true` is set only after the validation strategy is audited at the phase validation stage.

**Current status:** Validated and Nyquist-compliant; task IDs, owners, focused verification, repository hygiene, code review, security review and UI review are reconciled. All four requirements have concrete passing owners in the planned scope. Four edge probes and two descriptor-less transparency flags remain explicitly unresolved; they have no wired executable descriptors and no pass is claimed. Phase-goal status is owned by `258-VERIFICATION.md`.
