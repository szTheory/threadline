# Roadmap: Threadline

## Milestones

- [ ] **v1.54 Redaction inspection task craft** — Approved bounded inspection job at `/audit/policy/redaction`; Plan 266-01 is complete and Plans 266-02/03 remain. No package release, tag, push, or publication.
- [x] **v1.53 Actor History task craft** — Completed locally 2026-11-20; 2 phases, 2 plans, 3 tasks, 9/9 requirements. Audit `tech_debt`; no requirement, integration, or flow blockers. Two backlog seeds were acknowledged for carry-forward. No tag, package release, push, or publication. See [requirements](milestones/v1.53-REQUIREMENTS.md), [audit](milestones/v1.53-MILESTONE-AUDIT.md), and [roadmap](milestones/v1.53-ROADMAP.md).
- [x] **v1.52 Task-coherent UI craft: Export lifecycle** — Completed 2026-11-19; 2 phases, 2 plans, 5 tasks, 7/7 requirements. Audit `tech_debt`, with no requirement, integration, or flow blockers. Local planning milestone; no package release. [Roadmap](milestones/v1.52-ROADMAP.md), [requirements](milestones/v1.52-REQUIREMENTS.md), [audit](milestones/v1.52-MILESTONE-AUDIT.md).
- [x] **v1.51 PhoenixStorybook Catalog Structure and Granularity** — Archived 2026-11-19; 3 phases, 22 plans, 32 tasks, 8/8 requirements. Audit `tech_debt`; closeout `verified_closeout`. [Roadmap](milestones/v1.51-ROADMAP.md), [requirements](milestones/v1.51-REQUIREMENTS.md), [audit](milestones/v1.51-MILESTONE-AUDIT.md).
- [x] **v1.50 Storybook Brand Foundation and Coverage Readiness** — Archived 2026-11-17; 2 phases, 5 plans, 6/6 requirements. Six Phase 258 verifier annotations remain preserved. [Archive](milestones/v1.50-ROADMAP.md), [audit](milestones/v1.50-MILESTONE-AUDIT.md).
- [x] **v1.49 Storybook-led Core Investigation UI** — Completed 2026-11-16; 3 phases, 7/7 requirements. [Roadmap](milestones/v1.49-ROADMAP.md), [audit](milestones/v1.49-MILESTONE-AUDIT.md).
- [x] **v1.48 Threadline Admin: brand and complete journeys** — Completed and closed; 6 phases, 34/34 requirements. [Roadmap](milestones/v1.48-ROADMAP.md), [closeout](milestones/v1.48-CLOSEOUT.md).

Earlier milestones are indexed in [MILESTONES](MILESTONES.md).

## v1.54 — Redaction inspection task craft

## Overview

Help an operator compare configured redaction policy with currently deployed database behavior at the existing `/audit/policy/redaction` route, understand the inspection result and its limits, and distinguish configured zero-count categories from unavailable or invalid outcomes. Current production copy already distinguishes empty categories; review its task clarity before changing labels. This is a catalog and direct-proof gap, not an established policy defect, data leak, or compliance gap.

All five [requirements](REQUIREMENTS.md) form one complete read-only operator task, so one phase delivers the production presentation, faithful native screen/state and flow stories, and affected mounted proof together. The [canonical operator journey inventory](../examples/threadline_phoenix/e2e/support/operator-journey-inventory.json) remains the sole route/job/actor/state/fixture/source/proof ledger. Use the accepted [scoping synthesis](research/2026-11-20-next-milestone-scoping.md); this is one increment in the continuing UI program.

## Phases

- [ ] **Phase 266: Understand and Inspect Redaction Policy** — Make configured-versus-deployed results and their limits clear across the production screen, native Storybook states and task guide, with direct mounted state and affected-job accessibility proof.

## Phase Details

### Phase 266: Understand and Inspect Redaction Policy

