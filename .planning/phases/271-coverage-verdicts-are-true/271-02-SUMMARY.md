---
phase: 271-coverage-verdicts-are-true
plan: "02"
subsystem: ui
tags: [elixir, phoenix-liveview, postgres, coverage, operator-ui, css]

requires:
  - phase: 271-coverage-verdicts-are-true
    provides: Shared coverage verdict and Snapshot (plan 01)
provides:
  - Coverage accepts any existing non-system schema by exact bind-parameter lookup
  - The selector offers only schemas that open
  - A failed inspection reads "Couldn't check" on page and header; old rows are same-schema and dated
  - Header chip keeps its result text on a phone; only the schema name truncates
affects: [271-03, 271-04]

actuals:
  tokens: 122000
  basis: touched
  tasks: 2
  commits: 5

commits: 5
plan_head_before: 9eaef6be51ca3843407cf4ac0a3be26ac3f695ad
plan_head_after: a63a1ff5397d226f61108b1955a9b498f2ab0f15

tech-stack:
  added: []
  patterns:
    - "CoverageSchemas.validate is a catalog lookup only; any caller that puts a name into SQL or DDL applies StorageSchema.validate_identifier!/2 first"
    - "snapshot.error set means Couldn't check, whatever older data the snapshot holds"

key-files:
  created: []
  modified:
    - lib/threadline/health/coverage_schemas.ex
    - lib/threadline/operator_surface/live/coverage_live.ex
    - lib/threadline/operator_surface/live/coverage_live/components.ex
    - lib/threadline/operator_surface/live/policy_redaction_live.ex
    - lib/threadline/operator_surface/components/surface_header.ex
    - lib/threadline/operator_surface/style/02_base_shell.css
    - lib/threadline/operator_surface/style/09_responsive.css
    - lib/mix/tasks/threadline.policy.show.ex
    - lib/mix/tasks/threadline.health.coverage.ex
    - lib/mix/tasks/threadline.verify_coverage.ex

key-decisions:
  - "The storage schema is dropped from the selector with a second bind-parameter query using owned_table?/2, so no new function or contract pin was needed"
  - "A stale card gets the modifier tl-coverage-verdict--unchecked, so no hook still says ready over a failed refresh"
  - "Expected-gap rows keep the hint \"Does not block Ready\" in a stale view; it describes the category, not the result"

requirements-completed: [COV-07, COV-04]

coverage:
  - id: D1
    description: "Every offered schema opens and lists its tables, including mixed-case, dotted, hyphenated and quoted names"
    requirement: "COV-07"
    verification:
      - kind: integration
        ref: "test/threadline/operator_surface/live/coverage_live_test.exs#every offered schema opens and lists its tables"
        status: pass
      - kind: integration
        ref: "test/threadline/operator_surface/coverage_mix_test.exs#--schema opens any existing schema by its exact name, in both tasks"
        status: pass
    human_judgment: false
  - id: D2
    description: "A rejected, too long, unprintable or system value opens nothing and is never offered; Threadline-only schemas are not offered but open by URL"
    requirement: "COV-07"
    verification:
      - kind: integration
        ref: "test/threadline/operator_surface/live/coverage_live_test.exs#schema selection"
        status: pass
      - kind: integration
        ref: "test/threadline/health_test.exs#CoverageSchemas boundary helper"
        status: pass
    human_judgment: false
  - id: D3
    description: "A name that is not safe to copy never appears inside a command; redaction and policy.show still require an identifier"
    requirement: "COV-07"
    verification:
      - kind: integration
        ref: "test/threadline/operator_surface/live/coverage_live_test.exs#no command on the page contains an unsafe name"
        status: pass
      - kind: integration
        ref: "test/threadline/operator_surface/live/policy_redaction_live_test.exs#mixed-case host schemas open; a name that fails the identifier rule is refused"
        status: pass
    human_judgment: false
  - id: D4
    description: "A failed inspection reads Couldn't check on page and header, shows no error text, and keeps only the same schema's dated rows"
    requirement: "COV-04"
    verification:
      - kind: integration
        ref: "test/threadline/operator_surface/live/coverage_live_test.exs#selected-schema stale/error behavior"
        status: pass
      - kind: unit
        ref: "test/threadline/operator_surface/surface_header_test.exs#the chip title states what was checked and when, in UTC"
        status: pass
    human_judgment: false
  - id: D5
    description: "At 390px the header result text stays visible and only the schema name truncates"
    requirement: "COV-04"
    verification:
      - kind: manual_procedural
        ref: "Headless Chrome, 390px and 1440px, dark and light, 63-byte schema: result inside chip, schema truncated, no page scroll"
        status: pass
    human_judgment: false

duration: 25min
completed: 2026-12-29
status: complete
---

