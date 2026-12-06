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

## Extend the catalog one operator job at a time

Use the existing journey inventory to choose and curate each job. Trace it from
the operator's entry point through the decision and next action. Walk it once
as a first-time operator who needs clear meaning and recovery, then as a repeat
operator who needs a short path to the same result. Both walks use the same
production route and host authorization. Capture what is already covered, what
the job still needs, and which production composition owns each gap.

Follow the job down through its screens, sections, patterns, and primitives.
Add coverage at the level where the state or interaction changes. Keep
variants together when they share a composition. Reuse the existing building
blocks and extract a shared renderer when the mounted view and story need the
same composition. Review it in the flow and on its own. Apply Impeccable to
each new or changed UI slice with the approved brand colors, typography, status
language, and spacing in the Threadline brand book.

Use deterministic, plausible records from a recognizable workflow for
ordinary, error, and boundary examples. A long identifier, repeated human name,
or large result set needs a believable source just as the ordinary example
does. Keep fixtures that test privacy or layout limits distinct from ordinary
examples. Use the same scenario across levels when they show the same event.
Check route, story, fixture, and proof references before starting a browser or
database suite. Use the preview to judge hierarchy, reflow, keyboard operation,
and theme. Use mounted checks for real permissions, navigation, queries, and
mutations. A catalog entry records what can be reviewed, and the mounted owner
records what the application actually does.

## First-time operator review

Timeline is the operator landing screen. Keep the mount URL as an authorized
redirect to Timeline, including any supplied filters. Use the Timeline form
for correlation searches and its saved-search controls for repeated searches.
Use **Record history** for a known table and record id, and keep the applied
Timeline filters on return. Let Coverage, Exports, and Retention report the
status each screen can establish and help resolve. Let Storybook describe the
fixture's starting situation. Use the brand tagline in brand material and a
task or destination name as the screen heading.

Keep Timeline’s first view search-first. Order the fields Correlation ID,
Table, From, To. Give the count to the results and use whitespace to separate
Record history. Put the actor ID and type in readable text while preserving
the full ActorRef for copying. Explain limited record access in plain text.
In filter pattern stories, allow native input and date-picker interactions
with fixture data and keep Apply on the same page.
Reuse production labels and validation for those examples. Keep the More
filters control free of counts. Constrain each date picker with the other
date and check pasted search URLs at the server. Use a known actor type as
the row label and keep the identifier free of redundant type text.
Show search validation with Timeline results. Keep the filter pattern focused
on the controls, and reuse the Button primitive's inset for icon and label
actions, including the More filters disclosure.
Use a short correction message with a small error icon on the results surface.
In isolated recovery examples, use enabled preview controls so hover, press,
and keyboard focus are available with fixture data.
Let segmented controls change selection in each component preview independently.

Use filled Primary for the main action, outlined Secondary for a supporting
action, and borderless Ghost for a quiet action. Keep button labels short
and put explanations next to the control. Add an icon when it makes the
action easier to scan. Show inline disclosure state with a right/down
chevron and keep the surface borderless on hover.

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

Use the shared alert for semantic notices. Let a distinct icon and restrained
brand color convey severity alongside the message. Keep cards neutral and use a
badge or alert within the content when a status matters.

Use a neutral pill for a status without a semantic color. Keep muted badges at
secondary-text weight with no visible fill or border. Underline muted badges that
act as links. Keep badge labels short, including narrow-width examples. Use a
real status for the main neutral example and put explanations next to the badge.

## Storybook preview surface

