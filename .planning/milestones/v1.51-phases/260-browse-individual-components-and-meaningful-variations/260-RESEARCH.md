# Phase 260: Browse Individual Components and Meaningful Variations — Research

**Researched:** 2026-11-18  
**Domain:** PhoenixStorybook component stories, Threadline Phoenix.Component catalog, source-bound UI verification  
**Confidence:** HIGH

## Summary

Phase 260 can use the installed PhoenixStorybook 1.2.0 API as designed. The locked dependency defines `%Variation{}` with an atom ID, description, note, component attributes/slots, and template controls; its story renderer turns each top-level variation ID into a native anchor. The same dependency supports labeled nested folders through `index.exs`. No package or framework change is needed. [VERIFIED: `examples/threadline_phoenix/deps/phoenix_storybook/lib/phoenix_storybook/stories/variation.ex:37-49`; `examples/threadline_phoenix/deps/phoenix_storybook/lib/phoenix_storybook/live/story/variations.ex:55-76,190-192`; `examples/threadline_phoenix/deps/phoenix_storybook/lib/phoenix_storybook/stories/index.ex:1-14`]

The reviewed examples show the problem: existing page stories combine many independently reviewable production components and semantic states. The source-backed inventory below covers the present `UI` modules plus the shared Coverage verdict renderer. Make one focused `:component` story per independently useful production component, with stable top-level variations for its meaningful states; keep unrelated semantic panels in a labeled `States` branch. Retain normal Storybook docs outside `.threadline-ui`, reuse current fixtures and source functions, and leave host behavior with mounted owners. These are the accepted Phase 260 constraints, not new architecture choices. [VERIFIED: `.planning/phases/260-browse-individual-components-and-meaningful-variations/260-UI-SPEC.md:25-44,95-109`; `.planning/ROADMAP.md:61-72`; `AGENTS.md:184-200`]

**Primary recommendation:** Migrate the current mixed component/state pages into PhoenixStorybook-native component stories and labeled nested folders, placing each state that must be separately linked in its own top-level `%Variation{}` entry. Update the existing story/component contracts and the affected browser route/proof owners alongside each move; keep `operator-journey-inventory.json` as the only supported-job/state/fixture/proof ledger.

## Architectural Responsibility Map

| Capability | Primary Tier | Secondary Tier | Rationale |
|------------|-------------|----------------|-----------|
| Production component rendering | Browser / Client | — | Story variations invoke the existing Phoenix.Component functions with deterministic attributes and slots. |
| Catalog discovery and variation navigation | Browser / Client | Frontend Server (SSR) | PhoenixStorybook discovers `.story.exs` under `content_path`, builds the sidebar, and renders native variation anchors. |
| Fixture selection and provenance | Frontend Server (SSR) | Browser / Client | Story modules call the existing example fixture adapters; metadata remains in native Storybook docs. |
| Live route, authorization, reads, focus lifecycle, downloads, refresh, mutations | API / Backend | Browser / Client | These behaviors are owned by the mounted operator routes and their existing tests; static stories cannot establish them. |
| Catalog proof traceability | Frontend Server (SSR) | Browser / Client | Existing source/route contracts and browser checks consume the checked-in journey inventory; it is not a runtime database. |

The inventory is a checked-in JSON file, not a runtime database. The code ownership and static/live boundary are defined in the project architecture guidance. [VERIFIED: `AGENTS.md:9-17,166-200`; `examples/threadline_phoenix/e2e/support/operator-journey-inventory.json:739-751`]

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| CAT-02 | Every existing component family shown in the current catalog has an independently browsable component story or a recorded source-backed reason it does not have a standalone component story. Meaningful component states/variants have distinct PhoenixStorybook variation IDs, descriptions/notes, and anchors so they can be inspected and linked separately without generating a flat sidebar entry for every value. | Installed 1.2.0 variation/index API, source inventory, route and story contract owners, and bounded verification map below. [VERIFIED: `.planning/REQUIREMENTS.md:14`; exact requirement: “Every existing component family shown in the current catalog has an independently browsable component story or a recorded source-backed reason it does not have a standalone component story. Meaningful component states/variants have distinct PhoenixStorybook variation IDs, descriptions/notes, and anchors so they can be inspected and linked separately without generating a flat sidebar entry for every value.”] |
</phase_requirements>

## Standard Stack

### Core

| Library / tool | Version | Purpose | Why Standard |
|----------------|---------|---------|--------------|
| PhoenixStorybook | `1.2.0` | Native component stories, variation previews/anchors, nested sidebar folders | It is already locked for the example app's dev/test environments. [VERIFIED: `examples/threadline_phoenix/mix.lock:41`; `examples/threadline_phoenix/mix.exs:80-81`] |
| Phoenix.Component / HEEx | Existing project stack | Render the real Threadline production components inside examples | All target modules are first-party `Phoenix.Component` functions; no installed component library owns this inventory. [VERIFIED: `lib/threadline/operator_surface/ui/actions.ex:1-20`; `lib/threadline/operator_surface/ui/data.ex:1-10`] |
| ExUnit + Phoenix.LiveViewTest | Existing project stack | Story source, taxonomy, wrapper, and dev-route contracts | Existing tests already cover these boundaries. [VERIFIED: `examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs:1-5`; `storybook_route_test.exs:1-9`] |
| Playwright | Local CLI `1.60.0` observed | Existing source-bound Storybook route/viewport review | The current browser owner is `operator-storybook.spec.ts`; no new lane is required. [VERIFIED: `examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts:19-42,116-120`] |

