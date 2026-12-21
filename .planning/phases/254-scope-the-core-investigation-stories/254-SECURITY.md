---
phase: "254"
slug: "scope-the-core-investigation-stories"
status: verified
threats_open: 0
asvs_level: 1
created: "2026-11-15"
---

# Phase 254 — Security

> Per-phase security contract: threat register, accepted risks, and audit trail.

---

## Trust Boundaries

| Boundary | Description | Data Crossing |
|----------|-------------|---------------|
| Canonical inventory/source → phase map | Interpretation could misstate actor, access, state, fixture identity or renderer behavior. | Route and scenario identifiers, organization scope, actor references, represented state and renderer/proof metadata. |
| Existing proof locator → acceptance claim | A source owner or synthetic test could be mistaken for a new seeded or mounted receipt. | Evidence references and their source, fixture and execution provenance. |
| Phase map → downstream static story selection | A static composition could imply queries, route links, database reads or authorization it cannot perform. | Redacted display values and component-level content/state metadata. |

---

## Threat Register

| Threat ID | Category | Component | Severity | Disposition | Mitigation | Status |
|-----------|----------|-----------|----------|-------------|------------|--------|
| T-254-01 | Information disclosure | Actor/access/fixture mapping | medium | mitigate | `254-STORY-MAP.md` identifies the authenticated read-only organization-scoped investigator separately from the seeded event actor, records the host-owned authorization boundary, and confirms that internal note content is excluded and the seed canary is not copied. | closed |
| T-254-02 | Spoofing | Proof-owner attribution | medium | mitigate | `254-STORY-MAP.md` distinguishes seeded database, synthetic browser, mounted journey, renderer-contract and static-story evidence. Its independent source review found the source/proof links resolve and no acceptance claim is inferred from locator presence. | closed |
| T-254-03 | Tampering | Renderer/state dispositions | medium | mitigate | The map checks existing `uiCoverage` and production renderer dependencies, records concrete exclusions for live route/database behavior, and passed independent source-to-map review across all five rows. | closed |
| T-254-SC | Tampering | Package installation boundary | low | accept | This documentation-only phase adds no dependency or package installation, so no package-manager trust boundary is crossed. | closed |

*Status: open · closed · open — below high threshold (non-blocking)*

---

## Accepted Risks Log

| Risk ID | Threat Ref | Rationale | Accepted By | Date |
|---------|------------|-----------|-------------|------|
| R-254-SC | T-254-SC | The plan does not install packages or change dependencies; the low-severity boundary is not exercised. | Phase 254 plan | 2026-11-15 |

---

## Security Audit Trail

| Audit Date | Threats Total | Closed | Open | Run By |
|------------|---------------|--------|------|--------|
| 2026-11-15 | 4 | 4 | 0 | Orchestrator, ASVS-1 artifact and source review |

---

## Sign-Off

- [x] All threats have a disposition (mitigate / accept / transfer)
- [x] Accepted risks documented in Accepted Risks Log
- [x] `threats_open: 0` confirmed
- [x] `status: verified` set in frontmatter

**Approval:** verified 2026-11-15
