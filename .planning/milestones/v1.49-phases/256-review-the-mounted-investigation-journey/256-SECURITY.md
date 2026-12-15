---
phase: "256"
slug: "review-the-mounted-investigation-journey"
status: verified
threats_open: 0
asvs_level: 1
created: "2026-11-15"
---

# Phase 256 — Security

> Per-phase security contract: threat register, accepted risks, and audit trail.

---

## Trust Boundaries

| Boundary | Description | Data Crossing |
|----------|-------------|---------------|
| Browser → existing authenticated LiveView | Real links and user input traverse host authorization, retained query, and mounted focus lifecycle. | Fictional audit values, routes, actor and correlation references. |
| Test/tool → owned app and database | Process identity, source, selected seed, and history must correspond to the service actually observed. | Loopback requests, app/database receipts, and read-only materialization digests. |
| Capture files → acceptance | Mutable local files, metadata, or historic receipts must not become false current proof. | Immutable screenshot bytes, measured conditions, source manifests, and review dispositions. |
| Selected component styles → shared production UI | A narrow visual correction could alter unrelated metadata, focus, or semantic color. | Scoped CSS selectors and existing rendered values. |

## Threat Register

| Threat ID | Category | Component | Severity | Disposition | Mitigation | Status |
|-----------|----------|-----------|----------|-------------|------------|--------|
| T-256-01 | Tampering | Seeded journey route/query assertions | medium | mitigate | The selected browser journey follows real emitted links, checks dynamic record identities, supported query state, return path, and focus; the static Storybook lane remains distinct from mounted behavior. See `256-VALIDATION.md` C5 and C13. | closed |
| T-256-02 | Spoofing | Current pair app/DB/source receipt | high | mitigate | Pair receipts bind the owned loopback listener, checkout, process, PostgreSQL system ID, production source, instrumentation, fixtures, and read-only selected materialization/history. See C8–C10, C16, and C17. | closed |
| T-256-03 | Tampering | Pair matching and capture storage | high | mitigate | The validator checks stable route/state/region/browser conditions, exact immutable bytes, measured zoom, source and fixture identity, and mutated negative controls. C16 confirms the accepted pair with only the documented helper transition. | closed |
| T-256-04 | Information disclosure | Materialization, DOM, screenshots | high | mitigate | The example uses ordinary fictional values, redaction checks, and canary rejection. Private source rows are hashed rather than serialized; native clipboard access is not used. The source/copy/security review found no leakage issue. | closed |
| T-256-05 | Denial of service | Browser/app/DB runs | medium | mitigate | Runs use owned loopback services, selected declarations, bounded background commands, zero retries, one worker, and documented stop/cleanup rules. Setup failures and shutdown observations are retained in `256-VALIDATION.md`. | closed |
| T-256-SC | Supply-chain tampering | Mix/npm locks and existing browser runner | high | mitigate | No dependency or lockfile change was made. The existing locked runner was reused; installed tooling stayed within ignored local dependencies. | closed |
| T-256-06 | Tampering | Conditional Transaction style owner | medium | mitigate | The visual adjustment was limited to the mounted-confirmed Transaction metadata scope. Production wording and routing contracts remain covered, CSS pins agree, and focused owner/style tests pass. | closed |
| T-256-07 | Tampering | Final runtime/capture custody | high | mitigate | The final pair was captured from the owned restarted app without resetting the pair database; strict source, fixture, materialization, history, browser-condition, and immutable-byte checks passed. Review custody passed C17. | closed |
| T-256-08 | Repudiation | Independent review and acceptance records | medium | mitigate | The pair binds independent source/copy/security and visual artifacts to the reviewed revision and exact capture bytes. The separate full-phase source review and its finding disposition are recorded with the verification artifacts. | closed |
| T-256-09 | Information disclosure | Final images/review artifacts | high | mitigate | Canary and redaction assertions run in the selected ordinary journey; the visual reviewer inspected the matched images and reported no disclosure finding. The evidence record states what was not inspected. | closed |
| T-256-10 | Denial of service | Verification and cleanup | medium | mitigate | Cheap checks preceded bounded browser work; only task-owned processes and databases were used. The known cleanup-task timeout is recorded as an operational observation, with no evidence of data loss or failed capture. | closed |

*Severity threshold: critical > high > medium > low. Only open threats at or above the configured high threshold count toward `threats_open`.*

## Accepted Risks Log

No accepted risks.

## Security Audit Trail

| Audit Date | Threats Total | Closed | Open | Run By |
|------------|---------------|--------|------|--------|
| 2026-11-15 | 11 | 11 | 0 | Codex |

## Sign-Off

- [x] All threats have a disposition (mitigate / accept / transfer)
- [x] Accepted risks documented in Accepted Risks Log
- [x] `threats_open: 0` confirmed
- [x] `status: verified` set in frontmatter

**Approval:** verified 2026-11-15
