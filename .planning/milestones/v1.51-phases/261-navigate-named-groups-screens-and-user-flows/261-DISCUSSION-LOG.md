# Phase 261: Navigate Named Groups, Screens, and User Flows - Discussion Log

> **Audit trail only.** Decisions are captured in `261-CONTEXT.md`.

**Date:** 2026-11-18  
**Phase:** 261-Navigate Named Groups, Screens, and User Flows  
**Areas discussed:** Catalog levels and ownership, screen-state navigation, Acme investigation flow, traceability and proof boundaries

---

## Catalog levels and ownership

The user asked to continue the systematic catalog work through this milestone without routine feedback. Existing v1.51 requirements, Phase260 reconciliation, and catalog research already select PhoenixStorybook's native hierarchy. The auto-mode recommendation is to create individually named stories for the six existing groups, reconcile the duplicate Groups/Patterns galleries by responsibility, and move the Acme story into User Flows while preserving its excerpt owner.

**Selected:** Recommended native hierarchy and focused story ownership.

## Screen-state navigation

The user asked that variations be split out so individual cases can be inspected independently. Existing Exports and Retention screens currently loop over several static states on one page. The auto-mode recommendation is to retain one screen area per supported route and make each independent static state separately browsable using PhoenixStorybook's native page structure and existing shared renderers/fixtures. Coverage remains its existing focused static verdict.

**Selected:** Recommended independent screen-state entries, with the implementation using the page API supported by PhoenixStorybook 1.2.0.

## Acme investigation flow

The user wants the catalog to extend from components and groups to screens/areas and user flows. The existing Acme #4521 scenario and mounted owners already supply supported steps and proof. The auto-mode recommendation is a documentation/overview story that links to named screens and mounted owners, explicitly labels the transaction excerpt and unsupported portions, and does not simulate live behavior.

**Selected:** Recommended flow overview sourced from the canonical journey inventory.

## Traceability and proof boundaries

The existing requirements and project instructions already designate `operator-journey-inventory.json` as the only canonical coverage ledger. The auto-mode recommendation is to update its route/anchor/source/proof links in place, retain mounted ownership of runtime claims, and update existing checks.

**Selected:** Recommended use of existing inventory and proof owners; no new registry, dependency, route behavior, or recurring CI lane.

## Reviewed Todos (not folded)

- `Run the local gate on its own ephemeral Postgres (bin/with-test-postgres)` matched at 0.5 due to a generic `its` keyword and `ci` area. It is unrelated to Storybook catalog scope and was not folded.

## the agent's Discretion

- Exact story paths, folder labels/order, and internal helper design.
- Use native page variation support if available; otherwise give each independent screen state a focused page entry.
- Determine exact supported Acme flow links and explicit omissions from the canonical inventory and mounted tests.

## Deferred Ideas

- Future UI surfaces and flows remain in the existing rolling requirements/backlog, outside this current-catalog phase.
