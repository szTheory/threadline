# Phase 261: Navigate Named Groups, Screens, and User Flows - Pattern Map

**Mapped:** 2026-11-18
**Files analyzed:** 11 logical implementation groups
**Analogs found:** 11 / 11

The exact names of new story files are left to the planner, as allowed by the UI contract. Paths under `screens/` and `user_flows/` below are illustrative; the catalog levels and story ownership are fixed.

## File Classification

| New/Modified File | Role | Data Flow | Closest Analog | Match Quality |
|-------------------|------|-----------|----------------|---------------|
| `examples/threadline_phoenix/storybook/index.exs` and nested `**/index.exs` files | config / route catalog | request-response | `storybook/index.exs`, `storybook/groups/index.exs` | exact |
| Retained legacy guide pages under `storybook/{primitives,forms,data_display,overlays}/` and their `Components` destinations | page / component documentation | transform | `storybook/primitives/button.story.exs` | exact for documentation; presentation needs the locked preview boundary |
| Six focused stories under `examples/threadline_phoenix/storybook/groups/` replacing the two mixed galleries | component-group page | transform | `storybook/groups/operator_groups.story.exs` plus `storybook/fixtures.ex` | role-match; current page combines all six groups |
| Coverage screen story under `storybook/screens/coverage/` | page | transform | `storybook/operations/coverage_readiness.story.exs` | exact |
| Nine Exports scene pages under `storybook/screens/exports/` | page | transform | `storybook/operations/exports.story.exs` plus `storybook/fixtures.ex` | exact after selecting one scene per page |
| Nine Retention scene pages under `storybook/screens/retention/` | page | transform | `storybook/operations/retention.story.exs` plus `storybook/fixtures.ex` | exact after selecting one scene per page |
| Acme #4521 transaction excerpt moved under `storybook/screens/` | page | transform | `storybook/patterns/acme_4521_transaction.story.exs` | exact |
| Acme #4521 overview under `storybook/user_flows/` | documentation page | transform | Acme transaction story documentation plus the canonical scenario in `operator-journey-inventory.json` | role-match |
| `examples/threadline_phoenix/e2e/support/operator-journey-inventory.json` | catalog traceability data | transform | Existing `resource.storybook`, route, and scenario entries in the same file | exact |
| `examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs` | contract test | transform | Existing story ownership, hierarchy, and inventory assertions in the same file | exact |
| `examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts` | browser contract / evidence test | request-response | Existing representative-route and evidence capture owner in the same file | exact |

The Exports and Retention scenes are the existing `ordinary`, `empty`, `loading`, `error`, `denied`, `partial`, `zero`, `many`, and `long_text` fixture cases. Keep one case in each page preview; do not create a new fixture registry. The existing route, mounted behavior, and database owners remain proof references rather than static story implementations.

## Pattern Assignments

### Catalog indexes (`storybook/**/index.exs`)

**Analog:** `examples/threadline_phoenix/storybook/index.exs` and `examples/threadline_phoenix/storybook/groups/index.exs`

**Root folder ordering and labels** (`storybook/index.exs`, lines 1-18):

```elixir
defmodule ThreadlinePhoenixWeb.Storybook.Index do
  use PhoenixStorybook.Index

  def folder_name, do: "Threadline"
  def folder_icon, do: {:fa, "book-open", :light, "psb:mr-1"}
  def folder_open?, do: true

  def entry("foundations"), do: [name: "Foundations", index: 0]
  def entry("groups"), do: [name: "Groups", index: 6]
end
```

The current root index lists ten roots, including `Patterns`, `Operations`, and legacy component folders. Reconcile it to the six approved roots: Foundations, Components, States, Groups, Screens, and User Flows. Nested index modules set their own label/icon/order; for example, `groups/index.exs` lines 1-7 defines `folder_name/0`, `folder_icon/0`, and `folder_index/0`.

**Discovery constraint:** `261-RESEARCH.md` records that the pinned PhoenixStorybook 1.2.0 scanner checks the `.index.exs` suffix, while the authored index files and test helper currently use `index.exs`. The research did not verify runtime discovery. Make the real `/dev/storybook` discovery check an early plan task. If the pinned app confirms the mismatch, align authored index names and the test glob with the scanner; do not add a custom scanner. The source helper currently searches `**/index.exs` (`storybook_stories_test.exs`, lines 2419-2425).

### Retained component guide pages

