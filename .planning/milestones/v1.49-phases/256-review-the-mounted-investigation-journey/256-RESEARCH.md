# Phase 256: Review the Mounted Investigation Journey - Research

**Researched:** 2026-11-15  
**Domain:** Phoenix LiveView journey verification and source-bound UI evidence  
**Confidence:** HIGH for repository ownership and existing proof boundaries; MEDIUM for the recommended test/evidence-tool extensions.

<user_constraints>
## User Constraints (from approved phase scope)

Keep the existing mounted Home → Timeline → Transaction → History drawer → Row history journey; prove route/query/return/focus intact; run focused keyboard/accessibility and responsive checks for changed owners; capture matched visual evidence bound to revision, route/state, ordinary fixture, container, viewport, theme and zoom; independent whole-task review with limits. No new dependency or CI job; no giant matrix; cheap static consistency checks first. Do not launch tests, app, server, browser, database, or CI, and do not change source during research.
</user_constraints>

## Summary

Phase 256 should join the existing proofs around the ordinary Acme #4521 scenario, not build a new route harness or change product behavior. The mounted owner closest to the approved work is the seeded `Acme 4521 whole investigation` case in `operator-earned-flows.spec.ts`: it resolves real seeded transaction and row IDs, checks the committed Timeline query, inspects the transaction and history drawer, and returns through supported UI links. The companion `operator-timeline-investigation-flow.spec.ts` has a Home-starting case, but it creates a random synthetic post and stops at Transaction. In the named owners inspected, no one test proves the full approved Home → Timeline → Transaction → History drawer → Row history route for the ordinary #4521 fixture. Keep this as a material, test-only coverage gap in the plan.

**Primary recommendation:** Extend the existing seeded #4521 browser owner with the Home → Timeline entry and the first-class Row history step after the transaction-origin drawer; retain its dynamic IDs and exact query/return assertions. Pair it with the current row-history keyboard/accessibility owner and one focused Storybook content-reflow check. Reuse the investigation capture pair only after closing its known evidence gaps: it currently has no Home checkpoint and records browser zoom as `"unverified"`; capture-region geometry should also be explicit. Keep the work in existing E2E and capture owners. Do not add dependencies, CI jobs, product routes, API changes, or a broad viewport/state matrix. [VERIFIED: examples/threadline_phoenix/e2e/tests/operator-earned-flows.spec.ts:129-161,252-357; examples/threadline_phoenix/e2e/tests/operator-timeline-investigation-flow.spec.ts:671-727; examples/threadline_phoenix/e2e/support/operator-investigation-pair.ts:135-155,533-560,715-741]

The route macro already owns the supported LiveView URLs, and `RowHistoryLive` owns query parsing and return paths while `RowHistoryComponent` owns the drawer, snapshot updates, and Repo-backed reads. Preserve these boundaries. Existing Storybook and static component evidence cannot stand in for mounted route, query, focus, or database behavior. [VERIFIED: lib/threadline/operator_surface/router.ex:68-89; lib/threadline/operator_surface/live/row_history_live.ex:23-44,82-99; lib/threadline/operator_surface/live/row_history_component.ex:31-60,121-151]

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| VERIFY-01 | The existing mounted Home → Timeline → Transaction → History drawer → Row history journey continues to prove the supported route, query, return and focus behavior after visual changes; static Storybook examples make no claim to prove those behaviors. | Extend the seeded #4521 mounted owner to cover the Home entry and first-class row route; use the existing drawer focus and Timeline safe-return owners as focused independent checks. |
| EVIDENCE-01 | Changed owners have focused keyboard/accessibility and responsive checks, and matched visual evidence is attributable to the source revision, route/state, fixture, container, viewport, theme and zoom; the review records findings and explicit proof limits without claiming human comprehension. | Reuse the current Storybook geometry and investigation pair owners, adding only selected story-content checks, missing evidence identity fields, and independent review bound to the final source/capture artifacts. |
</phase_requirements>

