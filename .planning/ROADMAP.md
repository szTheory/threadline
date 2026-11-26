# Roadmap: Threadline

## Milestones

- 🚧 **v1.55 Export lifecycle source/catalog reconciliation** — Phase 267; selected and planned 2026-11-25. Five requirements, one Export job, fresh successor-scope proof.
- ✅ **v1.54 Redaction inspection task craft** — Completed locally 2026-11-22 and archived 2026-11-23; 1 phase, 4 plans, 6 tasks, 5/5 requirements. Audit `tech_debt`, no requirement, integration, or flow blockers; final source review clean. Verification is 9/9 with one presentation-acceptance override. Selected checks and explicit evidence limits are in the [archive audit](milestones/v1.54-MILESTONE-AUDIT.md). The multiple-exclusion parser issue remains in [SEED-009](seeds/SEED-009-redaction-presenter-multiple-exclusions.md).
- ✅ **v1.53 Actor History task craft** — Completed locally 2026-11-20; 2 phases, 2 plans, 3 tasks, 9/9 requirements. [Archive](milestones/v1.53-ROADMAP.md).
- ✅ **v1.52 Task-coherent UI craft: Export lifecycle** — Completed locally 2026-11-19; 2 phases, 2 plans, 5 tasks, 7/7 requirements. [Archive](milestones/v1.52-ROADMAP.md).

Earlier milestones are indexed in [MILESTONES](MILESTONES.md). Full planning history is in [MILESTONE-ARC](MILESTONE-ARC.md).

## Completed phases

<details>
<summary>✅ v1.54 Redaction inspection task craft (Phase 266; completed 2026-11-22, archived 2026-11-23)</summary>

- [x] **Phase 266: Understand and Inspect Redaction Policy** — 4/4 plans complete; verification passed 9/9 with the retained presentation-acceptance override.
- Requirements: RED-01–RED-05 complete at their recorded scope.
- Audit: `tech_debt`, 10/10 integration connections and one connected task flow; no requirement, integration, or flow blockers.
- Limits: partial Nyquist coverage, five descriptorless autonomous prohibition flags, no full mounted/Storybook/root/browser owner, no screenshot, 1440×900, zoom, clipboard, or comprehensive accessibility result, and unknown export-cleanup affected-row count. No additional browser or full-suite run occurred during closeout.

Phase records: [archived Phase 266 plans and verification](milestones/v1.54-phases/266-understand-and-inspect-redaction-policy/266-VERIFICATION.md), [requirements](milestones/v1.54-REQUIREMENTS.md), [audit](milestones/v1.54-MILESTONE-AUDIT.md), and [run ledger](WINDOWS.md). The separate multiple-exclusion parser issue remains unresolved in [SEED-009](seeds/SEED-009-redaction-presenter-multiple-exclusions.md).

</details>

<details>
<summary>✅ v1.53 Actor History task craft (Phases 264–265; completed 2026-11-20)</summary>

Two phases, two plans, three tasks and 9/9 requirements completed locally. The audit records no requirement, integration, or flow blockers and preserves narrow evidence debt and acknowledged backlog seeds. See the [archive](milestones/v1.53-ROADMAP.md) and [audit](milestones/v1.53-MILESTONE-AUDIT.md).

</details>

<details>
<summary>✅ v1.52 Task-coherent UI craft: Export lifecycle (Phases 262–263; completed 2026-11-19)</summary>

- [x] **Phase 262: Understand Export Outcomes Across the Catalog** — 1/1 plan; verification passed.
- [x] **Phase 263: Complete the Export Task and Return to Search** — 1/1 plan; verification passed.

The audit found 7/7 requirements, 8/8 expected connections and the complete export task flow. See the [archived audit](milestones/v1.52-MILESTONE-AUDIT.md), [roadmap](milestones/v1.52-ROADMAP.md), and [requirements](milestones/v1.52-REQUIREMENTS.md).

</details>

## Overview

v1.55 makes Export readiness and denial meaning consistent across the production status presentation, two focused PhoenixStorybook entries, and the canonical journey inventory. The five [requirements](REQUIREMENTS.md) form one complete Export task, so coarse granularity produces one phase. The [selection research](research/2026-11-25-next-milestone-selection.md) supplies the current-source baseline; archived v1.52–v1.54 verdicts remain historical. Actor History and Redaction source/catalog gaps remain carried forward in [MILESTONE-ARC](MILESTONE-ARC.md).

