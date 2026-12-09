# AGENTS.md

This file provides guidance to Codex and other coding agents when working in this repository.

## What is Threadline

Threadline is an open-source audit trail library for Elixir teams using Phoenix, Ecto, and PostgreSQL. It combines trigger-backed row-change capture, rich action semantics (actor/intent/context), and operator-grade exploration. The Hex package name is `threadline`.

## Architecture — Three Layers

The codebase is organized around three separate layers. Do not conflate their responsibilities:

- **Capture layer** — canonical persistence of row mutations via PostgreSQL triggers. Owns audit transactions, change records, trigger registration, and integrity. Does not own action naming, UI grouping, or retention policy.
- **Semantics layer** — application-level action events binding actor, intent, correlation IDs, request/job provenance, and reason. Actions are not changes; transactions are not requests; users are not always the actor.
- **Exploration/operations layer** — timelines, diffs, filters, as-of queries, exports, health checks, retention, redaction, coverage, and telemetry. This layer matures after capture + semantics prove out.

See `prompts/audit-lib-domain-model-reference.md` for the full domain model, entity definitions, and bounded contexts.

## Domain Language

Use these terms consistently in code, docs, and APIs:

- **AuditTransaction** — groups row changes from one DB transaction (not the same as a request or action)
- **AuditChange** — one row mutation in one audited table
- **AuditAction** — a semantic application-level event (e.g. `member.role_changed`)
- **AuditContext** — execution context (request, job, correlation, route, IP, auth)
- **ActorRef** — stable reference to who did it (user, admin, service account, job, system, anonymous)
- **Correlation** — ties related records across request/job/integration boundaries

## Build & Development Commands

```bash
# Dependencies
mix deps.get

# Compile
mix compile --warnings-as-errors

# Tests
mix test                    # full suite
mix test test/path_test.exs # single file
mix test test/path_test.exs:42  # single test by line

# Formatting & linting
mix format
mix format --check-formatted
mix credo --strict          # if adopted

# Verification entrypoints (canonical — cite these in CI and docs)
mix verify.format
mix verify.credo
mix verify.test
mix ci.all                  # runs all verification steps
```

## CI & Verification Conventions

Launch automated apps and tests in the background by default so the maintainer can
keep using the shared computer. Use managed sessions that retain logs and the real
exit status. Use foreground only when a specific check requires it; explain the
need before activation and bound that interval. Diagnose background
failures within existing limits. A timeout alone does not justify taking focus.

Task-scoped local preview restarts are included in authorized UI work. The maintainer
has a standing preference that agents restart the Threadline PhoenixStorybook as many
times as needed to load and review approved changes; do not ask for per-restart approval
or pause for routine restart ceremonies. This includes the known port-4100 startup
export-cleanup update on the isolated port-5433 database; report its startup log and do
not query the cleanup table just to count affected rows. Keep using the authoritative
checkout and prescribed ports. Preserve explicit test-attempt, no-retry, resource,
destructive-action, and scope limits; ask only when a materially new consequence falls
outside the task authorization.

Avoid microceremonies: do not interrupt the maintainer for routine acknowledgments,
per-step confirmation, or repeated authorization of actions already covered by the
approved task. Batch routine work and report meaningful decisions, blockers, and results.

Before a run with explicit attempt or retry limits, verify its required environment,
locked tools/cache access and formatting. Record every invocation, including
failures before a suite starts, and consume the current orchestration stop/handoff
before retrying. Zero completed iterations do not by themselves renew an attempt
or window. This adds no approval gate to routine authorized checks.

Before a long suite, app process or browser run, do cheap source-to-owner and fixture
reference checks, formatting/whitespace and data-file parsing, then list the exact
selected tests. Verify the intended database, port and capacity before booting an
app. For long or concurrent work, also check available CPU, memory and disk for
the selected workload. After a failure, preserve the receipt, identify and fix
its cause, and rerun only the affected owner in fresh isolated state; keep
already-passing cases when their relevant source did not change. Add a small
source contract when it can move a recurring mismatch from a browser run into a
cheap check.