Both requirement descriptions are quoted verbatim from `REQUIREMENTS.md`. [VERIFIED: .planning/REQUIREMENTS.md:24-25]

## Project Constraints (from AGENTS.md)

- Keep the existing capture, semantics, and exploration/operations ownership separate; an `AuditTransaction` groups row changes, while an `AuditAction` names a semantic event. [VERIFIED: AGENTS.md:17-36]
- Use Phoenix LiveView/HEEx and PhoenixStorybook in the example/dev/test boundary. Keep the supported behavior/API stable, use the canonical route/job inventory, and preserve ordinary fixture data separately from stress cases. [VERIFIED: AGENTS.md:149-162]
- Keep the approved production components and host-owned authorization boundary. This phase does not authorize new login or authorization APIs, route behavior, or database behavior. [VERIFIED: AGENTS.md:149-162; lib/threadline/operator_surface/router.ex:7-10,26-42]
- Automate verification and use independent agent review for bounded judgment; no maintainer UAT is needed for behavior that existing automation can prove. [VERIFIED: AGENTS.md:93-98; .planning/phases/255-storybook-the-core-investigation/255-VALIDATION.md:68,81]
- Add no dependency, CI job, duplicate inventory, or giant screenshot matrix. Use named `mix verify.*` / `mix ci.*` entrypoints and keep automated runs in managed background sessions. [VERIFIED: AGENTS.md:72,157-164]
- Keep source/capture identities and failure limits intact; do not treat a stale receipt or a zero-case selection as a pass. The current pair schema explicitly records `browserZoom: "unverified"`. [VERIFIED: AGENTS.md:64-68; examples/threadline_phoenix/e2e/support/operator-investigation-pair.ts:145,854-858]

## Architectural Responsibility Map

| Capability | Primary Tier | Secondary Tier | Rationale |
|------------|-------------|----------------|-----------|
| Route registration and authorization callback application | API / Backend | Frontend Server (SSR) | The route macro registers LiveViews, while the host owns the authorization and query-scope callbacks. [VERIFIED: lib/threadline/operator_surface/router.ex:7-10,26-42,68-89] |
| Timeline filter state and supported row/transaction links | Frontend Server (SSR) | Browser / Client | LiveView parses and renders committed URL state; the browser exercises form submission and navigation. [VERIFIED: lib/threadline/operator_surface/live/row_history_live.ex:23-44; examples/threadline_phoenix/e2e/tests/operator-earned-flows.spec.ts:149-180,291-299] |
| Row-history/as-of query and safe return | Frontend Server (SSR) | Database / Storage | `RowHistoryLive` reads path/query state and builds history/close paths; the component queries row history and snapshots through the configured Repo and scope. [VERIFIED: lib/threadline/operator_surface/live/row_history_live.ex:23-44,82-99; lib/threadline/operator_surface/live/row_history_component.ex:31-60,121-151] |
| Keyboard and focus evidence | Browser / Client | Frontend Server (SSR) | Browser input and DOM focus assertions observe the mounted LiveView response and patches. [VERIFIED: examples/threadline_phoenix/e2e/tests/operator-accessibility.spec.ts:919-952,1054-1058] |
| Responsive Storybook composition and visual evidence | Browser / Client | CDN / Static | The static story reuses production renderers and styles; Playwright measures its actual preview/container geometry and captures selected route states. [VERIFIED: examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts:89-207; examples/threadline_phoenix/e2e/support/operator-investigation-pair.ts:576-640] |

The router and row-history ownership descriptions are grounded in the route declarations and component call chain. [VERIFIED: lib/threadline/operator_surface/router.ex:68-89; lib/threadline/operator_surface/live/row_history_live.ex:23-44,82-99; lib/threadline/operator_surface/live/row_history_component.ex:31-60]

## Standard Stack