The dependency declaration is exactly `{:phoenix_storybook, "~> 1.2.0", only: [:dev, :test]}`. [VERIFIED: `examples/threadline_phoenix/mix.exs:80`]

Elixir `1.17.3` on Erlang/OTP `27`, Node `v22.14.0`, and npm `10.9.2` are present in the current environment. `127.0.0.1:5433` accepts PostgreSQL connections; this probe does not establish that the phase test database is created/migrated. Preserve the state instruction verbatim: “preserving the existing no-5432/no-4100 boundaries.” [VERIFIED: local runtime/version probes 2026-11-18; `.planning/STATE.md:117`; `examples/threadline_phoenix/config/test.exs:17`; `examples/threadline_phoenix/e2e/run-e2e.sh:7-15`]

### Alternatives Considered

| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| PhoenixStorybook native component stories | Existing `:page` galleries | Existing pages make unrelated components and state families harder to browse independently; keep page/example stories for the higher-level material assigned to Phase 261. [VERIFIED: `.planning/research/2026-11-17-storybook-catalog-architecture.md:3-26,50-60`] |
| Top-level variation entries with anchors | `VariationGroup` for every set of values | A group has one top-level anchor and one group note; group child notes do not display. Use a group only for a genuinely cohesive comparison whose children do not require individual native descriptions/notes/anchors. [VERIFIED: `examples/threadline_phoenix/deps/phoenix_storybook/lib/phoenix_storybook/stories/variation.ex:51-95`; `examples/threadline_phoenix/deps/phoenix_storybook/guides/components.md:311-313`] |

**Installation:** None. Keep the existing `phoenix_storybook` dependency and current package lock.

## Architecture Patterns

### Installed PhoenixStorybook 1.2.0 API

The locked dependency's exact type and struct are:

> `@type t :: %__MODULE__{ id: atom, description: String.t() | nil, note: String.t() | nil, let: atom | nil, slots: [String.t()], attributes: map, template: :unset | String.t() | nil | false }`  
> `@enforce_keys [:id]`  
> `defstruct [:id, :description, :note, :let, slots: [], attributes: %{}, template: :unset]`

[VERIFIED: `examples/threadline_phoenix/deps/phoenix_storybook/lib/phoenix_storybook/stories/variation.ex:37-49`]

`PhoenixStorybook.Story`'s installed component contract exposes `function/0` and accepts `variations/0 :: [Variation.t() | VariationGroup.t()]`. In the local render template each top-level variation receives an `id={anchor_id(variation)}` container and a link to that fragment; `anchor_id/1` stringifies the atom and replaces `_` with `-`. A stable atom containing underscores therefore becomes a hyphenated DOM fragment. This follows directly from the implementation. [VERIFIED: `examples/threadline_phoenix/deps/phoenix_storybook/lib/phoenix_storybook/stories/story.ex:144-160`; `examples/threadline_phoenix/deps/phoenix_storybook/lib/phoenix_storybook/live/story/variations.ex:55-76,190-192`]

Use individual `%Variation{}` entries when the requirement is a separately navigable state. The renderer iterates the story's top-level list to create the variation headings/anchors; a `%VariationGroup{}` is a single top-level block with its own anchor, and its child notes are ignored by the installed component guide. This is the main implementation pitfall for CAT-02. [VERIFIED: `examples/threadline_phoenix/deps/phoenix_storybook/lib/phoenix_storybook/live/story/variations.ex:55-76`; `examples/threadline_phoenix/deps/phoenix_storybook/lib/phoenix_storybook/stories/variation.ex:51-95`; `examples/threadline_phoenix/deps/phoenix_storybook/guides/components.md:311-313`]

PhoenixStorybook's folder `index.exs` can name/reorder/open a folder and label/reorder its direct story children. Exact local callbacks include `folder_name/0`, `folder_icon/0`, `folder_open?/0`, `folder_index/0`, and `entry/1`; folder nesting follows the content directory structure. Use those native facilities for `Components / Actions`, `Components / Display`, `Components / Forms`, `Components / Data`, `Components / Page`, `Components / Overlays`, and `States`, rather than adding a flat sidebar row for each variation value. [VERIFIED: `examples/threadline_phoenix/deps/phoenix_storybook/lib/phoenix_storybook/stories/index.ex:1-14,36-45,56-71`; [CITED: https://phoenix-storybook.hexdocs.pm/setup.html]]

