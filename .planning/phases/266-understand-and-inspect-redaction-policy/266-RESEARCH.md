<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions

### Operator language and hierarchy
- Start with the current production labels and page hierarchy; keep copy that already communicates its state accurately.
- Change wording only when the task review finds a concrete ambiguity. Preserve the distinction among configured zero-count categories, no configured policy, unreadable deployment, and invalid schema.
- State that inspection compares current deployed trigger definitions and does not establish whether historical audit rows or downstream exports were redacted.

### PhoenixStorybook screen and flow
- Use native PhoenixStorybook organization: an ordinary Redaction screen/state example and separately named examples for meaningful state distinctions, plus a named user-flow guide.
- Render the shared production presentation. Keep story purpose, fixture provenance, source links, and static/read-only limitations in PhoenixStorybook documentation outside `.threadline-ui`.
- Link route, job, fixture, state, and proof references through the existing canonical operator journey inventory; do not create a parallel registry.
- Static examples explain the operator task but do not claim authorization, routing, database reads, refresh, focus behavior, or mutations.

### Mounted proof and fixtures
- Extend the existing mounted LiveView owner with exact assertions for configured-schema zero-count headings and their explanatory copy.
- Preserve admin-only authorization, no-policy behavior, unreadable deployment, invalid-schema recovery, and existing no-leak canaries.
- Use deterministic ordinary policy data for the normal screen. Keep sensitive-value canaries and long/boundary stress cases separate from ordinary task fixtures.

### Affected-job visual review
- Apply the approved `brand/` sources and existing shared production components; prioritize task clarity, hierarchy, and clear status over decorative changes.
- Review the changed Redaction task across light and dark presentation, keyboard use, accessible non-color cues and focus, and supported narrow and wide layouts. Keep mounted claims with mounted owners and avoid full-catalog review.

### the agent's Discretion
- Choose the smallest production-renderer reuse or extraction that follows current operator component patterns.
- Name and group Storybook entries according to the existing catalog conventions, separating only states with materially different operator meaning.
- Select bounded affected-job evidence that fits existing run limits; do not renew consumed test, browser, zoom, clipboard, foreground, or retry windows.

### Deferred Ideas (OUT OF SCOPE)
- Evidence, Coverage, Retention, adopter-led scenario expansion, broader catalog work, and measured performance or dependency-footprint changes remain for later evidence-led slices.
- The Plug and LiveView advisory/version patch remains outside this phase and is complete. The named dependency audit has no blocking findings; the example-only idna finding remains nonblocking under the Elixir 1.15 support floor.
</user_constraints>

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| RED-01 | An operator can tell what the current configured-versus-deployed inspection establishes, distinguish configured zero-count categories from unavailable or invalid outcomes, and see that historical audit rows and downstream exports are outside the inspection's claim. Review current labels and hierarchy first; change copy only when the review identifies concrete ambiguity. | Existing summary, scope sentence, source labels, unavailable/invalid rendering and three zero-count helper strings establish the copy baseline; direct mounted configured-schema assertions are the proof gap. [VERIFIED: `.planning/REQUIREMENTS.md:11-13`; `lib/threadline/operator_surface/live/policy_redaction_live.ex:402-457,529-538`] |
| RED-02 | PhoenixStorybook presents a native Redaction screen/state story using the production renderer and an ordinary deterministic policy fixture, with meaningful states separately named where their outcomes differ. | Existing `:page` screen stories render production components with deterministic fixtures and describe static/database limits in PhoenixStorybook docs. A pure report builder supports fixture data without invoking the live catalog read. [VERIFIED: `examples/threadline_phoenix/storybook/screens/coverage/tracked_ready.story.exs:1-29`; `lib/threadline/policy/redaction_presenter.ex:20-75`] |
| RED-03 | PhoenixStorybook presents a native Redaction user-flow guide linked to the canonical route/job/fixture/proof inventory; Storybook documentation stays outside `.threadline-ui`, and static examples are identified as read-only. | Existing user-flow story/index conventions and canonical redaction route/proof record provide the pattern and source of truth. Add story/fixture source refs to that same inventory. [VERIFIED: `examples/threadline_phoenix/storybook/user_flows/_.index.exs:1-11`; `examples/threadline_phoenix/e2e/support/operator-journey-inventory.json:511-545`] |
| RED-04 | The mounted Redaction owner asserts configured-schema zero-count headings and their exact explanatory copy while retaining distinct authorization, no-policy, unreadable-deployment, invalid-schema, and no-leak proof. Ordinary policy fixtures remain separate from sensitive-value canaries and stress data. | Extend the existing mounted test owner: its current no-config test deliberately rejects the three zero-count explanations, while other cases already cover authorization, unavailable, invalid schema and canaries. [VERIFIED: `test/threadline/operator_surface/live/policy_redaction_live_test.exs:173-190,314-324,405-420,449-457,502-517`] |
| RED-05 | The affected Redaction task is reviewed against the approved Threadline brand and design system for clear hierarchy, light/dark presentation, keyboard operation, accessibility, responsive layout, and completion of the operator's inspection task; use mounted owners for routing, authorization, data reads, refresh, focus, or mutation claims. | UI contract bounds the review to the affected task, light/dark, keyboard/accessibility and 390×844 / 1440×900 layouts; existing mounted route-state owners remain responsible for mounted claims. [VERIFIED: `.planning/phases/266-understand-and-inspect-redaction-policy/266-UI-SPEC.md:44-56,117-150`; `examples/threadline_phoenix/e2e/support/operator-journey-inventory.json:527-544`] |
</phase_requirements>