Give every task-owned app, test runner, database, temporary directory and Docker
resource an identifiable task/project name and a bounded lifetime. Use managed
background sessions with retained logs and exit status; when the work ends, stop
owned processes, close owned database clients, and remove only owned temporary
files and Docker containers, networks, images or volumes that are no longer needed.
Preserve required logs and proof receipts outside disposable locations, plus any
approved review preview. Before Docker cleanup, inspect project labels and volume
mounts; never use a broad prune or remove shared/persistent resources. Before
pausing or handing work back, check that no task-owned process or resource remains
running.

These come from the project's OSS DNA (`prompts/threadline-elixir-oss-dna.md`):

- **Named entrypoints**: prefer `mix verify.*` / `mix ci.*` aliases over ad-hoc commands. Contributors and CI cite these verbatim.
- **Honest default tests**: never silently exclude heavy suites from `mix test` without updating `test/test_helper.exs` and docs together.
- **Stable CI job IDs**: keep job `id:` fields immutable in GitHub Actions workflows. Evolve `name:` freely.
- **Path filters + main**: expensive jobs still run on `main` even when PRs are path-filtered.
- **Doc contract tests**: README, guides, and example app README stay aligned via test assertions.

## Key Design Constraints

- Correct by default — harder to miss capture than to enable it.
- SQL-native — operators query audit data with plain SQL, no opaque blobs.
- Composable — idiomatic Plug, Phoenix, Ecto, Oban, and LiveView integration.
- Capture uses generated PostgreSQL triggers installed through host-owned Ecto
  migrations; preserve that trigger-backed boundary unless a future public API
  decision explicitly changes it.
- Not a SIEM, not event sourcing, not a pgAudit replacement, not a data warehouse product.

## GSD / local planning

Tracked planning artifacts use repository-relative links. Machine-local file links
belong in chat, not in committed documents.

**Zero human verification by default.** Automate UAT and verification (tests, CI
gates where they keep paying off, and agent review for judgment calls such as prose
clarity). Hand the maintainer only secrets, spend, push/publish, and scope decisions.
Full rule: `.planning/PROJECT.md` → Constraints → "Zero human verification by default".

**Research, then recommend — never a blind option menu.** Any GSD step that would
offer architectural, API, UX, scope or dependency options (discuss-phase included)
first fans out parallel researchers, one per decision cluster. Each covers pros/cons,
idiomatic Elixir/Plug/Ecto/Phoenix practice, prior art and footguns from peer libraries
(cross-language where instructive), DX and least surprise, and the expert lenses
(architecture, SRE, security, semver). Each reads `prompts/` and names the sibling
decisions it must cohere with. Also enumerate angles the roadmap did not name, up to
the point of diminishing returns. Return ONE coherent recommendation set with a single
confirm. Ask the maintainer only about major architect-level decisions where research
found no clear winner. Research depth does not follow the advisor calibration tier.

Before asking what to build next, synthesize existing project ideas and current evidence
into ranked candidates, a clear recommendation, and an updated rolling milestone roadmap.
Do not send an open-ended "what next?" prompt when actionable candidates already exist.
Ask for confirmation only after presenting that concrete proposal.

**Research and delivery policy.** Before milestone scoping, phase discussion,
verification, CI or release/CD work, read
`.planning/conventions/research-verification-and-efficiency.md`. It records the
maintainer's relevant-role fan-out to diminishing returns, adversarial synthesis,
small/flat dependency preference, useful automated verification and measured CI/CD
efficiency defaults. Reuse accepted decisions and evidence without reopening them
unless a relevant change or defect justifies it.

