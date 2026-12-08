# Roadmap: Threadline

## Milestones

- 🚧 **v1.57 Evidence review** — Phase 270 is in autonomous execution with three sequential plans; local closeout and live Storybook review remain ahead.
- ✅ **v1.56 Redaction inspection correctness** — Completed locally 2026-12-05; 1 phase, 1 plan, 2 tasks, 3/3 requirements. Audit passed. The local planning tag is not a package release. [Archive](milestones/v1.56-ROADMAP.md).
- ✅ **v1.55 Export lifecycle reconciliation and scoped-access safety** — Completed and archived locally 2026-12-05. [Archive](milestones/v1.55-ROADMAP.md).
- ✅ **v1.54 Redaction inspection task craft** — Completed locally 2026-11-22 and archived 2026-11-23; its separate multiple-exclusion parser issue was corrected in v1.56. [Archive](milestones/v1.54-ROADMAP.md).

Earlier milestones are indexed in [MILESTONES](MILESTONES.md). Full planning history and ranked candidates are in [MILESTONE-ARC](MILESTONE-ARC.md).

## v1.57 — Evidence review

**Goal:** Give a host-authorized admin a clear, accurate path to review one recorded Evidence snapshot and its proof history, then return to the same subject and exact reference.

This milestone is one complete task slice over the existing Evidence route. The first-time flow starts with Retention's generic `retention_run` handoff and selects Offboarded Co on Evidence; repeat review starts from the selected-reference URL. Keep Retention and Evidence as separate jobs in the [canonical journey inventory](../examples/threadline_phoenix/e2e/support/operator-journey-inventory.json). The [approved requirements](REQUIREMENTS.md), [selection note](research/2026-12-07-evidence-review-milestone-selection.md), and [assessment](threads/2026-12-07-milestone-next-step-v1.57-assessment.md) define the scope.

## Phases

- [ ] **Phase 270: Review one Evidence snapshot and its proof history** - Complete the first-time and repeat review paths with truthful production-rendered catalog states and exact-reference return behavior.

## Phase Details

### Phase 270: Review one Evidence snapshot and its proof history
**Goal**: A host-authorized admin can select the Offboarded Co retention-run snapshot, understand its recorded claim, review proof history, and return to latest for that same subject and exact reference through a keyboard-operable, readable interface.
**Depends on**: Nothing
**Requirements**: EVID-01, EVID-02, EVID-03, EVID-04, EVID-05, EVID-06
**Success Criteria** (what must be TRUE):
  1. A host-authorized admin can follow Retention's **Review evidence** handoff, recognize the selected Retention run subject, and choose the specific Offboarded Co record from Evidence's latest view.
  2. The selected record shows its subject, exact reference, recorded time, status, verdict, and only existing summary/provenance fields; the copy explains that **Proven** describes the recorded snapshot without independently establishing purge completion, capture completeness, or absence of other activity.
  3. The admin can open proof history for that subject and exact reference, return to latest for the same subject and exact reference, and repeat the review from its selected-reference URL under the existing host authorization and query behavior.
  4. PhoenixStorybook offers production-rendered populated, no-match, read-failure, and host-capability-disabled Evidence examples and distinct first-time/repeat walkthroughs linked from the canonical inventory. The mounted route preserves distinct outcomes and its real Retry control; static examples omit Retry and simulate no route authorization, reads, or successful recovery.
  5. The Evidence review task is keyboard-operable with visible focus, and long references reflow at a 320 CSS-pixel viewport in both supported color themes.
**Plans**: 3 sequential plans
**UI hint**: yes

**Phase-level approach and proof boundaries:** Reuse the existing Phoenix LiveView/HEEx production presentation and shared components, approved brand, and canonical journey inventory. Apply the first-time operator and Impeccable review to the whole task and affected components; keep ordinary deterministic fixtures separate from stress data. Begin with inexpensive inventory/source/story ownership contracts and formatting/data consistency checks, then focused Storybook/render and mounted Evidence/auth owners. Reserve longer browser work for bounded changed-navigation, keyboard/visible-focus, long-reference reflow, and light/dark checks. Storybook and inventory establish catalog/render composition; mounted LiveView owners establish real authorization, query behavior, and navigation. Browser receipts support only their observed interactions and layouts. Preserve the existing real Retry affordance without claiming successful recovery, and keep authentication denial as a host route result. Mark the absent loading state not applicable. Three dependent plans deliver route/presentation, catalog/inventory, and one bounded browser proof.

**Scope and operating limits:** Preserve summary-only disclosure, current storage/schema/public API/route keys, roles, support scope, access policy, and Retention policy behavior. Do not expose arbitrary detail, provenance extras, actor IDs, or new retention counts. No dependency upgrades, release-train work, broad catalog expansion, or unrelated backlog is included. Preserve the shared PostgreSQL port-5432 stop, task-owned preview/database protections, and consumed run limits in [STATE](STATE.md); this roadmap renews none of them. The roadmap, phase context, UI contract, research, and three-plan sequence are approved; implementation proceeds within those boundaries.

## Progress

| Phase | Plans Complete | Status | Completed |
| --- | --- | --- | --- |
| 270. Review one Evidence snapshot and its proof history | 0/3 | In progress | - |

**Coverage:** 6/6 v1 requirements mapped exactly once to Phase 270; no orphans. Phase numbering continues after completed Phase 269; the initializer's stale v1.51 projection is not authoritative.

## Completed milestones

<details>
<summary>✅ v1.56 Redaction inspection correctness (Phase 269; completed 2026-12-05)</summary>

- [x] Requirements RED-INSPECT-01–03 complete; phase verification passed 4/4 must-haves.
- Generated inspection recognizes the emitted outer UPDATE boundary, compares complete exclusion lists, and preserves drift and unreadable outcomes.
- The focused presenter owner passed 22 tests; formatting, Nyquist, security, integration, and milestone audit checks passed.
- Full-suite, PostgreSQL, app, browser, hosted-CI, and production results are not claimed.

See the [roadmap archive](milestones/v1.56-ROADMAP.md), [requirements](milestones/v1.56-REQUIREMENTS.md), [audit](milestones/v1.56-MILESTONE-AUDIT.md), and [phase records](milestones/v1.56-phases/).

</details>

<details>
<summary>✅ v1.55 Export lifecycle reconciliation and scoped-access safety (Phases 267–268; archived 2026-12-05)</summary>

Export availability and denial are documented in the production-rendered catalog. Scoped sessions fail closed for background job history and downloads. See the [archive](milestones/v1.55-ROADMAP.md) and [audit](milestones/v1.55-MILESTONE-AUDIT.md).

</details>

<details>
<summary>✅ v1.54 Redaction inspection task craft (Phase 266; archived 2026-11-23)</summary>

The audit retains its original `tech_debt` result, bounded verification, and explicit limits. Its separate multiple-exclusion parser issue was corrected and closed in v1.56. See the [archive](milestones/v1.54-ROADMAP.md), [audit](milestones/v1.54-MILESTONE-AUDIT.md), and [SEED-009](seeds/SEED-009-redaction-presenter-multiple-exclusions.md).

</details>
