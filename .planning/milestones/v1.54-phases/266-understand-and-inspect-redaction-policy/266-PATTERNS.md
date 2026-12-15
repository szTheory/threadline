# Phase 266: Understand and Inspect Redaction Policy - Pattern Map

**Mapped:** 2026-11-20  
**Files analyzed:** 8 planned file groups  
**Analogs found:** 8 / 8

## File Classification

| New/Modified File | Role | Data Flow | Closest Analog | Match Quality |
|-------------------|------|-----------|----------------|---------------|
| `lib/threadline/operator_surface/live/policy_redaction_live.ex` (only if a minimal story-render seam is needed) | LiveView screen / component | request-response | Existing `PolicyRedactionLive.render/1` in the same file | exact reuse |
| `examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/fixtures.ex` | fixture utility | transform | `Fixtures.operations_retention/1` plus `RedactionPresenter.build_report/3` | role-match / data-flow exact |
| `examples/threadline_phoenix/storybook/screens/redaction/*.story.exs` | Storybook screen/state stories | transform | `storybook/screens/retention/ordinary.story.exs` | exact role and flow |
| `examples/threadline_phoenix/storybook/user_flows/operator_redaction_inspection.story.exs` | Storybook user-flow guide | request-response (static guide) | `storybook/user_flows/acme_4521_investigation.story.exs` | role-match |
| `examples/threadline_phoenix/storybook/user_flows/_.index.exs` | Storybook folder index | transform | Existing user-flow index and its contract in `storybook_stories_test.exs` | role-match |
| `examples/threadline_phoenix/e2e/support/operator-journey-inventory.json` | canonical journey/config data | transform | Existing `route.redaction` record in the same file | exact reuse |
| `test/threadline/operator_surface/live/policy_redaction_live_test.exs` | mounted LiveView test | request-response | Existing no-policy and presenter-driven tests in the same file | exact extension |
| `examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs` | Storybook catalog/contract test | transform | Existing canonical source-ref and flow-guide contracts in the same file | exact extension |

The screen story group should include one ordinary deterministic comparison and separate files only for operator-meaningful outcomes, such as no configured policy, unavailable inspection, or invalid schema. Include a refresh-in-flight story only if its static appearance adds a distinct operator explanation. Zero-count sections belong in the configured ordinary scene; they are not the no-policy state. The existing mounted Playwright owner in `examples/threadline_phoenix/e2e/tests/operator-route-states.spec.ts` remains the browser proof owner and is not presumed to need a source change.

## Pattern Assignments

### `lib/threadline/operator_surface/live/policy_redaction_live.ex` (existing production screen)

**Source to preserve:** `lib/threadline/operator_surface/live/policy_redaction_live.ex`

The page already owns the hierarchy, labels, status sections, keyboard-native disclosures, and responsive configured/deployed detail. Reuse this renderer or make the smallest seam necessary for fixture assigns; do not duplicate its HEEx or change presenter/SQL semantics.

**Production section rendering** (lines 145-152):

```elixir
<%= for section <- @sections do %>
  <section class={["tl-section", "tl-policy__section", section_modifier(section.status)]} data-testid="policy-section">
    <div class="tl-section__header tl-policy__section-header">
      <h3 class="tl-section__title"><%= section.title %> (<%= length(section.rows) %>)</h3>
    </div>
    <%= if section.rows == [] do %>
      <p class="tl-policy__empty"><%= empty_section_label(section.status, @report.tables == []) %></p>
    ...
```

The exact inspection boundary and source note already live beside the summary (lines 448-456):

```elixir
<p class="tl-policy__source-note">Configured: host application policy. Deployed: current database trigger definition.</p>
<p class="tl-policy__scope-note">
  This inspection compares current deployed trigger definitions only. It does not establish whether historical audit rows or downstream exports were redacted.
</p>
```

Keep the three category-specific zero-row strings in `empty_section_label/1` (lines 534-538):

```elixir
defp empty_section_label(:drift_detected), do: "No redaction drift detected."
defp empty_section_label(:could_not_introspect), do: "All configured tables introspected."
defp empty_section_label(:config_matches_deployed), do: "No matching deployed policy rows yet."
```

### `examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/fixtures.ex` (fixture utility)

**Analogs:** `examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/fixtures.ex` (`operations_retention/1`, lines 411-543) and `lib/threadline/policy/redaction_presenter.ex` (`build_report/3`, lines 30-75).

