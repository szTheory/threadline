<user_constraints>
## User Constraints (from CONTEXT.md)

### Phase Boundary

Deliver the higher catalog levels that remain after Phase260: browse named component groups, supported operation screens and their meaningful independent states, and the existing Acme #4521 investigation as a user-flow overview. Reconcile all existing authored Storybook entries into a labeled, nested catalog and update the existing journey inventory and proof references. Keep every Storybook explanation in PhoenixStorybook's normal presentation and every `.threadline-ui` preview limited to production-rendered Threadline UI.

This phase does not change product routes, APIs, authorization, persistence, database behavior, exports, retention, package behavior, or Threadline's public component API. It does not add screens or user flows that are not supported by the current route and journey inventory, and it does not claim that static stories perform mounted behavior.

### Locked Decisions

- **D-01:** Use the native PhoenixStorybook hierarchy to expose Foundations, Components (with component-family folders and any retained guide pages), States, Groups, Screens/Areas, and User Flows as distinct review levels. Each authored entry has one clear review purpose. Keep the existing PhoenixStorybook shell and controls recognizable.
- **D-02:** Give each of the six current recurring component assemblies its own named, focused story. Reconcile the overlapping `operator_groups` and `operator_patterns` galleries by production responsibility so the same six compositions are not duplicated. Move the Acme #4521 flow overview into User Flows; retain its transaction visual excerpt as a separately labeled screen-level entry and link it from the flow.
- **D-03:** Present Coverage, Exports, Retention, and the Acme transaction excerpt as distinct supported screen/area entries. Where Exports or Retention currently render several states at once, make each independent static state separately navigable at the screen level, keeping shared production renderers and deterministic fixture owners. Retain Coverage's existing single tracked-ready static verdict and its component-level verdict story.
- **D-04:** The Acme #4521 flow overview documents only supported steps, actors, route ownership, fixture identities, and proof links from the canonical inventory. Link to Storybook screen entries and mounted route/browser owners. Label the transaction composition as an excerpt and name unrepresented steps/screens; do not draw new product screens or simulate navigation, authorization, database reads, focus, downloads, refresh, or mutation.
- **D-05:** Keep `examples/threadline_phoenix/e2e/support/operator-journey-inventory.json` as the sole canonical route/job/scenario/actor/state/fixture/renderer/proof inventory. Update its existing Storybook routes, anchors, source owners and limitations alongside any story moves or splits. Do not create a second story or job registry.
- **D-06:** Use PhoenixStorybook's own documentation fields for story purpose, relationships, provenance, fixture details, and limitations. `.threadline-ui` wrappers contain only actual Threadline components and compositions. Reuse the approved brand system without redesigning PhoenixStorybook chrome.
- **D-07:** Verify the changed catalog hierarchy, links, state entries, production renderer ownership, and static/live boundary through existing contracts and browser checks. Bind visual evidence to current sources, stories, fixtures, theme, viewport and zoom at narrow and desktop sizes. Continue using isolated task-owned services; shared PostgreSQL 5432 and browser port 4100 remain stopped. Do not rerun the historical full root suite without a relevant reason.

### the agent's Discretion

- Choose the exact PhoenixStorybook paths, folder labels/order, story module names, and internal helpers that best express the agreed hierarchy.
- If the existing PhoenixStorybook page API cannot express a screen's states as variations, use distinct focused native page stories under that screen's folder and link them from the screen overview.
- Determine the supported Acme journey step list and honest omissions from the existing inventory and mounted owners; preserve distinctions between fixture, static renderer, database proof, and mounted behavior proof.

### Reviewed Todos

- The todo matcher returned `Run the local gate on its own ephemeral Postgres (bin/with-test-postgres)` with a 0.5 score because of a generic `its` keyword and `ci` area match. It is unrelated to Storybook catalog structure and is not folded into this phase.

### Deferred Ideas (OUT OF SCOPE)

- Continue connecting future or newly supported UI surfaces to jobs, states, fixtures, and complete flows in later milestones, as already listed in `.planning/REQUIREMENTS.md`. This phase only reconciles the current catalog and its existing supported examples.
- The unrelated local-gate PostgreSQL todo remains deferred.
</user_constraints>

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| CAT-01 | A maintainer can navigate a coherent hierarchy from individual components and their meaningful variations to named component groups, supported screens/areas, and user flows. Each entry has one clear review purpose; unrelated component families and state families are not combined in one showcase page. | The UI contract locks the six native catalog folders and discrete purpose per story; PhoenixStorybook recursive folder discovery supports this organization. `[VERIFIED: .planning/REQUIREMENTS.md:13]` |
| CAT-03 | Each current named component group and supported screen/area is presented as a distinct, focused story. Independent operator screen states are separately inspectable at an appropriate level. Existing complete user-flow examples remain clearly identified as flows and link back to the relevant screen/job entries. | Six existing group fixture owners, nine operation scenes per operation fixture function, and the Acme inventory give the bounded content set; page stories have no variation callback, so each screen state uses a separate page. `[VERIFIED: .planning/REQUIREMENTS.md:15]` |
| TRACE-01 | Every catalog entry that represents a supported job, route, scenario, actor, state, or fixture is linked through the existing `operator-journey-inventory.json`; no parallel catalog or job/state registry is introduced. Story routes and proof references reflect the reorganized entries. | Update the existing `resource.storybook`, route, and scenario entries in `examples/threadline_phoenix/e2e/support/operator-journey-inventory.json`. `[VERIFIED: .planning/REQUIREMENTS.md:24]` |
| LIVE-01 | Storybook examples remain deterministic, static, and faithful to shared production components. They do not simulate host authorization, database reads/results, routing/query state, refresh, downloads, focus behavior, or mutations; mounted owners retain those claims. | Reuse existing fixture providers and production LiveView component renderers; keep mounted browser and database proof references distinct from static stories. `[VERIFIED: .planning/REQUIREMENTS.md:25]` |
| VERIFY-01 | Existing story/component contracts, Storybook route/browser checks, and affected mounted owners are updated and reused to protect the new hierarchy and behavior boundary. Final visual review is bound to current source, story route, fixture/state, theme, viewport, and zoom; limits are explicit. No new recurring CI lane or dependency is added without evidence. | Reconcile `storybook_stories_test.exs`, `operator-storybook.spec.ts`, existing route proofs, and captured browser evidence; no dependency is needed. `[VERIFIED: .planning/REQUIREMENTS.md:26]` |
</phase_requirements>

