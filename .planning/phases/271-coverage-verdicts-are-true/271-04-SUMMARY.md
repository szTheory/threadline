---
phase: 271-coverage-verdicts-are-true
plan: "04"
subsystem: operator-surface
tags: [elixir, phoenix-liveview, phoenix-storybook, playwright, coverage, docs, css]

requires:
  - phase: 271-coverage-verdicts-are-true
    provides: Coverage verdicts, header result and permission gating (plans 01 to 03)
provides:
  - Storybook, example-app tests and browser specs for the needs-a-fix state and the glossary words
  - Guides and CHANGELOG with the required upgrade actions
  - Fixes for five defects the gate and screen review found
affects: []

actuals:
  tokens: 120000
  basis: touched
  tasks: 3
  commits: 9

commits: 9
plan_head_before: c0ef4f72bd47c93205b7f578d709a539ad2ac56e
plan_head_after: 8410b90ec77f2beebccf154c1f997edf568e2a7c

tech-stack:
  added: []
  patterns:
    - "A state story builds its snapshot through Verdict.build with a real finding, never a hand-written struct"
    - "An in-app link is a patch link; never href beside phx-click JS.patch"

key-files:
  created: []
  modified:
    - examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/fixtures.ex
    - examples/threadline_phoenix/storybook/sections/coverage_verdict.story.exs
    - examples/threadline_phoenix/storybook/sections/coverage_table.story.exs
    - examples/threadline_phoenix/storybook/components/display/badge.story.exs
    - examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs
    - examples/threadline_phoenix/test/threadline_phoenix_web/walkthrough_evidence_test.exs
    - examples/threadline_phoenix/e2e/tests/operator-coverage-readiness.spec.ts
    - examples/threadline_phoenix/e2e/tests/operator-features.spec.ts
    - examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts
    - examples/threadline_phoenix/e2e/tests/operator-accessibility.spec.ts
    - examples/threadline_phoenix/e2e/tests/operator-motion.spec.ts
    - examples/threadline_phoenix/e2e/tests/operator-responsive-mobile-first.spec.ts
    - examples/threadline_phoenix/e2e/tests/operator-screenshot-regression.spec.ts
    - guides/operator-surface.md
    - guides/production-checklist.md
    - guides/domain-reference.md
    - CHANGELOG.md
    - lib/mix/tasks/threadline.verify_coverage.ex
    - lib/mix/tasks/threadline.policy.show.ex
    - lib/threadline/operator_surface/live/transaction_live.ex
    - lib/threadline/operator_surface/style/03_page_home.css
    - lib/threadline/operator_surface/style/06b_layout_tables.css
    - lib/threadline/operator_surface/style/09_responsive.css
    - test/threadline/operator_surface/transaction_live_test.exs
    - test/threadline/operator_surface/style_byte_lock_test.exs
    - test/fixtures/style/operator_surface.css
    - test/fixtures/style/README.md
    - test/fixtures/operator_surface/route-inventory.json
    - test/fixtures/operator_surface/source-surface-checklist.json

key-decisions:
  - "A row that needs a fix carries the same danger stripe as a row that is not covered"
  - "Below 360px the header narrows the brand lockup to 104px so the approved result text stays on the brand row"
  - "Row history on a transaction is a patch link, so it no longer also reloads the page"
  - "Screen captures use the managed browser runner, because impeccable shot cannot sign in or switch themes"

requirements-completed: [COV-01, COV-02, COV-03, COV-04, COV-07, COV-08]

