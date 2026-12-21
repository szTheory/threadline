---
phase: "266"
plan: "03"
reviewed_at: "2026-11-20"
source_commit: "ad2815d2"
independent_review: "pass"
status: complete
---

# Phase 266 Presentation Review

## Scope and source identity

This review covers the existing authorized administrator job at route.redaction, served by the host at /audit/policy/redaction, and its native PhoenixStorybook representations:

- Ordinary comparison: examples/threadline_phoenix/storybook/screens/redaction/ordinary.story.exs
- Distinct outcomes: drift, partial, no_policy, unavailable, and invalid_schema under examples/threadline_phoenix/storybook/screens/redaction/
- Complete task guide: examples/threadline_phoenix/storybook/user_flows/operator_redaction_inspection.story.exs
- Canonical route, job, fixture, source, and proof references: examples/threadline_phoenix/e2e/support/operator-journey-inventory.json

The native Screen and User Flows indexes register the new Redaction entries. The guide names route.redaction, job.operator-redaction-inspection, proof-redaction-1 and proof-redaction-2; it links all six screen states and describes the existing schema selection, refresh, comparison, disclosure, and recovery steps. Its Storybook render is an empty documentation canvas; the story does not simulate the operator screen or mounted behavior.

The ordinary fixture contains two fictional matching tables, delivery_attempts and delivery_stops, and the replacement label [REDACTED]. Sensitive-value canaries and stress data remain separate. The stories render the existing PolicyRedactionLive.inspection/1 production component.

The source changes are in commits cb38194c (guide, indexes, inventory) and ad2815d2 (no-policy hierarchy, one summary-level Check coverage action, and exact owner assertions). No policy SQL, API, route, authorization, schema, capture, or CSS changes were made. The existing mode-aware PhoenixStorybook wrapper and shared Threadline theme assets are from adjacent dirty UI work; they were not included in these commits. Approved sources reviewed were brand/BRAND.md, brand/brand.json, brand/assets/README.md, and DESIGN-SYSTEM.md. No image or font asset was changed.

The independent reviewer found no blocking catalog, flow, fixture, or provenance defect at cb38194c. It identified two bounded presentation issues: the no-policy heading/body repeated across three empty status sections and the summary, and the same Check coverage link repeated on each table row. The fix at ad2815d2 renders the existing no-policy summary once with no empty category sections, preserves configured-schema zero-count sections and their distinct explanations, keeps one summary-level Check coverage link, and retains each row-specific View activity link. The independent delta review passed at ad2815d2 and confirmed those changes without running tests or browser checks.

## Evidence by layer

### Automated mounted evidence

The root owner command passed with exit 0: 20 tests, 0 failures; ExUnit reported 1.7 seconds. It covers the mounted Redaction LiveView, including the configured support-schema zero-count explanations, no-policy state, unreadable and invalid outcomes, authorization boundaries, refresh failure handling, and no-leak assertions.

The story contract command passed with exit 0: 47 tests, 0 failures; ExUnit reported 1.6 seconds. It covers production-rendered Storybook screens, deterministic state fixtures, guide content and static boundary, source ownership, inventory references, and the single coverage action with two activity links. The run emitted two existing fixture-migration module-redefinition warnings after the passing result.

Changed-file mix format checks, git diff --check, and parsing the canonical journey-inventory JSON passed. The focused dependency preflight with mix deps confirmed all locked dependencies were present; no dependency was installed.

### Served static evidence

A single managed PhoenixStorybook server was started from the authoritative examples/threadline_phoenix checkout on port 4100, with DB_HOST=127.0.0.1 and DB_PORT=5433. Listener inspection found one process and its working directory matched that checkout.

Read-only GETs to /dev/storybook/screens/redaction/ordinary and /dev/storybook/user_flows/operator_redaction_inspection returned HTTP 200. The screen response contains the production Redaction heading and ordinary fixture rows, exactly one Check coverage link, and two View activity links. The flow response contains its expected Storybook title, route/job/proof references, static-operation limitations, and links to all six Redaction state stories. These HTTP responses verify the selected server and served HTML; they do not verify browser rendering, live product routing, authorization, database reads, refresh, or focus behavior.

### Presentation judgment and limits

The independent source-level review found the guide's task order, status distinctions, inspection limits, provenance, and static boundary clear and consistent with the approved brand and shared component contracts. The two identified hierarchy defects were fixed and rechecked by both focused owners. No broader shared-component or stylesheet work was warranted.

