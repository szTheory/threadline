---
phase: 273-consistent-rules-and-a-test-for-missing-stories
plan: 01
subsystem: testing
tags: [playwright, phoenix-storybook, responsive, theming]

requires:
  - phase: 272-coverage-gaps-lead-to-their-fix
    provides: the Coverage screen stories the check walks
provides:
  - "operator-storybook-render.spec.ts: every story on disk, at 390px, in light and dark, with each state pressed"
  - "Storybook chrome that wraps code samples and long story names on a phone"
affects: [273-05, 273-06, 273-07, 273-09, 274, 275, 276]

actuals:
  tokens: 43000
  basis: touched
  tasks: 3
  commits: 4
commits: 4
plan_head_before: dc857fd7f16f20d7212518b7200d40b3e0dfdd6a
plan_head_after: e2212c050081bbfa57829b4f6dcca4661979ff0d

tech-stack:
  added: []
  patterns:
    - "Story checks read the storybook directory, so a new story needs no registration"

key-files:
  created:
    - examples/threadline_phoenix/e2e/tests/operator-storybook-render.spec.ts
  modified:
    - examples/threadline_phoenix/e2e/playwright.config.ts
    - examples/threadline_phoenix/priv/static/assets/css/storybook.css
    - test/fixtures/operator_surface/route-inventory.json
    - test/fixtures/operator_surface/source-surface-checklist.json

key-decisions:
  - "Measure the Storybook content pane, header and each preview root, because the document alone never reports an over-wide story"
  - "Keep the spec off the desktop project with testIgnore rather than skips, so CI's skipped-test evidence rule is unaffected"
  - "No overflow allowlist and no pinned-theme exception list: nothing needed either"

patterns-established:
  - "A walker ships with a self-check that proves each of its probes can fail"

requirements-completed: [CAT-05]

coverage:
  - id: D1
    description: "One check opens every story at 390px in both themes, presses each state button, and fails on a render error, console error, sideways overflow or pinned preview theme"
    requirement: "CAT-05"
    verification:
      - kind: automated_ui
        ref: "DB_PORT=5433 mix verify.example_browser operator-storybook-render.spec.ts --project=mobile-chromium (148 passed)"
        status: pass
    human_judgment: false
  - id: D2
    description: "Every story fits a phone; code samples, the story title and the phone breadcrumb wrap"
    requirement: "CAT-05"
    verification:
      - kind: automated_ui
        ref: "DB_PORT=5433 mix verify.example_browser operator-storybook-render.spec.ts --project=mobile-chromium"
        status: pass
      - kind: e2e
        ref: "DB_PORT=5433 mix verify.example_browser operator-storybook.spec.ts (441 passed, 3 skipped)"
        status: pass
    human_judgment: false
  - id: D3
    description: "The spec runs on the mobile project only and its tests are owned in the operator inventory"
    requirement: "CAT-05"
    verification:
      - kind: integration
        ref: "test/threadline/operator_surface/operator_evidence_contract_test.exs, browser_full_projects_contract_test.exs, browser_journey_evidence_contract_test.exs, ci_workflow_parity_contract_test.exs"
        status: pass
    human_judgment: false

duration: 56min
completed: 2026-12-31
status: complete
---

# Phase 273 Plan 01: Story render check Summary

**All 144 stories now open at 390px in light and dark under one check that reads them from disk; the only failures were Storybook's own chrome, and no Admin CSS or markup changed.**

## Performance

- **Duration:** about 56 min, mostly browser runs
- **Started:** 2026-12-31T05:45Z (approximate)
- **Completed:** 2026-12-31T06:41Z
- **Tasks:** 3 of 3
- **Files modified:** 5

## Task 1 spike: what failed

First full run of the set: 14 of 144 stories failed. No story had a render error, a console error or an over-wide preview. Both causes, and the third found later, were Storybook chrome, fixable in the app's `storybook.css`.

| Cause | Stories |
|---|---|
| Code samples did not break long tokens. PhoenixStorybook's `break-normal` utility is in a later CSS layer, so the app's existing `overflow-wrap: anywhere` never applied. | 13: `components/data/data_table`, `display/avatar`, `display/card`, `display/full_value`, `display/ref`, `display/stack`, `forms/input`, `overlays/modal`, `overlays/row_history_drawer`, `page/active_filters`, `page/detail_header`, `page/page_header`, `page/toolbar` |
| A long story name stayed on one line in the page title. | 1: `screens/coverage/long_names` |
| The same name ran off the fixed phone breadcrumb. Missed by the first version of the check. | 1: `screens/coverage/long_names` |

## Wall time of the new spec

| Run | Tests | Playwright time | Whole lane, with app boot |
|---|---|---|---|
| Task 1 spike | 146 | 1.2 min | 85 s |
| Final | 148 | 1.1 min | 82 s |

The mobile leg gains a little over one minute on this machine, under the 4-minute limit. No test or job timeout was raised. The load average was 4 to 11 during the runs; nothing timed out, so nothing was rerun for load.

## Production CSS and markup changes

None. No file under `lib/threadline/operator_surface` changed, so there is no CHANGELOG line and no byte-lock update.

## Task Commits

1. **Task 1: walk every story** - `adaf2b480` (test)
2. **Task 2: make every story fit** - `38f82e7fa` (fix)
3. **Task 3: theme assertion and inventory** - `a616d0620` (test)
4. **Header measurement and breadcrumb** - `e2212c050` (fix)

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 2 - Missing check] The document overflow check could not fail for story content**
- **Found during:** Task 1
- **Issue:** `#psb-live-container` sets `overflow-x: hidden`, so a 900px element inside a preview never widened the document. The self-check went red on it.
- **Fix:** The check also measures that pane, and reports a preview root cut off by an ancestor that hides overflow.
- **Committed in:** `adaf2b480`

**2. [Rule 1 - Bug] Storybook's header overflowed and the check passed it**
- **Found during:** a look at 390px captures of the Task 2 fixes
- **Issue:** The header is fixed, so its overflow widened neither the document nor the pane.
- **Fix:** The check measures the header (red on `long_names`), and the breadcrumb wraps.
- **Committed in:** `e2212c050`

### Interpretations

- "No `phx-error` class" applies to the real LiveView root only. The reconnect banner story draws that class on a sample wrapper on purpose.
- The check also asserts that the served path equals the story path, because some `/dev/storybook` paths are redirects.
- The theme assertion passed on its first run: every preview already followed the Storybook theme, so no story changed. It is proved able to fail by the self-check.
- D-14's "Evidence" and "proof history" text assertion is left to plan 05, which adds it.

**Total deviations:** 2 auto-fixed (one missing check, one bug). Both are inside the walker and Storybook chrome.

## Limits of the check

- **Only measured with Chromium on macOS.** CI runs Linux, where fonts are wider and have caused a wrap before (`test/fixtures/style/README.md`). A story could overflow there that did not here.
- **Content hidden by a container inside a preview is not checked** (`.tl-section` and `.tl-change-list` hide overflow). A one-off probe of all 144 stories found only text inputs scrolling long values.

## Not run

`mix ci.all` was not run; the plan does not ask for it.

## Known Stubs

None.

## Next Plan Readiness

Ready for 273-02. Later plans that change stories run this check as is.

## Self-Check: PASSED

The three checked files and four task commits are present, and the coverage block classifies with no errors.
