---
phase: "259"
slug: "separate-storybook-notes-from-product-previews"
status: verified
threats_open: 0
asvs_level: 1
created: "2026-11-19"
---

# Phase 259 — Security

> Per-phase security contract: threat register, accepted risks, and audit trail.

## Trust Boundaries

| Boundary | Description | Data Crossing |
|----------|-------------|---------------|
| PhoenixStorybook documentation and Threadline previews | Story purpose and operational caveats belong to PhoenixStorybook; `.threadline-ui` contains Threadline-rendered content only. | Static fixture values and product-rendered examples; no live operator data. |
| Static Storybook examples and mounted operator routes | Static examples must not claim host authorization, database reads, refresh, downloads, focus lifecycle, or mutation behavior. | Deterministic fixture data and links to the mounted behavior owners. |
| Local test services and shared development services | Phase checks are scoped to the isolated test service and must not reach shared PostgreSQL 5432. | Test database connections, partitions, and browser test configuration. |
| Browser receipts and reviewed source | Captures are useful only when the served checkout, story, fixture, assets, theme, viewport, and source identity are attributable. | Source hashes, process identity, rendered assets, screenshots, and responsive observations. |

## Threat Register

| Threat ID | Category | Component | Severity | Disposition | Mitigation | Status |
|-----------|----------|-----------|----------|-------------|------------|--------|
| T-259-01 | Spoofing | Coverage story doc/product boundary | medium | mitigate | Native documentation retains the static-fixture caveat; source tests check the shared renderer, verdict count, and absence of operative controls. | closed |
| T-259-02 | Tampering | Current browser receipts | medium | mitigate | Phase 259 browser targets check served-source/assets identity, source digests, actual initial scrollport, and visible Coverage state. The final receipt custody gap is recorded separately as T-259-09. | closed |
| T-259-03 | Denial of service | Local test database and shared styles | medium | mitigate | Isolated test service and partition were used for later checks, but no preventive refusal of shared port 5432 was found. Plan 03 recorded a migration reaching `localhost:5432` with exit 0 and unknown effects. The existing stop remains; this threat is unresolved. | open — below high threshold (non-blocking) |
| T-259-04 | Spoofing | Modal/Drawer metadata boundaries | medium | mitigate | Native-documentation ancestry and component markers preserve the distinction between Storybook notes and production previews. | closed |
| T-259-05 | Elevation of privilege | Modal/Drawer local controls | medium | mitigate | Preview controls only send local `psb-assign` visibility events; the destructive button remains inert and tests reject injected mutation wiring. | closed |
| T-259-06 | Tampering | Existing component/state/browser contracts | medium | mitigate | Exact component locators, state assertions, coverage families, and negative controls were retained while markup moved. | closed |
| T-259-07 | Spoofing | Export/Retention/Acme static compositions | medium | mitigate | Native caveats, faithful production calls, inert controls, and excerpt/live-owner distinctions remain documented and tested. | closed |
| T-259-08 | Tampering | Whole-catalog boundary and source/proof tests | medium | mitigate | Tests discover the fourteen authored stories, preserve production-state assertions, and reject misplaced documentation. | closed |
| T-259-09 | Repudiation | Final evidence/review packet | low | mitigate | Final source-receipt packet at `af16adba` was not recoverable. The tracked `p04-final-source-` and `reviewfix-20261117` packets predate that revision and disagree across changed owners. This evidence gap remains open; no recapture was made. | open — below high threshold (non-blocking) |
| T-259-10 | Spoofing | Six story metadata boundaries | medium | mitigate | Native-doc ancestry checks and actual component markers keep documentation distinct from production examples. | closed |
| T-259-SC | Tampering | Package-manager installs | high | mitigate | No install task or new dependency was introduced. Existing locked tools were used; any future installation requires the package-legitimacy gate. | closed |

*Status: open · closed · open — below high threshold (non-blocking)*
*Severity: critical > high > medium > low — only open threats at or above the high block threshold count toward `threats_open`.*
*Disposition: mitigate (implementation required) · accept (documented risk) · transfer (third-party).* 

## Accepted Risks Log

No accepted risks.

## Security Audit Trail

| Audit Date | Threats Total | Closed | Open | Run By |
|------------|---------------|--------|------|--------|
| 2026-11-19 | 11 | 9 | 2 | GSD security auditor |

## Sign-Off

- [x] All threats have a disposition (mitigate / accept / transfer)
- [x] Accepted risks documented in Accepted Risks Log
- [x] `threats_open: 0` confirmed at the configured high block threshold
- [x] `status: verified` set in frontmatter

**Approval:** verified 2026-11-19