Give isolated primitives, patterns, and sections a responsive inset inside
the themed canvas. Center primitives at a width that suits their content.
Use the normal app layout for full screens and the screens embedded in flows.
Keep story headings and descriptions in the surrounding Storybook surface.
Show Retention as a full Admin screen. Keep the scope, estimate and confirmation
entry together, then give recent run results their own heading and table. Use the
production content layout for the mounted page and the fixture screens.
When a component preview shares a row with source code, give the preview about
two-thirds of the available width. Stack source below the preview on narrow canvases.
Let Storybook's header and scrolling area reach the viewport edge with responsive
content gutters. Keep the badge itself compact inside a canvas that fills its column.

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
On long stories, the catalog owns scrolling. The embedded Threadline top bar and
sidebar should scroll with their preview and stay clear of the catalog header.
Verify both the top and the scrolled view.

Before asking the maintainer to recheck a preview, verify the active port belongs to
the authoritative checkout and that its response contains the changed source. That
proves which build is served, not that the browser applied the CSS or rendered the
intended layout. If the maintainer reports the same visual defect after a hard refresh,
treat it as a failed fix and inspect the actual containing boundaries; do not ask them
to keep refreshing to resolve source uncertainty.

## Keep Storybook taxonomy close to the thing being shown

Keep the browsable primitive catalog tied to operator screens and the elements
they compose. Preserve direct review links for retired examples and keep harness
fixtures available for regression coverage. Layout primitives earn a story when
they demonstrate a recurring job, such as stacking related fields or wrapping
an action row.

Open each primitive folder's directory from its name in the sidebar. Use the
folder's indexed child stories as the directory so it stays current as the
catalog changes. Keep separate component guides out of sidebar and search.

Order the catalog from the operator's whole job to the smallest building block:
**User Flows → Screens → Sections → Patterns → Primitives**. A flow connects
screens; a screen can contain several screen-specific sections; patterns are
reusable across screens or sections; primitives are the smallest production UI
units. Begin visual review with the core investigation jobs in the canonical
journey inventory, one full flow at a time. Use maintainer feedback on that flow
to refine the screens and extract shared sections, patterns, and primitives
before expanding into secondary operations workflows such as export history.

Place screen-specific compositions such as Export job history, Coverage readiness,
and Coverage by table under Sections. An app shell around a subset of a view
does not earn that subset a second entry under Screens. Build them from the shared controls, status treatments,
and data layouts. Keep Data Table under Primitives. Show loading, empty, denied, and failure states in their owning screen or
section, where the operator can see the cause and next step. Keep the Spinner,
Modal, Reconnect Banner, and Toolbar in their focused primitive stories. Keep
brand rules in the brand book and preserve links when moving a story.

- A component owns its meaningful scenarios and variations. Use Screens for examples
  that render the real app shell and a full task view. Keep alternate outcomes that
  replace only one part with the owning Section, and group variations that use the
  same section. The shared App shell pattern covers the top bar and sidebar with
  full and limited record access.
- Give a composition its own catalog entry only when it is a cohesive group of
  production components worth reusing or reviewing together. Do not split labels,
  counts, and layout fragments into components just to fill a taxonomy.
- Give text input, checkbox, textarea, select, and date and time their own
  component stories. Name the control by its type. Use the field label to name
  what the example edits. Show a normal state, a useful validation message, and
  the boundaries that change how the control works. Place help and inline errors
  next to the input they describe. Keep navigation link labels short and show
  copyable IDs as references alongside them.
- Show the shared date and time calendar open in both themes during review.
  Keep time editing inline in the calendar so the day grid stays visible.
  Preserve manual entry, scope-specific date bounds, and the native field
  fallback. Size checkbox targets and multiline examples for their real content.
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
- Keep visible descriptions focused on the scenario, what to inspect, and which
  controls can be tried. Link directly to reviewable examples. Keep source paths,
  fixture provenance, and mounted proof limits in the journey inventory or story
  source. Begin with one ordinary example per primitive state, adding variations
  when the layout, interaction, or meaning changes.
