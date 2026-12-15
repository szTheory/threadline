# Phase 258: Present Coverage Readiness with Honest Evidence — Research

**Researched:** 2026-11-16  
**Domain:** Phoenix LiveView presentation extraction, PhoenixStorybook static examples, operator journey evidence  
**Confidence:** HIGH for source ownership and the small renderer seam; MEDIUM for the final visual composition until the approved phase checks run.

## User Constraints

- The user chose to plan without a Phase 258 CONTEXT.md; use the approved roadmap, requirements, state, and research as constraints. Do not create a CONTEXT.md.
- Research first, then plan. This artifact is research for planning only; the roadmap explicitly says no app, browser, test, or CI invocation is authorized during this step.
- Keep Coverage routing, host authorization, query/database reads, selected-schema state, refresh, download, navigation, and focus behavior with their mounted owners. Storybook controls must be disabled or plainly illustrative.
- Use the canonical operator journey inventory; Exports and Retention are not Coverage substitutes. Do not add dependencies, a parallel inventory, broad matrices, a new permanent CI lane, or package release work.
- If the production renderer fit gate fails, record the concrete blocker and recommend deferral for an explicit scope decision. A defer does not satisfy COVERAGE-01.

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| COVERAGE-01 | PhoenixStorybook contains one deterministic, clearly static slice for the supported `job.operator-coverage-readiness` job (`/coverage`), linked to audience, purpose, ordinary fixture and represented state in the canonical inventory, and reusing production presentation. | A pure selected-schema verdict renderer is already present as a private component in CoverageLive; extract only this component and the helpers it calls, feed it a deterministic Snapshot fixture, and link the story and fixture to the existing route/job inventory. |
| BOUNDARY-01 | Static Coverage examples do not claim to perform schema selection, refresh, authorization, route/query changes, database reads or remediation; inert controls are disabled or plainly illustrative. | Keep all interactive controls out of the static verdict slice. Explicitly describe the fixture as illustrative and keep all mounted route behavior in the existing LiveView and tests. |
| EVIDENCE-01 | Focused before/after evidence is tied to final source, served assets, fixture/state, theme, viewport and zoom; relevant content and local clipping are checked at representative existing widths, with limits recorded. | Reuse Phase 257's served-preview evidence mechanism and extend the existing Storybook browser owner for the new Coverage preview. Capture the current mounted verdict before extraction and the final static verdict after; compare only matched verdict content/conditions and record route/shell or fixture differences. |
| VERIFY-01 | Existing token, Storybook, mounted route and browser owners are reused; cheap checks precede longer checks; no dependency, broad matrix, or recurring CI lane is added. | Extend existing Storybook source/inventory contracts and browser smoke, and run the affected Coverage LiveView/browser owners only if the extraction changes their contract. Reuse brand parity/font tests if shared styles or fonts change. |
</phase_requirements>

## Summary

Coverage's route is owned by CoverageLive, which also contains a small presentation helper for the selected-schema readiness verdict. The renderer-fit gate passes for a bounded story: extract coverage_verdict/1 and only its verdict-specific helpers into an internal, non-stable function component; use that same renderer from the mounted page and a Storybook page that supplies a deterministic snapshot. This can show a supported readiness summary without reimplementing schema selection, refresh, authorization, routing, or data access. [VERIFIED: lib/threadline/operator_surface/live/coverage_live.ex:116-180,305-337,506-573; lib/threadline/operator_surface/coverage/snapshot.ex:1-50]

Keep the story narrow. The verdict reports a status, heading, counts, and next step; it does not include the schema form, refresh control, table row remediation/copy actions, Timeline links, or unavailable/stale/error branches. Storybook should label the snapshot as static and illustrative. If phase implementation discovers that the requested slice needs duplicated route markup, simulated behavior, or a broader refactor, stop the Coverage story work and recommend a scope decision; do not call a defer complete. [VERIFIED: lib/threadline/operator_surface/live/coverage_live.ex:132-180,187-214,220-287,305-337]

**Primary recommendation:** Extract and reuse the existing verdict presentation only, feed it a deterministic ordinary snapshot, add it to the existing Operations Storybook catalog and journey inventory, and extend the existing source-contract and Storybook browser owners. Capture the mounted verdict before source changes and the static verdict afterward; compare only matching content and conditions, and identify any route/shell or fixture differences.

## Architectural Responsibility Map

