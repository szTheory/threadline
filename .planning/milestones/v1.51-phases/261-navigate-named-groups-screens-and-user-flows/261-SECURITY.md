---
phase: "261"
slug: "navigate-named-groups-screens-and-user-flows"
status: verified
threats_open: 0
asvs_level: 1
created: "2026-11-19"
---

# Phase 261 — Security

> Retroactive verification of the Phase 261 plan threat models against the current source. No implementation changes or tests were run for this audit.

## Trust Boundaries

| Boundary | Description | Data Crossing |
|----------|-------------|---------------|
| Storybook discovery and authored stories | Native scanner and contract tests reconcile the catalog tree with authored sources and the canonical inventory. | Story routes, source paths, fixture IDs, labels, and proof references. |
| Static examples and mounted operator routes | Static stories render deterministic fixtures through shared production functions; mounted owners retain authorization, database reads, refresh, downloads, focus lifecycle, and mutation claims. | Synthetic fixtures and links to mounted proof owners. |
| Example app and package boundary | PhoenixStorybook remains behind the development/test boundary; dependency manifests and locks did not change from v1.50. | Test-only dependencies and local runner artifacts. |

## Threat Register

All declared threats use disposition `mitigate` and are **closed** at the configured ASVS Level 1, `block_on: high` threshold.

| Threat ID | Category | Severity | Mitigation evidence | Status |
|-----------|----------|----------|--------------------|--------|
| T-261-01 | Tampering | medium | Native scanner/backend equality, exact root hierarchy, and source/route reconciliation in `examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs:171–279`. | closed |
| T-261-02 | Spoofing | medium | Data Table calls `UI.Data.data_table/1`; native documentation boundary is checked in the Storybook contract owner. | closed |
| T-261-03 | Information disclosure | medium | Compile-time `dev_routes` gate in the router, PhoenixStorybook dependency restricted to dev/test, and source-bound browser identity collection. | closed |
| T-261-04 | Tampering | medium | Storybook contract checks native `.index.exs` suffixes and folder ownership. | closed |
| T-261-05 | Spoofing | medium | Exact focused owners are checked for rendered production functions; fixtures are deterministic in `storybook/fixtures.ex`. | closed |
| T-261-06 | Information disclosure | medium | Dev/test route and dependency boundary remains in force; fixtures use fixed synthetic values. | closed |
| T-261-07 | Tampering | medium | Canonical source/route coverage and guide ownership are checked by Storybook contracts. | closed |
| T-261-08 | Spoofing | medium | Actions, Forms, and Data Display guides use native documentation and keep product render bodies empty. | closed |
| T-261-09 | Information disclosure | medium | Guides contain checked-in references and static fixtures; migrated guide owners add no query or authorization behavior. | closed |
| T-261-10 | Tampering | medium | Overlay guide derives Modal/Drawer routes from canonical inventory and rejects missing owner references. | closed |
| T-261-11 | Spoofing | medium | Overlay guide discloses static limits; Modal/Drawer remain with existing local preview owners. | closed |
| T-261-12 | Information disclosure | medium | Overlay guide reads only the checked-in inventory from a fixed repository path; dev/test routing remains gated. | closed |
| T-261-13 | Tampering | medium | Six allowlisted group fixtures each have one focused story; duplicate galleries are rejected by contracts. | closed |
| T-261-14 | Spoofing | medium | Group fixtures and static boundaries are checked; controls use production UI functions without mounted mutation handlers. | closed |
| T-261-15 | Information disclosure | medium | Group stories use `Fixtures.group_sample/1` and `Fixtures.sample/1`; they read no host records. | closed |
| T-261-16 | Tampering | medium | Nine Export scenes are reconciled against fixtures, sources, catalog entries, and mounted proof references. | closed |
| T-261-17 | Spoofing | medium | Export scenes use shared job-history or production state renderers; contracts check the fixture boundary. | closed |
| T-261-18 | Information disclosure | medium | Export fixture structs are deterministic and explicitly synthetic. | closed |
| T-261-19 | Tampering | medium | Nine Retention scenes are reconciled against fixture, source, and catalog references. | closed |
| T-261-20 | Spoofing | medium | Retention screens use shared preview/history renderers; contracts verify static and no-mutation limits. | closed |
| T-261-21 | Information disclosure | medium | Retention fixtures are constructed locally and stories do not create destructive confirmation targets. | closed |
| T-261-22 | Tampering | medium | Coverage, Acme excerpt, and flow references are checked for source and proof ownership. | closed |
| T-261-23 | Spoofing | medium | Coverage and Acme use shared production renderers; flow has no product render body and names mounted owners. | closed |
| T-261-24 | Information disclosure | medium | Coverage and Acme fixtures are fixed fictional data in the example fixture module. | closed |
| T-261-25 | Tampering | medium | Whole-catalog authored-path equality and scanner route reconciliation are checked by ExUnit and Node owners. | closed |
| T-261-26 | Spoofing | medium | Native docs/product boundaries and mounted-proof references are validated across the catalog. | closed |
| T-261-27 | Information disclosure | medium | Production Storybook absence and source-bound browser receipts are checked by existing route and E2E owners. | closed |
| T-261-SC | Tampering | high | No root/example Mix or E2E npm manifest/lock differences from v1.50; existing runner installs from the checked-in lock. | closed |

**Threat count:** 28/28 closed; 0 open. No unregistered threat flags were found in the Phase 261 plan set.

## Accepted Risks and Follow-up

No risks were newly accepted by this audit. Retained runner logs report lock-selected medium advisories for `idna 7.1.0` (EEF-CVE-2026-117678) and `plug 1.20.3` (EEF-CVE-2026-120287); neither dependency was changed in this phase, and this audit does not claim either advisory is fixed.

This audit verifies declared mitigation presence at ASVS Level 1. Static stories do not establish mounted authorization, database reads, refresh, downloads, focus lifecycle, or mutation behavior.

## Security Audit Trail

| Audit Date | Threats Total | Closed | Open | Run By |
|------------|---------------|--------|------|--------|
| 2026-11-19 | 28 | 28 | 0 | GSD security auditor |

## Sign-Off

- [x] All declared threats have a disposition.
- [x] No high-severity threats remain open.
- [x] Unregistered plan threat flags checked.
- [x] Existing dependency advisories and static/mounted limits disclosed.

**Verdict:** SECURED.