coverage:
  - id: D1
    description: "Storybook shows Ready, not covered, needs a fix and no tables, and the table story shows a needs-a-fix row built from a disabled-trigger finding"
    requirement: "COV-07"
    verification:
      - kind: unit
        ref: "examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs#Coverage readiness shows the needs-a-fix and empty states"
        status: pass
      - kind: e2e
        ref: "DB_PORT=5433 mix ci.all (operator-storybook.spec.ts)"
        status: pass
    human_judgment: false
  - id: D2
    description: "A disabled capture trigger reads Needs a fix, with the danger stripe, on the Coverage page and in the header"
    requirement: "COV-01"
    verification:
      - kind: e2e
        ref: "examples/threadline_phoenix/e2e/tests/operator-coverage-readiness.spec.ts#a disabled capture trigger reads Needs a fix on the page and the header"
        status: pass
    human_judgment: false
  - id: D3
    description: "A 63-byte schema name at 390px keeps the header result visible with no page scroll"
    requirement: "COV-07"
    verification:
      - kind: e2e
        ref: "examples/threadline_phoenix/e2e/tests/operator-coverage-readiness.spec.ts#a long schema name keeps the header result visible at 390px"
        status: pass
    human_judgment: false
  - id: D4
    description: "At 320px the header result shares the brand row and the first Timeline row stays in view"
    requirement: "COV-07"
    verification:
      - kind: e2e
        ref: "examples/threadline_phoenix/e2e/tests/operator-timeline-investigation-flow.spec.ts#phone-320 keeps filter-scan-open-export workflow reachable without overflow"
        status: pass
    human_judgment: false
  - id: D5
    description: "Row history opens from a transaction in place, and Close then returns to the transaction"
    verification:
      - kind: integration
        ref: "test/threadline/operator_surface/transaction_live_test.exs#renders a row-history link only for the single-key change (READ-04)"
        status: pass
      - kind: e2e
        ref: "examples/threadline_phoenix/e2e/tests/operator-earned-flows.spec.ts#Phase251 retained-context recovery"
        status: pass
    human_judgment: false
  - id: D6
    description: "Guides and CHANGELOG describe the four states, the header result, the verify_coverage statuses and the required upgrade actions"
    requirement: "COV-04"
    verification:
      - kind: unit
        ref: "DB_PORT=5433 mix test test/threadline/changelog_contract_test.exs test/threadline/health_findings_doc_contract_test.exs test/threadline/operator_surface/coverage_doc_contract_test.exs"
        status: pass
      - kind: other
        ref: "agent review of the guide claims against verify_coverage, health.coverage, verdict, coverage_schemas and trigger_findings source"
        status: pass
    human_judgment: false

duration: 160min
completed: 2026-12-29
status: complete
---

# Phase 271 Plan 04: Storybook, Guides and Full Gate Summary

**Storybook, browser specs, guides and CHANGELOG now show the four coverage states, and `mix ci.all` passes after five defects found by the gate and screen review were fixed.**

## Accomplishments

- Added a needs-a-fix story and table row, and moved the specs to Covered, Needs a fix, Not covered and Expected gaps.
- Rewrote the coverage parts of three guides and added the CHANGELOG entry with the required actions first.
- Fixed two Dialyzer warnings, a wrapped header at 320px, a sideways scroll with long schema names, a missing row stripe and a Row history link that also reloaded the page.

## Task Commits

1. **Task 1: Storybook, example tests, browser specs** - `1f87198a9`
2. **Task 2: Guides and CHANGELOG** - `c05b4a358`, `10ed8cfbf`
3. **Task 3: fixes from the gate and screen review** - `23ce4a579`, `1ff031baa`, `adc43b63a`, `9a7c1be46`, `d2a71f7f3`, `8410b90ec`

## Verification

Database: an ephemeral PostgreSQL 16 on port 5433, removed afterwards.

- `DB_PORT=5433 mix ci.all` at `d2a71f7f3`: exit 0. Root suite 3571 tests and 32 properties, 0 failures; example app 198, 0 failures; Dialyzer 0 errors; CI browser lane 827 passed, 69 skipped.
- `DB_PORT=5433 mix verify.example_browser` at `d2a71f7f3`: 826 passed, 74 skipped, 10 failed.
  - 8 are image comparisons in `operator-screenshot-regression.spec.ts`, the set already failing on this machine.
  - 1 was the reduced-motion Row history test, which this plan had made intermittent. Fixed in `8410b90ec`, then 20 of 20 repeats and 92 of 92 tests in the three edited specs passed.
  - 1 is an intermittent Storybook clipboard test (`deferred-items.md`).
- The only commit after those two runs is `8410b90ec`, which adds waits to four specs. Neither full run was repeated for it.

## Screen review

Captured Ready, Needs a fix, Couldn't check, No tables found and a 63-byte schema name at 1440x900 and 390x844 in both themes, plus both coverage stories. None scrolled sideways, and every header result was visible. Themes were forced by setting the theme attribute. The captures were not committed. The stripe and 320px fixes came after the captures and are covered by browser tests only.

Start the example app (`cd examples/threadline_phoenix && mix phx.server`), then open:

