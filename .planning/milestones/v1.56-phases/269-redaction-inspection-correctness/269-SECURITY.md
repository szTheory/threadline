---
phase: "269"
slug: "redaction-inspection-correctness"
status: verified
threats_open: 0
asvs_level: 1
created: "2026-12-06"
---

# Phase 269 — Security

> Per-phase security contract: threat register, accepted risks, and audit trail.

## Trust Boundaries

| Boundary | Description | Data Crossing |
| --- | --- | --- |
| Deployed function source → policy parser | Catalog bodies may be changed, malformed, or unsupported; inspection cannot infer a trusted policy from partial evidence. | PL/pgSQL source text and generated redaction fragments |
| Normalized policy → operator report | A false match can hide rule drift; reports must retain safe policy metadata without raw SQL or data values. | Normalized exclusion and mask metadata, drift status, warning |

## Threat Register

| Threat ID | Category | Component | Severity | Disposition | Mitigation | Status |
| --- | --- | --- | --- | --- | --- | --- |
| T-269-01 | Tampering | `parse_excludes/1` | high | mitigate | The parser requires the emitted outer UPDATE boundary, compares complete branch-local lists including multiplicity, rejects fragments outside those arms, and fails closed on disagreement. Generated-body controls prove the matching baseline and reject a missing boundary even when nested ELSE branches remain. | closed |
| T-269-02 | Tampering | `parse_deployed_policy/1` and `diff/2` | medium | mitigate | Generated-policy drift asserts both difference directions; malformed, unsupported, and ambiguous definitions retain the existing unreadable status and exact warnings. | closed |
| T-269-03 | Information disclosure | `build_report/2` normalized report | medium | mitigate | The change returns normalized policy fields through the existing report path. Existing source/sample canary controls remain in the focused owner, which passed without a database. | closed |
| T-269-SC | Tampering | Package installation boundary | high | mitigate | No package was installed or changed. The correction uses the existing parser, generator, and ExUnit runtime. | closed |

*Status: open · closed · open — below high threshold (non-blocking)*
*Severity: critical > high > medium > low — only open threats at or above the configured threshold count toward `threats_open`.*
*Disposition: mitigate (implementation required) · accept (documented risk) · transfer (third-party).*

## Accepted Risks Log

No accepted risks.

## Security Audit Trail

| Audit Date | Threats Total | Closed | Open | Run By |
| --- | ---: | ---: | ---: | --- |
| 2026-12-06 | 4 | 4 | 0 | Codex, ASVS level 1 source verification |

## Sign-Off

- [x] All threats have a disposition (mitigate / accept / transfer)
- [x] Accepted risks documented in Accepted Risks Log
- [x] `threats_open: 0` confirmed
- [x] `status: verified` set in frontmatter

**Approval:** verified 2026-12-06