# Phase 266: Understand and Inspect Redaction Policy — Research

**Researched:** 2026-11-20  
**Domain:** Elixir/Phoenix LiveView operator presentation, PhoenixStorybook, mounted UI proof  
**Confidence:** HIGH for repository seams and locked scope; MEDIUM for external accessibility/security guidance

## Summary

This is a presentation, story-catalog, and proof-gap slice over an existing read-only job. The live renderer already states the source and time boundary, distinguishes empty configuration, unavailable inspection, drift, and match, and defines exact empty-category helper copy. The current mounted no-policy test explicitly rejects those zero-count helper strings, so RED-04 calls for a separate configured-schema fixture/test rather than a copy rewrite. [VERIFIED: `lib/threadline/operator_surface/live/policy_redaction_live.ex:402-457,529-538`; `test/threadline/operator_surface/live/policy_redaction_live_test.exs:173-190`]

Use a small deterministic presentation seam: share the production HEEx/component output with a native PhoenixStorybook screen/state story and a separately named user-flow guide. Keep story purpose, fixture provenance, links, and static limitations in the story docs, and update the existing operator journey inventory for story/fixture refs. Extend the mounted ExUnit owner for exact zero-count copy and retain its current authorization, unavailable, invalid-schema, and no-leak checks. This should not touch presenter semantics, SQL, route/API behavior, or historical/export claims. [VERIFIED: `.planning/phases/266-understand-and-inspect-redaction-policy/266-CONTEXT.md:21-30`; `examples/threadline_phoenix/storybook/screens/coverage/tracked_ready.story.exs:1-29`; `lib/threadline/policy/redaction_presenter.ex:20-75`]

**Primary recommendation:** Extract only the smallest reusable production presentation boundary needed to supply deterministic report data to stories; build static reports with `RedactionPresenter.build_report/3`, never its live `build/1` DB path. Keep mounted claims with the existing mounted owner and keep inventory links canonical. [VERIFIED: `lib/threadline/operator_surface/live/policy_redaction_live.ex:111-223,282-298`; `lib/threadline/policy/redaction_presenter.ex:20-36`]

## Architectural Responsibility Map

| Capability | Primary Tier | Secondary Tier | Rationale |
|------------|-------------|----------------|-----------|
| Inspect configured policy against deployed trigger definitions | API / Backend | Database / Storage | The presenter normalizes configuration and reads PostgreSQL trigger catalogs; the UI only presents its report. [VERIFIED: `lib/threadline/policy/redaction_presenter.ex:20-28,77-107`] |
| Live operator route, schema selection and authorization boundary | Frontend Server (SSR / LiveView) | API / Backend | The LiveView handles schema params and renders the report; host authorization remains the mounted route boundary. [VERIFIED: `lib/threadline/operator_surface/live/policy_redaction_live.ex:27-70`; `examples/threadline_phoenix/e2e/support/operator-journey-inventory.json:527-535`] |
| Static screen/state and user-flow examples | Browser / Client | Frontend Server (Storybook host) | PhoenixStorybook renders production presentation with static fixtures; it does not prove mounted auth, DB reads, refresh, or focus behavior. [VERIFIED: `examples/threadline_phoenix/storybook/screens/coverage/tracked_ready.story.exs:7-25`; `AGENTS.md:200-212`] |
| Configured zero-count and error distinctions | Frontend Server (mounted LiveView proof) | Browser / Client | The exact explanatory copy is emitted by HEEx and can be asserted by the existing mounted ExUnit owner; browser proof handles keyboard/responsive behavior. [VERIFIED: `lib/threadline/operator_surface/live/policy_redaction_live.ex:529-538`; `test/threadline/operator_surface/live/policy_redaction_live_test.exs:173-190`] |

## Standard Stack

### Core

