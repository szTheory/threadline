# Phase 254: Scope the Core Investigation Stories — Research

**Researched:** 2026-11-15
**Domain:** Phoenix LiveView task inventory, production component reuse, PhoenixStorybook proof boundaries
**Confidence:** HIGH for existing route/job/fixture ownership; MEDIUM for which static compositions remain useful after a small pilot.

> Research provenance: two focused GSD researcher attempts did not produce an artifact. This orchestrator synthesis is based on direct source inspection and the existing brand/admin and journey research; it does not claim a separate researcher completed the work.

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions

- Use `job.acme-4521-investigation`, the canonical ordinary Acme #4521 fixture, and the current route/job/state inventory. Do not build a second coverage registry.
- Trace Home → Timeline → Transaction → History drawer → Row history with audience, actor/access, domain meaning, route/state, outcome and mounted proof ownership.
- Select only high-value static compositions that can faithfully reuse production renderers with low churn. No five duplicated full-page stories.
- Any proposed story records audience/actor, access context, domain meaning, job/route or flow step, fixture and represented state. State dispositions remain accurate.
- Review the complete task for purpose, hierarchy, Threadline vocabulary, cognitive load, content density, responsive composition and outcome.
- Phase 254 maps only. No runtime UI, route, API, permission, database or behavior changes. Static Storybook proof remains separate from mounted behavior proof.
- Keep Phoenix LiveView/HEEx, example-only PhoenixStorybook, approved brand and deterministic ordinary data. Ordinary product examples stay separate from long-content stress data.
- Do not reopen v1.48; do not call Retention's ordinary scrolling or resolved ID/Outcome allocation a defect; do not claim automated review proves human comprehension.
</user_constraints>

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|-----------------|
| INV-01 | Trace the existing Acme #4521 Support investigation across the five inventory routes, using the ordinary fixture and its real audience, access, domain meaning, outcome and proof owners. | Existing `job.acme-4521-investigation`, `scenario.acme-4521-investigation`, `route.home`, `route.timeline`, `route.transaction`, `route.drawer`, and `route.row` entries already carry these identities. Reuse those records and point to their source/proof IDs. |
| INV-02 | Identify production-renderer reuse candidates and exclusions without duplicating the whole-app inventory or forcing page stories. | `TimelineLive.Changes.change_list/1` and shared `UI` components are callable renderers; full LiveViews own route/query lifecycle, while row history reads through the configured Repo and scope. Candidate selection must preserve those boundaries. |
| STORY-02 | Bind each proposed example to the investigation job, audience/actor, access context, domain meaning, route/flow step, fixture and represented state. | Storybook already documents fixture provenance and static proof limits in its operations stories; the investigation inventory supplies the canonical identifiers and access contract. |
</phase_requirements>

## Summary

The source of truth is already unusually complete. The journey inventory names all five steps, shares one job identity, links the Acme #4521 ordinary scenario to the seeded actor and correlation, identifies the record key as runtime-resolved, records host authentication and organization-scoped read access, and distinguishes mounted and database proof owners. Phase 254 should produce a short, human-readable index into those existing records, not restate their route/state catalog.

The mounted product flow and Storybook have different jobs. Existing Playwright owners exercise real authenticated routes, committed query strings, return context and focus. Storybook's current smoke covers ten component/pattern/operations entries and checks framing, theme and outer overflow; it does not establish that this multi-route job works. Keep that proof split visible in the map.

For the next phase, the safest initial static review target is a bounded **transaction identity and before/after value composition** built from the shared production detail-header/reference/value components, using ordinary Acme #4521 language and data. Treat it as a static content excerpt, with no fake route actions. Reuse a complete route renderer only if the mapper verifies that its interactive behavior can be omitted without changing its meaning; otherwise exclude it. This recommendation is intentionally conditional because the existing Transaction change-list helper contains route links and the RowHistory LiveComponent reads current database state.

## Existing Source Map

| Step | Canonical inventory identity | Domain meaning and represented outcome | Current proof owner and limit |
|------|------------------------------|----------------------------------------|-------------------------------|
| Home | `route.home`, journey order 0 | Find the seeded Acme ticket/reply through correlation or record lookup. The support operator has authenticated, read-only, organization-scoped access. | `source-home-*` identifies lookup handlers, host authorization/scope and the seed anchors. Existing Playwright owners include the Phase 251 Home lifecycle and `operator-earned-flows.spec.ts`; these are owners, not a fresh acceptance receipt. |
| Timeline | `route.timeline`, journey order 1 | Apply the committed correlation/time/table query and locate the matching captured reply. Empty, invalid, pending and degraded states remain distinct from the ordinary populated case. | `operator-timeline-investigation-flow.spec.ts` has a synthetic query-to-transaction test; the inventory explicitly says it is not proof of seeded #4521. Other proof IDs cover seeded correlation and separate state cases. |
| Transaction | `route.transaction`, journey order 2 | Inspect one AuditTransaction's captured AuditChanges, linked actor/action/context and before/after values. Do not collapse the transaction, action and request into one concept. | Renderer and ExUnit source owners cover populated/empty values and actor/context; browser test starting at line 671 uses a synthetic post. It proves real URL/query navigation but not the seeded fixture. |
| History drawer | `route.drawer`, journey order 3 | Inspect a selected row within the transaction; as-of selection changes the displayed snapshot. Closing returns to the same transaction and restores focus. | Inventory links to `JS.push_focus()`/patch behavior, row-history component contracts and the mounted transaction-origin return/focus owner. The component loads from Repo; a static story cannot prove its data or focus lifecycle. |
| Row history | `route.row`, journey order 4 | Follow the `ticket_replies` row across captured states; record ID is resolved from the seeded change at runtime. Timeline-origin return retains committed filters. | `operator-earned-flows.spec.ts` owns dynamic row-key lookup and safe return; LiveView/component tests own snapshots, deleted/before-horizon and error states. None is a new visual receipt. |

