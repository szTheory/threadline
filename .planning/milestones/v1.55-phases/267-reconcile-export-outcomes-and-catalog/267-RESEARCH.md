# Phase 267: Reconcile Export Outcomes and Catalog - Research

**Researched:** 2026-11-25  
**Domain:** Elixir, Phoenix LiveView, PhoenixStorybook, operator status presentation  
**Confidence:** MEDIUM — source and proof-owner findings are high confidence; the required meaning of a denied *component variation* needs careful reconciliation with the current ownership boundary.

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions

#### Export outcome meaning
- **EXP-05:** The production status presentation distinguishes ready, unavailable, and denied outcomes with clear words and tells the operator whether download is permitted. Preserve the existing runtime behavior and public contracts; limit production edits to the presentation needed to make those meanings clear.
- Keep pending, failed, expired, and invalid-context behavior within its existing contract. Do not expand this phase into a general export lifecycle redesign.
- Do not describe an export job as an `AuditTransaction` or `AuditAction`. Keep Threadline's `ActorRef` distinct from the person using the operator UI.

#### Storybook catalog and traceability
- **STORY-04:** Provide a distinct `export_job_history` PhoenixStorybook component story with meaningful ready, unavailable, and denied variations, rendered through the current production component and deterministic fixtures.
- **STORY-05:** Provide a distinct `operator_export_status` flow story for the `/exports` job. Its native story documentation states that the preview is static and that its controls do not perform live navigation, authorization, refresh, or downloads.
- **TRACE-02:** Register both stories in the existing Storybook indexes and extend the existing `operator-journey-inventory.json` Export entry with the canonical job, `/exports` route, relevant states and fixtures, production sources, story sources, and applicable proof owners. Do not create a parallel registry or imply a role beyond the route's host authorization.
- Keep story documentation, fixture provenance, and operational caveats outside `.threadline-ui`; keep that wrapper limited to rendered Threadline UI.

#### Current-source proof
- **VERIFY-02:** The existing `storybook_stories_test.exs` proves both stories render through current production sources. The existing `operator-route-evidence.test.ts` owns a literal expected set containing both planned story paths, independent of the current inventory and source files, so its negative control detects omission of either story alone or story plus its inventory row.
- Keep static composition proof distinct from mounted `/exports` behavior. Run the existing mounted Export owner only for production-visible behavior changed by this phase. Do not repeat broad historical suites or change archived verification receipts.

#### Brand and operator craft
- Use the approved Threadline brand, existing production variants, and the established operator-language and first-time operator review conventions. Keep routine healthy content quiet, outcome words explicit, useful recovery tied to the actual state, and color supplementary to text.
- Use PhoenixStorybook for static component and flow inspection. Keep the existing preview on port 4100 and use the task-owned database on port 5433 only when a check needs it; preserve all existing consumed windows and safety stops.

### the agent's Discretion
- Choose the smallest source-grounded presentation and story changes that fulfill the requirements, reusing current Export components, fixture helpers, Storybook index patterns, inventory structure, and focused test owners.
- Determine which ready/unavailable/denied fields or copy need adjustment by reading the current production renderer, presentation helpers, existing fixtures, and mounted assertions. Do not infer semantics from story labels alone.
- Add only the assertions needed to prove the planned stories render correctly and remain omission-sensitive. Keep tests and runtime inputs independent of `.planning/`.

### Deferred Ideas (OUT OF SCOPE)
- Restore Actor History only after current renderer APIs, fixtures, and its complete story slice are reconciled.
- Restore Redaction stories only when production presentation faithfully distinguishes the planned states.
- Re-triage remaining SEED-008 operator UI work and the dormant SEED-009 parser issue separately.
- Broad catalog redesign, shared styling changes, export generation or persistence changes, authorization and route changes, protected-download changes, public API changes, full-catalog screenshot matrices, new dependencies, Fablebook/React migration, release, tag, push, and publication are out of scope.
</user_constraints>

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| EXP-05 | Make ready, unavailable, and denied outcome meaning and download permission clear in production. | Current readiness/action helpers and renderer show the smallest presentation seam; see the denial boundary below. |
| STORY-04 | Add the `export_job_history` component story with meaningful outcome variations through current production rendering and deterministic fixtures. | Reuse `job_history/1`, `operations_exports/1`, and a dedicated story-render owner. Current denied data is not a job-history fixture. |
| STORY-05 | Add the `operator_export_status` flow story with static-preview limits in native docs. | Follow the existing native `:page` flow-guide pattern; use static links/docs only. |
| TRACE-02 | Index both stories and link them through the canonical Export job inventory. | Add source refs to the existing Export route and Storybook resource entries, plus applicable proof owners. |
| VERIFY-02 | Detect either planned story missing, even if its inventory entry is also removed; prove both render through current production sources. | Existing owners need explicit literal expected paths and two separate render assertions. |
</phase_requirements>

