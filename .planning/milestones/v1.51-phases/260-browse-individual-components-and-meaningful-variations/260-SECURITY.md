---
phase: "260"
slug: "browse-individual-components-and-meaningful-variations"
status: verified
threats_open: 0
asvs_level: 1
created: "2026-11-19"
---

# Phase 260 — Security

> Per-phase security contract: threat register, accepted risks, and audit trail.

## Trust Boundaries

| Boundary | Description | Data Crossing |
|----------|-------------|---------------|
| Static Storybook samples and production renderers | Component stories show deterministic fixtures through shared production renderers and do not claim live host behavior. | Synthetic fixture values and rendered component markup. |
| Storybook previews and mounted operator routes | Preview controls are local and inert; authorization, database reads, refresh, downloads, focus lifecycle, and mutations remain with mounted owners. | Static variation descriptions and links to mounted proof owners. |
| Test tooling and package manifests | The browser runner uses the existing lock-selected tooling; phase source did not add a dependency or change a package manifest or lockfile. | Test runner packages and test database/app configuration. |

## Threat Register

| Threat ID | Category | Component | Severity | Disposition | Mitigation | Status |
|-----------|----------|-----------|----------|-------------|------------|--------|
| T-260-01 | Spoofing / Tampering | Assigned component stories | medium | mitigate | Focused stories call production renderers with deterministic fixtures, keep host operations inert, and have source/browser ownership checks. | closed |
| T-260-02 | Spoofing / Tampering | Assigned component stories | medium | mitigate | Focused stories call production renderers with deterministic fixtures, keep host operations inert, and have source/browser ownership checks. | closed |
| T-260-03 | Spoofing / Tampering | Assigned component stories | medium | mitigate | Focused stories call production renderers with deterministic fixtures, keep host operations inert, and have source/browser ownership checks. | closed |
| T-260-04 | Spoofing / Tampering | Assigned component stories | medium | mitigate | Focused stories call production renderers with deterministic fixtures, keep host operations inert, and have source/browser ownership checks. | closed |
| T-260-05 | Spoofing / Tampering | Assigned component stories | medium | mitigate | Focused stories call production renderers with deterministic fixtures, keep host operations inert, and have source/browser ownership checks. | closed |
| T-260-06 | Spoofing / Tampering | Assigned component stories | medium | mitigate | Focused stories call production renderers with deterministic fixtures, keep host operations inert, and have source/browser ownership checks. | closed |
| T-260-07 | Spoofing / Tampering | Assigned component stories | medium | mitigate | Focused stories call production renderers with deterministic fixtures, keep host operations inert, and have source/browser ownership checks. | closed |
| T-260-08 | Spoofing / Tampering | Assigned component stories | medium | mitigate | Focused stories call production renderers with deterministic fixtures, keep host operations inert, and have source/browser ownership checks. | closed |
| T-260-09 | Spoofing / Tampering | Assigned component stories | medium | mitigate | Focused stories call production renderers with deterministic fixtures, keep host operations inert, and have source/browser ownership checks. | closed |
| T-260-SC | Tampering | Dependency installation | high | mitigate | No dependency manifest or lockfile changed and no new dependency scope was added. The browser runner populated ignored local dependencies from the existing lock; its source/package boundary checks passed. | closed |

*Status: open · closed · open — below high threshold (non-blocking)*
*Severity: critical > high > medium > low — only open threats at or above the high block threshold count toward `threats_open`.*
*Disposition: mitigate (implementation required) · accept (documented risk) · transfer (third-party).* 

## Accepted Risks Log

No accepted risks.

## Security Audit Trail

| Audit Date | Threats Total | Closed | Open | Run By |
|------------|---------------|--------|------|--------|
| 2026-11-19 | 10 | 10 | 0 | GSD orchestrator |

Dependency resolution also reported the existing transitive `idna 7.1.0` advisory EEF-CVE-2026-117678. This is not a new Phase 260 dependency and is recorded in the v1.51 milestone audit for follow-up; this phase did not update dependencies.

## Sign-Off

- [x] All threats have a disposition (mitigate / accept / transfer)
- [x] Accepted risks documented in Accepted Risks Log
- [x] `threats_open: 0` confirmed at the configured high block threshold
- [x] `status: verified` set in frontmatter

**Approval:** verified 2026-11-19