# Phase 261: Navigate Named Groups, Screens, and User Flows - Research

**Researched:** 2026-11-18  
**Domain:** PhoenixStorybook 1.2.0 catalog organization, static screen-state stories, traceability, and browser verification  
**Confidence:** LOW (the GSD confidence classifier returns LOW for the local provider; the project-specific facts below were checked against the pinned dependency and source-of-truth files.)

## Summary

Use PhoenixStorybook's native folders, index modules, page stories, Markdown documentation, and existing Threadline renderer/fixture owners. The page API supports a `doc/0` and `render/1`, but its `PageBehaviour` exposes no variations callback; `ComponentBehaviour` owns `variations/0`. Therefore Exports and Retention need one native page per existing scene, each selecting its fixture and rendering the same production components. Keep the Acme overview as documentation, the transaction composition as an excerpt, and mounted/database claims attached to their current proof owners. `[VERIFIED: examples/threadline_phoenix/deps/phoenix_storybook/lib/phoenix_storybook/stories/story.ex:144-160,184-191]`

The scope is bounded by source: six allowlisted recurring groups, Coverage's one tracked-ready fixture, the existing nine scene identifiers for each of Exports and Retention, and the existing Acme scenario. The canonical journey inventory already connects route/job/scenario/fixture/source/proof IDs; update it in place and do not introduce catalog metadata elsewhere. `[VERIFIED: examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/fixtures.ex:39-46,206-227,231-242,325-336; examples/threadline_phoenix/e2e/support/operator-journey-inventory.json:739-790,2317-2365]`

**Primary recommendation:** perform a catalog-only migration: first reconcile PhoenixStorybook discovery and index naming against the pinned 1.2.0 scanner, then split the existing groups, screens, and Acme flow into focused native pages, update the inventory and current contracts, and run the scoped example/source and browser checks on isolated task-owned services. Do not alter product behavior or the PhoenixStorybook shell.

The assumption-delta detector matched `second` in “second competing registry.” This is a false positive: this phase explicitly keeps the existing journey inventory as the sole source of truth and creates no second registry or identity. Record `no-change`.

## Architectural Responsibility Map

| Capability | Primary Tier | Secondary Tier | Rationale |
|------------|-------------|----------------|-----------|
| Story navigation, labels, documentation, and filesystem discovery | Frontend Server (SSR) | Browser / Client | PhoenixStorybook reads its `content_path`, builds entries from nested story files, and exposes them through the mounted LiveView Storybook route. `[VERIFIED: examples/threadline_phoenix/lib/threadline_phoenix_web/storybook.ex:5-10; examples/threadline_phoenix/lib/threadline_phoenix_web/router.ex:12-22; examples/threadline_phoenix/deps/phoenix_storybook/lib/phoenix_storybook/entries.ex:42-68]` |
| Static story previews | Browser / Client | Frontend Server (SSR) | Page renderers display deterministic fixture data through shared production components. They must not own host queries, authorization, or mutations. `[VERIFIED: examples/threadline_phoenix/storybook/operations/exports.story.exs:28-48; examples/threadline_phoenix/storybook/operations/retention.story.exs:28-49]` |
| Route/job/fixture/proof traceability | Browser / Client (catalog data) | Frontend Server (SSR) | The checked-in journey inventory already owns the route and proof relationships, while Storybook docs and routes refer to its entries. `[VERIFIED: examples/threadline_phoenix/e2e/support/operator-journey-inventory.json:349-378,739-790,2317-2365]` |
| Live operation behavior and authorization | API / Backend | Browser / Client | Existing mounted LiveView and E2E owners retain operational behavior claims; this phase only links to those owners. `[VERIFIED: examples/threadline_phoenix/e2e/support/operator-journey-inventory.json:349-378,2362-2365]` |

## Standard Stack

### Core

