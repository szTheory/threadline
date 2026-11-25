# Phase 267: Reconcile Export Outcomes and Catalog — Pattern Map

**Mapped:** 2026-11-25  
**Files classified:** 9 planned modifications/additions  
**Analogs found:** 8 / 9; the literal omission-proof contract has no exact existing equivalent

## File Classification

| New/Modified File | Role | Data Flow | Closest Analog | Match Quality |
|-------------------|------|-----------|----------------|---------------|
| `lib/threadline/operator_surface/live/export_status_live.ex` | LiveView/controller presentation | request-response | Existing `export_workflow_summary/1` and `jobs_workflow_summary/1` in the same module | exact seam |
| `test/threadline/operator_surface/live/export_status_live_test.exs` | mounted behavior test | request-response with isolated database fixtures | Existing empty-state and grouped-readiness tests in the same file | exact |
| `examples/threadline_phoenix/storybook/components/data/export_job_history.story.exs` | PhoenixStorybook component | deterministic fixture-to-component transform | `components/data/data_panel.story.exs` and `components/data/coverage_verdict.story.exs` | role-match |
| `examples/threadline_phoenix/storybook/user_flows/operator_export_status.story.exs` | PhoenixStorybook documentation/page | static content | `user_flows/operator_redaction_inspection.story.exs` | exact |
| `examples/threadline_phoenix/storybook/components/data/_.index.exs` | catalog configuration | static hierarchy | existing `DataIndex.entry/1` clauses | exact |
| `examples/threadline_phoenix/storybook/user_flows/_.index.exs` | catalog configuration | static hierarchy | existing `UserFlowsIndex.entry/1` clauses | exact |
| `examples/threadline_phoenix/e2e/support/operator-journey-inventory.json` | canonical catalog data | static source/proof references | existing `route.exports` and `resource.storybook` entries | exact |
| `examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs` | story render/catalog test | fixture-to-render and documentation assertions | component contract helper/tests and Phase 266 Redaction guide test | exact |
| `examples/threadline_phoenix/e2e/support/operator-route-evidence.test.ts` | source/catalog contract test | filesystem and inventory validation | Storybook hierarchy test plus Coverage negative-control style | partial; literal planned-story set is new |

All listed analogs were verified as tracked source with `git ls-files`. There are no tracked project skills under `.agents/skills/` or `.codex/skills/`; repository guidance is in `AGENTS.md`.

## Pattern Assignments

### `lib/threadline/operator_surface/live/export_status_live.ex` (LiveView presentation, request-response)

**Analog:** The module's existing summary helpers are the exact edit seam. The module assigns `workflow_summary` before rendering, renders it before context guidance and job history (`export_status_live.ex:158-205`), then derives contextual and job summaries at `:465-547`.

**Current control flow** (`export_status_live.ex:465-508`):

```elixir
defp export_workflow_summary(assigns) do
  context_workflow_summary(assigns) || jobs_workflow_summary(Map.get(assigns, :jobs, []))
end

defp context_workflow_summary(assigns) do
  cond do
    assigns[:jobs_state] == :loading ->
      %{title: "Export history is loading", body: "...", status: "Loading"}

    assigns[:jobs_state] == :error ->
      %{title: "Export history is unavailable", body: "...", status: "Read failed"}

    match?(%{status: :valid}, assigns[:timeline_export_context]) ->
      %{title: "Timeline search ready to queue", body: "...", status: "Ready to queue"}

    match?(%{status: :valid}, assigns[:evidence_export_context]) ->
      %{title: "Evidence handoff ready", body: "...", status: "Evidence context"}

    true ->
      nil
  end
end
```

`jobs_workflow_summary/1` currently prioritizes ready, processing, then failed/attention jobs, and its final branch returns “No downloads ready” / “No export jobs” (`:511-547`). The UI contract permits keeping processing/exception guidance only when it gives an affected operator a useful next step unavailable in the row. Remove redundant ready/empty/unavailable-only summaries and preserve valid incoming Timeline/Evidence context messages. If the no-summary path returns `nil`, guard the summary component at the render call rather than passing `nil` into its required map attribute (`:189`, `:251-269`). Keep readiness and permission decisions in their current owners; do not add a denied job status or change `Presentation.export_readiness/2`.

**Production semantics** (`lib/threadline/operator_surface/presentation.ex:283-326,338-357`; `components.ex:65-77`):

```elixir
status == "completed" and has_file_path?(file_path) and not expired?(expires_at, opts) -> :ready
...
def export_downloadable?(job, opts \\ []), do: export_readiness(job, opts) == :ready
```

```heex
<%= if Presentation.export_downloadable?(job) do %>
  ... Download export ...
<% else %>
  <span class="tl-hint" role="status"><%= Presentation.export_status_label(job) %></span>
<% end %>
```

