---
phase: "256"
slug: "review-the-mounted-investigation-journey"
status: planned
nyquist_compliant: true
wave_0_complete: false
created: "2026-11-15"
---

# Phase 256 — Validation Strategy

This is the pre-execution validation map. No application, database, browser or source test was run during planning. Executed outcomes and source-bound receipts must replace planned statuses during execution; this document does not establish requirement acceptance.

## Infrastructure and run controls

Reuse ExUnit, the installed Playwright/Chromium/tsx tools and existing browser/capture owners. No dependency, CI job or new route/API is added. All commands assume repository-root cwd unless they explicitly change directory. Automated runs use managed background sessions with durable logs, command/environment identity, actual exit status and start/end timestamps. List each exact selected declaration before running it; require exactly one desktop-chromium case, zero skips, one worker and retries zero. Root-local full suite/`mix ci.all`, full/default Playwright, 200% real zoom/localrealzoom, native clipboard, foreground interaction and unbounded capture remain stopped. Preserve every consumed-attempt/window rule.

Preflight current locks/tool versions, supported PostgreSQL 15+, Chromium/extension and cache access, capacity, loopback listener/process/cwd and owned DB identity before long work. DB-backed commands require verified numeric `THREADLINE_OWNED_DB_PORT`. Use numeric partition `256` only for nested example precommit. The immutable pair uses distinct partition `threadline256pair`; ordinary selected runner partitions are `threadline256journey`, `threadline256storybook` and `threadline256focus`. No ordinary runner/reset/precommit targets the preserved pair DB. Setup once, then read/check selected materialization/history before and after each capture half; restart only its owned app on source change.

Cheap checks precede browser setup/capture: format, focused static fixture/render/inventory contract, focused Node evidence contracts, exact selected list. Known historical verify commands are inherited in the plans. No new count/negative-grep gate is used as behavioral acceptance. The focused checks are normally short when warm; canonical selected browser setup, nested precommit and screenshot capture are longer managed background runs, not new permission gates.

Before C2, from the example directory create then migrate its owned `threadline255` test DB using `MIX_ENV=test`, the owned loopback DB variables and that partition with `mix ecto.create` then `mix ecto.migrate`. Prepare precommit's numeric `256` DB equivalently before C14. Prepare/migrate/seed `threadline256pair` separately once before its retained app; record all actual distinct DB names. The first Mix test may not rely on a later runner migration. No contract/precommit/runner reset may target the pair DB.

## Wave 0 requirements

The existing files are present, but three real proof gaps must be closed by 256-01 before final acceptance: the ordinary seeded owner lacks Home and current first-class Row history, Storybook geometry lacks inner-content checks, and the current pair lacks a verified-100% same-route current-source contract with explicit regions. Task 01-1 extends existing tests; Task 01-2 adds meaningful positive/mutated negative controls and capture instrumentation in existing files. No new scaffold/framework is required. `wave_0_complete` remains false until these extensions and the checked baseline exist.

## Requirement and task proof map

| Task | Requirement | Threat refs | Claim / existing owner | Automated check | Planned outcome |
| --- | --- | --- | --- | --- | --- |
| 256-01-1 | VERIFY-01 | T-256-01, T-256-04 | Ordinary seeded Home→Timeline→Transaction→drawer→first-class Row history, dynamic IDs/query/return/focus | C4, C5 | Final hard behavior assertions must pass; visual baseline RED is separately retained |
| 256-01-1 | EVIDENCE-01 | T-256-01 | Four static Storybook inner-content backstops plus separate selected mounted measurements | C2, C6, C7 | Actual title, metadata, operation/field/axis and value wrapping measured |
| 256-01-2 | EVIDENCE-01 | T-256-02, T-256-03, T-256-04, T-256-05 | Source/service/materialization custody, strict current contract, actual 1.0 zoom, shell/content geometry and immutable files | C3, C8, C9, C10 | Complete checked baseline; false/mutated controls rejected |
| 256-02-1 | VERIFY-01, EVIDENCE-01 | T-256-06 | Only mounted-confirmed selected Transaction correction, preserved labels/behavior and synchronized CSS pins | C1, C11 | Pass when source changes; otherwise evidence-backed no-change disposition |
| 256-02-2 | VERIFY-01 | T-256-07, T-256-09, T-256-10 | Final ordinary task and separate focused drawer semantics/keyboard owner | C5, C12, C13 | One-case passing final-source receipts; no hidden retries/skips |
| 256-02-2 | EVIDENCE-01 | T-256-07, T-256-09, T-256-10 | Final responsive observations, required nested example gate and immutable matching final capture | C1–C3, C7, C14, C15, C16 | Complete matching current pair with unchanged selected seed/history |
| 256-02-3 | VERIFY-01, EVIDENCE-01 | T-256-08 | Independent source/copy/security and actual matched-image whole-task review | C17 and independent role artifacts | Findings/proof limits bind exact final source/capsule/artifact hashes |