- http://localhost:4740/dev/storybook/sections/coverage_verdict
- http://localhost:4740/dev/storybook/sections/coverage_verdict?variation_id=needs_fix
- http://localhost:4740/dev/storybook/sections/coverage_verdict?variation_id=empty
- http://localhost:4740/dev/storybook/sections/coverage_table
- http://localhost:4740/dev/storybook/components/display/badge

## Changed operator strings

- Table status and counts: Covered, Needs a fix, Not covered, Expected gaps
- Status: Ready, Not ready, Couldn't check; empty heading: No tables found
- Header: `{schema}: Ready`, `{schema}: Not ready (N tables)`, `{schema}: Couldn't check`, `{schema}: No tables found`, `Coverage not inspected`

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] A long schema name made the Coverage page scroll sideways**
- **Found during:** Task 1 browser run (6px at 390px)
- **Fix:** `.tl-page__meta` wraps long words
- **Committed in:** `23ce4a579`

**2. [Rule 1 - Bug] Needs-a-fix rows had no stripe**
- **Found during:** screen review; plan 02 added the row class without a style
- **Fix:** added it to the danger-stripe rule and pinned it in the browser test
- **Committed in:** `1ff031baa`

**3. [Rule 1 - Bug] Two Dialyzer warnings from plans 01 and 02**
- **Fix:** `print_contradictions/2` uses `Enum.each`; `policy.show` discards the validated name explicitly
- **Committed in:** `adc43b63a`

**4. [Rule 3 - Blocking] Row history also reloaded the page**
- **Found during:** Task 3 gate (`Phase251 retained-context recovery`, failed every run)
- **Issue:** the link had `href` and `phx-click={JS.patch(...)}`, so the browser loaded the page as well as patching, and a Close click during that load did nothing. The link dates from v1.46. With the findings queries removed as an experiment, the test still failed 2 of 3 runs; with them it failed every run.
- **Fix:** a `patch` link with `JS.push_focus()`; 6 of 6 repeats then passed
- **Committed in:** `9a7c1be46`

**5. [Rule 1 - Bug] The header wrapped at 320px**
- **Found during:** Task 3 gate (first Timeline row 3px visible instead of 24)
- **Issue:** "public: Not ready (8 tables)" is longer than the old "public: 8 not audited"
- **Fix:** below 360px the header uses 8px side padding and a 104px lockup (brand minimum 96px). The approved text is unchanged.
- **Committed in:** `d2a71f7f3`

**6. [Rule 1 - Bug] Specs clicked Row history before LiveView connected**
- **Issue:** a `patch` link clicked while the view is still joining is dropped, which the old `href` had hidden
- **Fix:** the specs wait for `phx-connected` after `page.goto`
- **Committed in:** `8410b90ec`

**7. [Rule 3 - Blocking] Stale example prod build**
- `mix verify.example` compiled against an older `phoenix_pubsub` in the gitignored `_build/prod`. `MIX_ENV=prod mix deps.compile` fixed it. No tracked file changed.

### Other differences

- Two browser tests were added (disabled trigger, 63-byte name).
- The two env-gated old-baseline collectors in `operator-storybook.spec.ts` were left as they were.
- `operator-route-states.spec.ts` needed no change for this plan's wording.

**Total deviations:** 7 auto-fixed (5 bugs, 2 blocking)
**Impact on plan:** no new route, permission or dependency. One link and one header rule changed outside the plan's file list.

## Issues Encountered

Each operator page load now also runs the trigger findings queries, as decided in D-10. Its cost was not measured. It was enough to turn a latent browser race from intermittent into consistent.

## Not verified

- No screenshot baseline was regenerated or updated, so the 8 failing image checks cannot say whether this phase changed those screens.
- The base commit was not run for comparison.
- The env-gated `Phase251 Coverage availability boundaries` test fails on copy that changed before this phase (`deferred-items.md`).
- GitHub CI was not run; nothing was pushed.

## Known Stubs

None.

## Next Phase Readiness

All four plans of phase 271 have summaries. Six open items are in `deferred-items.md`. Publishing to Hex stays with the maintainer.

## Self-Check: PASSED

The nine commits are on the branch, the listed stories and specs exist, and `uat.classify-coverage` accepted the coverage block (6 of 6 auto-covered).
