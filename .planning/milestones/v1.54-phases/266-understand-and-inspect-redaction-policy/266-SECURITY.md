---
phase: "266"
slug: understand-and-inspect-redaction-policy
status: verified
threats_open: 0
asvs_level: 1
created: "2026-11-20"
---

# Phase 266 — Security

> Per-phase security contract: threat register, accepted risks, and audit trail.

## Trust Boundaries

| Boundary | Description | Data Crossing |
|----------|-------------|---------------|
| Administrator to mounted Redaction route | The existing authorization hook gates route access and policy reads before the inspection is rendered. | Host policy, schema selection and deployed trigger definitions; potentially sensitive configuration. |
| Threadline to host PostgreSQL | The mounted inspector reads the selected schema's deployed trigger definitions; database errors and trigger source must not be exposed as raw values. | Schema names, trigger metadata and SQL function source. |
| PhoenixStorybook fixture to production renderer | Static stories pass deterministic fictional reports to the production presentation component and do not query host data or establish authorization. | Ordinary policy labels and fictional configured/deployed fields. |
| Story and proof documentation to operator | Native stories and the journey inventory describe the mounted job and identify which claims require mounted proof. | Route, job, fixture and proof references; no claim of historical-row or export scrubbing. |

## Threat Register

| Threat ID | Category | Component | Severity | Disposition | Mitigation | Status |
|-----------|----------|-----------|----------|-------------|------------|--------|
| T-266-01 | Information Disclosure | Mounted renderer, schema and error helpers | high | mitigate | Existing authorization gate and mounted private-canary/no-leak assertions remain in `test/threadline/operator_surface/live/policy_redaction_live_test.exs`; escaped boundary rendering is covered by the mounted owner. | closed |
| T-266-02 | Spoofing | Ordinary story and fixture | medium | mitigate | `ordinary.story.exs` passes deterministic fixture data to `PolicyRedactionLive.inspection`; the Storybook contract rejects repository reads, fake event handlers and claims of live authorization. | closed |
| T-266-03 | Tampering | Configured zero-count display | medium | mitigate | The mounted owner selects the configured support schema and asserts each zero-count heading alongside its exact explanatory text; no-policy proof remains separate. | closed |
| T-266-SC | Tampering | Package installation | high | mitigate | No package was added or installed for this phase. Existing locked dependencies were checked in isolated paths; the conditional package-legitimacy gate was not invoked. | closed |
| T-266-04 | Information Disclosure | Scene fixtures and error text | high | mitigate | Storybook contracts keep ordinary fixtures separate from sensitive canaries and stress values, escape boundary text, and reject the private deployed-source sentinel from rendered output. | closed |
| T-266-05 | Tampering | Unavailable, partial, no-policy and invalid presentation | medium | mitigate | Named production-rendered stories and mounted assertions keep unreadable, invalid, no-policy, drift and match outcomes distinct. | closed |
| T-266-06 | Spoofing | Story provenance and controls | medium | mitigate | Static story contracts verify the read-only boundary, source ownership and canonical route/job/proof references; dynamic behavior remains assigned to mounted owners. | closed |
| T-266-07 | Spoofing | Flow guide and evidence handoff | medium | mitigate | The PhoenixStorybook flow renders documentation only, links the six named state stories, and states that navigation, authorization, reads, refresh and mutation are not simulated. | closed |
| T-266-08 | Information Disclosure | Preview process and review evidence | high | mitigate | The served preview was tied to the authoritative checkout on port 4100 and isolated PostgreSQL port 5433; canary/no-leak checks remain in place, and tracked artifacts contain no machine-specific paths or sensitive canary values. | closed |
| T-266-09 | Repudiation | Presentation review and summary | medium | mitigate | Plan summaries, the presentation review and the fix/review records retain command outcomes, source identities, limitations and non-fresh browser evidence without promoting it to a new pass. | closed |

*Status: open · closed · open — below high threshold (non-blocking)*
*Only open threats at or above the configured high threshold count toward `threats_open`.*

## Accepted Risks Log

No accepted risks.

## Security Audit Trail

| Audit Date | Threats Total | Closed | Open | Run By |
|------------|---------------|--------|------|--------|
| 2026-11-20 | 10 | 10 | 0 | GSD threat audit |

## Audit Notes

All phase plans contained threat models. The configured security level is ASVS 1 with a high blocking threshold. The ten unique mitigations are present in the mounted tests, static-story contracts, plan summaries or served-preview evidence; no blocking threat remains. Under the phase workflow's ASVS 1 rule, no deeper auditor dispatch was required after the high-severity mitigations were confirmed.

Starting the authorized preview also triggered one logged automatic cleanup `UPDATE` against existing export-job rows. The log did not report the affected-row count; no follow-up database query or mutation was made. The incident and evidence limit are recorded in `266-PRESENTATION-REVIEW.md`.

## Sign-Off

- [x] All threats have a disposition (mitigate / accept / transfer)
- [x] Accepted risks documented in Accepted Risks Log
- [x] `threats_open: 0` confirmed
- [x] `status: verified` set in frontmatter

**Approval:** verified 2026-11-20
