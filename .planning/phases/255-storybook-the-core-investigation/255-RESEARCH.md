# Phase 255: Storybook the Core Investigation - Research

**Researched:** 2026-11-15<br>
**Domain:** Elixir, Phoenix LiveView/HEEx, PhoenixStorybook static composition<br>
**Confidence:** HIGH for local APIs, fixture boundaries and project conventions; MEDIUM for external documentation because current official PhoenixStorybook docs are newer than the locked version

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions
- Use `.planning/phases/254-scope-the-core-investigation-stories/254-STORY-MAP.md` as the source-backed selection: the bounded candidate is the populated Transaction identity/value excerpt assembled from shared production components.
- Keep the story set smaller than the five-step mounted journey. Do not duplicate full LiveView screens or invent static versions of routes, authorization, queries, database reads, navigation, return/focus, clipboard behavior or mutations.
- Reuse the existing ordinary Acme #4521 job, scenario and fixture references. Do not invent persistent transaction or row IDs; keep runtime-resolved identities dynamic. Do not copy the seed canary or internal note.
- Use ordinary product data only in this phase. Do not add a long-content stress fixture or mix stress values into the ordinary example; a future stress case must be separate and explicitly labeled.
- If the candidate cannot faithfully render through existing production components without substantial extraction or duplicated markup, narrow the example and record the limitation rather than expanding behavior scope.

### UI system and implementation
- Preserve Phoenix LiveView/HEEx and PhoenixStorybook at the example/dev/test boundary. React and Fablebook are not approved implementation choices for this phase.
- Read and follow `brand/BRAND.md`, `brand/brand.json` and `brand/assets/README.md`; `brand/` is authoritative. Keep operation/status/redaction meaning in words as well as color, and preserve the approved dark-default/light-full-theme identity where the existing Storybook wrapper supports it.
- Prefer the existing production components, story helpers, fixtures, assertions and named verification entrypoints. Add no dependency or CI job for this narrow story task.
- Keep story metadata tied to `job.acme-4521-investigation`, `scenario.acme-4521-investigation`, the Transaction route/step, fixture, audience, actor/access context and represented populated state. Keep unsupported/unassessed states explicit.

### Review and proof
- Review purpose, hierarchy, Threadline vocabulary, content density and responsive composition for the represented excerpt. Do not treat a rendered story or green test as evidence that the whole task is understood by real operators.
- Run cheap formatting, story/fixture contracts and route-inventory consistency checks before the slower existing Storybook smoke or browser checks.
- Keep static Storybook rendering proof separate from Phase 256's mounted route/query/return/focus behavior, accessibility/responsive checks and source-bound visual evidence.
- The maintainer will review the whole v1.49 milestone after Phase 256; bounded style cleanup can follow that feedback before the next UI milestone. Do not insert a human UAT gate for facts that existing tests or independent review can verify.

### the agent's Discretion
- Choose the smallest Storybook composition and fixture wiring that fulfills the approved candidate using existing production renderers.
- Use the approved brandbook and source evidence to make routine layout, copy and responsive-view decisions. Surface only a real product, API, security, cost or irreversible-scope conflict.
- Choose the cheapest reliable existing checks for the rendered story and its fixture/metadata contract; preserve proof limits and current test ownership.

### Deferred Ideas (OUT OF SCOPE)
- Broader JTBD/screen/state Storybook inventory and additional user journeys for later UI milestones.
- Mounted behavior validation, keyboard/accessibility and responsive checks, matched source-bound screenshots and independent whole-task review (Phase 256).
- Long-content stress data, unrelated backlog, persistence/connection work, public API changes and functional refactoring.
- Remaining UI feedback/cleanup after the maintainer reviews v1.49 at its milestone boundary.
</user_constraints>

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|-----------------|
| STORY-01 | PhoenixStorybook includes a bounded set of deterministic, read-only examples for the highest-value render compositions in the core investigation wherever they can faithfully reuse production renderers without substantial extraction or duplicate markup. [VERIFIED: .planning/REQUIREMENTS.md:18] | One static page, ordinary fixture projection, shared renderers, deterministic render and inventory assertions. |
| STORY-03 | A maintainer can use the represented examples to review task purpose, hierarchy, Threadline vocabulary, content density and responsive composition across the selected investigation; ordinary product data stays distinct from any long-content stress case. [VERIFIED: .planning/REQUIREMENTS.md:20] | Present the populated excerpt at reviewable density with approved vocabulary; keep responsive and whole-task proof limits explicit for Phase 256. |
</phase_requirements>