Use the repository's existing stack and locks; this phase installs or upgrades nothing.

| Existing tool | Purpose in this phase | Why it remains the standard |
|---------------|----------------------|-----------------------------|
| Phoenix LiveView / HEEx | Mounted operator routes, filters, transaction detail, row history, and focus lifecycle | These are the production route and renderer owners; route/query behavior must be checked while mounted. [VERIFIED: lib/threadline/operator_surface/router.ex:68-89; lib/threadline/operator_surface/live/row_history_live.ex:23-99] |
| Ecto / PostgreSQL | Seeded Acme #4521 rows and transaction evidence | The ordinary fixture and dynamically resolved database identities are the canonical behavior source. [VERIFIED: examples/threadline_phoenix/e2e/tests/operator-earned-flows.spec.ts:129-180; examples/threadline_phoenix/e2e/support/operator-investigation-pair.ts:243-266] |
| Playwright (`@playwright/test`) | Mounted journey, keyboard/accessibility, responsive, and visual observations | The named E2E owners already drive the supported routes and capture browser evidence. [VERIFIED: examples/threadline_phoenix/e2e/tests/operator-earned-flows.spec.ts:129-161; examples/threadline_phoenix/e2e/tests/operator-accessibility.spec.ts:891-952] |
| Mix aliases | Formatting, focused E2E, and required repository gates | The project requires named verification entrypoints. [VERIFIED: AGENTS.md:72; mix.exs:131,161,357-372] |

The existing imports and aliases are explicit in the test and Mix sources: `import { expect, Page, test } from "@playwright/test"`, `"verify.example_browser": &verify_example_browser/1`, and `"verify.format": ["format --check-formatted"]`. [VERIFIED: examples/threadline_phoenix/e2e/tests/operator-transaction-evidence.spec.ts:1; mix.exs:131,161,357-372]

**Installation:** None. No package audit is required because this phase adds no package. [VERIFIED: .planning/REQUIREMENTS.md:38]

## Architecture Patterns

### Existing route and owner pattern

The router macro is the canonical owner. Keep the test flow on these mounted routes and follow the links emitted by the real renderers:

> `live("/", StartLive, :index)`  
> `live("/timeline", TimelineLive, :index)`  
> `live("/rows/:table/:record_id", RowHistoryLive, :show)`  
> `live("/transactions/:id", TransactionLive, :show)`  
> `live("/transactions/:id/history/:table/:record_id", TransactionLive, :history)`

[VERIFIED: lib/threadline/operator_surface/router.ex:73-88]

Use the seeded case as the ordinary fixture owner. Its current exact values are `"walk-acme-4521-close"`, `"ticket_replies"`, and the test title `"Acme 4521 whole investigation"`; it builds the `from`, `to`, `table`, and `correlation_id` query, resolves the transaction and row identities at runtime, and expects the query restored on return. [VERIFIED: examples/threadline_phoenix/e2e/tests/operator-earned-flows.spec.ts:18-31,129-161,171-180,291-299]

### Existing proof owners and the smallest useful checks