Official HexDocs currently resolves to PhoenixStorybook 1.5.0 rather than the pinned 1.2.0. Its component/setup guidance agrees with the local API on variations, notes, and folder hierarchy, but exact compatibility claims in this phase are grounded in the locked 1.2.0 source opened above. There is no observed API contradiction. [CITED: phoenix-storybook.hexdocs.pm/components.html; phoenix-storybook.hexdocs.pm/PhoenixStorybook.Stories.Variation.html; local version evidence: `examples/threadline_phoenix/mix.lock:41`]

### Component Inventory to Browse

Inventory from the actual source owners; component names below are the production function names. These files are the source of truth for exact signatures and current rendering. The lists intentionally do not define every attribute/state combination.

| Story folder / source owner | Production components to inventory | Current catalog/proof implication |
|-----------------------------|------------------------------------|----------------------------------|
| `Components / Actions` — `UI.Actions` | `button/1`, `icon_button/1`, `link/1` | All three are currently mixed into `primitives/button.story.exs`; the primitive contract must migrate to their actual individual story owners. [VERIFIED: `lib/threadline/operator_surface/ui/actions.ex:20-70`; `storybook_stories_test.exs:40-44`] |
| `Components / Display` — `UI.Display` | `badge/1`, `alert/1`, `divider/1`, `spinner/1`, `avatar/1`, `card/1`, `stack/1`, `cluster/1`, `stat_tile/1`, `ref/1`, `full_value/1`, `value/1`, `kv/1`, `code_block/1` | Several are currently only represented in the primitive/state/data-display galleries; retain a source-backed assertion per actual component owner. [VERIFIED: `lib/threadline/operator_surface/ui/display.ex:19-269`; `storybook_stories_test.exs:44-54,84-90`] |
| `Components / Forms` — `UI.Form` | `label/1`, `error/1`, `help/1`, `input/1`, `field/1`, `error_summary/1`, `field_group/1`, `radio/1`, `switch/1`, `combobox/1` | Keep input types and meaningful field states in variations; form contract currently points only at the mixed `forms/field.story.exs`. [VERIFIED: `lib/threadline/operator_surface/ui/form.ex:13-268`; `storybook_stories_test.exs:57-70`] |
| `Components / Data` — `UI.Data` | `data_table/1`, `empty_state/1`, `error_state/1`, `loading_state/1`, `stale_banner/1`, `data_state/1`, `data_panel/1` | Current page combines the table, panel, and states. Preserve semantic distinctions. The exact `data_state/1` clauses are `:loading`, `:no_data`, `:unauthorized`, `:source_down`, `:redacted`, and `:pruned`, plus a generic fallback. [VERIFIED: `lib/threadline/operator_surface/ui/data.ex:35-78,115-160,191-255,306-349`; `storybook_stories_test.exs:84-91`] |
| `Components / Page` — `UI.Page` | `page_header/1`, `pager/1`, `toolbar/1`, `detail_header/1`, `shell/1`, `tabs/1`, `segmented_control/1` | Existing primitive/data-display/disclosure contracts cover separate components from this module; do not leave them represented only by unrelated family galleries. [VERIFIED: `lib/threadline/operator_surface/ui/page.ex:35-51,119-145,184-224,276-358`; `storybook_stories_test.exs:52-54,72-82,90-91`] |
| `Components / Overlays` — `UI.Overlay` | `modal/1`, `drawer/1`, `toast/1`, `reconnect_banner/1`, `tooltip/1`, `popover/1`, `dropdown/1`, `accordion/1` | Modal and Drawer are already `:component` stories with isolated local controls; preserve these patterns and split the mixed disclosure page into focused stories. [VERIFIED: `examples/threadline_phoenix/storybook/overlays/modal.story.exs:1-14`; `examples/threadline_phoenix/storybook/overlays/drawer.story.exs:1-13`; `lib/threadline/operator_surface/ui/overlay.ex:16-476`; `examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs:72-82,330-370`] |
| `Components / Data` — `CoverageLive.Components` | `coverage_verdict/1` | Give this shared production renderer its own focused component story using the same ordinary fixture. Keep the current Coverage page story as the screen-level owner for Phase 261 and retain its route/fixture/browser proof. [VERIFIED: `lib/threadline/operator_surface/live/coverage_live/components.ex:9-41`; `examples/threadline_phoenix/storybook/operations/coverage_readiness.story.exs:1-28`; `examples/threadline_phoenix/e2e/support/operator-journey-inventory.json:365-372,739-751`] |
| Source-backed rationale; no standalone component story | `UI.Display.full_value/1`, `UI.Display.value/1`, `UI.Page.shell/1` | `full_value/1` and `value/1` are internal `@doc false` value-rendering helpers used by higher-level value/ref components; `shell/1` is a shared app-level wrapper and is explicitly `@doc false`. Keep them covered through their enclosing components and mounted screens, rather than pretending each is a stand-alone product control. [VERIFIED: `lib/threadline/operator_surface/ui/display.ex:204-240`; `lib/threadline/operator_surface/ui/page.ex:228-276,305`] |