## Summary

Phase 254 selected one populated Transaction identity/value excerpt for the ordinary Acme #4521 Support investigation. Implement one static PhoenixStorybook page in the existing Patterns branch. Feed it from a deterministic ordinary fixture projection and compose shared production components. Show the ticket/action/actor/correlation relationship and selected before/after values. Generated transaction and reply IDs stay runtime-resolved; do not put fabricated primary keys in fixtures. [VERIFIED: .planning/phases/254-scope-the-core-investigation-stories/254-STORY-MAP.md:32-46; examples/threadline_phoenix/e2e/support/operator-journey-inventory.json:2284-2292] If the actual transaction ID cannot be rendered without database access, omit it and disclose that limit in story metadata; show canonical correlation as the visible reference. [ASSUMED; see A2]

Target the installed PhoenixStorybook 1.2.0 page form, not its child-LiveView example form. Existing page stories and the wrapper show how to compose Threadline components. Extend the existing Storybook contract test and the existing route inventory resource. Keep route behavior, authorization, queries, database reads, history navigation, focus restoration and clipboard outcomes outside the story's claims. [VERIFIED: examples/threadline_phoenix/deps/phoenix_storybook/lib/phoenix_storybook/stories/story.ex:65-102,282-303; examples/threadline_phoenix/storybook/patterns/operator_patterns.story.exs:1-40; examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs:274-303,356-373; .planning/phases/254-scope-the-core-investigation-stories/254-STORY-MAP.md:43-46]

**Primary recommendation:** Add one static page in the Patterns branch, a pure ordinary fixture projection omitting generated database IDs, shared detail-header/ref/value renderers, and assertions for output, fixture determinism, unique IDs, no LiveView event handlers and inventory links.

## Architectural Responsibility Map

| Capability | Primary Tier | Secondary Tier | Rationale |
|------------|-------------|----------------|-----------|
| Static excerpt and theme wrapper | Browser / Client | Frontend Server | PhoenixStorybook renders HEEx through the example app; the existing wrapper applies Threadline theme and styles. [VERIFIED: examples/threadline_phoenix/storybook/patterns/operator_patterns.story.exs:23-40; examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/wrapper.ex:6-19] |
| Ordinary story data | Example / test fixture boundary | — | Use immutable data traced to the scenario ledger; do not run demo seeds or query Repo from the story. [VERIFIED: examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/fixtures.ex:1-106; .planning/phases/254-scope-the-core-investigation-stories/254-STORY-MAP.md:40-44] |
| Transaction persistence, access and route behavior | API / Backend and Database / Storage | — | TransactionLive, host authorization/scope and Repo paths own these behaviors. A static page proves none of them. [VERIFIED: examples/threadline_phoenix/e2e/support/operator-journey-inventory.json:140-184; .planning/phases/254-scope-the-core-investigation-stories/254-STORY-MAP.md:43-46] |

## Standard Stack

### Core

| Library | Version | Purpose | Why Standard |
|---------|---------|---------|--------------|
| Elixir | Example requirement `~> 1.15` | Story modules and HEEx | The source says `elixir: "~> 1.15",`. [VERIFIED: examples/threadline_phoenix/mix.exs:8] |
| Phoenix | 1.8.13 locked | Example web app and components | The lock says `"phoenix": {:hex, :phoenix, "1.8.13"`. [VERIFIED: examples/threadline_phoenix/mix.lock:36] |
| Phoenix LiveView | 1.1.33 locked | HEEx components and static render tests | The lock says `"phoenix_live_view": {:hex, :phoenix_live_view, "1.1.33"`. [VERIFIED: examples/threadline_phoenix/mix.lock:39] |
| PhoenixStorybook | 1.2.0 locked, dev/test only | Static page and component catalog | The project says `{:phoenix_storybook, "~> 1.2.0", only: [:dev, :test]},`; the lock pins `"phoenix_storybook": {:hex, :phoenix_storybook, "1.2.0"`. Installed source declares `@version "1.2.0"`. [VERIFIED: examples/threadline_phoenix/mix.exs:80; examples/threadline_phoenix/mix.lock:41; examples/threadline_phoenix/deps/phoenix_storybook/mix.exs:4] |

