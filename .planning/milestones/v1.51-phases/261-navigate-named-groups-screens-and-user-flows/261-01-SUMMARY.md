---
phase: 261-navigate-named-groups-screens-and-user-flows
plan: "01"
subsystem: ui
tags: [phoenix-storybook, elixir, phoenix-liveview, responsive-catalog]
requires:
  - Phase 260 focused component stories and canonical Storybook evidence owners.
provides:
  - Native Storybook root, Components, Actions and Data index discovery and ordering.
  - Canonical sourceRef-backed ExUnit, Node and browser checks.
  - Responsive Data Table preview containment using the production scroll class.
affects: [261-02, phoenix-storybook-catalog, canonical-storybook-inventory]
tech-stack:
  added: []
  patterns:
    - PhoenixStorybook 1.2.0 recognizes native indexes with the _.index.exs suffix.
    - Existing inventory sourceRefs remain the only catalog source-owner mapping.
    - Story container metadata can apply a production wrapper to the rendered preview.
key-files:
  created:
    - examples/threadline_phoenix/storybook/_.index.exs
    - .planning/phases/261-navigate-named-groups-screens-and-user-flows/artifacts/after/phase261-p01-after-20261118-l-phase261-phase261-native-discovery-responsive-json
  modified:
    - examples/threadline_phoenix/e2e/run-e2e.sh
    - examples/threadline_phoenix/e2e/support/operator-journey-inventory.json
    - examples/threadline_phoenix/e2e/support/operator-route-evidence.test.ts
    - examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts
    - examples/threadline_phoenix/storybook/components/data/data_table.story.exs
    - examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs
    - .planning/phases/261-navigate-named-groups-screens-and-user-flows/261-01-PLAN.md
    - .planning/phases/261-navigate-named-groups-screens-and-user-flows/261-VALIDATION.md
requirements-completed: [CAT-01, TRACE-01, LIVE-01, VERIFY-01]
decisions:
  - Use the pinned PhoenixStorybook index suffix and compiled scanner as the navigation authority.
  - Resolve source assertions through the existing canonical sourceRefs.
  - Put tl-table-wrap on the Data Table story container so the rendered preview sandbox owns horizontal overflow.
  - Skip Chromium installation only when the locked Playwright package resolves an executable cached binary; keep the install fallback.
metrics:
  duration: "58m57s measured task-commit span"
  completed: 2026-11-18
  status: complete
actuals:
  tokens: 354616
  tasks: 4
  commits: 7
plan_head_before: 58cd117443a3e286d6fb40e356c25af10fa9a3f2
plan_head_after: d6eb4c0e3036bb2bb351322979f92fa09f96e789
status: complete
---

# Phase 261 Plan 01: Native Storybook discovery and Data Table containment

Pinned indexes now drive real Storybook navigation, and the Data Table preview stays within its rendered sandbox at 320, 375 and 1280 CSS pixels.

## Accomplishments

- Confirmed PhoenixStorybook 1.2.0 discovers native indexes with the _.index.exs suffix. Renamed the root, Components, Actions and Data index files and preserved the existing story routes.
- Kept source relationships in the canonical journey inventory. ExUnit, Node and Playwright resolve story sources through its existing sourceRefs.
- Added native sidebar navigation checks and retained before/after receipts for the real browser routes.
- Added a cached Chromium guard to the E2E runner. It skips installation only if the executable resolved by the locked Playwright package exists; otherwise the existing install fallback runs.
- Added the Data Table story's PhoenixStorybook container/0 class tl-table-wrap after the required geometry gate exposed horizontal overflow. The shared renderer, data table and geometry assertion are unchanged.

## Task Commits

| Task | Commit | Change |
| --- | --- | --- |
| 1 | c25ab2fe6bb82c3d3f19edb5efcd52f0bf0d17f8 | Exercise native discovery and add canonical source/browser owners |
| 1 evidence | dec8f40d439c06a9a5b624741d5b42eee2665036 | Retain post-commit tracer evidence |
| 2 | 5b609feff532364c65221c3e6f4f8004e9dcf990 | Align root and Components native metadata |
| 3 | 3d9fb2a67484fdefc492386fbcb11630bf14c894 | Align Actions and Data native metadata |
| 3 format | 34e2768c0dd4d342154dab4fea4335d6d0304c1e | Format source-reference assertions |
| 4 | 8df2c577d1e6d31d718ad4ee4889c891619fb32c | Contain the Data Table rendered preview |
| Evidence | d6eb4c0e3036bb2bb351322979f92fa09f96e789 | Retain responsive before/after captures |

Seven task/evidence commits are measured from plan_head_before through plan_head_after. The later summary/state metadata commit is separate.

## Verification

