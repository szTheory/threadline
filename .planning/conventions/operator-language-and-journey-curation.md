# Operator language and journey curation

This convention keeps Threadline's domain model, user-facing language, operator
jobs, actors, screens, and flows aligned as the Admin catalog grows. It turns
maintainer feedback and source evidence into reusable product guidance without
creating a second catalog or treating every one-off phrase as a global rule.

## One shared model

Use each existing source for the part it owns:

| Question | Source of truth |
| --- | --- |
| What does a Threadline concept or operation mean? | `GLOSSARY.md`, the domain reference, and the implementation/API contract |
| Who may use a route and under what scope? | The mounted route, host authorization/scope callbacks, and its `access` entry in `examples/threadline_phoenix/e2e/support/operator-journey-inventory.json` |
| Why is the operator here and what outcome are they seeking? | The route's canonical `jobId` and `job` in that same journey inventory |
| What states, fixtures, source locations, and proof belong to the route? | The same journey inventory; extend its existing route entry instead of creating another registry |
| How is the job explained and presented? | The production screen copy and its PhoenixStorybook screen/flow documentation |
| What behavior has actually been proved? | The mounted/test owners listed by the inventory and their current, source-bound receipts |

Keep public module, configuration, route, event, and persisted-field identifiers
stable unless a separate compatibility decision authorizes a change. User-facing
language can be clearer without renaming the implementation contract.

## Reconcile a job before polishing its screen

For each affected job, connect these facts in order:

1. **Start condition:** when would an operator need this task, and what prompted it?
2. **Role and authority:** who can perform it according to the actual route gate? Use
   only the narrowest role the source supports. Do not invent a persona or claim that
   a support reader, developer, or application administrator has access without proof.
3. **Desired outcome:** write one plain sentence describing the decision or result the
   operator needs, not the page/module they visit.
4. **Evidence and scope:** name what the page reads or compares, its denominator, and
   any important boundary. Say what a positive result establishes and what it does
   not establish.
5. **Flow:** connect entry, inspection, decision, useful next step, and completion.
   Remove navigation that does not advance that job. Screen instructions must use the
   same action names that appear on the screen.
6. **States and proof:** retain separate states only when they change the operator's
   interpretation, decision, or recovery. Link each meaningful state to a faithful
   fixture and the mounted owner that proves live behavior.

When evidence points to a different operator job, keep its work in the existing owning
screen and flow. The current Redaction distinction is concrete: comparing field rules
requires an installed Threadline trigger, while installing a missing trigger is Audit
coverage setup. Redaction can provide a short, contextual link to Coverage, but should
not turn that setup gap into a field-rule mismatch row or combine both recoveries into
one result matrix. Do not force separate jobs onto one screen just because their data is
related. Keep each task's status, decision, and recovery with its owning route; link to
the other job only when that handoff is useful. Prefer an existing route/job over adding
a new one.

The canonical job sentence, actor/access facts, state names, fixture identity, and
proof owners should agree across the inventory, visible screen, story description,
flow guide, and assertions. If a change is only a presentation example, label it as
static and identify controls that do not work; do not let the story imply a live
query, permission check, refresh, or result.

## First-time operator review

Before presenting a screen or flow for review, read it as someone unfamiliar with
Threadline and ask:

- Why did I arrive here, and what decision should I make?
- What is being checked, where did each side of the comparison come from, and what
  exactly does the count include?
- Does a status say what matched or failed, for how many of what total, and what it
  does not prove?
- Does the page run this check on entry? If there is another action, what new value
  does it provide? Show a timestamp only when it changes the operator's decision.
  A LiveView WebSocket carries server updates; it does not poll or rerun a database
  query by itself.
- Are zero counts, metadata, repeated links, and collapsed detail earning their
  space? Are the differences that change the decision already visible?
- For each failure or empty state, can I tell why this state exists and what useful
  recovery is available without guessing or exposing private diagnostics?
- Does every control look and behave like its real counterpart? Are static stories
  clearly identified as examples?
- Are Threadline storage, host-app tables/configuration, database-installed behavior,
  historical audit records, and export files kept distinct?

Also review the task as a whole for coherent grouping, visual hierarchy, readable
counts, accessible names and status, keyboard use, both themes, and narrow/wide
layouts. Use the Impeccable Operate/Read lens appropriate to the surface. Do not
confuse a visual critique with evidence of a product defect.

For a routine healthy state, keep the object the operator came to inspect in front.
Do not promote expected success into a large alert when the absence of an issue is
enough; reserve status banners for outcomes that change the operator's next
decision. Avoid repeating that status as a second group heading and count. Put
exceptions before ordinary items, then show ordinary items directly. When a scope
value only identifies those items, qualify each item instead of spending a separate
block on one fixed value; keep a selector only when there is a real choice.

