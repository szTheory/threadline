---
phase: "254"
slug: "scope-the-core-investigation-stories"
status: validated
nyquist_compliant: true
wave_0_complete: true
created: "2026-11-15"
---

# Phase 254 — Validation Strategy

> Per-phase validation contract for feedback sampling during execution.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | Existing JSON source inventory plus GSD source/map review; no runtime test framework is needed for a planning artifact. |
| **Config file** | `examples/threadline_phoenix/e2e/support/operator-journey-inventory.json` |
| **Quick run command** | `jq -e '.surfaces | map(select(.id == "route.home" or .id == "route.timeline" or .id == "route.transaction" or .id == "route.drawer" or .id == "route.row")) | length == 5' examples/threadline_phoenix/e2e/support/operator-journey-inventory.json` |
| **Full suite command** | `git diff --check` plus map-to-source review for every row |
| **Estimated runtime** | < 1 second for the JSON assertion; source review is bounded to five route rows. |

---

## Sampling Rate

- **After each map section:** Check its existing route/job/scenario identifiers and proof owner in the JSON inventory.
- **Before phase completion:** Run the JSON identity assertion and `git diff --check`; independently review the map against its cited source locators.
- **Max feedback latency:** < 1 second for the automated identity check.

---

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Threat Ref | Secure Behavior | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|------------|-----------------|-----------|-------------------|-------------|--------|
| 254-01-01 | 01 | 1 | INV-01 | — | Preserve read-only, org-scoped access semantics and distinguish the seeded event actor from the support operator. | source consistency | `jq -e '.scenarios[] | select(.id == "scenario.acme-4521-investigation" and .jobId == "job.acme-4521-investigation") | .selection.routeIds == ["route.home", "route.timeline", "route.transaction", "route.drawer", "route.row"]' examples/threadline_phoenix/e2e/support/operator-journey-inventory.json` | ✅ | ✅ passed |
| 254-01-02 | 01 | 1 | INV-02, STORY-02 | — | Do not imply that static stories perform authorization, queries, navigation, focus, or database reads. | source/map consistency | `jq -e '[.surfaces[] | select(.jobId == "job.acme-4521-investigation" and (.id == "route.home" or .id == "route.timeline" or .id == "route.transaction" or .id == "route.drawer" or .id == "route.row")) | (.proofRefs | length > 0)] | length == 5 and all' examples/threadline_phoenix/e2e/support/operator-journey-inventory.json` | ✅ | ✅ passed |

---

## Wave 0 Requirements

Existing inventory and proof owners cover the phase requirements. No runtime tests, new fixture registry, or new test harness are needed for this map-only phase.

---

## Review-Based Verification (No Maintainer UAT)

| Behavior | Requirement | Why Manual | Test Instructions |
|----------|-------------|------------|-------------------|
| The map accurately describes the existing operator task and separates each proof boundary. | INV-01, INV-02, STORY-02 | The claim needs source interpretation across inventory, host routes, fixtures and renderers; the independent `gsd-doc-verifier` completed that review. | See the source-review receipt in `254-01-SUMMARY.md`. No maintainer UAT is required. |

---

## Validation Sign-Off

- [x] The map is traceable to current source identities and current route/job/scenario records.
- [x] Every task has a passing automated identity/source command or explicit source-review instruction.
- [x] Sampling continuity: every route row is checked as it is written.
- [x] No runtime behavior, test harness or UI implementation was added in Phase 254.
- [x] Static Storybook evidence and mounted behavior proof remain separate.
- [x] `nyquist_compliant: true` set in frontmatter after validation.

**Approval:** Passed 2026-11-15. The route, scenario-order and proof-owner assertions and `git diff --check` passed. Map-to-source review and independent link verification are recorded in `254-01-SUMMARY.md`. No runtime suite was needed for this mapping-only phase.

## Validation Audit 2026-11-15

| Metric | Count |
|---|---|
| Gaps found | 0 |
| Resolved | 0 |
| Escalated | 0 |
