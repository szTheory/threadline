---
gsd_state_version: "1.0"
milestone: v1.49
status: Awaiting next milestone
stopped_at: Phase 256 complete — milestone closeout in progress
last_updated: "2026-11-16T15:40:25.798Z"
last_activity: 2026-11-16
last_activity_desc: Milestone v1.49 completed and archived
state_head: 42897df775e7403bea8f9c90b8c17985c408714e
progress:
  total_phases: 3
  completed_phases: 3
  total_plans: 4
  completed_plans: 4
milestone_name: Storybook-led Core Investigation UI
current_phase: 256
current_phase_name: Review the Mounted Investigation Journey
---

# Project State: Threadline

## Project reference

See [PROJECT](PROJECT.md), updated 2026-11-16 after v1.49 closeout and v1.50 selection. Core value remains durable row-change capture linked to actor/intent/context through host-owned triggers.

## Current position

Phase: Milestone v1.49 complete
Plan: —
Status: Awaiting next milestone
Last activity: 2026-11-16 — Milestone v1.49 completed and archived

## Retained lessons and boundaries

The requested [run retrospective](research/2026-11-12-autonomous-run-retrospective.md) and [living retrospective](RETROSPECTIVE.md) retain real failures, applied process improvements and measured limits. No global runtime/token/CI speedup is claimed. All owned apps/isolated PostgreSQL are stopped; raw proof/data/cache and the unrelated maintainer tool-version edit are preserved.

The approved repair and first natural release handoff are complete. REL-01 is observed: #106 carried its own Unreleased prose, the release pin-sync ran, and required CI passed on the final release head. #106 is merged and v1.2.0 is published on Hex. Release run [43558647534](https://github.com/szTheory/threadline/actions/runs/43558647534) completed successfully, including the Hex version check, published-package smoke test, and post-publish distribution sync. PR #109 merged the refreshed min/latest partition weights as `c5df4c81`; evidence-only PR #110 merged as `fcb52013`; release distribution-sync PR #111 merged as `7ebb3149`. Three post-refresh main CI runs (#398–#400) passed all 17 jobs. Latest ratios were 1.05, 1.07, and 1.06 (target <=1.15 in 3/3 runs); min ratios were 1.18, 1.14, and 1.14 (target met in 2/3, maximum 1.18). Leave weights unchanged and observe natural CI. Flake Detection run [#136](https://github.com/szTheory/threadline/actions/runs/43662418898) passed nine full iterations on `fcb52013`; each reported 3,469 tests with zero failures (three excluded) and closed issue #90. The subsequent current-main SHA `7ebb3149` differs only by the one-line release distribution-doc sync; all 22 applicable main checks passed there, including [required CI run 43662616629](https://github.com/szTheory/threadline/actions/runs/43662616629) (eight release-only jobs skipped). The required flake signal is complete; no wait for the former scheduled run remains. Full release evidence and limits are in [REL-01](milestones/v1.47-phases/247.1-close-gap-rel-01-rel-02-releasable-type-guard-and-release-pr/247.1-REL01-EVIDENCE.md). No full-root/default-browser/localrealzoom/native-clipboard/foreground window is renewed. Existing non-authoritative descriptor/edge and inherited design/sampling observations remain disclosed in the archive.

## Open-artifact audit

Current open items: 0. v1.49 acknowledges three Phase 256 carry-forwards with the maintainer's approval; 78 acknowledgments from earlier closes remain carried forward. The audit writer confirms 81 acknowledged entries total. No item is claimed fixed by acknowledgment. The milestone audit is `tech_debt` with no unsatisfied requirements or broken flows. REL-01 is observed in its evidence file rather than hidden in this count.

## Deferred Items

Items acknowledged and deferred at milestone close, most recent first:

| Category | Item | Status | Deferred At | Milestone |
| --- | --- | --- | --- | --- |
| deferred_items | Phase 256: Home health badge count unit is unclear; clarify when Home is next in scope. | acknowledged | 2026-11-16 | v1.49 |
| deferred_items | Phase 256: matched Transaction image omits lower fields of its second change card; add scrolled evidence if a later claim needs it. | acknowledged | 2026-11-16 | v1.49 |
| deferred_items | Phase 256: app shutdown logged a CleanupTask connection ownership timeout; no data loss was demonstrated. Reproduce only if later evidence warrants it. | acknowledged | 2026-11-16 | v1.49 |

## Next actor

The maintainer expects a long UI program across several or many milestones, systematically connecting Storybook to supported screens/states, JTBD, domain language and user flows. v1.49 is archived: seven requirements and three phases complete, no broken flows, with two visual/evidence warnings and three approved carry-forwards. The maintainer reviewed the Storybook output and supplied screenshots; the bounded overlay/preview quick cleanup is complete. v1.50 is selected to establish trustworthy served preview/brand rendering and add the missing Coverage-readiness job if its production renderer can be reused faithfully. Exports and Retention already have stories. Keep route, authorization, database, refresh and focus behavior under mounted owners. At each UI milestone close, collect maintainer feedback, do bounded `$gsd-quick` cleanup, then continue to another UI milestone. Persistence/connection safety remains later unless a bounded preflight proves a material restore or PgBouncer cleanup failure; any restore-key migration that breaks the additive-only 1.x storage contract must be a deliberate 2.0 change. Accrue feedback and SEED-008 inform the UI method; v1.48 remains complete and closed. See the live multi-milestone horizon and v1.50 recommendation in [MILESTONE-ARC](MILESTONE-ARC.md). The next actor is GSD orchestration to complete v1.50 requirements and phase planning; no user response is currently needed.

## Performance Metrics

| Plan | Duration | Tasks | Files |
|------|----------|-------|-------|
| Phase 255 P01 | 74min | 2 tasks | 7 files |
| Phase 256 P01 | 77min | 2 tasks | 6 files |
| Phase 256 P02 | 83min | 3 tasks | 14 files |

## Quick Tasks

### Quick Tasks Completed

| # | Description | Date | Commit | Status | Directory |
|---|-------------|------|--------|--------|-----------|
| 261115-v4g | Fix Storybook preview layout and isolate overlays | 2026-11-16 | 5545da49 | Complete | [261115-v4g-fix-storybook-preview-layout-and-isolate](./quick/261115-v4g-fix-storybook-preview-layout-and-isolate/) |

## Decisions

- [Phase 255]: Keep the Acme #4521 excerpt static and source-linked; omit generated IDs, private data and runtime behavior claims.
- [Phase 255]: Scope the tablet grid correction to the Storybook preview wrapper and preserve the live application shell grid.
- [Phase 255]: Use numeric test partition 255 for nested precommit because the Incident Replay safety guard permits only the base test name or numeric suffixes.
- [Phase 256]: Keep the Transaction correction scoped to correlation hierarchy and its exact metadata value; leave shared tokens and unrelated screens unchanged.
- [Phase 256]: Compare stable app/database identity across the required restart while preserving each capture half's actual process, source and listener custody.
- [Phase 256]: Keep matched visual evidence and agent review limits explicit; the visual-review carry items are recorded in [deferred-items.md](phases/256-review-the-mounted-investigation-journey/deferred-items.md).

## Session

**Last session:** 2026-11-16T15:40:25Z
**Stopped at:** v1.49 archived; v1.50 selected for requirements and phase planning
**Resume file:** None

## Operator Next Steps

- Continue v1.50 setup: write scoped requirements and phased roadmap; keep v1.48 closed
