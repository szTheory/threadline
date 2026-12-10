# Storybook Catalog Architecture Research (2026-11-17)

## Decision

Use PhoenixStorybook's own story types and folder hierarchy to make the catalog
browsable from individual production components through named groups, screens,
and user flows. Keep Storybook explanations and fixture provenance in the
PhoenixStorybook presentation. Scope Threadline's theme wrapper to the actual
Threadline-rendered component or composition.

For one component, give each meaningful variant its own variation ID,
description, note, and navigable anchor. Do not make every variant a top-level
sidebar entry; that duplicates component ownership and makes the navigation
noisy. Split unrelated components and semantic state families into distinct
entries. Use page/example stories for named assemblies, supported screens, and
flows.

## Evidence from this checkout

- The example app pins PhoenixStorybook `~> 1.2.0`; its installed guides and
  source support `:component`, `:page`, and `:example` stories, per-variation
  IDs/descriptions/notes, nested folders, and `index.exs` folder labels/order.
- PhoenixStorybook's component guide presents a component's meaningful states
  as variations with individual previews and anchors. Pages support authored
  content; examples compose UI for higher-level review.
- The catalog currently has 14 story pages across nine folders. The reported
  `primitives/button` combines 14 primitive families; `states/data_state`
  combines unrelated components and states; `overlays/disclosures` mixes
  several overlay and disclosure components. Forms, data display, named groups,
  patterns, and export/retention screens also combine independent topics.
- Every current story's `preview_section` and `threadline_preview` place
  Storybook headings, limitations, route/job identifiers, and fixture
  provenance inside Threadline's `.threadline-ui` wrapper. This is broad enough
  to fix through one catalog convention, not isolated CSS overrides.
- `examples/threadline_phoenix/e2e/support/operator-journey-inventory.json`
  already owns jobs, routes, scenarios, represented states, fixture links, and
  proof owners. Keep it as the coverage ledger; do not add a second story
  registry.
- Static stories remain visual/documentation surfaces. Mounted LiveView and
  route tests retain ownership of auth, database reads, navigation, refresh,
  downloads, focus, and mutations.

## Approaches considered

1. Keep the existing broad pages and only adjust spacing. This minimizes
   migration but leaves components, states, and examples hard to find.
2. Give every individual value/state its own sidebar entry. This maximizes
   separation but creates a flat, noisy catalog and duplicates component
   descriptions/ownership.
3. Use native PhoenixStorybook levels. Component stories hold purposeful,
   separately anchored variations; named groups, screens, and flows each get
   their own entry in nested, labeled folders. This aligns navigation with the
   work being reviewed and uses supported APIs.

## Recommendation and tradeoffs

Choose approach 3. Move explanatory text and fixture metadata out of the
Threadline theme. Keep a short `doc()` summary in PhoenixStorybook's shell and
put variant-specific meaning in native variation descriptions/notes. Avoid a
second long block of documentation that merely shifts the first-view problem
upward.

At the component level, separate component families into independent entries
and group only variants that share an axis. At the group/screen/flow levels,
keep each story focused on one named composition or operator job. Preserve
existing canonical job/scenario/fixture IDs and link those entries through the
journey inventory. Use only realistic static composition where the production
renderers can be reused faithfully; do not simulate live operations.

The migration can span UI milestones. This milestone should establish the
catalog convention, fix the reported Coverage/States/Primitives/Disclosures
examples, and audit/map every existing story so the remaining catalog work is
explicit and ordered. Later milestones can continue converting lower-priority
families without implying the overall UI program is complete.

## Relevant upstream references

- [PhoenixStorybook story types](https://phoenix-storybook.hexdocs.pm/PhoenixStorybook.Story.html)
- [PhoenixStorybook setup and folder hierarchy](https://phoenix-storybook.hexdocs.pm/setup.html)
- [PhoenixStorybook component variations and templates](https://phoenix-storybook.hexdocs.pm/components.html)
- [PhoenixStorybook sandboxing](https://phoenix-storybook.hexdocs.pm/sandboxing.html)

## Sibling decisions reconciled

- **Taxonomy:** component stories with meaningful separately anchored
  variations; page/example stories for named groups, screens, and flows; nested
  folders/index files for areas.
- **Presentation:** PhoenixStorybook owns narrative/provenance; Threadline's
  theme wraps only actual production components or compositions.
- **Traceability:** the canonical route/job/fixture/state/proof inventory
  remains authoritative. Static composition never replaces mounted proof.