The named families match the known component owners in the Phase 260 UI contract, but the source review must still scan every existing `.story.exs` and shared component call before declaring the migration complete; group/pattern/screen examples may be the only current source of a component sample. For the button story, the production `variant` values are exactly `primary secondary quiet-primary danger ghost icon`; its `disabled` and `compact` attrs are independent axes, and exhaustive cross-products are unnecessary. [VERIFIED: `.planning/phases/260-browse-individual-components-and-meaningful-variations/260-UI-SPEC.md:25-44`; `.planning/ROADMAP.md:61-72`; `lib/threadline/operator_surface/ui/actions.ex:8-18`; quoted production values: `values: ~w(primary secondary quiet-primary danger ghost icon)`]

### Current Story Pages and Existing Proof Owners

| Current source | Phase 260 disposition | Contract/proof owner to update |
|----------------|-----------------------|--------------------------------|
| `foundations/index.story.exs` | Keep focused maintainer documentation; do not use it as the component gallery. | Story docs/presentation contract; no supported route claim implied. [VERIFIED: `examples/threadline_phoenix/storybook/foundations/index.story.exs:1-65`] |
| `primitives/button.story.exs` | Split Actions/Display/Page components into native component stories; each focused story has one production function and selected meaningful variations. | `storybook_stories_test.exs:@primitive_contracts`; `operator-storybook.spec.ts:representativeStories` and affected responsive browser cases. [VERIFIED: `examples/threadline_phoenix/storybook/primitives/button.story.exs:1-95`; `examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs:40-55`] |
| `forms/field.story.exs` | Split actual Form functions by component; preserve realistic ordinary and stress samples with existing fixture allowlists. | `storybook_stories_test.exs:@form_contracts`; representative story route/marker and responsive browser cases. [VERIFIED: `examples/threadline_phoenix/storybook/forms/field.story.exs:1-103`; `examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs:57-70`] |
| `states/data_state.story.exs` | Split production data-state components into component stories; use top-level variations for each individually meaningful reason. Keep only genuinely composed semantic panels under `States`. | State story contract plus existing scenario/source/proof references for state fixtures such as the canonical `scenario.state-empty`; affected browser route and anchor checks. [VERIFIED: `examples/threadline_phoenix/storybook/states/data_state.story.exs:1-91`; `examples/threadline_phoenix/e2e/support/operator-journey-inventory.json:2790-2820`] |
| `data_display/data_table.story.exs` | Move `data_table/1`, `data_panel/1`, and other production components into their own component stories; keep zero/one/many and paging variations with the component that owns them. | `storybook_stories_test.exs:@data_display_contracts`; table/panel browser checks and existing fixture/proof references. [VERIFIED: `examples/threadline_phoenix/storybook/data_display/data_table.story.exs:1-171`; `examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs:84-92`] |
| `overlays/disclosures.story.exs` | Split Toast, Tooltip, Popover, Dropdown, Accordion, Tabs, and Segmented Control into focused stories. | `storybook_stories_test.exs:@overlay_contracts`; representative route/marker and responsive browser checks. [VERIFIED: `examples/threadline_phoenix/storybook/overlays/disclosures.story.exs:1-92`; `examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs:72-82`] |
| `overlays/modal.story.exs`, `overlays/drawer.story.exs` | Already use native `:component`; keep their focused source owners and local-only controls, then verify their variation IDs/notes/anchors against CAT-02. | Modal/Drawer documentation and inert-control checks in `storybook_stories_test.exs`; existing representative route proofs. |
| `operations/coverage_readiness.story.exs` | Add a focused component story for `coverage_verdict/1`; retain this current route/fixture-level story for Phase 261. | Existing `resource.storybook`, `route.coverage`, fixture and static browser proof references; mounted Coverage route remains the real behavior owner. [VERIFIED: `examples/threadline_phoenix/storybook/operations/coverage_readiness.story.exs:1-31`; `examples/threadline_phoenix/e2e/support/operator-journey-inventory.json:365-372,739-751`] |
| `operations/exports.story.exs`, `operations/retention.story.exs`, `groups/*`, `patterns/*` | Keep higher-level screen/group/pattern work in Phase 261. Only update a source/proof locator if Phase 260 actually moves a referenced component story. | `storybook_stories_test.exs`; `operator-storybook.spec.ts:representativeStories` and `pageStoryDocumentation`; canonical `resource.storybook` / journey inventory. |

Source inventory baseline: current `operator-storybook.spec.ts` has 14 representative stories; it includes one capture/render case per listed story and responsive loops at the existing widths. The list is a route/browser selection, not a separate component registry. [VERIFIED: `examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts:19-42,116-120,2905-3025`; story source headers opened under `examples/threadline_phoenix/storybook/`]

### Recommended Project Structure

