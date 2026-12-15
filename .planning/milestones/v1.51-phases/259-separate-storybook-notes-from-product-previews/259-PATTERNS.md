# Phase 259: Separate Storybook Notes from Product Previews - Pattern Map

**Mapped:** 2026-11-17  
**Files analyzed:** 21 implementation surfaces (wrapper, 14 authored stories, 2 contract owners, 4 typography owners)  
**Analogs found:** 21 / 21; the exact desired annotation-free preview boundary has no existing authored-story example.

## File Classification

| New/Modified File | Role | Data Flow | Closest Analog | Match Quality |
|---|---|---|---|---|
| `examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/wrapper.ex` | component/helper | static render | same file, lines 12-41 | exact |
| `examples/threadline_phoenix/storybook/foundations/index.story.exs` | page story | static render | `operations/coverage_readiness.story.exs` | role-match |
| `examples/threadline_phoenix/storybook/primitives/button.story.exs` | page story | static render | same file; `operations/coverage_readiness.story.exs` for doc/preview split | role-match |
| `examples/threadline_phoenix/storybook/forms/field.story.exs` | page story | static render | same file; `operations/coverage_readiness.story.exs` for doc/preview split | role-match |
| `examples/threadline_phoenix/storybook/states/data_state.story.exs` | page story | static render | same file; `operations/coverage_readiness.story.exs` for doc/preview split | role-match |
| `examples/threadline_phoenix/storybook/data_display/data_table.story.exs` | page story | static render | `operations/exports.story.exs` | role-match |
| `examples/threadline_phoenix/storybook/overlays/disclosures.story.exs` | page story | static render | `operations/coverage_readiness.story.exs` | role-match |
| `examples/threadline_phoenix/storybook/overlays/modal.story.exs` | component story | static render + local preview state | `overlays/drawer.story.exs`; same native component-story API | exact |
| `examples/threadline_phoenix/storybook/overlays/drawer.story.exs` | component story | static render + local preview state | `overlays/modal.story.exs`; same native component-story API | exact |
| `examples/threadline_phoenix/storybook/groups/operator_groups.story.exs` | page story | static render | `operations/exports.story.exs` | role-match |
| `examples/threadline_phoenix/storybook/patterns/operator_patterns.story.exs` | page story | static render | `groups/operator_groups.story.exs` | exact |
| `examples/threadline_phoenix/storybook/patterns/acme_4521_transaction.story.exs` | page story | static render | `operations/exports.story.exs` | role-match |
| `examples/threadline_phoenix/storybook/operations/coverage_readiness.story.exs` | page story | static fixture to shared production renderer | same file; `operations/exports.story.exs` for doc/preview split | exact |
| `examples/threadline_phoenix/storybook/operations/exports.story.exs` | page story | static fixture to shared production renderer | same file | exact |
| `examples/threadline_phoenix/storybook/operations/retention.story.exs` | page story | static fixture to shared production renderer | `operations/exports.story.exs` | role-match |
| `examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs` | test/contract | source + rendered static HTML | same file, lines 112-129 and 593-750 | exact |
| `examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts` | browser contract/evidence | Storybook route + rendered preview | same file, lines 820-970 and 1920-2005 | exact |
| `lib/threadline/operator_surface/style/01_tokens.css` | style tokens | transform | same file, lines 15-39 | exact |
| `lib/threadline/operator_surface/style/08_overlays_motion.css` | style rule | transform | same file, lines 584-592 | exact |
| `lib/threadline/operator_surface/style/09_responsive.css` | responsive style rule | transform | same file, lines 614-618 | exact |
| `test/threadline/operator_surface/style_contract_test.exs` | style contract test | source transform | same file, lines 788-791 and 1143-1184 | exact |

The 14 story files above are the existing authored `*.story.exs` files listed in Phase 259's roadmap scope. Category `index.exs` files are navigation metadata, not part of the 14 story-page count. Twelve stories use `:page`; Modal and Drawer use `:component` and should retain that type.