| Claim | Existing owner | Use in Phase 256 |
|-------|----------------|------------------|
| Seeded ordinary journey and supported return | `operator-earned-flows.spec.ts` — `"Acme 4521 whole investigation"` | Extend this one owner to start at `/audit`, follow its Timeline link, apply the same canonical query, then after the transaction-origin history drawer continue into first-class row history and return to the same Timeline query. Preserve runtime-resolved row and transaction IDs. [VERIFIED: examples/threadline_phoenix/e2e/tests/operator-earned-flows.spec.ts:129-161,252-357] |
| Home entry pattern | `operator-timeline-investigation-flow.spec.ts` — `"starts at Home, applies a Timeline query, and opens its transaction"` | Reuse only its interaction pattern. It calls `createCorrelatedPost` and `/api/posts`, so it is synthetic evidence and cannot replace the seeded #4521 case. [VERIFIED: examples/threadline_phoenix/e2e/tests/operator-timeline-investigation-flow.spec.ts:48-64,671-727] |
| Drawer semantics and visible focus | `operator-accessibility.spec.ts` — `"keeps row-history drawer dialog semantics and visible focus"` | Keep this exact focused keyboard owner. It checks dialog semantics, initial focus, focus through `as_of` patches, Escape close, and return to the triggering row-history link. [VERIFIED: examples/threadline_phoenix/e2e/tests/operator-accessibility.spec.ts:891-952,1054-1058] |
| Timeline query, first-class row route, and safe return | `operator-earned-flows.spec.ts` — `"Timeline-origin row history preserves committed filters and safe return"` | Keep as the separate route-state check unless the seeded case fully subsumes the same assertions. It verifies `origin=timeline`, filter retention, as-of query, and close to Timeline. [VERIFIED: examples/threadline_phoenix/e2e/tests/operator-earned-flows.spec.ts:447-497] |
| Story content reflow at its special shell breakpoint | `operator-storybook.spec.ts` — `"Acme #4521 transaction preview uses full Storybook content width at the shell breakpoint"` | Extend the existing selected case to assert the four Phase 255 backstops on inner content, not only wrapper width. Use 320px plus the existing 767/768/769px boundary checks. Do not add a broad Storybook viewport matrix. [VERIFIED: examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts:89-207; .planning/phases/255-storybook-the-core-investigation/255-UI-SPEC.md:164-178] |
| Matched ordinary-fixture captures | `operator-investigation-pair.ts`, called by the seeded journey | Reuse its materialization and source custody after updating only the selected evidence fields/capture states needed for Phase 256. Do not overwrite or promote an old Phase 250 receipt. [VERIFIED: examples/threadline_phoenix/e2e/support/operator-investigation-pair.ts:243-266,676-808] |

The separate Home test's exact title and fixture setup are `"starts at Home, applies a Timeline query, and opens its transaction"` and `const proof = await createCorrelatedPost(page);`; it posts to `"/api/posts"`. [VERIFIED: examples/threadline_phoenix/e2e/tests/operator-timeline-investigation-flow.spec.ts:48-64,671-727]

The seeded case currently begins with `const timelineUrl = investigationSearch(); await page.goto(timelineUrl);` rather than visiting Home. Its after path checks the restored Timeline URL and values, but does not then open the first-class `/audit/rows/...` route. [VERIFIED: examples/threadline_phoenix/e2e/tests/operator-earned-flows.spec.ts:149-161,252-299]

### Source-bound visual evidence

Use the existing investigation-pair owner as the basis for the matched before/after review. It already binds source-head/source-file identities, app process/port, selected database and materialization, route and state, browser, viewport/DPR, theme, served assets, screenshot bytes, and dark/light captures. It captures `.threadline-ui` and `#tl-main` regions. [VERIFIED: examples/threadline_phoenix/e2e/support/operator-investigation-pair.ts:95-102,124-155,172-207,576-640,771-808]

It is not yet sufficient for the approved evidence contract: its browser condition hardcodes `browserZoom: "unverified"` and 1280×900 at DPR 1, and the checkpoint set contains transaction, ticket-prior history, reply history, and returned Timeline states but no Home state or first-class row route. Add only the needed selected-state captures and measured capture-region bounds. Record and verify actual zoom with the existing isolated tab-zoom helper; it currently exposes `setAndReadTabZoom` and verifies `zoomFactor` is `2`. Update pair matching/validation to compare the new fields across halves. [VERIFIED: examples/threadline_phoenix/e2e/support/operator-investigation-pair.ts:135-155,533-560,715-741,854-858; examples/threadline_phoenix/e2e/support/operator-tab-zoom.ts:12-16,51-74]