### Supporting

| Module | Version | Purpose | When to Use |
|--------|---------|---------|-------------|
| Storybook.Wrapper | In-repository | Preview root and theme | Wrap the story. Its declaration is `attr(:theme, :string, default: "dark", values: ~w(dark light system))`. [VERIFIED: examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/wrapper.ex:6-19] |
| Storybook.Fixtures | In-repository | Story data | Add an ordinary projection, separate from stress/group samples. [VERIFIED: examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/fixtures.ex:8-45,78-106] |
| Presentation | In-repository | Before/after token semantics | Reuse the existing change-value token helper. [VERIFIED: lib/threadline/operator_surface/presentation.ex:448-465] |
| UI.Page and UI.Display | In-repository | Shared production layout/value components | Use declared component APIs instead of copying route markup. [VERIFIED: lib/threadline/operator_surface/ui/page.ex:197-225; lib/threadline/operator_surface/ui/display.ex:154-240] |

### Alternatives Considered

No stack alternative is in scope. Context locks Phoenix LiveView/HEEx and PhoenixStorybook, forbids new dependencies and excludes React/Fablebook. [VERIFIED: .planning/phases/255-storybook-the-core-investigation/255-CONTEXT.md, UI system and implementation]

**Installation:** None. No new package or CI job. Package legitimacy audit is not applicable.

**Version verification:** The example manifest, lock and installed dependency source identify the version this phase must target. Do not upgrade in this phase. [VERIFIED: examples/threadline_phoenix/mix.exs:80; examples/threadline_phoenix/mix.lock:41; examples/threadline_phoenix/deps/phoenix_storybook/mix.exs:4]

The installed 1.2.0 package declares Phoenix `~> 1.8.1` and LiveView `~> 1.1.0`; the locked example versions 1.8.13 and 1.1.33 satisfy those declared ranges. [VERIFIED: examples/threadline_phoenix/deps/phoenix_storybook/mix.exs:49-50; examples/threadline_phoenix/mix.lock:36,39]

## Architecture Patterns

### Static story data flow

~~~mermaid
flowchart LR
    M[Demo Manifest and seed contract] --> F[Pure ordinary fixture projection]
    I[Existing journey inventory] --> S[Story metadata and proof refs]
    F --> P[PhoenixStorybook page]
    P --> W[Threadline preview wrapper]
    W --> C[Shared Page and Display components]
    C --> H[Static rendered HTML]
    H --> T[Existing Storybook ExUnit contract]
    S --> T
    R[Mounted routes and Repo] -. excluded .-> P
~~~

Project only stable business values needed for this excerpt. The generated transaction UUID and reply primary key resolve from captured rows at runtime; a static page cannot honestly claim to render them without database reads or fabricated IDs. [VERIFIED: examples/threadline_phoenix/e2e/support/operator-journey-inventory.json:2284-2292; examples/threadline_phoenix/lib/threadline_phoenix/demo/manifest.ex:62-74,87-94,134-145; .planning/phases/254-scope-the-core-investigation-stories/254-STORY-MAP.md:40-46]

### Recommended project structure

~~~text
examples/threadline_phoenix/
├── storybook/patterns/
│   ├── index.exs
│   ├── operator_patterns.story.exs
│   └── acme_4521_transaction.story.exs
├── lib/threadline_phoenix_web/storybook/
│   ├── fixtures.ex
│   └── wrapper.ex
├── test/threadline_phoenix_web/
│   └── storybook_stories_test.exs
└── e2e/support/operator-journey-inventory.json
~~~

The existing index says `entry("patterns"), do: [name: "Patterns", index: 7]`; the existing inventory says `"id": "resource.storybook"` and `"kind": "conditional-dev-test-catalog"`. Add one page and connect its path/locator to that resource instead of creating a catalog branch or second ledger. [VERIFIED: examples/threadline_phoenix/storybook/index.exs:15; examples/threadline_phoenix/e2e/support/operator-journey-inventory.json:734-745]

### Pattern: static page composing production renderers

