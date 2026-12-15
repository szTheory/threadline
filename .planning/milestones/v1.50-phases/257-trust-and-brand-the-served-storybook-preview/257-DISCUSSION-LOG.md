# Phase 257: Trust and Brand the Served Storybook Preview - Discussion Log

> **Audit trail only.** Do not use this log as input to planning or execution; decisions are in `257-CONTEXT.md`.

**Date:** 2026-11-16  
**Phase:** 257-trust-and-brand-the-served-storybook-preview  
**Areas researched:** served render boundary; overlay story behavior; brand/font proof and scope

---

## Served render boundary

| Option | Description | Selected |
|---|---|---|
| Keep the inline PhoenixStorybook sandbox and fix current defects through the Threadline wrapper/shared production styles | Preserves the production rendering boundary; requires verifying the actual served source first. | ✓ |
| Use iframes for the affected stories | Isolates viewport/document behavior but changes the normal review environment and should be evidence-driven. | |
| Restyle PhoenixStorybook chrome globally | Could make the page look uniform but crosses the approved Threadline-content/tooling boundary. | |

**User's choice:** No separate architectural choice remained after the approved v1.50 boundary. The agent recommendation follows the user-approved roadmap.

## Overlay story behavior

| Option | Description | Selected |
|---|---|---|
| Keep trigger-based dedicated modal/drawer stories and close paths | Shows the open overlay only when selected; an overlay covering its canvas is expected. | ✓ |
| Start the overlay open inside a composite page | Obscures the page and risks presenting an unrelated blocking overlay as the primary content. | |
| Build a broad overlay catalog or new story abstraction | Expands beyond the reported issue and is not needed by the existing component pattern. | |

**User's choice:** The user clarified that outside click can close the overlay; no new behavior was requested. Confirm route/revision where the report differs from current source.

## Brand and font proof

| Option | Description | Selected |
|---|---|---|
| Rely only on source token/font parity checks | Proves source contracts but not that the served Storybook document loads and applies them. | |
| Reuse source contracts and add focused proof in existing Storybook browser tooling | Distinguishes served font loading and computed roles from source-only parity without adding a dependency or lane. | ✓ |

**User's choice:** No separate proof-method choice remained; this satisfies the already-approved PREVIEW-01/BRAND-01 success criteria.

## Scope

| Option | Description | Selected |
|---|---|---|
| Reproduce the named routes and fix current defects, including shared causes | Meets approved scope while preventing old captures from widening the work. | ✓ |
| Repair every Storybook story and state in this phase | Turns preview foundation work into the broader multi-milestone catalog program. | |

**User's choice:** The approved phase boundary selects the bounded path. The unrelated always-open overlay found in the composite Patterns story is carried forward unless it reproduces as part of a named report.

## Agent discretion

- Select exact representative content and widths for the required current-source proof.
- Diagnose whether a reproduced issue belongs to the served assets, Threadline shared CSS, or a story's composition.
- Keep static visual proof distinct from mounted behavior and accessibility proof.

## Deferred ideas

- Later cleanup of the always-open overlay in the composite Patterns story, if still present and not required to resolve a named Phase 257 report.
- Further jobs-first Storybook coverage in Phase 258 and later milestones.
- Any new iframe policy, chrome rebrand, dependency, UI framework migration, or broad screenshot/CI expansion.

---

*Phase: 257-trust-and-brand-the-served-storybook-preview*
*Discussion log generated: 2026-11-16*