```text
examples/threadline_phoenix/storybook/
├── foundations/                 # Maintainer-facing docs; not a component gallery
├── components/
│   ├── actions/                  # Button, icon button, link
│   ├── display/                  # One production display component per story
│   ├── forms/                    # One production form component per story
│   ├── data/                     # Table, data panel, and data-state components
│   ├── page/                     # Header, pager, toolbar, tabs, etc.
│   └── overlays/                 # Modal, drawer, toast, disclosure components
├── states/                       # Focused standalone semantic panels only
├── groups/                       # Phase 261
├── screens/                      # Phase 261
└── flows/                        # Phase 261
```

Folder names are recommended labels, not a change to public route/API names. Keep `groups`, screens/areas, and flows as Phase 261 work; do not use component stories to absorb those levels. `index.exs` labels can keep navigation names clear even when filesystem slugs are compact. [VERIFIED: `.planning/ROADMAP.md:61-84`; `.planning/phases/260-browse-individual-components-and-meaningful-variations/260-UI-SPEC.md:95-109`; local `Index` contract above]

### Data and Proof Flow

```mermaid
flowchart LR
  A[Production Phoenix.Component] --> B[Focused :component story]
  C[Existing deterministic fixture] --> B
  B --> D[Top-level Variation entries]
  D --> E[Native preview, code, description, note, anchor]
  B --> F[Story source contract]
  E --> G[Focused Storybook browser route/viewport proof]
  H[Supported route/state/fixture] --> I[Existing journey inventory]
  I --> G
  J[Mounted LiveView owner] --> K[Auth, data, routing, focus, refresh, download, mutation proof]
```

The diagram separates authored visual examples from supported route/state claims. A component-only sample needs no fake route. If a story represents an existing supported state, fixture, route, or job, update that story's source/proof reference in the existing inventory rather than creating a component registry. [VERIFIED: `AGENTS.md:166-200`; `examples/threadline_phoenix/e2e/support/operator-journey-inventory.json:739-751`; `.planning/REQUIREMENTS.md:22-26`]

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Variation links | Custom JS anchors, hash handlers, or sidebar entries per state | Stable top-level `%Variation{}` IDs with native anchors | PhoenixStorybook 1.2.0 already creates fragments and links from IDs. [VERIFIED: `examples/threadline_phoenix/deps/phoenix_storybook/lib/phoenix_storybook/live/story/variations.ex:55-76,190-192`] |
| Component examples | Duplicate HEEx or lookalike component implementations | Existing `UI.*` production functions and current fixture owners | Static stories are meant to show the actual implementation. [VERIFIED: `.planning/phases/260-browse-individual-components-and-meaningful-variations/260-UI-SPEC.md:103-109`] |
| State taxonomy | New registry or a synthetic host request | Existing `data_state/1` and `data_panel/1`, plus `operator-journey-inventory.json` when a supported state is represented | Existing source and inventory are authoritative and keep operational behavior separate. [VERIFIED: `lib/threadline/operator_surface/ui/data.ex:169-255,306-349`; `AGENTS.md:188-200`] |
| Storybook annotations | Threadline-specific notes/callouts inside `.threadline-ui` | PhoenixStorybook `doc/0`, `%Variation{}.description`, and `.note` | The wrapper should contain actual product UI only. [VERIFIED: `examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/wrapper.ex:12-20`; `AGENTS.md:188-200`] |

**Key insight:** Variation ownership gives maintainers a direct route to one component and one named state while keeping sidebar hierarchy meaningful. PhoenixStorybook already provides the presentation and anchors, so the project only needs to author useful native entries and update existing proof owners.

## Common Pitfalls

### 1. Using a page story for a component-level contract

**What goes wrong:** The component still appears beside unrelated UI and its meaningful state is not independently inspectable.  
**Why:** The current `primitives/button.story.exs` uses `:page` and visibly renders Actions, Display, and Page functions in one preview.  
**How to avoid:** Use `:component` stories that point at the real production function and keep only the minimum wrapper/context required. [VERIFIED: `examples/threadline_phoenix/storybook/primitives/button.story.exs:1-94`; `examples/threadline_phoenix/deps/phoenix_storybook/lib/phoenix_storybook/stories/story.ex:15-38`]

### 2. Grouping states that each need a deep link

**What goes wrong:** A group gets one anchor and one group note; child notes do not appear under the installed guide's rule.  
**How to avoid:** Put each independently reviewable value in a top-level `%Variation{}` with its own stable ID, description, and state/provenance note. Use a group only when one shared preview/description genuinely matches the comparison. [VERIFIED: `examples/threadline_phoenix/deps/phoenix_storybook/lib/phoenix_storybook/stories/variation.ex:51-95`; `examples/threadline_phoenix/deps/phoenix_storybook/lib/phoenix_storybook/live/story/variations.ex:55-76`; `examples/threadline_phoenix/deps/phoenix_storybook/guides/components.md:311-313`]

### 3. Treating every possible input as a variation

