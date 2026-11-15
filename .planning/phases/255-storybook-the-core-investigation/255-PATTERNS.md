# Phase 255: Storybook the Core Investigation - Pattern Map

**Mapped:** 2026-11-15  
**Files analyzed:** 5 expected; 1 conditional  
**Analogs found:** 5 / 5 expected files; conditional CSS analog available

## File Classification

| New/Modified File | Role | Data Flow | Closest Analog | Match Quality |
|---|---|---|---|---|
| `examples/threadline_phoenix/storybook/patterns/acme_4521_transaction.story.exs` (suggested) | component/page story | transform, static render | `storybook/patterns/operator_patterns.story.exs` | role-match |
| `examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/fixtures.ex` | fixture/utility | transform | `Fixtures.operations_exports/1` and `operation_export/2` | role-match |
| `examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs` | test | static render, contract | Phase 252 static Operations contract and inventory-link tests | exact |
| `examples/threadline_phoenix/e2e/support/operator-journey-inventory.json` | config/registry | metadata | `resource.storybook` and `route.transaction` entries | exact |
| `lib/threadline/operator_surface/style/09_responsive.css` (conditional only) | style/config | static layout | `.threadline-ui` shell grid and child placement rules | role-match |

## Pattern Assignments

### Static transaction story

**Analog:** `examples/threadline_phoenix/storybook/patterns/operator_patterns.story.exs`

**Page declaration, imports, and fixture wiring** (lines 1-6, 23-38):

```elixir
defmodule ThreadlinePhoenixWeb.Storybook.Patterns.OperatorPatternsStory do
  use PhoenixStorybook.Story, :page

  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias Threadline.OperatorSurface.UI

  def render(assigns) do
    assigns =
      assigns
      |> assign(:toolbar, Fixtures.group_sample("toolbar"))
      # ...assign data from the example-owned fixture module...

    ~H"""
    <.threadline_preview theme="dark">
      <.preview_section title="Small operator patterns" description="..."><!-- production UI composition --></.preview_section>
    </.threadline_preview>
    """
  end
end
```

Make one focused page story in the existing Patterns branch. Keep `use PhoenixStorybook.Story, :page`, the wrapper, `UI` aliases and a pure `render/1`; follow the approved UI spec for dark/light theme review. Avoid child-LiveView story forms, route simulation, seed invocation and new dependencies. Keep the story documentation adjacent in `doc/0` and identify this as a static populated excerpt.

**Production renderer APIs:** `lib/threadline/operator_surface/ui/page.ex:197-225` declares `UI.Page.detail_header/1` with required `title`, keyed `metadata` slots, and an optional `actions` slot. `lib/threadline/operator_surface/ui/display.ex:154-240` contains `ref/1`, `full_value/1`, `value/1`, and `kv/1`. Example usage of the detail header and ref is in `operator_patterns.story.exs:55-65`. Use these shared components and their required labels; do not copy route markup.

**Production transaction boundary:** `lib/threadline/operator_surface/live/transaction_live.ex:286-329` composes the detail header and transaction/action/correlation metadata. Its private change renderer at `:338-414` includes stream hooks, generated row IDs, row-history links and `phx-click` focus behavior. Do not call or reproduce this interactive list. `Presentation.change_value_token/2` at `lib/threadline/operator_surface/presentation.ex:448-465` produces the existing before/after tokens; `UI.Display.value/1` at `display.ex:213-225` renders them, with redacted values kept free of unsafe titles. Render only the approved two-change selected excerpt and `[REDACTED]` marker.

### Ordinary fixture projection

**Analog:** `examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/fixtures.ex:180-245`

```elixir
def operations_exports(scene) when scene in [... do
  jobs =
    case scene do
      :ordinary -> [operation_export(scene, "completed")]
      # ...explicit deterministic projections for named cases...
    end

  %{scene: scene, jobs_count: length(jobs), job_groups: groups, base_path: "/audit"}
end
```

Add a small clearly named ordinary projection to `Fixtures`; keep it pure and reproducible and return the exact display fields the story needs. Existing `Manifest` constants are the source for ticket 4521, correlation `walk-acme-4521-close`, actor and event time. Use the seeded public reply, ticket open-to-closed change, action and redaction-safe marker; no database read, Repo/seed call, fixed transaction/reply primary key, internal note, canary or stress fixture. Keep runtime-resolved IDs documented as such; omit a transaction ID if it cannot be represented without querying.

### Story contract test and inventory linkage

**Analog:** `examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs`

**Static rendered story contract** (`:274-303`, and inventory-link pattern at `:356-373`):