**What:** A page story implements render/1 returning HEEx. The installed source says supported kinds are `:component`, `:live_component`, and `:page`, and its page macro includes `def navigation, do: []`. Wrap the excerpt with the existing preview components; use keyed detail-header metadata and fixture-driven assigns. [VERIFIED: installed PhoenixStorybook 1.2.0 source at examples/threadline_phoenix/deps/phoenix_storybook/lib/phoenix_storybook/stories/story.ex:1-11,65-90,282-303]

**When to use:** Content review with no route, events, database access or auth behavior. Installed source says an example is a child LiveView that can define mount/events, so do not choose it for this inert excerpt. [VERIFIED: installed PhoenixStorybook 1.2.0 source at examples/threadline_phoenix/deps/phoenix_storybook/lib/phoenix_storybook/stories/story.ex:93-102]

## Code Examples

The following fragment was checked against the installed local component declarations and PhoenixStorybook 1.2.0 story context:

~~~heex
<UI.Page.detail_header title={@title}>
  <:metadata key="Correlation">
    <UI.Display.ref
      value={@correlation}
      kind="correlation"
      copy_label="Copy correlation id"
    />
  </:metadata>
</UI.Page.detail_header>

<UI.Display.value token={@before_token} label="Status before value" />
<UI.Display.value token={@after_token} label="Status after value" />
<UI.Display.full_value value={@public_reply} label="public reply" />
~~~

This fragment shows the declared local component attributes, not a complete story. Sources declare required header title, metadata key, ref value/copy label, and value token/label; TransactionLive uses the same correlation ref call. [VERIFIED: lib/threadline/operator_surface/ui/page.ex:202-210; lib/threadline/operator_surface/ui/display.ex:160-168,213-239; lib/threadline/operator_surface/live/transaction_live.ex:314-316] Allowed ref kinds are quoted verbatim: `uuid|correlation|arn|actor|hash|path|email|url|timestamp`. [VERIFIED: lib/threadline/operator_surface/ui/display.ex:162-167] The value token helper is declared as `def change_value_token(field, axis) when is_map(field) do`; axis normalization includes `defp axis_atom("before"), do: :before` and `defp axis_atom("after"), do: :after`. Missing axes return `%{text: "(omitted)", modifier: "tl-value--omitted"}` or `%{text: "(absent)", modifier: "tl-value--absent"}`. [VERIFIED: lib/threadline/operator_surface/presentation.ex:448-465,614-618]

### Static content boundary

Use ticket 4521, canonical correlation, closer actor, action name, public reply and a selected ordinary before/after value. The manifest declares `@hero_close_number 4521`, `@correlation_acme_close "walk-acme-4521-close"`, and `closer: "closer@acme.example.com"`. Inventory defines populated as the matching reply, actor, correlation, action and captured change. It keeps event time distinct from physical action recording time. Do not display generated transaction or reply IDs as constants. The visible correlation is not a claim that the actual transaction primary key was resolved. Keep the internal note out of fixtures; only show the safe [REDACTED] label if its treatment is part of the excerpt. [VERIFIED: examples/threadline_phoenix/lib/threadline_phoenix/demo/manifest.ex:70-74,87-94; examples/threadline_phoenix/e2e/support/operator-journey-inventory.json:2284-2297,2323-2331; examples/threadline_phoenix/lib/threadline_phoenix/demo/seed/anchors.ex:63-90; .planning/phases/254-scope-the-core-investigation-stories/254-STORY-MAP.md:40-46]

Keep attribution clear: an AuditTransaction groups changes; an AuditAction names the semantic event; the event Actor is the closer and differs from the support investigator; AuditContext carries provenance. Host authorization and organization scope remain host-owned. [VERIFIED: AGENTS.md:13-28; .planning/phases/254-scope-the-core-investigation-stories/254-STORY-MAP.md:14-18]

### Anti-patterns to avoid