**What goes wrong:** The component story turns into a cross product of theme, state, data size, and edge conditions.  
**How to avoid:** Use the already-approved meaningful-state list—`disabled`, `empty`, `permission`, `loading`, `stale`, `unavailable`, `error`, `redacted`, `pruned`, `null`, `pagination`, and `timezone` boundaries where applicable—and retain ordinary versus stress fixture ownership. Do not multiply unrelated axes. [VERIFIED: `.planning/ROADMAP.md:66-72`; `.planning/phases/260-browse-individual-components-and-meaningful-variations/260-UI-SPEC.md:95-109`]

### 4. Leaving the fixed fourteen-story assertion in place

**What goes wrong:** The existing story test will fail as soon as new component stories raise the catalog count above the existing baseline.  
**How to avoid:** Replace the literal count assertion with meaningful ownership checks that prove each current production component has a focused component story or documented rationale; keep the all-story native-doc/product-preview boundary check. Do not replace it with unrelated marker counting. Final broad-catalog reconciliation belongs to Phase 261. The source assertion is exactly `assert length(story_paths) == 14`. [VERIFIED: `examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs:131-145`; `.planning/ROADMAP.md:70-84`]

### 5. Confusing a static state rendering with a live proof

**What goes wrong:** A story implies successful host authorization, query freshness, route state, download, or mutation from a fixed fixture.  
**How to avoid:** Keep state prose and provenance in native Storybook docs; mounted tests continue to own those behaviors. Existing Modal/Drawer controls are local-only, and Theme changes must not silently alter the Threadline preview theme. [VERIFIED: `AGENTS.md:166-200`; `.planning/phases/260-browse-individual-components-and-meaningful-variations/260-UI-SPEC.md:95-109`; `examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts:43-58`]

## Code Examples

This is the exact local PhoenixStorybook variation example (reproduced from the installed 1.2.0 source); it demonstrates supported fields without inventing app-specific attribute values:

```elixir
%Variation{
  id: :default,
  description: "Default dropdown",
  note: "This variation shows the most common use case.",
  attributes: %{
    label: "A dropdown"
  }
}
```

For Threadline stories, use the same shape but set `function/0` to the production component function and provide its real required attributes/slots from the existing fixtures. Source shows `use PhoenixStorybook.Story, :component` and `def function, do: &MyAppWeb.MyComponent.my_component/1`; the story contract is `variations/0`. [VERIFIED: `examples/threadline_phoenix/deps/phoenix_storybook/lib/phoenix_storybook/stories/variation.ex:17-33`; `examples/threadline_phoenix/deps/phoenix_storybook/lib/phoenix_storybook/stories/story.ex:15-38,144-160`]

## Validation Architecture

Nyquist validation is enabled (`workflow.nyquist_validation: true`). Use existing checks and browser evidence; do not create a new CI lane. The local test service is available on `127.0.0.1:5433`; the example test helper calls `Ecto.Adapters.Postgres.storage_up(config)` then `Ecto.Migrator.run(repo, :up, all: true)`. Verify the service/database identity and capacity before a test run, then run focused checks in a managed background session. No tests were run during this research. [VERIFIED: `.planning/config.json` (`"nyquist_validation": true`); `AGENTS.md:56-70`; `.planning/conventions/research-verification-and-efficiency.md:44-67,93-99`; `examples/threadline_phoenix/test/test_helper.exs:1-25`; environment probe 2026-11-18]

### Test Framework

| Property | Value |
|----------|-------|
| Framework | ExUnit / Phoenix.LiveViewTest; Playwright `1.60.0` installed |
| Config | `examples/threadline_phoenix/test/test_helper.exs`; `examples/threadline_phoenix/e2e/playwright.config.ts` |
| Quick run | Focused Storybook story and route test files |
| Browser run | `mix verify.example_browser --project=desktop-chromium` with `operator-storybook.spec.ts` and a bounded `--grep`; use a verified free isolated app port and test DB port `5433` |

### Phase Requirements → Test Map

| Requirement / claim | Test type | Existing owner / command | File exists? |
|---------------------|-----------|--------------------------|--------------|
| CAT-02: each current component has a focused native component story or explicit rationale; component/variation ownership is source-bound | Contract | `cd examples/threadline_phoenix && DB_HOST=127.0.0.1 DB_PORT=5433 MIX_ENV=test mix test test/threadline_phoenix_web/storybook_stories_test.exs` | Yes; update `@primitive_contracts`, `@form_contracts`, `@overlay_contracts`, and `@data_display_contracts` so assertions point at real new owners. |
| Native folder hierarchy, documentation boundary, route exposure | Contract / route | `cd examples/threadline_phoenix && DB_HOST=127.0.0.1 DB_PORT=5433 MIX_ENV=test mix test test/threadline_phoenix_web/storybook_route_test.exs` | Yes; route test protects dev/test mount and production isolation. |
| Variation anchors and focused preview render at narrow widths | Browser | Root `mix verify.example_browser --project=desktop-chromium operator-storybook.spec.ts --grep '<affected story route/title>' --retries=0`; enumerate affected stories in the existing owner and review them at `320`, `375`, and `1280` px. | Yes; `e2e/tests/operator-storybook.spec.ts` has per-story route checks, reported `viewportWidths` and layout capture helpers. |
| Story behavior does not claim real route/auth/read/focus/refresh/download/mutation behavior | Existing mounted owners, only if a supported owner or link changes | Run the directly affected mounted route/component test already recorded in the journey inventory; do not substitute a static story test. | Yes; select by current `proofRefs` in `operator-journey-inventory.json`. |