Keep the ordinary seeded DB materialization as the fixture identity; the pair validates the selected action, transaction, two changes, actor, timestamps, and hashes before writing evidence. Keep the screenshot boundary explicit as the shell and main-content regions and include their measured rectangles alongside route/state and zoom. The evidence review must remain explicit that agent visual judgment does not prove human comprehension. [VERIFIED: examples/threadline_phoenix/e2e/support/operator-investigation-pair.ts:243-266,608-640,1070-1127; .planning/REQUIREMENTS.md:25]

### Recommended project structure

No new source directory. Keep any journey extension in the existing `operator-earned-flows.spec.ts`, story geometry/content assertions in `operator-storybook.spec.ts`, and paired capture metadata/validation in `operator-investigation-pair.ts`. This keeps the current ownership model and avoids a parallel registry. [VERIFIED: AGENTS.md:157-164; examples/threadline_phoenix/e2e/tests/operator-earned-flows.spec.ts:1-14; examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts:1-10; examples/threadline_phoenix/e2e/support/operator-investigation-pair.ts:715-743]

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Host auth and organization scope | A fake login, browser-only gate, or a second permission layer in the test | The example router's existing auth/scope callbacks and mounted operator login | Threadline's router explicitly says the host owns authentication and authorization. |
| Query/return semantics | A test-only route generator or manually reconstructed success state | Existing LiveView links and current query parsing/return owners | The real route and row-history code owns these transitions. |
| Runtime row/transaction IDs | Fixed test IDs | IDs parsed from the actual transaction and row-history link or selected DB materialization | The fixture resolves generated IDs dynamically. |
| Capture identity/custody | New screenshot folder format or custom baseline manifest | `operator-investigation-pair` and `operator-browser-evidence` custody helpers | Existing helpers validate source, selected fixture, browser artifacts, containment, and sensitive-data leakage. |
| Accessibility automation | A new accessibility package or static-only surrogate | The current Playwright accessibility and keyboard owners | They already assert dialog semantics, focus visibility, and keyboard operations against mounted LiveView. |

The host-owned boundary is documented in `Router` as: `"A host pipe_through remains responsible for middleware such as authentication, sessions and CSRF, but does not establish Threadline authorization."` [VERIFIED: lib/threadline/operator_surface/router.ex:7-10]

## Common Pitfalls

1. **Counting split coverage as the whole journey.** The ordinary seeded test starts on Timeline; the Home-starting flow uses a synthetic post and ends on Transaction. Add the missing entry/route steps to the seeded owner before claiming VERIFY-01. [VERIFIED: examples/threadline_phoenix/e2e/tests/operator-earned-flows.spec.ts:149-161; examples/threadline_phoenix/e2e/tests/operator-timeline-investigation-flow.spec.ts:671-727]
2. **Calling static story evidence live behavior.** The Phase 255 UI contract explicitly says Storybook does not prove authentication, database resolution, route/query behavior, navigation, focus, or accessibility. Keep its inner responsive assertions separate from mounted acceptance. [VERIFIED: .planning/phases/255-storybook-the-core-investigation/255-UI-SPEC.md:144-154]
3. **Treating wrapper geometry as content reflow.** The current Storybook breakpoint test measures the preview root/container; the Phase 255 contract leaves title, metadata, operation/value visibility, and wrapping to Phase 256. Measure these inner content owners directly at the selected narrow and breakpoint widths. [VERIFIED: examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts:89-207; .planning/phases/255-storybook-the-core-investigation/255-UI-SPEC.md:164-178]
4. **Reusing synthetic or broad evidence.** The generic timeline and transaction evidence cases create synthetic `posts`; the route-capture evidence owner covers an inventory-wide 1280/768/375 pass. Use them only for their separate claims, not the ordinary #4521 journey or a focused changed-owner review. [VERIFIED: examples/threadline_phoenix/e2e/tests/operator-timeline-investigation-flow.spec.ts:48-64,671-727; examples/threadline_phoenix/e2e/tests/operator-transaction-evidence.spec.ts:38-78,130-160; examples/threadline_phoenix/e2e/tests/operator-page-capture.spec.ts:374-405]
5. **Mislabeling zoom or capture regions.** The current paired capture explicitly says zoom is unverified. A 1280 CSS-pixel viewport or `zoom: 1` compatibility field is not real browser-zoom evidence. Record the exact zoom readback and each screenshot region's selector/bounds, then require matching conditions. [VERIFIED: examples/threadline_phoenix/e2e/support/operator-investigation-pair.ts:533-560,608-640,854-858]
6. **Running a broad matrix or trusting zero-case success.** List each selected Playwright case before execution, require exactly the requested declaration, use the existing desktop project/retries-disabled focused runner, and preserve output/exit receipts. Run the cheap format, fixture, and route-inventory consistency checks first. [VERIFIED: .planning/ROADMAP.md:62-70; .planning/phases/255-storybook-the-core-investigation/255-01-PLAN.md; AGENTS.md:63-74]

