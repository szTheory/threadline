---
phase: 260-browse-individual-components-and-meaningful-variations
plan: "01"
subsystem: ui
tags: [phoenix-storybook, components, responsive-proof]

# Dependency graph
requires:
  - phase: 259-separate-storybook-notes-from-product-previews
    provides: Native Storybook documentation outside the Threadline preview and source-bound browser evidence.
provides:
  - Focused Button, Icon Button, and Link component stories with separately named variations.
  - Native Components and Actions navigation metadata for the six planned component areas and three action stories.
  - Exact component ownership contracts and source-bound responsive captures for the action stories.
affects: [phase-260-plans-02-through-09, phase-261-catalog-reconciliation]

# Actuals
actuals:
  tokens: 9882
  tasks: 2
  commits: 10

# Tech tracking
tech-stack:
  added: []
  patterns:
    - PhoenixStorybook component stories use the exact production renderer, native variation metadata, and the shared Threadline preview wrapper.
    - PhoenixStorybook generated IDs identify each component instance while the authored variation IDs provide stable anchors.
    - A compiled Storybook-only adapter avoids the Phoenix.Component.link/1 import collision and delegates to UI.Actions.link/1.

key-files:
  created:
    - examples/threadline_phoenix/storybook/components/actions/button.story.exs
    - examples/threadline_phoenix/storybook/components/actions/icon_button.story.exs
    - examples/threadline_phoenix/storybook/components/actions/link.story.exs
    - examples/threadline_phoenix/storybook/components/index.exs
    - examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/components/link_adapter.ex
  modified:
    - examples/threadline_phoenix/storybook/index.exs
    - examples/threadline_phoenix/storybook/components/actions/index.exs
    - examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs
    - examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts
    - lib/threadline/operator_surface/ui/actions.ex

key-decisions:
  - "Use PhoenixStorybook-generated per-variation component IDs; authored attributes do not override those stable IDs."
  - "Allow the production Button and Icon Button to pass through the standard id attribute required by PhoenixStorybook's generated component instances."
  - "Keep the Link workaround inside the example Storybook boundary; it delegates to the existing production component and adds no public API."

patterns-established:
  - "Each production action has its own native component story; fixture provenance and static-operation limits remain in PhoenixStorybook documentation."
  - "Capture responsive Storybook pages from scroll position zero after separately verifying a native variation deep link."

requirements-completed: [CAT-02]

coverage:
  - id: D1
    description: "Button is browseable as a focused production component with nine independently anchored variations."
    requirement: CAT-02
    verification:
      - kind: unit
        ref: "examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs — focused component ownership contract"
        status: pass
      - kind: e2e
        ref: "artifacts/after/p260-01-button-2026111814-first-view-components-actions-button-responsive-variations-json"
        status: pass
    human_judgment: false
  - id: D2
    description: "Icon Button and Link are separate focused production stories with accessible names, states, local destinations, and native variation anchors."
    requirement: CAT-02
    verification:
      - kind: unit
        ref: "examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs — exact renderer and variation contracts"
        status: pass
      - kind: e2e
        ref: "artifacts/after/p260-01-actions-2026111822-final-source-components-actions-icon-button-responsive-variations-json"
        status: pass
      - kind: e2e
        ref: "artifacts/after/p260-01-link-2026111823-final-components-actions-link-responsive-variations-json"
        status: pass
    human_judgment: false
  - id: D3
    description: "Components navigation labels Actions, Display, Forms, Data, Page, and Overlays, with Button, Icon Button, and Link listed under Actions."
    requirement: CAT-02
    verification:
      - kind: unit
        ref: "examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs — native index metadata assertions"
        status: pass
    human_judgment: false

# Metrics
duration: 332min
completed: 2026-11-17
status: complete
---

# Phase 260 Plan 01 Summary

**Button, Icon Button, and Link now have separate PhoenixStorybook stories with linkable variations and responsive browser evidence.**

## Performance

- **Duration:** 5h 32m
- **Started:** 2026-11-17T16:48:51-05:00
- **Completed:** 2026-11-17T22:20:43-05:00
- **Tasks:** 2
- **Source files changed:** 10
- **Accepted responsive evidence files:** 24

