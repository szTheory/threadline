# Phase 258: Present Coverage Readiness with Honest Evidence — Pattern Map

**Mapped:** 2026-11-16  
**Files classified:** 8 likely implementation/evidence owners  
**Analogs found:** 8 / 8 (all source analogs are git-tracked)

The exact new component path is a planning choice. The best local match is the existing `Live.<Page>Live.Components` companion-module pattern; use it only for the extracted readiness verdict and its directly used helpers. Keep the complete `/coverage` workflow mounted.

## File Classification

| New/Modified File | Role | Data Flow | Closest Analog | Match Quality |
|---|---|---|---|---|
| `lib/threadline/operator_surface/live/coverage_live.ex` | LiveView | request-response and event-driven | Same file's `render/1`, private `coverage_verdict/1`, route/event handlers | exact owner |
| `lib/threadline/operator_surface/live/coverage_live/components.ex` (candidate) | presentation component | transform / request-response | `lib/threadline/operator_surface/live/export_status_live/components.ex` | exact cross-use pattern |
| `examples/threadline_phoenix/storybook/operations/coverage_readiness.story.exs` (candidate) | Storybook page component | static request-response render | `storybook/operations/retention.story.exs` and `exports.story.exs` | exact |
| `examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/fixtures.ex` | fixture/data builder | deterministic transform | `operation_cases/0`, `operations_exports/1`, `operations_retention/1` | exact |
| `examples/threadline_phoenix/e2e/support/operator-journey-inventory.json` | journey/catalog configuration | source/proof reference mapping | existing `route.coverage` and `resource.storybook` records | exact |
| `examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs` | source/render contract test | source transform and component render | existing Operations story and inventory tests | exact |
| `examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts` | browser test/evidence collector | request-response and file I/O | existing representative Storybook route cases | exact |
| `.planning/phases/258-present-coverage-readiness-with-honest-evidence/258-COVERAGE-EVIDENCE.md` (candidate) | evidence record | retained file I/O and source-bound observations | Phase 257 `257-PREVIEW-EVIDENCE.md` | exact |

No route, authorization, query, database, or new dependency owner is implied. The existing category index is `storybook/operations/index.exs`; inspect whether PhoenixStorybook auto-discovers the added story before changing the index.

## Pattern Assignments

### `lib/threadline/operator_surface/live/coverage_live/components.ex` (candidate)

**Analog:** `lib/threadline/operator_surface/live/export_status_live/components.ex` (lines 1–20), with `retention_history_live/components.ex` as a second match.

Both companion modules use the same local shape:

```elixir
if Code.ensure_loaded?(Phoenix.LiveView) do
  defmodule Threadline.OperatorSurface.Live.ExportStatusLive.Components do
    @moduledoc false
    use Phoenix.Component
    alias Threadline.OperatorSurface.Presentation

    attr(:jobs_count, :integer, required: true)
    def job_history(assigns) do
      ~H"""
      ...
      """
    end
  end
end
```

`RetentionHistoryLive.Components` uses the same conditional module guard and `@moduledoc false`, and exposes `retention_preview/1` for both mounted and Storybook composition (`lib/threadline/operator_surface/live/retention_history_live/components.ex:1-18,112-120`). `RetentionStory` imports it directly (`storybook/operations/retention.story.exs:1-6,39-41`).

The Coverage owner currently keeps the pure verdict private in `CoverageLive`: `coverage_verdict/1` renders the status chip, readiness heading, count definition list, and next-step text (`lib/threadline/operator_surface/live/coverage_live.ex:308-337`). Its nearby `verdict_status`, `verdict_chip_class`, `verdict_label`, `verdict_heading`, `verdict_next_step`, `verifier_command`, and `table_word` helpers encode current wording and cases (`:506-573`). Extract only this component and the helpers it calls; preserve the exact status values `empty`, `not-ready`, `tracked-ready`, and `ready`. Keep `mount/3`, `handle_params/3`, `handle_event/3`, selected-schema loading, the page header, and table actions in the LiveView.