- **Full route imitation:** Implies navigation, query, access or safe-return behavior not implemented by the page. Exclude the interactive change list, stream, route helpers and drawer. [VERIFIED: .planning/phases/254-scope-the-core-investigation-stories/254-STORY-MAP.md:26,43-46]
- **Stress fixtures as ordinary content:** Add a named ordinary projection rather than using stress/group helpers. [VERIFIED: examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/fixtures.ex:8-45,47-106]
- **Copied route markup:** Header and value renderers already exist; copying their markup risks semantic drift. [VERIFIED: lib/threadline/operator_surface/live/transaction_live.ex:286-329,385-405; lib/threadline/operator_surface/ui/page.ex:197-225]
- **Static IDs or overclaimed proof:** Generated IDs resolve from seeded rows; keep them out of fixture literals and retain actual resolution proof with existing owners. [VERIFIED: inventory at examples/threadline_phoenix/e2e/support/operator-journey-inventory.json:2284-2292,2317-2321]

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Header hierarchy | Custom title/key-value markup | UI.Page.detail_header/1 | Shared semantic header with keyed metadata slots. [VERIFIED: lib/threadline/operator_surface/ui/page.ex:197-225] |
| Identifier display | Custom truncation/copy/disclosure | UI.Display.ref/1 for canonical correlation; UI.Display.full_value/1 for exact excerpt values | Existing renderer owns presentation; static output cannot prove copy completion. [VERIFIED: lib/threadline/operator_surface/ui/display.ex:154-225] |
| Before/after values | Hand-authored value classes/titles | Presentation.change_value_token/2 and UI.Display.value/1 | Existing token/render logic preserves redaction-safe title behavior. [VERIFIED: lib/threadline/operator_surface/presentation.ex:448-465; lib/threadline/operator_surface/ui/display.ex:227-240] |
| Catalog registry | New story/route list | Existing Patterns branch, resource.storybook and journey inventory | Existing ledger owns job, routes, fixture, state and proof links. [VERIFIED: examples/threadline_phoenix/storybook/index.exs:8-16; examples/threadline_phoenix/e2e/support/operator-journey-inventory.json:734-745] |

**Key insight:** The page earns layout/content review value by composing shared components and ordinary data while stating what it omits.

## Common Pitfalls

### Generated primary keys become constants
**What goes wrong:** A plausible UUID/record key becomes an invented transaction or reply identity.<br>
**Why it happens:** The live route resolves IDs from persisted captures, but static fixtures tempt authors to use literals.<br>
**How to avoid:** Omit generated IDs; use canonical business identity/correlation; describe runtime resolution.<br>
**Warning signs:** New UUID literals, Repo/seed calls in the story, or claims it renders actual seeded resolution. [VERIFIED: examples/threadline_phoenix/e2e/support/operator-journey-inventory.json:2284-2292]

### Static rendering becomes route proof
**What goes wrong:** HTML assertions are described as proof of auth, organization scope, persistence, navigation, clipboard or focus.<br>
**How to avoid:** State the proof limit and retain existing mounted/seed owners; Phase 256 owns its separate route and visual checks. [VERIFIED: .planning/phases/254-scope-the-core-investigation-stories/254-STORY-MAP.md:43-46; examples/threadline_phoenix/e2e/support/operator-journey-inventory.json:171-180]

### Story becomes disconnected from the inventory
**What goes wrong:** It cannot be traced to job, scenario, route, fixture, audience, access or state.<br>
**How to avoid:** Add its source path/locator to resource.storybook and extend the existing source-link test. [VERIFIED: examples/threadline_phoenix/e2e/support/operator-journey-inventory.json:734-745; examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs:356-373]

### Color carries all operation meaning
**What goes wrong:** Theme or color-vision differences obscure meaning.<br>
**How to avoid:** Keep status/redaction words visible, semantic color as backup, and use existing dark-default/light-capable wrapper. [VERIFIED: brand/BRAND.md:25-29,338-346; examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/wrapper.ex:6-19]

## State of the Art

