# Phase 260: Browse Individual Components and Meaningful Variations — Pattern Map

**Mapped:** 2026-11-18  
**Scope:** PhoenixStorybook component stories, nested folder indexes, and their existing proof owners.  
**Analog sources:** all paths below were verified as tracked repository files.

## File Classification

| New or changed file family | Role | Data flow | Closest analog |
|---|---|---|---|
| `examples/threadline_phoenix/storybook/components/index.exs` and nested `actions`, `display`, `forms`, `data`, `page`, and `overlays/index.exs` | Storybook folder configuration | Static navigation metadata | `storybook/primitives/index.exs`, `storybook/overlays/index.exs` |
| `storybook/components/actions/*.story.exs` — `button`, `icon_button`, `link` | PhoenixStorybook component stories | Static component render | `storybook/overlays/modal.story.exs` |
| `storybook/components/display/*.story.exs` — `badge`, `alert`, `divider`, `spinner`, `avatar`, `card`, `stack`, `cluster`, `stat_tile`, `ref`, `kv`, `code_block` | PhoenixStorybook component stories | Static component render | `storybook/overlays/modal.story.exs`; production owners in `lib/threadline/operator_surface/ui/display.ex` |
| `storybook/components/forms/*.story.exs` — `label`, `error`, `help`, `input`, `field`, `error_summary`, `field_group`, `radio`, `switch`, `combobox` | PhoenixStorybook component stories | Static component render | `storybook/overlays/drawer.story.exs`; production owner in `lib/threadline/operator_surface/ui/form.ex` |
| `storybook/components/data/*.story.exs` — `data_table`, `empty_state`, `error_state`, `loading_state`, `stale_banner`, `data_state`, `data_panel`, `coverage_verdict` | PhoenixStorybook component stories | Static component render from fixed example fixtures | `storybook/overlays/modal.story.exs`; production owners in `ui/data.ex` and `live/coverage_live/components.ex` |
| `storybook/components/page/*.story.exs` — `page_header`, `pager`, `toolbar`, `detail_header`, `tabs`, `segmented_control` | PhoenixStorybook component stories | Static component render | `storybook/overlays/modal.story.exs`; production owner in `ui/page.ex` |
| `storybook/components/overlays/*.story.exs` — `toast`, `reconnect_banner`, `tooltip`, `popover`, `dropdown`, `accordion` (plus the existing modal/drawer owners if the plan relocates them) | PhoenixStorybook component stories | Static preview-local render | `storybook/overlays/modal.story.exs`, `drawer.story.exs` |
| `storybook/primitives/button.story.exs`, `forms/field.story.exs`, `states/data_state.story.exs`, `data_display/data_table.story.exs`, `overlays/disclosures.story.exs` | Existing mixed stories to migrate, narrow, or deliberately retain as links to focused owners | Static component/page render | Their current contents; focused component structure from Modal/Drawer |
| `examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs` | Source/catalog contract test | File reads and assertions | Existing component contracts and `story_paths/0` helper in the same file |
| `examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts` | Browser route and viewport contract | HTTP/LiveView render → DOM and viewport assertions | `representativeStories`, `pageStoryDocumentation`, and `inspectComponentDocumentation` |
| `examples/threadline_phoenix/e2e/support/operator-journey-inventory.json` | Canonical supported-job/state/fixture/proof inventory | Static JSON source references | Existing `resource.storybook` references; change only if a referenced supported-story path actually moves |

`foundations/index.story.exs` remains maintainer-facing documentation. `UI.Display.full_value/1`, `UI.Display.value/1`, and `UI.Page.shell/1` have source-backed rationale for no standalone control story: they are internal value-rendering helpers or a shared app shell. `UI.Form.input/1` should own input-type variations such as checkbox, select, and textarea rather than inventing separate production controls. Do not create component stories for undocumented helpers just to inflate the catalog.

## Pattern Assignments

### Focused native component story

**Analog:** `examples/threadline_phoenix/storybook/overlays/modal.story.exs` (lines 1–35, 55–68); `drawer.story.exs` (lines 1–33, 52–65).

Use the real `PhoenixStorybook.Story` component contract, point `function/0` at the production function, and author one top-level `%Variation{}` for each state that needs its own deep link. Keep purpose/provenance/limitations in `doc/0`; use variation `description` and `note` for the individual example.

```elixir
use PhoenixStorybook.Story, :component
defoverridable doc: 0

alias Threadline.OperatorSurface.UI
alias ThreadlinePhoenixWeb.Storybook.Fixtures
alias ThreadlinePhoenixWeb.Storybook.Wrapper

def function, do: &UI.Overlay.modal/1

def imports do
  [{Wrapper, [threadline_preview: 1]}]
end

def variations do
  [
    %Variation{
      id: :default,
      description: "Open the modal to inspect the production confirmation and local controls.",
      note: "This is a static preview; mounted retention behavior stays with its route.",
      attributes: %{show: false},
      slots: ["...minimal production-component content..."]
    }
  ]
end
```

The actual Modal story uses a local preview-only open/close template around the production modal (`modal.story.exs:38–52`); the Drawer has the same local-preview boundary (`drawer.story.exs:35–49`). Copy that control only where a component needs a local disclosure to inspect its rendered state. For ordinary components, prefer the smaller `function/0` plus `variations/0` contract. Render the shared production function; do not duplicate its HEEx or CSS.