## Code Examples

### Keep the mounted drawer query and return path observable

The existing owner builds the expected route from the rendered link, asserts the mounted URL, checks LiveView connectivity, and then asserts exact return context. Preserve this shape when joining the complete flow:

```typescript
const expectedHistoryUrl = new URL(rowHistoryHref, page.url());
await page.keyboard.press("Enter");
await expect(page).toHaveURL(expectedHistoryUrl.toString());
await expect(page.locator("[data-phx-main]")).toHaveClass(/phx-connected/);
```

The literal code is copied from the existing keyboard drawer test; it verifies the route and mounted connection rather than a simulated state. [VERIFIED: examples/threadline_phoenix/e2e/tests/operator-accessibility.spec.ts:919-935]

### Existing selected runner shape

`mix verify.example_browser` forwards selected arguments to `e2e/run-e2e.sh`; use its named alias for execution, with a direct installed-binary `--list` check first. An exact selected case is safer than executing the full route/viewport suite for this scope. [VERIFIED: mix.exs:357-372; .planning/phases/255-storybook-the-core-investigation/255-01-PLAN.md]

## Validation Architecture

`workflow.nyquist_validation` is enabled in `.planning/config.json`, so retain a requirements-to-proof map. The checks below are planning recommendations only; no test, app, server, browser, database, or CI command was run during this research.

| Req ID | Behavior | Test Type | Recommended Automated Check | Owner / Notes |
|--------|----------|-----------|-----------------------------|---------------|
| VERIFY-01 | Complete ordinary #4521 Home → Timeline → Transaction → History drawer → Row history journey, preserving query, return, and focus | Mounted integration | First list the exact case, then run `mix verify.example_browser operator-earned-flows.spec.ts --grep "Acme 4521 whole investigation" --project=desktop-chromium --retries=0` | Extend the existing seeded owner; retain dynamic row/transaction IDs. Add Home entry and first-class row route. Confirm list selects exactly one case. |
| VERIFY-01 | Drawer/dialog semantics, keyboard focus, as-of patch stability, Escape return to trigger | Accessibility integration | `mix verify.example_browser operator-accessibility.spec.ts --grep "keeps row-history drawer dialog semantics and visible focus" --project=desktop-chromium --retries=0` | Existing mounted owner; use as a focused companion, not a substitute for the canonical journey. |
| EVIDENCE-01 | #4521 story title/metadata/operations/selected values remain visible and wrap without clipping at narrow width and around the 768px shell transition | Responsive component check | Extend the existing Storybook geometry case; select it with `node_modules/.bin/playwright test --list operator-storybook.spec.ts --grep "Acme #4521 transaction preview uses full Storybook content width at the shell breakpoint" --project=desktop-chromium --retries=0`, then run that exact case via `mix verify.example_browser operator-storybook.spec.ts --grep "Acme #4521 transaction preview uses full Storybook content width at the shell breakpoint" --project=desktop-chromium --retries=0` | Use 320px and existing 767/768/769px geometry points. Assert inner content visibility/overflow too; current owner only establishes container width. |
| EVIDENCE-01 | Matched screenshot and observation custody across the selected ordinary scenario | Evidence capture + independent review | Reuse the existing paired-capture owner, extended for actual zoom and the selected Home/row-route states; compare pair identities and review binding after capture | Keep revision, served/test source, fixture hashes, route/state, exact screenshot region, viewport/DPR, theme, and measured browser zoom bound together. |