## Pattern Assignments

### Storybook theme wrapper

**Analog:** `examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/wrapper.ex`

**Current product-preview boundary** (lines 12-20):

```elixir
def threadline_preview(assigns) do
  ~H"""
  <div class="threadline-ui" data-tl-theme={@theme} data-threadline-storybook-preview="true">
    <Threadline.OperatorSurface.Style.css />
    <div class={["tl-storybook-preview", @class]} data-threadline-preview-container="true" {@rest}>
      <%= render_slot(@inner_block) %>
    </div>
  </div>
  """
end
```

Keep this helper as the boundary that loads the real Threadline stylesheet and sets dark/light/system theme values around actual Threadline UI. Its companion `preview_section/1` (lines 30-41) emits product classes such as `tl-page__title` for Storybook section titles; that is why current notes become visually indistinguishable from product UI. Stories should stop using it for annotations. Do not widen the wrapper to include Storybook prose or change global Storybook chrome.

### Page-story documentation and static content

**Primary analog:** `examples/threadline_phoenix/storybook/operations/coverage_readiness.story.exs`

**Native story doc** (lines 7-13):

```elixir
def doc do
  """
  Static production verdict for the public table audit-readiness page.
  The ordinary fixture includes a migration-history gap and does not describe
  the host database. The mounted Coverage route owns schema selection, refresh,
  authorization, database reads and remediation.
  """
end
```

This is already the project convention for concise PhoenixStorybook-owned copy. `operations/exports.story.exs` lines 8-20 is a fuller current example with route/job/source/proof IDs and explicit non-claims. Move each story's purpose, caveats, provenance, and canonical references into its native documentation; keep its preview for shared production components and compositions. Avoid copying a second long annotation block into the preview.

**Current Coverage render boundary** (lines 16-37):

```elixir
def render(assigns) do
  assigns = assign(assigns, :coverage, Fixtures.operations_coverage_readiness())

  ~H"""
  <.threadline_preview theme="dark">
    <.preview_section title="Static table audit readiness" description="An example of which public tables are recorded. This static fixture does not describe the host app's database.">
      <section class="tl-coverage-readiness-story" aria-label="Static table audit readiness example">
        <h2>Audit readiness for public tables</h2>
        ...
        <Components.coverage_verdict snapshot={@coverage.snapshot} schema={@coverage.schema} />
        ...
      </section>
    </.preview_section>
  </.threadline_preview>
  """
end
```

Retain the deterministic `Fixtures.operations_coverage_readiness/0` input and the shared `Components.coverage_verdict/1`; change the annotation placement without replacing that production renderer or presenting fixture values as live host data. The story-only heading `Audit readiness for public tables` is separate from the shared verdict heading. The mounted page's actual page heading is `UI.Page.page_header title="Audit coverage"` in `lib/threadline/operator_surface/live/coverage_live.ex:188-199`.

### Page stories that compose multiple production renderers

**Analog:** `examples/threadline_phoenix/storybook/operations/exports.story.exs`

**Imports and native doc** (lines 1-20):

```elixir
defmodule ThreadlinePhoenixWeb.Storybook.Operations.ExportsStory do
  use PhoenixStorybook.Story, :page
  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias Threadline.OperatorSurface.Live.ExportStatusLive
  alias Threadline.OperatorSurface.UI

  def doc do
    """
    Static production Export composition: route.exports / job.operator-export-status,
    source-exports-6, proof-exports-1 and proof-exports-2. ...
    Static examples do not establish permissions, query results, file availability,
    downloads, persistence or reconnect safety. ...
    """
  end
```

Its `render/1` (lines 23-46) assigns deterministic scenes from `Fixtures`, then renders shared production components inside `threadline_preview`. Copy this separation: the outer PhoenixStorybook doc carries explanation, while the themed preview carries only representative Threadline UI. Keep data static; no Repo, seed operation, authorization, query, or download is part of a Storybook renderer.