The current browser file has `viewportWidths = [320, 375, 768]` and separately reports `1280` for screenshot/layout observations. Extend or invoke the changed-story proof so each newly changed route is inspected at the UI spec's `320px`, `375px`, and `1280px` conditions; keep the UI spec's native-shell-mode requirement where a changed story is rendered in both modes. [VERIFIED: `examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts:116-120,2905-3025`; `.planning/phases/260-browse-individual-components-and-meaningful-variations/260-UI-SPEC.md:108`]

### Wave 0 Gaps

- No framework or dependency gap.
- Update the fixed story-count assertion and migrate existing component contracts with the stories. Preserve all-story native-doc/wrapper checks.
- Add assertions for each variation ID, description/note, generated anchor, and exact production function owner at the story contract boundary. Ensure a negative control demonstrates that moving/removing a required story owner fails the contract.
- Repoint browser route markers and inventory source/proof references only when their existing owner paths change; do not create a parallel component registry.

## Project Constraints (from AGENTS.md)

- Use PhoenixStorybook and Phoenix LiveView/HEEx in the example/dev/test boundary; do not introduce React or a speculative Fablebook adapter. [VERIFIED: `AGENTS.md:184-186`]
- Give individual production components their own native component stories and separately described, anchored meaningful variations. Use named stories and labeled nested folders for higher levels; keep unrelated components and state families separate. [VERIFIED: `AGENTS.md:188-193`]
- Keep story descriptions, route/job/fixture references, provenance, and operational caveats in PhoenixStorybook's normal presentation, outside `.threadline-ui`; the wrapper contains only Threadline-rendered UI. [VERIFIED: `AGENTS.md:193-200`]
- Reconcile with the existing route/job/state/fixture/proof inventory. Do not create a parallel registry or use static stories to simulate host routing, authorization, database reads, refresh, downloads, focus, or mutations. [VERIFIED: `AGENTS.md:166-173,196-200`]
- Reuse deterministic realistic adoption scenarios and current production components. Keep ordinary fictional business data separate from stress cases. Keep behavior/API churn low without evidence of a task blocker. [VERIFIED: `AGENTS.md:151-159,166-173`]
- Use the approved `brand/` source and existing token owners. The shell keeps its native style; apply brand typography/color only to Threadline-rendered component previews. [VERIFIED: `AGENTS.md:140-146`; `brand/BRAND.md` Brand at a glance; `brand/brand.json` type and palette tokens; `brand/assets/README.md` fonts/assets inventory; Phase 260 UI spec lines 48-87]
- Prefer named verification entrypoints and focused existing checks. Keep automated apps/tests in managed background sessions, preserve failure logs and exit status, and do not treat a timeout alone as justification for a foreground run. [VERIFIED: `AGENTS.md:30-53,56-70`]
- No manual UAT gate is needed for behavior that can be verified automatically. This run's routine review pause through Phase 261 is waived by the maintainer; stop at a real phase/milestone boundary or authority/risk decision. [VERIFIED: `.planning/STATE.md:28,55-57`; `AGENTS.md:174-182`]

## Security Domain

Security work is limited to retaining the existing example/dev/test boundary and preventing static content from implying protected live behavior. The Storybook route is compiled behind `dev_routes`; existing route tests assert `/dev/storybook` and asset routes in the example's dev/test table, outside authenticated `/audit`, and absent from production config. Preserve this boundary and avoid adding secrets or real host records to fixtures. [VERIFIED: `examples/threadline_phoenix/lib/threadline_phoenix_web/router.ex:1-27`; `examples/threadline_phoenix/test/threadline_phoenix_web/storybook_route_test.exs:9-55`; `AGENTS.md:188-200`]

### Applicable ASVS Categories

| ASVS category | Applies | Control for this phase |
|---------------|---------|------------------------|
| V2 Authentication | No new authentication flow | Keep Storybook on its existing dev/test route; do not add login or white-label APIs. |
| V3 Session Management | No new session behavior | No session or auth changes in component stories. |
| V4 Access Control | Yes, boundary only | Preserve dev/test-only route and production exclusion; keep mounted protected routes as the proof owner. |
| V5 Validation, Sanitization and Encoding | Limited | Story authors supply static values; keep rendering in Phoenix/HEEx and do not inject host-controlled content into authored docs or variations. |
| V6 Stored Cryptography | No | No cryptographic storage, tokens, or secrets are involved. |
| V14 Configuration | Yes, boundary only | Keep the existing Storybook enablement and route behind the example `dev_routes` setting; production remains disabled. |