| Capability | Primary Tier | Secondary Tier | Rationale |
|------------|-------------|----------------|-----------|
| Readiness status/count/next-step presentation | Browser / Client | — | Pure HEEx presentation from a supplied Snapshot; no reads or actions are needed. The current LiveView contains the verdict markup and formatting helpers. [VERIFIED: lib/threadline/operator_surface/live/coverage_live.ex:305-337,506-573] |
| Selected schema, route/query, host authorization, refresh and real coverage read | API / Backend | Browser / Client | Mounted LiveView/router owns parameter processing, event handlers, host hooks and repo-backed snapshot loading. These stay mounted. [VERIFIED: lib/threadline/operator_surface/live/coverage_live.ex:20-104,426-443; inventory lines 354-371] |
| Static sample composition and story metadata | Browser / Client | — | The example Storybook page renders deterministic assigns inside the existing Threadline preview wrapper; it should not connect to the repo. [VERIFIED: examples/threadline_phoenix/storybook/operations/exports.story.exs:1-46; examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/wrapper.ex:1-49] |
| Journey ownership and evidence links | Browser / Client | — | The current inventory already owns route.coverage and its job, route, mounted source refs and proof refs. Extend this record/catalog in place. [VERIFIED: examples/threadline_phoenix/e2e/support/operator-journey-inventory.json:349-384] |

## Standard Stack

### Core

| Library / runtime | Version | Purpose | Why Standard |
|-------------------|---------|---------|--------------|
| Elixir / OTP | Mix 1.17.3 / OTP 27 (runtime probe) | Application language/runtime | The current project runtime used for research. Do not change it in this phase. [VERIFIED: runtime probe] |
| Phoenix | 1.8.13 | Web/router/component host | Already locked by the example application. |
| Phoenix LiveView | 1.1.33 | Mounted Coverage workflow and HEEx | Already locked by the example application and owns the existing live route. |
| PhoenixStorybook | 1.2.0 | Development/test static component/page catalog | Already locked and restricted to the example app's dev and test environments. |

The lockfile verbatim values are `"phoenix"` / `"1.8.13"`, `"phoenix_live_view"` / `"1.1.33"`, and `"phoenix_storybook"` / `"1.2.0"`. [VERIFIED: examples/threadline_phoenix/mix.lock:36-41] The dependency declaration is `{:phoenix_storybook, "~> 1.2.0", only: [:dev, :test]}`. [VERIFIED: examples/threadline_phoenix/mix.exs:80]