No Chrome, Playwright, screenshot, or live visual inspection was performed. The already-consumed browser and foreground windows were not renewed. Therefore, this review has no fresh rendered proof for light or dark appearance, 390×844 or 1440×900 layout, the 1280px table/card transition, keyboard-only completion, visible focus, responsive overflow, or browser accessibility. Source and ExUnit evidence preserves semantic labels, status words, native controls and disclosure markup, but it does not establish their rendered appearance or operation. The parent owns the requested live Chrome review at milestone closeout. Keep the preview running for that review; do not interpret it as behavior UAT.

## UI consideration ledger

The approved UI-SPEC defines 17 considerations: 14 resolved or explicit and 3 dismissed with reasons. These are contract dispositions, not claims of fresh visual proof.

| Consideration | Disposition | Current evidence and limit |
|---|---|---|
| E1 result list — empty | Resolved / explicit | No-policy heading and body now occur once in the posture summary; exact mounted and Storybook occurrence/structure assertions pass. Configured zero-count categories retain their separate headings and helper copy. |
| E1 result list — loading | Resolved / explicit | Refresh source retains Inspecting policy… and phx-disable-with. No fresh browser request/focus observation was made; static stories do not simulate a pending request. |
| E1 result list — error | Resolved / explicit | Mounted tests and distinct stories retain unavailable, unreadable, missing-trigger drift, invalid schema, and configured match as different outcomes. No new browser receipt. |
| E1 result list — populated | Resolved / explicit | The ordinary two-table deterministic fixture renders configured and deployed values, source labels, words for status, and native details through the production renderer. Story owner passes. |
| E1 result list — partial | Resolved / explicit | Partial inspection keeps the unreadable table under Could not inspect and does not imply a full match; mounted and state-story contracts pass. |
| E1 result list — overflow | Resolved / explicit | Existing responsive source keeps labeled cards below 1280px and dense tables at or above it. No rendered viewport or clipping check was performed. |
| E1 result list — zero/one/many | Resolved / explicit | Configured zero-category headings and their three exact explanations remain covered by the mounted owner; the ordinary fixture supplies two rows. No new many-row visual stress case was added. |
| E2 schema form — empty | Dismissed / reason | The selector always includes public and the selected schema; it has no empty-options state. Unavailable data and invalid schema remain separate. |
| E2 schema form — loading | Resolved / explicit | Existing schema submission patches the URL; refresh owns in-flight feedback. No separate schema-loading screen is claimed. |
| E2 schema form — error | Resolved / explicit | Mounted and Storybook owners retain the exact invalid-schema error and Use public schema recovery link. |
| E2 schema form — partial | Dismissed / reason | The form is a single select with no partial-field state; its failure remains the invalid-schema outcome. |
| E2 schema form — long text | Resolved / explicit | Boundary contract covers long Unicode schema and error strings as escaped HEEx text. No browser wrapping observation was made. |
| E3 refresh control — loading | Resolved / explicit | Existing button retains Inspecting policy… and disables during refresh. Static guide makes no request claim; no fresh browser interaction. |
| E3 refresh control — error | Resolved / explicit | Mounted unavailable state announces failure with role=alert and retry guidance. No new browser announcement/focus receipt. |
| E3 refresh control — long text | Dismissed / reason | The button label is fixed and accepts no user text; long values belong to the result or scope note. |
| E4 inspection scope — overflow | Resolved / explicit | The full scope sentence remains in production and ordinary story assertions. Reflow at the target viewports was not visually checked. |
| E4 inspection scope — long text | Resolved / explicit | Exact current-trigger-only wording retains both historical-row and downstream-export limits; no compliance or leak claim is made. |

Count: 14 resolved / explicit, 3 dismissed / reason, 0 unresolved in the UI-SPEC consideration table, and 0 backstop items. The no-policy copy remains distinct but now belongs to one summary instead of repeated empty status sections; configured zero-count category copy is unchanged.

## Descriptor-less and unclassified flags

The five plan prohibitions for RED-01 through RED-05 remain unresolved with verification and resolution null because the installed workflow has no human-wired deterministic descriptor for them. The unclassified assumptions for RED-02, RED-03, and RED-05 also remain unresolved and flagged. Passing owners, source review, and served HTML do not clear these engine annotations. No synthetic descriptor, automatic pass, or maintainer acknowledgment was added.

## Run receipts and issues

