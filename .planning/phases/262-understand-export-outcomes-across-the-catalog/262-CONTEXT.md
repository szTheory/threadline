# Phase 262: Understand Export Outcomes Across the Catalog - Context

**Gathered:** 2026-11-19
**Status:** Ready for planning
**Source:** PRD Express Path (.planning/REQUIREMENTS.md)

<domain>
## Phase Boundary

Make the existing export job outcomes and next permitted actions understandable across the shared production UI and its focused PhoenixStorybook entries. Cover only `job.operator-export-status`; retain the canonical job, route, fixture, state, source, and proof links. This phase does not change export behavior or prove the mounted task flow; Phase 263 owns those behavior and final accessibility claims.

</domain>

<decisions>
## Implementation Decisions

### Export outcomes and operator language
- **D-01 (EXP-01):** Pending, ready, failed, expired, unavailable, denied, and invalid-context outcomes must be distinguishable through words and non-color cues, with the next permitted action clear.
- **D-02 (COPY-01):** Labels and messages must plainly describe the selected search/scope, export status, download, and safe return. An export job must not be described as an `AuditTransaction` or `AuditAction`.

### Brand and catalog
- **D-03 (BRAND-01):** Export controls, status cues, and messages use the approved brand tokens and remain legible in PhoenixStorybook light and dark modes. Preview canvases stay transparent unless a story intentionally presents a Threadline product surface.
- **D-04 (STORY-01):** Keep the relevant component and variation, existing group or pattern when one exists, export screen states, and user-flow guide separately inspectable. Use deterministic existing fixtures and production renderers. Put accurate static-preview limits in native PhoenixStorybook descriptions, outside `.threadline-ui`.
- **D-05 (TRACE-01):** Link every in-scope export story and flow entry through the existing `operator-journey-inventory.json` to its job, route, fixture, source, state, and applicable proof owner. Do not create another catalog or coverage registry.

### the agent's Discretion
- Choose the least disruptive shared-component and story edits that satisfy the locked requirements, following established Phoenix LiveView/HEEx and PhoenixStorybook patterns.
- Use Impeccable and the approved brand as design judgment for hierarchy, visual craft, responsive composition, and copy; keep that judgment distinct from executable rendering and mounted behavior evidence.
- Reuse the canonical inventory and existing mounted/browser proof owners. Add or adjust checks only where an acceptance claim lacks an existing reliable owner.
- Keep static stories inert and honest; never imply that fixtures prove authorization, persistence, refresh, downloads, focus, mutation, or adopter comprehension.

</decisions>

<canonical_refs>
## Canonical References

**Downstream agents MUST read these before planning or implementing.**

### Scope and project constraints
- `.planning/ROADMAP.md` — Phase 262 goal, success criteria, and evidence boundary.
- `.planning/REQUIREMENTS.md` — approved v1.52 requirements and exclusions.
- `.planning/PROJECT.md` — product constraints and zero-human-verification policy.
- `AGENTS.md` — repository workflow, preview, catalog, and privacy rules.
- `.planning/MILESTONE-GUIDE.txt` — milestone quality and selection bar.

### Brand and review evidence
- `brand/BRAND.md` — signed-off Threadline identity, visual system, and voice.
- `brand/brand.json` — structured brand roles and theme tokens.
- `brand/assets/README.md` — asset and font usage.
- `.planning/quick/261119-o9z-make-threadline-storybook-previews-follo/FEEDBACK.md` — live review findings, preview-theme root cause, and refresh lesson.
- `.planning/milestones/v1.51-phases/260-browse-individual-components-and-meaningful-variations/260-UI-REVIEW.md` — prior visual review findings; advisory, not a mandate to repair unrelated areas.

### Export implementation and source of truth
- `examples/threadline_phoenix/e2e/support/operator-journey-inventory.json` — sole map of the export job, route, states, fixtures, story sources, and proof owners.
- `lib/threadline/operator_surface/live/export_status_live.ex` — mounted export-status renderer and current lifecycle events.
- `lib/threadline/operator_surface/live/export_status_live/components.ex` — shared export-job history presentation, status, and download affordance.
- `lib/threadline/operator_surface/presentation.ex` — current status labels, export readiness, and presentation helpers.
- `examples/threadline_phoenix/storybook/screens/exports/` — current deterministic export-state stories.
- `examples/threadline_phoenix/e2e/tests/operator-route-states.spec.ts` — existing mounted export-state scenario owner.
- `examples/threadline_phoenix/e2e/tests/operator-accessibility.spec.ts` — existing mounted keyboard/theme/viewport proof owner.

</canonical_refs>

<code_context>
## Existing Code Insights

### Reusable Assets
- `Threadline.OperatorSurface.Live.ExportStatusLive.Components.job_history/1` renders the same job-history surface used by the mounted `/exports` page and existing ordinary Storybook examples.
- `Fixtures.operations_exports/1` supplies deterministic populated, empty, loading, error, denied, partial, zero, many, and long-text screen states.
- PhoenixStorybook already has separate component stories and nine export screen stories; refine the existing hierarchy and add a separate user-flow guide only where the current catalog lacks the task-level connection.

### Established Patterns
- Keep story descriptions and traceability metadata in PhoenixStorybook's native documentation, not inside Threadline's themed render wrapper.
- The current inventory already maps `job.operator-export-status`, `/exports`, the export source files, state fixtures, and two mounted proof owners. Update it in place when the story/source mapping changes.
- The mounted export page owns refresh, authorization, query scope, protected download, and return behavior. Storybook examples only render static, deterministic states.
- Threadline operator styles are embedded into a running Phoenix VM at compile time; CSS edits need the active app process reloaded before the live route can reflect them. Preserve the current preview and its isolated database during review.

### Integration Points
- Shared status/copy adjustments flow from `ExportStatusLive.Components` and its presentation helpers to `/exports` and the related native stories.
- Catalog additions or edits link to the existing inventory entry and preserve mounted proof ownership in the existing E2E files.

</code_context>

<specifics>
## Specific Ideas

- The initial slice is the existing export-status job. The live review specifically called out generic Alert treatment, misleading dark preview surroundings, and theme-mode mismatch; those findings guide craft but do not expand this phase beyond export UI.
- Treat the interface as a calm operator tool: state the actual export outcome and next step, with color as reinforcement rather than the only signal.
</specifics>

<deferred>
## Deferred Ideas

- Phase 263 owns the mounted export lifecycle and final responsive/accessibility acceptance.
- Repeat this quality pass across additional operator jobs in later milestones; do not claim the whole catalog is finished here.
- Custom on-brand SVG icons remain a future option only if a concrete workflow review finds an icon-recognition gap after labels and hierarchy are sound.
- Do not import broad `SEED-008` scope or build a product-wide screenshot/theme matrix in this phase.

</deferred>

---

*Phase: 262-understand-export-outcomes-across-the-catalog*
*Context gathered: 2026-11-19*
