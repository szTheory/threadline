# Phase 255: Storybook the Core Investigation - Context

**Gathered:** 2026-11-15
**Status:** Ready for planning
**Source:** Maintainer-approved v1.49 roadmap and multi-milestone UI direction; Phase 254 source map

<domain>
## Phase Boundary

Add a bounded, deterministic PhoenixStorybook example for the ordinary Acme #4521 Support investigation, using shared production renderers where the Phase 254 map found a faithful composition. This is one incremental UI milestone in a longer Storybook-led program. Keep behavior and public API changes out of scope; Phase 256 owns mounted journey checks and matched visual evidence.

</domain>

<decisions>
## Implementation Decisions

### Scope and product behavior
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

</decisions>

<specifics>
## Specific Ideas

- Accrue's transferable lesson is to review the operator's job and complete flow rather than equating catalog coverage or green checks with a coherent task. This phase pilots a small, representative excerpt; it does not copy Accrue's domain, personas, stack or waiver decisions.
- The Phase 254 map proposes `UI.Page.detail_header/1`, `UI.Display.ref/1`, `UI.Display.full_value/1` and `UI.Display.value/1` for a static Transaction identity/value excerpt, and excludes stream, route, repository, query, navigation, focus and clipboard behavior.
- Fablebook contributes only the jobs-first and small-to-large review principle. Keep the existing PhoenixStorybook and LiveView stack.

</specifics>

<canonical_refs>
## Canonical References

**Downstream agents MUST read these before planning or implementing.**

### Approved scope and decisions
- `.planning/ROADMAP.md` — Phase 255 goal, requirements and success criteria.
- `.planning/REQUIREMENTS.md` — STORY-01 and STORY-03 acceptance.
- `.planning/MILESTONE-ARC.md` — v1.49 boundaries, multi-milestone UI horizon and review loop.
- `.planning/phases/254-scope-the-core-investigation-stories/254-STORY-MAP.md` — exact candidate, source map and proof limits.
- `.planning/phases/254-scope-the-core-investigation-stories/254-VERIFICATION.md` — verified facts and explicit limits.

### Brand and implementation
- `AGENTS.md` — stack, integration, verification and brand constraints.
- `brand/BRAND.md`, `brand/brand.json`, `brand/assets/README.md` — approved identity, voice, tokens and assets.
- `examples/threadline_phoenix/storybook/` — current Storybook structures and examples.
- `examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/` — current Storybook fixtures and wrapper.
- `examples/threadline_phoenix/mix.exs` and `mix.lock` — installed PhoenixStorybook version and dependency boundary.
- `lib/threadline/operator_surface/ui/page.ex` and `lib/threadline/operator_surface/ui/display.ex` — production component APIs and rendering semantics.
- `examples/threadline_phoenix/e2e/support/operator-journey-inventory.json` — canonical job/scenario/route/fixture/state/proof ledger.

</canonical_refs>

<deferred>
## Deferred Ideas

- Broader JTBD/screen/state Storybook inventory and additional user journeys for later UI milestones.
- Mounted behavior validation, keyboard/accessibility and responsive checks, matched source-bound screenshots and independent whole-task review (Phase 256).
- Long-content stress data, unrelated backlog, persistence/connection work, public API changes and functional refactoring.
- Remaining UI feedback/cleanup after the maintainer reviews v1.49 at its milestone boundary.

</deferred>

---

*Phase: 255-storybook-the-core-investigation*
*Context recorded: 2026-11-15 from prior maintainer decisions and approved planning artifacts*
