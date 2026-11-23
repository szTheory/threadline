# Phase 266 Maintainer Comprehension Review

**Date:** 2026-11-21  
**Status:** The maintainer accepted the Redaction presentation on 2026-11-22. Current mounted behavior and keyboard/focus evidence limits remain in `266-VERIFICATION.md`.

The maintainer scanned the ordinary, drift, unavailable, invalid-schema, and no-policy Redaction stories as a first-time Threadline operator. This summary preserves the high-signal feedback and the source-checked product facts that should guide this and later operator-UI work. It is a synthesis, not a verbatim transcript.

## What the review exposed

- **The job is not obvious.** “Check sensitive fields” did not explain why the operator was on the page, what decision the result supports, when to run the check, or what to do after a mismatch.
- **The primary action looked redundant.** The operator could not tell whether opening the page had already run the check, what “Check rules now” repeated, or what the timestamp represented.
- **A green match overclaimed by implication.** “Matches 2” lacked a denominator and sounded like every table and every aspect of capture was healthy. The operator asked whether it also proves the trigger is active.
- **The comparison's scope was hidden.** “App settings,” “database rules,” “schema,” “difference,” “match,” “fields left out,” and “fields masked” relied on knowledge the page had not supplied.
- **The counts competed with each other.** Empty sections showed zero counts and explanatory sentences that sounded contradictory beside the nonzero result. The operator could not tell whether the count referred to rows, fields, or tables.
- **The error states lacked context and recovery.** “Database rules could not be checked” sounded like Threadline itself might be broken. The invalid-schema example used `missing`, then offered only “Return to the public schema,” with no way to choose another valid schema.
- **Static examples looked broken.** Storybook screens displayed fixed schemas and controls that are deliberately inert. The operator expected the picker and buttons to work and could not tell that the data and time were fixtures.
- **Details required discovery.** The drift story said to review a table but left its detail collapsed. “Review fields” on the disclosure, a duplicate side-by-side table, and “View audit history” did not make their value clear.
- **The sample domain was opaque.** `delivery_attempts` and `delivery_stops` are fictional host-app tables, not Threadline-owned tables. The story did not say what example application they belonged to.
- **Secondary links looked like extra work.** Coverage and evidence links appeared without a clear reason to leave the current task.
- **Interaction affordances were ambiguous.** In the static story, the schema select, button, and links did not behave or look like live controls. No conclusion about actual mounted hover/focus behavior was drawn from that inert preview.

## Facts verified in source

- The screen compares the host application's Threadline capture configuration with the current field rules parsed from installed Threadline trigger functions. Field rules are configured by the host application, not in a Threadline settings screen; trigger definitions are generated and installed through the host application's migration workflow.
- The selected schema is the schema containing audited host-application tables. Threadline's `storage_schema` is a separate setting for Threadline-owned audit data and database objects. The route currently defaults an omitted schema parameter to `public`; that is not the Threadline storage schema.
- Inspection includes configured capture-table entries in the selected host schema. “Matches 2” means two configured entries matched in the current fixture; it does not mean every table in the database was inspected. Unconfigured tables are outside that denominator.
- The page loads a comparison on route entry and schema change. The button runs the same comparison again. The mounted timestamp is assigned when that comparison completes; Storybook fixtures use a fixed demonstration time.
- A match means the parsed field rules agree. The redaction query does not inspect the trigger's enabled state. The separate Coverage surface excludes disabled or replica-only triggers, so a green Redaction match alone does not mean capture is active or that everything is healthy.
- “No app settings” currently means no configured capture-table entries for the selected schema. It is not a separate Threadline UI setting.
- The global unavailable state catches database/query and other inspection failures without exposing diagnostics. It means the page could not establish a comparison; it does not by itself prove that all Threadline capture is broken. A per-table trigger that Threadline cannot compare is a separate outcome.
- The invalid-schema example uses a fixed fictional `missing` value. In the live route, invalid input can come from a stale or manually edited URL or a schema removed after a link was created. Valid picker choices come from schemas with tables. At the time of the first review, the invalid-state renderer suppressed that picker and linked only to `public`; Plan 266-04 now shows available schema choices.
- PhoenixStorybook passes `static_preview: true`; the screen makes controls inert and uses fictional fixtures. The unavailable state is a fixture with no report, not a live outage. The current drift fixture is actually a configured table with no deployed trigger, not a parsed policy whose fields differ.