## Summary

Keep this as a source-grounded presentation and catalog repair. `job_history/1` already uses `Presentation.export_downloadable?/1` to decide whether it emits a download link, while readiness grouping and row status are separate inputs. The accepted runtime outcomes for readiness are `:ready`, `:preparing`, `:needs_attention`, and `:unavailable`; the function does not define a distinct denied readiness state. [VERIFIED: `lib/threadline/operator_surface/live/export_status_live/components.ex:20-78`; `lib/threadline/operator_surface/presentation.ex:283-326`]

The clearest mismatch is denial ownership. `operations_exports(:denied)` yields no jobs. The current `/exports` route renders the Export-capability fallback through `UnsupportedView.unsupported_view/1` and `Unsupported.export_denied_descriptor/1` (`Export access needed`, `You do not have access to exports`). The existing `screens/exports/denied.story.exs` instead renders generic `UI.Data.data_state(reason: :unauthorized)` copy for audit-data access. That story is not a faithful specimen of the mounted Export denial. [VERIFIED: `examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/fixtures.ex:368-429`; `lib/threadline/operator_surface/live/export_status_live.ex:242-245`; `lib/threadline/operator_surface/unsupported.ex:45-56`; `examples/threadline_phoenix/storybook/screens/exports/denied.story.exs:1-29`] Do not create a new persisted job status. Update the existing denied screen story to render the same Export fallback component and descriptor as the mounted route; keep the mounted owner authoritative for live capability behavior.

**Primary recommendation:** Reuse current renderers and fixtures; treat the `:partial` completed job with no file path as unavailable, and the Export-specific `UnsupportedView` fallback as denied. Update the existing denied screen story to match that fallback, keep denial distinct from job readiness, and do not portray static output as a live permission or download result. [VERIFIED: `examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/fixtures.ex:386-391`; `lib/threadline/operator_surface/live/export_status_live.ex:242-245`; `lib/threadline/operator_surface/unsupported.ex:45-56`]

## Architectural Responsibility Map

| Capability | Primary Tier | Secondary Tier | Rationale |
|------------|-------------|----------------|-----------|
| Decide export readiness and whether the output action is available | API / Backend | Frontend Server (SSR) | `Presentation` defines readiness; the LiveView component consumes that result for its action branch. |
| Render `/exports` and its job history | Frontend Server (SSR) | API / Backend | The shared HEEx component is used by the mounted LiveView; authorization remains at the host boundary. |
| Render component and flow examples | Frontend Server (SSR) | API / Backend | PhoenixStorybook composes deterministic fixture data through current production components; it does not exercise mounted behavior. |
| Keep catalog traceability and omission checks | Browser / Client | Frontend Server (SSR) | Story indexes and the journey inventory describe catalog membership; the source/catalog test compares them to authored story paths. |

## Standard Stack

Use the project's existing Elixir/Phoenix LiveView/HEEx and PhoenixStorybook setup. No new package or runtime is required for the selected implementation. Do not add a package-legitimacy task. The component story should use PhoenixStorybook's native `:component` variations; the flow guide should use its native `:page` story form, as in the preserved candidate and current flow stories. [VERIFIED: `examples/threadline_phoenix/storybook/components/data/data_panel.story.exs:1-44`; `examples/threadline_phoenix/storybook/user_flows/operator_redaction_inspection.story.exs:1-59`; backup candidate files cited below]

## Architecture Patterns

### Data Flow

```mermaid
flowchart LR
  Auth[Host-authorized /exports LiveView] --> Jobs[Export jobs]
  Jobs --> Ready[Presentation readiness and action label]
  Ready --> UI[job_history/1 status and permitted action]
  Fixtures[Deterministic operations_exports fixtures] --> Story[PhoenixStorybook component and flow stories]
  UI --> Story
  Story --> Index[Existing Storybook indexes]
  Story --> Inventory[Canonical operator journey inventory]
  Index --> CatalogCheck[Source/catalog contract]
  Inventory --> CatalogCheck
  Story --> RenderCheck[Story rendering owner]
  UI --> MountedCheck[Mounted Export owner for changed visible behavior]
```

