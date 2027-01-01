---
phase: 276-screen-stories
plan: 02
subsystem: ui
tags: [phoenix-storybook, phoenix-liveview, operator-surface, scope, exunit]
requires:
  - phase: 276-screen-stories
    provides: "276-01 corrected screen copy and states"
  - phase: 275-pattern-and-area-stories
    provides: "area states test and coverage manifest"
provides:
  - "storybook_screen_states_test.exs: a situation table with mounted proofs for Timeline, Transaction, Row history (both routes) and Actor activity"
  - "TransactionLive.page, ActorLive.page and RowHistoryLive.header, called by render/1 and by the story previews"
  - "35 new screen stories"
  - "A scoped row history read that finds nothing no longer says the record has no changes"
affects: [276-03, 276-04, storybook-coverage, operator-surface]
actuals:
  tokens: 412457
  basis: touched
  tasks: 2
  commits: 7
commits: 7
plan_head_before: acf84a3533d7615a315607ed41a10cd8fa3bd69c
plan_head_after: 24b8d47a890ce2a3c32ba4d960a73bdc2dce191d
tech-stack:
  added: []
  patterns:
    - "A screen story draws everything below the header bar with the same @doc false component the LiveView renders, with static_preview"
    - "Each screen state names its words, the library function behind them and the mounted test that asserts them"
key-files:
  created:
    - examples/threadline_phoenix/test/threadline_phoenix_web/storybook_screen_states_test.exs
    - examples/threadline_phoenix/test/support/storybook_screen_states.ex
    - examples/threadline_phoenix/test/support/storybook_render.ex
    - examples/threadline_phoenix/storybook/screens/row_history/
    - examples/threadline_phoenix/storybook/screens/actor_history/
    - examples/threadline_phoenix/storybook/screens/transactions/row_history/
  modified:
    - lib/threadline/operator_surface/live/transaction_live.ex
    - lib/threadline/operator_surface/live/actor_live.ex
    - lib/threadline/operator_surface/live/row_history_live.ex
    - lib/threadline/operator_surface/live/row_history_view.ex
    - lib/threadline/operator_surface/live/row_history_component.ex
    - lib/threadline/operator_surface/ui/page.ex
    - examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/investigation_preview.ex
    - examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/fixtures.ex
    - examples/threadline_phoenix/test/support/storybook_coverage_manifest.ex
    - CHANGELOG.md
key-decisions:
  - "A scoped read that finds nothing says what is available in the reader's scope, in the same words whether or not hidden rows exist."
  - "A kind answer may name a state of another screen, {:screen, screen, id}, when the same component draws it."
  - "The new page components are exempt in the coverage manifest because their screen stories draw them."
requirements-completed: []
coverage:
  - id: D1
    description: "A support-scoped reader who sees no change of a record is told what is available in their scope, not that none were recorded"
    requirement: CAT-04
    verification:
      - kind: integration
        ref: "test/threadline/operator_surface/live/row_history_live_test.exs"
        status: pass
    human_judgment: false
  - id: D2
    description: "Timeline stories show each situation in the matrix, drawn by the mounted page"
    requirement: CAT-04
    verification:
      - kind: integration
        ref: "examples/threadline_phoenix/test/threadline_phoenix_web/storybook_screen_states_test.exs"
        status: pass
      - kind: integration
        ref: "test/threadline/operator_surface/live/timeline_live_test.exs"
        status: pass
      - kind: e2e
        ref: "mix verify.example_browser operator-storybook-render.spec.ts operator-storybook.spec.ts"
        status: pass
    human_judgment: false
  - id: D3
    description: "Transaction stories show each situation in the matrix, drawn by TransactionLive.page"
    requirement: CAT-04
    verification:
      - kind: integration
        ref: "examples/threadline_phoenix/test/threadline_phoenix_web/storybook_screen_states_test.exs"
        status: pass
      - kind: integration
        ref: "test/threadline/operator_surface/transaction_live_test.exs"
        status: pass
      - kind: e2e
        ref: "mix verify.example_browser operator-storybook-render.spec.ts operator-storybook.spec.ts"
        status: pass
    human_judgment: false
  - id: D4
    description: "Row history stories, on its own page and over a Transaction"
    requirement: CAT-04
    verification:
      - kind: integration
        ref: "examples/threadline_phoenix/test/threadline_phoenix_web/storybook_screen_states_test.exs"
        status: pass
      - kind: integration
        ref: "test/threadline/operator_surface/live/row_history_live_test.exs"
        status: pass
      - kind: e2e
        ref: "mix verify.example_browser operator-storybook-render.spec.ts operator-storybook.spec.ts"
        status: pass
    human_judgment: false
  - id: D5
    description: "Actor activity stories show each situation in the matrix, drawn by ActorLive.page"
    requirement: CAT-04
    verification:
      - kind: integration
        ref: "examples/threadline_phoenix/test/threadline_phoenix_web/storybook_screen_states_test.exs"
        status: pass
      - kind: integration
        ref: "test/threadline/operator_surface/live/actor_live_test.exs"
        status: pass
      - kind: e2e
        ref: "mix verify.example_browser operator-storybook-render.spec.ts operator-storybook.spec.ts"
        status: pass
    human_judgment: false
  - id: D6
    description: "No pending entry is left in the coverage manifest"
    requirement: CAT-04
    verification:
      - kind: unit
        ref: "examples/threadline_phoenix/test/threadline_phoenix_web/storybook_coverage_test.exs"
        status: pass
    human_judgment: false