## Initial implementation direction carried into Plan 266-04

Keep the existing read-only job and route. State its purpose as checking whether installed trigger field rules match the host application's rules for configured capture tables in the selected audited-table schema. Show a denominator for that scope and never say “all tables” unless all tables were checked. Make it explicit that trigger activation/coverage is a separate check, and keep historical records and exports outside the claim.

Use one concise result summary; omit empty status groups and redundant zero-count explanations from the visible page. Separate matching rules, differing rules, a missing trigger, a trigger Threadline cannot compare, and a global comparison failure. Give each non-success state the next useful step, without claiming a leak or surfacing private database errors. Keep a recheck only as a subordinate action with clear timing and purpose.

Use host configuration / installed trigger wording, distinguish the audited-table schema from Threadline storage, and explain omit-versus-mask effects. Present actual mismatches without requiring disclosure first. Remove generic links that do not advance this task; keep a Coverage link only where trigger coverage is the concrete next step. Recover invalid schemas through the actual available-schema choices rather than assuming `public` exists.

Mark Storybook previews plainly as fixed examples with disabled controls outside `.threadline-ui`. Give the fixture a recognizable host-application context, correct the mismatch/missing-trigger distinction, and keep every story static and safe.

Do not expand the query to every database table or add capture-health checks to this page. Do not change policy SQL, policy semantics, route/API contracts, authorization, or claims about existing audit rows and exported files. Preserve no-leak proof and separate normal fixtures from canaries and stress data.

## Carry-forward lessons

- Show the denominator and data scope whenever a status count could be read as a system-wide total.
- Label the source of a value in the language users recognize; don't make them infer “host configuration” versus “Threadline storage” from `schema` or “app settings.”
- Separate a configuration match from operational health. A green result must say exactly what it verified and what remains a separate job.
- Hide zero-result categories when the positive summary already conveys success; empty counts can create noise or apparent contradictions.
- Storybook is a static presentation surface. If controls are inert, make that apparent in the preview and keep operational claims with mounted proof.
- Use first-time comprehension feedback to check task value, terminology, scope, and recovery before another visual polish pass.

## Maintainer follow-up: curate the model across the catalog

The maintainer asked that this review inform future screens, not just the Redaction
rewrite. Use the observations to reconcile Threadline's user-facing domain terms,
canonical jobs, authorized roles, and task flows over time. Apply the reusable
first-time review before presenting later work; do not wait for the maintainer to
rediscover the same ambiguity on each screen.

For this phase, keep the source of truth in the existing route/job/state/fixture/proof
inventory and align the Redaction screen and flow with it. Across later phases,
curate each job in place and promote only high-signal, source-supported terms and
distinctions to the shared glossary. Do not invent a broad persona taxonomy from
one route, treat Threadline's audit actor as the UI operator, or create a parallel
JTBD registry. The reusable method is in
[`operator-language-and-journey-curation.md`](../../../conventions/operator-language-and-journey-curation.md).

## Plan 266-04 source-review corrections

The independent follow-up review found that a valid current schema could hide the
only table-bearing alternative when the route defaulted to `public`. The picker now
keeps the validated current schema selected and adds it beside available table
schemas, so the operator can switch without pretending the existing result belongs
to another schema. A focused production-renderer Storybook contract covers this
case.

The reviewer also found that a per-table `:could_not_introspect` outcome can mean a
trigger was read but its format could not be compared, not only a database-access
problem. The screen now calls this “could not compare,” keeps global query failure as
“could not read,” and shows the table-specific reason with a migration recovery path.
Database-access guidance remains on the global failure state where it applies. Counts
and the journey say which tables are included using “tables your app has set up
Threadline to record.” The shared glossary maps that phrase to the code's
capture-configuration concept.

## Follow-up comprehension review: task and recovery