**Milestone guide.** Before choosing or closing a milestone, read `.planning/MILESTONE-GUIDE.txt`
(intent, lenses, selection loop, quality/CI/release bar, roadmap ladder to 1.0.0) with
`.planning/MILESTONE-ARC.md`. Operator-UI work follows the approved Brand and Admin direction
below: the task-first quality program is authorized across milestones, with each next scope
selected from current evidence at milestone close.

**`state.begin-phase` argument style depends on which tool is on PATH — check first.**
- `@opengsd/gsd-core` v1.14.0 (`gsd-tools.cjs`, current): requires **flags** —
  `--phase 202 --name "Release 0.10.0" --plans 5`. Positional args are rejected
  (`Error: unexpected positional argument`). Verified 2026-09-22; STATE.md diffed
  afterwards, no corruption.
- Older `gsd-sdk` wrapper: requires **positional** args (`phase`, `slug`, `plan_count`);
  flag-style invocations there can corrupt `.planning/STATE.md`.

Separately, and regardless of invocation style: the `state.*` handlers miscompute this
repo's bespoke progress block. Hand-check `.planning/STATE.md` and `ROADMAP.md` after
calling them.

## Brand and Admin direction (2026-11-10)

Before branding, documentation or Admin UI work, read `brand/BRAND.md`,
`brand/brand.json` and `brand/assets/README.md`. The maintainer signed off this
v1.0 identity on 2026-11-10; its edition date is 2026-11-03. It supersedes the
old identity in `brandbook/` and `prompts/Threadline Brand Book.txt`. The approved `brand/` source is now imported into this current-main milestone
checkout; keep it authoritative through the deliberate runtime/package migration. Inspect
`test/threadline/brandbook_token_parity_test.exs` before migrating assets/tokens.
Preserve old references until package, docs, components and tests migrate together.

Design the new Admin around user jobs and complete flows, with catalog coverage
from primitives through components, page states and journeys. Use PhoenixStorybook
in the example/dev/test boundary for now; apply Fablebook principles without
adopting its unfinished library. Use deterministic, realistic adoption scenarios
with meaningful happy, error and boundary states, connected to executable tests.
Keep user-facing vocabulary distinct from compatible public module/API/route names.
The signed-off identity does not by itself authorize new white-label or login APIs.
Map actual jobs/routes/states before broad rebuilding, then validate one ordinary
whole-task slice using shared production components. Keep normal fictional business
data separate from stress cases. Use bounded batches and matched before/after
captures with behavior/accessibility proof; preserve Threadline's automated
verification policy. Detailed transfer findings are in
`.planning/research/2026-11-10-brand-admin/README.md`.
Accrue's brand/UI refresh is work in progress. Treat its lessons as comparison
evidence and hypotheses to evaluate against Threadline, not as authority or a
blueprint. Distinguish owner feedback, implemented safeguards, design proposals
and unresolved findings before transferring a lesson.

Treat Admin UI refinement as a long-running program likely to span several or
many milestones, not a one-milestone polish pass. Systematically connect
supported screens/states in PhoenixStorybook to the existing route/job inventory,
JTBD, actors, domain language, fixtures and complete user flows; do not create a
parallel registry. Use PhoenixStorybook as the main visual iteration and
coverage surface as far as it faithfully represents production components and
screens, while preserving mounted LiveView checks for real routing, authorization
and interactions. Keep behavior/API churn low unless evidence shows a concrete
task blocker. Do not treat one milestone as overall UI completion. At the end of
each UI milestone, stop for the maintainer's requested review, capture ad-hoc
feedback, complete bounded `$gsd-quick` cleanup tasks where appropriate, then
continue with the next UI milestone. Carry larger feedback items into the rolling
UI backlog. Maintainer feedback is steering, not the coverage system; derive
coverage from the canonical inventory and review it proactively across catalog
levels and complete jobs. This requested review loop is project steering, not a
manual UAT gate for behavior that can be verified automatically. Keep
persistence/connection safety, measured performance, adopter-led integrations,
and measured dependency work in the rolling horizon; promote safety ahead of UI
only if a bounded check proves a material failure.

