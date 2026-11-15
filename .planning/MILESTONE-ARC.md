# Milestone Arc: Threadline

**Updated:** 2026-11-14 after the v1.2.0 Hex publication and post-refresh CI runs
**Active milestone:** None selected. v1.48 is complete, archived and merged; PR #105 landed at `b9dba172`. PR #106 squash-merged at `93d57ddb`; v1.2.0 is published on Hex. PR #109 merged the refreshed CI partition weights at `c5df4c81`; PR #110 recorded post-refresh results at `fcb52013`.
**Posture:** v1.48 stays closed. REL-01 and the v1.2.0 release are complete. Three post-refresh main CI runs passed; latest ratios met target 3/3 and min ratios met target 2/3, so leave weights unchanged and watch natural CI. Keep candidates provisional until scheduled Flake Detection issue #90 runs on 2026-11-16 07:00 UTC; then re-rank and decide whether to begin a new milestone. At that scoping step, invite the maintainer's feedback and compare transferable lessons from Accrue, ExifCleaner, and Fablebook. Do not reopen v1.48.
For the lasting intent, persona lenses, selection loop, quality/CI/release bar, and horizons, see `.planning/MILESTONE-GUIDE.txt`. This file is the concise live ranking. Where the guide and current evidence disagree, go by current state and evidence.

## Current ranking (2026-11-14; provisional pending scheduled flake signal)

The approved [roadmap](ROADMAP.md), [requirements](milestones/v1.48-REQUIREMENTS.md) and [v1.48 synthesis](research/v1.48-SUMMARY.md) govern the completed milestone. The 2026-11-14 baseline covers post-release main CI, the completed Hex publication, the open flake report and three post-refresh partition runs. The prior foundation-first proposal is retained as a research input, superseded by the approved direct-gate sequence. CI ratios are now observed; future milestone labels remain provisional until scheduled issue #90 reports.

| Rank | Milestone or candidate | Outcome | Status |
| --- | --- | --- | --- |
| Complete, merged | v1.48 Threadline Admin | Approved identity and complete existing jobs, PhoenixStorybook/LiveView catalog and real route proofs, truthful package/release readiness | Six phases/34 requirements verified; PR #105 merged, repair PR #107 merged, no new milestone selected |
| Next candidate | Remaining Safe by default | Restore/transaction-ID behavior, CSV/header/SQL/PgBouncer hardening, security guidance and separately proposed support-floor policy; the fail-closed mount guard shipped in Phase 248 | Still provisional; re-rank after the scheduled flake signal; no finding waived by this label |
| Candidate | Honest specs | Dependency-free mutation replay, valuable contract-test keep/merge/delete, coverage/floor/twin probes | Re-rank at close |
| Candidate | Measured performance | Capture/control benchmark, retention orphan drain, adopter indexes, timeline bound and measured guide | Re-rank at close |
| Candidate | Lean dependency tree | Smaller required tree, narrow local helpers, runtime-cycle/tooling boundaries | Re-rank at close |
| Complete | v1.47 Release on autopilot | Prior CI/release/supply-chain work; no package release, REL-01 live tail carried | Closed 2026-10-29 |

