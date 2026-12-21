# Phase 257: Trust and Brand the Served Storybook Preview — Research

**Researched:** 2026-11-16  
**Domain:** PhoenixStorybook rendering, scoped production CSS, browser asset/font evidence  
**Confidence:** HIGH for repository ownership and pinned APIs; MEDIUM for current browser output until the bounded phase checks run.

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions

- **D-01:** Treat the November 15 captures as leads, not proof of current defects. Match the running checkout/revision, actual Storybook route, served assets/styles, viewport, zoom, and both Threadline theme and Storybook color mode before classifying each report.
- **D-02:** Recheck the reported Data Table, Field, Foundations index, Operator Groups, Exports, and Modal examples. Repair only symptoms reproduced on the current source; prefer a shared existing style owner when a shared cause is confirmed. Do not turn this into a catalog-wide repair.
- **D-03:** A source token/font contract and a browser render establish different claims. Reuse the existing parity and font-byte tests, and use the existing Storybook browser check for served-font/render proof where needed. For font proof, wait for `document.fonts.ready`, load the approved face/weight combinations, verify matching `FontFace` entries are loaded, and inspect computed family roles. `document.fonts.check()` alone is not proof that the intended font exists or was used. Report limits for glyph fallback and visual captures honestly.
- **D-04:** Keep PhoenixStorybook's normal inline sandbox and its tooling chrome. Reuse `ThreadlinePhoenixWeb.Storybook.Wrapper` and `Threadline.OperatorSurface.Style.css`; fix defects at those existing owners or at the affected story when the defect is story-specific. Do not add a second Threadline-only style system, globally restyle PhoenixStorybook, migrate to iframes, or add a dependency without evidence that the existing boundary cannot support the required behavior.
- **D-05:** Apply the signed-off brand roles from `brand/` to Threadline content: Familjen Grotesk headings, Geist reading/table text, IBM Plex Mono identifiers/code, and both dark and light roles. Record both the Threadline `data-tl-theme` and PhoenixStorybook toolbar/color mode because they are separate controls. Preserve explicit operation/status words; color supplements the word.
- **D-06:** An open modal covering its canvas in a dedicated open-state story is expected. The dedicated Modal/Drawer examples should retain a clear trigger and real close path; composite pages should not start with an unrelated blocking overlay. The tracked Operator Groups page links to the Modal story rather than rendering it, so a report that it blocks the page must first be reconciled against the served route/revision.
- **D-07:** The tracked Patterns composite includes an always-open modal, a separate issue outside the reported route set. Carry it forward for a later bounded cleanup unless the current-source report check establishes that it is part of this phase's reproduced blocker. Do not make an additional always-open modal example or expand this phase into an overlay catalog project.
- **D-08:** Bind visual evidence to the candidate source and served CSS/JS/font identity, route, fixture/state, theme, viewport, and zoom. Show the relevant content and inspect local overflow/clipping; wrapper dimensions alone are insufficient. Reuse the existing Storybook smoke, brand parity/font owners, and story contracts. Run cheap consistency checks before longer checks and add no recurring CI lane or broad screenshot matrix.

### Agent discretion

- Choose the smallest diagnostics that distinguish stale/mismatched served code, Threadline content CSS, Storybook host styles, and story-specific composition.
- Select stable representative headings, reading/table content, and identifiers for font-role checks; a single sample need not claim every glyph is covered.
- Choose only representative current widths relevant to reproduced content and record untested conditions instead of implying broad responsive coverage.
- Refine task ordering and exact affected existing checks without changing the phase's boundary or weakening existing verification limits.

### Deferred Ideas (OUT OF SCOPE)

- Cataloging every supported job/state and completing additional end-to-end operator journeys; proceed incrementally over later milestones.
- A narrow cleanup of the always-open modal on the composite Patterns page, unless current-source evidence makes it part of a Phase 257 reported defect.
- PhoenixStorybook iframe migration, host chrome rebranding, a public host branding API, runtime token migration, React/Fablebook adoption, new dependencies, broad screenshot matrices, and permanent CI expansion.
- Phase 258's Coverage Readiness story and its production-renderer fit gate.
</user_constraints>

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| PREVIEW-01 | Before diagnosing older screenshots or changing shared styling, establish the current checkout, served CSS/JS/font assets, Storybook route, viewport, zoom and theme. Recheck the reported Storybook examples against that source and classify only issues reproduced on the current revision. | Existing Storybook browser owner covers the reported routes. Compare process/build and served assets to source; record route, theme pair, viewport/zoom and visible local clipping. |
| BRAND-01 | Threadline content in the Storybook preview follows the signed-off brand/ guidance through existing shared production style owners. The approved typefaces actually load and dark/light roles render as intended. PhoenixStorybook's own tooling chrome remains recognizable and outside Threadline rebranding. | Existing wrapper embeds production CSS/fonts inside Threadline scope. Reuse source parity/font contracts, with focused browser proof for loaded faces and computed roles. |
</phase_requirements>