Start with `mix verify.format`, then the existing focused Storybook render/fixture contract and the current route-inventory consistency contract. Next run selected-case list checks, then the Storybook content check, canonical seeded mounted journey, and focused accessibility owner. Capture matched evidence from the same ordinary fixture identity and only after source is frozen; dispatch the independent whole-task review against those final capture hashes. Run existing named repository gates required by the phase workflow after focused owners; add no CI job or broad screenshot matrix. The Phase 255 validation confirms that the existing format, focused Storybook ExUnit, inventory assertion, and selected Storybook browser runner are already used as distinct proof stages. [CITED: .planning/phases/255-storybook-the-core-investigation/255-VALIDATION.md:43-55]

### Wave 0 gaps

- Extend the seeded browser test to cover the missing Home entry and first-class row route using the existing ordinary fixture.
- Extend the Storybook responsive assertion from wrapper geometry to the four declared inner-content backstops.
- Extend paired-capture schema/validation to bind actual zoom and screenshot-region geometry, and capture the missing selected route states.
- Preserve the independent review artifact's explicit findings and proof limits; `assertInvestigationReview` checks custody/identity, not the quality of reviewer judgment. [VERIFIED: examples/threadline_phoenix/e2e/support/operator-investigation-pair.ts:1112-1134]

## Security Domain

No new endpoint, authorization behavior, session flow, database operation, or dependency is authorized. Keep the example host's existing login and scope enforcement active during mounted checks. [VERIFIED: lib/threadline/operator_surface/router.ex:7-10,26-42]

| ASVS Category | Applies | Existing control / Phase 256 handling |
|---------------|---------|--------------------------------------|
| V2 Authentication | Yes | Use the existing authenticated example-host flow; do not emulate auth in the story. |
| V3 Session Management | Yes | Preserve the host's existing browser/session pipeline and mounted LiveView checks. |
| V4 Access Control | Yes | Keep `authorize_fn` and query-scoping behavior host-owned; don't infer authorization from a static render. |
| V5 Input Validation | Yes | Preserve the supported Timeline query and row-history `as_of` parsing/return behavior; assert unsupported URL state is not introduced. |
| V6 Cryptography | No new cryptographic behavior | No cryptographic code or credentials are changed by this phase. |

| Threat Pattern | STRIDE | Standard Mitigation |
|---------------|--------|---------------------|
| Query/route spoofing or dropped context | Tampering | Assert exact path and query on entry/return using the mounted link targets and canonical fixture. |
| Wrong or stale runtime source/capture | Tampering | Require current source identity, app listener/checkout identity, fixture/materialization hashes, and exact pair comparison. |
| Private fixture data appearing in screenshots/DOM | Information disclosure | Retain the capture helper's redaction-canary checks; show only `[REDACTED]` for the private note marker. |

## Environment Availability

No environment was started or probed during this research. The existing browser path requires the example Mix app, the locked Playwright/Chromium toolchain, and a dedicated local test database. Phase 255 records the prior toolchain receipt as Elixir/Mix 1.17.3, OTP 27.3.4.15, Node 22.14.0, npm 10.9.2, and PostgreSQL 15.17; that receipt also says its isolated database cluster was stopped after verification. Recheck required tools, cache access, DB capacity/ownership, and current capture-harness preconditions before the approved execution phase. [CITED: .planning/phases/255-storybook-the-core-investigation/255-VALIDATION.md:50]

