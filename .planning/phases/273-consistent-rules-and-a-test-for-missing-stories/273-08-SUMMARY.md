---
phase: 273-consistent-rules-and-a-test-for-missing-stories
plan: 08
subsystem: testing
tags: [storybook, exunit, coverage-check, operator-surface]

requires:
  - phase: 273-05
    provides: "Results wording in the stories this check reads"
  - phase: 273-06
    provides: "One preview rule for the stories Phases 274-276 will add"
provides:
  - "A test that fails when a shared component, declared variant or operator screen has neither a story nor a named entry"
  - "The work order for Phases 274-276: every gap on its own line with its closing phase"
affects: [274, 275, 276]

actuals:
  tokens: 60000
  basis: touched
  tasks: 2
  commits: 4
commits: 4
plan_head_before: 31e19e1569adcf2f9dfd38d4b27de9c32b486bfa
plan_head_after: db6125f8d87a376fca74eb5a3ac783b3f361244c

tech-stack:
  added: []
  patterns:
    - "Inventory from compiled metadata, coverage from story syntax trees, and a pure compare against a named manifest"
    - "Story references are followed into preview modules and delegates, never into a library component"

key-files:
  created:
    - examples/threadline_phoenix/test/support/storybook_coverage.ex
    - examples/threadline_phoenix/test/support/storybook_coverage_manifest.ex
    - examples/threadline_phoenix/test/threadline_phoenix_web/storybook_coverage_test.exs
  modified: []

key-decisions:
  - "D-11 applied as written: being drawn in a screen or user flow does not cover a pattern or area"
  - "Variants of an area (the three retention_page cleanup modes) close in 275 with the area, not in 274"
  - "Pending screens are mapped to the folder they are expected to get, and a story folder no route maps to fails"
  - "Variation values are read by calling variations/0 on the compiled story, since stories build them from lists"

patterns-established:
  - "A new gap is one named line: pending with a phase, or exempt with a reason. No wildcard or module-wide entry"

requirements-completed: [CAT-01]

coverage:
  - id: D1
    description: "A shared component, declared variant or operator screen with neither a story nor an entry fails a test, by name"
    requirement: "CAT-01"
    verification:
      - kind: unit
        ref: "examples/threadline_phoenix/test/threadline_phoenix_web/storybook_coverage_test.exs (22 tests)"
        status: pass
      - kind: integration
        ref: "temporary component, variant and route added to lib/; all six named, then reverted (see Proof that it fails)"
        status: pass
    human_judgment: false
  - id: D2
    description: "A pending or exempt entry that now has a story, an entry naming nothing, and a blank reason each fail"
    requirement: "CAT-01"
    verification:
      - kind: unit
        ref: "storybook_coverage_test.exs#compare/3 on made-up inputs"
        status: pass
      - kind: integration
        ref: "temporary stories added for a pending primitive, variant, area and screen; all named, then removed"
        status: pass
    human_judgment: false
  - id: D3
    description: "A pattern or area counts as covered only by a components, groups or sections story"
    requirement: "CAT-01"
    verification:
      - kind: unit
        ref: "storybook_coverage_test.exs#patterns and areas"
        status: pass
    human_judgment: false
  - id: D4
    description: "Today's gaps are listed by name, each with its closing phase or a reason"
    requirement: "CAT-01"
    verification:
      - kind: unit
        ref: "storybook_coverage_test.exs#the real tree"
        status: pass
    human_judgment: false

duration: 12min
completed: 2026-12-31
status: complete
---

# Phase 273 Plan 08: A Test for Missing Stories Summary

**An ExUnit file in the example app now fails, by name, when a shared component, variant or screen ships without a story, and when a listed gap gains one.**

## Decisions to confirm

1. **D-11** (what counts as a story) is marked in CONTEXT as a judgement call. It is implemented as written, and it is why 15 patterns and areas are pending although screens already draw most of them.
2. **D-10/D-11 variants of areas.** The plan says variants close in 274. The three `retention_page` cleanup modes are listed under 275, because the roadmap gives 274 primitives only and these need the area's story first.

## Performance

- **Duration:** about 12 minutes
- **Completed:** 2026-12-31
- **Tasks:** 2 of 2
- **Files:** 3 created, none under `lib/`

## The work order

| Closing phase | Components | Variants | Screens | Total |
|---|---|---|---|---|
| 274 (primitives) | 12 | 18 | - | 30 |
| 275 (patterns and areas) | 15 | 3 | - | 18 |
| 276 (screens) | - | - | 3 | 3 |
| Exempt | 8 | - | 2 | 10 |

Found today: 100 components, 50 variant values, 13 live routes, 144 stories. Covered: 65, 29 and 8.