Keep semantic callouts on one shared component and one visual structure. Change the
variant for information, warning, or error; do not hand-style separate pages into
different warning cards. Use an informational status for a neutral empty state such
as no tables configured, a warning when the operator should review setup, and an error
when the check itself failed. The panel's shared spacing and type should stay stable
across those variants.

## Storybook preview surface

Render Threadline stories on the Threadline app surface for the selected light or
dark mode. Paint both the production preview wrapper and PhoenixStorybook's outer
sandbox so a host sizing boundary cannot expose the white canvas around lower content.
A screen's app background should continue behind its full preview, including content
that extends beyond the first viewport. Component-level warning, error, and raised
surfaces remain their own semantic layer; do not add a second alert fill to hide a
missing canvas background. Keep the product preview surface separate from the
PhoenixStorybook sidebar and toolbar. Use a Storybook background selector only to
inspect a deliberate alternate contrast context, not as the default app theme. See
[`2026-11-22-storybook-canvas-surface.md`](../research/2026-11-22-storybook-canvas-surface.md)
for source notes and trade-offs.

PhoenixStorybook page stories sit in a fixed-height flex column. Let the rendered
sandbox fill spare preview height without shrinking below its content (`flex: 1 0
auto`) so long stories do not paint their lower sections over the Storybook canvas.
Verify a long page after scrolling, not just the first viewport.

Before asking the maintainer to recheck a preview, verify the active port belongs to
the authoritative checkout and that its response contains the changed source. That
proves which build is served, not that the browser applied the CSS or rendered the
intended layout. If the maintainer reports the same visual defect after a hard refresh,
treat it as a failed fix and inspect the actual containing boundaries; do not ask them
to keep refreshing to resolve source uncertainty.

## Keep Storybook taxonomy close to the thing being shown

- A component owns its meaningful scenarios and variations. A screen's ordinary,
  error, empty, and boundary outcomes stay as separate screen stories when they change
  the operator's decision or recovery.
- Give a composition its own catalog entry only when it is a cohesive group of
  production components worth reusing or reviewing together. Do not split labels,
  counts, and layout fragments into components just to fill a taxonomy.
- Keep complete jobs under User Flows. When several peer outcomes belong to one screen
  family and reviewers lose time returning to the sidebar, add compact links among those
  screens near the top of each story description. Keep that navigation local to the
  family and use existing story paths; do not create a second catalog registry or a
  global duplicate of the sidebar.
- When a component story has many meaningful variations, add a compact jump list to
  PhoenixStorybook's native variation anchors. For data-heavy previews, give the
  production component the full preview width and reference deterministic fixtures in
  generated source instead of repeating large literal data maps. Split variations into
  separate stories only when they serve distinct review purposes; the long-list case
  may remain a single focused variation.
- Keep foundations only when they offer concrete, reusable design guidance. Do not
  add placeholder token pages to make the catalog look complete.
- Put fixture provenance, static-preview limits, and Storybook-only guidance in native
  story documentation. Do not render phrases such as “in the live page” inside the
  production component just because a story uses it.
- Verify the actual brand assets, fonts, and tokens before calling a screen generic.
  Also check whether the preview includes the production shell and wordmark; correct
  tokens alone do not make an isolated page body read as a fully branded screen.
- A static story must not render a disabled native control when the example cannot
  change it. Show the selected value as read-only information, and show available values
  as text when they are needed to understand an error state. Keep real controls in the
  mounted page where they can perform their actual action.

## Handle feedback as evidence

Record feedback by the confusion it reveals, not as a pile of isolated copy edits.
For each observation, distinguish:

- **Observed:** what the reviewer did not understand, expected, or could not operate.
- **Verified:** what source, behavior, and tests establish today.
- **Inference:** a likely cause or user expectation that has not been established.
- **Decision:** the bounded change supported by that evidence.

Repeated confusion about terms, scope, status meaning, or recovery is a signal to
repair the shared model and all affected representations. A one-screen observation
becomes a cross-catalog rule only when it reflects a reusable principle. Promote
high-signal terms and distinctions to `GLOSSARY.md`; keep route-specific details with
that route's inventory entry and phase review. Preserve unresolved uncertainty rather
than smoothing it into confident product language.

The first-time Redaction review and its source-checked findings are recorded in
[`266-MAINTAINER-REVIEW.md`](../phases/266-understand-and-inspect-redaction-policy/266-MAINTAINER-REVIEW.md).

For a healthy state, keep the confirmation brief and put the thing the operator came
to inspect in front. Show configured values once. Show both sets of values when there is a confirmed mismatch. When a source
cannot be read, identify what remains unknown and show only the values the
operator can verify from the available source. Name where a rule is configured,
how it reaches the live system, and which surface owns the next action. Reserve timestamps, caveats, and
recovery instructions for cases where they change the operator's next decision. Keep
the scope and denominator clear, and do not let a healthy rules match imply operational
health that the check did not measure. Do not describe a LiveView socket as continuous
database refresh; only a handled server event or explicit refresh can request fresh data.