### Native component stories and variation notes

**Analog:** `examples/threadline_phoenix/storybook/overlays/modal.story.exs`

**Component-story type and variation pattern** (lines 1-20, 44-54):

```elixir
use PhoenixStorybook.Story, :component

@moduledoc """
An inert destructive-confirmation example. It starts closed so reviewers can inspect the
trigger, open state, and close behavior independently.
No retention action is connected to this preview.
"""

def function, do: &UI.Overlay.modal/1

def variations do
  [
    %Variation{
      id: :default,
      description: "Open the modal to inspect its keyboard and focus behavior.",
      attributes: %{show: false, ...},
      ...
    }
  ]
end
```

The example app declares PhoenixStorybook `~> 1.2.0` and locks version `1.2.0` at `examples/threadline_phoenix/mix.exs:80` and `examples/threadline_phoenix/mix.lock:41`. The installed API supports `:page`/`:component`, native `doc/0`, and `%Variation{}` / `%VariationGroup{}` with stable IDs and per-variation descriptions/notes. Dependency files under `deps/` are ignored install mirrors, so they are API evidence, not project analog paths. Phase 259 can rely on existing docs and should not expand into Phase 260's component/variation taxonomy migration.

## Coverage heading and type-token source

The static story reuses the exact production verdict function: `lib/threadline/operator_surface/live/coverage_live/components.ex:12-39` renders `.tl-coverage-verdict__title`; `coverage_live.ex:188-199` owns the actual mounted `Audit coverage` page header through `UI.Page.page_header`.

The approved heading metrics are in `brand/tokens.json:701-713` (Familjen Grotesk, 600, 28px, 1.2 line height, `-0.01em` letter spacing) and are described in `brand/brand.json:482-489`. For the verdict heading, the current style source is `lib/threadline/operator_surface/style/08_overlays_motion.css:584-592`: it uses `--tl-font-heading`, `--tl-font-size-title`, `--tl-line-heading`, and `--tl-weight-strong`, but does not set `letter-spacing`. `style/01_tokens.css:15-39` defines title 28px, heading line height 1.2, strong weight 600, and `--tl-tracking-tight: 0`; that tracking value does not match the approved heading metric. The `.tl-page__title` style is separately declared in `style/03_page_home.css:268-275` and also omits tracking. Do not treat the existing zero tracking token as the approved title value or confuse the story-only `h2` with either production heading.

The story-specific mobile override is `lib/threadline/operator_surface/style/09_responsive.css:614-618` and targets `.tl-coverage-readiness-story .tl-coverage-verdict__title`; check it at the 320px/375px review widths. `test/threadline/operator_surface/style_contract_test.exs:788-791` currently checks only the verdict heading's size and line height; lines 9-15 check the page title's family, size, weight, and line height. The global typography token contract is at lines 1143-1184. Extend the closest selector contract to cover the approved tracking when resolving this phase's explicit type requirement. The existing `--tl-tracking-tight` is used by the separate `.tl-home__headline` rule (`style/03_page_home.css:30-34`); do not change it globally to make the Coverage title pass. Add a heading-specific token or selector declaration and test it. `test/threadline/brandbook_token_parity_test.exs` owns approved color parity, not typography. Avoid a global font reset or Storybook-shell selector.

## Contract and Evidence Owners

