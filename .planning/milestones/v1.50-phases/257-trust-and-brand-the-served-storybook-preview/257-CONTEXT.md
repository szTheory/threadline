# Phase 257: Trust and Brand the Served Storybook Preview - Context

**Gathered:** 2026-11-16  
**Status:** Ready for planning

<domain>
## Phase Boundary

Make the current Threadline content in PhoenixStorybook a trustworthy place to review by reproducing the maintainer-reported pages against the current served checkout and assets, then applying the approved brand through existing shared production style owners. Keep PhoenixStorybook's tooling chrome recognizable. This phase owns PREVIEW-01 and BRAND-01 only; it does not complete the Storybook catalog or add the Coverage story assigned to Phase 258.

</domain>

<decisions>
## Implementation Decisions

### Establish what the browser is serving
- **D-01:** Treat the November 15 captures as leads, not proof of current defects. Match the running checkout/revision, actual Storybook route, served assets/styles, viewport, zoom, and both Threadline theme and Storybook color mode before classifying each report.
- **D-02:** Recheck the reported Data Table, Field, Foundations index, Operator Groups, Exports, and Modal examples. Repair only symptoms reproduced on the current source; prefer a shared existing style owner when a shared cause is confirmed. Do not turn this into a catalog-wide repair.
- **D-03:** A source token/font contract and a browser render establish different claims. Reuse the existing parity and font-byte tests, and use the existing Storybook browser check for served-font/render proof where needed. For font proof, wait for `document.fonts.ready`, load the approved face/weight combinations, verify matching `FontFace` entries are loaded, and inspect computed family roles. `document.fonts.check()` alone is not proof that the intended font exists or was used. Report limits for glyph fallback and visual captures honestly.

### Keep Threadline content and Storybook chrome separate
- **D-04:** Keep PhoenixStorybook's normal inline sandbox and its tooling chrome. Reuse `ThreadlinePhoenixWeb.Storybook.Wrapper` and `Threadline.OperatorSurface.Style.css`; fix defects at those existing owners or at the affected story when the defect is story-specific. Do not add a second Threadline-only style system, globally restyle PhoenixStorybook, migrate to iframes, or add a dependency without evidence that the existing boundary cannot support the required behavior.
- **D-05:** Apply the signed-off brand roles from `brand/` to Threadline content: Familjen Grotesk headings, Geist reading/table text, IBM Plex Mono identifiers/code, and both dark and light roles. Record both the Threadline `data-tl-theme` and PhoenixStorybook toolbar/color mode because they are separate controls. Preserve explicit operation/status words; color supplements the word.

### Keep overlays reviewable
- **D-06:** An open modal covering its canvas in a dedicated open-state story is expected. The dedicated Modal/Drawer examples should retain a clear trigger and real close path; composite pages should not start with an unrelated blocking overlay. The tracked Operator Groups page links to the Modal story rather than rendering it, so a report that it blocks the page must first be reconciled against the served route/revision.
- **D-07:** The tracked Patterns composite includes an always-open modal, a separate issue outside the reported route set. Carry it forward for a later bounded cleanup unless the current-source report check establishes that it is part of this phase's reproduced blocker. Do not make an additional always-open modal example or expand this phase into an overlay catalog project.

### Verification and scope
- **D-08:** Bind visual evidence to the candidate source and served CSS/JS/font identity, route, fixture/state, theme, viewport, and zoom. Show the relevant content and inspect local overflow/clipping; wrapper dimensions alone are insufficient. Reuse the existing Storybook smoke, brand parity/font owners, and story contracts. Run cheap consistency checks before longer checks and add no recurring CI lane or broad screenshot matrix.

### Agent discretion
- Choose the smallest diagnostics that distinguish stale/mismatched served code, Threadline content CSS, Storybook host styles, and story-specific composition.
- Select stable representative headings, reading/table content, and identifiers for font-role checks; a single sample need not claim every glyph is covered.
- Choose only representative current widths relevant to reproduced content and record untested conditions instead of implying broad responsive coverage.
- Refine task ordering and exact affected existing checks without changing the phase's boundary or weakening existing verification limits.

</decisions>

<specifics>
## Specific Ideas

- The user's reports named `/dev/storybook/data_display/data_table`, `/forms/field`, `/foundations/index`, `/groups/operator_groups`, `/operations/exports`, and `/overlays/modal`. Several screenshots were captured before recent Storybook/overlay cleanup, so inspect current source and serve conditions first.
- The user clarified that clicking outside the panel/modal can close it. Do not treat the expected open overlay or its dismissal behavior as a defect without a current-source reproduction.
- Use the approved identity in `brand/`; do not assume that Storybook's own chrome should be rebranded.
- Continue the larger UI program over multiple milestones: catalog supported jobs, domain language, and flows incrementally, with maintainer feedback and bounded quick cleanups between slices.