| Check | Result |
|---|---|
| DB_HOST=127.0.0.1 DB_PORT=5433 mix test test/threadline/operator_surface/live/policy_redaction_live_test.exs | Exit 0; 20 tests, 0 failures; ExUnit 1.7s |
| In examples/threadline_phoenix: DB_HOST=127.0.0.1 DB_PORT=5433 mix test test/threadline_phoenix_web/storybook_stories_test.exs | Exit 0; 47 tests, 0 failures; ExUnit 1.6s |
| Focused mix format --check-formatted, git diff --check, inventory JSON parse | Passed after formatting the added assertions |
| GET ordinary screen and named flow on port 4100 | Both HTTP 200; served identity checks passed |
| Playwright or Chrome visual owner | Not run; existing browser/foreground authority remains consumed |

The two mix deps.check preflight invocations used a task that Mix does not provide. They exited before any test command; compilation was confined to the isolated build paths. A follow-up mix deps preflight showed every locked package available without installation. The first psql preflight used the operating-system default role and was rejected because that role does not exist; the read-only preflight using the configured postgres role verified the two test databases and preview database on port 5433. No command used port 5432. An initial served-flow assertion looked for state-card copy in the guide page; inspection confirmed the guide contains its own task/provenance/limit copy and all six links, and the corrected static content check passed without another HTTP request.

## Preview startup side effect

Starting the authorized dev preview triggered one logged automatic UPDATE from the existing Threadline.Export.CleanupTask against threadline.threadline_export_jobs. It targeted rows with status running and started_at before 2026-11-20T00:51:01.891005Z, setting status failed, error_message Abandoned, expires_at 2026-11-28T00:51:01.891042Z, and updated_at 2026-11-21T00:51:01Z. The startup log contained one UPDATE statement but no affected-row count. No database query or follow-up mutation was made to determine how many rows matched; existing rows were left untouched after startup. The preview was not restarted and remains available on port 4100 for the parent.

## Maintainer Live Review — 2026-11-21

The maintainer reviewed the ordinary Redaction screen and expanded table comparisons in
three live captures. The review found an edge-to-edge page with weak spacing and grouping;
inconsistent type sizes that make the reading order hard to follow; small, pill-shaped
counts; equally weighted related actions; a single-option schema selector with a separate
Apply button; and too many result surfaces competing at once. The configured/deployed
status is not clear enough to explain the operator's task.

The maintainer requested a full Redaction-only pass through the Impeccable UI workflow,
including each visible component and outcome group, with clear task language and a
professional, intentional hierarchy. They also called the flow story's technical
provenance paragraph cluttered. This is author-facing Storybook metadata, not product UI;
the requested cleanup is to make that metadata concise and purposeful while preserving
the canonical route, job, fixture, proof, and static-boundary references.

The initial review did not pass UAT. Plan 266-04 captures the requested redesign and
bounded source-level verification. A final live review remains pending after the changes.

## Plan 266-04 follow-up

The maintainer clarified that the route/job/fixture/proof paragraph is Storybook metadata,
not product UI, but called it difficult to scan and asked for plain task language. The
current source uses a short task sentence and labeled route, job, example, and live-check
references. Screen and flow copy keeps catalog identifiers out of the actual operator
interface. The flow instruction uses the visible “Review fields” disclosure label. The
one-schema example shows its schema as context; multiple schemas retain the immediate-change
picker.

The independent code review found and cleared a stale static-story assertion that expected
a schema form for the one-schema fixture. Earlier findings about collapsed disclosures and
summary-copy assertions were already corrected in the current source. Its final bounded
review passed with no remaining code or test-contract findings. The independent Impeccable
source review confirmed that the task hierarchy and spacing rules align with the feedback;
its provenance and disclosure-label findings were incorporated. These reviews are source
checks only and do not replace the pending Chrome review.

The byte-lock test has not run. Its first `mix run --no-start` attempt stopped before
compilation because the worktree's shared `deps` symlink points at packages that do not
match the root lock. The CSS fixture and both hashes were regenerated with a standalone
Elixir expression using `Style.css/1`'s declared segment order and `Fonts.face_css/0`.
No consumed mounted or browser owner was rerun. The requested live Chrome review remains
the next presentation boundary; rendered spacing, theme balance, focus, and responsive
wrapping are not claimed as verified.

## Final live-review availability check — 2026-11-21

The listener on port 4100 still belongs to the authoritative example checkout, but its
HTTP response serves the older Redaction renderer (`Refresh policy inspection`) while
the current source renders `Check rules now`. HTTP 200 therefore does not prove that the
updated UI is running. The Storybook flow metadata has been updated in source; the long
"Canonical route and job" paragraph quoted in the initial feedback is no longer present.