### ExUnit source and route owner

Nine invocations selected 42 tests each: seven passed all 42 and two diagnostic runs failed before correction.

| Invocation | Partition | Result | Duration |
| --- | --- | --- | --- |
| Initial Task 1 check | Unrecorded; 261181935 was preflight-selected but not confirmed for this run | 7 failures of 42; corrected before commit | Not retained |
| Task 1 corrected check | 261181936 | 42 passed, 0 failed | Not retained |
| Post-commit tracer | 261181942 | 42 passed, 0 failed | 5s |
| Task 2 | 261181944 | 42 passed, 0 failed | 6s |
| Task 3 first check | 261181945 | 2 failures of 42; assertions still used the old Data index path | 6s |
| Task 3 corrected check | 261181946 | 42 passed, 0 failed | 4s |
| Task 4 first wrapper placement | 261181949 | 42 passed, 0 failed | 0.9s |
| Task 4 outer template check | 261181952 | 42 passed, 0 failed | 0.6s |
| Task 4 final container contract | 261181954 | 42 passed, 0 failed | 0.6s |

The Task 3 assertions now resolve through the canonical inventory. The final Task 4 assertion checks the story container class and preview template.

### Node and Playwright owners

The direct Node inventory owner passed 17/17 in 3.96s. The final browser runner passed all 41 support tests.

| Browser invocation | Partition | Result | Duration |
| --- | --- | --- | --- |
| Canceled setup before app/browser | 261181938 | Exit 130; no browser case | Not retained |
| Chromium installer stall | 261181939 | Exit 130 after about 6 minutes; no browser case | About 6m |
| Default sandbox launch | 261181940 | Mach launch failed before any test case | 14s |
| Native discovery | 261181941 | 1/1 passed | 3.9s |
| Post-commit tracer | 261181943 | 1/1 passed | 17s |
| First wave grep | 261181947 | 10/11 passed; Data Table failed unchanged 1280px geometry check | 48s |
| Data Table before capture | 261181948 | 0/1 passed; reproduced geometry failure, partial 320/375 receipts retained | Log retained |
| Inner wrapper attempt | 261181950 | 0/1 passed; preview root still exceeded bounds | Log retained |
| Template-root wrapper attempt | 261181953 | 0/1 passed; preview root still exceeded bounds | Log retained |
| Production container fix | 261181955 | 1/1 passed at all widths and shell modes | 5.2s |
| Exact Plan 01 wave grep | 261181956 | 11/11 passed, including native discovery and all Actions/Data routes | 35.2s |

The first two wrapper placements did not constrain PhoenixStorybook's actual flex sandbox. The final container/0 placement passed without weakening the geometry assertion. All generated captures, including partial diagnostic receipts, are preserved in [before artifacts](artifacts/before/) and [after artifacts](artifacts/after/).

### Formatting and whitespace

- mix verify.format passed after the Task 3 formatting correction.
- MIX_ENV=test mix format --check-formatted passed for the final Data Table story and ExUnit owner.
- git diff --check passed from the recorded Plan 01 base through the completed task/evidence commits.

## Deviations from Plan

1. The E2E runner needed a narrow cached-browser check after Chromium installation stalled. It trusts only the executable resolved by the locked package and preserves the fallback installer.
2. Task 3 first exposed two stale Data source paths in ExUnit assertions. They were changed to use the existing canonical sourceRef and the source owner then passed.
3. The final wave exposed Data Table horizontal overflow. Task 4 applies the production tl-table-wrap class through PhoenixStorybook container/0. The two failed intermediate placements are preserved as diagnostic evidence.

## Setup and Isolation Notes

- A root-cwd mix ecto.create attempt failed before touching a database or starting a process. A yamerl rebar-cache restore warning was recorded; no cache was deleted.
- All completed example DB preparation and checks used fresh numeric partitions against PostgreSQL at 127.0.0.1:5433 with MIX_ENV=test. Failed/canceled partitions were never reused.
- Shared PostgreSQL 5432 and the pre-existing Phoenix listener PID 62438 on port 4100 were left untouched. Managed browser checks used port 4231, which is free after completion.
- The cached Chromium binary matched the executable resolved by the locked Playwright package. Hex emitted an expired-auth warning, but all required local checks completed.

## Known Stubs

None.

## Threat Flags

None. This story composition and test change adds no endpoint, authorization path, schema or database behavior.

## Timing

The plan start timestamp was not captured. The measured span from its first task commit at 15:45:51 local time to its final evidence commit at 16:44:48 was 58m57s; earlier setup and preflight are excluded.

## Self-Check

PASSED — all seven task commits are ancestors of HEAD; required implementation and validation artifacts exist; the plan commit range passes the whitespace check.