When a UI milestone is closed and archived, proactively open the live PhoenixStorybook
from the owning checkout in Chrome and hand the maintainer direct routes plus a short,
milestone-specific list of screens, states, and design questions to review. Use the live
Storybook as the feedback surface, not saved screenshots. This is a design-feedback
handoff and does not change the automated verification limits or create a manual
behavior-verification gate.

When building, reviewing, or correcting operator UI or Storybook copy, align its domain terms, canonical job,
authorized role, task flow, fixture, and proof against
`.planning/conventions/operator-language-and-journey-curation.md`. Do a first-time
operator pass over the whole task and the affected shared components, so the
maintainer does not have to discover unclear scope, counts, status meaning, action
value, or recovery one screen at a time. Treat observed feedback as product evidence:
verify it against source, distinguish observation from inference, and propagate a
shared correction to every affected representation. Keep Threadline's `ActorRef`
distinct from the person using the operator UI. Curate route/job/actor/state/fixture/
proof links in the existing journey inventory; do not build a parallel persona or
JTBD registry. Use only roles supported by actual route authorization, and keep
route-specific decisions in the route entry and phase artifacts.

PhoenixStorybook and Phoenix LiveView/HEEx are the approved implementation for
this milestone, not React. Revisit migration to Fablebook only when it is ready
and a deliberate adoption decision is made; do not build a speculative adapter.

Catalog granularity is a standing requirement: use PhoenixStorybook's native
component stories for individual production components, with meaningful
variations separately described and anchored within that component; use distinct
named stories for cohesive component groups, screens/areas, and user flows, and
nested labeled folders to express those levels. Do not combine unrelated
components or state families into one showcase page. Keep short review cues,
scene headings and guide links in PhoenixStorybook's own presentation. Keep
route/job/fixture references, provenance and proof limits in the journey
inventory or source notes. Keep the Threadline theme wrapper for rendered
product UI. Reconcile the
whole catalog with the existing route/job/state/fixture/proof inventory and
continue the remaining work across milestones. Do not create a parallel catalog
registry or use static stories to simulate mounted routing, authorization,
database reads, refresh, downloads, focus or mutation behavior.

Browse and build the catalog from the operator's whole job down to its smallest
building blocks: User Flows, Screens, Sections, Patterns, then Primitives. A
flow connects screens; a screen can contain several screen-specific sections;
patterns are reusable across screens or sections; primitives are the smallest
production UI units. Start visual review with the core investigation jobs from
the canonical journey inventory, one complete flow at a time. Use maintainer
feedback on each flow to refine its screens and extract the shared sections,
patterns, and primitives before moving to secondary operations workflows such
as export history.

For maintainer UI reviews during early iteration, open the live PhoenixStorybook
from the working checkout in Chrome. Give the maintainer PhoenixStorybook links
for manual review. If a journey has no Storybook entry, report the catalog gap
and use the mounted demo only for agent-run verification. Use matched before/after
screenshots only after the maintainer has
established a good baseline and a concrete change is ready for comparison. Verify
which checkout owns a local preview before opening it, and stop duplicate
Threadline preview servers when they are no longer in use. For Docker cleanup,
inspect project labels and volume mounts first; remove only resources that are
clearly task-owned and disposable. Do not run a Docker-wide prune or remove
shared images, persistent databases, or resources belonging to other projects.

For each UI pass, apply the Impeccable design critique when available and check the
shared production component both on its own and in the full screen. Use the approved
brand tokens and the established conventions for that component type. Prefer an
existing component with explicit, meaningful variants; add bespoke UI only when its
behavior or meaning is actually different. Cover the states that change the design
decision (ordinary, empty, error/unavailable, and relevant boundaries), and omit
actions or pagination directions that cannot be used. Check hierarchy, spacing,
alignment, responsive wrapping, and whether links and controls communicate their
actual affordance. Remove repeated calls to action and decorative metadata that add
noise rather than helping the operator understand the record.