## Summary

The November 15 screenshots are reports to recheck, not evidence of current defects. The upstream handoff says the Data Table, Field and Operator Groups stories plus shared feedback/overlay CSS changed after those captures; Exports was not directly included and deserves a fresh current-source check. The current Groups page links to the Modal story; the Modal story starts closed with a trigger. Reconcile the actual served route/build before touching styling. [CITED: .planning/research/2026-11-16-v150-storybook-upstream-sanity-check.md]

The current design seam already matches the approved direction: PhoenixStorybook owns its tool chrome and inline sandbox; Threadline's wrapper injects the production OperatorSurface stylesheet and font faces around Threadline content. Fix only a reproduced issue at the wrapper/shared style/font owner or the affected story. Source contracts establish intended CSS/font values; browser proof must establish what the current Storybook document served and rendered.

**Primary recommendation:** verify the exact serving process, route and asset identities first; then classify the six reports under matched conditions and repair only reproduced causes through existing owners.

## Project Constraints (from AGENTS.md)

- PhoenixStorybook with Phoenix LiveView/HEEx is approved in the example/dev/test boundary; React/Fablebook migration is out of scope.
- brand/ is authoritative. Keep PhoenixStorybook tooling recognizable and preserve existing production style owners and the canonical journey inventory.
- Prefer the existing small dependency tree and browser/test owners. Do not add a package, broad screenshot matrix, recurring CI lane, runtime token migration, or whole-catalog repair here.
- Verification is automated; distinguish static Storybook proof from mounted route, authorization and interaction behavior.

## Architectural Responsibility Map

| Capability | Primary Tier | Secondary Tier | Rationale |
|------------|-------------|----------------|-----------|
| Story URL and story rendering | Example Phoenix app / PhoenixStorybook | Browser | The dev/test Storybook route resolves current page stories and fixtures. |
| Threadline fonts/theme/styles | Shared OperatorSurface source | Storybook wrapper | The wrapper injects the production CSS and font declarations within a Threadline scope. |
| Storybook chrome and toolbar mode | PhoenixStorybook | Browser | Tool UI is distinct from Threadline product content and has an independent mode control. |
| Served-source and visual proof | Existing Playwright owner | Git/source files | Browser output must be checked against the candidate checkout and local style/font assets. |

## Standard Stack

| Owner | Verified value and role |
|-------|-------------------------|
| PhoenixStorybook | Lock quote: “`"phoenix_storybook": {:hex, :phoenix_storybook, "1.2.0",`” — [examples/threadline_phoenix/mix.lock:41]. Use tagged v1.2.0 documentation/source. |
| Phoenix LiveView | Lock quote: “`"phoenix_live_view": {:hex, :phoenix_live_view, "1.1.33",`” — [examples/threadline_phoenix/mix.lock:39]. Owns the served story surface. |
| Playwright | Manifest quote: “`"@playwright/test": "^1.52.0",`” — [examples/threadline_phoenix/e2e/package.json:13]. Existing browser owner. |
| Threadline fonts | Exact declarations: “Threadline Familjen Grotesk”, “400 700”; “Threadline Geist”, “400 700”; “Threadline IBM Plex Mono”, “400”; “Threadline IBM Plex Mono”, “500”. [VERIFIED: lib/threadline/operator_surface/fonts.ex:23-28] |

The wrapper contract is exactly: “`attr(:theme, :string, default: "dark", values: ~w(dark light system))`”. It wraps content in .threadline-ui, emits data-tl-theme, and inserts Style.css. [VERIFIED: examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/wrapper.ex:7-19] The brand states: “Familjen Grotesk for the name and headlines, Geist for reading and tables, IBM Plex Mono for ids and code.” It also says operation/status meaning remains explicit in words. [VERIFIED: brand/BRAND.md:5,15,19,29]

### Pinned PhoenixStorybook behavior