| Library / source | Version | Purpose | Why standard |
|------------------|---------|---------|--------------|
| PhoenixStorybook | `1.2.0` locked; dependency declared `~> 1.2.0` in `only: [:dev, :test]` | Native catalog folders, stories, docs and component variations | Already pinned in the example app and its local docs/source are the implementation authority. `[VERIFIED: examples/threadline_phoenix/mix.exs:80; examples/threadline_phoenix/mix.lock:41]` |
| Phoenix / LiveView | `1.8.13` / `1.1.33` locked | Mount Storybook under the dev route and render HEEx pages | Existing app integration and runtime. `[VERIFIED: examples/threadline_phoenix/mix.lock:36,39]` |
| `Threadline.OperatorSurface.UI` renderers | Local source | Render actual product components in group/screen previews | Reuse production owners; do not duplicate markup in Storybook. `[VERIFIED: .planning/phases/261-navigate-named-groups-screens-and-user-flows/261-UI-SPEC.md:46-48]` |
| `ThreadlinePhoenixWeb.Storybook.Fixtures` | Local source | Deterministic group, Coverage, Exports, Retention and Acme inputs | Existing source of fixtures for these stories. `[VERIFIED: examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/fixtures.ex:39-46,206-227,231-292,325-440]` |
| `operator-journey-inventory.json` | Checked-in JSON | Sole relationship map for catalog route/job/scenario/state/fixture/source/proof records | Explicitly selected by the user as the canonical inventory. `[VERIFIED: .planning/phases/261-navigate-named-groups-screens-and-user-flows/261-CONTEXT.md:24-27]` |

### Supporting verification

| Tool | Installed version / owner | Purpose |
|------|---------------------------|---------|
| ExUnit | Example app | Source, story ownership and route contracts in `storybook_stories_test.exs` and `storybook_route_test.exs`. |
| Playwright | Local E2E dependency; browser owner `operator-storybook.spec.ts` | Story navigation, rendered-content, static-boundary, responsive, and evidence checks. The existing config has a 1280px desktop project and a Pixel 5 project. `[VERIFIED: examples/threadline_phoenix/e2e/playwright.config.ts:22-24,43-61]` |

**Installation:** none. Do not add a package, Storybook alternative, test lane, or recurring CI job for this phase. The package boundary is already dev/test only. `[VERIFIED: examples/threadline_phoenix/mix.exs:80]`

### Alternatives Considered

| Instead of | Could use | Decision |
|------------|-----------|----------|
| PhoenixStorybook 1.2.0 native tree and pages | A second catalog library, custom sidebar, or new registry | Do not use; these conflict with the locked hierarchy, no-dependency constraint, and single-inventory requirement. `[VERIFIED: .planning/phases/261-navigate-named-groups-screens-and-user-flows/261-UI-SPEC.md:21-35; .planning/phases/261-navigate-named-groups-screens-and-user-flows/261-CONTEXT.md:24-27]` |
| Distinct page stories per screen state | One page using component variation groups | PageBehaviour does not declare variations; variation groups belong to component variation definitions. `[VERIFIED: examples/threadline_phoenix/deps/phoenix_storybook/lib/phoenix_storybook/stories/story.ex:144-160,184-191; examples/threadline_phoenix/deps/phoenix_storybook/lib/phoenix_storybook/stories/variation.ex:1-7,51-54]` |

## Architecture Patterns

### System Architecture Diagram

```text
Phoenix router /dev/storybook
          |
          v
PhoenixStorybook backend -> configured content_path -> recursive directory scan
                                                |               |
                                                |               +-> folder and index entries
                                                +-> page/component story files
                                                               |
                                  filesystem path ------------+--> native story route
                                                               |
                                     page doc -> PhoenixStorybook documentation
                                     page render -> deterministic fixture -> shared production renderer
                                                                          -> .threadline-ui preview

Canonical operator-journey-inventory.json -> story routes / source refs / fixture refs / proof refs
Mounted LiveView + existing route/browser tests -----------------------> behavior and authorization evidence
```

The mounted route is `/dev/storybook`; the backend uses the example app's configured content path. PhoenixStorybook 1.2.0 scans nested directories and recognizes story and index files by suffix. Story URL paths are derived from the filesystem location and story basename, not a module's namespace. `[VERIFIED: examples/threadline_phoenix/lib/threadline_phoenix_web/router.ex:19-22; examples/threadline_phoenix/lib/threadline_phoenix_web/storybook.ex:5-10; examples/threadline_phoenix/deps/phoenix_storybook/lib/phoenix_storybook/entries.ex:25-26,42-68,94-99,151-165]`

### Recommended Project Structure

Keep the exact hierarchy already locked in the UI contract. Group/screen/flow modules may be named freely, but choose paths so that the native folder tree communicates the review level. For screen states, put each page story beneath its owning screen folder and keep the overview and state pages clearly linked. Do not create another taxonomy folder to preserve the old `Patterns` grouping. `[VERIFIED: .planning/phases/261-navigate-named-groups-screens-and-user-flows/261-UI-SPEC.md:27-35]`

### Pattern 1: One focused static page per screen state

**What:** Each native page uses the appropriate fixture function for one supported state and renders the existing production component. Put story title, route/job/fixture references, provenance, proof owners, and static limitations in `doc/0`; keep only product-rendered UI inside `threadline_preview`.

**When to use:** The Exports and Retention state entries, named group pages, Coverage overview, and Acme flow/screen docs.

**Version-pinned API evidence:** The local PhoenixStorybook 1.2.0 page guide documents `use PhoenixStorybook.Story, :page`, `doc/0`, and `render/1`; page callbacks are `navigation/0` and `render/1`, whereas component stories define `variations/0`. `[VERIFIED: examples/threadline_phoenix/deps/phoenix_storybook/lib/phoenix_storybook/stories/story.ex:65-90,144-160,184-191,282-302]`

