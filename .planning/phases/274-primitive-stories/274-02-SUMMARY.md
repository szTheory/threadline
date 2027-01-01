---
phase: 274-primitive-stories
plan: 02
subsystem: ui
tags: [phoenix-storybook, liveview, exunit, operator-surface]
requires:
  - phase: 274-primitive-stories
    provides: registration path and states test from 274-01
  - phase: 273-storybook-coverage-gate
    provides: coverage test and pending-line manifest that these stories clear
provides:
  - "Storybook stories for the bare input, unavailable view, surface header and page shell"
  - "State rows that fail when a new input type or unsupported descriptor key has no variation"
  - "Preview frames that keep the shell layout inside a Storybook variation"
affects: [274-03, storybook-coverage]
actuals:
  tokens: 57400
  basis: touched
  tasks: 2
  commits: 4
commits: 4
plan_head_before: 6616f6f7eb06a1a8f825c4c7ee8828948a6008c4
plan_head_after: 03e2ca1f0556ce9f681e4e2f34187fb99ae2d9f1
tech-stack:
  added: []
  patterns:
    - "Shell-framed previews use psb- wrapper classes in storybook.css; operator CSS is not changed for preview layout"
key-files:
  created:
    - examples/threadline_phoenix/storybook/components/forms/input_control.story.exs
    - examples/threadline_phoenix/storybook/components/page/unsupported_view.story.exs
    - examples/threadline_phoenix/storybook/components/page/surface_header.story.exs
    - examples/threadline_phoenix/storybook/components/page/shell.story.exs
  modified:
    - examples/threadline_phoenix/test/threadline_phoenix_web/storybook_primitive_states_test.exs
    - examples/threadline_phoenix/test/support/storybook_coverage_manifest.ex
    - examples/threadline_phoenix/e2e/support/operator-journey-inventory.json
    - examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts
    - examples/threadline_phoenix/priv/static/assets/css/storybook.css
    - examples/threadline_phoenix/storybook/components/forms/_.index.exs
    - examples/threadline_phoenix/storybook/components/page/_.index.exs
    - examples/threadline_phoenix/storybook/components/guides/forms.story.exs
    - examples/threadline_phoenix/storybook/components/guides/actions_display_page.story.exs
key-decisions:
  - "Header and shell previews keep the shell's two-column frame at 768px and wider, and run to both screen edges below 360px so the header gets its real phone width."
  - "Shell theme_mode \"fixed\" is not shown; the reason is written beside the state rows (D-06)."
  - "The export-access message is rendered from the library descriptor as it is; its wording is logged as a deferred item."
requirements-completed: [CAT-02]
coverage:
  - id: D1
    description: "Bare input story shows each input type, checked and unchecked, disabled and invalid, each with an accessible name"
    requirement: CAT-02
    verification:
      - kind: unit
        ref: "examples/threadline_phoenix/test/threadline_phoenix_web/storybook_primitive_states_test.exs"
        status: pass
      - kind: e2e
        ref: "mix verify.example_browser -g components/forms/input_control"
        status: pass
    human_judgment: false
  - id: D2
    description: "Unavailable view story shows every unsupported descriptor, export access with and without exact filters, and the default with no command"
    requirement: CAT-02
    verification:
      - kind: unit
        ref: "examples/threadline_phoenix/test/threadline_phoenix_web/storybook_primitive_states_test.exs"
        status: pass
      - kind: e2e
        ref: "mix verify.example_browser -g components/page/unsupported_view"
        status: pass
    human_judgment: false
  - id: D3
    description: "Surface header story shows each coverage result, each permission shape of the navigation and the display choices"
    requirement: CAT-02
    verification:
      - kind: unit
        ref: "examples/threadline_phoenix/test/threadline_phoenix_web/storybook_primitive_states_test.exs"
        status: pass
      - kind: e2e
        ref: "mix verify.example_browser -g components/page/surface_header"
        status: pass
    human_judgment: false
  - id: D4
    description: "Page shell story shows the frame with and without navigation, read-only support access and local time, and fits a phone"
    requirement: CAT-02
    verification:
      - kind: unit
        ref: "examples/threadline_phoenix/test/threadline_phoenix_web/storybook_primitive_states_test.exs"
        status: pass
      - kind: e2e
        ref: "mix verify.example_browser -g components/page/shell"
        status: pass
    human_judgment: false
duration: 12min
completed: 2026-12-31
status: complete
---

# Phase 274 Plan 02: Page chrome and bare input stories Summary

**The bare input, unavailable view, surface header and page shell now have Storybook pages, so no component is pending for phase 274.**

## Performance

- **Duration:** about 12 min
- **Started:** 2026-12-31T22:48:35Z
- **Tasks:** 2
- **Files changed:** 13 (4 created)

## Accomplishments

- Bare input story with every input type, both checkbox values, disabled and invalid.
- Unavailable view story built from the real `Unsupported` descriptors.
- Surface header story with 17 states: coverage results, navigation shapes and display choices.
- Page shell story with and without navigation, read-only support access and local time.
- The pending lines left for phase 274 are the 8 variant lines of 274-03.

## Task Commits

1. **Task 1: Bare input and unavailable view** - `5290359db` (test, RED), `c9a1bd49f` (feat, GREEN)
2. **Task 2: Surface header and page shell** - `c8afc4aa8` (test, RED), `03e2ca1f0` (feat, GREEN)

RED was seen failing before each GREEN: Task 1 23 tests and 7 failures, Task 2 30 tests and 7 failures. `check tdd-red-evidence` does not read ExUnit output, so the evidence is recorded here.

## Verification

- States, coverage and stories tests: 118 tests, 0 failures. No `pending(274` line names a component.
- Example app suite: 267 tests, 0 failures.
- Browser lane, only through `mix verify.example_browser`: Task 1 filter 14 passed; Task 2 filter 11 passed. The representative forms guide story also passed with its link count of 9.
- Root contract tests (formatter topology, browser journey evidence, Storybook boundary, operator evidence, copy): 38 tests, 0 failures.
- `mix format --check-formatted` passes in the root and the example app. `mix credo --strict` passes in the root; the example app has no Credo task.
- Root `lib/` is unchanged. No screenshot baseline changed. No package added.
- Captures of the header and shell pages were read at 1280px and 390px in light and dark, and measured at 320px: no horizontal overflow or clipping. Captures of the input and unavailable view pages were read at 1280px, 390px and 320px.
- Header and shell previews set `static_preview`, so their links and display form are inert, and the stories make no `Repo` call (T-274-03). The export filters shown are fictional (T-274-04).

## Deviations from Plan

None - plan executed as written.

### Notes

- `priv/static/assets/css/storybook.css` is not in `files_modified`. Task 2 asks for it when the preview layout is wrong, and it was: variation boxes stretched up to 1348px beside their code samples, and the header was narrower than on a real 320px phone. The rules are scoped to `psb-shell-frame` and `psb-shell-screen`.

## Issues Encountered

- Two observations are logged in `deferred-items.md`: wording in the export-access message, and the empty navigation column when the shell has no `base_path`.

## Known Stubs

None.

## Next Phase Readiness

274-03 has the 8 variant lines left. CAT-02 also covers 274-03, so the requirement is not complete until that plan is.

## Self-Check: PASSED

The four new story files exist, all four commits are ancestors of HEAD, and the coverage block classifies with no errors (4 of 4 auto-covered).