The example lock pins PhoenixStorybook 1.2.0. Its matching sandbox guide describes stories sharing the Storybook document's styles/scripts and recommends scoped component styles; the matching components guide describes iframes as a per-component isolation option. Use iframes only if a reproduced document-level need proves the current boundary insufficient. Do not assume newer APIs. [CITED: https://github.com/phenixdigital/phoenix_storybook/blob/v1.2.0/guides/sandboxing.md; https://github.com/phenixdigital/phoenix_storybook/blob/v1.2.0/guides/components.md]

## Architecture Patterns

### Current-source diagnosis

The existing Storybook spec already lists the six reported route values: “/dev/storybook/foundations/index”, “/dev/storybook/forms/field”, “/dev/storybook/overlays/modal”, “/dev/storybook/data_display/data_table”, “/dev/storybook/groups/operator_groups”, and “/dev/storybook/operations/exports”; it also checks representative markers and current widths. [VERIFIED: examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts:11-23]

There is a material serving-port footgun: “const baseURL = process.env.E2E_BASE_URL ?? "http://127.0.0.1:4002";” [VERIFIED: examples/threadline_phoenix/e2e/playwright.config.ts:3] while the user's reports were from port 4000. Set or verify the runner target explicitly; do not treat a pass against another local process as reproduction or clearance.

Record candidate revision/worktree, server process checkout and port, URL/route, served script/style URLs and hashes, inline Threadline CSS digest, font digests, fixture/state, CSS viewport, device scale, zoom status, Threadline data-tl-theme and Storybook toolbar mode. The current evidence helper already hashes served style, compares it with ordered local CSS, decodes embedded font bytes and checks them against local brand assets. Reuse that shape narrowly in the Storybook owner; do not pull in the full mounted-investigation harness. [VERIFIED: examples/threadline_phoenix/e2e/support/operator-investigation-pair.ts:852-889]

If source and served CSS/font bytes differ, resolve process/build/asset identity first. If they match, inspect Threadline theme and Storybook toolbar mode separately, then distinguish shared CSS from story-specific layout/composition. Capture relevant content and inspect its local overflow/clipping; wrapper width alone is not proof.

### Font and theme proof

Source tests prove the embedded WOFF2 data matches local assets and that tokens assign the expected families; they do not prove the live Storybook document loaded them. In the existing browser lane, await document.fonts.ready, call document.fonts.load for a representative heading/body-or-table/identifier sample, require non-empty matching FontFace results with loaded status, and inspect computed family/weight on those actual elements. A current mounted browser owner already demonstrates this pattern: “await page.evaluate(() => document.fonts.ready)” and “document.fonts.load('600 28px "Threadline Familjen Grotesk"')”. [VERIFIED: examples/threadline_phoenix/e2e/tests/operator-accessibility.spec.ts:1483-1495]