**Call-site pattern:** have the LiveView and Storybook page call the same presentational component with explicit Snapshot/schema assigns. Follow the existing internal component boundary (`@moduledoc false`); do not add a documented public component API. Keep component attrs explicit and test the mounted route after extraction.

### `examples/threadline_phoenix/storybook/operations/coverage_readiness.story.exs` (candidate)

**Analog:** `storybook/operations/retention.story.exs:1-49` (closest static production-presenter example); `exports.story.exs:1-48` is another fit.

The existing page stories use `PhoenixStorybook.Story, :page`, import the shared `Wrapper`, alias fixture and production component owners, and make the static limits explicit in `doc/0`:

```elixir
defmodule ThreadlinePhoenixWeb.Storybook.Operations.RetentionStory do
  use PhoenixStorybook.Story, :page
  import ThreadlinePhoenixWeb.Storybook.Wrapper
  alias ThreadlinePhoenixWeb.Storybook.Fixtures
  alias Threadline.OperatorSurface.Live.RetentionHistoryLive.Components
  alias Threadline.OperatorSurface.UI
```

`RetentionStory.render/1` supplies `Fixtures.operation_cases/0` projections and renders `Components.retention_preview/1`/`Components.run_history/1` inside `threadline_preview` and `preview_section` (`:23-49`). Exports similarly reuses `ExportStatusLive.Components.job_history/1` (`exports.story.exs:23-46`).

For Coverage, keep one named ordinary state and one explicit illustrative disclaimer. Render only the shared readiness verdict; omit the schema selector, refresh button, table remediation/copy controls, Timeline links, fake route state, and any Repo-backed loading. A visible CTA that Storybook cannot operate must not appear as a live control.

### `examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/fixtures.ex`

**Analog:** `Fixtures.operation_cases/0` and `operations_exports/1` (`:205-250`), plus the fixed-time fixture construction later in that function.

The Operations fixture builder has a finite, explicit scene allowlist, builds structs from stable values, derives counts from the rows, and returns a small projection map consumed by the story. `Snapshot` has a dedicated existing value type (`lib/threadline/operator_surface/coverage/snapshot.ex:1-20`) with explicit counts, `last_checked_at`, error, and bucket lists.

Add one focused Coverage fixture builder (rather than putting Coverage into the nine-scene `operation_cases/0` list). Construct a consistent Snapshot directly from fixed table names/counts and a stable timestamp; do not call the live coverage query, use `Repo`, or infer database state. Keep the data fictional and separate from stress fixtures. The source contract should assert repeated fixture construction is equal, as the Exports contract does (`storybook_stories_test.exs:304-348`).

### `examples/threadline_phoenix/e2e/support/operator-journey-inventory.json`

**Analog:** the existing `route.coverage` record (`:349-384`) and the `resource.storybook` catalog record (`:735-750`). Both are in the same canonical inventory.

`route.coverage` already owns `routeId`, `jobId`, audience/access context, available actions/states, `sourceRefs`, `proofRefs`, and `uiCoverage`. Add the static story/fixture as new refs on that record and the Storybook catalog resource; preserve the existing mounted proof refs and mark which proof is static. Do not add a parallel story registry or replace the live route's source/proof owners.

The adjacent Operations contracts in `storybook_stories_test.exs:538-590` resolve the `resource.storybook` entry, verify story path and locator, then verify the semantic route/job and source/proof refs. Use the same two-way linking pattern for Coverage.

### `examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs`

**Analog:** Exports static composition contract (`:304-348`) and Operations inventory-link contract (`:538-590`).

The current source contract both renders the Storybook page as a component and checks its output:

```elixir
html =
  Phoenix.LiveViewTest.render_component(
    fn assigns -> apply(module, :render, [assigns]) end,
    %{}
  )
```

It checks semantic references and unique IDs, verifies static disclaimer text, rejects actual `phx-click`/`phx-submit` tag attributes, rejects `Repo.` and seed access in the story, and checks deterministic fixture output. Reuse this existing test file. Scope forbidden-control assertions to the actual Storybook source/tag attributes; shared CSS may contain `phx-` strings. Keep mounted route assertions in `coverage_live_test.exs` and its existing browser owners, not in this static source test.

