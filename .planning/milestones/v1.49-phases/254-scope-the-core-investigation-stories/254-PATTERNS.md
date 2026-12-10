# Phase 254: Scope the Core Investigation Stories - Pattern Map

**Mapped:** 2026-11-15
**Files analyzed:** 1 planning artifact
**Analogs found:** 1 / 1

## File Classification

| New/Modified File | Role | Data Flow | Closest Analog | Match Quality |
|---|---|---|---|---|
| `.planning/phases/254-scope-the-core-investigation-stories/254-STORY-MAP.md` | utility (planning evidence) | transform / index | `.planning/milestones/v1.48-phases/249-map-jobs-scenarios-and-the-brand-contract/249-01-SUMMARY.md`; canonical ledger: `examples/threadline_phoenix/e2e/support/operator-journey-inventory.json` | role-match |

## Pattern Assignments

### `254-STORY-MAP.md` (planning evidence, transform / index)

**Analog:** `249-01-SUMMARY.md` for concise map decisions; `250-UI-SPEC.md` for a complete task sequence; `operator-journey-inventory.json` remains the canonical route/job/state ledger.

**Source-linked map pattern** (`249-01-SUMMARY.md`, lines 81-85):

```text
- Mapped all eleven LiveViews and five HTTP seams ... in the existing semantic inventory. All routes have stable identities, job/action/state descriptions, production source locators, proof-owner references, and access facts.
- Kept transaction and transaction-history drawer as separate routes sharing `TransactionLive`. The Acme #4521 chain retains the seeded actor and correlation, dynamically resolved `ticket_replies` record ID, and origin-specific return context.
```

Reuse the discipline, not the old inventory's breadth: use the five existing IDs (`route.home`, `route.timeline`, `route.transaction`, `route.drawer`, `route.row`) as row keys, keep the shared job/scenario/fixture context concise, and point each row to its existing `sourceRefs`, `proofRefs`, and `uiCoverage` entries. Do not copy the route catalog or add a second state ledger.

**Task-sequence pattern** (`250-UI-SPEC.md`, lines 126-134):

```text
1. Enter Timeline with `table=ticket_replies&correlation_id=walk-acme-4521-close` plus any applicable committed `from` and `to` predicates.
2. Find the actual matching row and follow its `Open transaction` link. Select by correlation and applicable date predicates, assert the expected action, and resolve generated IDs from that row.
...
7. Return to Timeline through the existing validated local return route. Restore the original URL predicates and visible filters.
```

Use a short end-to-end reading order that preserves the real outcome and return context. Keep technical route/module names for traceability and Threadline's user-facing vocabulary for the task meaning. The inventory's `journeyOrder` and route IDs are the stable anchors; do not imply that this map or a Storybook page performs navigation.

**Story metadata and proof-limit pattern** (`examples/threadline_phoenix/storybook/operations/retention.story.exs`, lines 8-19):

```elixir
Read-only production history and estimate composition: route.retention /
job.operator-retention-operations, source-retention-preview, source-retention-6,
proof-retention-1 and proof-retention-2. Ordinary history matches the deterministic
completed-small14-row record. ... The pure fixtures use the existing manifest
identities ... Static composition cannot establish permissions, SQL counts,
persistence or reconnect safety.
```

For any recommended composition, record its canonical job/route/step, audience and actor/access context, ordinary fixture, represented state, source/proof references, and static-story limit. The Retention fixture and workflow are examples of wording and metadata only; do not reuse them as Acme investigation data.

**Inventory-link contract** (`examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs`, lines 356-371):

```elixir
catalog = Enum.find(inventory["resourceDispositions"], &(&1["id"] == "resource.storybook"))
reference = Enum.find(catalog["sourceRefs"], &(&1["id"] == "operations-#{kind}"))
surface = Enum.find(inventory["surfaces"], &(&1["routeId"] == route))
assert source =~ surface["routeId"]
assert source =~ surface["jobId"]
for proof <- surface["proofRefs"], do: assert(source =~ proof["id"])
```

Keep proposed-story references resolvable from the existing inventory. A registered proof owner is a locator, not a fresh acceptance result; preserve each proof reference's stated limitation.

**Evidence-limit wording** (`250-UI-REVIEW.md`, lines 66-67, 92):

```text
Empty, unavailable, and loading/error layouts ... were not among the inspected matched screenshots. Their runtime state handling is not called broken; their visual hierarchy was not independently observed here.
... human comprehension [is] unverified.
```

Label states as mapped, excluded/not applicable, or unassessed according to the ledger. Keep static composition review limited to content and layout. Mounted routing, authorization, query/return/focus behavior and database-backed history retain their current owners; automated review does not establish operator comprehension.

## Shared Patterns

### One canonical ledger

**Source:** `examples/threadline_phoenix/e2e/support/operator-journey-inventory.json` (`job.acme-4521-investigation`, `scenario.acme-4521-investigation`, five route IDs).
**Apply to:** All five map rows.

Use the existing route order and IDs. Summarize shared audience, seeded actor, scoped read access, ordinary fixture and intended outcome once where possible; cite the route-specific state, source and proof IDs instead of restating long inventory details. Keep the runtime-resolved row key explicit as runtime-resolved.

### Candidate versus exclusion

**Source:** `254-RESEARCH.md`, “Renderer and Storybook Findings.”
**Apply to:** Every mapped step/composition.

Name a bounded production-renderer composition candidate and explain what it can faithfully show. The transaction identity/value excerpt is the leading candidate. Exclude full Home/Timeline interactions, route links, the drawer lifecycle and database-backed Row history where static rendering would imply behavior Storybook does not provide. Do not force five full-page stories or propose duplicate markup/component extraction just to include a step.

### Separate proof owners

**Source:** inventory `proofRefs`; `250-UI-REVIEW.md`; Retention story `doc/0`.
**Apply to:** All rows and candidate compositions.

State whether a reference owns mounted flow behavior, a component/database contract, or static composition. Existing owner references do not mean the proof was freshly run for Phase 254. Do not transfer behavior claims to Storybook or call an uninspected visual state broken.

## No Analog Found

None. The repository has no prior standalone `STORY-MAP.md`; combine the compact source-linked summary style from Phase 249 with the route sequence from Phase 250 and preserve the existing JSON inventory as the ledger.

## Metadata

**Analog search scope:** Phase 249/250 planning artifacts, current PhoenixStorybook operations/group/pattern stories and story contracts, and the operator journey inventory.
**Tracked-source gate:** All named analog paths are git-tracked source/artifacts; no runtime mirror paths used.
**Pattern extraction date:** 2026-11-15