The maintainer's later scan asked what decision the page supports, whether opening it
already runs the check, what a green match covers, how the audited-table schema differs
from Threadline storage, and what to do when a table is missing or rules differ. The
source confirms that the page compares host-app `:trigger_capture` rules with current
rules parsed from installed Threadline triggers. It checks on route entry and after
schema selection; `Check again` repeats that comparison. The selected schema contains
the app tables, while `storage_schema` contains Threadline-owned data and database
objects.

The canonical job and guide now describe confirming that installed triggers use the
field rules the app expects before relying on new audit history. Counts name the set of
tables set up for Threadline recording. Matching rules do not prove a trigger is enabled
or change older audit records or exports. For mismatches, the supported recovery is to
choose the intended rules, update app capture configuration if needed, generate a
Threadline trigger migration, and apply it. If no tables appear unexpectedly, check the
capture configuration and whether the generated migration was applied. A global query
failure cannot safely claim why database access failed or that all capture is down; it
offers a retry and asks the app team to check access if the failure continues.

The reusable curation rule and canonical route/job/state/fixture/proof mapping are
recorded in
[`operator-language-and-journey-curation.md`](../../../conventions/operator-language-and-journey-curation.md)
and the existing journey inventory. This review does not establish a live visual pass;
the rebuilt page still needs the requested Chrome review.

## Follow-up review: Storybook boundary, control craft, and catalog navigation

The maintainer's final screenshots caught a Storybook-only sentence rendered inside the
production Redaction screen: “In the live page, check whether this table's Threadline
trigger is active.” On the drift row, the note wrapped into a narrow side column and
made the example feel like it was speaking to the developer instead of the operator.
The page already states that a matching field-rule comparison does not prove a trigger
is enabled. The static note adds no operator action; remove it from the renderer.

The disabled `Check again` button also appeared in fixed Storybook output even though
the real page checks on entry and the button is useful for a later retry after a rules
change, migration, or read failure. Keep the mounted action and its explanation; hide
the action from fixed previews and keep fixture/action limits in the story description.
The preview-only “Example only” banner was likewise renderer copy rather than product
content, so its provenance stays in PhoenixStorybook documentation.

The schema caret sat too close to the select edge. The production select now has a
theme-aware inset caret with room from the field value and an appropriate disabled
appearance. This is a control polish change; it does not change schema choices or
selection behavior.

The maintainer asked whether the current screen uses the approved Threadline brand.
Source confirms active brand 1.0 palette and Familjen Grotesk, Geist, and IBM Plex Mono
fonts, not the superseded brandbook. The isolated screen stories render the inspection
body without the production Admin shell and logo, which explains some of the generic
impression. Do not add fake or active navigation to a static screen just to show a
brand mark; evaluate a safe production-shell preview as a focused catalog/design task.

The current Redaction catalog has six separate production-rendered screen outcomes:
match, missing trigger, uncomparable trigger, no configured tables, unreadable
installed rules, and unavailable schema. The static fixtures are fictional and regular;
canaries and stress values remain separate. These screen states are not individual
components. Most subgroups are inline to this screen and are not currently reusable
production components, so do not atomize them only to create more sidebar items. The
schema picker, result summary, and table comparison are reasonable candidates for
separate cohesive stories if they become real shared components or need independent
review as part of a later catalog pass.

For Storybook navigation, the maintainer observed that “States,” “Groups,” and the
small Foundation Rules page do not map cleanly to what is being reviewed. Recommend
keeping current paths stable during this Redaction closeout. For a later bounded catalog
pass, consider keeping screen states with their screens and component variants with
their components; give compositions their own category only when they are cohesive and
reusable; keep complete jobs under User Flows; and remove or merge the Foundation root
unless it grows into useful design guidance. Although the flow links its six outcome
stories, the maintainer still had to return to the sidebar when reviewing a standalone
screen. Each Redaction story description now links to its five peers above the
description. Keep this navigation local to the six-screen family; it does not add a new
catalog source.

Durable principles were added to
[`operator-language-and-journey-curation.md`](../../../conventions/operator-language-and-journey-curation.md).

## Final source review corrections