The current component already renders the lifecycle label and only the ready action. Completed-without-file maps to the `Unavailable` readiness group plus `File unavailable`; denied access is the separate `UI.Data.data_state(reason={:unauthorized})` in the existing denied screen, with no job rows. Prefer the narrow summary presentation change unless fresh source inspection proves another production mismatch.

### `test/threadline/operator_surface/live/export_status_live_test.exs` (mounted behavior test, request-response)

**Analog:** Same file, the empty route test at `:212-222` and mixed readiness test at `:810-882`.

```elixir
{:ok, _view, html} = live(conn, "/audit/exports")
assert html =~ "Exports"
assert html =~ ~s|aria-label="Export workflow summary"|
assert html =~ "No downloads ready"
assert html =~ "No export jobs"
```

The old workflow-summary assertions need to change with the approved empty-state contract; keep the existing empty-state heading, body, and Timeline action assertions. The mixed-readiness test already builds ordinary, running, failed, expired, and completed-without-file records and asserts readiness groups and action/status labels. Update/add only assertions for production-visible output changed in this phase. Preserve the test's own repo fixture setup; the phase permits the mounted owner only if the summary change is implemented. Do not use port 5432.

### `examples/threadline_phoenix/storybook/components/data/export_job_history.story.exs` (component story, fixture-to-render transform)

**Analog:** `components/data/data_panel.story.exs:1-30,40-72` for PhoenixStorybook component story metadata and variations; `components/data/coverage_verdict.story.exs:1-50` for a narrow story bound directly to a production component.

```elixir
use PhoenixStorybook.Story, :component
defoverridable doc: 0

alias PhoenixStorybook.Rendering.MarkdownRenderer
alias ThreadlinePhoenixWeb.Storybook.Wrapper

def function, do: &Components.coverage_verdict/1

def imports do
  [{Wrapper, [threadline_preview: 1]}]
end

def template do
  """
  <.threadline_preview ...>
    <.psb-variation />
  </.threadline_preview>
  """
end
```

Use the `:component` story's native `function/0`, `imports/0`, `template/0`, and `%Variation{}` anchors (`data_panel.story.exs:40-72`). Bind directly to `Threadline.OperatorSurface.Live.ExportStatusLive.Components.job_history/1`; source the `ready` and `unavailable` attributes from `Fixtures.operations_exports(:ordinary)` and `Fixtures.operations_exports(:partial)`. Keep provenance and the difference between a readiness group and lifecycle label in PhoenixStorybook docs. Use only those supported job variations; denial is a route state, not a `job_history/1` variation.

**Canvas caveat:** Existing component stories hard-code `theme="dark"` (`data_panel.story.exs:32-38`; `coverage_verdict.story.exs:32-37`). Do not copy that in this phase. `Wrapper.threadline_preview/1` supports `theme_mode="storybook"` and `surface="transparent"` (`lib/threadline_phoenix_web/storybook/wrapper.ex:7-24`); follow the approved UI-SPEC so the standalone component respects the selected mode and stays transparent.

### `examples/threadline_phoenix/storybook/user_flows/operator_export_status.story.exs` (PhoenixStorybook documentation/page, static content)

**Analog:** `user_flows/operator_redaction_inspection.story.exs:1-59`.

```elixir
use PhoenixStorybook.Story, :page

def doc do
  """
  ... job, route, audience, fixture provenance, steps, linked state stories ...
  This Storybook story is static documentation only: it does not navigate,
  authorize an operator, read the database, refresh results, or mutate data.
  """
end

def render(assigns) do
  ~H"""
  <div></div>
  """
end
```

Keep the task narrative, fixture/source refs, links, and static-preview limitations in `doc/0`; the story itself has no fake controls. Use the host's actual audience description (authenticated operator plus the example host's admin-only export capability), and link ready/unavailable component anchors and the existing denied screen. The old denied screen is a page story that calls `UI.Data.data_state` with `reason={:unauthorized}` (`screens/exports/denied.story.exs:1-30`). Do not generalize its host-specific authorization policy to adopters.

### Story indexes

**Analogs:** `components/data/_.index.exs:1-16` and `user_flows/_.index.exs:1-10`.

```elixir
use PhoenixStorybook.Index

def folder_name, do: "Data"
...
def entry("loading_state"), do: [name: "Loading State", index: 6]
```

Add a named `DataIndex.entry("export_job_history")` and a `UserFlowsIndex.entry("operator_export_status")` with unused, stable indexes after the current final entries. Keep the existing index modules/folders; don't introduce a new catalog level or file convention.

### `examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs` (story render and documentation test)

**Analogs:** Component story contract at `:1315-1378` and focused flow documentation test at `:3353-3468`; Export scene fixture/render contract at `:1981-2115`.

```elixir
assert_component_story_contract!(
  StoryModule,
  "components/data/example.story.exs",
  Threadline.OperatorSurface.UI.Data,
  :component_function,
  ~w(populated loading empty)a,
  "Data",
  true
)
```

