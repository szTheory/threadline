---
phase: "268"
slug: "fail-closed-scoped-background-export-history-and-downloads"
status: verified
threats_open: 0
asvs_level: 1
created: "2026-11-26"
---

# Phase 268 — Security

> Per-phase security contract: threat register, accepted risks, and audit trail.

---

## Trust Boundaries

| Boundary | Description | Data Crossing |
|----------|-------------|---------------|
| Host authorization to LiveView history | Host scope constrains access independently from ActorRef; persisted jobs do not identify that scope. | Scope assignment, actor-owned export metadata |
| Authorized HTTP request to stored export | A direct job identifier must not expose an export generated without a persisted scope identity to a scoped request. | Request scope, job identifier, stored file |
| Unscoped actor to another actor's job | Existing actor ownership and file-readiness checks remain authoritative. | ActorRef and export status/file metadata |
| Package installation surface | Dependency changes could affect the public package or lockfile. | Package manager and lockfile state |

---

## Threat Register

| Threat ID | Category | Component | Severity | Disposition | Mitigation | Status |
|-----------|----------|-----------|----------|-------------|------------|--------|
| T-268-01 | Information disclosure | `ExportStatusLive.fetch_jobs/1` and history rendering | high | mitigate | Both non-nil scope assigns short-circuit before repository resolution/query; state is cleared, polling stops, queue-ready copy is suppressed for scoped recovery, and mounted same-ActorRef/refresh cases pass in the 26802 owner. | closed |
| T-268-02 | Elevation of privilege | `ExportController.download/2` | high | mitigate | Non-nil request scope returns the existing opaque 404 before repo resolution, UUID parsing, job lookup, or storage callbacks; paired lookup/storage controls and same-job cases pass in the 26803 owner. | closed |
| T-268-03 | Information disclosure | Unscoped history and protected download compatibility | medium | mitigate | Unscoped actor ownership, readiness, expiry, storage and nil-scope callback behavior remain covered; scoped synchronous CSV, JSON, and NDJSON filtering passes in the 26802/26803 owners. | closed |
| T-268-SC | Tampering | Package installation surface | high | mitigate | No dependency, package manifest, lockfile, install, or copied package changed; review scope contains only the two guards, their tests, and integration guidance. | closed |
| T-268-04 | Denial of service | `ExportStatusLive.parse_evidence_subject_ref/1` | high | mitigate | Jason receives only string query values; nested-map/list values return the existing invalid-context state. The mounted 26802 owner selects both malformed shapes and passes. | closed |

*Status: open · closed · open — below high threshold (non-blocking)*
*Severity: critical > high > medium > low — only open threats at or above workflow.security_block_on count toward threats_open*
*Disposition: mitigate (implementation required) · accept (documented risk) · transfer (third-party)*

---

## Accepted Risks Log

No accepted risks.

---

## Security Audit Trail

| Audit Date | Threats Total | Closed | Open | Run By |
|------------|---------------|--------|------|--------|
| 2026-11-26 | 5 | 5 | 0 | GSD orchestrator (ASVS L1 source and receipt review) |

---

## Sign-Off

- [x] All threats have a disposition (mitigate / accept / transfer)
- [x] Accepted risks documented in Accepted Risks Log
- [x] `threats_open: 0` confirmed
- [x] `status: verified` set in frontmatter

**Approval:** verified 2026-11-26