| Earlier approach | Current local approach | When changed | Planning impact |
|------------------|------------------------|--------------|-----------------|
| Five route-sized stories | One source-backed populated excerpt | Phase 254 mapping, verified 2026-11-15 | Plan one shared-component page; keep route behavior out. [VERIFIED: .planning/phases/254-scope-the-core-investigation-stories/254-STORY-MAP.md:22-46] |
| Apply latest PhoenixStorybook docs directly | Verify APIs against installed 1.2.0 source | Current app lock | Current official docs resolve to v1.5.0. The v1.2.0 HexDocs URL could not be fetched in this lookup. Local source is the API authority. [CITED: https://phoenix-storybook.hexdocs.pm/PhoenixStorybook.Story.html; https://github.com/phenixdigital/phoenix_storybook/blob/main/CHANGELOG.md] |

The official changelog dates 1.2.0 to 2026-06-11; use it for release history, and the installed 1.2.0 source for the exact API. [CITED: https://github.com/phenixdigital/phoenix_storybook/blob/main/CHANGELOG.md]

**Deprecated/outdated:**
- No local deprecation decision is needed. Do not copy APIs found only in v1.5 docs without checking installed 1.2.0 source. [VERIFIED: examples/threadline_phoenix/mix.lock:41; installed dependency mix.exs:4]

## Assumptions Log

| # | Claim | Section | Resolution |
|---|-------|---------|------------|
| A1 | A pure ordinary projection in the existing Fixtures module is the smallest stable data source for this excerpt. | Architecture Patterns | **RESOLVED for Phase 255:** the pattern map found only general pure examples in `Fixtures` and no existing Acme #4521 projection. Add one narrowly scoped projection from the already approved ordinary manifest/seed facts; this is a local phase choice, not a claim that this is the only reusable design system-wide. [VERIFIED: 255-PATTERNS.md, `Fixtures` analogs] |
| A2 | Omit the generated transaction UUID from the static excerpt and show canonical correlation instead. | Static content boundary | **RESOLVED:** the approved UI contract specifies runtime-resolved transaction and reply IDs are omitted and documents why; `walk-acme-4521-close` is the canonical stable reference. This is the accepted phase scope, not a product/API change. [DECIDED: 255-UI-SPEC.md, Story Composition Contract] |

## Open Questions

None remain. The accepted UI contract resolves the static-identity question and includes the redaction-safe marker in the selected excerpt.

## Resolved questions

| Earlier question | Resolution | Evidence |
|------------------|------------|----------|
| Show or omit the generated transaction/reply primary keys in static metadata? | Omit both; document that runtime owners resolve them and show the canonical correlation. | `255-UI-SPEC.md`, Story Composition Contract and Copywriting Contract. |
| Include the safe redaction marker in this example? | Include `[REDACTED]` for the selected internal-note field while excluding the private value and seed canary. | `e2e/support/operator-journey-inventory.json:2290-2292`; `lib/threadline_phoenix/demo/seed/anchors.ex:80-87`; `255-UI-SPEC.md`, Copywriting Contract. |

## Environment Availability

| Dependency | Required By | Available | Version | Fallback |
|------------|------------|-----------|---------|----------|
| Elixir / Mix | Example page and ExUnit contract | ✓ | Elixir 1.17.3 / Mix 1.17.3 | — |
| PostgreSQL | Example test helper creates/migrates test DB | ✓ | Port responds to pg_isready; server version not queried | — |

No missing blocking dependency was observed. Environment probes returned Elixir 1.17.3, Mix 1.17.3 and successful pg_isready. The example test helper provisions/migrates PostgreSQL before the suite. [VERIFIED: environment command probes; examples/threadline_phoenix/test/test_helper.exs:3-27]

## Validation Architecture

### Test Framework

| Property | Value |
|----------|-------|
| Framework | ExUnit and Phoenix.LiveViewTest static rendering [VERIFIED: examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs:1-4,274-281] |
| Config file | Existing example Mix project/test helper |
| Quick run command | From examples/threadline_phoenix: mix test test/threadline_phoenix_web/storybook_stories_test.exs |
| Full suite command | mix verify.example from repository root |

The root named example alias fetches dependencies, compiles with warnings as errors, creates test DB, then runs the example suite. Extend the existing story contract test first and use this gate after cheap checks. [VERIFIED: mix.exs:344-353; AGENTS.md:30-53]

### Phase Requirements → Test Map

| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| STORY-01 | Page renders ordinary excerpt with shared renderers and deterministic fixture, with no LiveView event handlers. | Render/source contract | Focused Storybook ExUnit file | ✅ Existing |
| STORY-03 | Output exposes hierarchy, values and inventory metadata; ordinary story is separate from stress fixtures. | Render assertions and source/inventory contract | Same file | ✅ Existing |

Cheap sequence: formatting, focused story render and fixture assertions, inventory link assertion, then existing example verification or Storybook smoke if useful. Assert expected ordinary labels/values, deterministic fixture, unique IDs and absence of phx-submit/phx-click tag attributes. These checks do not establish accessibility, responsive fit, route behavior, whole-task comprehension or visual acceptance. [VERIFIED: examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs:274-303,356-373; .planning/phases/255-storybook-the-core-investigation/255-CONTEXT.md]

### Sampling Rate

- Per task commit: mix verify.format and focused Storybook ExUnit file.
- Per wave merge: mix verify.example.
- Phase gate: normal named gates; do not add CI. [VERIFIED: AGENTS.md:30-53,148-159]

### Wave 0 Gaps

None; existing Storybook tests and Fixtures module cover the needed infrastructure. [VERIFIED: examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs; examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/fixtures.ex]

## Security Domain

### Applicable ASVS Categories

Use the current stable OWASP ASVS 5.0.0 taxonomy. It renumbered chapters from earlier ASVS editions: current categories include V1 Encoding and Sanitization, V6 Authentication, V8 Authorization, V11 Cryptography and V14 Data Protection. [CITED: https://asvs.owasp.org/; https://github.com/OWASP/ASVS/blob/v5.0.0/5.0/docs_en/OWASP_Application_Security_Verification_Standard_5.0.0_en.csv]

| ASVS Category | Applies | Standard Control |
|---------------|---------|-----------------|
| V1 Encoding and Sanitization | Yes | Keep fixed content in HEEx/component text bindings; do not use raw HTML. [CITED: OWASP ASVS 5.0.0 V1, https://github.com/OWASP/ASVS/blob/v5.0.0/5.0/docs_en/OWASP_Application_Security_Verification_Standard_5.0.0_en.csv] |
| V2 Validation and Business Logic | No | The page has no user input or business flow. [CITED: OWASP ASVS 5.0.0 V2, https://github.com/OWASP/ASVS/blob/v5.0.0/5.0/docs_en/OWASP_Application_Security_Verification_Standard_5.0.0_en.csv] |
| V3 Web Frontend Security | Boundary only | The page is browser-rendered, but no client-side security behavior is introduced here. [CITED: OWASP ASVS 5.0.0 V3, https://github.com/OWASP/ASVS/blob/v5.0.0/5.0/docs_en/OWASP_Application_Security_Verification_Standard_5.0.0_en.csv] |
| V6 Authentication | No | No authentication simulation in a static page. [CITED: OWASP ASVS 5.0.0 V6, https://github.com/OWASP/ASVS/blob/v5.0.0/5.0/docs_en/OWASP_Application_Security_Verification_Standard_5.0.0_en.csv] |
| V7 Session Management | No | No session behavior is implemented by the story. [CITED: OWASP ASVS 5.0.0 V7, https://github.com/OWASP/ASVS/blob/v5.0.0/5.0/docs_en/OWASP_Application_Security_Verification_Standard_5.0.0_en.csv] |
| V8 Authorization | Boundary only | Identify the intended support audience; do not claim the story enforces access. [CITED: OWASP ASVS 5.0.0 V8, https://github.com/OWASP/ASVS/blob/v5.0.0/5.0/docs_en/OWASP_Application_Security_Verification_Standard_5.0.0_en.csv] |
| V11 Cryptography | No | No new tokens or cryptographic material. [CITED: OWASP ASVS 5.0.0 V11, https://github.com/OWASP/ASVS/blob/v5.0.0/5.0/docs_en/OWASP_Application_Security_Verification_Standard_5.0.0_en.csv] |
| V14 Data Protection | Yes | Do not copy the seed-only internal note or canary into the fixture/story. [CITED: OWASP ASVS 5.0.0 V14, https://github.com/OWASP/ASVS/blob/v5.0.0/5.0/docs_en/OWASP_Application_Security_Verification_Standard_5.0.0_en.csv] |

### Known Threat Patterns

| Pattern | STRIDE | Standard Mitigation |
|---------|--------|---------------------|
| Seed-only sensitive text in story output | Information disclosure | Never copy internal note/canary; only show safe [REDACTED] label if needed. [VERIFIED: .planning/phases/255-storybook-the-core-investigation/255-CONTEXT.md; examples/threadline_phoenix/e2e/support/operator-journey-inventory.json:2290-2292] |
| Static story mistaken for access enforcement | Elevation of privilege / spoofing | Name audience and state host authorization remains outside this example. [VERIFIED: examples/threadline_phoenix/e2e/support/operator-journey-inventory.json:180-184; .planning/phases/254-scope-the-core-investigation-stories/254-STORY-MAP.md:39,43-46] |
| Invented ID falsely linked to captured data | Tampering / information disclosure | Do not fabricate ID values; show canonical correlation. [VERIFIED: examples/threadline_phoenix/e2e/support/operator-journey-inventory.json:2284-2292] |

## Project Constraints (from AGENTS.md)

- Keep capture, semantic action and exploration responsibilities distinct; use the exact domain terms “AuditTransaction”, “AuditChange”, “AuditAction”, “AuditContext”, “ActorRef” and “Correlation” consistently. The source defines those six names in its Domain Language list. A transaction is not a request or action. [VERIFIED: AGENTS.md:19-28]
- Preserve Phoenix LiveView/HEEx and PhoenixStorybook in the example/dev/test boundary; do not use React or Fablebook. [VERIFIED: AGENTS.md:148-153,190-193]
- Use brand/ as approved identity; read BRAND.md, brand.json and assets README before UI work. [VERIFIED: AGENTS.md:138-146]
- Tie stories to existing jobs/routes/states and inventory; create no parallel registry. Keep normal business data separate from stress values. [VERIFIED: AGENTS.md:148-173]
- Keep behavior/API churn low unless a concrete blocker exists; add no dependency/CI job for this phase. [VERIFIED: AGENTS.md:148-179; .planning/phases/255-storybook-the-core-investigation/255-CONTEXT.md]
- Keep static story proof separate from mounted routing, auth, interactions, accessibility, focus and visual proof; automate facts instead of creating manual UAT. [VERIFIED: AGENTS.md:93-107,166-179; .planning/phases/255-storybook-the-core-investigation/255-CONTEXT.md]
- Use repository-relative links in committed planning documents; machine-local paths belong in chat. Before phase research/verification, read the research and delivery convention and reuse accepted decisions unless evidence changes. [VERIFIED: AGENTS.md:88-91,114-120]
- Preserve the trigger-backed capture boundary and do not present Threadline as a SIEM, event-sourcing system, pgAudit replacement or data warehouse. This story does not change capture or public APIs. [VERIFIED: AGENTS.md:78-86]
- Follow the v1.49 milestone review loop after Phase 256; this phase does not declare UI complete. [VERIFIED: AGENTS.md:166-179; .planning/phases/255-storybook-the-core-investigation/255-CONTEXT.md]
- Prefer named verification entrypoints and background managed sessions with retained logs/status. A timeout alone does not justify taking focus. [VERIFIED: AGENTS.md:30-68,72-76]
- Do not silently exclude suites from mix test; preserve docs/test contract alignment. [VERIFIED: AGENTS.md:70-76]

## Sources

### Primary (HIGH confidence)
- Phase 255 context; Phase 254 story map and verification; requirements and roadmap.
- Local locked dependency manifest/lock and installed PhoenixStorybook 1.2.0 source.
- Local story files, wrapper, fixtures, components, scenario manifest/seed, inventory, tests and brand assets.

### Official documentation (MEDIUM confidence)
- Current PhoenixStorybook Story documentation resolves to v1.5.0: https://phoenix-storybook.hexdocs.pm/PhoenixStorybook.Story.html
- Official changelog: https://github.com/phenixdigital/phoenix_storybook/blob/main/CHANGELOG.md
- OWASP ASVS taxonomy and current stable version used for the security table: https://github.com/OWASP/ASVS/blob/v5.0.0/5.0/docs_en/OWASP_Application_Security_Verification_Standard_5.0.0_en.csv and https://asvs.owasp.org/
- The 1.2.0 HexDocs URL could not be reached in this lookup. Exact API claims above were verified against the installed 1.2.0 source, not inferred from the newer docs.

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH — local manifest, lock and installed package source were inspected.
- Architecture: HIGH — story, fixture, component, seed and inventory sources were inspected.
- Pitfalls: HIGH — boundaries are explicit in locked context and Phase 254 map; newer docs do not override local source.

**Research date:** 2026-11-15<br>
**Valid until:** 2026-12-15 for this pinned stack and scope; recheck installed source before a version change.