| Library / runtime | Existing version | Purpose | Why standard |
|------------------|------------------|---------|--------------|
| Elixir | Project supports `~> 1.15`; local runtime observed `1.17.3` on OTP 27 | LiveView modules, test owner and Storybook modules | Existing project runtime. [VERIFIED: `mix.exs:38-45`; local `elixir --version` probe] |
| Phoenix | `1.8.17` locked in root and example | Router and LiveView host | Existing lock-selected framework. [VERIFIED: `mix.lock:32`; `examples/threadline_phoenix/mix.lock:36`] |
| Phoenix LiveView | Root `1.2.14`; example `1.1.34` | Mounted operator screen and interaction | Existing lock-selected versions; keep this phase away from dependency changes. [VERIFIED: `mix.lock:34`; `examples/threadline_phoenix/mix.lock:39`] |
| PhoenixStorybook | `1.2.0` in example | Native screen/state and user-flow stories | Already available only in the example app's dev/test boundary. [VERIFIED: `examples/threadline_phoenix/mix.lock:41`; `examples/threadline_phoenix/mix.exs:62-81`] |
| PostgreSQL / Ecto SQL | Existing integration | Mounted deployed-trigger inspection | Existing presenter path; no new SQL or DB semantics are in scope. [VERIFIED: `lib/threadline/policy/redaction_presenter.ex:4-5,23-28,77-107`] |

### Supporting

| Existing project boundary | Purpose | When to use |
|---------------------------|---------|-------------|
| `RedactionPresenter.build_report/3` | Builds a report from normalized configured policies and supplied deployed rows without calling the catalog query. | Deterministic Storybook fixture data. Its exact signature is `def build_report(configured_tables, deployed_rows, opts \\ [])` and it guards `is_map(configured_tables)` / `is_list(deployed_rows)`. [VERIFIED: `lib/threadline/policy/redaction_presenter.ex:30-36`] |
| `PolicyRedactionLive.render/1` and shared `UI` components | Production-rendered page and state presentation. | Use as the source of truth; extract only if needed to inject report-shaped fixture assigns. [VERIFIED: `lib/threadline/operator_surface/live/policy_redaction_live.ex:13-19,111-223`] |
| PhoenixStorybook `:page` and shared story wrapper | Native screen-level example and themed page canvas. | Use current screen/flow catalog pattern; story docs stay outside the Threadline theme wrapper. [VERIFIED: `examples/threadline_phoenix/storybook/screens/coverage/tracked_ready.story.exs:1-29`; `AGENTS.md:200-212,225-232`] |
| Canonical operator journey inventory | Route/job/state/fixture/proof provenance. | Add references for this phase's story and fixture; do not create another registry. [VERIFIED: `examples/threadline_phoenix/e2e/support/operator-journey-inventory.json:511-545`] |

**Installation:** None. No package or dependency change is needed for this phase. The package-legitimacy audit is not triggered. [VERIFIED: `mix.lock:32-34`; `examples/threadline_phoenix/mix.lock:36-43`; scope in `266-CONTEXT.md:7-10`]

### Alternatives Considered

| Instead of | Could use | Tradeoff |
|------------|-----------|----------|
| Shared production presentation plus PhoenixStorybook native stories | Duplicate HEEx or a React/Fablebook story layer | Duplicated rendering would drift from production; React/Fablebook is explicitly outside the approved stack. [VERIFIED: `AGENTS.md:196-212`; `266-CONTEXT.md:21-25`] |
| Existing journey inventory | New catalog registry | A second registry duplicates route/job/state/proof mapping and violates the locked project convention. [VERIFIED: `AGENTS.md:200-212`] |

## Architecture Patterns

### System Architecture Diagram

```mermaid
flowchart LR
  H[Host application policy] --> P[Redaction presenter]
  D[(PostgreSQL trigger catalog)] --> P
  P --> L[Mounted LiveView production presentation]
  F[Deterministic static fixture] --> R[Shared production presentation]
  L --> U[Authorized operator route]
  R --> S[Native PhoenixStorybook screen and state stories]
  U --> M[Mounted ExUnit and route-state proof]
  S --> C[Inventory-linked story documentation and visual review]
```

The pure report builder accepts configured policy and deployed rows; `build/1` is the path that loads configuration and queries the live catalog. Keep static fixtures on the pure builder path, and keep live routing/auth/data claims on mounted owners. [VERIFIED: `lib/threadline/policy/redaction_presenter.ex:20-36,77-107`; `AGENTS.md:200-212`]

### Recommended Project Structure

Use existing boundaries; add only the smallest seam that lets both production LiveView and stories render the same report presentation. [VERIFIED: `lib/threadline/operator_surface/live/policy_redaction_live.ex:111-223`; `examples/threadline_phoenix/storybook/screens/coverage/tracked_ready.story.exs:1-29`]

```text
lib/threadline/operator_surface/live/       # existing LiveView / shared presentation boundary
examples/threadline_phoenix/storybook/screens/redaction/  # native screen/state stories
examples/threadline_phoenix/storybook/user_flows/         # named operator flow guide
examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/fixtures.ex  # deterministic data
examples/threadline_phoenix/e2e/support/operator-journey-inventory.json      # canonical mapping
test/threadline/operator_surface/live/      # mounted configured-schema proof
```

The new paths above are recommendations inferred from existing directories, not claims that redaction story files already exist. [VERIFIED: `examples/threadline_phoenix/storybook/screens/coverage/tracked_ready.story.exs:1`; `examples/threadline_phoenix/storybook/user_flows/_.index.exs:1-11`; `test/threadline/operator_surface/live/policy_redaction_live_test.exs:1-5`]