## Commands

Run only the stage called for by its plan and current handoff; this list is a map, not an instruction to repeat everything. Capture commands consume the fresh current-contract root, app receipt and candidate environment established by 256-01. Direct Playwright capture commands must target the already retained owned app, never the setup/reset runner.

- **C1:** `mix verify.format`
- **C2:** `cd examples/threadline_phoenix && DB_HOST=127.0.0.1 DB_PORT=$THREADLINE_OWNED_DB_PORT MIX_TEST_PARTITION=threadline255 mix test test/threadline_phoenix_web/storybook_stories_test.exs` — existing static/fixture/inventory owner; no mounted claim.
- **C3:** `cd examples/threadline_phoenix/e2e && ./node_modules/.bin/tsx --test support/operator-investigation-pair.test.ts support/operator-ci-evidence.test.ts support/operator-route-evidence.test.ts`
- **C4:** `cd examples/threadline_phoenix/e2e && node_modules/.bin/playwright test --list operator-earned-flows.spec.ts --grep "Acme 4521 whole investigation" --project=desktop-chromium --retries=0`
- **C5:** `DB_HOST=127.0.0.1 DB_PORT=$THREADLINE_OWNED_DB_PORT MIX_TEST_PARTITION=threadline256journey mix verify.example_browser operator-earned-flows.spec.ts --grep "Acme 4521 whole investigation" --project=desktop-chromium --retries=0 --workers=1`
- **C6:** `cd examples/threadline_phoenix/e2e && node_modules/.bin/playwright test --list operator-storybook.spec.ts --grep "Acme #4521 transaction preview uses full Storybook content width at the shell breakpoint" --project=desktop-chromium --retries=0`
- **C7:** `DB_HOST=127.0.0.1 DB_PORT=$THREADLINE_OWNED_DB_PORT MIX_TEST_PARTITION=threadline256storybook mix verify.example_browser operator-storybook.spec.ts --grep "Acme #4521 transaction preview uses full Storybook content width at the shell breakpoint" --project=desktop-chromium --retries=0 --workers=1`
- **C8:** `cd examples/threadline_phoenix/e2e && THREADLINE_INVESTIGATION_PAIR_CONTRACT=mounted-256 MIX_TEST_PARTITION=threadline256pair ./node_modules/.bin/tsx support/operator-investigation-pair.ts prepare-mounted` — command added by 01-2 in the existing helper; only approved owned service arguments, source and read-only materialization checks.
- **C9:** `cd examples/threadline_phoenix/e2e && THREADLINE_INVESTIGATION_PAIR_CONTRACT=mounted-256 THREADLINE_PHASE250_PAIR_HALF=before E2E_BASE_URL="$THREADLINE_INVESTIGATION_APP_URL" ./node_modules/.bin/playwright test tests/operator-earned-flows.spec.ts --grep "Acme 4521 whole investigation" --project=desktop-chromium --retries=0 --workers=1`
- **C10:** `cd examples/threadline_phoenix/e2e && THREADLINE_INVESTIGATION_PAIR_CONTRACT=mounted-256 ./node_modules/.bin/tsx support/operator-investigation-pair.ts check-before`
- **C11:** `DB_HOST=127.0.0.1 DB_PORT=$THREADLINE_OWNED_DB_PORT mix verify.test test/threadline/operator_surface/transaction_live_test.exs test/threadline/operator_surface/style_byte_lock_test.exs` — two selected root files, never the full root suite.
- **C12:** `cd examples/threadline_phoenix/e2e && node_modules/.bin/playwright test --list operator-accessibility.spec.ts --grep "keeps row-history drawer dialog semantics and visible focus" --project=desktop-chromium --retries=0`
- **C13:** `DB_HOST=127.0.0.1 DB_PORT=$THREADLINE_OWNED_DB_PORT MIX_TEST_PARTITION=threadline256focus mix verify.example_browser operator-accessibility.spec.ts --grep "keeps row-history drawer dialog semantics and visible focus" --project=desktop-chromium --retries=0 --workers=1`
- **C14:** `cd examples/threadline_phoenix && DB_HOST=127.0.0.1 DB_PORT=$THREADLINE_OWNED_DB_PORT MIX_TEST_PARTITION=256 mix precommit` — once after final example source changes; no duplicate mix verify.example.
- **C15:** `cd examples/threadline_phoenix/e2e && env -u THREADLINE_PHASE250_PAIR_CANDIDATE THREADLINE_INVESTIGATION_PAIR_CONTRACT=mounted-256 THREADLINE_PHASE250_PAIR_HALF=after E2E_BASE_URL="$THREADLINE_INVESTIGATION_APP_URL" ./node_modules/.bin/playwright test tests/operator-earned-flows.spec.ts --grep "Acme 4521 whole investigation" --project=desktop-chromium --retries=0 --workers=1`
- **C16:** `cd examples/threadline_phoenix/e2e && THREADLINE_INVESTIGATION_PAIR_CONTRACT=mounted-256 ./node_modules/.bin/tsx support/operator-investigation-pair.ts pair`
- **C17:** `cd examples/threadline_phoenix/e2e && THREADLINE_INVESTIGATION_PAIR_CONTRACT=mounted-256 ./node_modules/.bin/tsx support/operator-investigation-pair.ts pair --require-review`