The ASVS 5.0.0 category names above were checked against the OWASP developer guide's category list; the current standard names V5 “Validation, Sanitization and Encoding” and V6 “Stored Cryptography.” [CITED: https://devguide.owasp.org/en/03-requirements/05-asvs/; https://asvs.owasp.org/]

### Known Threat Patterns

| Pattern | STRIDE | Mitigation |
|---------|--------|------------|
| Exposing Storybook in production | Elevation of privilege / information disclosure | Keep compile-time `dev_routes` route guard and production route contract. |
| Static preview implying authorized or fresh host data | Information disclosure / spoofing | Label fixture/provenance/limits in native docs and retain mounted route proof refs for actual claims. |
| Unsafe host behavior attached to story controls | Tampering | Keep destructive and overlay controls inert/local, with mounted LiveView as the only operational owner. |

## State of the Art

| Previous catalog use | Phase 260 target | Impact |
|----------------------|------------------|--------|
| One page story contains multiple production families | Native component story per component | Maintainers browse one production owner at a time. |
| Multiple states rendered together in a gallery | Top-level variations with stable IDs, note/description, and native anchor | Each meaningful value is inspectable/linkable without a flat sidebar. |
| One mixed, fixed-count test defines the catalog boundary | Per-component source ownership contracts plus all-story presentation checks | The test remains valid as the number of stories grows. |

## Assumptions Log

| # | Claim | Section | Risk if Wrong |
|---|-------|---------|---------------|
| — | None; technical claims are grounded in opened local sources, official documentation, or current environment probes. | — | — |

## Open Questions

1. **Exact component-story count after migration:** This is an implementation result, not a scope decision. Derive stories from the actual function/component scan and retain source-backed rationale when one does not merit a standalone story; do not lock a guessed count in a test.

## Environment Availability

| Dependency | Required by | Available | Version / observation | Fallback |
|------------|------------|-----------|-----------------------|----------|
| Elixir / OTP | Story compile and ExUnit | Yes | Elixir `1.17.3`, OTP `27` | None needed |
| PhoenixStorybook | Compile/render component stories | Yes | Locked `1.2.0`; dependency sources present | None; no upgrade planned |
| Node / Playwright | Existing Storybook browser proof | Yes | Node `v22.14.0`; Playwright CLI `1.60.0` | None needed |
| PostgreSQL test service | Example app/test boot | Yes | `127.0.0.1:5433` accepts connections; DB/schema readiness not yet verified | Use only the established isolated test DB/service; do not use port `5432` |
| Isolated browser app port | Browser proof | Verify immediately before run | Existing runner honors `PORT` / `THREADLINE_E2E_PORT`; user's Storybook is active on `4100` | Select a verified free local port; do not use `4100` |

## Sources

### Primary (HIGH confidence)

- Installed PhoenixStorybook 1.2.0 source under `examples/threadline_phoenix/deps/phoenix_storybook`: variation/index/story contracts, per-variation rendering and anchor generation, plus the installed components guide.
- Threadline component sources under `lib/threadline/operator_surface/ui/` and `lib/threadline/operator_surface/live/coverage_live/components.ex`.
- Existing catalog contracts: `examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs`, `storybook_route_test.exs`, `e2e/tests/operator-storybook.spec.ts`, and the canonical `e2e/support/operator-journey-inventory.json`.
- Phase requirements/design: `.planning/REQUIREMENTS.md`, `.planning/ROADMAP.md`, `260-UI-SPEC.md`, `259-UI-SPEC.md`, accepted catalog architecture research, `.planning/STATE.md`, and root `AGENTS.md`.
- Approved brand: `brand/BRAND.md`, `brand/brand.json`, `brand/assets/README.md`.

### Official documentation (MEDIUM confidence for current public guidance)

- [PhoenixStorybook component stories](https://phoenix-storybook.hexdocs.pm/components.html) — variation groups, notes, templates.
- [PhoenixStorybook variation type](https://phoenix-storybook.hexdocs.pm/PhoenixStorybook.Stories.Variation.html) — variation fields and preview model.
- [PhoenixStorybook setup and folder hierarchy](https://phoenix-storybook.hexdocs.pm/setup.html) — story content paths and nested organization. These docs currently serve v1.5.0; exact v1.2.0 details above come from the local locked dependency source.

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH — package version and installation boundary read from the example's lock/mix files.
- Architecture/API: HIGH — exact installed PhoenixStorybook 1.2.0 and production component sources opened directly.
- Pitfalls: HIGH — current mixed stories, tests, anchors, and canonical inventory were inspected.
- Verification: HIGH for test ownership and route/viewport contracts; medium for future browser duration, which depends on the final number of focused component entries.

**Research date:** 2026-11-18  
**Valid until:** 2026-12-18, or until PhoenixStorybook is upgraded or the story/test contract changes.