Main required CI passed all 17 jobs on the release merge SHA `93d57ddb` in [run 43558647541](https://github.com/szTheory/threadline/actions/runs/43558647541). Before the weight refresh, three main runs showed min ratios of 2.20, 2.00, and 2.07, and latest ratios of 1.79, 1.75, and 1.92. PR #109 refreshed per-lane weights from all 12 timing TSVs per lane (207 test files) using the established rules: max for min, median for latest. Three post-refresh main runs passed all 17 jobs: [#398](https://github.com/szTheory/threadline/actions/runs/43617806646) min/latest 1.18/1.05, [#399](https://github.com/szTheory/threadline/actions/runs/43618483572) 1.14/1.07, and [#400](https://github.com/szTheory/threadline/actions/runs/43619278232) 1.14/1.06. Latest met the 1.15 target 3/3; min met it 2/3. Leave weights unchanged and observe natural CI. Flake Detection issue #90 remains open because its Nov 9 failures were browser contract checks missing Playwright; PR #105 added the locked E2E install before repeats. Its scheduled run is 2026-11-16 07:00 UTC; use that result before re-ranking candidates. The Release workflow [#43558647534](https://github.com/szTheory/threadline/actions/runs/43558647534) verified green CI on the release SHA, published v1.2.0 to Hex, verified the version, and passed the published-package smoke test and distribution sync. Evidence and limits: [REL-01](milestones/v1.47-phases/247.1-close-gap-rel-01-rel-02-releasable-type-guard-and-release-pr/247.1-REL01-EVIDENCE.md).

The maintainer explicitly confirmed PhoenixStorybook with Phoenix LiveView/HEEx now, no React migration, and a possible Fablebook switch only once ready and deliberately chosen. No speculative adapter is in scope. The brand authority is `brand/BRAND.md` and `brand/brand.json`; Accrue remains WIP comparison evidence.

## Earlier quality-roadmap decisions (2026-10-24; retained context)

Source: `.planning/research/QUALITY-ROADMAP-2026-10-24.md`. Old provisional milestone/release forecasts below are history; the current scope and actual shipped diff govern the next package release.

Maintainer decisions, 2026-10-24 (in-session, after a research fan-out):
- D-1: the operator surface fails open, but its docs promise fail-closed. Fix it as a bug in 1.2.0: a mount without `authorize_fn` or the explicit unauthenticated acknowledgement becomes a compile error with a fix-it message.
- D-2: txid reuse after a logical restore. Detect it first with a health finding and docs, then fix the trigger key with a regenerate-triggers upgrade note.
- D-3: raise the supported floor to Elixir 1.17 / OTP 27 in a minor release.
- D-4: retire the parked UI-critic loop to a git tag.
- Operating grants: a standing merge grant for agent quality PRs (all required CI green and automated review clean; public API, defaults, scope, and spend still escalate); release when releasable (the maintainer approves `production-hex`); standard agent spend.
- Maintainer action outstanding: move `HEX_API_KEY` to a `production-hex` environment secret.

## Current position after v1.47 (2026-10-29)

v1.47 closed with 5 phases (including gap phase 247.1), 66 plans, and 13/14 requirements. The audit is `tech_debt`, closed as `override_closeout`. It shipped no Hex release: no merge changed the package, and the CI-only `fix(ci):` #100 opened release PR #101, which was closed unmerged once the `exclude-paths` guard landed. REL-01 is deferred-with-trigger: the first natural release PR, likely v1.48's 1.2.0, must reach green CI with no CHANGELOG-dating PR, with its own Unreleased prose (W-3). Carried items to weigh at the v1.48 baseline: Dependabot #92 (needs a `ci(deps):` PR), deps-health #61, CI-02 drift (main wall 486 s, no regression guard), T-247-46/47 accepted-risk entries, and W-1/W-2 (root-file and `deps:` lock-only release-type gaps). Took 6 calendar days (2026-10-24 to 2026-10-29); phase 247 was the long pole at 37 plans.

## Current position after v1.46 (2026-10-11)

The six approved phases delivered the existing operator investigation and
operations refinement scope. The milestone audit reports no unsatisfied
requirements or broken flows; 24/26 integration paths are fully wired, with the
remaining two satisfying their requirements under explicit visual-evidence
limits. Carry forward the baseline-existing History drawer/header overlap,
dense-typography contract drift, and Redaction empty-category copy for explicit
future disposition. Do not start another broad UI pass by default. Re-derive the
adopter, operator, security, and release baseline using Guide §6 before choosing
the next milestone. No successor is selected.

## Approved UI milestone (2026-10-08)

The maintainer supplied concrete feedback about readable hierarchy, consistent
components/tokens/domain copy, conventional controls, responsive behavior and
bounded automated visual review. Read-only research covered current Threadline
main and Scrypath's post-completion fixes, plus Accrue/Mailglass's ongoing work.
The proposal is refinement of existing operator jobs, with source-bound rendered
evidence and no new paid critic loop. See the preflight record for provenance,
candidate defects, evidence limitations, the adapted prompt and next commands.

GitHub main was verified at 9eefb75c2a45cdc93c6b3d3cac8e7850bc61d7d2 (1.0.1
distribution sync). The earlier 1.0.0 baseline below predates that patch and this
UI feedback; retain it as history, not a veto on evaluating the requested work.
Preserve the dirty planning checkout; later implementation starts from current
main with the planning and product context carried over. The maintainer approved
v1.46, the proposed scope and reuse of the completed research. Milestone setup is complete: all 26 requirements
and the six-phase roadmap are approved. At setup, the next command was `$gsd-execute-phase 239`. Phase 238 completed with source-bound evidence; retain the existing implementation worktree and read its handoff. Impeccable init is complete; equal engineer/operator
priority and code-first are settled. v1.45 and Phase 237 remain complete.

## Strategic thesis

The 2026-05-29 claim of "~92–95% done, default hold" measured the **adopter-facing docs and first-hour path**. It never measured whether capture behaves correctly on real table shapes. A re-derived baseline on 2026-09-25 found gaps that matter to any adopter:

- trigger SQL hardcodes the PK column `id` (`trigger_sql.ex:183-409`), so tables keyed any other way silently store `{"id": null}`
- per-table function names collide across Postgres schemas (redaction bypass)
- long table names raise a misleading error
- no property tests
- deferred dependency advisories and no audit gate
- nightly flake runs burn ~4,300 runner-min/month with no signal
- ~100 public functions without `@spec`

These are quality defects, not new scope. Under the guide §5 they justify milestones without adopter signal. New product scope still needs signal.

## Ladder to 1.0.0 (complete; original estimate was 6–9 weeks)

Actual at v1.45 close (2026-10-07, America/New_York): 1.0.0 shipped to Hex.pm; the milestone took five calendar days, with 7 phases, 47 plans, and 116 planned tasks. The milestone audit passed with disclosed review debt and no blockers. This finished the ladder ahead of the prior mid-to-late October estimate.

Re-estimate, 2026-09-30: two rungs remain. v1.42 took about 1 day and v1.43 took 4 days (10 phases). v1.44 and v1.45 carry more product-code work, so we budget about 1–2 weeks each. That puts 1.0.0 around mid-to-late October 2026, and mid-November is now the conservative upper bound.

| Rank | Version | Theme | Release | Status |
|------|---------|-------|---------|--------|
| 1 | v1.42 | Capture Correctness for Real Table Shapes | 0.11.0 | shipped 2026-09-26 |
| 2 | v1.43 | Supply Chain, CI Economy and Repo Hygiene | 0.11.1, 0.11.2 | shipped 2026-09-30 |
| 3 | v1.44 | Behavioral Depth: Properties, Twins, Telemetry | 0.12.0 | shipped 2026-10-02 |
| 4 | v1.45 | 1.0 API Contract | 1.0.0 | shipped; closeout passed 2026-10-07 |

Scope per rung: `.planning/MILESTONE-GUIDE.txt` §7 (canonical; don't duplicate it here).

## Re-derived baseline (2026-10-08)

**Earlier recommendation, before the UI feedback: narrow sustainment; no new milestone cleared the evidence bar.** On `origin/main` at `edb5138f350f7719778b01a9a85fba49391df32f`, required CI and the minimum/current/latest, browser, dependency-audit, and repo-protection checks pass. Hex, `mix.exs`, and CHANGELOG agree on 1.0.0. There are no open PRs. Open issue #76 refers to an earlier scheduled red SHA (`0d6f36f1`); #61 reports no retired or security-advisory packages, only routine update candidates. Keep both on release-train monitoring, not in milestone scope.

The v1.45 closeout audit has no blockers or open high/critical threats. Its remaining API error-contract findings are narrow patch candidates; re-triage each against current `main` before acting. The operator reconnect seed shipped in Phase 178, and its old open status is corrected in the seed record. The export-queue reconnect control remains a possible small UI follow-up, but no operator incident or maintainer feedback supports a milestone. Existing Sigra integration is shipped, and no current adopter issue identifies a new integration gap.

GSD cross-phase audit on 2026-10-08 found 61 items in 22 archived UAT/deferred files (59 deferred items and two optional Phase 104 editorial checks), zero current-milestone items, and zero parse gaps after normalizing the legacy Phase 06 UAT file. The Windows ledger has 59 open entries, all from archived Phases 198–202; `workflow.windows_enforce` is false. The Phase 235 documentation-routing deviation was waived after checking it on `origin/main`, and both Phase 221 advisories were verified resolved there. Keep this historic audit debt visible; it does not create a new milestone candidate.

The local `milestone/v1.44` checkout is not a current implementation base: its `mix.exs` still reports 0.11.2, while `origin/main` is at 1.0.0. Preserve it and its unrelated local edits; if code work becomes justified, start from a clean branch or worktree at current `origin/main`.

Reopen milestone selection when a reproduced adopter blocker, material operator incident, new security advisory/high-severity finding, or sustained measurable CI/correctness regression clears the guide's bar. Until then, maintain the 1.0.0 release train and take patch-sized fixes individually. At the 2026-10-08 pre-feedback baseline, Phase 237 was the final v1.45 phase and no successor had been selected; subsequent maintainer feedback authorized v1.46 (Phases 238–243), now complete. For the next cycle, start `$gsd-new-milestone` only after a new evidence-backed trigger; further operator UI and wider integrations are not default scope. The paid critic remains parked.

Signal-gated long horizon:
- GDPR erasure of captured rows
- per-table retention
- partitioned tables and RLS
- multiple repos
- external pilot (v1.28)
- compliance packs

## Activation rules

- At `/gsd-new-milestone`, re-derive the baseline and recommend the next evidence-backed outcome (guide §6). The 1.0.0 ladder is complete; do not infer a next milestone from the old rung order.
- At each close, mark the rung shipped, re-estimate the 1.0.0 date, and refresh this table and guide §7.
- **Do not** open compliance-pack / legal-hold / immutable-archive milestones without procurement pressure.
- **Do not** open Pow/bearer auth lane or second reference app without explicit demand.
- **Do not** make operator-UI design the next milestone by default; first re-derive the baseline and confirm the maintainer feedback that would justify it.

## History (condensed)

| Range | Theme |
|-------|-------|
| v1.0–v1.29 | Capture, semantics, exploration, integrations, distribution, first-hour parity (Hex 0.6.0) |
| v1.30–v1.34 | Adoption evidence automation, brand review, local Docker admin UI DX |
| v1.35–v1.40 | Brand identity, light mode, operator design system, page-by-page UI polish, quality baseline + storage schema (0.9.0), automated UI critic (parked) |
| v1.41 | Green, Clean, and Honest: real gates, 0.10.0–0.10.2 |
| v1.42 | Capture Correctness for Real Table Shapes: PK-agnostic, collision-free capture (0.11.0) |
| v1.43 | Supply Chain, CI Economy and Repo Hygiene: audit gate, toolchain pin, PII guard, measured CI cuts (0.11.1, 0.11.2) |

Full per-milestone record: `.planning/MILESTONES.md`. The superseded "hold" arc (2026-06-07) is in git history.


## Current position after v1.2.0 Hex publication and post-refresh CI (2026-11-14)

All six phases/36 plan contributions/34 requirements pass independent goal/integration checks and candidate CI; PR #105 is on main. The [archive](milestones/v1.48-ROADMAP.md) and [closeout](milestones/v1.48-CLOSEOUT.md) retain completion-time proof and limits; [lessons](research/2026-11-12-autonomous-run-retrospective.md) record the long-run repairs and metadata dependency. REL-01 is observed. Release PR #106 is merged and v1.2.0 is published to Hex; publish verification, package smoke test, and distribution sync passed. PR #109 merged the partition weights, and three post-refresh main runs passed all jobs with latest in target 3/3 and min 2/3. No new milestone is selected. Wait for scheduled issue #90 on 2026-11-16 07:00 UTC, then re-rank. At the next milestone-scoping step, invite the maintainer's feedback and compare lessons from Accrue, ExifCleaner, and Fablebook without assuming their architectures transfer. Keep v1.48 complete; do not infer another Admin/UI milestone.