```elixir
defmodule ExampleWeb.Storybook.ScreenState do
  use PhoenixStorybook.Story, :page

  def doc, do: "Document this one static state and its canonical source references."

  def render(assigns) do
    ~H"""
    <.threadline_preview>
      <SharedProductionRenderer.rendered_component />
    </.threadline_preview>
    """
  end
end
```

This is an API-shape example, not a real module or product component name. The literal page type is defined by the installed source as `def storybook_type, do: :page`. `[VERIFIED: examples/threadline_phoenix/deps/phoenix_storybook/lib/phoenix_storybook/stories/story.ex:282-302]`

### Pattern 2: Native documentation links

PhoenixStorybook page descriptions are the established place for navigation and provenance. Existing story docs already use Markdown links to other `/dev/storybook/...` routes; keep these links in `doc/0`, then verify each destination through the source contract and browser owner. `[VERIFIED: examples/threadline_phoenix/deps/phoenix_storybook/guides/setup.md:220-231; examples/threadline_phoenix/storybook/data_display/data_table.story.exs:17-33; examples/threadline_phoenix/storybook/overlays/disclosures.story.exs:4-18]`

### Pattern 3: Reconcile the authored catalog against dependency discovery

The installed dependency defines `story_file_suffix/0` as `".story.exs"` and `index_file_suffix/0` as `".index.exs"`; its scanner only compiles an index entry when the index path ends with that suffix. The current catalog root and nested index files are named `index.exs`, and the existing test helper also searches for `index.exs`. This mismatch is a material discovery risk: plan an early focused test/browser check of the real tree, then align authored index filenames, index references, and test discovery with the pinned scanner if they are not being discovered. Do not infer a successful runtime hierarchy from the helper glob alone. `[VERIFIED: examples/threadline_phoenix/deps/phoenix_storybook/lib/phoenix_storybook/entries.ex:25-26,42-73; examples/threadline_phoenix/storybook/index.exs:1-18; examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs:2419-2425]`

### Catalog ownership and migration map

| Catalog entry set | Current source-backed owners | Recommended organization / trace update |
|-------------------|-----------------------------|-------------------------------------------|
| Six recurring assemblies | Fixture allowlist maps `data_panel`, `detail_header`, `modal_destructive`, `offline`, `permission_denied`, and `toolbar` to six `group.*.current` story IDs. `[VERIFIED: examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/fixtures.ex:39-46]` | Give each composition one named story under Groups, using `group_sample/1` and the shared assembly renderers. Retire the duplicated gallery ownership between `operator_groups` and `operator_patterns`; retain only what has a distinct production responsibility. |
| Coverage | `fixture.coverage-readiness-ordinary` represents `tracked-ready` and includes `schema_migrations` as an expected uncovered table; the source explicitly says this fixture is not host readiness. `[VERIFIED: examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/fixtures.ex:210-227; examples/threadline_phoenix/e2e/support/operator-journey-inventory.json:365-367]` | One screen entry plus its already separate verdict component story. Storybook prose names selection/authorization/read/refresh/remediation limits. Preserve mounted owners in the Coverage route inventory. |
| Exports / Retention | `operation_cases/0` returns `[:ordinary, :empty, :loading, :error, :denied, :partial, :zero, :many, :long_text]`. `[VERIFIED: examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/fixtures.ex:206-207]` | Nine independently navigable pages per screen using only their existing fixture scene and shared history/state renderers. Do not loop all cases into one product preview. Existing renderers currently map empty and zero to the empty-state component, but the source provides separate scene inputs; retain their separate review entries. `[VERIFIED: examples/threadline_phoenix/storybook/operations/exports.story.exs:28-48; examples/threadline_phoenix/storybook/operations/retention.story.exs:28-49]` |
| Acme flow and transaction excerpt | The existing scenario is `scenario.acme-4521-investigation`, with route order `route.home`, `route.timeline`, `route.transaction`, `route.drawer`, `route.row`, correlation `walk-acme-4521-close`, and actor `closer@acme.example.com`. `[VERIFIED: examples/threadline_phoenix/e2e/support/operator-journey-inventory.json:2317-2350]` | Move the high-level index to User Flows; retain the transaction visual under Screens and label it excerpt. Link supported screen entries and point to inventory proof refs. The current seeded DB/action proofs are `proof-4521-db` and `proof-4521-action`; mounted browser owners are `proof-4521-return` and `proof-4521-correlation`. `[VERIFIED: examples/threadline_phoenix/e2e/support/operator-journey-inventory.json:2362-2365]` |

Do not add unsupported group compositions: only the six IDs in the explicit Storybook fixture allowlist are currently source-backed. Do not describe the timeline investigation synthetic correlated journey as the seeded Acme #4521 receipt; inventory proofs distinguish them. `[VERIFIED: examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/fixtures.ex:39-46; examples/threadline_phoenix/e2e/support/operator-journey-inventory.json:2362-2365]`

### Existing contracts to update