- `examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs:112-129` owns wrapper source invariants; lines 158-176 own authored metadata/provenance signals. Its Phase 258 Coverage contract at lines 593-750 checks the shared renderer, deterministic fixture, route/job identity, static-only boundary, visible verdict, and canonical inventory references. Update these assertions to verify metadata ownership outside the rendered Threadline preview, without dropping fixture/provenance and no-live-behavior checks.
- `examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts:820-970` owns Storybook Coverage browser evidence. It currently locates the Storybook notes inside `.threadline-ui`, requires the story title and route/job metadata in the preview viewport, checks the verdict at 320/375/768/1280, records screenshots, and checks for operative controls. Adapt this owner to test the new native documentation location and the verdict's initial view at 320px/375px. Preserve the existing dark theme/source identity and static-control boundary.
- `operator-storybook.spec.ts:1920-2005` owns representative Storybook routes and narrower viewport smoke checks. Update the Coverage marker/locator if moved; keep unrelated catalog routes and browser evidence semantics intact.
- `examples/threadline_phoenix/e2e/tests/operator-coverage-readiness.spec.ts:115-185` owns mounted LiveView coverage behavior across 320/375/768/1024/1440, and lines 223-239 plus 243 onward own route/link and DB-backed proof. These tests remain the authority for live route behavior; a static Storybook preview must not replace or imitate them.

## Shared Patterns

### Documentation versus product preview

**Sources:** `wrapper.ex:12-41`, Coverage `doc/0` and `render/1` (`coverage_readiness.story.exs:7-37`), Exports `doc/0` and `render/1` (`exports.story.exs:8-46`).

Keep docs in PhoenixStorybook's native presentation. Use `threadline_preview` only around actual Threadline UI; do not put story titles, route/job IDs, fixture provenance, limitations, or static/live caveats under `.threadline-ui`.

### Truthful static evidence

**Sources:** `coverage_readiness.story.exs:16-37`, `storybook_stories_test.exs:593-750`, `operator-storybook.spec.ts:820-970`.

Reuse deterministic fixture owners and shared production renderers. Keep caveats explicit that fixture values are static, and keep auth, database reads, refresh, downloads, routing, focus, and mutations with mounted owners.

### Production typography

**Sources:** `brand/tokens.json:701-713`, `style/08_overlays_motion.css:584-592`, `style/01_tokens.css:15-39`, `style_contract_test.exs:788-791`.

Use the approved brand heading metrics as the authority. The production verdict selector already sets family, size, weight and line height but has no letter-spacing declaration; current `--tl-tracking-tight: 0` differs from brand `-0.01em`. Add the smallest scoped style/token and style-contract change that reconciles those metrics, while preserving the theme-token architecture.

## No Analog Found

There is no existing authored story where all Storybook notes live in the native shell and the `.threadline-ui` tree contains only Threadline-rendered UI. Each current story uses `preview_section` or equivalent story-authored headings/annotations inside the themed preview. Compose the new boundary from the pinned PhoenixStorybook `doc/0` / component documentation APIs and the existing `threadline_preview` helper; do not treat the current mixed presentation as the target convention.

## Do Not Couple

- Do not combine Phase 259's metadata/first-view fix with Phase 260's split into individual component stories/variations or Phase 261's nested Groups/Screens/Flows navigation.
- Do not add a parallel story, fixture, route, or job registry. Existing route/job/state/fixture/proof ownership remains in `examples/threadline_phoenix/e2e/support/operator-journey-inventory.json`.
- Do not move auth, database queries, live refresh, downloads, focus behavior, or mutations into static stories; mounted LiveView and route owners retain those behaviors.
- Do not modify archived v1.50 artifacts/evidence or reuse their artifact destinations for Phase 259 captures. The existing Storybook browser spec contains historical Phase 257/258 evidence paths; new phase evidence needs a Phase 259-owned destination.
- Do not couple Storybook copy adjustments to brand color parity or broad/global CSS changes. The brand parity test covers colors; approved type values come from `brand/tokens.json` and should be enforced by the closest operator stylesheet contract.

## Metadata

**Analog search scope:** `examples/threadline_phoenix/storybook/`, its Storybook wrapper, existing example ExUnit/Playwright owners, Coverage LiveView shared renderer, approved brand type tokens, and operator typography sources.  
**Tracked-source gate:** every project analog named above is tracked by Git. Installed PhoenixStorybook API evidence is pinned in the tracked example `mix.exs` and `mix.lock`; ignored `deps/` paths are not emitted as analogs.  
**Pattern extraction date:** 2026-11-17