**Goal:** Operators can complete the existing Redaction inspection task, understand what the result establishes, and distinguish zero-count, absent, unreadable, and invalid outcomes. Maintainers can inspect the same production presentation in traceable, read-only PhoenixStorybook screen/state and flow stories.

**Depends on:** Phase 265 (completed v1.53); established catalog structure from Phase 261. The separate Plug and LiveView dependency patch is complete and its named audit reports no blocking findings; the example-only idna finding remains nonblocking. This release-train work does not expand the phase.

**Requirements:** RED-01, RED-02, RED-03, RED-04, RED-05.

**Success Criteria** (what must be TRUE):

1. On the mounted Redaction screen, an operator can understand the configured-versus-deployed result, configured zero-count categories and their exact explanations, and the limits of the inspection. The presentation makes clear that it does not establish historical-row scrubbing or downstream-export outcomes; existing labels change only when task review identifies concrete ambiguity.
2. A maintainer can browse a native Redaction screen/state story rendered by the production presentation with ordinary deterministic policy data and separately named meaningful outcomes. Ordinary fixtures are distinct from sensitive-value canaries and stress data.
3. A maintainer can follow a native Redaction user-flow guide connected to the existing canonical route/job/fixture/proof inventory. Storybook purpose, provenance and limitations remain outside `.threadline-ui`, and the static examples are explicitly read-only.
4. The mounted job retains its existing admin authorization, no-policy, unreadable-deployment, invalid-schema and no-leak outcomes, while direct assertions establish configured-schema zero-count headings and exact explanatory copy. Real routing, data reads, refresh and focus claims remain with mounted owners.
5. An operator can read and complete the affected inspection task using the keyboard and at supported narrow and wide widths in light and dark themes, with visible focus, understandable non-color status cues, accessible controls and approved brand hierarchy. Review covers the affected production components and complete screen/task without making whole-catalog or universal accessibility claims.

**Plans:**
- [x] 266-01-PLAN.md
- [x] 266-02-PLAN.md
- [x] 266-03-PLAN.md

- **Wave 1:** [266-01 — ordinary production screen and mounted zero-count proof](phases/266-understand-and-inspect-redaction-policy/266-01-PLAN.md)
- **Wave 2** *(blocked on Wave 1)*: [266-02 — distinct Redaction outcome stories](phases/266-understand-and-inspect-redaction-policy/266-02-PLAN.md)
- **Wave 3** *(blocked on Wave 2)*: [266-03 — canonical task flow and affected-job review](phases/266-understand-and-inspect-redaction-policy/266-03-PLAN.md)

**Cross-cutting constraints:**

- Reuse the production presentation and canonical journey inventory; static stories remain read-only and fixture-backed.
- Keep ordinary examples separate from sensitive canaries/stress data; retain mounted authorization, error-state and no-leak proof.
- Target only the isolated database on port 5433; preserve consumed run limits and the live Storybook closeout boundary.

**UI hint:** yes

**Delivery and evidence boundary:** Read the approved `brand/` sources and apply Impeccable judgment before visual edits. Start with `lib/threadline/operator_surface/live/policy_redaction_live.ex`, its mounted owner at `test/threadline/operator_surface/live/policy_redaction_live_test.exs`, the existing route-state journey and canonical inventory. Reuse or minimally extract production rendering; do not duplicate a screen or simulate live behavior in static stories. Use PhoenixStorybook's native levels and normal documentation presentation. Preserve the existing state distinctions and no-leak proof; fixture canaries establish non-disclosure, not ordinary task comprehension.

## Verification and Scope Rules