**Analog:** `examples/threadline_phoenix/storybook/primitives/button.story.exs`

This page keeps its explanation and native Storybook links in `doc/0`, with an empty render callback (`lines 4-22`):

```elixir
def doc do
  """
  Focused component guide

  Each link opens its own focused production component story.
  Actions: [Button](/dev/storybook/components/actions/button)
  """
end

def render(assigns), do: ~H"<div></div>"
```

If legacy guides are retained under Components, keep them as documentation pages and point to focused component stories. Do not preserve their old folder as a competing top-level category. `storybook/data_display/data_table.story.exs` currently puts a navigation list in its render output (lines 37-55); that is not a pattern to copy because the contract keeps catalog explanation outside `.threadline-ui` and product markup.

### Six named component groups

**Analogs:** `examples/threadline_phoenix/storybook/groups/operator_groups.story.exs`, `storybook/patterns/operator_patterns.story.exs`, and `lib/threadline_phoenix_web/storybook/fixtures.ex`

The current Groups page shows the native page imports and its static/provenance boundary (`operator_groups.story.exs`, lines 1-7 and 8-28):

```elixir
use PhoenixStorybook.Story, :page
import ThreadlinePhoenixWeb.Storybook.Wrapper
alias ThreadlinePhoenixWeb.Storybook.Fixtures
alias Threadline.OperatorSurface.UI

def doc do
  """
  Recurring operator groups
  The full design-system ledger remains a ratchet/projection source and is not
  generated into Storybook navigation. No mounted route or operator job owns these
  component-group samples; the Storybook route is `/dev/storybook/groups/operator_groups`.
  This is a static component composition; it does not establish host routes,
  authorization, live queries, or mutation behavior.
  """
end
```

The six supported IDs come from the fixture allowlist (`fixtures.ex`, lines 39-46); `group_sample/1` resolves the stable ID, fixture key, title/body, cases, and surface (`lines 120-137`):

```elixir
def group_sample(key) when is_binary(key) do
  story_id = Map.fetch!(@group_story_allowlist, key)
  {:ok, story} = StressFixtures.by_id(story_id)
  {:ok, assigns} = StressFixtures.assigns_for(story_id)

  %{story_id: story_id, fixture_key: story.fixture_key, title: Map.get(assigns, :title, story.scenario),
    body: Map.get(assigns, :body, story.data.summary), cases: story.cases, surface: story.metadata[:surface]}
end
```

Give each ID one focused story and use only its assigned fixture. The current Groups and Patterns pages both render overlapping assemblies, so do not copy either full gallery into a second location. Keep preview markup inside `threadline_preview` and use the existing `Threadline.OperatorSurface.UI` components (`operator_groups.story.exs`, lines 45-58):

```heex
<.threadline_preview theme="light">
  <UI.Display.stack gap="section">
    <UI.Page.toolbar>
      <UI.Form.field
        id="group-toolbar-filter"
        name="group_toolbar_filter"
        label="Filter Audit Actions"
        value="ticket.reopened"
        help_text="Use an exact Audit Action name, such as ticket.reopened."
      />
      <UI.Actions.button type="button" variant="primary">Apply filters</UI.Actions.button>
      <UI.Actions.button type="button" variant="secondary">Reset</UI.Actions.button>
    </UI.Page.toolbar>
  </UI.Display.stack>
</.threadline_preview>
```

The source contract currently asserts that all six IDs occur in one `groups/operator_groups.story.exs` and separately requires a `patterns/operator_patterns.story.exs` (`storybook_stories_test.exs`, lines 1697-1721). Replace those broad-gallery assertions with per-story ownership, unique route/source references, and an assertion that the same group composition is not also registered as a Pattern.

### Coverage, Exports, and Retention screens

**Analogs:** `examples/threadline_phoenix/storybook/operations/coverage_readiness.story.exs`, `operations/exports.story.exs`, and `operations/retention.story.exs`

Coverage is the closest complete static screen pattern (`coverage_readiness.story.exs`, lines 1-30):