## Evidence acceptance and sampling

Baseline-only visual RED uses explicit labelled soft geometry/contrast/clipping assertions, retains its nonzero exit and errors, and continues all seeded checkpoints to capsule finalization. Hard route/query/focus/connection/identity/materialization/redaction/zoom/custody checks remain mandatory. Only a complete checked baseline plus an independently classified visual-only RED can hand off to correction. Final acceptance requires zero such errors. Invalid/missing measurements, an incomplete journey or zoom `unverified` never count as EVIDENCE-01 proof.

Desktop captures cover Home, Timeline, Transaction, transaction-origin drawer and first-class Row history in dark/light at 1280×900/DPR1/reduced motion/measured factor1.0; preserve existing prior-ticket/returned-Timeline states. Responsive checks are limited to static 320/767/768/769 and relevant mounted 375/767/768/769, adding mounted320 for an affected corrected owner. Matched responsive images apply only to those changed owners/conditions. No route×theme×viewport/state sweep. Validate region identity and actual geometry; do not force unchanged dimensions for an intended layout correction.

Run cheap affected checks after changes, then selected later assertions after styles settle. Source-identical passing observations may be reused with exact identity/freshness limits. Relevant edits/failures justify bounded affected retests only after diagnosis; record setup failures and first-attempt outcomes rather than treating zero completed tests as a new allowance. Freeze instrumentation before baseline and production source before final capture. Review sees exact immutable bytes and separate per-half source revisions/manifests, with selected materialization/history identical. Finalize records before verifier fingerprint; completion-only writeback receives bounded record refresh rather than full duplicate testing.

## Review and phase boundary

Two independent artifact roles are required: `source-copy-security` and `visual`. The visual role inspects actual matched whole-task images. Hash binding verifies identity only; artifacts must report their concrete judgments, finding dispositions and limits. No automated/agent proof claims human comprehension, full WCAG, host authorization correctness or database integrity. No human UAT is added. The maintainer's requested v1.49 milestone-end review remains the next steering boundary after final phase verification; no next phase/milestone or publication begins here.

## Planning sign-off

- Every task has executable automated verification through existing owners or the explicit 01-2 extension.
- The requirements and threats map to actual observing boundaries, with no empty plan requirement list.
- Wave0 is assigned and final acceptance remains pending real execution.
- No test/app/browser/DB/CI runtime was launched during planning.

**Execution status:** Pending. Update this record with actual outcomes before final Phase256 verification.