- `examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs`: its category list still expects the old roots including Primitives, Forms, Overlays, Data Display, Patterns, and Operations; its source helper scans index names independently from the installed dependency. Update the contract assertions to the six-level tree and new story routes without weakening ownership checks. `[VERIFIED: examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs:11-22,2419-2425]`
- `examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts`: representative paths still include the old Forms, Data Display, Patterns, and Operations URLs. Update the same browser owner to cover the new folder hierarchy, all screen state entries, docs links, static/live wording, and responsive document/preview boundaries. `[VERIFIED: examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts:75-100]`
- `examples/threadline_phoenix/e2e/support/operator-journey-inventory.json`: update its existing story source entries and route/story references in place, including the root `resource.storybook`, operation surfaces, Acme scenario, and proof limitations; do not add a new registry. Existing Acme route list and proof owners are in the same scenario. `[VERIFIED: examples/threadline_phoenix/e2e/support/operator-journey-inventory.json:349-378,429-450,506-535,739-790,2317-2365]`
- Preserve `storybook_route_test.exs`, the root `storybook_boundary_test.exs`, the mounted operation owners, and database proof owners. A source/catalog reorganization does not authorize changing their live behavior or claiming fresh proof from an inventory locator. `[VERIFIED: .planning/phases/261-navigate-named-groups-screens-and-user-flows/261-CONTEXT.md:53-63]`

## Don't Hand-Roll

| Problem | Don't build | Use instead | Why |
|---------|------------|-------------|-----|
| Catalog/job/state traceability | A second JSON registry, hand-maintained route matrix, or story-only fixture manifest | Existing `operator-journey-inventory.json` and existing fixture owners | The locked decision makes the journey inventory the sole source of truth; duplicated IDs will drift. `[VERIFIED: .planning/phases/261-navigate-named-groups-screens-and-user-flows/261-CONTEXT.md:24-27]` |
| Screen behavior | Story-side auth, fake refresh/download/navigation/focus/mutation logic, or fabricated host data | Current deterministic fixture functions and shared production renderers | Static stories cannot establish mounted host behavior; existing mounted route/browser tests own these claims. `[VERIFIED: .planning/phases/261-navigate-named-groups-screens-and-user-flows/261-CONTEXT.md:20-27]` |
| Storybook shell presentation | Custom sidebar, Storybook-level Threadline theme, chrome CSS, or new controls | PhoenixStorybook's native sidebar, links, docs and theme controls | The catalog's normal presentation is explicitly locked; `.threadline-ui` is for production-rendered product UI only. `[VERIFIED: .planning/phases/261-navigate-named-groups-screens-and-user-flows/261-UI-SPEC.md:27-42]` |
| Screen-state navigation | A custom tab/state switcher in a single page | Distinct native page stories per supported fixture state | PhoenixStorybook page stories have no `variations/0`; separate pages are the supported granularity. `[VERIFIED: examples/threadline_phoenix/deps/phoenix_storybook/lib/phoenix_storybook/stories/story.ex:144-160,184-191]` |
| Component/screen markup | Copy production renderer markup into page stories | Existing shared `Threadline.OperatorSurface.UI` and LiveView component functions | Prevents catalog previews from diverging from application output. `[VERIFIED: .planning/phases/261-navigate-named-groups-screens-and-user-flows/261-UI-SPEC.md:46-48]` |

**Key insight:** PhoenixStorybook's page abstraction is for individual content pages, while variations are a component-story feature. The catalog should express screens and states through native filesystem entries while sharing fixture and renderer functions.

## Runtime State Inventory

This is a catalog/file-route reorganization, not a product data or schema migration. Story routes derive from story paths, and the inventory is checked into the repository. External OS/service state was not probed; there is no project evidence that Storybook story paths are persisted there.

| Category | Items Found | Action Required |
|----------|-------------|-----------------|
| Stored data | No external persisted catalog database was identified in the inspected sources. The checked-in journey inventory stores story paths and must be edited with moves/splits. `[VERIFIED: examples/threadline_phoenix/e2e/support/operator-journey-inventory.json:739-790]` | Update the existing JSON source references only; no data migration. |
| Live service config | The app mounts its catalog at `/dev/storybook`; PhoenixStorybook derives story URLs from files. No external service catalog config was identified. `[VERIFIED: examples/threadline_phoenix/lib/threadline_phoenix_web/router.ex:19-22; examples/threadline_phoenix/deps/phoenix_storybook/lib/phoenix_storybook/entries.ex:94-99]` | No service patch found; restart the task-owned app during browser verification so the tree is freshly discovered. |
| OS-registered state | No OS-level registration is in this phase's checked source surface; unrelated OS registries were not inspected. | No change identified; do not claim a machine-wide audit. |
| Secrets / environment variables | No credential or secret key rename is required by the phase contract. | None. |
| Build artifacts / installed packages | The dependency stays PhoenixStorybook 1.2.0; compiled story entry caches may be regenerated by the normal app/test build. `[VERIFIED: examples/threadline_phoenix/mix.lock:41]` | No package reinstall. Recompile/restart after path moves and verify actual route discovery. |

## Common Pitfalls

### Pitfall 1: Index files do not match the pinned scanner suffix

**What goes wrong:** A planner may reorganize index modules and tests while assuming `index.exs` is discovered. The installed PhoenixStorybook 1.2.0 scanner checks the `.index.exs` suffix before compiling an index module; the root and nested authored source and test helper currently use `index.exs`. `[VERIFIED: examples/threadline_phoenix/deps/phoenix_storybook/lib/phoenix_storybook/entries.ex:25-26,62-68; examples/threadline_phoenix/storybook/index.exs:1-18; examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs:2419-2425]`

**How to avoid:** Make validating native discovery the first implementation check. If the current authored indexes are not being discovered, align their filenames and route assertions with the pinned package's actual scanner, update the helper glob and canonical references, then run the existing source and browser owners. Do not implement a custom parser to compensate.

### Pitfall 2: Reusing a component variation API for an entire screen