```elixir
use PhoenixStorybook.Story, :page
import ThreadlinePhoenixWeb.Storybook.Wrapper
alias Threadline.OperatorSurface.Live.CoverageLive.Components
alias ThreadlinePhoenixWeb.Storybook.Fixtures

def doc do
  """
  Review audit readiness for `/coverage` (`route.coverage`) / `job.operator-coverage-readiness`
  with `fixture.coverage-readiness-ordinary`; this is static, not a host DB read.
  """
end

def render(assigns) do
  assigns = assign(assigns, :coverage, Fixtures.operations_coverage_readiness())
  ~H"""
  <.threadline_preview theme="dark">
    <Components.coverage_verdict snapshot={@coverage.snapshot} schema={@coverage.schema} />
  </.threadline_preview>
  """
end
```

Keep the existing tracked-ready fixture and component-level verdict story. Preserve the documentation that mounted Coverage owns schema selection, authorization, database reads, refresh, and remediation.

Exports and Retention already call deterministic fixture functions and the shared production renderers, but each currently maps and renders every scene on one page. For example, `exports.story.exs` lines 28-47 contains:

```elixir
assigns =
  assign(assigns, :scenes, Enum.map(Fixtures.operation_cases(), &Fixtures.operations_exports/1))

~H"""
<.threadline_preview theme="dark">
  <UI.Display.stack gap="section">
    <div :for={scene <- @scenes}>
      <UI.Data.data_state :if={scene.scene == :loading} reason={:loading} />
      <ExportStatusLive.Components.job_history
        id={"operation-exports-#{scene.scene}"}
        :if={scene.job_groups != []}
        jobs_count={scene.jobs_count}
        job_groups={scene.job_groups}
      />
    </div>
  </UI.Display.stack>
</.threadline_preview>
"""
```

Keep that renderer ownership and choose one `Fixtures.operations_exports(scene)` or `Fixtures.operations_retention(scene)` case per new native page. Use the same `UI.Data` state renderers and `ExportStatusLive.Components.job_history/1` or `RetentionHistoryLive.Components.run_history/1` / `retention_preview/1`; do not reproduce component markup or simulate a live action. Keep story source, fixture, renderer, and limitation notes in `doc/0`.

### Acme #4521 transaction excerpt and flow overview

**Analogs:** `examples/threadline_phoenix/storybook/patterns/acme_4521_transaction.story.exs` and the `scenario.acme-4521-investigation` object in `operator-journey-inventory.json`

The current excerpt already documents its route/job/fixture/proof ownership and static limits (`acme_4521_transaction.story.exs`, lines 8-30); its preview uses `Fixtures.acme_4521_transaction()` and the shared `Presentation`/`UI` renderers (`lines 34-57`). Move that page under Screens, keep it explicitly labeled an excerpt, and update its source path and Storybook route references.

The new User Flow page should be documentation-first: list the inventory's ordered route IDs (`operator-journey-inventory.json`, lines 2317-2327), actor and stable correlation (`lines 2328-2336`), fixture identities (`lines 2347-2350`), and assigned proof owners (`lines 2361-2365`). Use native PhoenixStorybook documentation links for represented screens. Name mounted-only or otherwise unrepresented journey steps; do not turn the static page into simulated routing or imply its preview proves route behavior.

The existing proof IDs distinguish seeded database/action contracts (`proof-4521-db`, `proof-4521-action`) from the browser owners (`proof-4521-return`, `proof-4521-correlation`). Keep those distinctions. Do not attach the synthetic correlated investigation story as proof of the seeded Acme receipt unless the canonical inventory assigns it.

### Canonical inventory updates

**Analog:** `examples/threadline_phoenix/e2e/support/operator-journey-inventory.json`

The Storybook resource already collects catalog source references, the dev/test mount, and screen story ownership in one place (`lines 739-788`):

```json
{
  "id": "resource.storybook",
  "kind": "conditional-dev-test-catalog",
  "sourceRefs": [
    {"id":"catalog-mount","path":"examples/threadline_phoenix/lib/threadline_phoenix_web/router.ex","locator":"live_storybook(\"/dev/storybook\""},
    {"id":"operations-exports","path":"examples/threadline_phoenix/storybook/operations/exports.story.exs","locator":"ExportStatusLive.Components.job_history"}
  ]
}
```

Update this existing resource and the owning Coverage/Exports/Retention/Transaction route or scenario source references when stories move or split. Preserve existing `fixtureRefs`, mounted/database `proofRefs`, and their limitation text. Add no top-level registry or separate story manifest.

### Source catalog contract tests

**Analog:** `examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs`

The current test checks category directories/labels (`lines 693-703`), per-story metadata/product-preview boundaries (`103-118`), and ownership through source paths and inventory IDs. The helper still searches the old index suffix (`lines 2419-2425`):