## Accomplishments

- Added focused native Button, Icon Button, and Link stories that render the existing production components. Each meaningful variation has its own description, note, stable Storybook anchor, and deterministic fixture.
- Added Components and Actions navigation. Components names the six planned areas; Actions exposes Button, Icon Button, and Link.
- Kept provenance and operational limits in PhoenixStorybook documentation outside `.threadline-ui`. Link examples use local fragments and do not claim mounted navigation.
- Added source-bound browser coverage at 320, 375, and 1280px in both Storybook shell modes. Captures start at the top of the page; browser assertions verify generated component IDs and native variation deep links.

## Task Commits

Task 1, **Prove the native Button story through navigation, ownership, and browser evidence**, was committed across these checkpoints:

- `9a9642fe` Add focused Button Storybook story
- `3e6d6e90` Read Storybook source digests by literal path
- `4d1041e1` Allow IDs on Storybook button previews
- `29e80124` Assert PhoenixStorybook generated Button IDs
- `3a4ec697` Capture component stories from the first viewport

Task 2, **Add focused Icon Button and Link stories with Components navigation**, was committed across these checkpoints:

- `a548084c` Add focused Icon Button and Link stories
- `5f11b1e8` Resolve native Storybook Link name collision
- `4f8be35c` Tighten Link and primitive Storybook assertions
- `3a530bf5` Make the Link story source inspectable
- `7faac759` Keep Link story documentation concise

## Verification Receipts

- `mix verify.format` — passed.
- `git diff --check` — passed.
- `mix test test/threadline_phoenix_web/storybook_stories_test.exs test/threadline_phoenix_web/storybook_route_test.exs` — 25 tests passed on the isolated example database.
- The focused Button browser case passed with its nine variation anchors at all three widths and both shell modes. Its receipt is `p260-01-button-2026111814-first-view-components-actions-button-responsive-variations-json`.
- The focused Icon Button and Link browser cases and the retained primitive-gallery regression passed. Icon Button's final route capture is `p260-01-actions-2026111822-final-source-components-actions-icon-button-responsive-variations-json`; Link's final source capture is `p260-01-link-2026111823-final-components-actions-link-responsive-variations-json`.
- The browser runner's 41 Node support tests passed in each completed focused batch. No full root suite was run.
- `./node_modules/.bin/tsx --test support/operator-route-evidence.test.ts` — 17 tests passed; the route inventory, Coverage story evidence limits, fixture mappings and proof-owner crosswalk remain valid.

## Deviations from Plan

- PhoenixStorybook overwrites variation `attributes.id` with its own stable component ID. The production Button and Icon Button attribute allowlists initially dropped that ID, so `id` was added to their pass-through lists and the browser proof now checks the actual generated IDs.
- PhoenixStorybook 1.2.0 imports `Phoenix.Component.link/1` while rendering a component named `link/1`. A small compiled Storybook adapter now delegates directly to `UI.Actions.link/1`; the production link component and public API are unchanged. Keeping the adapter in the compiled example app also keeps the Source view resolvable.
- The responsive proof resets the Storybook scroller before each screenshot so captures show the first view after checking a variation deep link. The retained primitive-gallery regression is scoped to its actual duplicate buttons and status regions.

**Total deviations:** 3 bounded adjustments. No dependency or lockfile changes.

## Issues Encountered and Resolved

- The first Playwright attempt hit `EPERM` when the runner tried to create a lock in the shared browser cache. Verification reused the already installed Chromium through a local test-only launcher shim; no shared cache files were written.
- Focused assertions exposed test assumptions about variation-block selection, dotted source-path lookup, generated component IDs, duplicate primitive-gallery content, and the long-reference fixture's trailing hyphen. Those assertions were corrected and the final source-bound runs passed.

## Next Phase Readiness

Plan 260-01 is complete. Continue with Plan 260-02, which introduces the individual Display Badge and Alert stories, then proceed through the remaining Phase 260 plans in their reviewed sequence. This closes only the action-component slice; the broader catalog and Phase 261 hierarchy reconciliation remain active.

---
*Phase: 260-browse-individual-components-and-meaningful-variations*
*Plan: 01*
*Completed: 2026-11-17*