**What goes wrong:** Putting all Exports/Retention states on one page repeats the state-gallery problem. PhoenixStorybook 1.2.0 declares `variations/0` only on component behavior; PageBehaviour has only navigation and render callbacks. `[VERIFIED: examples/threadline_phoenix/deps/phoenix_storybook/lib/phoenix_storybook/stories/story.ex:144-160,184-191]`

**How to avoid:** Keep each existing operation fixture scene as a separate page. Keep only the chosen scene in that preview and use the shared production renderer.

### Pitfall 3: Confusing fixture evidence with host behavior

**What goes wrong:** A static Coverage/export/retention page can appear to prove real DB readiness, permissions, download availability, or a successful refresh. Existing story docs already state static limitations, and the inventory distinguishes static source owners from mounted proofs. `[VERIFIED: examples/threadline_phoenix/storybook/operations/exports.story.exs:19-25; examples/threadline_phoenix/storybook/operations/retention.story.exs:19-24; examples/threadline_phoenix/e2e/support/operator-journey-inventory.json:365-378]`

**How to avoid:** Keep provenance and limitation text in native docs; retain mounted owners for live claims. Never put guidance/provenance in a `.threadline-ui` preview.

### Pitfall 4: Moving story files without reconciling all old route references

**What goes wrong:** Sidebar paths, docs links, ExUnit source lists, Playwright representative routes, and inventory source refs can disagree after moves. The current source/browser owners contain explicit old paths. `[VERIFIED: examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs:11-22; examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts:75-100; examples/threadline_phoenix/e2e/support/operator-journey-inventory.json:739-790]`

**How to avoid:** Update the exact existing inventory, source tests, docs links, and Storybook browser test in the same slice as each move. Run a route/filename reconciliation before committing.

## Code Examples

### Pinned page story shape

```elixir
use PhoenixStorybook.Story, :page

def doc do
  "Purpose, source references, fixture provenance, linked stories, and static limitations."
end

def render(assigns) do
  ~H"""
  <.threadline_preview>
    <SharedProductionRenderer.rendered_component />
  </.threadline_preview>
  """
end
```

The literal `:page` type and `render/1` callback are present in the installed API; `doc/0` is part of the `StoryBehaviour`. The renderer name is intentionally illustrative. `[VERIFIED: examples/threadline_phoenix/deps/phoenix_storybook/lib/phoenix_storybook/stories/story.ex:140-142,282-302]`

### Inventory update rule

When a story file moves, update existing `resource.storybook` source references and the owning route/scenario's story route reference. Preserve existing `sourceRefs`, `fixtureRefs`, `proofRefs`, and their limitations; add no new top-level registry. The Acme route sequence and proof identities are verbatim from the source quote above. `[VERIFIED: examples/threadline_phoenix/e2e/support/operator-journey-inventory.json:739-790,2317-2365]`

## State of the Art

| Old approach | Current project approach | Evidence | Impact |
|--------------|--------------------------|----------|--------|
| Broad galleries that combine unrelated items and static states | Native hierarchy with separate component variations and named group/screen/flow page stories | Locked UI contract and pinned PageBehaviour/ComponentBehaviour API. `[VERIFIED: .planning/phases/261-navigate-named-groups-screens-and-user-flows/261-UI-SPEC.md:27-42; examples/threadline_phoenix/deps/phoenix_storybook/lib/phoenix_storybook/stories/story.ex:144-191]` | Each entry has one review purpose; state route entries remain independently navigable. |
| Threadline chrome around Storybook-only explanations | Storybook docs in PhoenixStorybook's own presentation; product preview styling only around production UI | Locked presentation contract. `[VERIFIED: .planning/phases/261-navigate-named-groups-screens-and-user-flows/261-UI-SPEC.md:13,27-42]` | Notes and provenance are not mistaken for product screens. |
| Separate story registry | Existing journey inventory remains sole source | Locked D-05. `[VERIFIED: .planning/phases/261-navigate-named-groups-screens-and-user-flows/261-CONTEXT.md:24-27]` | Avoids duplicated route/job/state ownership. |

**Deprecated/outdated:** Do not use the old authored `Patterns` gallery as a duplicate owner for the six groups; reconcile by production responsibility and preserve only the distinctly supported transaction excerpt as a screen story. `[VERIFIED: .planning/phases/261-navigate-named-groups-screens-and-user-flows/261-CONTEXT.md:18-22]`

## Assumptions Log

| # | Claim | Section | Risk if Wrong |
|---|-------|---------|---------------|
| A1 | The exact runtime result of current `index.exs` files under the running PhoenixStorybook app has not been freshly exercised in this research; dependency source shows the scanner condition and requires a focused discovery check. | Architecture Patterns / Pitfall 1 | The current sidebar may differ from a source-only inference; verify under the pinned app before path migration. |
| A2 | No unrelated external OS/service config stores Storybook source paths; external state was not probed. | Runtime State Inventory | If a custom external catalog exists outside the inspected project, it would require separate evidence. |

## Resolved Questions

These planning questions now have explicit task owners and acceptance methods. Their runtime and content acceptance remains pending execution; this section does not claim new proof.

