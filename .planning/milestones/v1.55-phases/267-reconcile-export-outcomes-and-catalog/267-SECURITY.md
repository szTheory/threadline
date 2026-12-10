---
phase: "267"
slug: "reconcile-export-outcomes-and-catalog"
status: verified
threats_open: 0
asvs_level: 1
created: "2026-11-25"
---

# Phase 267 — Security

> Per-phase security contract: threat register, accepted risks, and audit trail.

## Trust Boundaries

| Boundary | Description | Data Crossing |
|----------|-------------|---------------|
| Host authorization to Export UI | The host capability decision controls access to Export jobs and actions. | Authorization result, actor-owned job rows, download affordance |
| Persisted job to status/action renderer | Job lifecycle and current artifact availability jointly determine presentation and download eligibility. | Job status, query context, artifact readiness |
| Static fixture to maintainer interpretation | Storybook fixtures illustrate production composition without performing authorization or data access. | Deterministic job state, fixture provenance, capability fallback copy |
| Catalog expectation to authored files/inventory | Independent expected paths and canonical references determine whether planned stories remain discoverable. | Story paths, route states, source and proof references |

## Threat Register

| Threat ID | Category | Component | Severity | Disposition | Mitigation | Status |
|-----------|----------|-----------|----------|-------------|------------|--------|
| T-267-01 | Information disclosure | Export summary and denied rendering | medium | mitigate | The mounted Export owner passed 32 tests, including denial assertions for no job rows or download action. Denial still uses `Unsupported.export_denied_descriptor/1` through the production `UnsupportedView`. | closed |
| T-267-02 | Elevation of privilege | Job action presentation | medium | mitigate | Readiness and download policy were unchanged. The mounted owner verifies a ready file retains its download while a completed job without a file is unavailable and has no download link. | closed |
| T-267-03 | Spoofing | Static component/flow documentation | low | mitigate | Production-rendered stories retain fixture provenance and explicitly document that static previews do not perform live authorization, reads, downloads, or mutations. The Storybook owner passed 47 tests. | closed |
| T-267-04 | Tampering | Source/catalog contract | medium | mitigate | The source owner keeps literal expected story paths independent of inventory inputs and passes source-only, inventory-only, and joint omission controls (19 tests passed). | closed |
| T-267-SC | Tampering | Package installation | high | accept | The phase introduced no dependency or lockfile changes. The example's already-locked `phoenix_pubsub` 2.4.1 was restored from its local cache for verification. Any new package requirement remains outside this phase and requires a scope/security review. | closed |

*Status: open · closed — the register uses these values below.*
*Severity: critical > high > medium > low — only open threats at or above the configured high threshold count toward `threats_open`.*
*Disposition: mitigate · accept · transfer.*

## Accepted Risks Log

| Risk ID | Threat Ref | Rationale | Accepted By | Date |
|---------|------------|-----------|-------------|------|
| AR-267-SC | T-267-SC | No new dependency is included in the delivery. If a future implementation requires one, it returns to scope and security review before adoption. | Phase 267 scope decision | 2026-11-25 |

## Security Audit Trail

| Audit Date | Threats Total | Closed | Open | Run By |
|------------|---------------|--------|------|--------|
| 2026-11-25 | 5 | 5 | 0 | GSD phase verification |

## Sign-Off

- [x] All threats have a disposition (mitigate / accept / transfer)
- [x] Accepted risks documented in Accepted Risks Log
- [x] `threats_open: 0` confirmed
- [x] `status: verified` set in frontmatter

**Approval:** verified 2026-11-25

## Security Audit 2026-11-26

| Metric | Count |
|---|---|
| Threats found | 5 |
| Closed | 5 |
| Open | 0 |
