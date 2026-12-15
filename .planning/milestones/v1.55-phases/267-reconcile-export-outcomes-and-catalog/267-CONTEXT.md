# Phase 267: Reconcile Export Outcomes and Catalog - Context

**Gathered:** 2026-11-25
**Status:** Approved for execution
**Source:** Selected v1.55 requirements and prior accepted Export decisions

<domain>
## Phase Boundary

Reconcile the ready, unavailable, and denied meanings for the existing `job.operator-export-status` task across its production status presentation and two PhoenixStorybook entries. The canonical job is “Review export jobs, refresh status, download completed output, and return to its search.” The example `/exports` route is host-authorized for an authenticated operator and its export capability is admin-only; support has no export capability in that host. Keep the production route and its actual host authorization authoritative. The stories are static examples and do not prove or simulate authorization, refresh, download, navigation, persistence, or return behavior.

This is a fresh successor scope. It does not reopen v1.52, v1.53, or v1.54, change their archived verdicts, or claim retroactive verification. Actor History, Redaction, and SEED-009 remain carried forward.

</domain>

<decisions>
## Implementation Decisions

### Export outcome meaning
- **EXP-05:** The production status presentation distinguishes ready, unavailable, and denied outcomes with clear words and tells the operator whether download is permitted. Preserve the existing runtime behavior and public contracts; limit production edits to the presentation needed to make those meanings clear.
- Keep pending, failed, expired, and invalid-context behavior within its existing contract. Do not expand this phase into a general export lifecycle redesign.
- Do not describe an export job as an `AuditTransaction` or `AuditAction`. Keep Threadline's `ActorRef` distinct from the person using the operator UI.

### Storybook catalog and traceability
- **STORY-04:** Provide a distinct `export_job_history` PhoenixStorybook component story with meaningful supported job-history variations, including ready and unavailable, rendered through the current production component and deterministic fixtures. Do not invent a denied export-job row: denial belongs to the host's export capability fallback, with no job rows.
- **STORY-05:** Provide a distinct `operator_export_status` flow story for the `/exports` job. Its native story documentation states that the preview is static and that its controls do not perform live navigation, authorization, refresh, or downloads. Show the actual Export capability fallback through the existing denied screen story, separately from job-history rows.
- **TRACE-02:** Register both stories in the existing Storybook indexes and extend the existing `operator-journey-inventory.json` Export entry with the canonical job, `/exports` route, relevant states and fixtures, production sources, story sources, and applicable proof owners. Do not create a parallel registry or imply a role beyond the route's host authorization.
- Keep story documentation, fixture provenance, and operational caveats outside `.threadline-ui`; keep that wrapper limited to rendered Threadline UI.

### Current-source proof
- **VERIFY-02:** The existing `storybook_stories_test.exs` proves both stories render through current production sources. The existing `operator-route-evidence.test.ts` owns a literal expected set containing both planned story paths, independent of the current inventory and source files, so its negative control detects omission of either story alone or story plus its inventory row.
- Keep static composition proof distinct from mounted `/exports` behavior. Run the existing mounted Export owner only for production-visible behavior changed by this phase. Do not repeat broad historical suites or change archived verification receipts.

### Brand and operator craft
- Use the approved Threadline brand, existing production variants, and the established operator-language and first-time operator review conventions. Keep routine healthy content quiet, outcome words explicit, useful recovery tied to the actual state, and color supplementary to text. The ready/unavailable/denied distinction spans the production status presentation and catalog; denial remains a route/capability fallback rendered by `UnsupportedView` with `Unsupported.export_denied_descriptor/1`, not a job readiness value. The generic `UI.Data.data_state(reason: :unauthorized)` story is not the mounted Export denial.
- Use PhoenixStorybook for static component and flow inspection. Keep the existing preview on port 4100 and use the task-owned database on port 5433 only when a check needs it; preserve all existing consumed windows and safety stops.

