---
phase: 254-scope-the-core-investigation-stories
plan: "01"
subsystem: documentation
tags: [investigation-mapping, source-traceability, phoenix-storybook]
requires: []
provides:
  - Five-step source map for the ordinary Acme #4521 investigation
  - Bounded production-component excerpt recommendation for Phase 255
affects: [phase-255-static-story, phase-256-mounted-proof, operator-journey-inventory]
actuals:
  tokens: 5396
  tasks: 2
  commits: 2
plan_head_before: f158a6f1502a1b8f9791d814dbf5576128c85b0a
plan_head_after: 0affcda14a91dbeceee1322b9857dcdb6dc859ff
tech-stack:
  added: []
  patterns: [canonical-inventory-linking, source-and-proof-boundary-labeling]
key-files:
  created:
    - .planning/phases/254-scope-the-core-investigation-stories/254-STORY-MAP.md
    - .planning/phases/254-scope-the-core-investigation-stories/254-01-SUMMARY.md
  modified: []
key-decisions:
  - "Keep the existing job, scenario, route, fixture, state, source, and proof inventory canonical."
  - "Recommend one populated transaction component excerpt; exclude static route, query, database, return, and focus simulations."
patterns-established:
  - "Separate the seeded #4521 database and mounted owners from the synthetic correlated-post test."
  - "Treat Storybook composition as static content/layout evidence only."
requirements-completed: [INV-01, INV-02, STORY-02]
coverage:
  - id: D1
    description: "Source-backed five-step route and ordinary scenario map."
    requirement: INV-01
    verification:
      - kind: other
        ref: "254-01 Task 1 scenario route identity jq assertion"
        status: pass
      - kind: other
        ref: "Independent gsd-doc-verifier source review, source: automated-review"
        status: pass
    human_judgment: false
  - id: D2
    description: "Faithful component candidate and route/static behavior exclusions."
    requirement: INV-02
    verification:
      - kind: other
        ref: "Independent gsd-doc-verifier review of current renderer/source owners"
        status: pass
    human_judgment: false
  - id: D3
    description: "Candidate composition carries the STORY-02 job, scenario, route, fixture, audience, actor, access, and state metadata."
    requirement: STORY-02
    verification:
      - kind: other
        ref: "Independent gsd-doc-verifier review of candidate metadata and proof limits"
        status: pass
    human_judgment: false
duration: 17min
completed: 2026-11-15
status: complete
---

# Phase 254 Plan 01: Scope the Core Investigation Stories Summary

**Source-backed five-step Acme #4521 investigation map with one bounded production-component excerpt for Phase 255**

## Performance

- **Duration:** 17 minutes
- **Started:** 2026-11-15T15:58:53Z
- **Completed:** 2026-11-15T16:15:32Z
- **Tasks:** 2
- **Files created:** 2

## Accomplishments

- Mapped the existing Home → Timeline → Transaction → History drawer → Row history route identities in journey order, using the canonical ordinary scenario and inventory.
- Distinguished the authenticated organization-scoped read-only investigator from the seeded closer actor; kept the admin login as a selection recipe and left authorization with the host.
- Preserved dynamic transaction/reply IDs, redaction and timestamp distinctions, and the seeded versus synthetic, mounted, renderer-contract, and static proof boundaries.
- Recommended one populated transaction identity/value excerpt composed from shared production components; recorded exclusions for full route, query, database, navigation, return, and focus behavior.

## Requirement Coverage

| Requirement | Result |
|---|---|
| INV-01 | Five existing journey rows trace the Acme #4521 scenario, actor/access, domain question, ordinary state, outcome, sources, and owners. |
| INV-02 | Every step has a static reuse candidate or a concrete exclusion; one bounded shared-component excerpt is recommended. |
| STORY-02 | The proposed excerpt includes job, scenario, route/order, fixture, audience, actor, host access, question/outcome, represented state, renderer sources, proof IDs, and limits. |

## Verification

- Task 1 scenario/route identity jq assertion: **passed**.
- Task 2 five-route proof-owner jq assertion: **passed**.
- `git diff --check` and `git diff --cached --check`: **passed**.
- All 28 repository-relative links in the final map resolve.
- Independent `gsd-doc-verifier` review, source `automated-review`: initial warnings about the drawer focus owner, row safe-return owner, and transaction renderer-contract proof pairings were corrected. Follow-up review passed with no remaining findings.
- No product tests, CI, app, database, or browser checks were run; Phase 254 is documentation-only. The review establishes source consistency, not runtime acceptance or human comprehension.

## Task Commits

1. **Task 1: Trace the ordinary investigation through its five existing source identities** — `fb3826bf` (`docs`)
2. **Task 2: Classify faithful visual excerpts and independently review every mapping claim** — `0affcda1` (`docs`)

**Plan metadata:** task commits measured from `f158a6f1502a1b8f9791d814dbf5576128c85b0a` to `0affcda14a91dbeceee1322b9857dcdb6dc859ff`: **2**.

## Files Created

- [254-STORY-MAP.md](./254-STORY-MAP.md) — five-step source map, candidate metadata, exclusions, and independent review receipt.
- [254-01-SUMMARY.md](./254-01-SUMMARY.md) — plan outcome, verification evidence, and Phase 255 handoff.

## Decisions Made

- The existing operator inventory remains the sole route/state/fixture/proof ledger.
- The transaction excerpt is component-level and retains the production components' current copy, disclosure, and redaction behavior; its static rendering does not claim clipboard or route behavior.

## Deviations from Plan

None. The source-review corrections were in-scope traceability additions requested by Task 2.

## Issues Encountered

The worktree's Git metadata was read-only to the default sandbox. The scoped escalation required for the already-authorized local commits was granted; both task commits completed on the requested worktree branch.

## User Setup Required

None.

## Phase 255 Readiness

Phase 255 can implement the single proposed ordinary populated transaction excerpt using the metadata and shared renderer contracts in the map. Keep host permissions, query/URL state, route links, database reads, return/focus, and clipboard verification with their existing mounted owners. Phase 256 remains the owner of mounted and responsive evidence. Human comprehension is still unassessed.

## Self-Check: PASSED

---
*Phase: 254-scope-the-core-investigation-stories*
*Completed: 2026-11-15*