The W3C CSS Font Loading specification says document.fonts.check() may return true when no matching face exists and fallback is used. Load and inspect matching faces instead; this still does not prove every glyph is covered by the embedded Latin subset. [CITED: https://www.w3.org/TR/css-font-loading-3/] Playwright page.evaluate runs in the browser document and awaits returned promises. [CITED: https://playwright.dev/docs/evaluating]

Observe computed dark/light roles on representative content and preserve the exact toolbar mode in each capture. The existing token parity test covers source relationships and contrast; browser computed values establish that the serving cascade applies, not general visual quality. Keep operation/status words legible alongside their colors.

## Don't Hand-Roll

| Problem | Avoid | Reuse |
|---------|-------|-------|
| Font loading evidence | New loader or document.fonts.check() shortcut | Existing font-byte contract plus FontFaceSet load/status observation |
| Story isolation or rebranding | Global PhoenixStorybook CSS, new iframe system | Current sandbox, Threadline wrapper and production CSS |
| Page/report inventory | Parallel registry | Existing Storybook Playwright routes and canonical journey inventory |

## Common Pitfalls

- A stale BEAM/server or wrong base URL can make clean source appear broken, or make a different process pass.
- A light Storybook header around a dark Threadline story can be intentional; those two mode controls must be recorded independently and matched across comparisons.
- Token parity and local font-byte tests do not establish served browser rendering.
- Computed font-family alone is only the requested CSS stack; verify the intended face exists and loaded. Do not claim complete glyph coverage from a Latin-subset font.
- An open Modal canvas is expected only in its dedicated open state. Current Modal starts closed; current Groups links to it. Reconcile route/revision before calling it blocked.
- Do not treat root overflow or wrapper dimensions as proof against clipping inside a wide table or story section.
- Record browser zoom honestly; if the existing runner cannot control or observe browser chrome zoom, mark it unverified instead of inferring it from DPR.

## Code Examples

Use the existing browser pattern, not a new dependency: await document.fonts.ready; load the approved font family/weight with document.fonts.load; assert returned faces are non-empty and loaded; read computed font-family and weight for representative heading, reading/table and identifier nodes. Compare the decoded served font bytes to the existing local WOFF2 assets. The family values and a concrete load invocation are quoted in Standard Stack and Font and theme proof.

## State of the Art

For this pinned version, PhoenixStorybook's normal inline sandbox is the standard path; iframe rendering exists as a targeted isolation escape hatch. CSS Font Loading offers explicit load/status APIs. Playwright evaluation lets the existing browser test inspect the same served document that shows the story. Sources: [PhoenixStorybook v1.2.0 sandbox](https://github.com/phenixdigital/phoenix_storybook/blob/v1.2.0/guides/sandboxing.md), [W3C Font Loading](https://www.w3.org/TR/css-font-loading-3/), [Playwright evaluation](https://playwright.dev/docs/evaluating).

## Assumptions Log

| # | Claim | Risk if Wrong |
|---|-------|---------------|
| A1 | Current local service may differ from the checkout or Playwright's default port; this remains unverified until the phase checks its process and served bytes. | Misclassifying stale output as a current style defect. |
| A2 | The existing browser runner can target the reviewed Storybook process without a new lane. | If not, use the established E2E preflight/runner and preserve its resource limits. |

## Open Questions

None requiring maintainer input. Resolve the factual execution preflight: which process/checkout serves the reviewed URL, and whether Playwright targets that same port. If identity cannot be established, classify that capture as unverified rather than editing styles from it.

## Environment Availability

No new packages or external services are required. Execution needs the existing example app server and Playwright browser setup; this research pass did not launch or probe them. Use the established E2E preflight during phase execution.

## Validation Architecture

| Requirement | Existing proof | Smallest additional proof if needed |
|-------------|----------------|------------------------------------|
| PREVIEW-01 | examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts; Storybook route/story contracts | Explicitly bind runner URL and serving process to the candidate; inspect only six reports with served asset hashes, matched theme/viewport/zoom conditions and visible local overflow. |
| BRAND-01 | test/threadline/brandbook_token_parity_test.exs; test/threadline/operator_surface/fonts_test.exs | Add a focused observation to the existing Storybook browser owner for loaded FontFace entries, computed family roles and dark/light computed values. |
| Story owner changes | examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs and storybook_route_test.exs | Run only if wrapper/story/route contracts change. |

### Cheapest-first order

1. Read-only source/process/port/base-URL preflight.
2. Run the fast existing token/font source contracts and only affected Storybook source contracts.
3. Capture the matching current browser route(s), hashes, fonts, theme pair, and local clipping at relevant existing widths.
4. Fix only a reproduced cause; rerun the affected source owner and targeted browser check. If shared production CSS changes, include its affected mounted owner.
5. Do not add a broad matrix or recurring CI lane. State precisely which routes, modes and widths were observed.

## Security Domain

Keep Storybook within its existing dev/test boundary; do not expose it in production or change authentication/authorization. Do not add remote font origins or dependencies. Storybook controls remain illustrative and must not gain live mutation/data access as part of this visual diagnosis.

## Sources

- Pinned PhoenixStorybook package docs/source matching examples/threadline_phoenix/mix.lock:41; tagged guide links above.
- brand/BRAND.md, brand/brand.json, and brand/assets/README.md.
- Repository wrapper, font/style owners and tests cited inline.
- .planning/research/2026-11-16-v150-storybook-upstream-sanity-check.md.
- W3C CSS Font Loading Module Level 3 and official Playwright page evaluation docs.

## Metadata

**Confidence breakdown:** In-repository ownership and lock pins: HIGH; brand source contracts: HIGH; PhoenixStorybook behavior: HIGH for inspected pinned v1.2.0 source; current served output: MEDIUM until the bounded browser checks run.  
**Research date:** 2026-11-16  
**Valid until:** Recheck if PhoenixStorybook, LiveView, wrapper, font embedding or E2E serving topology changes.