### Pattern 1: Shared production presentation with deterministic page stories

**What:** Existing `:page` stories declare purpose and static limitations in `doc/0`, then call a production presentation component with an ordinary fixture inside the themed preview wrapper. [VERIFIED: `examples/threadline_phoenix/storybook/screens/coverage/tracked_ready.story.exs:1-29`]

**When to use:** Redaction screen/state examples that should look like production but must not connect to the host database. The UI contract explicitly requires a normal configured/readable example and distinct stories only where operator meaning changes. [VERIFIED: `266-UI-SPEC.md:44-56,128-150`]

The existing source begins with these exact story declarations and aliases; it then assigns `Fixtures.operations_coverage_readiness()` and renders the production component inside HEEx. [VERIFIED: `examples/threadline_phoenix/storybook/screens/coverage/tracked_ready.story.exs:1-5,15-16,25`]

```elixir
use PhoenixStorybook.Story, :page
import ThreadlinePhoenixWeb.Storybook.Wrapper
alias Threadline.OperatorSurface.Live.CoverageLive.Components
alias ThreadlinePhoenixWeb.Storybook.Fixtures
```

Adapt the presentation and fixture to Redaction; do not reuse the Coverage fixture itself. The example above reproduces current source lines rather than proposing Redaction-specific API. [VERIFIED: `examples/threadline_phoenix/storybook/screens/coverage/tracked_ready.story.exs:1-29`]

### Pattern 2: Keep outcome states and proof owners distinct

**What:** Retain different outcomes for configured zero-count categories, no configured policy, unreadable deployment, missing-trigger drift, and invalid schema. The UI contract's exact zero-category helper text is “No redaction drift detected.”, “All configured tables introspected.”, and “No matching deployed policy rows yet.” [VERIFIED: `lib/threadline/operator_surface/live/policy_redaction_live.ex:402-457,529-538`; `.planning/phases/266-understand-and-inspect-redaction-policy/266-UI-SPEC.md:108-115`]

**When to use:** Mounted proof for exact output and route/state behavior; static stories for presentation only. `route.redaction` maps to `job.operator-redaction-inspection`, and the current proof IDs are `proof-redaction-1` and `proof-redaction-2`. [VERIFIED: `examples/threadline_phoenix/e2e/support/operator-journey-inventory.json:511-545`]

### Anti-Patterns to Avoid

- **Changing policy logic to make examples easier:** The presenter has a pure builder for deterministic rows; the SQL/catalog and policy semantics are explicitly outside this phase. [VERIFIED: `lib/threadline/policy/redaction_presenter.ex:30-36,77-107`; `.planning/REQUIREMENTS.md:33-36`]
- **Story claims that exceed static evidence:** No static story establishes authorization, routing, database reads, refresh behavior, focus, or mutations. [VERIFIED: `266-CONTEXT.md:21-30`; `AGENTS.md:200-212`]
- **Using no-config data as zero-count proof:** The mounted no-policy test asserts all four sections say `No configured policy to compare` and refutes the category messages. Add a configured-schema proof case rather than reinterpreting that state. [VERIFIED: `test/threadline/operator_surface/live/policy_redaction_live_test.exs:173-190`]
- **Combining ordinary and canary/stress fixtures:** Existing canaries protect against rendering private values; normal story fixtures must remain plausible and deterministic. [VERIFIED: `266-CONTEXT.md:27-30`; `test/threadline/operator_surface/live/policy_redaction_live_test.exs:405-420`]
- **Broad screenshot review or a second inventory:** Keep the review affected-job scoped and update the canonical inventory. [VERIFIED: `266-CONTEXT.md:21-39`; `AGENTS.md:200-212`]

## Don't Hand-Roll

| Problem | Don't build | Use instead | Why |
|---------|------------|-------------|-----|
| Static report data | Story-side DB query or policy classifier | `RedactionPresenter.build_report/3` with normalized configured tables and fixture deployed rows | It already constructs normalized rows, summary counts and groups; `build/1` is the DB-query path. [VERIFIED: `lib/threadline/policy/redaction_presenter.ex:20-75`] |
| Production fidelity | A second Redaction HEEx implementation | Reuse or minimally extract the existing `PolicyRedactionLive.render/1` presentation and existing UI components | Shared production rendering is a locked choice and the source already owns the labels/status presentation. [VERIFIED: `266-CONTEXT.md:21-25`; `lib/threadline/operator_surface/live/policy_redaction_live.ex:111-223,402-538`] |
| Route/job/story/proof mapping | Parallel story catalog JSON | Existing `operator-journey-inventory.json` | It already maps redaction route, job, source refs, auth and proof owners. [VERIFIED: `examples/threadline_phoenix/e2e/support/operator-journey-inventory.json:511-545`] |
| Keyboard disclosures and row labels | Custom disclosure JS or a second responsive renderer | Existing native `<details>/<summary>`, row headers and responsive table/card rendering | Native semantics and production markup are already present. [VERIFIED: `lib/threadline/operator_surface/live/policy_redaction_live.ex:145-208`; `.planning/phases/266-understand-and-inspect-redaction-policy/266-UI-SPEC.md:117-124`] |