### Current Source Contracts

- `Presentation.export_readiness/2` returns the verbatim union `:ready | :preparing | :needs_attention | :unavailable`; ready requires completed status, a file path, and a not-expired file. `export_downloadable?/2` is true only for `:ready`. [VERIFIED: `lib/threadline/operator_surface/presentation.ex:283-326`]
- `job_history/1` displays `Presentation.status_label(job.status)` and shows `Download export` only when `export_downloadable?/1` is true; otherwise it renders the status hint. The readiness group title and row status can therefore differ. [VERIFIED: `lib/threadline/operator_surface/live/export_status_live/components.ex:33-78`]
- `operations_exports(:ordinary)` supplies a completed row with a static placeholder path. `operations_exports(:partial)` supplies a completed row with `file_path: nil` and `started_at: nil`. `operations_exports(:denied)` yields no job list. The mounted route uses `Unsupported.export_denied_descriptor/1` with `UnsupportedView.unsupported_view/1`; the existing Storybook denied screen currently uses a generic audit-data unauthorized state and should be corrected to the Export-specific fallback. [VERIFIED: `examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/fixtures.ex:368-429,432-459`; `lib/threadline/operator_surface/live/export_status_live.ex:242-245`; `lib/threadline/operator_surface/unsupported.ex:45-56`; `examples/threadline_phoenix/storybook/screens/exports/denied.story.exs:22-28`]
- Current component index entries end with `def entry("loading_state"), do: [name: "Loading State", index: 6]`; the current User Flows index contains only `def entry("operator_redaction_inspection"), do: [name: "Inspect redaction policy", index: 3]`. The preserved branch's index entries were `def entry("export_job_history"), do: [name: "Export Job History", index: 7]` and `def entry("operator_export_status"), do: [name: "Review an export", index: 1]`. [VERIFIED: `examples/threadline_phoenix/storybook/components/data/_.index.exs:9-16`; `examples/threadline_phoenix/storybook/user_flows/_.index.exs:9`; backup index files]
- The canonical Export inventory entry already owns the job, route, nine screen fixtures, mounted source refs, access summary, and two mounted proof refs. Extend that entry and the `resource.storybook` sourceRefs rather than adding a catalog. [VERIFIED: `examples/threadline_phoenix/e2e/support/operator-journey-inventory.json:429-474,766-835`]

### Selective Backup Comparison

The preserved untracked snapshot contains these candidate files: `examples/threadline_phoenix/storybook/components/data/export_job_history.story.exs` and `examples/threadline_phoenix/storybook/user_flows/operator_export_status.story.exs`. They are not current-HEAD story files; only their relevant shapes were compared.

- The candidate component story calls `ExportStatusLive.Components.job_history/1` with the current component's existing attrs (`jobs_count`, `default_limit`, `job_groups`, `base_path`). Its variations are `:ready`, `:preparing`, `:failed`, `:expired`, `:unavailable`, and `:many`; there is no denied variation. The ready and unavailable shapes are reusable, but its larger matrix exceeds this scope and must be reconciled against current fixtures. [VERIFIED: backup candidate `export_job_history.story.exs:31-90`; current component `components.ex:14-20`]
- The candidate flow story is native `:page` documentation with links to the component and existing Export screen stories; its preview is an empty `<div>` and its final paragraph says it does not simulate navigation, authorization, database results, refresh, downloads, focus, or mutation. That static boundary matches STORY-05. Recheck any lifecycle sentence against current mounted source before retaining it. [VERIFIED: backup candidate `operator_export_status.story.exs:1-41`]
- The candidate component's `expired_scene/0` changes an ordinary fixture's `expires_at` from a fixed sample while `export_readiness/2` defaults to the current UTC clock. Do not restore this expired variation into the selected three-outcome story; if expiration becomes relevant later, make its time basis deterministic and keep it within the existing contract. [VERIFIED: backup candidate `export_job_history.story.exs:107-117`; `lib/threadline/operator_surface/presentation.ex:283-303,360-368`]

### Recommended Task Order