The browser-control host was unavailable. The Impeccable screenshot command could not
find a runnable Chrome instance, and launching the installed Chrome binary failed before
opening a tab because its Crashpad profile access was denied. No visual assessment of the
updated render was made. Current state explicitly says to keep the port-4100 preview
running and not stop or duplicate it. Replacing it may rerun the startup export cleanup,
which previously logged an UPDATE to stale export jobs; no row count was established.
Keep the live review and UAT pending until the maintainer authorizes a safe way to load
the current source.

## Updated preview after the bounded restart — 2026-11-21

Plan 266-03 permits one bounded restart when an in-scope correction changes embedded
CSS. The first start command stopped before application startup because the shared
dependencies did not match the example lockfile; it made no database connection. The
same restart was then completed with the phase's prepared isolated dependencies and a
separate development build path. Port 4100 now serves the updated source from the
authoritative example checkout.

Read-only GET checks returned HTTP 200 for the ordinary screen and task guide. The screen
contains `Check rules now`, the revised result labels, and the current-rule scope note;
the old `Refresh policy inspection` label is absent. The guide contains the task steps
and state links, and no longer contains the quoted "Canonical route and job" paragraph.
These checks confirm served text, not visual quality.

Startup logged the existing export-cleanup UPDATE again, targeting running jobs started
before 2026-11-20T05:07:34.696494Z. The log provided no affected-row count. No follow-up
database query or mutation was made. The preview remains running on port 4100, and the
isolated Postgres service remains on port 5433.

The browser-control host is still unavailable, so the updated screens could not be opened
or examined in Chrome from this session. The then-current source was served at that point;
later Plan 266-04 edits require a fresh current-render check before review.

## Plan 266-04 current-source review status — 2026-11-21

The maintainer's first-use review identified uncertainty about the operator's decision,
the meaning and denominator of a match, the audited-table schema versus Threadline storage,
when the comparison runs, and why each recovery state exists. Plan 266-04 now organizes the
page around confirming whether installed Threadline triggers use the host app's field
rules for tables set up for recording in the selected schema. It distinguishes a missing
trigger, rules that differ, trigger rules Threadline could not compare, a global read
failure, an empty configured-table scope, and an invalid schema. The task guide and
canonical journey inventory use the same job, scope, recovery actions, and evidence limits.

The refresh button and timing explanation now share a responsive group; the static
coverage cue is neutral text rather than a fake active link. The source-level reviewers
found no remaining copy, recovery, grouping, or static-boundary mismatch. Focused checks
passed for the drift/partial and no-policy/unavailable/invalid states (one selected test
each, 47 excluded), and the guide owner passed in the preceding selected run. The prior
failed assertions are retained as superseded test-contract errors; corrected focused
retests passed. Root and example format checks, `git diff --check`, journey JSON parsing,
and the committed CSS fixture hash check passed.

The live Storybook screen was not ready for review until the maintainer authorized one
further bounded restart. The section below records the current served source and its
remaining visual review boundary. Keep RED-05 and visual UAT pending until the maintainer
reviews it in Chrome.

The broader comprehension lesson is now durable: first-time confusion is evidence about
the job, shared terms, scope, and recovery, so future screen work should reconcile them
against the existing route/job/state/fixture/proof inventory before visual review. The
shared language and journey curation method is in
[`operator-language-and-journey-curation.md`](../../../conventions/operator-language-and-journey-curation.md),
with only high-signal source-supported terms promoted to `GLOSSARY.md`. Do not invent a
cross-product persona model from this one route or create another job registry.

## Current-source preview after approved restart — 2026-11-21

The maintainer authorized one further restart. The previous port-4100 process was verified
in the authoritative `examples/threadline_phoenix` checkout, and the isolated database was
on port 5433. It was stopped and restarted once with the prepared dependency/build paths,
`DB_PORT=5433`, and `PORT=4100`. The current listener belongs to the same checkout.

Read-only requests returned HTTP 200 for the ordinary, drift, partial, and named flow
stories. The ordinary response includes the revised check-timing copy and no old
`Refresh policy inspection` or `Some tables could not be checked` copy. Drift and partial
responses include the table-specific trigger-generation command and `mix ecto.migrate`;
the flow contains the canonical job and recovery steps and no longer contains the old
technical route/job paragraph. These are served-text checks, not visual or interactive
proof.

Startup logged the automatic export-cleanup UPDATE against
`threadline.threadline_export_jobs`. It selected running rows started before
`2026-11-20T16:51:57.460675Z`, set them to failed with `Abandoned`, and updated their
expiry and timestamp. The log did not expose the affected-row count. No follow-up database
query or mutation was made. At that point this was the one maintainer-authorized
additional restart.

