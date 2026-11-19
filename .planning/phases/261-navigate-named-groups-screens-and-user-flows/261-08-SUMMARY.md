---
phase: 261-navigate-named-groups-screens-and-user-flows
plan: "08"
subsystem: ui
tags: [PhoenixStorybook, Phoenix, HEEx, ExUnit, Playwright]
requires:
  - phase: 261-07
    provides: Independently addressable Retention screen states and the established native Screens hierarchy
provides:
  - Focused Coverage tracked-ready screen under Screens
  - Acme #4521 transaction excerpt under Screens and a docs-only User Flows overview
  - Native Screens and User Flows folder indexes linked through the canonical operator journey inventory
affects: [261-09, Storybook catalog, operator-journey-inventory]
actuals:
  tokens: 8086
  tasks: 3
  commits: 4
tech-stack:
  added: []
  patterns:
    - Native folder indexes express Screens and User Flows hierarchy
    - Storybook docs carry source, fixture and proof context outside the Threadline preview wrapper
key-files:
  created:
    - examples/threadline_phoenix/storybook/screens/_.index.exs
    - examples/threadline_phoenix/storybook/user_flows/_.index.exs
    - examples/threadline_phoenix/storybook/user_flows/acme_4521_investigation.story.exs
  modified:
    - examples/threadline_phoenix/storybook/screens/coverage/tracked_ready.story.exs
    - examples/threadline_phoenix/storybook/screens/transactions/acme_4521_excerpt.story.exs
    - examples/threadline_phoenix/e2e/support/operator-journey-inventory.json
    - examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts
    - examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs
key-decisions:
  - Keep Home, Timeline, History drawer and Row history as mounted owners; the static flow describes them without simulating screens or interactions.
  - Link the represented transaction excerpt with its actual Storybook route and use the existing inventory for all scenario, fixture and proof relationships.
patterns-established:
  - The active User Flows folder is open in PhoenixStorybook navigation so its current story is directly visible.
  - A cheap ExUnit source contract checks the docs-only browser expectation map and folder visibility before Playwright runs.
requirements-completed: [CAT-01, CAT-03, TRACE-01, LIVE-01, VERIFY-01]
coverage:
  - id: D1
    description: Coverage readiness is a focused Screen story with the original fixture and promptly visible tracked-ready verdict.
    requirement: CAT-03
    verification:
      - kind: unit
        ref: examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs#Phase261 Coverage tracked-ready screen keeps notes native and the preview product-only
        status: pass
      - kind: automated_ui
        ref: .planning/phases/261-navigate-named-groups-screens-and-user-flows/artifacts/after/p261-08-20261119-r6-phase261-phase261-catalog-screens-coverage-tracked-ready-responsive-json
        status: pass
    human_judgment: false
  - id: D2
    description: The Acme #4521 transaction composition is separately discoverable as a truthful Screen excerpt.
    requirement: CAT-03
    verification:
      - kind: unit
        ref: examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs#Phase261 Acme #4521 transaction excerpt preserves its seeded fixture and shared renderers
        status: pass
      - kind: automated_ui
        ref: .planning/phases/261-navigate-named-groups-screens-and-user-flows/artifacts/after/p261-08-20261119-r6-phase261-phase261-catalog-screens-transactions-acme-4521-excerpt-responsive-json
        status: pass
    human_judgment: false
  - id: D3
    description: The Acme #4521 Support Investigation overview documents the canonical order, actor, fixtures, proof owners and mounted-only steps without simulated behavior.
    requirement: TRACE-01
    verification:
      - kind: unit
        ref: examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs#Phase261 Acme investigation flow documents canonical owners without simulating mounted behavior
        status: pass
      - kind: automated_ui
        ref: .planning/phases/261-navigate-named-groups-screens-and-user-flows/artifacts/after/p261-08-20261119-r6-phase261-phase261-catalog-user-flows-acme-4521-investigation-responsive-json
        status: pass
    human_judgment: false
duration: 58min
completed: 2026-11-19
status: complete
---

