# Phase 270: Review one Evidence snapshot and its proof history - Context

**Gathered:** 2026-12-07
**Status:** Ready for planning

<domain>
## Phase Boundary

Complete one host-authorized Evidence review task: start from Retention's existing subject-scoped handoff, select the Offboarded Co retention-run snapshot in Evidence, understand what its recorded status establishes, open proof history, and return to latest with the same subject and exact reference. Catalog the truthful screen states and distinct first-time and repeat paths in PhoenixStorybook, while mounted owners retain proof for authorization, query behavior, and navigation.

This phase does not change storage, schema, public APIs, route keys, roles, support scope, authorization policy, evidence writes, or Retention policy behavior. It does not add a broad Evidence catalog, arbitrary detail or provenance rendering, new loading behavior, or a claim of successful retry recovery.

</domain>

<decisions>
## Implementation Decisions

### Task flow and query context
- The first-time flow starts from Retention's existing Review evidence handoff, which selects the retention_run subject. Evidence latest remains the place where the admin selects the exact Offboarded Co run.
- The repeat path opens Evidence with its selected subject and exact reference already in the URL.
- Proof-history navigation and the return-to-latest control preserve the same subject and exact reference. The return destination is latest for that reference, not an unfiltered subject view.
- Keep existing route and query keys. Human-facing copy may say Retention run while query values continue to use retention_run.

### Recorded claim and disclosure
- Show the selected subject, exact reference, recorded time, status, verdict, and only existing summary and provenance presentation.
- Explain that Proven describes the recorded snapshot. It does not independently establish purge completion, complete capture, or absence of other activity.
- Keep arbitrary Evidence detail, provenance values, and actor identifiers out of the operator display. Recorded writer and entrypoint remain caller-overridable metadata, not authenticated identity.
- Treat Offboarded Co as the retention boundary fixture it is; do not describe it as an account-departure lifecycle or general retention proof.

### Storybook catalog and proof
- Use PhoenixStorybook's production-rendered screen and distinct populated, no-match, read-failure, and host-capability-disabled examples.
- Provide separate first-time and repeat-review flow stories, linked from the existing canonical journey inventory.
- Static stories establish presentation and catalog composition only. They do not simulate mounted routing, authorization, database reads, or successful retry. Omit controls that cannot work in a static story.
- Preserve mounted Evidence owners for host authorization, current query behavior, separate outcomes, exact-reference navigation, and the real Retry control. Authentication denial remains a host route result.
- Keep loading not applicable because the current route has no rendered loading state.

### Accessibility and visual review
- Reuse the current Phoenix LiveView/HEEx presentation, shared production components, approved brand roles, and existing PhoenixStorybook conventions.
- Review the whole task and affected shared components with keyboard access, visible focus, long references at 320 CSS pixels, and both supported color themes.
- Keep ordinary fictional business data separate from stress cases. Use calm, exact operator language and no middle-dot separators.

### Decided autonomously
- Add no dependency or new catalog registry; the phase is contained by current PhoenixStorybook, shared renderers, and the canonical inventory, so this choice is cheap to revise if implementation evidence proves otherwise.

### the agent's Discretion
- Choose internal fixture helpers, story filenames, and test decomposition that match the closest current Evidence and task-walkthrough patterns.
- Keep implementation changes narrowly tied to the approved task and update every affected inventory/source locator in the existing registry.

</decisions>

<code_context>
## Existing Code Insights

### Reusable Assets
- Evidence route and renderer: lib/threadline/operator_surface/live/evidence_live.ex.
- Shared production components already used by Evidence: UI.Page, UI.Data, UI.Display, UI.Actions, plus the existing status and reference presentations.
- Mounted Evidence owner: test/threadline/operator_surface/live/evidence_live_test.exs.
- Existing seeded retention-run example and host walkthrough support: examples/threadline_phoenix/lib/threadline_phoenix/demo/manifest.ex, examples/threadline_phoenix/test/support/walkthrough_case.ex, and examples/threadline_phoenix/test/threadline_phoenix_web/walkthrough_evidence_test.exs.
- Canonical route/job/scenario/proof inventory: examples/threadline_phoenix/e2e/support/operator-journey-inventory.json.

### Established Patterns
- PhoenixStorybook screen examples use production presenters with deterministic fixtures; static stories do not stand in for mounted navigation or authorization.
- Native stories are grouped by user flows, screens, sections, patterns, and primitives. Material screen states are separate named stories.
- Existing brand direction uses exact values, readable words alongside status color, clear dark and light themes, and a calm, plain voice.
- Keep provenance summaries bounded and hide arbitrary metadata. Keep subject/reference URL state explicit.

### Integration Points
- Retention's Review evidence link already narrows Evidence to retention_run.
- Evidence history and latest navigation are mounted on the existing Evidence route and parse the current subject and subject_ref_json query parameters.
- The canonical inventory contains the Evidence review job, current route/source/proof links, and the Offboarded Co retention boundary scenario. Extend these entries rather than creating another registry.

</code_context>

<specifics>
## Specific Ideas

Use the Offboarded Co seeded run as the ordinary review example. Show the recorded verdict in the context of what is known and unknown, then let the reviewer inspect its proof history and return to the same run. Keep the interface focused on the record and the next useful action.

</specifics>

<deferred>
## Deferred Ideas

Additional Evidence subjects, typed detail fields, new retention metrics or policy behavior, a generalized Evidence catalog, public API changes, authentication or white-label features, and unrelated operator jobs remain outside this phase.

</deferred>