| Dependency | Required By | Available | Version | Fallback |
|------------|------------|-----------|---------|----------|
| Mix/Elixir and example deps | format, focused ExUnit, and browser runner | Prior receipt only; not re-probed | Prior receipt above | None for the canonical checks |
| Node/Playwright/Chromium | case list, mounted browser, screenshots, zoom | Prior receipt only; not re-probed | Prior receipt above | None for the canonical browser evidence |
| Task-owned local PostgreSQL | seeded mounted investigation | Not checked or started in this research | Prior receipt reported 15.17 | No substitute for the canonical seeded DB proof |

## Assumptions Log

No assumed domain, API, package, or compatibility facts. Recommendations are bounded implementation judgments over the inspected owners; no maintainer confirmation is needed to plan the approved scope.

## Open Questions — RESOLVED

1. **RESOLVED — Measured zoom:** The existing pair pins viewport/DPR and labels browser zoom unverified; the current tab-zoom helper only accepts a measured factor of `2`. Planning decision: record actual zoom with the selected screenshot conditions and include it in the pair comparator, using the helper with the smallest necessary extension. Do not treat `zoom: 1` or CSS viewport width as browser zoom. [VERIFIED: examples/threadline_phoenix/e2e/support/operator-investigation-pair.ts:533-560,854-858; examples/threadline_phoenix/e2e/support/operator-tab-zoom.ts:51-74]
2. **RESOLVED — Whole-task capture states:** The existing pair includes transaction, drawer, and returned Timeline checkpoints, but not Home or the first-class row route. Planning decision: add only those missing states and explicit shell/content bounds; keep matched before/after source, fixture, theme, and browser conditions identical. [VERIFIED: examples/threadline_phoenix/e2e/support/operator-investigation-pair.ts:715-741,743-766]

## Sources

### Primary (HIGH confidence)
- `lib/threadline/operator_surface/router.ex` — mounted route declarations and host authorization boundary.
- `lib/threadline/operator_surface/live/row_history_live.ex` and `row_history_component.ex` — URL/query parsing, Repo/scope usage, as-of patching, drawer semantics, and return path.
- `examples/threadline_phoenix/e2e/tests/operator-earned-flows.spec.ts` — canonical seeded #4521 flow, runtime-resolved IDs, query return, and separate Timeline-origin route owner.
- `examples/threadline_phoenix/e2e/tests/operator-timeline-investigation-flow.spec.ts` — separate synthetic Home-starting route and keyboard/viewport owners.
- `examples/threadline_phoenix/e2e/tests/operator-accessibility.spec.ts` — focused row-history dialog/focus owner.
- `examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts` — existing selected Storybook breakpoint geometry owner.
- `examples/threadline_phoenix/e2e/support/operator-investigation-pair.ts` and `operator-tab-zoom.ts` — matched evidence binding and measured-zoom helper.
- `.planning/phases/254-scope-the-core-investigation-stories/254-STORY-MAP.md` and `254-VERIFICATION.md` — canonical journey boundaries and existing proof-owner distinctions.
- `.planning/phases/255-storybook-the-core-investigation/255-UI-SPEC.md`, `255-01-PLAN.md`, `255-VALIDATION.md`, `255-01-SUMMARY.md`, and `255-VERIFICATION.md` — accepted responsive backstops, selected check ordering, and current proof limits.

## Metadata

**Confidence breakdown:**
- Existing route/test/capture owners: HIGH — read directly from current source and phase artifacts.
- Current evidence gaps: HIGH for the named owners inspected — their test starts, fixture setup, route steps, and capture schema are explicit.
- Recommended minimal edits and capture fields: MEDIUM — judgment about how to close the approved gaps with least duplication.

**Research date:** 2026-11-15  
**Valid until:** 2026-12-15 (repository patterns are stable; rerun source checks if the named owners change before planning/execution).