1. **Are the current `index.exs` files actually loaded by the running PhoenixStorybook 1.2.0 app?**
   - What we know: the installed scanner exposes `.index.exs` as its suffix and only calls `index_entry` on paths ending with that suffix; authored index files and test helper currently use `index.exs`. `[VERIFIED: examples/threadline_phoenix/deps/phoenix_storybook/lib/phoenix_storybook/entries.ex:25-26,62-68; examples/threadline_phoenix/storybook/index.exs:1-18; examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs:2419-2425]`
   - Planning resolution: tasks **261-01-01** and **261-01-02** own the current-tree scanner/runtime check before migration and the root/Components filename alignment to observed pinned behavior. The existing test helper and canonical source references follow the same scanner contract; later index tasks apply that proven suffix throughout the tree.
   - Pending proof: whether any separate route/build path compensates for the current mismatch is established by 261-01-01, not assumed here. The actual runtime discovery and post-alignment navigation receipts remain pending.
2. **Which of the five Acme journey routes lack static screen entries in this catalog?**
   - What we know: the canonical scenario orders `route.home`, `route.timeline`, `route.transaction`, `route.drawer`, and `route.row`; the scope only adds the supported transaction excerpt and existing supported operation screens. `[VERIFIED: examples/threadline_phoenix/e2e/support/operator-journey-inventory.json:2317-2327]`
   - Planning resolution: task **261-08-03** reads the canonical scenario and mounted owners, enumerates all five ordered route IDs, links the separately represented transaction excerpt, and identifies Home, Timeline, History drawer and Row history as mounted-only/unrepresented in this static flow. It preserves actor, correlation, fixture and proof distinctions without inventing screens.
   - Pending acceptance: the final flow's omission list, source links and rendered documentation are verified by the existing ExUnit/browser owners during execution; no content or runtime acceptance is claimed by this resolution.

## Environment Availability

| Dependency | Required by | Available | Version | Fallback |
|------------|-------------|-----------|---------|----------|
| Elixir / Mix | Example compile and ExUnit contracts | ✓ | Elixir 1.17.3 / Mix 1.17.3 | — |
| Node / npm | Existing Playwright runner | ✓ | Node 26.10.0 / npm 11.19.1 | — |
| Playwright | Existing Storybook browser owner | ✓ | 1.60.0 locally installed | — |
| PostgreSQL | Isolated E2E app service | Installed client; service availability not probed | `psql` present | Use the phase-approved isolated task-owned service configuration; shared port 5432 remains stopped. |
| Chromium | Existing browser checks | Available through installed Playwright setup; no browser was launched during research | — | Use existing Playwright project. |

**Missing dependencies with no fallback:** None identified. This research did not start application services or execute tests.

## Validation Architecture

Nyquist validation is enabled (`workflow.nyquist_validation` is `true`). `[VERIFIED: .planning/config.json]`

### Test Framework

| Property | Value |
|----------|-------|
| Framework | ExUnit (example app source/catalog contracts) and Playwright (browser catalog contract) |
| Config file | `examples/threadline_phoenix/e2e/playwright.config.ts`; existing Mix aliases in root/example `mix.exs` |
| Quick source check | `cd examples/threadline_phoenix && mix test test/threadline_phoenix_web/storybook_stories_test.exs test/threadline_phoenix_web/storybook_route_test.exs` |
| Browser check | Use the existing `operator-storybook.spec.ts` through `examples/threadline_phoenix/e2e/run-e2e.sh`; set task-owned isolated DB/app ports explicitly and preserve logs/exit code. |
| Full suite | Not a phase default. Run only if a changed contract or failure gives a relevant reason; do not rerun historical root suite by default. |

### Phase Requirements → Test Map

| Req ID | Behavior | Test type | Existing owner / command | File exists? |
|--------|----------|-----------|-------------------------|--------------|
| CAT-01 | Six top-level folders, coherent nesting, unique purpose and discoverable native route | unit + browser | `storybook_stories_test.exs`; `operator-storybook.spec.ts` | Yes, update |
| CAT-03 | Six focused group stories; Coverage/Exports/Retention/Acme excerpt as screen entries; independent Exports/Retention scenes; flow links | unit + browser | `storybook_stories_test.exs`; `operator-storybook.spec.ts` | Yes, update |
| TRACE-01 | Every changed story path, route/job/fixture/source/proof relation resolves through the canonical inventory | unit/source contract | `storybook_stories_test.exs` inventory assertions and JSON validation already owned by current tests | Yes, update |
| LIVE-01 | Preview uses static fixture plus shared production renderer and retains honest limitation copy; mounted claims link to existing owners | unit + browser + existing mounted owner references | Story source contract; `operator-storybook.spec.ts`; `operator-earned-flows.spec.ts`, `operator-coverage-readiness.spec.ts`, and operation owners where applicable | Yes, reuse |
| VERIFY-01 | New routes render; docs links work; boundaries and responsive width behavior hold at 320/375/1280px, 100% zoom, both native shell modes; evidence points to current sources and fixture/state | browser/manual evidence capture + unit | Existing `operator-storybook.spec.ts` and evidence protocol; update viewport/theme coverage as needed without adding a new lane | Yes, update |

### Sampling Rate

- **Per task commit:** run the focused example ExUnit story/route checks relevant to changed files.
- **Per wave merge:** run the existing Storybook browser spec on isolated task-owned services with captured logs and exit status.
- **Phase gate:** source contracts plus browser routes, docs links, static/live boundaries, and current-source evidence at the locked viewports/themes. Mounted tests are only rerun when a phase change actually affects their contract; catalog moves alone do not create new behavior proof.

### Wave 0 Gaps

- No new test harness or dependency is required. Update current story path discovery assertions so they follow the actual pinned dependency suffix and verify the six-root hierarchy.
- Extend the existing Playwright representative route list to the migrated route set and separate operation scene pages; retain the existing visual evidence owner.

