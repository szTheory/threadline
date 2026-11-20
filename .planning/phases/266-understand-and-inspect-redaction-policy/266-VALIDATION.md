---
phase: "266"
slug: "understand-and-inspect-redaction-policy"
status: draft
nyquist_compliant: false
wave_0_complete: false
created: "2026-11-20"
---

# Phase 266 — Validation Strategy

> Focused validation contract for the existing Redaction inspection task. No test or browser command has been run for this phase yet.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | Root ExUnit mounted LiveView tests; example PhoenixStorybook ExUnit story contract; existing Playwright route-state owner |
| **Config file** | `config/test.exs`; `examples/threadline_phoenix/config/test.exs` |
| **Quick run command** | `DB_HOST=127.0.0.1 DB_PORT=5433 mix test test/threadline/operator_surface/live/policy_redaction_live_test.exs` |
| **Full phase-scope command** | Run the root mounted owner and example story contract separately with `DB_HOST=127.0.0.1 DB_PORT=5433`; see the requirement map below. This is not the full repository suite. |
| **Estimated runtime** | Target less than 30 seconds per focused command; not measured during planning |

Both test configs default `DB_PORT` to `5432`. Every database-backed command in this phase must set `DB_HOST=127.0.0.1 DB_PORT=5433` explicitly. Never run the repository-wide root suite or the broad browser suite under this phase's scoped validation contract.

---

## Sampling Rate

- **After each mounted-test change:** Run the focused root owner command above.
- **After each Storybook story, fixture, or inventory change:** Run `cd examples/threadline_phoenix && DB_HOST=127.0.0.1 DB_PORT=5433 mix test test/threadline_phoenix_web/storybook_stories_test.exs`.
- **After the plan wave:** Run both focused commands; capture each exit status and output in the phase summary.
- **Before `$gsd-verify-work`:** Both focused owners must pass. Complete the bounded live Storybook visual review described below at milestone closeout.
- **Max feedback latency:** Target less than 30 seconds per focused command; measure actual timing during execution and stop if a command resolves to an unapproved broad suite.

---

## Per-Task Verification Map

Task IDs and waves are assigned by the planner. Keep these requirement-to-owner links intact if the plan numbering differs.

| Task ID | Plan | Wave | Requirement | Threat Ref | Secure Behavior | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|------------|-----------------|-----------|-------------------|-------------|--------|
| Planner assigned | 01 | 1 | RED-01, RED-04 | T-266-01 | Configured zero-count explanations remain distinct from no-policy, unavailable, invalid-schema and canary data. | mounted integration | `DB_HOST=127.0.0.1 DB_PORT=5433 mix test test/threadline/operator_surface/live/policy_redaction_live_test.exs` | Yes; add the configured-schema assertions | pending |
| Planner assigned | 01 | 1 | RED-02, RED-03 | T-266-02 | Static stories use deterministic ordinary data and make no mounted authorization, DB, refresh, focus or mutation claim. | story contract | `cd examples/threadline_phoenix && DB_HOST=127.0.0.1 DB_PORT=5433 mix test test/threadline_phoenix_web/storybook_stories_test.exs` | Yes; extend for Redaction story and inventory references | pending |
| Planner assigned | 01 | 1 | RED-05 | T-266-01 | The affected inspection task preserves accessible labels, visible status words and responsive production layout. | focused browser/visual review | Existing Redaction route-state Playwright owner only if the current run limits permit; otherwise retain live task presentation for the explicit closeout review. Never use the runner's default database port. | Yes; use existing route-state owner | pending |

---

## Wave 0 Requirements

Existing ExUnit, story contract, Playwright and Storybook infrastructure covers the phase. No new framework or shared fixture setup is required. Add the missing configured-schema proof and story assertions as implementation tasks; they are not Wave 0 prerequisites.

---

## Manual-Only Verifications

| Behavior | Requirement | Why Manual | Test Instructions |
|----------|-------------|------------|-------------------|
| Maintainer review of the live Redaction screen and flow in PhoenixStorybook | RED-01, RED-02, RED-03, RED-05 | The maintainer explicitly requested a live Chrome review at milestone end and will provide any task-specific feedback. | At closeout, open PhoenixStorybook from the authoritative working checkout at port 4100 in Chrome. Review only the Redaction screen and flow at 390×844 and 1440×900 in light and dark modes; inspect keyboard focus and status cues. Do not use saved screenshots as the review surface, duplicate a preview, or exceed existing browser/zoom/foreground limits. Capture feedback; complete only bounded quick cleanup and place larger items in the rolling backlog. |

This review is the requested closeout boundary, not a substitute for the automated mounted or story contract owners. Static stories do not prove live routing, authorization, database reads, refresh, or mutation behavior.

---

## Validation Sign-Off

- [ ] All plan tasks have a scoped automated verify or a documented Wave 0 dependency
- [ ] Sampling continuity: no 3 consecutive implementation tasks without an automated verify
- [x] Wave 0 infrastructure exists; missing behavior assertions are planned as implementation work
- [ ] No watch-mode flags
- [ ] Focused command latency measured and within the approved run limits
- [ ] `nyquist_compliant: true` set in frontmatter after validation

**Approval:** pending