- Review overlays on the branded canvas in both themes. Use different glyphs and
  plain language for notification severity and connection state. Keep tooltip
  help available on hover and keyboard focus, with a small pointer aligned to
  its trigger and a continuous hover path. Open popovers beside their trigger
  and dock dropdown menus flush beneath theirs without shifting either control.
  Keep accordion content in the page flow and give each expanded panel space
  below its trigger. Contain Storybook dialogs and their scrims inside each
  preview. Dock drawer panels flush to the top, bottom, and docking edge of the
  preview. Keep hover, focus, and dismissal usable in examples with fixture data.
- Load shared interaction code from the Storybook document head. Story changes
  made through the LiveView sidebar do not execute script tags inserted inside
  a new preview. Verify keyboard behavior after sidebar navigation.
- Verify the actual brand assets, fonts, and tokens before calling a screen generic.
  Also check whether the preview includes the production shell and wordmark; correct
  tokens alone do not make an isolated page body read as a fully branded screen.
- A static story must not render a disabled native control when the example cannot
  change it. Show the selected value as read-only information, and show available values
  as text when they are needed to understand an error state. Keep real controls in the
  mounted page where they can perform their actual action.

## Handle feedback as evidence

Start fictional examples with the host product, the operator's question, and
the event they can verify. Use realistic names, records, and action sequences. Give boundary cases the
same treatment. A burst of imported replies can exercise repeated operations
and distinct IDs. A carrier request can supply a long ID and a localized note.
ReplyDock is a fictional support inbox. Its Storybook ticket closure is
adapted from the existing Acme demo capture, with separate illustrative actor,
request, and reply values. Use the mounted scenario in the journey inventory
for proof of the actual Acme seed. A saved reply establishes what the agent
recorded. Email delivery requires separate evidence.

The 2026-12-05 catalog review drew on Fablebook's `docs/research/TWINS.md`
and `hosts/operator/storybook/operator_book.ex` for industry-specific roles
and event sequences. Accrue's `storybook/groups/collection_controls.story.exs`
and `storybook/groups/audit_event_filters.story.exs` show how to review
search, optional filters, applied combinations, and no-match outcomes together.
Use these examples as scenario and catalog references. Keep Threadline's
approved brand and the route, state, fixture, and proof links in its existing
journey inventory.

Use typography, alignment, and separators to establish the Timeline hierarchy.
Operation labels carry change type. Reserve Signal Cyan for correlation and
avoid decorative stripes on result rows. Keep the select caret inset from the
control border, and make copyable identifiers themselves the keyboard-accessible
control. Announce the clipboard result once without shifting the result rows.
Keep clipboard toasts inside their Storybook preview. Show the full-value
disclosure in its own story so copying and inspecting identifiers can be reviewed
independently. Keep key/value text at body size and pair each label closely with
its value. In detail headers, copy by activating the identifier and provide a
full-value disclosure when it is truncated. Give detail-header previews enough
width to show metadata in rows. Use a flat metric layout and reserve failure color
for the actual failure count.
Use realistic short labels in the primary badge examples. Use nearby text for
explanations and recovery instead of adding badge stories that repeat a treatment.
Keep page titles short. Put explanatory context in the description and page
actions below that text.
Put the pager's result count before its grouped time directions. Keep toolbar
fields and actions on the page surface, with help alongside the field it describes.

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
[`266-MAINTAINER-REVIEW.md`](../milestones/v1.54-phases/266-understand-and-inspect-redaction-policy/266-MAINTAINER-REVIEW.md).

For a healthy state, keep the confirmation brief and put the thing the operator came
to inspect in front. Show configured values once. Show both sets of values when there is a confirmed mismatch. When a source
cannot be read, identify what remains unknown and show only the values the
operator can verify from the available source. Name where a rule is configured,
how it reaches the live system, and which surface owns the next action. Reserve timestamps, caveats, and
recovery instructions for cases where they change the operator's next decision. Keep
the scope and denominator clear, and do not let a healthy rules match imply operational
health that the check did not measure. Do not describe a LiveView socket as continuous
database refresh; only a handled server event or explicit refresh can request fresh data.