The browser-control host remains unavailable; mounted schema-change/refresh behavior also
retains its existing test-run limit.

## Latest static schema preview and peer navigation — 2026-11-21

The maintainer then reported that the static schema select looked interactive but could not
open, and asked for direct links between Redaction screens. Standing task-scoped authorization
now covers preview restarts without per-restart prompts. One restart loaded the current source
on port 4100. Read-only requests returned HTTP 200 for all six Redaction screens. Each screen
shows peer links and a read-only schema value; Invalid Schema displays available schema names
as text. The current Drift screen is open in Chrome. This confirms the served markup, not the
visual review. RED-05 and visual UAT remain pending maintainer review; no further restart
approval is needed. The startup cleanup UPDATE's affected-row count remains unknown, and no
table query was made to count it.

## Separate redaction review from recording setup — 2026-11-21

The maintainer reasoned that a missing Threadline trigger and a field-rule difference are
separate operator jobs: missing installation means new changes for the table are not being
recorded, while an installed trigger with different field rules calls for reviewing the
Redaction comparison. The user should not have to infer that distinction from one combined
matrix or search hidden table details.

The screen now excludes tables with no installed trigger from the Redaction mismatch groups.
It presents those tables in a separate, compact **Recording setup** handoff to the existing
Audit coverage route. Actual installed-rule differences remain directly visible in the
Redaction comparison. No new route or capture/policy behavior was added. This distinction is
now a reusable journey-curation rule: preserve separate jobs on their owning screens and link
between them only for a useful handoff.

The latest source is served by the authoritative checkout at `127.0.0.1:4100`. In Chrome, the
maintainer can inspect the `Rules differ` screen and the `Trigger missing` screen using the
peer navigation above the screen heading. The first shows an expanded installed-rule
difference; the second shows that no rules can be compared and separates the recording-setup
handoff. The changed screen was visually checked in both Storybook light and dark themes, and
Chrome was returned to light mode. This is visual review of those rendered states, not a claim
that every viewport, keyboard path, or mounted refresh behavior was revalidated. The live
maintainer review remains pending before phase closeout.

## Ordinary-state hierarchy follow-up — 2026-11-22

The maintainer further clarified that a routine healthy match should not become a
success alert. The current source omits the green match panel and the duplicate
“Matching tables” heading/count, leaving the configured rules as the default content.
Issue groups remain first when present, followed by ordinary matching rows. Table names
carry their audited-table schema; the fixed one-value schema block is gone. The mounted
selector remains when multiple schema choices exist, and static stories show no inert
schema control.

The server on port 4100 was restarted from the authoritative worktree. The ordinary story
returned HTTP 200 and its markup contains both `public.delivery_attempts` and
`public.delivery_stops`, without a schema-only block, success message, matching heading,
or disabled retry action. Root and example compilation completed, and the stylesheet
golden/hash pins were refreshed. No tests were run. Chrome's automation bridge was
unavailable and the Impeccable screenshot tool could not launch Chrome, so this confirms
served source only; rendered spacing, themes, and interaction remain for the live review.

## LiveView connection is not automatic data refresh — 2026-11-22

The maintainer observed that LiveView has a WebSocket and reasoned that the comparison
could refresh automatically, so a “Last checked” label adds little value. The label is
already removed. Source review shows that this page fetches on entry and requests a new
comparison after a schema change or the explicit “Check again” event. It has no polling
timer or PubSub subscription for background database refresh. The socket carries LiveView
events and rendered updates; by itself it neither polls PostgreSQL nor makes the displayed
comparison continuously current.

Decision: keep timestamps out because they do not change the operator's decision and can
imply a freshness guarantee the route does not provide. Keep the real recheck control and
its recovery guidance for changes made while the page is open. This distinction is part
of the shared operator-language convention. No product behavior changed; Chrome review of
the latest render remains pending.

## Remove the duplicate divider above Tables — 2026-11-22

The supplied Ordinary screenshot showed a rule between the page introduction and the
“Tables” heading, followed by another rule under the heading and row separators. The first
rule was the page header's border; it added no grouping information. Removed that border
while preserving header padding and the existing list rhythm.

Impeccable's layout detector returned no findings. The changed style compiled with
warnings as errors, and the updated CSS fixture and digest pins were regenerated. After a
restart from the authoritative checkout, the Ordinary story returned HTTP 200 and its
served CSS shows the header border is absent. This is served-source verification only;
there is no new screenshot or visual-browser proof. The live Chrome review remains pending.
