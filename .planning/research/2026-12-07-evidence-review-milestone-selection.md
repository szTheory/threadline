---
date: 2026-12-07
milestone: v1.57 Evidence review
status: selected
---

# v1.57 Evidence review selection

## Checkout reconciliation

The repository-root checkout is authoritative for this selection. Its planning
state, roadmap, and newest archive all identify v1.56 as complete with no active
milestone; Phase 269 is the latest completed phase. The other listed worktree
is an older Phase 260 task checkout and is not a competing milestone state.

The current tree has uncommitted post-archive Storybook, UI, catalog, test, and
planning edits. Those edits were inspected and left in place. Do not revert or
stage unrelated source changes while creating the milestone artifacts. The
GSD initializer reports `latest_completed_milestone` as v1.51; this conflicts
with the hand-checked v1.56 archive, root ROADMAP, and STATE, so phase numbering
continues from Phase 269 at Phase 270. Hand-check STATE after its writer.

## Selection

The maintainer selected v1.57 **Evidence review** and confirmed that proof
history should return to the same subject and exact reference. The goal is to
give an authenticated admin a clear, accurate first-time and repeat-review path
through the existing Evidence capability, then catalog that complete task in
PhoenixStorybook.

The first-time walkthrough begins at Retention's existing **Review evidence**
handoff. That link filters to `retention_run`; it does not select a particular
reference. The operator then selects the Offboarded Co retention-run evidence
on Evidence, reviews its recorded snapshot and proof history, and returns to
that exact reference. A repeat-review example begins from the selected-reference
URL. Keep Retention and Evidence as separate jobs in the canonical journey
inventory.

Treat Offboarded Co as a retention-run boundary example. It is not an
account-departure flow. The `Proven` verdict
describes the stored snapshot; the UI does not independently re-run or verify
the retention purge, establish complete capture, or establish the absence of
other activity. Keep the current summary-only projection. Prior Phase 251
decisions hide Evidence detail, caller-supplied provenance extras, and actor
IDs. A typed display for the example's deletion counts would create a new
per-subject data-display contract; it is outside this milestone.

Use “Retention run” in operator-facing copy while keeping the compatible
`retention_run` URL/API value. Keep valid no-match, read-unavailable, and
host-capability-disabled states separate. Authentication denial is enforced by
the host and is not a screen to simulate in static Storybook. Static failure
examples omit Retry; mounted proof owns the actual recovery control. The
current Evidence route has no rendered loading state, so correct the inventory
to mark loading not applicable rather than inventing a preview. The existing
retry test proves a persistent outage remains distinct from no-match; it does
not prove a successful recovery.

## Implementation and proof boundaries

- Reuse the existing Threadline shell and production status/reference/empty
  state components. If a shared renderer is needed, extract only the Evidence
  summary and result presentation. Keep query parsing, authorization, reads,
  and Retry behavior in the mounted LiveView.
- Add native Storybook screen stories for the real populated and boundary
  states, plus a separate task walkthrough. Use deterministic fixtures and the
  canonical inventory; do not create a second job/persona/catalog registry.
- Use the exact return URL as the main new behavior assertion. Existing route
  and LiveView owners remain responsible for admin/support capability, selected
  reference, valid no-match, persistent read failure/Retry, copy behavior, and
  database-backed Offboarded Co semantics.
- Reconcile the inventory before rendering. Run its explicit route-evidence
  owner, then focused Storybook/render and LiveView/auth owners before any
  bounded browser check. That browser owner is not part of this selection work;
  avoid a full browser-suite claim. Review keyboard order/focus, long-reference
  reflow at 320 CSS pixels, and both themes through PhoenixStorybook.
- No new dependency, storage/schema change, public API, role, support scope, or
  Retention policy behavior is selected.

## Research record

The role fan-out covered product job and language, accessibility, domain
semantics, authentication and privacy, architecture, Phoenix LiveView and
PhoenixStorybook seams, existing proof owners, operations, and external primary
sources. A separate adversarial pass
confirmed the scope and clarified the generic Retention handoff and the
summary-only detail boundary. See [primary-source research](2026-12-07-evidence-review-primary-sources.md),
[Phase 251 inspection](2026-11-12-phase251/inspection.md), the
[journey curation convention](../conventions/operator-language-and-journey-curation.md),
and the [canonical journey inventory](../../examples/threadline_phoenix/e2e/support/operator-journey-inventory.json).

SEED-008 remains an operator-UI backlog, not a second inventory or automatic
scope bundle. Its older observations were not promoted into this milestone.

No product code, tests, app, database, or browser were run for this upstream
selection. The source report contains the primary links, installed package
version caveat, and proof limits.
