---
phase: 270-review-one-evidence-snapshot-and-its-proof-history
status: verified
threats_open: 0
asvs_level: 1
created: "2026-12-08"
---

# Phase 270 — Security

> Threat mitigation record for the bounded Evidence review task. This is not a certification or a broad application security assessment.

## Trust Boundaries

| Boundary | Description | Data Crossing |
|----------|-------------|---------------|
| URL subject/reference to mounted Evidence route | Route parameters are untrusted; existing host authorization, parsing, and query behavior remain authoritative. | Subject string, serialized record reference, and view mode. |
| Stored snapshot to operator wording | A recorded `Proven` value describes the stored snapshot and must not be represented as proof of purge completion, complete capture, or absence of other activity. | Existing summary and provenance fields. |
| Static Storybook fixture to reviewer belief | Static examples must not imply live authorization, database reads, mounted routing, or successful recovery. | Deterministic presentation fixtures and inert links. |

## Threat Register

| Threat ID | Category | Component | Severity | Disposition | Mitigation | Status |
|-----------|----------|-----------|----------|-------------|------------|--------|
| T-270-01 | Tampering | Evidence URL helpers | medium | mitigate | Existing parameter parsing remains unchanged. Mounted tests assert exact subject/reference across history and latest; the single authorized browser owner also asserts the exact selected URL after keyboard navigation. | closed |
| T-270-02 | Information disclosure | Evidence presentation and fixture | medium | mitigate | Mounted and static owners exercise the allowlisted projection and private-field canaries. Copy bounds `Proven` to the recorded snapshot; arbitrary detail and actor identifiers remain absent. | closed |
| T-270-03 | Spoofing | Static Evidence states and review flows | low | mitigate | Storybook identifies static limitations, renders the shared production presentation, and keeps application links inert. Authorization, reads, and real Retry remain with mounted owners. | closed |

*No open threats at or above the configured `high` blocking threshold.*

## Accepted Risks Log

No accepted risks.

## Security Audit Trail

| Audit Date | Threats Total | Closed | Open | Run By |
|------------|---------------|--------|------|--------|
| 2026-12-08 | 3 | 3 | 0 | Phase 270 orchestrator |

## Sign-Off

- [x] All threats have a disposition (mitigate / accept / transfer)
- [x] Accepted risks documented in Accepted Risks Log
- [x] `threats_open: 0` confirmed
- [x] `status: verified` set in frontmatter

**Approval:** verified 2026-12-08