Use a named deterministic fixture function, as existing operation fixtures do. For Redaction, construct a report from normalized configured policy and static deployed rows. The pure report builder is deliberately separate from `build/1`, which reads the live database catalog.

**Existing deterministic fixture construction** (`fixtures.ex`, lines 411-435):

```elixir
def operations_retention(scene)
    when scene in [:ordinary, :empty, :loading, :error, :denied, :partial, :zero, :many, :long_text] do
  alias ThreadlinePhoenix.Demo.Manifest
  epoch = Manifest.epoch()

  ordinary = %Threadline.Governance.RetentionRun{
    id: operation_id("retention_run/completed-small"),
    status: "completed",
    deleted_count: 14,
    ...
  }
```

**Pure report-builder contract** (`lib/threadline/policy/redaction_presenter.ex`, lines 30-36, 65-74):

```elixir
def build_report(configured_tables, deployed_rows, opts \\ [])
    when is_map(configured_tables) and is_list(deployed_rows) do
  schema = opts |> Keyword.get(:schema, "public") |> StorageSchema.validate_identifier!(:host_schema)
  ...
  %{summary: ..., tables: tables, grouped: grouped, schema: schema}
end
```

Do not call `RedactionPresenter.build/1`, query a repo, load live policy configuration, or place canary/stress values in the ordinary fixture. Keep sensitive-value canaries and long/boundary data in their separate proof or stress owners.

### `examples/threadline_phoenix/storybook/screens/redaction/*.story.exs` (screen/state stories)

**Analog:** `examples/threadline_phoenix/storybook/screens/retention/ordinary.story.exs`

The tracked ordinary Retention story shows the local PhoenixStorybook `:page` convention, puts provenance/static limits in `doc/0`, and wraps only the rendered production components with `threadline_preview` (lines 1-40):

```elixir
use PhoenixStorybook.Story, :page

import ThreadlinePhoenixWeb.Storybook.Wrapper
alias ThreadlinePhoenixWeb.Storybook.Fixtures
alias Threadline.OperatorSurface.Live.RetentionHistoryLive.Components

def doc do
  """
  Ordinary Retention history and estimate
  Fixture: `ThreadlinePhoenixWeb.Storybook.Fixtures.operations_retention(:ordinary)`;
  ...
  It is static fixture data, not a SQL result or recorded outcome.
  """
end

def render(assigns) do
  assigns = assign(assigns, :scene, Fixtures.operations_retention(:ordinary))

  ~H"""
  <.threadline_preview theme="dark">
    <Components.retention_preview ... />
    ...
  </.threadline_preview>
  """
end
```

Adapt the fixture and renderer to Redaction, retaining Threadline's production markup and shared components. Put story purpose, fixture provenance, canonical route/job/proof links, and static/read-only limits in PhoenixStorybook `doc/0`, outside `.threadline-ui`. Static stories do not establish authorization, routing, live DB reads, refresh, focus, or mutations.

### `examples/threadline_phoenix/storybook/user_flows/operator_redaction_inspection.story.exs` (flow guide)

**Analog:** `examples/threadline_phoenix/storybook/user_flows/acme_4521_investigation.story.exs`; contract owner: `examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs`, lines 2989-3044 and 3080-3090.

The existing flow contract checks that the guide is documentation-only, includes its audience and route/job/fixture/proof references, and does not render a fake product screen:

```elixir
story_path = "user_flows/acme_4521_investigation.story.exs"
story_source = story_file!(story_path)
story = ThreadlinePhoenixWeb.Storybook.UserFlows.Acme4521InvestigationStory
doc = story.doc()

assert doc =~ "Storybook documentation only."
assert doc =~ "Audience: authenticated, read-only, organization-scoped Acme support investigator"
...
html = render_story(story)
refute html =~ "threadline-preview"
refute html =~ "tl-"
```

Use the same documentation-only distinction for `operator_redaction_inspection`; link the existing `route.redaction`, `job.operator-redaction-inspection`, `proof-redaction-1`, and `proof-redaction-2` IDs. The flow should explain the task and hand off to mounted owners, not simulate navigation or inspection.

### `examples/threadline_phoenix/storybook/user_flows/_.index.exs` (flow folder index)

**Analog:** the existing user-flow index, with the explicit entry contract exercised by `storybook_stories_test.exs` at lines 2284-2309.

Add the named flow through PhoenixStorybook's current native index convention. Do not create a second catalog or add route/job mappings outside the canonical journey inventory. The screen/state folder should follow the existing screen catalog organization.

**Index entry contract** (`storybook_stories_test.exs`, lines 2303-2304):

