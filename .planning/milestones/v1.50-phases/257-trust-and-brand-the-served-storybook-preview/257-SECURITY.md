---
phase: "257"
slug: "trust-and-brand-the-served-storybook-preview"
status: verified
# threats_open counts open threats at or above workflow.security_block_on (high).
threats_open: 0
asvs_level: 1
created: "2026-11-16"
---

# Phase 257 — Security

> Per-phase security contract: threat register, accepted risks, and audit trail.

## Trust Boundaries

| Boundary | Description | Data Crossing |
|----------|-------------|---------------|
| Local process/source → browser evidence | A stale or different server can masquerade as the reviewed candidate. | Process, checkout, revision, served CSS/JS/font bytes, route and render conditions |
| Static Storybook → production behavior claims | Fixture previews do not authorize data writes, downloads or production route exposure. | Static examples, inert controls and illustrative state |
| Storybook assign events → illustrative destructive action | Safe preview state changes must not grant a retention mutation. | Storybook events and Modal control bindings |
| Fixture composition → live operator claims | Static previews cannot establish server lifecycle, authorization or downloads. | Fixture values and rendered status labels |
| Captured artifacts → acceptance statements | Later source changes can invalidate earlier screenshots and their claims. | Source/asset identities, screenshots, measurements and review claims |

## Threat Register

| Threat ID | Category | Component | Severity | Disposition | Mitigation | Status |
|-----------|----------|-----------|----------|-------------|------------|--------|
| T-257-01 | Spoofing | Browser target and served assets | high | mitigate | Bind listener, cwd, checkout and served/local CSS/font identity before render assertions; keep old-port uncertainty explicit. `operator-storybook.spec.ts:172–327`; `257-PREVIEW-EVIDENCE.md` | closed |
| T-257-02 | Repudiation | Preview evidence | medium | mitigate | Retain route, source, asset, fixture, theme, viewport, zoom and immutable before diagnostics. Final and before receipts in `257-PREVIEW-EVIDENCE.md` | closed |
| T-257-03 | Elevation of privilege | Static examples | high | mitigate | Preserve the dev/test-only Storybook boundary and inert actions; no live mutation, download or auth change. `router.ex`, example `mix.exs`, Modal story and browser receipt | closed |
| T-257-04 | Tampering | Shared stylesheet cascade | medium | mitigate | Change only the attributed shared body type role; prove served content and dark/light roles. `06_layout_primitives.css:60`, style contract, final Foundation receipt | closed |
| T-257-05 | Denial of service | Mounted overlay/readability | medium | mitigate | No production overlay or Exports style change; existing mounted Retention override remains; safe Modal dismissals restore body state. `03_page_home.css`, `operator-storybook.spec.ts:1080–1087,1161–1170` | closed |
| T-257-06 | Information disclosure | Font supply and preview assets | low | mitigate | Keep approved fonts locally embedded; add no remote origins, font assets or dependencies. `fonts.ex:23–49`; final route asset receipts | closed — below high threshold (non-blocking) |
| T-257-07 | Elevation of privilege | Modal story/source contract | high | mitigate | Allow only exact safe `psb-assign` open/close shapes; keep the destructive button unwired and reject a synthetic binding without executing it. `modal.story.exs`, `storybook_stories_test.exs:214–253`, browser receipt | closed |
| T-257-08 | Tampering | Story composition | medium | mitigate | Preserve production renderer, fixture meaning, authored theme and static boundaries; keep unrelated stories unchanged. Existing source/route contracts and final scenarios | closed |
| T-257-09 | Repudiation | Final preview handoff | medium | mitigate | Rebind final source/assets and review the retained six-route evidence, dispositions and limits. `257-PREVIEW-EVIDENCE.md`; independent security audit of all 29 recorded source digests | closed |
| T-257-SC | Tampering | Package setup | high | mitigate | Add no package, registry asset or lock change; reuse locked tooling and retain setup warnings. `git diff 9761e181..54b5f74c`; invocation ledger | closed |

*Status: open · closed · open — below high threshold (non-blocking)*
*Severity: critical > high > medium > low — only open threats at or above workflow.security_block_on count toward threats_open.*
*Disposition: mitigate (implementation required) · accept (documented risk) · transfer (third-party)*

## Accepted Risks Log

No accepted risks.

## Security Audit Trail

| Audit Date | Threats Total | Closed | Open | Run By |
|------------|---------------|--------|------|--------|
| 2026-11-16 | 10 unique (12 declared rows; T-257-SC repeated) | 10 | 0 | gsd-security-auditor |

## Sign-Off

- [x] All threats have a disposition (mitigate / accept / transfer)
- [x] Accepted risks documented in Accepted Risks Log
- [x] `threats_open: 0` confirmed
- [x] `status: verified` set in frontmatter

**Approval:** verified 2026-11-16

## Assertion-Only Security Delta

The full audit at commit `54b5f74c` checked the then-current `p03-final-six-modal-responsive-20261116-*` receipts; its source-match statements apply to that audit time. After assertion-only commit `07fb9d6d`, a narrow delta checked the latest six-route receipts under `p03-final-reviewfix2-six-routes-2026-11-16-*`. All six receipts' 29 source digests match the current files, including the updated browser spec digest (`7e2b52975a5dd135bc59025ba305944a589f1f9eb070854eacefd1d2966e598a`). The receipts identify capture revision `dea04730`, BEAM PID `12888`, port 4002, matching CSS, and all four approved font faces. Both hidden-state controls record rejection. The change does not alter the product security surface or any threat disposition; `threats_open` remains 0. No tests were rerun during this delta audit.