- **276 screens:** Actor history, Row history, and the row history drawer on a transaction. They are expected in `screens/actor_history`, `screens/row_history` and `screens/transactions/row_history`. Another folder name fails until `screen_folders/0` says so.
- **Exempt components:** `Script.js`, `Style.css`, `UI.Overlay.clipboard_toast_templates`, and the five `StressLive.Sections` parts.
- **Exempt screens:** `StartLive` (redirect only; held by `start_live_test.exs`) and the `StressLive` harness route.

## Proof that it fails

Both runs used plain `mix test`, with no forced recompile. Each file was restored afterwards: `git checkout` for tracked files, checked by checksum, and `rm` for the new stories.

| Temporary change | Result |
|---|---|
| Public component with `values: ~w(calm loud)` in `ui/display.ex` | component, `tone="calm"` and `tone="loud"` named |
| Public component with no `attr` | named |
| New value on `UI.Display.badge` | `variant="probe"` named |
| New live route `/coverage_probe` in the router macro | `screen Live.CoverageLive :probe` named |
| Story for pending `UI.Display.inline_copy` | "now has a story" |
| Variation `variant: "icon"` in the button story | "now has a story" |
| Sections story drawing pending `field_comparison` | "now has a story" |
| Story in `screens/actor_history/` | Actor history "now has a story" |
| Story in an unmapped `screens/actors/` | "no route maps to it" |
| Pending `results_feedback` drawn only in a screen story | not reported, as D-11 requires |

After each revert the file passed (22 tests) and `git status` showed only `.planning/config.json`, which was already modified.

## The two claims of D-10

- **Under a second:** 0.5 to 0.8 s for the file.
- **Runs on library-only changes:** `.github/workflows/ci.yml` has no `paths:` key (stated at lines 10-11, triggers at 32-40). `verify-test` (line 613) has no job-level `if:`, its current lane runs `mix verify.example` (lines 884-886), and `ci-required` needs it (lines 1209-1217).

## Task Commits

| Task | Test (red) | Implementation (green) |
|---|---|---|
| 1: primitives | `dbc98348a` | `eaa9614bd` |
| 2: variants, areas, screens | `562adf59d` | `db6125f8d` |

The tracer gate ran in auto mode: Task 1's verify command was run again after its commit (11 tests, 0 failures) before Task 2 began.

**RED evidence.** Task 1: 9 of 11 failed against a stub, on assertions. Task 2: 10 of 22 failed; one of them raised `FunctionClauseError` in the message builder instead of failing its assertion. `gsd_run check tdd-red-evidence` has no ExUnit adapter, so this is read from the `mix test` output, not machine-classified.

## Verification

All runs used the `threadline-273` Postgres on port 5433.

| Check | Result |
|---|---|
| `mix test test/threadline_phoenix_web/storybook_coverage_test.exs` | 22 tests, 0 failures |
| `mix verify.example` | 235 tests, 0 failures |
| `mix verify.format`, `mix verify.credo`, `mix verify.repo_hygiene` | pass |
| The two root contract tests that scan the example tests | 40 tests, 0 failures |
| `git status --porcelain lib/` | empty |

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 2 - Missing check] A new component with no `attr` would have passed**
- **Found during:** Task 1
- **Issue:** the plan lists such components by hand, so a new one would be in neither the inventory nor the list
- **Fix:** public `def name(assigns)` functions are also read from each module's source. The exemptions are still listed by hand. `history_loading` needs none, since a sections story draws it
- **Commit:** `eaa9614bd`

**2. [Rule 2 - Missing check] A pending screen could gain a story unseen**
- **Found during:** Task 2
- **Issue:** coverage goes through the route-to-folder map, so a new folder nothing maps to changes nothing
- **Fix:** pending screens are mapped ahead of time, and any story folder under `screens/` that no route maps to fails
- **Commit:** `db6125f8d`

**3. [Plan inconsistency] Home**
- The plan's action names "home" among the screens pending for 276 and also exempts redirect-only `StartLive`, which is Home. It is exempt, as the roadmap and CAT-04 say.

**Total deviations:** 2 auto-fixed (missing checks) and 1 reading of the plan. **Impact:** stricter check; no public API or dependency change.

## Limits

- **Area variants must be written literally.** A value that reaches a component through a fixture or an assign is not seen, so 275 has to set the `retention_page` modes in a variation or on the tag.
- **Function components only.** A new shared LiveComponent is not in the inventory (D-10). `RowHistoryComponent` is the only one today.
- **Attributes with `values:` inside a slot** are not read. None exist, and a test fails if one appears.
- **A story counts if it names a component**, even inside a branch that never renders. The render check (CAT-05) does not prove the component appears.
- Not run: browser specs (the plan needs none), Dialyzer, `mix ci.all`, hosted CI.

## Known Stubs

None.

## User Setup Required

None.

## Self-Check: PASSED

- The three created files and four task commits are on the branch.
- `uat.classify-coverage`: 4 entries, all auto-covered, no errors.