## Phases

- [x] **Phase 267: Reconcile Export Outcomes and Catalog** — Make ready, unavailable, and denied meanings clear in production and inspectable through source-linked component and flow stories. (completed 2026-11-25)

## Phase Details

### Phase 267: Reconcile Export Outcomes and Catalog

**Goal**: Operators can understand whether an export can be downloaded, and maintainers can inspect the same outcome meaning through a faithful, traceable catalog backed by current-source proof.
**Depends on**: Existing Export production renderers and fixtures; no unfinished predecessor phase. Phase 266 is the latest completed phase and remains archived.
**Requirements**: EXP-05, STORY-04, STORY-05, TRACE-02, VERIFY-02
**Success Criteria** (what must be TRUE):

1. An operator can distinguish ready, unavailable, and denied Export outcomes in the production status presentation and identify whether download is permitted. (EXP-05)
2. A maintainer can inspect Export job history in its own PhoenixStorybook component story, with meaningful outcome variations rendered through current production components and deterministic fixtures. (STORY-04)
3. A maintainer can inspect the Export status task in its own PhoenixStorybook flow story, read its static-preview limits, and distinguish the example from working navigation or download behavior. (STORY-05)
4. A maintainer can find both stories through the existing Storybook indexes and trace each through the canonical journey inventory to its job, route, state, fixture, production source, and proof owner. (TRACE-02)
5. A maintainer gets a failing current-source catalog check if either planned story is absent, including when its inventory row is also omitted, and a rendering check establishes that both present stories use current production sources. (VERIFY-02)

**Plans**: 1/1 plans complete

Plans:
- [x] 267-01-PLAN.md — Reconcile Export outcomes, restore the native component and flow catalog, and prove current source plus independent story omission detection.
**UI hint**: yes

**Delivery and proof boundaries**:

- Reconcile only the readiness and denial presentation needed by the existing Export job. Restore the planned `export_job_history` component story and `operator_export_status` flow story using current production renderers and fixtures. Apply the approved brand, component conventions, and first-time operator language review across the affected component and task.
- Keep native story metadata, fixture provenance, and operational caveats outside `.threadline-ui`. Register both entries in the existing indexes and [canonical journey inventory](../examples/threadline_phoenix/e2e/support/operator-journey-inventory.json); keep actual route authorization authoritative and distinguish the operator from `ActorRef`.
- Use the existing [story rendering owner](../examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs) and strengthen the existing [source/catalog owner](../examples/threadline_phoenix/e2e/support/operator-route-evidence.test.ts) with the explicit planned Export story set. Its expected set must not be derived solely from present files or inventory rows, and its omission control must detect both story-only and story-plus-inventory removal. Test inputs stay independent of `.planning/` at runtime.
- Run cheap source/fixture/reference checks and formatting first, then fresh affected checks in those owners. Use the existing [mounted Export owner](../test/threadline/operator_surface/live/export_status_live_test.exs) for affected production-visible changes when needed. Static rendering proves composition; mounted checks prove only their asserted live behavior. Keep source identity and proof limits explicit; no broad-suite pass, historical verifier freshness, or retroactive Phase 262/263 verification is implied.
- Preserve all existing safety stops and consumed run windows. Database work uses the task-owned port 5433 only; task-scoped Storybook restarts on port 4100 remain authorized when required. Follow the [research and delivery policy](conventions/research-verification-and-efficiency.md) and [operator curation convention](conventions/operator-language-and-journey-curation.md).
- Keep export generation, persistence, authorization policy, routes, protected downloads, public APIs, broad shared styling, dependencies, and Actor History/Redaction implementation outside this slice. Preserve `backup/ui-stash-20261125`; no wholesale restoration, push, deletion, package release, tag, or publication is included.

## Progress

| Phase | Plans Complete | Status | Completed |
|-------|----------------|--------|-----------|
| 267. Reconcile Export Outcomes and Catalog | 1/1 | Complete    | 2026-11-25 |

**Coverage:** 5/5 v1.55 requirements mapped exactly once to Phase 267; all five are complete with passed goal verification. The source-only visual review records unmeasured browser follow-ups outside the phase acceptance contract.

**Next:** Complete the v1.55 milestone audit and the requested live PhoenixStorybook design-feedback handoff, then update the rolling arc before selecting another milestone.