```elixir
defp story_paths do
  [Path.join(@storybook_root, "**/*.story.exs"), Path.join(@storybook_root, "**/index.exs")]
  |> Enum.flat_map(&Path.wildcard/1)
  |> Enum.filter(&File.regular?/1)
  |> Enum.uniq()
  |> Enum.sort()
end
```

Keep the source ownership checks and change expected taxonomy, group uniqueness, page paths, story docs, fixture/renderers, and inventory references with the migration. Align index discovery assertions only after the pinned runtime check. `storybook_route_test.exs` covers the mounted dev/test Storybook route and asset routes (lines 12-30); it does not prove that each authored story entry is discovered.

### Playwright navigation and evidence

**Analog:** `examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts`

This is the existing browser owner for representative Storybook routes, static preview limits, responsive widths, and visual evidence. Its route inventory currently includes legacy paths (`lines 75-100`):

```typescript
const representativeStories = [
  { category: "group", path: "/dev/storybook/groups/operator_groups", marker: "ticket.reopened" },
  { category: "pattern", path: "/dev/storybook/patterns/operator_patterns", marker: "Ticket reply changed" },
  { category: "transaction excerpt", path: "/dev/storybook/patterns/acme_4521_transaction", marker: "Audit Transaction" },
  { category: "operations export", path: "/dev/storybook/operations/exports", marker: "Download export" },
];
```

Update this list and `reportedStorySources` (`lines 1549-1562`) alongside every move/split. The browser tests navigate each representative path and check the expected page/preview, then repeat the route checks at the configured narrow widths (`lines 5322-5442`); the Acme geometry assertion also hard-codes its old route (`lines 5445-5449`). Retain the shared `EvidenceTarget` and `retainEvidence` pattern; `evidenceTargetForStory/2` currently selects targets for Phases 257-260 (`lines 1529-1537`). Add Phase 261 capture ownership there if the implementation records phase-bound evidence, and bind receipts to the current story route/source, fixture/state, theme, viewport, and zoom. Do not treat a Storybook route check as mounted behavior proof.

The canonical inventory assigns Acme database/action proof to `examples/threadline_phoenix/test/threadline_phoenix/demo_contract_test.exs` and journey proofs to `examples/threadline_phoenix/e2e/tests/operator-earned-flows.spec.ts`. Preserve those owners and claims; this catalog migration does not require changes to product routes or mounted behavior.

## Shared Patterns

### Native catalog hierarchy and discovery

Use PhoenixStorybook index modules for labels/order and file paths for story URLs. Reconcile the authored index suffix against the pinned 1.2.0 runtime before relying on the current helper glob. Let native Storybook links and sidebar navigation express catalog relationships.

### Preview and documentation boundary

`doc/0` owns title, purpose, links, route/job IDs, fixture provenance, renderer/proof references, and limitations. Wrap only actual Threadline production components/compositions in `ThreadlinePhoenixWeb.Storybook.Wrapper.threadline_preview/1`. Static fixtures do not prove authorization, DB reads, refresh, downloads, focus, or mutation behavior.

### Fixtures, production renderers, and proof ownership

Reuse `ThreadlinePhoenixWeb.Storybook.Fixtures` and screen-specific production LiveView components. One story owns one review purpose and, for operation screens, one supported scene. The canonical journey inventory remains the only route/job/scenario/actor/state/fixture/source/proof relationship map; mounted and database owners stay distinct from static story checks.

### Existing tests and evidence owners

Update `storybook_stories_test.exs`, the single `operator-storybook.spec.ts` browser owner, and inventory references with story path changes. Keep evidence in the existing browser owner and use the phase's locked 320px, 375px, and 1280px views, 100% zoom, and native light/dark shell modes. Do not add a recurring CI lane or a second catalog registry.

## No Analog Found

None. Every planned catalog, traceability, and verification role has a tracked in-repository analog.

## Metadata

**Analog search scope:** `examples/threadline_phoenix/storybook/`, `examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/`, `examples/threadline_phoenix/test/`, and `examples/threadline_phoenix/e2e/`
**Files scanned:** Storybook catalog, fixtures, source tests, browser owners, and canonical inventory
**Tracked-source gate:** all analog source paths named above were verified with `git ls-files`; no dependency mirror or ignored runtime path is used.
**Pattern extraction date:** 2026-11-18