# Phase 261 Plan 08: Coverage and Acme Flow Summary

**Coverage and the Acme #4521 journey are now distinct, source-linked Screens and User Flows entries in PhoenixStorybook.**

## Performance

- **Duration:** 58 minutes
- **Started:** 2026-11-19T04:34:36Z
- **Completed:** 2026-11-19T05:32:38Z
- **Tasks:** 3
- **Files changed:** 32, including the final screenshots and responsive/source-identity receipts

## Accomplishments

- Moved the tracked-ready Coverage story to Screens and kept the existing fixture, shared production verdict renderer, expected `schema_migrations` gap and mounted-route limitations.
- Moved Acme #4521 to a focused Transaction excerpt story and added a docs-only User Flow page for the ordered Home → Timeline → Transaction → History drawer → Row history journey.
- Added native Screens and User Flows indexes; the User Flows folder opens by default so the active story remains visible.
- Updated the canonical inventory and existing test owners. The flow distinguishes the Acme investigator from event actor `closer@acme.example.com`, records the stable correlation, and separates database proofs from mounted-browser proofs.

## Task Commits

1. **Task 1: Discover Coverage tracked-ready screen** - `e9f67f86`
2. **Task 2: Discover Acme transaction excerpt** - `7153b5b6`
3. **Task 3: Publish Acme investigation flow** - `b8346daf`

**Responsive evidence:** `70521c07` records the three final stories on the committed source revision.

**Durable efficiency instruction:** `67f3c777` records the maintainer’s preflight and root-cause retry direction in `AGENTS.md`.

## Verification

- Example Storybook and route ExUnit owners: 45 tests passed on isolated partition `261191652`, using PostgreSQL `127.0.0.1:5433`.
- The focused Acme flow contract passed on partition `261191659` (1 selected; 40 excluded). It checks the native docs owner map and that User Flows opens by default.
- `mix verify.format`, `git diff --check`, JSON parsing and `support/operator-route-evidence.test.ts` all passed; the Node owner reported 17/17.
- Final `mix verify.example_browser` run `p261-08-20261119-r6` passed all 3 selected desktop-Chromium cases with retries disabled. It checked 320, 375 and 1280 CSS pixels in both Storybook shell modes. The 24 receipts are under `artifacts/after/` and their serving identities report committed revision `b8346daf` with no dirty source paths.
- Environment used Elixir 1.17.3 / OTP 27 and PostgreSQL 16.14. All test and browser databases used port 5433; the app used port 4231. Ports 5432 and 4100 were left untouched.

## Deviations from Plan

### Auto-fixed acceptance gaps

1. **Native folder visibility:** The first browser pass showed the new User Flows link was present but hidden because the folder was collapsed. Set the native folder index to open by default; the focused flow browser case then advanced to its documentation checks.
2. **Docs-only browser owner mapping:** The existing Playwright documentation contract requires a purpose, provenance and limitation entry for each page story. Added the User Flow entry and a cheap ExUnit source assertion for the mapping so this mismatch is caught before the browser suite.
3. **Required docs boundary marker:** Added the existing `Storybook documentation only.` source marker required by the browser owner.

The first default-sandbox Chromium launch failed before reaching the app with macOS Mach-port permission denied. After identifying the process boundary, the bounded browser run used the approved elevated launch and completed. Subsequent browser attempts were narrowed to the affected flow until the final committed-source run.

**Total deviations:** 3 auto-fixed acceptance gaps. **Impact:** no product API, mounted behavior, database logic or dependency changes.

## Issues Encountered

The final browser pass passed all three stories. The runner printed the existing Hex session-expired warning and an existing medium Plug advisory; dependencies were unchanged and no credentials or network fetch were needed for this work.

## User Setup Required

None.

## Next Phase Readiness

Plan 09 remains. It reconciles the six-root catalog, all story/inventory owners and final source-bound acceptance. Phase verification and review remain after that plan; no milestone closeout or publication is part of this work.

---
*Phase: 261-navigate-named-groups-screens-and-user-flows*
*Completed: 2026-11-19*