Independent re-review found that global database-query failure still used the per-table
“could not compare” label. The page-level state and its flow link now say installed
trigger rules could not be read; per-table parse failures keep the “could not compare”
label. The flow and journey actions include recovery for missing, differing, and
uncomparable trigger rules. The generator guidance uses the required `--tables` argument
and `mix ecto.migrate`, with the live table identifier shown in each row. Mixed results
count tables explicitly. Invalid links also explain the no-available-schema case.

The independent UI source review identified two grouping/affordance details: the refresh
hint sat beside its button as an unrelated toolbar item, and the static coverage cue used
active-link styling. The button and hint now share a grouped layout, and the static
coverage guidance is plain text. These source changes still need the Chrome check for
rendered spacing, hierarchy, both themes, responsive layout, and focus.

## Follow-up: static schema cue and peer-screen navigation

The maintainer clicked the schema field on the Drift story and found that it did not
open. The source confirms fixed screen previews render an inert form and disabled native
select because their data cannot change; the shape still suggests a live control. The
mounted page has a real `phx-change` schema selector and must keep it.

Static Redaction stories now show the selected schema as read-only text. The Invalid
Schema story also lists available schema names as text, so its recovery copy has a visible
reference without suggesting a control works. The live selector remains in the mounted
page. Each of the six standalone screen descriptions now links to its peer outcomes above
the description, matching the maintainer's request to move through the family without
hunting in the sidebar.

The Ordinary and Drift/Partial focused Storybook cases passed; the Invalid Schema case
passed on a targeted rerun after two stale test expectations were updated. No full
Storybook owner or mounted owner was run. The changed renderer compiles, but the dev BEAM
process still serves the old disabled select from the shared dependency module; it did
not reload that module without a restart. The story-description links are already present
in the served page.

At the time of this note, the earlier one-restart authorization had been consumed.
Startup repeats an export-cleanup UPDATE on the isolated development database, and its
affected-row count remains unknown. No query was made against that table. The maintainer
has since granted standing task-scoped authorization for restarts as needed, without
per-restart prompts. One restart loaded the current renderer; read-only HTTP checks
confirmed the read-only schema presentation and peer links on all six Redaction screens.
The live Chrome review is now ready and remains pending.

## Follow-up: keep recording setup separate from field-rule inspection

The maintainer observed that a missing Threadline trigger and different redaction field
rules are different problems with different next steps. Source confirms the existing
Audit coverage route already owns trigger setup and recording readiness; Redaction owns
the comparison between app-configured field rules and rules parsed from installed
triggers.

Keep those jobs separate. A missing-trigger table must not be presented as a Redaction
field-rule mismatch or placed in the mismatch table. The Redaction result may briefly
explain that new changes will not be recorded and link to Audit coverage. Actual field
rule differences remain directly visible in the Redaction comparison. No new route,
policy behavior, or capture-health query is needed.

## Follow-up: app surface behind the full Storybook preview

The maintainer noticed that the lower “Recording setup” notice appears against the
Storybook canvas instead of the Threadline page surface. The notice already has its
warning tint; the concern is the canvas around it and whether the full story remains in
the app's light/dark context.

Research confirms the expected separation: Storybook's background feature changes the
color behind a story, while decorators and PhoenixStorybook's sandbox provide the
component's actual theme and rendering context. Threadline's Redaction story asks for
the themed preview surface, and the production inspection markup includes the notice in
that preview. The screenshot establishes a visible boundary mismatch. The browser
bridge was unavailable during this pass, so computed bounds could not be inspected.
The first canvas-color change was served but did not fix the screenshot: the app surface
still ended before the notice. Inspecting PhoenixStorybook's pinned story template showed
that the rendered-story sandbox is a flex child in a fixed-height column. Its default
shrink behavior can leave long content overflowing its painted box. The production preview
wrapper now explicitly paints the selected Threadline surface, and the sandbox fills spare
height without shrinking below story content. The notice retains its warning tint and
Storybook chrome stays separate.
After compiling, the existing server was restarted in the authoritative example checkout
with the isolated database still on port 5433. A read-only GET of the Drift story confirmed
that the served stylesheet contains the wrapper fill, flex sizing, and both color rules.
The server log also showed the open Drift LiveView reconnecting in light mode after the
restart. This confirms the current source is served to that route, not its computed styles
or rendered pixels. The rendered spacing and both themes still need the required live Chrome
review. The
reusable rule and trade-offs are recorded in
[`operator-language-and-journey-curation.md`](../../../conventions/operator-language-and-journey-curation.md)
and [the canvas research note](../../../research/2026-11-22-storybook-canvas-surface.md).