Use the existing component helper for module discovery, renderer identity, and native variations, then assert the two supported anchors and their ready/unavailable labels/action boundary. For the flow, copy the Redaction guide's structure: assert its file and index entries, `Code.ensure_loaded!`, render via `render_story/1`, normalize `doc/0`, check the canonical job/route, fixture/source/proof refs, links, and static limitation, then cross-check route and `resource.storybook` inventory references (`:3394-3467`). Stories must call production components and fixed fixture constructors; don't render an independent imitation or claim a mounted route from static output.

### `examples/threadline_phoenix/e2e/support/operator-journey-inventory.json` (canonical source/proof catalog data)

**Analogs:** `route.exports` at `:429-475` and `resource.storybook` at `:766-845`.

The Export surface owns route/job identity, host-specific `access`, state and `uiCoverage` entries, fixture/story source refs, and proof refs. Add both story paths to this existing route entry, and mirror the catalog membership under `resource.storybook.sourceRefs` using the established `catalog-<source-id>` IDs. Include source locators that exist in the current story/index files and proof ownership for the ExUnit renderer and Node source/catalog contract. Keep actor reference identity separate from the Storybook viewer. Preserve repo-relative paths and exact route authorization wording. Do not create a parallel map, put `.planning/` paths into runtime evidence, or claim that static docs prove navigation, refresh, download, or permission behavior.

### `examples/threadline_phoenix/e2e/support/operator-route-evidence.test.ts` (filesystem/catalog contract test)

**Analogs:** Story hierarchy check at `:1057-1096` and mutation/negative-control convention at `:1116-1145`.

```ts
const authoredPaths = authoredStoryPaths(storybookRoot);
const catalogStories = storybookSourceRefs.filter((reference) =>
  reference.path.startsWith("examples/threadline_phoenix/storybook/") &&
  reference.path.endsWith(".story.exs"),
);
assert.deepEqual([...new Set(catalogPaths)].sort(), authoredPaths, ...);
```

This generic equality is circular for required presence: it can pass when a story and its inventory entry disappear together. No exact omission-proof story-set test exists yet. Add a literal expected path set for the two new Export stories that is independent of `storybookSourceRefs`, `operator-journey-inventory.json`, and directory discovery; assert each path is represented by the Export route and Storybook resource and exists in the source tree. Follow the existing negative-control style by mutating cloned evidence or a pure validation input to omit each path independently and both together; each omission must fail. Keep the source refs' runtime data independent of `.planning/`.

## Shared Patterns

### Export outcome ownership

- `Presentation.export_readiness/2` and `export_downloadable?/2` own readiness and permission-to-download; `job_history/1` owns the displayed job row. Keep its `status_label`/`export_status_label` distinction intact.
- Host authorization owns denied access. The existing unauthorized `data_state` and denied fixture have no export job rows. Do not add a fake job status or make denial look empty/unavailable.
- `operations_exports/1` is the deterministic fixture API; `:ordinary` is the ready case and `:partial` is completed without file path/start time. Stories should consume the fixture output, not copy status logic.

### Story metadata and rendered UI boundary

- Use PhoenixStorybook native `:component` for `job_history/1` and native `:page` for flow docs. The `.threadline-ui` wrapper contains only the production-rendered component; keep prose/provenance outside it.
- A component story proves composition/labels; the static flow guide proves doc/link presence. Neither establishes mounted auth, DB reads, refresh, or file downloads. Keep the mounted Export owner separate and conditional on the production-visible summary change.
- Respect the `Wrapper`'s selected Storybook mode and transparent component surface from the approved UI contract; existing `theme="dark"` examples are structural analogs, not color-mode guidance.

### Proof and inventory

- The Elixir story owner can load and render PhoenixStorybook modules with `render_component` / `render_story`; it should check `doc/0` and production-source identity as well as HTML markers.
- The Node owner checks repository-relative source locators and inventory agreement. A set inferred from files or inventory only checks agreement, not mandatory presence; the new required Export paths must be literal test expectations.
- Keep runtime assertions and source references independent of planning artifacts. Use the named focused owner commands in `267-VALIDATION.md`; this mapping ran no tests.

## No Exact Analog Found

| File/Pattern | Reason |
|--------------|--------|
| Literal, omission-sensitive expected path contract for both planned Export stories | The current native hierarchy test derives its catalog set from inventory references and compares it to discovered files. It detects disagreement but not a simultaneous source-plus-row deletion. Adapt its owner and current cloned-inventory mutation style with fixed literal path expectations and omission controls. |

## Metadata

**Analog search scope:** Export LiveView/presentation, current Export Storybook screens, component stories and indexes, flow guides, story-render tests, route-evidence tests, canonical journey inventory, and mounted Export owner.  
**Tracked-source gate:** All named analogs were confirmed tracked. The preserved backup branch was not used as a code analog.  
**Pattern extraction date:** 2026-11-25