```elixir
module = ThreadlinePhoenixWeb.Storybook.Operations.ExportsStory
Code.ensure_loaded!(module)
html = Phoenix.LiveViewTest.render_component(fn assigns -> apply(module, :render, [assigns]) end, %{})
ids = Regex.scan(~r/<[^>]+\bid="([^"]+)"/, html, capture: :all_but_first) |> List.flatten()
assert length(ids) == length(Enum.uniq(ids))
refute Regex.match?(~r/<[^>]*\sphx-(?:submit|click)=/, html)
```

Extend this existing test module. Exercise the new page render and assert meaningful static output, ordinary fixture determinism, unique rendered IDs, and absence of story-defined `phx-submit`/`phx-click`. Assert exact story/job/scenario/route and source/proof IDs are present. Follow the existing inventory-link test: read `resource.storybook`, assert the story path/locator, resolve `route.transaction`, and check its `jobId`, source refs and proof refs. The registered route inventory remains the only coverage ledger; do not add a parallel registry or claim renderer-contract tests as fresh seeded-flow proof.

**Inventory analog:** `examples/threadline_phoenix/e2e/support/operator-journey-inventory.json:734-745` has `resource.storybook`; the Transaction surface is at `:140-193`, and the ordinary scenario with fixture/source/proof refs is at `:2280-2324`. Add a `resource.storybook.sourceRefs` entry for the new page and connect its path/locator to `route.transaction` source refs. Preserve `job.acme-4521-investigation`, `scenario.acme-4521-investigation`, `route.transaction`, journey order 2, fixture references (`fixture-manifest-ticket`, `fixture-manifest-correlation`, `fixture-seed-action`), proof owners, audience/access and populated-state dispositions from the approved spec. Keep unsupported and unassessed state explanations in the existing ledger.

### Story wrapper and layout

**Analog:** `examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/wrapper.ex:6-20,23-41`

`threadline_preview/1` supplies the shared `Threadline.OperatorSurface.Style.css`, `.threadline-ui`, theme data attribute, and inner preview container. `preview_section/1` provides the established section header/body. Use these unchanged for the story and preserve the approved full dark/light theme behavior.

The only conditional production CSS analog is `lib/threadline/operator_surface/style/09_responsive.css:185-242`: from 768px, `.threadline-ui` becomes a two-column shell grid and non-shell children are placed in grid column 2. The Storybook wrapper has no live sidebar, so first perform the narrow rendered-width/layout check called out in `255-UI-SPEC.md`. If and only if the preview is constrained to the first track, add a wrapper-selector-scoped placement/reset for `[data-threadline-storybook-preview]` (or its preview child) in the responsive stylesheet. Do not alter live shell selectors or introduce a new frame/token. The spec's 768px observation is a conditional check, not evidence of an existing defect.

Keep the excerpt one-column at all sizes; rely on existing `tl-kv` responsive behavior and value wrapping. Phase 256 owns measured responsive acceptance. Story 255 may check the shell-grid interaction only to decide whether a local CSS correction is necessary.

## Shared Patterns

### Static catalog boundary

**Sources:** existing Patterns page and Phase 252 static story contracts above.  
Render only deterministic content in the Storybook page. No auth, organization scope, DB access, route/query behavior, navigation, focus return, clipboard success, mutations, pagination, or LiveView events are represented by this static story.

### Theme and shared UI

**Sources:** `Wrapper.threadline_preview/1`; `UI.Page.detail_header/1`; `UI.Display.ref/1`, `full_value/1`, `value/1`.  
Keep the transaction distinct from its semantic Audit Action; label the event Actor separately from the support operator/audience; preserve words for operation, status and redaction so color is not the only cue.

### Fixture and evidence provenance

**Sources:** `Fixtures.operations_exports/1`; `resource.storybook`; `route.transaction`; `scenario.acme-4521-investigation`.  
Keep ordinary data separate from stress data. Static component output and the existing synthetic transaction renderer tests do not prove the seeded #4521 flow; the named demo contract remains owner of seeded database/action facts.

## No Analog Found

| File | Role | Data Flow | Reason |
|---|---|---|---|
| None | — | — | Existing Patterns page, pure fixture functions, rendered story contracts and semantic inventory entries provide close local examples. |

## Metadata

**Analog search scope:** `storybook/`, example Storybook modules/tests, `lib/threadline/operator_surface/ui/`, transaction LiveView, responsive styles and operator journey inventory.  
**Files scanned:** 8 strong analog/source files.  
**Pattern extraction date:** 2026-11-15
