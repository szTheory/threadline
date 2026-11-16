---
gsd_state_version: "1.0"
milestone: v1.49
current_phase: 256
current_phase_name: Review the Mounted Investigation Journey
status: completed
stopped_at: Phase 256 verified; v1.49 maintainer review handoff
last_updated: "2026-11-16T04:15:53.986Z"
last_activity: 2026-11-15
last_activity_desc: Quick task 261115-v4g committed; source and static checks complete, browser verification remains human_needed
state_head: db6b2896d10735b38e3955107550400edb5ed7eb
progress:
  total_phases: 3
  completed_phases: 3
  total_plans: 4
  completed_plans: 4
  percent: 100
milestone_name: Storybook-led Core Investigation UI
---

# Project State: Threadline

## Project reference

See [PROJECT](PROJECT.md), updated 2026-11-15 after the v1.2.0 Hex publication and v1.49 milestone selection. Core value remains durable row-change capture linked to actor/intent/context through host-owned triggers.

## Current position

Phase: 256 (Review the Mounted Investigation Journey) — VERIFIED
Plan: 2 of 2 complete
Status: Phase complete; v1.49 maintainer review ready
Last activity: 2026-11-15 — Quick task 261115-v4g committed Storybook layout and overlay fixes; visual verification is partial


## Retained lessons and boundaries

The requested [run retrospective](research/2026-11-12-autonomous-run-retrospective.md) and [living retrospective](RETROSPECTIVE.md) retain real failures, applied process improvements and measured limits. No global runtime/token/CI speedup is claimed. All owned apps/isolated PostgreSQL are stopped; raw proof/data/cache and the unrelated maintainer tool-version edit are preserved.

The approved repair and first natural release handoff are complete. REL-01 is observed: #106 carried its own Unreleased prose, the release pin-sync ran, and required CI passed on the final release head. #106 is merged and v1.2.0 is published on Hex. Release run [43558647534](https://github.com/szTheory/threadline/actions/runs/43558647534) completed successfully, including the Hex version check, published-package smoke test, and post-publish distribution sync. PR #109 merged the refreshed min/latest partition weights as `c5df4c81`; evidence-only PR #110 merged as `fcb52013`; release distribution-sync PR #111 merged as `7ebb3149`. Three post-refresh main CI runs (#398–#400) passed all 17 jobs. Latest ratios were 1.05, 1.07, and 1.06 (target <=1.15 in 3/3 runs); min ratios were 1.18, 1.14, and 1.14 (target met in 2/3, maximum 1.18). Leave weights unchanged and observe natural CI. Flake Detection run [#136](https://github.com/szTheory/threadline/actions/runs/43662418898) passed nine full iterations on `fcb52013`; each reported 3,469 tests with zero failures (three excluded) and closed issue #90. The subsequent current-main SHA `7ebb3149` differs only by the one-line release distribution-doc sync; all 22 applicable main checks passed there, including [required CI run 43662616629](https://github.com/szTheory/threadline/actions/runs/43662616629) (eight release-only jobs skipped). The required flake signal is complete; no wait for the former scheduled run remains. Full release evidence and limits are in [REL-01](milestones/v1.47-phases/247.1-close-gap-rel-01-rel-02-releasable-type-guard-and-release-pr/247.1-REL01-EVIDENCE.md). No full-root/default-browser/localrealzoom/native-clipboard/foreground window is renewed. Existing non-authoritative descriptor/edge and inherited design/sampling observations remain disclosed in the archive.

## Open-artifact audit

Current open items: 0. New acknowledgments/overrides: 0. The scanner retains 78 prior historical acknowledgments across earlier work; none is newly accepted or claimed fixed here. REL-01 is observed in its evidence file rather than hidden in this count.

## Next actor

The maintainer expects a long UI program across several or many milestones, systematically connecting Storybook to supported screens/states, JTBD, domain language and user flows. v1.49 is the approved Storybook-led core Acme #4521 investigation slice, not a completion attempt: reuse its existing fixture and mounted journey, add only faithful static stories that avoid duplicate screens, and minimize behavior churn. At every UI milestone close, collect maintainer feedback, do bounded `$gsd-quick` cleanup tasks, then continue to another UI milestone. Persistence/connection safety remains later unless a bounded preflight proves a material restore or PgBouncer cleanup failure; any restore-key migration that breaks the additive-only 1.x storage contract must be a deliberate 2.0 change. Accrue feedback and SEED-008 inform the UI method; v1.48 remains complete and closed. See the approved phase scope, multi-milestone UI horizon and setup reconciliation in [MILESTONE-ARC](MILESTONE-ARC.md). Phase 256 passed goal verification (13/13); the next actor is the maintainer for v1.49 UI review and feedback. After feedback, take bounded `$gsd-quick` cleanup tasks, then scope the next UI milestone. Do not close v1.49 or select a successor before that review.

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
| 261115-v4g | Fix Storybook preview layout and isolate overlays | 2026-11-15 | db6b2896 | Needs Review | [261115-v4g-fix-storybook-preview-layout-and-isolate](./quick/261115-v4g-fix-storybook-preview-layout-and-isolate/) |

## Decisions

- [Phase 255]: Keep the Acme #4521 excerpt static and source-linked; omit generated IDs, private data and runtime behavior claims.
- [Phase 255]: Scope the tablet grid correction to the Storybook preview wrapper and preserve the live application shell grid.
- [Phase 255]: Use numeric test partition 255 for nested precommit because the Incident Replay safety guard permits only the base test name or numeric suffixes.
- [Phase 256]: Keep the Transaction correction scoped to correlation hierarchy and its exact metadata value; leave shared tokens and unrelated screens unchanged.
- [Phase 256]: Compare stable app/database identity across the required restart while preserving each capture half's actual process, source and listener custody.
- [Phase 256]: Keep matched visual evidence and agent review limits explicit; the visual-review carry items are recorded in [deferred-items.md](phases/256-review-the-mounted-investigation-journey/deferred-items.md).

## Session

**Last session:** 2026-11-16T03:03:59Z
**Stopped at:** Phase 256 verified — awaiting v1.49 maintainer review
**Resume file:** None
