# Roadmap: Threadline

## Milestones

- 🚧 **v1.56 Redaction inspection correctness** — Phase 269. Scoped and ready to plan.
- ✅ **v1.55 Export lifecycle reconciliation and scoped-access safety** — Completed and archived locally 2026-12-05. [Archive](milestones/v1.55-ROADMAP.md).
- ✅ **v1.54 Redaction inspection task craft** — Completed locally 2026-11-22 and archived 2026-11-23; 1 phase, 4 plans, 6 tasks, 5/5 requirements. Audit `tech_debt`, no requirement, integration, or flow blockers; final source review clean. Verification is 9/9 with one presentation-acceptance override. Selected checks and explicit evidence limits are in the [archive audit](milestones/v1.54-MILESTONE-AUDIT.md). The multiple-exclusion parser issue remains in [SEED-009](seeds/SEED-009-redaction-presenter-multiple-exclusions.md).
- ✅ **v1.53 Actor History task craft** — Completed locally 2026-11-20; 2 phases, 2 plans, 3 tasks, 9/9 requirements. [Archive](milestones/v1.53-ROADMAP.md).
- ✅ **v1.52 Task-coherent UI craft: Export lifecycle** — Completed locally 2026-11-19; 2 phases, 2 plans, 5 tasks, 7/7 requirements. [Archive](milestones/v1.52-ROADMAP.md).

Earlier milestones are indexed in [MILESTONES](MILESTONES.md). Full planning history is in [MILESTONE-ARC](MILESTONE-ARC.md).

## Overview

Redaction inspection currently reports a generated definition as unreadable when two configured fields are excluded. v1.56 corrects that comparison and preserves distinct outcomes for real drift and definitions that cannot be inspected. The [reproduction](phases/269-redaction-inspection-correctness/269-CONTEXT.md) and [requirements](REQUIREMENTS.md) define the scope.

## Phases

- [ ] **Phase 269: Redaction inspection correctness** — Recognize matching generated definitions with multiple excluded fields and keep drift and unreadable results distinct.

## Phase Details

### Phase 269: Redaction inspection correctness

**Goal**: Operators can trust the comparison between configured Redaction rules and installed trigger definitions when the policy excludes multiple fields.
**Depends on**: Existing Redaction presenter and trigger generator.
**Requirements**: RED-INSPECT-01, RED-INSPECT-02, RED-INSPECT-03
**Success Criteria** (what must be TRUE):

1. Inspection reports a match and returns the complete exclusion set for supported generated definitions with zero, one, or multiple exclusions, including valid forms with or without `store_changed_from`.
2. Inspection reports drift when the configured and deployed field rules differ. Ambiguous, malformed, or unsupported definitions remain unreadable.
3. Maintainers can run the generated-trigger regression against the existing presenter tests without a database. The tests cover matches, real drift, and unreadable input.

**Plans**: TBD

## Progress

| Phase | Plans Complete | Status | Completed |
| --- | --- | --- | --- |
| 269. Redaction inspection correctness | 0/0 | Ready to plan | — |

## Completed phases

<details>
<summary>✅ v1.55 Export lifecycle reconciliation and scoped-access safety (Phases 267–268; archived 2026-12-05)</summary>

Export availability and denial are documented in the production-rendered catalog. Scoped sessions fail closed for background job history and downloads. All six requirements and both phases passed verification. See the [archive](milestones/v1.55-ROADMAP.md) and [audit](milestones/v1.55-MILESTONE-AUDIT.md).

</details>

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