- Use cheap affected source/fixture/inventory parsing, formatting and exact test selection before longer checks. Reuse the existing mounted Redaction, route-state, story and accessibility owners at the boundary each can observe; no new recurring CI lane or dependency is justified by this roadmap.
- Bind changed-slice visual evidence to current source/rendered assets, story or route, fixture/state, theme, viewport and zoom. Separate copy/design judgment, static rendering, mounted behavior and accessibility evidence. Use the approved 390×844 and 1440×900 viewports; avoid a full-catalog screenshot sweep.
- Keep the authoritative checkout's Storybook on port 4100 and isolated task database on port 5433. Do not duplicate or stop the active preview, use shared PostgreSQL port 5432, or renew consumed full-root/default-browser/local-real-zoom/native-clipboard/foreground/no-retry windows. If changed embedded CSS requires a preview restart, coordinate one bounded restart and verify the served source before handoff.
- The separate Plug and Phoenix LiveView lock patch is complete on the release train. Its named dependency audit reports no blocking findings; the example-only idna finding remains nonblocking under the Elixir 1.15 floor. Keep this work outside v1.54.
- Exclude policy semantics/SQL, capture behavior, public API/route changes, historical scrubbing, downstream-export/compliance claims, broad Acme/Globex renames, React/Fablebook, speculative adapters, parallel registries, broad catalog work and dependency/advisory work.
- Autonomous authorization covers this selected milestone's ordinary discussion, planning, implementation, focused tests, reviews, fixes and local closeout within existing limits. At completion, keep the correct live PhoenixStorybook preview available, open it in Chrome for the requested maintainer review, and stop. That review is design steering, not manual behavior UAT. Do not start another milestone, tag, push, publish or release.

## Progress

| Phase | Milestone | Plans Complete | Status | Completed |
| --- | --- | --- | --- | --- |
| 266. Understand and Inspect Redaction Policy | v1.54 | 3/3 | In Progress | - |

**Coverage:** 5/5 v1 requirements map exactly once to Phase 266. No orphaned or duplicate ownership. Plan execution is complete; the phase remains in progress pending the RED-05 live presentation review.

## Completed Phase Summary

<details>
<summary>✅ v1.53 Actor History task craft (Phases 264–265, completed 2026-11-20)</summary>

Two phases, two plans, three tasks and 9/9 requirements completed locally. The audit records no requirement, integration or flow blockers and preserves narrow evidence debt and acknowledged backlog seeds. See the [archive](milestones/v1.53-ROADMAP.md) and [audit](milestones/v1.53-MILESTONE-AUDIT.md).

</details>

<details>
<summary>✅ v1.52 Task-coherent UI craft: Export lifecycle (Phases 262–263, completed 2026-11-19)</summary>

- [x] **Phase 262: Understand Export Outcomes Across the Catalog** — 1/1 plan; phase verification passed.
- [x] **Phase 263: Complete the Export Task and Return to Search** — 1/1 plan; phase verification passed.

The milestone audit found 7/7 requirements, 8/8 expected integration connections, and the complete export flow. Its `tech_debt` finding records evidence and advisory limits, not product-flow blockers. See the [archived audit](milestones/v1.52-MILESTONE-AUDIT.md), [roadmap](milestones/v1.52-ROADMAP.md), and [requirements](milestones/v1.52-REQUIREMENTS.md).

</details>

<details>
<summary>✅ v1.51 PhoenixStorybook Catalog Structure and Granularity (Phases 259–261, completed 2026-11-19)</summary>

- [x] **Phase 259: Separate Storybook Notes from Product Previews** — 4/4 plans; verification passed 9/9.
- [x] **Phase 260: Browse Individual Components and Meaningful Variations** — 9/9 plans; verification passed 4/4. Three advisory visual recommendations remain.
- [x] **Phase 261: Navigate Named Groups, Screens, and User Flows** — 9/9 plans; verification passed 5/5.

The 86 authored story paths reconcile through the canonical journey inventory across six PhoenixStorybook levels. The audit found all eight requirements, all three phase transitions and the Acme #4521 flow complete. Security, visual, dependency and verification limits remain in the [archived audit](milestones/v1.51-MILESTONE-AUDIT.md); no historical result or flag is changed.

</details>

See [MILESTONE-ARC](MILESTONE-ARC.md) and [MILESTONE-GUIDE](MILESTONE-GUIDE.txt) for ranked follow-up candidates and the continuing program.