```elixir
assert source =~ "use PhoenixStorybook.Story, :page"
assert index_source =~ "entry(\"operator_export_status\")"
```

### `examples/threadline_phoenix/e2e/support/operator-journey-inventory.json` (canonical route/job/story mapping)

**Analog:** existing `route.redaction` record, lines 511-545.

The record already owns the route, job, production renderer, source references, mounted proof owners, access boundary, and mapped UI states. Extend the existing record or its canonical Storybook resource references with the new story and fixture source references; preserve `proof-redaction-1` / `proof-redaction-2` as mounted owners.

**Existing route/proof shape** (lines 511-529):

```json
{
  "id": "route.redaction",
  "jobId": "job.operator-redaction-inspection",
  "renderer": {"module":"Threadline.OperatorSurface.Live.PolicyRedactionLive", ...},
  "sourceRefs": [...],
  "proofRefs": [
    {"id":"proof-redaction-1", ...},
    {"id":"proof-redaction-2", ...}
  ]
}
```

Avoid a parallel story registry. The existing Storybook contract checks that every authored story has exactly one canonical source path and that each locator still exists (`storybook_stories_test.exs`, lines 238-270).

### `test/threadline/operator_surface/live/policy_redaction_live_test.exs` (mounted proof)

**Analog:** existing same-file tests for the no-configured-policy distinction, unreadable outcomes, invalid schemas, and no-leak canaries.

The no-policy test intentionally sets empty configuration and rejects category-specific zero-count copy (lines 173-190):

```elixir
Application.put_env(:threadline, :trigger_capture, tables: %{})
{:ok, _view, html} = live(conn, "/audit/policy/redaction?schema=threadline")

assert count_occurrences(html, "No configured policy to compare") == 4
refute html =~ "No redaction drift detected."
refute html =~ "No introspection failures."
```

Add a separate configured-schema case with the required category counts at zero and assert each heading/count/helper pairing exactly. Keep the existing no-policy case and existing authorization, unreadable, invalid-schema, and canary assertions intact. Use the mounted owner for route and host behavior claims.

### `examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs` (catalog contract)

**Analog:** same-file canonical inventory and flow-story contract tests.

The catalog contract checks source existence/locators and complete story coverage (lines 238-270):

```elixir
for reference <- references do
  assert File.regular?(path), "missing canonical Storybook source ..."
  assert File.read!(path) =~ reference["locator"], "stale locator ..."
end

assert catalog_story_paths == authored_story_paths,
       "the canonical inventory must cover every authored Storybook story exactly by path"
```

Add bounded assertions for the Redaction story modules, fixture source references, story docs outside the product wrapper, and the flow guide's canonical IDs/static limitation. Do not expand this into a full catalog visual test.

## Shared Patterns

### Static fixture safety

**Sources:** `lib/threadline/policy/redaction_presenter.ex:23-36,77-107`; `storybook/screens/retention/ordinary.story.exs:8-21,25-40`.

Story fixtures use `build_report/3` with static inputs and then the production renderer. Live DB reads stay on the mounted LiveView path. Story documentation remains in `doc/0`; `.threadline-ui` contains only Threadline-rendered UI.

### State ownership

**Sources:** `policy_redaction_live_test.exs:173-220,314-324,405-420,449-457,502-517`; `operator-journey-inventory.json:527-544`.

Keep no configured policy, configured zero-count categories, unreadable deployment, and invalid schema distinct. Keep mounted routing/auth/read/refresh/focus claims with mounted owners. Keep canaries separate from ordinary static fixtures, and preserve no-leak assertions.

### Canonical inventory

**Sources:** `operator-journey-inventory.json:511-545`; `storybook_stories_test.exs:238-270,2989-3044`.

Story docs link canonical route/job/fixture/proof IDs. Add source refs to the existing inventory and maintain its path/locator contract; do not introduce a second registry.

## No Analog Found

None for the planned file groups. Redaction-specific examples do not exist yet; use the tracked role/data-flow analogs above and the pure `RedactionPresenter.build_report/3` seam.

## Metadata

**Analog search scope:** `lib/threadline/operator_surface/live/`, `lib/threadline/policy/`, `test/threadline/operator_surface/live/`, and the example app's Storybook screens, user flows, contract tests, fixtures, and operator journey inventory.  
**Tracked-source gate:** all named analog source files were verified with `git ls-files`; dirty or untracked Actor History files were not used as analogs.  
**Pattern extraction date:** 2026-11-20