## Follow-up: keep the healthy rules view focused

The maintainer confirmed the core model: the selected schema contains the app tables
set up for Threadline audit history; Threadline stores audit data in its separate
storage schema. Generated database triggers apply the configured omit/replace rules
to the captured audit payload before inserting it. This page compares those installed
trigger rules with the app's current rules. A match does not establish that a trigger
is enabled or assess older audit records and exports.

The maintainer found the all-clear view too verbose and said the useful default is the
redaction rules themselves. The former success panel repeated the result with a timestamp
and broad caveat, while each expanded table repeated matching values in both comparison
columns. The earlier iteration kept one clearly positive match status and showed each
table's configured rules once. The later feedback below supersedes that success status:
routine success should be implicit. Matching values are not repeated in a side-by-side
table; comparison tables remain for mismatches or rules Threadline cannot compare.

This is the first place to apply the reusable healthy-state rule in
[`operator-language-and-journey-curation.md`](../../../conventions/operator-language-and-journey-curation.md):
keep confirmation proportional, lead with the user's target information, and retain
scope or caveats only where they change a decision. The current markup compiles and the
stylesheet golden was regenerated; no tests or app runs were performed. The updated
ordinary screen still needs the maintainer's live Chrome review.

## Follow-up: name the field-handling outcomes

The maintainer asked whether the task is better described as filtering or ignoring fields.
Source and glossary review confirms two distinct behaviors: an excluded field is omitted
from the audit change record, while a masked field remains in the record with its value
replaced before recording. Neither operation filters which audit records appear in a list.

Keep `Redaction rules` as the screen and domain umbrella, and state the two outcomes
directly as `Excluded from audit history` and `Replaced before recording`. Avoid `Filter
rules`, which overlaps with record-list filtering, and avoid `Not recorded`, which can
sound accidental. The page remains a read-only comparison; its lede now says what is
compared and the ordinary view lists the configured rules directly.

## Current served review build

The active worktree now serves the revised Ordinary screen, a Many tables screen story,
and a native Redaction Table Rules component story with ordinary, no-rules, and many-field
variations. Local HTTP requests returned the updated content for all three routes, and the
stylesheet golden and hash pins were regenerated. These checks establish that the current
source is served; they do not establish rendered spacing, both themes, keyboard behavior,
or accessibility. The Chrome automation bridge was unavailable during this pass, so the
maintainer's live review remains the next step. No test suite was run.

## Follow-up: remove routine success and scope noise

The maintainer's next scan found that the one-value schema block added little to this
job, especially when the table list could identify its own scope. They also pointed out
that “Matching tables · 2 tables” repeated the comparison result and that the green
success callout gave an expected healthy state more emphasis than the rules being
inspected. Their desired default is the configured rules themselves, with attention
reserved for a mismatch, missing trigger, unreadable rules, or another state that
changes the next action.

The selected schema remains meaningful when it chooses which host-application tables
to inspect. Keep the live selector only when there is a real schema choice; do not
display a fixed one-value schema block in the ordinary screen or static Storybook
preview. Qualify table names in the rules list (for example, `public.delivery_attempts`)
to retain scope at the item. Do not confuse this with Threadline's separate storage
schema or create a general schema inventory without a supported operator job.

For the normal all-matching state, omit the success alert and the redundant matching
heading/count, then show each table's configured rules directly. When issues exist,
show their status and affected tables first, followed by the ordinary matching rules.
Keep explicit mismatch comparisons and recovery with the exceptional tables. This
supersedes the earlier presentation choice to show a positive success card while keeping
the scope, query, and authorization behavior unchanged.

This observation promotes a catalog-wide rule in
[`operator-language-and-journey-curation.md`](../../../conventions/operator-language-and-journey-curation.md):
status emphasis belongs to outcomes that affect the next decision; routine success
should not compete with the information the operator came to inspect.