</specifics>

<canonical_refs>
## Canonical References

### Phase scope and proof boundary
- `.planning/ROADMAP.md` § Phase 257 — fixed goal, success criteria, constraints, and relation to Phase 258.
- `.planning/REQUIREMENTS.md` — PREVIEW-01, BRAND-01 and the out-of-scope boundary.
- `.planning/research/2026-11-16-v150-storybook-upstream-sanity-check.md` — current-source premise, pinned upstream references, evidence expectations, and prior cross-project findings.
- `.planning/conventions/research-verification-and-efficiency.md` — research, proof, dependency, and CI defaults.
- `examples/threadline_phoenix/e2e/support/operator-journey-inventory.json` — canonical supported job/catalog inventory; do not create a competing inventory.

### Brand and shared render owners
- `brand/BRAND.md`, `brand/brand.json`, and `brand/assets/README.md` — approved identity, font/color roles, assets, and usage constraints.
- `test/threadline/brandbook_token_parity_test.exs` — approved palette/contrast/operation role contract.
- `test/threadline/operator_surface/fonts_test.exs` — embedded font source and byte-level contract.
- `lib/threadline/operator_surface/fonts.ex` and `lib/threadline/operator_surface/style/01_tokens.css` — embedded font declarations and typography/theme tokens.
- `lib/threadline/operator_surface/style/09_responsive.css` and `lib/threadline/operator_surface/style/08_overlays_motion.css` — preview/responsive and overlay behavior owners to inspect if relevant.
- `examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/wrapper.ex` and `storybook.ex` — Threadline preview wrapper, stylesheet inclusion, and pinned Storybook setup.

### Reported stories and browser/contracts
- `examples/threadline_phoenix/storybook/data_display/data_table.story.exs`
- `examples/threadline_phoenix/storybook/forms/field.story.exs`
- `examples/threadline_phoenix/storybook/foundations/index.story.exs`
- `examples/threadline_phoenix/storybook/groups/operator_groups.story.exs`
- `examples/threadline_phoenix/storybook/operations/exports.story.exs`
- `examples/threadline_phoenix/storybook/overlays/modal.story.exs`
- `examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts` — existing served Storybook browser owner.
- `examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs` and `storybook_route_test.exs` — existing story and route contracts.
- `examples/threadline_phoenix/mix.lock` — PhoenixStorybook 1.2.0 and other version boundary; use pinned documentation/source rather than assuming newer APIs.

</canonical_refs>

<code_context>
## Existing Code Insights

### Reusable Assets
- `ThreadlinePhoenixWeb.Storybook.Wrapper.threadline_preview/1` injects the production `Threadline.OperatorSurface.Style.css/0` output into a `.threadline-ui` boundary and supplies dark/light/system theme selection.
- `Threadline.OperatorSurface.Fonts` compile-time embeds approved WOFF2 faces as CSS data URIs; separate font URLs may not exist to hash.
- Existing story route, wrapper, token parity, embedded-font, and Playwright Storybook checks already cover useful parts of the acceptance claim.

### Established Patterns
- PhoenixStorybook is pinned at 1.2.0 and uses the normal inline sandbox. An iframe is an available per-story escape hatch, not a default replacement for the preview boundary.
- Dedicated overlay stories use their own trigger and close assignments. An overlay's expected open state visually covers the underlying canvas; that alone is not a stuck Storybook page.
- `data-tl-theme` and PhoenixStorybook's toolbar mode are separate. Record both when comparing rendered output.
- Static Storybook evidence and mounted LiveView/browser behavior are separate proof boundaries; do not claim one establishes the other.

### Integration Points
- Shared style corrections affect both mounted operator surfaces and Storybook because the wrapper reuses the production stylesheet; check affected existing mounted owners if a shared style changes.
- The user-reported pages may be stale relative to recent cleanup. Confirm what the running app actually serves before using their appearance as a baseline.
- The source-visible always-open overlay in the Patterns composite is not among the reported paths and remains deferred unless evidence ties it to a reported blocker.

</code_context>

<deferred>
## Deferred Ideas

- Cataloging every supported job/state and completing additional end-to-end operator journeys; proceed incrementally over later milestones.
- A narrow cleanup of the always-open modal on the composite Patterns page, unless current-source evidence makes it part of a Phase 257 reported defect.
- PhoenixStorybook iframe migration, host chrome rebranding, a public host branding API, runtime token migration, React/Fablebook adoption, new dependencies, broad screenshot matrices, and permanent CI expansion.
- Phase 258's Coverage Readiness story and its production-renderer fit gate.

</deferred>

---

*Phase: 257-trust-and-brand-the-served-storybook-preview*
*Context gathered: 2026-11-16*
