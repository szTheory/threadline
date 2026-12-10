---
id: SEED-261125-gbu
status: dormant
planted: 2026-11-25
planted_during: v1.55 Phase 267 execution
trigger_when: >-
  When the maintainer explicitly moves from the UI-first sequence to a first CLI
  slice, after reviewing the current operator UI baseline. Consider an API only
  if CLI work establishes a concrete need for remote agent diagnosis or repair.
scope: large
related:
  - SEED-008
audit_acknowledged:
  milestone: v1.55
  at: 2026-12-05
  status: dormant
---

# SEED-261125-gbu: LLM-agent access through a task-led CLI and later API

## Signal

On 2026-11-25, the maintainer proposed this order: first get the Admin/Operator UI
to a useful reviewed baseline; then explore a GitHub-CLI-like command line that
makes Threadline easier for LLM agents to use; later consider an authenticated API
so an authorized agent can diagnose and potentially fix issues. The CLI and API
should follow Threadline's user jobs and personas. JWT and OAuth were examples,
not a selected authentication design.

This records strategic direction for future planning. It does not add work to
Phase 267 or select the next milestone.

## Why This Matters

Threadline already exposes useful operator and diagnostic capabilities through
its library, Mix tasks, HTTP examples, and operator UI. A job-led CLI could make
those capabilities easier to discover and operate from agent workflows while
keeping command meaning tied to the real adopter jobs. A later remote interface
could support diagnosis or repair workflows where local commands are insufficient.

## Staged Direction

1. Continue the bounded, task-first Admin/Operator UI program. Let the maintainer
   review a useful baseline and explicitly choose when to start the first CLI
   slice; do not define an artificial point at which the overall UI is complete.
2. Explore an agent-friendly CLI around one existing user job at a time. Treat
   the `gh` CLI comparison as an interaction model, not a decision to ship a
   standalone executable. First assess the eleven supported `mix threadline.*`
   tasks and their documented options, outputs, and safety boundaries.
3. Consider an authenticated API only if the CLI work demonstrates a concrete
   remote-access need. Diagnose-first and possible repair are user intent; the
   authority to propose, preview, or apply changes remains a design decision.

Use the existing persona/domain model and canonical operator journey inventory
for job selection and vocabulary. Extend the existing inventory where it fits;
do not create a parallel persona, JTBD, route, or proof registry.

## Open Decisions for Future Research

- Which supported job should anchor the first CLI slice, and which persona is
  doing that job?
- Should the interface extend existing Mix tasks, add another distribution
  surface, or combine both? What machine-readable output and exit behavior do
  agents need while keeping human use clear?
- What concrete need would justify a remote API after CLI workflows are mapped?
- If an API is justified, who issues credentials and owns authentication,
  authorization, tenant scope, revocation, and rate limits? JWT and OAuth remain
  unselected alternatives.
- How does an authenticated client or agent principal relate to the operator
  and to `ActorRef`? Preserve the distinction between the person/client invoking
  a tool and the actor recorded for an audited change.
- Which operations are read-only diagnosis, recommendations, previews, or
  mutations? What least-privilege boundary, confirmation policy, idempotency,
  recovery, and sensitive-data/redaction rules apply to a repair?
- How will request/job provenance, correlation, and repair outcomes connect to
  Threadline's action and audit records without treating an LLM call as an
  audited change by itself?

Resolve these through evidence-led research and an explicit scope decision before
designing a public API or allowing autonomous repairs. Keep LLM calls out of CI;
prefer deterministic command/API contract and behavior checks.

## Scope Estimate

**Large; likely several stages.** UI continuation, an initial CLI job, and any
remote API/authentication work should be bounded and planned separately. The
current evidence does not justify a detailed estimate or an API commitment.

## Provenance and Existing Evidence

- **Origin:** maintainer direction in the 2026-11-25 conversation recorded above.
  This is product intent, not implementation or adopter-demand evidence.
- **UI-first context:** the current rolling plan treats operator UI refinement
  as a multi-milestone program and selects work from current jobs and evidence;
  see [MILESTONE-ARC](../MILESTONE-ARC.md#ranked-rolling-candidates),
  [MILESTONE-GUIDE](../MILESTONE-GUIDE.txt), and the ongoing UI guidance in
  [AGENTS.md](../../AGENTS.md).
- **Existing CLI:**
  [configuration-and-commands.md](../../guides/configuration-and-commands.md#commands-available-to-host-projects)
  lists eleven supported Mix tasks. `mix threadline.incident` already supports
  human-readable and JSON output; see the companion task in
  [operator-surface.md](../../guides/operator-surface.md).
  These are the starting evidence for CLI discovery, not proof that a separate
  agent-specific executable is needed.
- **Existing API example:**
  [domain-reference.md](../../guides/domain-reference.md#example-incident-json-v111)
  documents an authenticated incident JSON path in the example app. It also
  states that production hosts retain tenancy and richer authorization; this
  example is not a general Threadline API authentication contract.
- **Jobs and language:**
  [operator-language-and-journey-curation.md](../conventions/operator-language-and-journey-curation.md)
  and the existing
  [operator-journey-inventory.json](../../examples/threadline_phoenix/e2e/support/operator-journey-inventory.json)
  own the operator jobs, supported roles, states, fixtures, and proof links.
  The broader personas and domain boundaries are in
  [audit-lib-domain-model-reference.md](../../prompts/audit-lib-domain-model-reference.md#10-personas).
- **Security and verification constraints:**
  [MILESTONE-GUIDE](../MILESTONE-GUIDE.txt) keeps host authentication and policy
  authoritative and LLM calls out of CI. The existing
  [domain-reference](../../prompts/audit-lib-domain-model-reference.md#22-security-and-policy-model)
  distinguishes access to audit data, exports, redaction, and cross-tenant data.
- **Related active UI carry:** [SEED-008](SEED-008-operator-ui-carry.md) tracks
  revalidation of earlier operator-UI findings. This seed records the later
  agent-access direction and does not absorb those UI findings.

## When to Surface

**Trigger:** when the maintainer has reviewed the current UI-first baseline and
explicitly chooses to scope the first CLI job. Revisit API access later only if
that work shows a concrete remote agent use case.

Surface this seed during `$gsd-new-milestone` when the trigger matches. Keep the
current v1.55 scope and the remaining UI roadmap intact until then.