**Key insight:** The main gap is proof/catalog coverage around already-existing copy. A configured report with intentionally empty categories is necessary because a report with no configured tables takes a separate all-empty branch. [VERIFIED: `lib/threadline/operator_surface/live/policy_redaction_live.ex:412-438,529-538`; `test/threadline/operator_surface/live/policy_redaction_live_test.exs:173-190`]

## Project Constraints (from AGENTS.md)

- Preserve the three-layer boundary: capture owns trigger-backed persistence; semantics owns application events; redaction inspection belongs to operations/exploration. Do not conflate AuditTransaction, AuditChange and AuditAction. [VERIFIED: `AGENTS.md:9-27`]
- Preserve generated PostgreSQL triggers installed through host-owned migrations; this phase is read-only and cannot change capture, SQL, public API or route contracts. [VERIFIED: `AGENTS.md:86-94`; `.planning/REQUIREMENTS.md:33-36`]
- Use PhoenixStorybook and Phoenix LiveView/HEEx. Do not introduce React, Fablebook, a speculative adapter, third-party UI registry, or a parallel catalog registry. [VERIFIED: `AGENTS.md:196-212`; `266-UI-SPEC.md:19-25`]
- Use separate native stories for screens/flows and keep story metadata, provenance and operational caveats in PhoenixStorybook docs outside `.threadline-ui`. Static stories must not simulate mounted behavior. [VERIFIED: `AGENTS.md:200-212`]
- Continue in the authoritative nested checkout, preserve unrelated dirty edits and existing service ownership. The checked-in planning artifact must use repository-relative links and omit machine-local identifiers. [VERIFIED: `AGENTS.md:96-104,234-238`; `.planning/STATE.md:62-65`]
- Use approved brand files and current shared components. Keep statuses word-first, status colors secondary, and review the component in both its own story and full task. [VERIFIED: `AGENTS.md:148-165,214-223`; `brand/BRAND.md:11-29,53-67`; `266-UI-SPEC.md:87-124`]
- Keep tests honest, prefer named `mix verify.*` / `mix ci.*` entrypoints where applicable, and do not weaken default test inclusion. [VERIFIED: `AGENTS.md:30-54,78-84`]
- Respect verification stops: preserve first failures, check task-owned DB/ports before app/browser runs, never infer a pass from a timeout, and do not renew consumed attempts/windows. [VERIFIED: `AGENTS.md:56-76`; `.planning/STATE.md:60-65`; `.planning/conventions/research-verification-and-efficiency.md:64-87,113-115`]
- When CSS is changed, compiled styles do not replace the module in an already-running VM; after a real CSS change, restart that Storybook app once and check its live route. For PhoenixStorybook page stories, check saved color-mode selection and the live `html.psb`/`html.psb:dark` class before diagnosing theme behavior. [VERIFIED: `AGENTS.md:225-255`]

## Common Pitfalls

### Pitfall 1: Treating zero rows as no configured policy

**What goes wrong:** A section with a configured table but zero members can be described as if configuration were absent. **Why:** The no-config summary branches on `report.tables == []`; the section helper chooses its no-policy body only when there are no configured tables. **Avoid:** Use a configured-schema report for zero-category assertions and assert the exact heading/count/helper pairing. **Warning sign:** Test setup sets `tables: %{}` yet expects category-specific copy. [VERIFIED: `lib/threadline/operator_surface/live/policy_redaction_live.ex:412-438,529-538`; `test/threadline/operator_surface/live/policy_redaction_live_test.exs:173-190`]

### Pitfall 2: Static story accidentally queries the DB

**What goes wrong:** Story render becomes environment-dependent or falsely implies a live inspection. **Why:** `RedactionPresenter.build/1` loads configured policy and calls `fetch_deployed/2`; `build_report/3` accepts deterministic inputs. **Avoid:** Keep fixtures static and call the report builder only from fixture construction, then render production presentation. **Warning sign:** Story calls presenter `build/1`, a repo, or a live schema discovery helper. [VERIFIED: `lib/threadline/policy/redaction_presenter.ex:20-36,77-107`]

### Pitfall 3: Story documentation is trapped inside the Threadline wrapper

**What goes wrong:** Provenance and operational limits disappear from Storybook's normal presentation. **Avoid:** Put route/job/fixture/proof links and static/read-only limitation into story `doc/0`; keep the themed wrapper around Threadline-rendered UI only. [VERIFIED: `examples/threadline_phoenix/storybook/screens/coverage/tracked_ready.story.exs:7-29`; `AGENTS.md:200-212,225-232`]

### Pitfall 4: E2E runner reaches shared PostgreSQL by default