### the agent's Discretion
- Choose the smallest source-grounded presentation and story changes that fulfill the requirements, reusing current Export components, fixture helpers, Storybook index patterns, inventory structure, and focused test owners.
- Determine which ready/unavailable/denied fields or copy need adjustment by reading the current production renderer, presentation helpers, existing fixtures, and mounted assertions. Do not infer semantics from story labels alone.
- Add only the assertions needed to prove the planned stories render correctly and remain omission-sensitive. Keep tests and runtime inputs independent of `.planning/`.

</decisions>

<canonical_refs>
## Canonical References

**Downstream agents MUST read these before planning or implementing.**

### Scope and project constraints
- `.planning/ROADMAP.md` — Phase 267 goal, success criteria, delivery boundary, and proof owners.
- `.planning/REQUIREMENTS.md` — selected v1.55 requirements, future candidates, and exclusions.
- `.planning/STATE.md` — active phase, preserved safety stops, carry-forward items, and backup-branch constraint.
- `AGENTS.md` — repository architecture, verification limits, Storybook rules, checkout/preview ownership, and privacy requirements.
- `.planning/conventions/research-verification-and-efficiency.md` — current verification and delivery policy.
- `.planning/conventions/operator-language-and-journey-curation.md` — canonical job, route, actor, story, and proof-link conventions.

### Existing Export decisions and source of truth
- `.planning/milestones/v1.52-phases/262-understand-export-outcomes-across-the-catalog/262-CONTEXT.md` — accepted Export outcome, brand, catalog, and static-preview decisions to carry forward where still in scope.
- `.planning/research/2026-11-25-next-milestone-selection.md` — current backup-vs-HEAD reconciliation, selected Export slice, and explicit scope fences.
- `examples/threadline_phoenix/e2e/support/operator-journey-inventory.json` — canonical `/exports` job, host access, states, fixtures, sources, and proof ownership.
- `lib/threadline/operator_surface/live/export_status_live/components.ex` — production job-history component.
- `lib/threadline/operator_surface/live/export_status_live.ex` — mounted route behavior and lifecycle.
- `lib/threadline/operator_surface/presentation.ex` — shared status labels and presentation helpers.
- `examples/threadline_phoenix/storybook/` — current Storybook story and index conventions.
- `examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs` — existing story rendering owner.
- `examples/threadline_phoenix/e2e/support/operator-route-evidence.test.ts` — existing source/catalog evidence owner.
- `test/threadline/operator_surface/live/export_status_live_test.exs` — mounted production-behavior owner, if changed presentation requires it.
- `examples/threadline_phoenix/e2e/tests/operator-route-states.spec.ts` — existing route lifecycle proof reference; do not repeat its broad browser suite for static catalog changes.

### Brand and UI review
- `brand/BRAND.md` — approved identity, semantic-color, typography, and voice rules.
- `brand/brand.json` — structured brand roles and tokens.
- `brand/assets/README.md` — approved brand assets and fonts.

</canonical_refs>

<specifics>
## Specific Ideas

The milestone recommendation selected Export first because its current shared production renderer and deterministic fixtures already exist, so a focused source/catalog repair can be verified without rebuilding a renderer. The missing planned component and flow stories should be restored selectively from the preserved branch only after checking their source against current production interfaces; do not restore unrelated CSS, shared UI, inventory, fixture, or Actor History changes wholesale.

</specifics>

<deferred>
## Deferred Ideas

- Restore Actor History only after current renderer APIs, fixtures, and its complete story slice are reconciled.
- Restore Redaction stories only when production presentation faithfully distinguishes their planned states.
- Re-triage remaining SEED-008 operator UI work and the dormant SEED-009 parser issue separately.
- Broad catalog redesign, shared styling changes, export generation or persistence changes, authorization and route changes, protected-download changes, public API changes, full-catalog screenshot matrices, new dependencies, Fablebook/React migration, release, tag, push, and publication are out of scope.

</deferred>

---

*Phase: 267-reconcile-export-outcomes-and-catalog*
*Context gathered: 2026-11-25*