Canonical journey and fixture records: [`operator-journey-inventory.json`](../../../examples/threadline_phoenix/e2e/support/operator-journey-inventory.json) IDs above; `scenario.acme-4521-investigation` points to the manifest ticket/correlation, `Seed.Anchors.seed_acme_close/1`, the #4521 database contract and existing journey owners. [`brand/BRAND.md`](../../../brand/BRAND.md) remains the visual/voice source; the map must cite user-facing vocabulary separately from stable route/module names.

## Renderer and Storybook Findings

- The Timeline's row renderer is a public Phoenix component, `Threadline.OperatorSurface.Live.TimelineLive.Changes.change_list/1`. It emits transaction and row-history links from production helpers. Showing active-looking links in a static Storybook story would imply route behavior that Storybook does not provide. Do not include it unless an already-supported inert composition can preserve the same meaning without production behavior changes.
- Transaction details are rendered by a LiveView. Its header contains shared `UI.Page.detail_header`, `UI.Display.ref` and `UI.Display.full_value` components, but its before/after row wrapper is a private helper and includes clipboard controls. The reusable detail/value pieces are suitable for a static visual excerpt; that excerpt does not prove the complete transaction screen or row renderer.
- Row history is a `Phoenix.LiveComponent`; `update/2` queries `Threadline.row_history/3` and `Threadline.as_of/4` using the supplied Repo and scope. A story must not mount it with a live Repo or pretend static arrays are its database result. The full row-history route also binds URL parsing and safe-return paths.
- Home's lookup forms and Timeline's query controls are LiveView actions and URL state. Static field examples can review the underlying controls, but cannot stand in for this task's search or authorization behavior.
- The current Storybook smoke lists foundations, primitives, forms, states, overlays, data display, groups, patterns, Export and Retention. It covers 320/375/768px and theme/root overflow. Existing operator group/pattern stories reuse production `UI` components but use separate demonstration data; they are not the canonical #4521 task.
- The Retention story demonstrates the right proof vocabulary: it states fixture provenance and that its static projections do not establish SQL, persistence, authorization or reconnect behavior. Apply the same precision to any new static excerpt.

Relevant sources: [`TimelineLive.Changes`](../../../lib/threadline/operator_surface/live/timeline_live/changes.ex), [`TransactionLive`](../../../lib/threadline/operator_surface/live/transaction_live.ex), [`RowHistoryComponent`](../../../lib/threadline/operator_surface/live/row_history_component.ex), [Storybook smoke](../../../examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts), [Storybook contracts](../../../examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs), [Retention story](../../../examples/threadline_phoenix/storybook/operations/retention.story.exs), [mounted investigation owner](../../../examples/threadline_phoenix/e2e/tests/operator-timeline-investigation-flow.spec.ts).

## Recommended Map Shape and Selection Rules

Create `254-STORY-MAP.md` as a concise table keyed by existing job/route/scenario IDs. For each of the five rows record: operator job, ordinary fixture, actor and scoped access, domain question/outcome, route and state, current mounted/database owner, Storybook disposition, reuse rationale or exclusion, and proof limit. Link to `uiCoverage` and `sourceRefs`/`proofRefs` rather than copying the many per-route states.

For each **included** candidate, require the exact metadata from STORY-02 and explicitly mark any represented state as static. Use one ordinary scenario throughout. If no route/page renderer can be reused honestly, recommend only a component-level excerpt, mark the whole screen/transition excluded, and say what Storybook cannot prove. Keep long-content cases under their existing stress fixture identities and separate from normal data.

Do not add a component extraction, fixture registry, browser/viewport matrix, dependency or CI job merely to make a story fit. If a proposed story needs one of those changes, record it as excluded/deferred and keep the mounted journey as the behavior owner.

## Validation Architecture

Phase 254 changes planning evidence only. Its cheap checks should validate the existing JSON inventory and confirm that each required job/route/scenario identity and proof owner exists, then inspect the map's links, IDs and candidate/exclusion coverage against those source entries. `git diff --check` catches formatting damage. No product test suite can establish that prose accurately interprets the source; use an independent plan/map review against the cited source locators and keep the claim limited to traceability.

Do not run the Storybook or Playwright checks for this mapping-only phase. Phase 255 should reuse the existing Storybook ExUnit contract and representative-story Playwright smoke after its stories change. Phase 256 owns the mounted journey, focused accessibility/keyboard/responsive checks and matched captures. Existing Storybook tests prove static composition contracts; mounted tests prove host behavior. Neither proves operator comprehension.

| Requirement | Owner / proof boundary | Phase 254 validation |
|---|---|---|
| INV-01 | Semantic job/scenario and five route records in `operator-journey-inventory.json`; seed identity remains in Manifest/Anchors; current test names are proof owners only. | Parse JSON; assert required identities and all five route IDs; trace each map row to inventory source/proof IDs and label synthetic browser tests accurately. |
| INV-02 | Production component/source shape versus route and LiveComponent behavior. | Inspect renderer declarations and referenced production source; every row has a reuse candidate or explicit exclusion reason; ensure no proposed Storybook navigation or database proof. |
| STORY-02 | Proposed story metadata comes from existing job, route, scenario and access records. | Check each included composition records audience/actor, access, domain meaning, route/step, fixture and state; links resolve to existing canonical identities. |