## Follow-up: table list, warning treatment, and timestamps

The maintainer reviewed the simplified match state and asked that its “Tables” section
work as a direct list: one schema-qualified name per table, followed by the rule groups
that table actually uses. Repeating a “Table” label, using two side-by-side rule columns,
or hiding the ordinary list behind per-table disclosures creates structure without
helping the operator decide. The list now has a reusable production-renderer Storybook
story for excluded-only, replacement-only, combined, no-rule, many-table, mixed-result,
and empty-schema examples. The many-table fixture now includes a genuine table with no
field rules.

Use “Audit field rules” as the operator-facing label. “Filtering rules” is ambiguous
because it can describe filtering audit rows in a query; the screen describes which
individual fields are omitted or replaced before recording. Internal `redaction` routes
and fixture identifiers remain stable. This label is reflected in the Admin navigation,
the Storybook screen folder, and its breadcrumb.

Use the shared alert component's full warning panel treatment for differing or
unreadable field rules and show that treatment in the Alert component story. Routine
matches remain quiet. Remove “Last checked” from every Redaction outcome: the route
checks on entry and after an explicit action, but the LiveView WebSocket does not poll
the database. The timestamp did not tell an operator what to do next and should not be
replaced with a claim of continuous refresh.

## Verification limits for this follow-up

Source and fixture changes are in progress. The visual review still needs the live
PhoenixStorybook served from the owning worktree. Automated verification must follow
Plan 266-04's consumed-owner limits; do not rerun the full Storybook owner, mounted
support-schema owner, broad browser owner, or any consumed retry window.

## Follow-up: semantic callouts and variation density

The maintainer clarified that “No tables are set up for audit history” is neutral
information, not a warning. The no-tables state now uses the shared info panel with
`role="status"`. Rules that need review use the same panel geometry with the warning
variant; unreadable checks and invalid schemas use the error variant. The variant
communicates meaning through its tint while keeping panel spacing and type consistent.

The component story's long source pane came from PhoenixStorybook's default two-column
layout, which placed the complete fixture maps beside the rendered list. The story now
uses its supported one-column layout and references deterministic fixture rows in its
generated snippets. A top jump list links to the native variation anchors, including
one-table, two-table, nine-table, empty, and review-needed examples. The nine-table
case remains one focused variation so reviewers can inspect scanning and page length.

The root and example apps compile, formatting and `git diff --check` pass, and the
live Storybook returns the updated component and Redaction routes on port 4100 from
the owning worktree. No test suite was run in this pass. Browser screenshot automation
could not access Chrome, so these checks confirm served markup and styles, not final
pixels or computed layout. At this checkpoint the maintainer's live review remained
pending; the acceptance recorded below later closes design review without adding a
browser-layout or mounted behavior receipt.

## Final review pass: configuration, comparison, and recording

The maintainer could see field rules but could not tell where to change them or why
they might differ from the database. The app team owns the Elixir configuration
(`config :threadline, :trigger_capture, tables: ...`). The trigger generator turns
those rules into a migration the app team deploys. A configuration edit without
the corresponding migration can produce a real mismatch. Audit field rules is
read only. Audit coverage owns checking whether a table has recording set up and
the handoff for installing a missing trigger.

A known mismatch shows both sets of rules and gives a migration next step when
the app's rules are correct. An unreadable trigger shows the app's rules once
and asks the app team to review the trigger migration. The partial example now
represents a customized PostgreSQL trigger function. The empty configuration
warning describes the scope of the comparison, gives the setup next step, and
leaves recording claims to Audit coverage. This supersedes the earlier choice to
use an informational panel.

The last table row now uses the wrapper border alone, including beneath the row
heading. The nine-table story is a clean scan-length example. The previous
fixture exposed a presenter limitation documented in [Deferred items](deferred-items.md).

The example compiled, Storybook restarted on port 4100 using isolated Postgres
on 5433, and the served markup was checked for the changed scenarios. No test
suite was rerun in this pass.

On 2026-11-22, the maintainer accepted the updated UI as good enough for now and ended
the design iteration. This records acceptance of the UI review. It does not expand the
automated evidence; verification limits remain as documented above.