### Nested catalog folders

**Analogs:** `examples/threadline_phoenix/storybook/primitives/index.exs` (lines 1–10), `overlays/index.exs` (lines 1–7).

Use PhoenixStorybook's native index module. Existing indexes set a human-readable `folder_name/0`, icon, order, optional initial open state, and direct-child labels via `entry/1`. Place the new component hierarchy under the `components/` filesystem folder and keep meaningful variants as anchors inside their component story, not as sidebar entries. Existing `operations/index.exs` is a tracked folder-index example if category ordering needs comparison.

```elixir
defmodule ThreadlinePhoenixWeb.Storybook.PrimitivesIndex do
  use PhoenixStorybook.Index

  def folder_name, do: "Primitives"
  def folder_icon, do: {:fa, "shapes", :thin}
  def folder_index, do: 1
  def folder_open?, do: true

  def entry("button"), do: [name: "Buttons And Primitives", index: 0]
end
```

### Focused page story as source material, not a component template

**Analogs:** `storybook/primitives/button.story.exs:1–95`; `storybook/overlays/disclosures.story.exs:1–92`.

These `:page` stories show how existing `Fixtures` and `UI.*` functions are called inside a `threadline_preview` wrapper. They are useful for extracting current realistic attributes/slots, but their mixed galleries are precisely what CAT-02 removes as the sole browse surface. Story-owned prose stays in `doc/0`; keep only actual Threadline renderers inside the preview.

### Existing ExUnit contract

**Analog:** `examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs`.

- `@primitive_contracts`, `@form_contracts`, `@overlay_contracts`, and `@data_display_contracts` (lines 40–92) already enumerate visible component functions and input-type cases. Extend/restructure these entries so each assertion resolves to the focused story that owns that component or an explicit rationale.
- The current “complete authored catalog has fourteen” test (lines 131–145) has a literal `assert length(story_paths) == 14`; replace that count with semantic assertions for component-story ownership while retaining the per-story native `doc/0` and no-`preview_section` checks.
- `rendered_or_source_backed?/3` (lines 1182–1187) is the existing minimum coverage helper; do not let a marker in an unrelated gallery satisfy component ownership.
- `story_paths/0` (lines 1189–1203) already discovers all `*.story.exs` and `index.exs` files. Reuse it for nested catalog assertions rather than adding a second file registry.
- `storybook_route_test.exs` verifies the dev/test-only route boundary, not each story. It should remain unchanged unless the Storybook router configuration itself changes.

### Existing Playwright contract

**Analog:** `examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts`.

- `representativeStories` (lines 19–42) holds the existing route-level browser selection; update moved/renamed routes and add bounded component/variation representatives there.
- `pageStoryDocumentation` (lines 59–115) checks native purpose/provenance/limitations for page stories. Component routes use the nearby `overlayNativeDocumentation` plus `inspectComponentDocumentation` (lines 43–58, 158–213) to assert variation description/note stay outside `.threadline-ui`.
- `viewportWidths` and the existing `reportedViewportWidths` constants (lines 116–120) are the established narrow/desktop widths. Reuse current projects and capture helpers; do not create another browser runner or CI lane.
- Existing source-bound capture helpers already bind route, source, fixture, theme, viewport, and app identity. Add routes to the existing owner and preserve its bounded-capture safeguards.

### Canonical inventory

**Analog:** `examples/threadline_phoenix/e2e/support/operator-journey-inventory.json`, referenced by the source contract around `storybook_stories_test.exs:925–950, 1138–1144`.

The inventory records supported jobs/routes/scenarios/actors/states/fixtures and their story/proof owners. A component-only sample with no supported job or route does not need a fabricated inventory entry. If an existing supported screen story is moved, update its existing `resource.storybook` locator and route/proof references in place. Never add a component registry or copy inventory rows to a new file.

## Shared Patterns

- **Production ownership:** story `function/0` points at `Threadline.OperatorSurface.UI.*` or the shared `CoverageLive.Components.coverage_verdict/1` renderer. Existing production component files are dependencies, not rewrite targets.
- **Fixture ownership:** use `ThreadlinePhoenixWeb.Storybook.Fixtures` (for example `component_assigns/1` or allowlisted `sample/1`) and the established ordinary/stress fixture distinctions. Keep business values realistic; use stress cases only where readability or boundaries are the purpose.
- **Storybook/product boundary:** native `doc/0`, `%Variation{}.description`, and `.note` own catalog copy. `.threadline-ui` wraps only production UI. Static variations do not claim host routing, authorization, data, refresh, downloads, mounted keyboard focus, or mutation behavior.
- **Variation IDs:** stable atoms produce native PhoenixStorybook anchors. Use individual top-level variations whenever a state needs an independently linkable description/note; use a `VariationGroup` only when one shared anchor and note genuinely cover the grouped comparison.
- **No runtime changes:** keep PhoenixStorybook 1.2.0, existing router/config, UI tokens, and mounted LiveView behavior. No package, route, public API, CI, or extra registry changes are needed for the component catalog.

## No Standalone Story Rationale

| Production function | Reason to cover through its owner instead |
|---|---|
| `UI.Display.full_value/1`, `UI.Display.value/1` | Internal `@doc false` render helpers used by higher-level ref/value components; no independent user-facing control. |
| `UI.Page.shell/1` | Internal shared application shell (`@doc false`), not a standalone control. |