**What goes wrong:** A browser invocation without explicit DB settings targets port 5432. **Avoid:** Any later authorized E2E invocation must explicitly set `DB_PORT=5433`, check the owner/port first, and honor current no-retry/attempt stops. Do not run during research. **Warning sign:** Running `mix verify.example_browser` with no `DB_PORT`: its wrapper and script default to `5432`. [VERIFIED: `mix.exs:357-369`; `examples/threadline_phoenix/e2e/run-e2e.sh:14-17`; `.planning/STATE.md:60-65`]

### Pitfall 5: Misdiagnosing Storybook theme or stale CSS

**What goes wrong:** Page stories can look dark even when light mode is selected, or an already-running VM can serve previously compiled CSS. **Avoid:** Before diagnosing, inspect selected mode and root class; after CSS changes, compile and restart the existing Storybook once under the project rule, then inspect the affected route. Do not start a duplicate preview. [VERIFIED: `AGENTS.md:225-255`; `.planning/STATE.md:62-64`]

## State of the Art

| Existing approach | Phase 266 approach | Impact |
|-------------------|-------------------|--------|
| Existing production renderer with no native Redaction story/flow coverage | Keep existing renderer, add bounded native stories and canonical inventory refs | Catalog and static presentation improve while mounted proof stays with mounted owners. [VERIFIED: `266-CONTEXT.md:21-30`; `examples/threadline_phoenix/storybook/screens/_.index.exs:1-11`] |
| No-config test covers zero configuration only | Add configured-schema tests for exact zero-category explanations | Proves the category helper branch without changing no-policy meaning. [VERIFIED: `test/threadline/operator_surface/live/policy_redaction_live_test.exs:173-190`; `lib/threadline/operator_surface/live/policy_redaction_live.ex:529-538`] |

**Deprecated/outdated:** None proposed for this phase. No framework or dependency migration is in scope. [VERIFIED: `266-CONTEXT.md:7-10,74-78`]

## Assumptions Log

| # | Claim | Section | Risk if wrong |
|---|-------|---------|---------------|
| — | No unsupported assumptions were needed for the recommended implementation seam; exact state-story grouping remains delegated to planning under the locked rule to separate materially different outcomes. | Architecture Patterns | Planner should keep story grouping within the approved scope. |

## Open Questions

1. **RESOLVED — Which materially different Redaction outcomes merit separate screen/state stories?**
   - What we know: The UI contract requires the ordinary deterministic state and separate no-policy, unreadable, invalid-schema, and refresh-in-flight stories only where operator meaning differs. [VERIFIED: `266-UI-SPEC.md:51-56`]
   - Resolution: Plans 01–02 select six separately named screen outcomes: ordinary configured/readable comparison, missing-trigger drift, partial unreadable deployment, no configured policy, unavailable inspection, and invalid schema. Plan 03 retains the named flow guide. These outcomes differ in operator interpretation or recovery, consistent with delegated story grouping. [VERIFIED: `266-CONTEXT.md:21-25,36-39`; `266-01-PLAN.md`; `266-02-PLAN.md`; `266-03-PLAN.md`]
   - Refresh rationale: No separate refresh-in-flight story is needed: the existing refresh control's transient “Inspecting policy…” feedback does not create a different inspection result. Preserve loading coverage at that control boundary and keep real refresh behavior with mounted owners; a static story must not simulate a request. [VERIFIED: `266-02-PLAN.md`, task “Separate absent policy, unavailable inspection and invalid schema”]

## Environment Availability

| Dependency / service | Required by | Available at research probe | Version / result | Fallback / handling |
|----------------------|-------------|------------------------------|------------------|---------------------|
| Elixir + OTP | Mix compile/test and Phoenix apps | Yes | Elixir `1.17.3`, OTP `27` | Existing project toolchain. [VERIFIED: local `elixir --version` probe; project floor in `mix.exs:38-45`] |
| Node | Example browser runner | Yes | Node `v26.10.0` | Existing runner. [VERIFIED: local `node --version` probe] |
| Isolated PostgreSQL | Mounted DB-backed proof | Yes | `127.0.0.1:5433` accepted connections | Use only this task-owned port; `5432` is prohibited by current state. [VERIFIED: local `pg_isready -h 127.0.0.1 -p 5433` probe; `.planning/STATE.md:60-65`] |
| PhoenixStorybook preview | Requested visual surface | Probe returned `ECONNREFUSED` on `127.0.0.1:4100` | No listener observed during this research probe | Do not start or duplicate during research; reconcile preview ownership/readiness before a later visual review. State still says preserve the current port-4100 preview. [VERIFIED: local TCP probe; `.planning/STATE.md:62-64`] |