# Phase 271 Plan 02: Schemas Open and Failures Read Couldn't Check Summary

**Every schema the Coverage selector offers now opens, and a failed check reads "Couldn't check" on the page and in the header instead of keeping the last "Ready".**

## Performance

- **Duration:** about 25 min
- **Started:** 2026-12-29T12:23:43Z
- **Tasks:** 2
- **Database:** an ephemeral PostgreSQL 16 on port 5433, removed afterwards
- **Verification:** `DB_PORT=5433 mix test` gave 32 properties, 3557 tests, 0 failures, 3 excluded. `mix format --check-formatted`, `mix credo --strict` and `mix compile --warnings-as-errors` were clean.

## Task Commits

1. **Task 1: every offered schema opens**
   - `3d4467fde` test (red, 18 failures)
   - `2b941fa96` fix (green)
   - `2c954abc5` fix, keeps the `policy.show` moduledoc contract phrase
2. **Task 2: Couldn't check, stale results, header chip**
   - `c03c68695` test (red, 10 failures)
   - `a63a1ff53` fix (green)

## Changed operator strings, classes and test ids (for plan 04)

**Failed check, no earlier result:** error alert, `data-testid="coverage-unavailable"` (unchanged), title `Couldn't check {schema}`, body `There is no result for this schema. Select Refresh coverage to try again.` No card, counts or table.

**Failed refresh:** warning alert, title `Couldn't check {schema}`, body `Showing results from {time}. Select Refresh coverage to try again.` (`<time datetime title>`). Badge `Couldn't check` (warning), section modifier `tl-coverage-verdict--unchecked` (new), no next-step line, no checked label in the page meta. A schema with no tables shows the alert only.

**Schema not found:** values over 63 bytes or unprintable read `That schema was not found.` and the page meta reads `Schema: Invalid schema`. Without a `public` schema the alert reads `Choose a schema from the list.` and has no `Use public schema` link.

**Header chip:** `data-testid="coverage-status"` and `data-coverage-schema` unchanged, text content unchanged. New children `.tl-topbar__coverage-schema` and `.tl-topbar__coverage-result`. Removed `.tl-topbar__stale` and the `stale (last checked Ns ago)` text. `title` is now one of:

- `Schema {schema}, checked {time}. Other schemas were not checked.`
- `Couldn't check schema {schema}. Last result: {time}.`
- `Couldn't check schema {schema}. No result yet.`
- `No schema has been checked.`

**CLI:** `health.coverage`, `verify_coverage` and `policy.show` report `schema "X" not found.`; only `policy.show` still reports `not a valid PostgreSQL identifier`, and its expected text no longer says lowercase.

**Behaviour for the CHANGELOG:** mixed-case and other existing names are accepted by `--schema`; the storage schema drops out of the Coverage and Redaction selectors when it holds only Threadline's tables.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 3 - Blocking] Row-history shell receipt depended on the clock**
- **Found during:** Task 2
- **Issue:** the chip `title` now carries the checked time (required by the UI-SPEC), and the rendered-output receipt hashes every attribute, so its digest changed each minute.
- **Fix:** the receipt canonicaliser replaces only the clock value, only in the `title` of `coverage-status`, as it already does for the CSRF token. The one changed pin is `row_history.shell` (214 to 216 elements, the two new spans).
- **Files modified:** `test/threadline/operator_surface/rendered_output_contract_test.exs`
- **Committed in:** `a63a1ff53`

**2. [Rule 1 - Bug] Tests that pinned the replaced behaviour**
- **Issue:** `policy_show_mix_test.exs` expected `Public` to fail the identifier rule (D-13 says mixed case passes it), and `coverage_doc_contract_test.exs` pinned the old header title sentence.
- **Fix:** the first now checks `bad-schema` for the identifier message and `Public` for not found; the second pins the new sentence.
- **Committed in:** `3d4467fde`, `c03c68695`

---

**Total deviations:** 2 auto-fixed
**Impact on plan:** test upkeep only. No public signature, route, config key or dependency changed.

Planned files that needed no change: `verify_coverage_task_test.exs`, `route-inventory.json`, `source-surface-checklist.json` (inventory regeneration produced no diff).

## Issues Encountered

None beyond the deviations above.

## Known Stubs

None.

## Next Phase Readiness

Plan 03 (permissions, Timeline, Results link) and plan 04 (Storybook fixtures, browser specs, guides, CHANGELOG, full gate) remain. The browser specs that expect older wording were not run; `ci.all` and `verify.example_browser` were not run for this plan.

No committed test covers the 390px truncation (D5); it was measured once with a throwaway page. Plan 04's browser lane is the place to pin it.

## Self-Check: PASSED

The five commits and the changed source files were found, and `uat classify-coverage` accepted the coverage block (5 of 5 auto-covered).