duration: 85min
completed: 2027-01-01
status: complete
---

# Phase 276 Plan 02: Investigation Screen Stories Summary

**Timeline, Transaction, Row history and Actor activity now have a Storybook story for each situation, drawn by the components the mounted pages use, and a scoped row history no longer claims a record has no changes.**

## Performance

- **Duration:** 85 minutes of working time
- **Tasks:** 2 of 2, plus the scoped-reader fix requested before them
- **Completed:** 2027-01-01

## Accomplishments

- Scoped row history says "No changes for this record are available in your current scope." (or "No changes up to the selected time are available in your current scope.") whether or not hidden rows exist.
- `storybook_screen_states_test.exs` fails when a screen state has no mounted assertion of its words, a story belongs to no state, a total has no matching rows, or the Acme #4521 stories disagree.
- 35 new stories: Timeline 5, Transaction 6, Row history under Transaction 2, Row history 13, Actor activity 9.
- The coverage manifest has no `pending` entry left.

## Task Commits

- Scoped-reader fix: `5e5e4dc64` (fix)
- Shared story test helpers: `56788c86d` (refactor)
- Task 1: `96e3196d7` (test, failing), `103cadccc` (feat)
- Task 2: `3640ca679` (test, failing), `24b8d47a8` (feat)
- Credo fix for Task 1 test code: `679902658` (style)

## Test Results

- Example app `DB_PORT=5433 mix test`: 342 tests, 0 failures.
- `DB_PORT=5433 mix test` over `test/threadline/operator_surface`, both repo hygiene tests and the changelog contract: 2323 tests, 0 failures.
- Browser, Task 1 (`-g "screens/(timeline|transactions)|Acme|Transaction|transaction"`, desktop and phone): 85 passed.
- Browser, Task 2 (`-g` for the row history, actor and transaction stories plus the Acme flow, desktop and phone): 134 passed, 12 of them temporary screenshot captures from a spec deleted afterwards.
- Plan's browser command on the committed code (`operator-storybook-render.spec.ts --project=mobile-chromium -g "screens/(row_history|actor_history|transactions)"`): 36 passed.
- `mix verify.credo`, `mix verify.dialyzer` (cached PLT), both format checks, and `mix compile --force --warnings-as-errors` in the root and the example app: passed.
- No screenshot baseline changed.

## Decisions Made

See `key-decisions` in the frontmatter.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] Scoped fix covers the time before the first visible change too**
- A scope can hide the earlier changes of a record, so "not yet created" wording was also unsafe. Both cases say what is available in scope. Commit `5e5e4dc64`.

**2. [Rule 3 - Blocking] `UI.Page.pager` takes `static_preview`**
- Without it a story's pager sent a server event, which the page story sweep refuses. A library change the plan did not name.

**3. [Rule 1 - Bug] Two existing Transaction stories showed the wrong data**
- The carrier scan and long identifiers stories drew ticket reply data. Each now has its own fixture.

**4. [Rule 1 - Bug] Assertions that quoted the old preview markup**
- Transaction stories are now titled "Transaction", as the mounted page is. Updated the heading and marker expectations in `operator-storybook.spec.ts` and `storybook_stories_test.exs`, the exact Acme fixture (it gained `table_pk`), one inventory locator and the redaction sidebar index.

**5. [Rule 3 - Blocking] Credo failed on Task 1 test code**
- `mix verify.credo` reported five nested-module suggestions in `timeline_live_test.exs`. Commit `679902658`.

### Other differences from the plan text

- Timeline previews are no longer scoped by default; the flow passes `scoped`.
- The checker gained the `{:screen, screen, id}` answer, with tests.
- States added beyond the matrix: Row history "Timeline filters not restored", "Nothing in your scope" and "Nothing in your scope at that time".
- The scoped test routers in `actor_live_test.exs` and `row_history_live_test.exs` now return `access: :support_read_only`; existing assertions are unchanged.
- The Actor activity breadcrumb adds `inert` with `Map.put`, so the source contract in `timeline_browse_doc_contract_test.exs` still reads its literal.
- `storybook.css` static drawer rules now apply to every screen preview, not only the investigation flow.
- The operator inventory fixtures were regenerated, and the sidebar indices renumbered.

## Issues Encountered

- Other things seen and left as they are are in `deferred-items.md`: other screens that can still claim absence to a scoped reader, the Actor activity pager counting "matching changes", the developer wording of the Row history key error, a long table name running into its card padding on a phone, and four inventory locators that were stale before this phase.

## Known Stubs

None. The stories use invented fixtures by design and query no host data.

## Not verified

- The full browser lane; only the filtered runs above.
- The full root `mix test`; only the operator surface, repo hygiene and changelog contract tests.
- CI and its other toolchain lanes; only the local Elixir 1.17.3 and OTP 27.
- Previews were looked at in a sample only (light theme, desktop and phone). Both themes and phone fit for every story rest on the render spec's automated checks.
- Story previews are static; no interaction with them was tried.

## Self-Check: PASSED

The created files exist, the seven task commits are ancestors of HEAD, and the coverage block classifies with no errors (6 of 6 covered by automated verification).