Phoenix function components accept assigns and render HEEx; use that boundary to pass the existing snapshot and schema into a shared presentational component. [CITED: https://phoenix-live-view.hexdocs.pm/1.1.19/Phoenix.Component.html] PhoenixStorybook's release history includes the pinned 1.2.0 release; keep implementation within the local pinned version and existing story conventions. [CITED: https://github.com/phenixdigital/phoenix_storybook/blob/main/CHANGELOG.md; VERIFIED: examples/threadline_phoenix/mix.lock:41]

### Supporting

No additional library or package is needed. Use the existing Phoenix.Component / HEEx, Threadline.OperatorSurface.Coverage.Snapshot, ThreadlinePhoenixWeb.Storybook.Wrapper, and ThreadlinePhoenixWeb.Storybook.Fixtures conventions. [VERIFIED: lib/threadline/operator_surface/coverage/snapshot.ex:1-50; examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/wrapper.ex:1-49; examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/fixtures.ex:1-140]

### Alternatives Considered

| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| Small shared verdict extraction | Copy the verdict HEEx into a new story | Duplicated presentation can drift from the mounted renderer and does not satisfy the production-renderer intent. [VERIFIED: lib/threadline/operator_surface/live/coverage_live.ex:305-337] |
| Static supplied snapshot | Mount a fake LiveView or start a database-backed story | This would suggest Storybook can exercise route/query/authorization/read behavior that its static story does not own. Preserve those claims in existing mounted tests. [VERIFIED: lib/threadline/operator_surface/live/coverage_live.ex:40-104,426-443] |
| Internal @doc false function component shared with LiveView | New public page/customization API | A new supported API is outside the approved scope and unnecessary for the story. [VERIFIED: AGENTS.md project constraints; .planning/ROADMAP.md Phase 258 boundaries] |

**Installation:** None. No package changes are recommended. Package Legitimacy Audit: not applicable because this phase should not install external packages.

## Architecture Patterns

### System Architecture Diagram

```mermaid
flowchart LR
  Live[Mounted CoverageLive] -->|repo-backed Snapshot| Shared[Shared verdict presentation]
  Story[Storybook static page] -->|fixed illustrative Snapshot| Shared
  Router[Host router and authorization] --> Live
  Live -->|mounted tests and browser proofs| Proofs[Existing Coverage owners]
  Story -->|inventory contract and browser render evidence| Preview[Threadline Storybook preview]
```

The mounted owner supplies a real snapshot after its existing route and data work; the static story supplies an explicit fixed snapshot. Only the presentation crosses the boundary. [VERIFIED: lib/threadline/operator_surface/live/coverage_live.ex:20-104,426-443; examples/threadline_phoenix/storybook/operations/exports.story.exs:23-45]

### Recommended Project Structure

Keep the story under the existing Storybook Operations category, the fixture in the existing Storybook fixture owner, and the shared renderer beside the existing operator surface components. These are recommendations, not verified new paths; the planner should choose exact target paths that match current module organization. [ASSUMED]

### Pattern 1: Extract Only the Pure Verdict

**What:** Move the existing verdict markup and only its directly required formatting helpers into a reusable function component marked @doc false. Keep the module internal and avoid a documented/stable public API. Update CoverageLive.render/1 to call that component, preserving the same Snapshot and schema assigns. [VERIFIED: lib/threadline/operator_surface/live/coverage_live.ex:305-337,506-573]

The exact existing status strings are `"empty"`, `"not-ready"`, `"tracked-ready"`, and `"ready"`; preserve them if extracting the status helper. [VERIFIED: lib/threadline/operator_surface/live/coverage_live.ex:506-513]

The existing wrapper component names are `threadline_preview` and `preview_section`. [VERIFIED: examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/wrapper.ex:12-41] Illustrative shape only; CoverageVerdict.presentation/1 is a suggested name, not an existing API. [ASSUMED]

```elixir
def render(assigns) do
  ~H"""
  <.threadline_preview>
    <.preview_section>
      <CoverageVerdict.presentation snapshot={@snapshot} schema={@schema} />
    </.preview_section>
  </.threadline_preview>
  """
end
```

**When to use:** When the story only needs to present a readiness summary and does not pretend to execute the rest of the route.

### Pattern 2: Keep Storybook Data Deterministic and Explicit

Snapshot has these fields: `covered_count`, `uncovered_count`, `expected_uncovered_count`, `last_checked_at`, `error`, and `tables`. Its bucket type is exactly `:covered | :uncovered | :expected_uncovered`. [VERIFIED: lib/threadline/operator_surface/coverage/snapshot.ex:4-18]

Add a static fixture with internally consistent counts and buckets. A recommended ordinary example is a tracked-ready state with three covered tables, no uncovered tables, and one expected gap. This example is an illustrative selection for this phase, not a claim about a live schema. [ASSUMED] The verdict helper considers a snapshot empty only when all three counts are zero and last_checked_at is a DateTime; nonempty fixtures should reflect a real nonempty state. [VERIFIED: lib/threadline/operator_surface/live/coverage_live.ex:595-603]

Use the existing threadline_preview wrapper and describe audience, purpose, fixture identity, represented state, and the limits of the static example in the story documentation and inventory. The exports story already records these static-story limits and wraps content in the production preview. [VERIFIED: examples/threadline_phoenix/storybook/operations/exports.story.exs:8-45; examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/wrapper.ex:1-49]

### Pattern 3: Preserve Journey Ownership in One Inventory

The exact existing route values are `"id": "route.coverage"`, `"routeId": "route.coverage"`, `"jobId": "job.operator-coverage-readiness"`, and `"routePattern": "/coverage"`. [VERIFIED: examples/threadline_phoenix/e2e/support/operator-journey-inventory.json:349-374]

Add the selected static story and fixture refs to resource.storybook and the route.coverage record, and link its represented state to the existing uiCoverage / proof structure. Do not add a competing catalog or redefine route/auth ownership. Follow the existing Operations story contract that checks its resource catalog ref, route/job IDs, source refs, proof refs, and scenario linkage. [VERIFIED: examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs:538-590; inventory lines 349-384]

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Coverage status wording and classes | Second Storybook-only implementation | The shared verdict component extracted from CoverageLive | The current helpers encode empty, not-ready, tracked-ready and ready decisions. [VERIFIED: lib/threadline/operator_surface/live/coverage_live.ex:506-573] |
| Route, authorization and schema query | Fake static interactions or another mini LiveView | Existing mounted route and its current tests | Route parameters, host authorization, query read, and refresh behavior already have mounted owners. [VERIFIED: lib/threadline/operator_surface/live/coverage_live.ex:20-104,426-443; inventory lines 354-371] |
| Story catalog / job registry | Parallel story-to-job inventory | Existing operator-journey-inventory.json | The canonical inventory already maps the Coverage route to its operator job and proof owners. [VERIFIED: inventory lines 349-384] |
| Browser and source evidence | New browser framework or recurring workflow lane | Existing operator-storybook.spec.ts and its Phase 257 identity/layout artifact mechanisms | The current browser owner already renders representative stories, records served identity/assets, and checks inner content/clipping. [VERIFIED: examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts:1356-1449,1451-1738] |

**Key insight:** Coverage's full page is stateful, but its verdict block is not. Treating that small seam as the story boundary is what keeps the example production-faithful without simulating operations. [VERIFIED: lib/threadline/operator_surface/live/coverage_live.ex:116-180,305-337,506-573]

## Common Pitfalls

### Pitfall 1: Extracting Too Much Page Behavior

**What goes wrong:** Storybook starts reproducing schema forms, refresh actions, navigation, remediation actions, or stale/error transitions as if they were live. **Why:** CoverageLive.render/1 composes those states with the verdict. **How to avoid:** Extract only the verdict component; keep header/table/routes in the mounted page unless a separate, explicitly authorized slice is planned. **Warning signs:** phx-click, phx-submit, links, Repo access, or timer/refresh code in the static story. [VERIFIED: lib/threadline/operator_surface/live/coverage_live.ex:54-104,116-180,187-287,426-443]

### Pitfall 2: Mismatched Static Snapshot

**What goes wrong:** Counts and status text disagree, or the story is read as live system readiness. **Why:** Fixture numbers are hand-authored and are not produced by the database query. **How to avoid:** Keep bucket arrays and counts consistent, name the fixture and state, and label the rendering static/illustrative. Do not derive a fixture by calling trigger_coverage/1. [VERIFIED: lib/threadline/operator_surface/coverage/snapshot.ex:21-50] The recommended fixture values are a planning choice. [ASSUMED]

### Pitfall 3: Confusing the Mounted Before View with a Matched Story View

**What goes wrong:** Evidence claims a fully matched before/after comparison when the old view is a mounted route and the new view is a static story. **Why:** Their route shell, fixture, and available behavior differ. **How to avoid:** Capture the current mounted verdict before extracting it; after extraction, compare only the shared verdict region under matched theme, viewport, zoom and fixture conditions. Bind both captures to the source and served assets, and mark the route/shell or data differences that remain unmatched. Phase 257's source-bound preview record can establish shared-shell conditions when they match. [VERIFIED: examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts:13-27; inventory lines 349-384]

### Pitfall 4: Treating Responsive Proof as a Full Matrix

**What goes wrong:** A few selected widths are described as comprehensive coverage. **Why:** Existing mounted Coverage browser tests and Storybook smoke use different width sets and exercise different behavior. **How to avoid:** Choose only representative existing widths for the static content, inspect the actual verdict text and container bounds, and state the conditions not covered. [VERIFIED: examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts:26-27; examples/threadline_phoenix/e2e/tests/operator-coverage-readiness.spec.ts:9-15]

## Code Examples

Verified local pattern: existing static Operations stories import the shared wrapper and fixtures, document what the story cannot establish, and render a production component. Reuse this structure for the Coverage story without copying its Exports-specific content. [VERIFIED: examples/threadline_phoenix/storybook/operations/exports.story.exs:1-46]

Phoenix's function-component documentation is the authoritative reference for a shared component accepting assigns and producing HEEx; the current project already uses this component model in LiveView. [CITED: https://phoenix-live-view.hexdocs.pm/1.1.19/Phoenix.Component.html]

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| Story-only markup copied from a route | Share one presentational renderer; keep behavior in its mounted owner | Approved v1.50 research and Phase 258 roadmap, 2026-11-16 | One UI representation remains authoritative, while story claims remain bounded. [VERIFIED: .planning/research/2026-11-16-v150-storybook-upstream-sanity-check.md; .planning/ROADMAP.md, Phase 258] |
| Treat Storybook as a complete live route | Treat PhoenixStorybook as a static component/page catalog and use mounted proofs for route behavior | Existing local model, pinned to PhoenixStorybook 1.2.0 | Avoid claiming query, authorization, navigation or mutation behavior from a static render. [CITED: https://github.com/phenixdigital/phoenix_storybook/blob/v1.2.0/guides/sandboxing.md; VERIFIED: examples/threadline_phoenix/mix.lock:41] |

**Deprecated/outdated:** Do not copy APIs from newer PhoenixStorybook releases without confirming the pinned 1.2.0 API. No package upgrade is in scope. [CITED: https://github.com/phenixdigital/phoenix_storybook/blob/main/CHANGELOG.md; VERIFIED: examples/threadline_phoenix/mix.lock:41]

## Project Constraints (from AGENTS.md)

- Keep capture, semantics, and exploration/operations responsibilities separate; this slice belongs to exploration/operations presentation, not capture persistence or semantics. [VERIFIED: AGENTS.md, Architecture — Three Layers]
- Use PhoenixStorybook and Phoenix LiveView/HEEx in this boundary; do not adopt React or unfinished Fablebook. Preserve the distinction between user-facing wording and compatible public module/API/route names. [VERIFIED: AGENTS.md, Brand and Admin direction]
- Use existing route/job inventory and user-job composition. Do not create a parallel registry. Static examples use deterministic data and clearly separated static limits; mounted LiveView continues to own real route, authorization and interactions. [VERIFIED: AGENTS.md, Brand and Admin direction]
- Keep routine verification automated. Reuse bounded existing proofs and avoid turning visual judgment into manual UAT for behavior with an existing automated owner. [VERIFIED: AGENTS.md, GSD / local planning]
- Keep production components and the approved Threadline style boundary. Read approved brand files and token parity before changing shared styles; no brand or token change is recommended here. [VERIFIED: AGENTS.md, Brand and Admin direction]

## Environment Availability

| Dependency | Required By | Available | Version | Fallback |
|------------|------------|-----------|---------|----------|
| Elixir / Mix | Planning context and future Mix verification | ✓ | Mix 1.17.3 / OTP 27 | — |
| Node.js | Existing Playwright runner | ✓ | v22.14.0 [VERIFIED: runtime probe] | — |
| PostgreSQL CLI | Existing mounted browser owner uses psql for disposable test schemas | ✓ [VERIFIED: command availability probe] | Not queried | Check the approved E2E environment before execution; no connection attempt was made during research. |
| PostgreSQL service | Existing mounted browser proof | Not checked | — | Existing service/cache/access check belongs in the approved execution plan. No service was started. |

No browser, app, test, or CI process was started. This honors the Phase 258 roadmap-writing limit. [VERIFIED: .planning/ROADMAP.md, Phase 258 Verification scope]

## Validation Architecture

### Test Framework

| Property | Value |
|----------|-------|
| Framework | ExUnit / Mix for library and example contracts; Playwright for existing E2E owners |
| Config file | Root mix.exs; example examples/threadline_phoenix/mix.exs; Playwright config under examples/threadline_phoenix/e2e |
| Quick run command | mix verify.format (canonical formatting entrypoint) |
| Full suite command | mix ci.all (only if the approved phase scope and limits require full verification) |

The project defines verify.format = format --check-formatted, verify.test = test, and verify.example_browser. The verify.example alias fetches dependencies, compiles, creates the example test DB and runs the full example suite. [VERIFIED: mix.exs:130-162,344-371]

### Phase Requirements → Test Map

| Req ID | Behavior | Test Type | Existing owner / likely focused run | File Exists? |
|--------|----------|-----------|-------------------------------------|--------------|
| COVERAGE-01 | Static story uses shared production verdict, deterministic fixture and canonical route/job inventory. | ExUnit source contract + browser smoke | (cd examples/threadline_phoenix && mix test test/threadline_phoenix_web/storybook_stories_test.exs); mix verify.example_browser --project=desktop-chromium operator-storybook.spec.ts --grep "Coverage" after adding a Coverage title. | Yes; extend existing files. |
| BOUNDARY-01 | Story documents static limits and offers no simulated route/schema/refresh/remediation interaction. | ExUnit source contract; mounted regression only if renderer changes output | The story contract above; mix test test/threadline/operator_surface/live/coverage_live_test.exs if the extraction changes the mounted renderer. | Yes. |
| EVIDENCE-01 | New story is bound to source, served assets, fixture/state, theme, viewport/zoom and visible-content/clipping evidence. | Playwright evidence | The selected operator-storybook.spec.ts case above, at only the representative existing widths selected in the plan. | Yes. |
| VERIFY-01 | Existing mounted and browser owners still cover supported workflow and truthful boundaries. | ExUnit + Playwright | mix test test/threadline/operator_surface/live/coverage_live_test.exs; mix verify.example_browser --project=desktop-chromium operator-coverage-readiness.spec.ts --grep "Phase251 Coverage selected snapshot"; add operator-route-states.spec.ts availability boundaries only if corresponding behavior changes. | Yes. |

coverage_live_test.exs is the mounted LiveView owner; operator-coverage-readiness.spec.ts covers selected-schema refresh, rows, reload and empty state; operator-route-states.spec.ts covers invalid input, feature-disabled and host-auth boundaries. [VERIFIED: examples/threadline_phoenix/e2e/support/operator-journey-inventory.json:366-384; examples/threadline_phoenix/e2e/tests/operator-coverage-readiness.spec.ts:262-307]

### Sampling Rate

- **Per task commit:** Run the focused formatter/source-contract check that covers the changed files.
- **Per wave merge:** Run affected mounted and Storybook browser owners in the plan's approved sequence and existing attempt/window limits.
- **Phase gate:** Run the required selected browser/evidence checks and any mandated broader gate only if the approved plan calls for it; do not infer authorization for current research runs.

### Wave 0 Gaps

None identified. Existing test infrastructure and owners cover the required static contract, mounted route behavior, and Storybook render evidence; extend those owners rather than adding a new lane. [VERIFIED: source/test owners cited above]

## Security Domain

The change has no authentication implementation or database read of its own. Keep the Storybook boundary development/test-only, keep host authorization in the router and mounted LiveView, and use synthetic static fixture data. Do not include secrets or private operator data. [VERIFIED: examples/threadline_phoenix/mix.exs:80; lib/threadline/operator_surface/live/coverage_live.ex:20-52,426-443; .planning/ROADMAP.md, Phase 258 boundaries]

### Applicable ASVS Categories

| ASVS Category | Applies | Standard Control |
|---------------|---------|-----------------|
| V2 Authentication | Existing control preserved | No auth changes; keep Storybook under its dev/test boundary. |
| V3 Session Management | No new behavior | Existing session behavior remains with the mounted host. |
| V4 Access Control | Yes, as a preserved boundary | Retain the host's Coverage authorization; static stories must not claim access decisions. |
| V5 Input Validation | No new input surface | No static schema selector or route/query control. |
| V6 Cryptography | No | No cryptographic code or secrets are introduced. |

### Known Threat Patterns for Phoenix / LiveView

| Pattern | STRIDE | Standard Mitigation |
|---------|--------|---------------------|
| Static page accidentally appears to grant live route access | Elevation of privilege / spoofing | Keep the Storybook environment boundary and mounted authorization proofs; label the story as illustrative. |
| Fixture enters a live repository/query path | Information disclosure / tampering | Keep fixture construction pure and deterministic; no Repo, schema creation, or runtime trigger_coverage/1 call in the story. |

## Assumptions Log

| # | Claim | Section | Risk if Wrong |
|---|-------|---------|---------------|
| A1 | The verdict-only extraction is an acceptable static Coverage slice for COVERAGE-01. | Summary / Architecture | If maintainers require the table and full page composition, renderer fit must be reassessed against the roadmap gate; do not duplicate them. |
| A2 | The illustrative ordinary fixture will use three covered tables, no uncovered tables, and one expected gap. | Pattern 2 | The chosen fixture content may be changed to another internally consistent ordinary state; it must remain explicit and non-live. |
| A3 | The new story and shared renderer will be placed in the current Operations/catalog and component module organization. | Recommended Project Structure | Planner should inspect local module organization and choose exact paths without creating another catalog. |
| A4 | Phase 257's served-preview evidence can serve as the baseline for preview shell/asset conditions if route, theme, viewport and zoom match. | Pitfall 3 | If evidence conditions differ, report them as unmatched and capture a new baseline before modifications where applicable. |

## Resolved Planning Questions

Both research questions below are resolved by the executable plans within the approved Phase 258 scope. They do not require another scope or architecture decision before execution.

1. **How much of Coverage must appear in the static slice?**
   - What we know: The verdict helper is presentational and small; the header has schema/refresh controls, and the table has remediation and navigation interactions. [VERIFIED: lib/threadline/operator_surface/live/coverage_live.ex:187-287,305-337]
   - **Status: RESOLVED.** Plan 258-01 Task 258-01-01 selects one ordinary tracked-ready verdict, rendered by the same internal component as the mounted route, with its audience, purpose, deterministic fixture and static limits documented and linked by Task 258-01-02.
   - Rationale: COVERAGE-01 and the roadmap require one faithful static readiness slice, and permit a small shared presentation extraction. The existing verdict provides status, heading, counts and next-step prose without moving live workflow ownership.
   - Scope limit: The story omits the schema form, refresh control, table, remediation/copy controls and Timeline navigation. These remain mounted. If implementation cannot preserve the bounded seam without duplicate markup, simulated operations or substantial architecture, the plan retains the renderer-fit stop and keeps COVERAGE-01 pending for an explicit scope decision.

2. **What can serve as the “before” record for a new Coverage story?**
   - What we know: Existing Storybook representative routes include Exports and Retention; Coverage is an existing mounted route with a separate browser owner. [VERIFIED: examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts:13-27; inventory lines 349-384]
   - **Status: RESOLVED.** Plan 258-01 Task 258-01-01 captures the mounted public-schema verdict before production/story edits. Plan 258-02 Task 258-02-01 captures the final static story and the post-extraction mounted verdict with independent source, process and served-asset identity.
   - Rationale: The existing mounted renderer supplies an attributable pre-extraction baseline; the new static route has no historical same-route capture. A post-extraction mounted observation can establish a before/after verdict comparison when its actual data and render conditions match.
   - Comparison limit: Compare only verdict regions whose actual fixture content, theme, viewport, zoom and container conditions match. Record mounted-versus-story route, shell and data differences explicitly; do not claim a matched whole-page comparison. Reuse Phase 257 preview/font evidence only for unchanged source/asset owners under matching conditions, and preserve its historical-port, browser-chrome-zoom and glyph limits. A failed or missing baseline prevents a matched-before claim and cannot be replaced by relabeling the static fixture as live data.

## Sources

### Primary (HIGH confidence)

- lib/threadline/operator_surface/live/coverage_live.ex — mounted ownership, render composition, verdict markup/helpers, database fetch and refresh handlers.
- lib/threadline/operator_surface/coverage/snapshot.ex — deterministic data model and count/bucket semantics.
- examples/threadline_phoenix/e2e/support/operator-journey-inventory.json — canonical route/job/state and mounted proof owners.
- examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs — existing inventory/story contract pattern.
- .planning/ROADMAP.md, .planning/REQUIREMENTS.md, .planning/STATE.md — phase intent, renderer gate, verification limits and approved scope.
- .planning/research/2026-11-16-v150-storybook-upstream-sanity-check.md, Phase 257 257-RESEARCH.md and 257-PATTERNS.md — accepted Storybook, brand and evidence patterns.
- AGENTS.md, brand/BRAND.md, brand/brand.json, brand/assets/README.md — project constraints and approved identity boundary.

### Secondary (MEDIUM confidence)

- [Phoenix.Component official documentation](https://phoenix-live-view.hexdocs.pm/1.1.19/Phoenix.Component.html) — function components and HEEx assigns.
- [PhoenixStorybook changelog](https://github.com/phenixdigital/phoenix_storybook/blob/main/CHANGELOG.md) — upstream release history; project is pinned to 1.2.0 locally.
- [PhoenixStorybook v1.2.0 sandboxing guide](https://github.com/phenixdigital/phoenix_storybook/blob/v1.2.0/guides/sandboxing.md) — local planning reference for pinned sandbox boundaries.

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH — local lockfile and dependency declaration read directly.
- Architecture: HIGH — live source and current inventory show a narrow shared verdict seam and mounted behavior owners.
- Pitfalls: HIGH — route behavior and current Storybook evidence patterns are present in source; visual claims still require the approved phase checks.

**Research date:** 2026-11-16  
**Valid until:** 2026-12-16, or until CoverageLive, the inventory, or the pinned Phoenix dependencies change.