### `examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts`

**Analog:** `representativeStories` and the six existing `reportedStoryPaths` cases (`:14-24,167-174`); the evidence-producing route branch is at `:1379-1428`.

The representative case binds route, listener/source identity and served assets before content checks, then collects layout and scenario receipts. The layout collector measures content at the declared reported widths and retains screenshots and JSON; `retainEvidence/4` attaches files to Playwright output (`:658-690,810-850,420-434`). Add the Coverage story to the existing representative case and collect its fixture/state markers plus the verdict's local bounds/clipping. Use only representative widths already selected for this slice; don't claim a full responsive matrix.

**Phase-specific path hazard:** the current collector is still Phase 257-owned. Its `phaseArtifactRoot`, capture ID variable, and returned attachment link are hard-coded to the Phase 257 directory/`THREADLINE_PHASE257_CAPTURE_ID` (`:140-145,420-434`), and `reportedStorySources` enumerates only the six Phase 257 story files (`:154-165`). A Coverage case routed through it would put receipts under Phase 257. Adapt the existing helper with an explicit Phase 258 evidence target or add a narrow Phase 258 entry path in the same spec; preserve prior Phase 257 pointers and filenames, and do not overwrite old artifacts. Extend the scenario collector for the Coverage fixture instead of emitting a generic route-only receipt.

### `.planning/phases/258-present-coverage-readiness-with-honest-evidence/258-COVERAGE-EVIDENCE.md` (candidate)

**Analog:** `.planning/phases/257-trust-and-brand-the-served-storybook-preview/257-PREVIEW-EVIDENCE.md`, especially `## Scope and serving conditions`, its before/final dispositions, browser invocation history, and source/verification record.

Keep the record focused on the Coverage verdict and the new Storybook route. Link before and after captures/receipts, identify candidate source revision, served route/assets, fixture/state, Threadline theme and Storybook mode, viewport and CSS zoom status, and explain any mounted-route/story-shell differences. Record browser chrome zoom as unobservable if that remains true. Preserve superseded receipts and report invocation outcomes honestly; a mounted before capture and a static after capture are not a fully matched page comparison.

## Shared Patterns

- **Presentation boundary:** only the pure status/heading/count/next-step renderer is shared. Authorization, schema selection, real reads, refresh, navigation and remediation remain in the mounted Coverage route.
- **Static story boundary:** use deterministic fixture values, the production Storybook wrapper, and a plain-language static disclaimer. No simulated LiveView events, data fetching, or destructive controls.
- **Catalog traceability:** update `resource.storybook` and `route.coverage` refs in the same inventory; keep existing mounted owners and proof limitations intact.
- **Evidence custody:** use the current source/served-asset/layout collectors, but bind new receipts to Phase 258 and this story's fixture/state. Preserve source revision, unique artifact names, and explicit proof limits.
- **Verification:** the source contract proves composition and inert markup; mounted ExUnit/browser owners prove live route behavior; the Storybook browser case proves only the static render. Do not treat one proof type as another.

## No Analog Found

None. A generic static Coverage story does not yet exist, but its closest component, story, fixture, inventory, contract-test, browser-evidence, and retained-record patterns are all present in tracked source. The Coverage fixture values themselves remain a new deliberate choice and must be internally consistent and clearly illustrative.

## Metadata

**Analog search scope:** `lib/threadline/operator_surface/live/`, `lib/threadline/operator_surface/components/`, `examples/threadline_phoenix/storybook/operations/`, `examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/`, `examples/threadline_phoenix/test/threadline_phoenix_web/`, `examples/threadline_phoenix/e2e/`, and Phase 257 planning artifacts.  
**Tracked-source check:** All named code analogs were confirmed by `git ls-files`; no install/runtime mirror paths are referenced.  
**Pattern extraction date:** 2026-11-16