The environment probe did not run a test, start an app, or change a service. [VERIFIED: this research session's recorded commands]

## Validation Architecture

Nyquist validation is enabled: `.planning/config.json` contains the exact setting `"nyquist_validation": true`. [VERIFIED: `.planning/config.json:51-54`]

### Test Framework

| Property | Value |
|----------|-------|
| Framework | ExUnit for root/mounted tests; example app ExUnit story contracts; Playwright for existing example route-state owner. [VERIFIED: `test/threadline/operator_surface/live/policy_redaction_live_test.exs:49-60`; inventory `:511-545`] |
| Config | Existing Mix project and example E2E infrastructure; no new framework/config needed. [VERIFIED: `mix.exs`; `examples/threadline_phoenix/mix.exs:62-81`] |
| Focused mounted command | `mix test test/threadline/operator_surface/live/policy_redaction_live_test.exs` — proposed owner, not run during research. [VERIFIED: `AGENTS.md:39-42`; test file exists] |
| Story contract command | `cd examples/threadline_phoenix && mix test test/threadline_phoenix_web/storybook_stories_test.exs` — proposed owner, not run during research. [VERIFIED: existing test source was inspected this session; project command convention at `AGENTS.md:39-42`] |
| Browser owner | Existing redaction cases in `examples/threadline_phoenix/e2e/tests/operator-route-states.spec.ts`; run only within existing limits and with explicit `DB_PORT=5433`. [VERIFIED: inventory `:527-529`; `mix.exs:357-369`; `run-e2e.sh:14-17`] |

### Phase Requirements → Test Map

| Req ID | Behavior | Test type | Automated owner / command | Exists? |
|--------|----------|------------|---------------------------|---------|
| RED-01 | Copy establishes current configured/deployed comparison and inspection limits, distinct from empty/error states | Mounted render assertions + bounded copy review | `mix test test/threadline/operator_surface/live/policy_redaction_live_test.exs` | Existing renderer assertions; direct zero-copy pairings required. [VERIFIED: test `:326-420`; UI-SPEC `:44-56`] |
| RED-02 | Production-rendered native story with ordinary deterministic fixture and meaningful state distinctions | Story contract + affected story visual review | Example `storybook_stories_test.exs` | Existing generic story contract; Redaction story/fixture assertions to add. [VERIFIED: `examples/threadline_phoenix/storybook/screens/coverage/tracked_ready.story.exs:1-29`; story contract file inspected this session] |
| RED-03 | Named read-only flow guide linked to canonical route/job/fixture/proof inventory | Story contract / inventory reference check | Example `storybook_stories_test.exs` | Existing inventory and flow catalog; Redaction refs/story to add. [VERIFIED: inventory `:511-545`; `storybook/user_flows/_.index.exs:1-11`] |
| RED-04 | Exact configured-schema zero-count copy while preserving auth/no-policy/unreadable/invalid/no-leak proof | Mounted LiveView integration | `mix test test/threadline/operator_surface/live/policy_redaction_live_test.exs` | Owners exist; configured-schema zero-count case not yet present. [VERIFIED: `test/threadline/operator_surface/live/policy_redaction_live_test.exs:173-190,314-324,405-420,449-457,502-517`] |
| RED-05 | Light/dark, keyboard, labels/focus, accessible non-color status, responsive layout and complete task | Bounded mounted/browser and visual review | Existing redaction route-state Playwright owner plus reviewed Storybook task at specified widths/modes | Owner mapped; no current fresh execution is claimed. Visual review scope is 390×844 and 1440×900 with 1280px card/table breakpoint. [VERIFIED: `266-UI-SPEC.md:117-150`; inventory `:527-544`] |

### Sampling Rate

- During implementation, prefer the affected mounted and story-contract owners; do not add broad catalog screenshot work. This matches the project's cheapest-boundary-first verification guidance. [VERIFIED: `.planning/conventions/research-verification-and-efficiency.md:64-84`; `266-CONTEXT.md:32-39`]
- Browser verification must use explicit `DB_PORT=5433`; the wrapper otherwise defaults to `5432`. Preserve all consumed no-retry and foreground/browser limits. [VERIFIED: `mix.exs:357-369`; `run-e2e.sh:14-17`; `.planning/STATE.md:60-65`]
- This research did not run tests or start apps. Current v1.54 phase checks remain unexecuted. [VERIFIED: `.planning/STATE.md:39-41`]

### Wave 0 Gaps

- [ ] Add configured-schema zero-count mounted assertions with exact headings/counts and three helper strings; keep current no-policy case intact. [VERIFIED: `test/threadline/operator_surface/live/policy_redaction_live_test.exs:173-190`; UI-SPEC `:108-115`]
- [ ] Add Redaction screen/state and `operator_redaction_inspection` flow stories, plus story/fixture source refs in the existing canonical inventory. [VERIFIED: `266-UI-SPEC.md:51-56`; inventory `:511-545`]
- [ ] Add bounded story-catalog contract coverage for story docs, renderer reuse and inventory links; follow existing actor/operation contracts. [VERIFIED: existing story contract source was inspected this session; `AGENTS.md:200-212`]

## Security Domain

Security guidance is limited to the phase's existing host authorization, schema input, error rendering and redaction-data boundaries; this is not an ASVS compliance claim. OWASP ASVS identifies relevant verification families for authentication, session management, access control, input validation, error handling/logging and data protection. [CITED: https://devguide.owasp.org/en/03-requirements/05-asvs/; https://asvs.owasp.org/]

### Applicable ASVS Categories

| ASVS category | Applies | Phase control |
|---------------|---------|---------------|
| V2 Authentication | Yes, inherited | Preserve host-authenticated route and do not imply Storybook proves access control. [VERIFIED: inventory `:527-535`; `266-CONTEXT.md:21-30`] |
| V3 Session Management | Yes, inherited | Keep interactive behavior with mounted LiveView/browser owners; static rendering does not establish session behavior. [VERIFIED: `AGENTS.md:200-212`] |
| V4 Access Control | Yes | Retain admin-only host authorization owner. [VERIFIED: inventory `:527-535`; mounted setup `test/.../policy_redaction_live_test.exs:25-42,314-324`] |
| V5 Validation / sanitization | Yes | Preserve schema validation and invalid-schema recovery; do not accept static fixture strings as validation proof. [VERIFIED: `lib/threadline/operator_surface/live/policy_redaction_live.ex:39-70,252-273,390-400`] |
| V7 Error Handling and Logging | Yes | Keep unavailable and unreadable outcomes distinct; never render private DB diagnostics or canary values. [VERIFIED: `lib/threadline/operator_surface/live/policy_redaction_live.ex:402-408`; mounted tests `:192-220,405-420`] |
| V8 Data Protection | Yes | Preserve no-leak canaries, ordinary fixture separation, and narrow scope sentence; make no historical scrub/export/compliance claims. [VERIFIED: `266-CONTEXT.md:27-30,68-78`; `test/threadline/operator_surface/live/policy_redaction_live_test.exs:405-420`] |
| V6 Cryptography | No new control in scope | No cryptographic feature or key handling changes are planned. [VERIFIED: phase boundary in `.planning/REQUIREMENTS.md:33-36`] |

### Known Threat Patterns

| Pattern | STRIDE | Mitigation / proof boundary |
|---------|--------|-----------------------------|
| Confusing static story with an authorized live inspection | Spoofing / Elevation of Privilege | Mark story read-only/static; preserve mounted admin-only authorization. [VERIFIED: `AGENTS.md:200-212`; inventory `:527-535`] |
| Invalid schema or DB outage displayed as a match | Tampering / Information Disclosure | Preserve schema validation; keep unavailable/error status, retry copy, and no-leak assertions. [VERIFIED: `lib/threadline/operator_surface/live/policy_redaction_live.ex:252-273,390-408`; mounted test `:192-220,449-457`] |
| Trigger SQL or sensitive canary value appears in story/render | Information Disclosure | Use ordinary fixture data; keep existing canaries separate and assert they do not appear. [VERIFIED: `266-CONTEXT.md:27-30`; mounted test `:405-420`] |

## Sources

### Primary (HIGH confidence)

- `266-CONTEXT.md`, `266-UI-SPEC.md`, `.planning/REQUIREMENTS.md`, `.planning/STATE.md` — approved scope, exact copy, visual contract, requirements and current stops.
- `PolicyRedactionLive`, `RedactionPresenter`, mounted ExUnit owner, Storybook patterns and `operator-journey-inventory.json` — implementation seams and proof ownership.
- `AGENTS.md`, `.planning/conventions/research-verification-and-efficiency.md`, `brand/BRAND.md`, `brand/brand.json`, `brand/assets/README.md` — project, research/verification and brand rules.

### Secondary (MEDIUM confidence)

- [OWASP ASVS overview](https://asvs.owasp.org/) and [OWASP ASVS Developer Guide](https://devguide.owasp.org/en/03-requirements/05-asvs/) — security category framing only; not a claim of conformance.
- [WCAG 2.2 Focus Visible](https://www.w3.org/WAI/WCAG22/Understanding/focus-visible), [Use of Color](https://www.w3.org/WAI/WCAG22/Understanding/use-of-color.html), and [Reflow](https://www.w3.org/WAI/WCAG22/Understanding/reflow) — external standards references corresponding to the approved keyboard, color-independent and responsive contract.
- [PhoenixStorybook setup guide](https://github.com/phenixdigital/phoenix_storybook/blob/main/guides/setup.md) — general story/folder documentation; local 1.2.0 examples govern exact project API patterns.

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH — locked dependency versions and project support floor were read from root/example source.
- Architecture: HIGH — source, pure report builder, mounted owner, story examples, and canonical inventory were inspected directly.
- Pitfalls: HIGH — grounded in existing branch behavior, explicit safety stops, and the recorded DB-port defaults.
- Accessibility/security references: MEDIUM — official primary sources support the review categories; the phase itself does not claim certification.

**Research date:** 2026-11-20  
**Valid until:** 2026-12-20 for repository architecture; external standards links should be rechecked if the contract changes.
