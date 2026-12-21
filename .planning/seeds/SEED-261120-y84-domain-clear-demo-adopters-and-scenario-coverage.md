---
id: SEED-261120-y84
status: dormant
planted: 2026-11-20
planted_during: v1.53 review
trigger_when: when planning the next demo-adopter or scenario-portfolio milestone after v1.53 review
scope: medium
related:
  - SEED-008
audit_acknowledged:
  milestone: v1.53
  at: 2026-11-20
  status: dormant
---

# SEED-261120-y84: Domain-clear demo adopters and realistic scenario coverage

## Why This Matters

The current names Acme and Globex do not tell a reader what kind of business is using
Threadline. Storybook data is more useful for design review and coverage when it comes from
recognizable software jobs: dispatch, orders, patient records, account sync, and similar
workflows. The maintainer wants future demo-adopter names to communicate their industry or
domain, with Fablebook's naming as inspiration.

Sensitive-data domains are useful stress tests for Threadline's access boundaries, redaction,
and failure states. They should use fictional data and precise product claims; Threadline
does not promise regulatory compliance.

## When to Surface

**Trigger:** when planning the next demo-adopter or scenario-portfolio milestone after the
v1.53 Actor History review.

Keep the current Acme and Globex fixtures stable during v1.53. Before that later milestone,
confirm how those names map to the current demo model: they are tenants in the example help
desk, while the desired portfolio may include separate fictional host applications. Recommend
domain-clear replacements and a coherent scenario structure before changing data or references.

## Scope Estimate

**Medium.** An impact scan found Acme/Globex references in 47 repository files and 555 matching
lines in the example app. The names appear across seeded data, manifests, docs, PhoenixStorybook,
the journey inventory, tests, and browser scenarios. Do not perform a blind global replacement;
distinguish business names from fixture IDs, story slugs, proof references, and historical notes.

## Scenario Direction

- Keep Threadline's approved identity and visual system across every scenario. Fablebook is a
  source of domain and naming ideas, not a white-label direction.
- Reuse domain patterns from existing fictional products before inventing another adopter:
  Logistify for dispatch handoffs and route status; Shopadelic for inventory, orders, and refunds;
  Clinicly for sensitive records, access denial, redaction, and failed-save/retry boundaries;
  Finanza for account sync, transaction categorization, and retry boundaries. Chatly and Classwell
  remain later candidates where their workflows add distinct audit cases.
- Brand books are optional. Domain records, personas, job flows, failure modes, and naming can
  inspire Threadline fixtures without importing another product's colors, typography, or assets.
- Treat healthcare and finance examples as synthetic stress scenarios. Show what Threadline
  records, who can see it under host-provided scope, what is redacted, and what failed. Avoid
  language implying Threadline itself guarantees privacy, security certification, or compliance.
- Vary business context, human/service-account/job actors, AuditActions, AuditTransactions,
  AuditChanges, realistic values, and timestamps. Keep normal examples plausible and internally
  consistent; keep stress data clearly separated.
- Extend the existing PhoenixStorybook catalog and
  `examples/threadline_phoenix/e2e/support/operator-journey-inventory.json`. Preserve the
  static-story versus mounted-proof boundary and do not add a parallel adopter or coverage
  registry.

## Provenance

- The current Fablebook checkout is at `141b8615d886589e765265feba44aa859234988f` and includes
  `docs/research/TWINS.md`, which lists the fictional showcase products.
- Detailed brand books and records were inspected in preserved Fablebook snapshot
  `71d93704fcd5689fc9c600e558b47ebfe01a6a8d` (2026-11-13), including
  `docs/brand/logistify/BRAND.md`, `docs/brand/clinicly-handoff/clinicly-brand/BRAND.md`,
  `docs/brand/shopadelic-handoff/shopadelic-brand/BRAND.md`,
  `docs/brand/finanza-handoff/finanza-brand/BRAND.md`, and their corresponding fictional
  records under `docs/brand/*/records/`.
- These Fablebook materials are static fictional examples, not runnable adopter apps or
  evidence of Threadline customers. Threadline's earlier Fablebook transfer research is
  `.planning/research/2026-11-10-brand-admin/fablebook.md`.
- Current Threadline portfolio notes and earlier candidate triage are in
  `.planning/seeds/SEED-008-operator-ui-carry.md`.

## Execution Notes

At milestone planning, map each proposed adopter to current jobs, routes, states, fixtures,
domain terms, and proof owners. Choose names only after that mapping. Migrate the demo manifest,
seed data, documentation, Storybook scenes, journey inventory, and assertions together. Keep
stable IDs and route contracts unless the plan explicitly identifies them as presentation-only.
Use executable checks to prevent contradictory business names, actor context, operation labels,
field-change counts, timestamps, and scenario provenance.