1. Make the production presentation distinguish the current ready and unavailable paths and communicate the download action clearly. Preserve `export_readiness/2` and host authorization behavior; use the mounted Export owner only if this changes rendered output.
2. Add the native `export_job_history` component story from the current `job_history/1` interface and deterministic ready/unavailable fixtures. Resolve the denial mismatch explicitly before writing a third component variation; keep route denial represented by the existing unauthorized renderer unless current source establishes a job-level denied state.
3. Add the native `operator_export_status` flow guide with the canonical job and route, narrow supported audience wording, links to existing outcome stories, fixture provenance, and explicit static-control limitations. Keep all guide text outside `.threadline-ui`.
4. Add both stories to their existing indexes and link them from the Export route entry and `resource.storybook` in `operator-journey-inventory.json`, including the static render and source/catalog proof owners.
5. Extend `storybook_stories_test.exs` with explicit rendering assertions for both new paths. Extend `operator-route-evidence.test.ts` with a literal expected set for both story paths and omission controls that remove either path from source/inventory, including simultaneous removal.

### Code Example

The current ordinary story calls the shared production component with the four required values:

```heex
<ExportStatusLive.Components.job_history
  id="operation-exports-ordinary"
  jobs_count={@scene.jobs_count}
  default_limit={@scene.default_limit}
  job_groups={@scene.job_groups}
  base_path={@scene.base_path}
/>
```

[VERIFIED: `examples/threadline_phoenix/storybook/screens/exports/ordinary.story.exs:24-36`; component attrs at `lib/threadline/operator_surface/live/export_status_live/components.ex:14-20`]

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Export readiness and download eligibility | A story-only status matrix or second predicate | `Presentation.export_readiness/2` and `export_downloadable?/2` | The mounted renderer and stories should share the same readiness decision. |
| Permission denial | A fictional `ExportJob` status or a simulated auth check | `Unsupported.export_denied_descriptor/1` rendered through `UnsupportedView.unsupported_view/1`, with the mounted Export owner for live access behavior | Current denied fixture is empty; the existing story must use the same Export fallback as the route. |
| Catalog discovery/traceability | A second registry or expected set derived from live files | Existing Storybook indexes, `operator-journey-inventory.json`, and independent literal expected paths in the test owner | The expected set must still fail when a story and its inventory row disappear together. |
| Static story behavior | Fake refresh/download/navigation controls | Native documentation and links to existing story paths | Static stories do not execute mounted behavior. |

## Common Pitfalls

1. **Conflating denied with unavailable.** The current unavailable job is completed but has no file; denial is an authorization data-state. Keep those meanings and renderers separate. [VERIFIED: `fixtures.ex:386-391`; `screens/exports/denied.story.exs:22-28`]
2. **Calling a completed row ready.** `completed` alone is not the readiness test; file path and expiration also affect download eligibility. [VERIFIED: `presentation.ex:283-326`]
3. **Restoring the backup matrix wholesale.** The preserved component variation list includes lifecycle states outside the selected requirements and omits a denied variation. Use it as a structural reference only. [VERIFIED: backup candidate `export_job_history.story.exs:45-90`]
4. **Making the omission test circular.** The current catalog contract compares inventory story refs with files discovered on disk. A fixed expected-path set must be independent of both inputs, with negative controls for either deletion and combined deletion. [VERIFIED: `examples/threadline_phoenix/e2e/support/operator-route-evidence.test.ts:1057-1096`]
5. **Treating story rendering as mounted proof.** The story owner verifies composition and docs; only the mounted Export owner verifies the live route behavior it asserts. Do not rerun the broad browser suite for static catalog changes. [VERIFIED: `examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs:1981-2109`; `test/threadline/operator_surface/live/export_status_live_test.exs:858-882`]

## Project Constraints (from AGENTS.md)

- Preserve the existing three-layer boundaries and domain language; do not call an export job an `AuditTransaction` or `AuditAction`, and keep `ActorRef` separate from the operator. [VERIFIED: `AGENTS.md:19-42`; locked phase context above]
- Keep PhoenixStorybook and LiveView/HEEx as the implementation; use native component, screen, and flow stories with deterministic fixtures. Do not add React, Fablebook, or a parallel catalog. [VERIFIED: `AGENTS.md:230-246`]
- Keep story docs, fixture provenance, and operational caveats in PhoenixStorybook documentation, outside `.threadline-ui`; static stories must not imply mounted auth, reads, refresh, downloads, focus, or mutation. [VERIFIED: `AGENTS.md:234-246`]
- Keep the existing route authorization authoritative and use only roles the source supports. Preserve preview port 4100 and database port 5433 for any authorized check; do not use port 5432. [VERIFIED: `AGENTS.md:217-228`; phase context above]
- Use named verification entrypoints where available, avoid broad suites when focused owners prove the claim, and report evidence limits accurately. [VERIFIED: `AGENTS.md:44-79,115-118`]