Do not use middle dots as separators in UI copy or Storybook examples. Write a
short phrase or use layout to group related details.

Use inline copy for audit values and record references. Stack before and after
values with aligned labels and omit comparison labels on inserts. Anchor
Storybook screen overlays and clipboard feedback to the app preview. Keep skip
links hidden until focused.
In standalone row-history stories, the scrim fills the whole canvas and the
drawer meets its top, bottom, and right edges.
Keep the drawer's status panels flush with the content column. Use the shared
state component and its action slot for available recovery actions. Omit Retry
and View latest snapshot from static previews that cannot perform them.
Make snapshot values click-to-copy, with full-value tooltips on hover and
keyboard focus for truncated values. Keep values readable when scripts are
disabled and leave redacted or missing values as plain text. Top-align snapshot
field names with their values.
Provide pinned and interactive Storybook examples for tooltips and clipboard
feedback so both visual review and behavior are easy to check.

Lead transaction changes with one operation and table heading, then the
capture time and changed fields. Put the Row history link after the fields.
Show the record ID or key below the capture time when several changes target
the same table or the change has no row history link. Use a timeline in row history,
where the order helps people compare saved snapshots.

Review ergonomics: standalone component stories default to a transparent
Storybook canvas; use an explicit themed surface for screen/state examples that
need the app background. Prefer shared wrapper behavior over one-off story
patches. If changed CSS is compiled into a long-running app process, reload that
process after the source change and verify the affected live route before
handing it back. Keep the preview available for review and make its URL and
readiness clear so the maintainer does not have to guess or hard-refresh stale
output.

Checkout ergonomics: continue in the checkout that owns the active milestone and
preview. Use explicit tool working directories when needed; do not ask the
maintainer to manually change directories or create a new worktree just because
a milestone changes. Isolate elsewhere only when a concrete conflict or safety
need makes it materially useful.

Threadline's operator CSS is embedded by `Threadline.OperatorSurface.Style` at
compile time through `@external_resource` and `@stylesheet`. Running `mix compile`
updates the compiled file but does not replace that module in an
already-running Phoenix VM; a browser hard refresh cannot load it. After changes
to these CSS segments, restart the Storybook app as needed, then check the requested
live route and rendered stylesheet before reporting the fix. No per-restart approval is
needed within an already-authorized task.

PhoenixStorybook's `:page` story renderer does not apply its `color_mode_class`
to the page sandbox. The color-mode hook toggles `psb:dark` on the document root,
so Threadline Storybook theme CSS must also follow that root state; do not rely
only on `color_mode_sandbox_light_class`, which covers component variations.
The selected mode is persisted per browser as `psb_selected_color_mode`. Before
diagnosing a dark preview as stale CSS or a theme bug, check the switcher's
selected mode and the live `html.psb` / `html.psb:dark` root class; then confirm
the Threadline tokens follow it. A dark appearance alone does not establish a
broken mode switch.

## Reference Documents

- `prompts/audit-lib-domain-model-reference.md` — full domain model, entities, bounded contexts, API shapes
- `prompts/threadline-elixir-oss-dna.md` — engineering habits and quality bar from sibling projects
- `prompts/THREADLINE-GSD-IDEA.md` — project vision, constraints, and first milestone intent
- `brand/BRAND.md` and `brand/brand.json` — current approved identity and voice
- `prompts/Threadline Brand Book.txt` — historical identity; superseded by `brand/`
- `prompts/prior-art/` — ecosystem research (Elixir/Phoenix/Ecto best practices, auth domain, CI/CD patterns)

## Privacy

Do not copy the maintainer's name, home-directory path, shell prompt, or other
machine-specific identifiers from local context into tracked files, planning
artifacts, examples, or commit messages. Use role names and repository-relative
paths; include absolute local paths in chat only when a clickable link is useful.