## Security Domain

Security enforcement is enabled by default because `.planning/config.json` does not set it to false. Storybook is in the example app's dev/test dependency boundary. This phase changes no authorization logic; it must preserve the distinction between static denial/loading fixtures and mounted authorization. `[VERIFIED: examples/threadline_phoenix/mix.exs:80; .planning/phases/261-navigate-named-groups-screens-and-user-flows/261-CONTEXT.md:9-11]`

Applicable ASVS references use OWASP ASVS 5.0.0, the latest stable release stated by OWASP at lookup time. `[CITED: https://github.com/OWASP/ASVS/releases]`

| ASVS 5 category | Applies | Phase control |
|-----------------|---------|---------------|
| V2 Validation and Business Logic | Limited | Only inventory-backed route references and static docs are authored; do not turn story links or IDs into unchecked executable operations. `[CITED: https://cheatsheetseries.owasp.org/IndexASVS.html]` |
| V3 Web Frontend Security | Yes | Preserve PhoenixStorybook's dev/test boundary and avoid unsafe custom shell/navigation controls. `[CITED: https://cheatsheetseries.owasp.org/IndexASVS.html]` |
| V8 Authorization | Boundary only | Static stories do not prove authorization; keep the existing mounted authorization owners and wording. `[CITED: https://github.com/OWASP/ASVS/blob/master/5.0/docs_en/OWASP_Application_Security_Verification_Standard_5.0.0_en.csv]` |

No authentication, session, cryptography, data access, or authorization implementation changes are in phase scope. Use current mounted tests and existing authorization architecture if any contract is touched; do not introduce security code into static pages.

## Project Constraints (from AGENTS.md)

- Preserve Threadline's capture, semantics, and exploration layer boundaries and the domain terms in `AGENTS.md`; this catalog-only phase changes no product API or route.
- Use PhoenixStorybook with Phoenix LiveView/HEEx in the example/dev/test boundary. Do not add React or a speculative Fablebook adapter. Preserve approved `brand/` and existing brand parity contracts; do not redesign Storybook chrome.
- Keep the six-level catalog and component/group/screen/flow distinctions. One canonical `operator-journey-inventory.json`; no parallel registry. Story explanations/provenance remain outside `.threadline-ui`, whose previews contain only production-rendered Threadline UI. Static stories cannot stand in for mounted routing, auth, reads, refresh, downloads, focus, or mutations.
- Honor zero routine human verification by using existing automated contracts, scoped browser checks, and agent review. Add no dependency or recurring CI lane without evidence.
- Use named `mix verify.*` / `mix ci.*` entrypoints where appropriate. Do not silently exclude heavy tests or change stable CI IDs. Keep existing doc contract tests aligned if docs are affected.
- Run apps and automated checks in the background with logs and real exit status. Only use isolated task-owned services; PostgreSQL 5432 and browser 4100 stay stopped. Respect the no historical full root suite rerun without a relevant reason.
- This authorization stops at Phase261; it does not authorize milestone closeout, package release, or push. Use repository-relative links in tracked planning artifacts. Hand-check STATE/ROADMAP after any GSD state writer because this repository has a bespoke progress block.

## Sources

### Primary (project and pinned package)

- `.planning/phases/261-navigate-named-groups-screens-and-user-flows/261-CONTEXT.md` — locked decisions, scope, and boundaries.
- `.planning/phases/261-navigate-named-groups-screens-and-user-flows/261-UI-SPEC.md` — catalog tree, screen states, presentation and viewport contract.
- `examples/threadline_phoenix/deps/phoenix_storybook/lib/phoenix_storybook/stories/story.ex` and `entries.ex` — pinned 1.2.0 page/component API, suffix discovery, and route derivation.
- `examples/threadline_phoenix/deps/phoenix_storybook/guides/setup.md` and `guides/components.md` — nested tree, story kinds, and component variations.
- `examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/fixtures.ex` — current supported groups and operation fixture scenes.
- `examples/threadline_phoenix/e2e/support/operator-journey-inventory.json` — relevant operation routes, `resource.storybook`, Acme route/fixture/proof owners.
- `examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs` and `examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts` — existing contract owners.
- `.planning/phases/260-browse-individual-components-and-meaningful-variations/260-COMPONENT-RECONCILIATION.md` — lower-level component ownership already delivered by Phase260.

### Primary (security standard)

- [OWASP ASVS releases](https://github.com/OWASP/ASVS/releases) — stable version line.
- [OWASP ASVS category index](https://cheatsheetseries.owasp.org/IndexASVS.html) — current chapter names.
- [OWASP ASVS 5.0.0 CSV](https://github.com/OWASP/ASVS/blob/master/5.0/docs_en/OWASP_Application_Security_Verification_Standard_5.0.0_en.csv) — current V8 Authorization chapter.

## Metadata

**Confidence breakdown:**
- Standard stack: LOW — the confidence classifier returned LOW for local research, although package version and API claims were checked against the exact locked dependency source.
- Architecture: LOW — scanner/API behavior is source-backed; actual `index.exs` runtime discovery was not launched in this research.
- Pitfalls: LOW — the main suffix mismatch is present in local source; only the focused execution check can establish live effect.

**Research date:** 2026-11-18  
**Valid until:** 2026-12-18 for pinned local architecture; recheck after PhoenixStorybook lock changes.