## Validation Architecture

No tests were run during research. The smallest useful future proof is:

| Claim | Focused owner / command | Establishes |
|---|---|---|
| Both new stories render with current production sources and deterministic fixtures | From `examples/threadline_phoenix`: `mix test test/threadline_phoenix_web/storybook_stories_test.exs` | Static component/flow render and native documentation only. |
| Both stories remain required independently of the inventory and filesystem | From `examples/threadline_phoenix/e2e`: `npm exec -- tsx --test support/operator-route-evidence.test.ts` | Source/catalog agreement and explicit omission controls; no browser behavior. |
| Production-visible status copy remains correct, if renderer/helper changes | From repo root: `mix test test/threadline/operator_surface/live/export_status_live_test.exs` | The mounted assertions in this owner only; no broad route/browser claim. Add the focused presentation test only if helper behavior changes beyond the mounted cases. |

Run formatting and cheap fixture/source-reference checks before those owners. Use the task-owned database on port 5433 only if a selected mounted check needs it. Do not run broad Playwright, root, or historical suites for static catalog changes.

## Security Domain

| ASVS category | Applies | Phase control |
|---|---|---|
| V2 Authentication | Preserve | The host route requires its current authenticated-operator gate; no auth change is authorized. |
| V3 Session Management | No phase change | Do not alter host session behavior. |
| V4 Access Control | Yes | Keep route access and the separate export capability distinct; static examples do not authorize or deny a live request. |
| V5 Input Validation | No new input | Use existing deterministic fixtures and do not add live controls or arbitrary query values. |
| V6 Cryptography | No | No cryptographic behavior or secrets are added. |

## Assumptions Log

| # | Claim | Section | Risk if Wrong |
|---|---|---|---|
| A1 | `[ASSUMED]` “Denied” in this selected slice means the existing export-capability denial, not a persisted `ExportJob` state. | Summary / task order | If the product means a job-level denial, adding a static row without a current production contract would misrepresent runtime behavior; resolve before implementation. |

## Open Questions

1. **Resolved during planning:** STORY-04 requires meaningful supported job-history variations; it does not require denied to be a `job_history/1` variation. Keep ready/unavailable as job-history examples and show denial through the Export-specific capability fallback, separately from job rows. Update the existing denied screen story to use the same `UnsupportedView` component and `Unsupported.export_denied_descriptor/1` helper as `/exports`. Do not invent a denied job row or status value.

## Planning Resolution

The phase context was tightened after source review so it no longer requires an unsupported denied row inside `job_history/1`. The current production boundary has two meanings: readiness/action eligibility belongs to each export job; denial belongs to the host's export capability and renders through an Export-specific unsupported-view fallback with no job rows. The component story covers supported job-history variations, while the flow story links the corrected denied screen story separately. This keeps all three requested operator meanings visible without changing runtime authorization or inventing a persisted status.

## Sources

### Primary (HIGH confidence)

- `lib/threadline/operator_surface/live/export_status_live/components.ex` — current job-history attrs, labels, and download branch.
- `lib/threadline/operator_surface/presentation.ex` — readiness, download eligibility, and status/action labels.
- `lib/threadline/operator_surface/unsupported.ex` and `lib/threadline/operator_surface/components/unsupported_view.ex` — current Export-capability denial wording and production fallback renderer.
- `examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/fixtures.ex` — deterministic ordinary, partial, and denied fixture meanings.
- `examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs` — current Export story render owner.
- `examples/threadline_phoenix/e2e/support/operator-route-evidence.test.ts` — current source/catalog owner.
- `backup/ui-stash-20261125` retained untracked snapshot — only the two selected candidate story shapes and relevant index entries were compared read-only.

**Research date:** 2026-11-25  
**Valid until:** 2026-12-25 for these source-bound findings; re-read the cited owners if implementation starts after relevant source changes.
