---
phase: "255"
slug: "storybook-the-core-investigation"
status: verified
threats_open: 0
asvs_level: 1
created: "2026-11-15"
---

# Phase 255 — Security

> Per-phase security contract: threat register, accepted risks, and audit trail.

---

## Trust Boundaries

| Boundary | Description | Data Crossing |
|----------|-------------|---------------|
| Seed/domain source → public example fixture | Internal notes, canaries, and generated identities must not leak into catalog fixtures or HTML attributes. | Fictional ordinary public fields and a redaction marker only. |
| Fixture → HEEx/shared components → browser | Exact values must remain escaped, redaction-safe, and semantically labeled. | Deterministic strings and renderer tokens. |
| Static catalog → host runtime expectations | Audience metadata and shared copy affordance must not imply enforced access or invented navigation, events, database, or clipboard outcomes. | Static labels only; runtime behavior remains host-owned. |
| Storybook wrapper → packaged stylesheet | Preview-specific correction must not alter live-shell layout ownership. | A selector scoped to the Storybook preview wrapper. |

## Threat Register

| Threat ID | Category | Component | Severity | Disposition | Mitigation | Status |
|-----------|----------|-----------|----------|-------------|------------|--------|
| T-255-01 | Information disclosure | `Fixtures.acme_4521_transaction/0` and `Acme4521TransactionStory` | high | mitigate | The fixture projects only the selected fictional ordinary fields and `[REDACTED]`; generated IDs, private notes, and canaries are omitted. Focused contracts check exact rendered content and redaction-safe attributes. | closed |
| T-255-02 | Elevation of privilege | Static page and `UI.Display.ref` boundary | high | mitigate | The story uses a static `:page` with empty navigation and adds no database access, events, forms, route links, or custom clipboard behavior. Its documentation states host-owned authorization and the limits of static proof. | closed |
| T-255-03 | Tampering | Fixture values and output binding | medium | mitigate | Exact approved strings use shared production renderers and HEEx bindings; deterministic output and rendered-content contracts cover the selected values and labels. | closed |
| T-255-04 | Tampering | `09_responsive.css` preview override | medium | mitigate | The baseline browser geometry established the actual 768px constraint before CSS changed. The correction is scoped to the Storybook preview selector; the shared live-shell grid is unchanged. The selected 767/768/769px check passed after the correction. | closed |
| T-255-SC | Package-manager supply chain | Mix/npm lockfiles and existing browser runner | high | mitigate | No dependency, package manifest, or lockfile changed. The existing runner used lockfile-pinned versions; the validation record retains the toolchain and setup evidence. | closed |

*Severity threshold: critical > high > medium > low. Only open threats at or above the configured high threshold count toward `threats_open`.*

## Accepted Risks Log

No accepted risks.

## Security Audit Trail

| Audit Date | Threats Total | Closed | Open | Run By |
|------------|---------------|--------|------|--------|
| 2026-11-15 | 5 | 5 | 0 | Codex |

## Sign-Off

- [x] All threats have a disposition (mitigate / accept / transfer)
- [x] Accepted risks documented in Accepted Risks Log
- [x] `threats_open: 0` confirmed
- [x] `status: verified` set in frontmatter

**Approval:** verified 2026-11-15
