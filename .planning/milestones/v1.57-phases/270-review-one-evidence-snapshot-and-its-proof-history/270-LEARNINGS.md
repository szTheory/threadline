---
phase: 270
phase_name: "Review one Evidence snapshot and its proof history"
project: "Threadline"
generated: "2026-12-09"
counts:
  decisions: 6
  lessons: 5
  patterns: 4
  surprises: 3
missing_artifacts:
  - "270-UAT.md"
design_review_cycle:
  window: "2026-12-10..2026-12-20"
  counts:
    decisions: 8
    lessons: 6
    patterns: 4
    surprises: 4
  sources: "branch gsd/v1.54-handoff commits 542b6a4f..5199f8ac; PR #113"
  checklist: ".planning/conventions/operator-ui-review-checklist.md"
---

# Phase 270 Learnings: Review one Evidence snapshot and its proof history

## Decisions

### Mounted LiveView owns reads, parsing, capability checks and Retry

Static stories call only the shared presentation with deterministic fixtures. Request parsing, repository reads, host capability checks and the real Retry stay in the mounted `EvidenceLive`.

**Rationale:** Static previews must not imply a read, authorization or navigation happened.
**Source:** 270-01-SUMMARY.md

### Fixtures pass through the same allowlisted row presenter as mounted results

Fixture records are projected through `presentation_row/1`, so detail, actor identifiers and arbitrary provenance values never reach rendered output.

**Rationale:** The story cannot show more than production would, and sensitive fields cannot leak through a fixture.
**Source:** 270-01-SUMMARY.md

### Read-failure state omits Retry and its imperative copy

The static read-failure story does not show a Retry control.

**Rationale:** A static preview cannot perform a read, so showing Retry would imply behavior it lacks.
**Source:** 270-01-SUMMARY.md

### Retention's handoff stays subject-scoped

The Retention link selects the `retention_run` subject only. The first-time flow selects the exact Offboarded Co reference in Evidence; the repeat flow starts with that pair already selected. The query value `retention_run` stays while human-facing copy says Retention run.

**Rationale:** Keeps the public route contract unchanged and avoids implying a link the library does not own.
**Source:** 270-02-SUMMARY.md

### Loading is marked not applicable for the Evidence route

The route reads synchronously in `handle_params/3`, so no loading story or retry claim was added.

**Rationale:** Inventory dispositions must match the real source owner, not an assumed state.
**Source:** 270-02-SUMMARY.md

### The Proven claim is bounded to the recorded snapshot

Copy explicitly excludes independent proof of purge completion, complete capture, or absence of other activity.

**Rationale:** Evidence is a host-written attestation, not independent verification.
**Source:** 270-01-SUMMARY.md, 270-VERIFICATION.md

---

## Lessons

### The latest-return link dropped the exact reference

The mounted link back to latest lost `subject_ref_json` and `mode=latest`, so a reviewer returned to the generic subject view. A failing mounted regression test found it before the stories were built.

**Context:** Found in Plan 01 Task 1 RED. The fix preserved `subject`, the exact reference and `mode=latest`.
**Source:** 270-01-SUMMARY.md

### Static scenes kept navigation into mounted routes

Review finding CR-04: Evidence summary and capability-fallback links, and the Retention handoff, still navigated from inside static stories.

**Context:** Fixed by propagating a `static_preview` flag so links are inert, with a render contract across all four screens and both flows.
**Source:** 270-REVIEW-FIX.md

### Repeated scenes in one story page shared document IDs

Review finding WR-01: several Evidence scenes in one flow reused main and navigation IDs.

**Context:** Fixed with a configurable `id_prefix` per scene and checks for unique IDs and skip-link targets.
**Source:** 270-REVIEW-FIX.md

### A browser proof can fail for reasons that are not product failures

The first authorized Playwright run failed at Chromium launch under the sandbox; the next stopped at login because the demo admin did not exist. Neither was an Evidence assertion failure and neither was treated as a product red. The third run passed 1/1.

**Context:** Receipts for every attempt are preserved; the allowance was consumed per attempt, with no automatic retries.
**Source:** 270-03-SUMMARY.md, 270-03-BROWSER-RECEIPT.md

### A static source contract proves paths and links, not behavior

The inventory contract checks story paths and literal relationships. It does not establish Storybook runtime loading, mounted navigation, authorization, reads or focus behavior.

**Context:** Phase verification kept those claims with their mounted and browser owners.
**Source:** 270-02-SUMMARY.md, 270-VERIFICATION.md

---

## Patterns

### One shared production presentation for mounted page and static stories

Extract a function component (`EvidenceLive.presentation/1`) used by both the route and Storybook, with an explicit static-preview state that hides controls that cannot act.

**When to use:** Any operator screen that needs both a mounted route and a faithful catalog story.
**Source:** 270-01-SUMMARY.md

### Source-only inventory contract for flow ownership

Assert story paths, route/job/scenario/fixture links, state disposition and proof ownership from the canonical inventory rather than a parallel registry.

**When to use:** When adding a flow or screen to the Storybook catalog and its ownership links must not drift.
**Source:** 270-02-SUMMARY.md

### RED evidence classified before GREEN

Capture the failing assertion as a machine-classified RED report, then confirm GREEN with the same named owner.

**When to use:** TDD tasks where later reviewers need proof that the test failed for the intended reason.
**Source:** 270-01-SUMMARY.md, 270-02-SUMMARY.md

### Preserve unrelated dirty work and hand it off by name

When a broad owner fails on other people's uncommitted changes, record the exact failing assertions in `deferred-items.md` and do not edit those owners.

**When to use:** Shared worktrees with pre-existing uncommitted work.
**Source:** 270-01-SUMMARY.md, 270-02-SUMMARY.md

---

## Surprises

### Broad owners were already red before the phase started

The Storybook owner reported 52 tests with 4 failures and the source-contract owner 21 tests with 7 failures. All came from pre-existing dirty catalog work and stale locators, not from Evidence.

**Impact:** Phase proof had to rely on focused owners, and broader suites are not claimed green.
**Source:** 270-01-SUMMARY.md, 270-02-SUMMARY.md, 270-VERIFICATION.md

### A stale Redaction assertion failed an Evidence-adjacent owner

WALK-04-02 expects "Compare the configured redaction policy," but the source shows "Configured policy matches deployed trigger policy."

**Impact:** The walkthrough owner had 1 failure outside Evidence; carried as a deferred item.
**Source:** 270-01-SUMMARY.md, deferred-items.md

### `tsx` was declared but not installed, and the shared npm cache was not writable

Installing with the shared cache failed with a permissions error; a task-local cache succeeded and was removed afterward.

**Impact:** Small setup cost, no manifest or lockfile change.
**Source:** 270-02-SUMMARY.md

---

# Design review cycle (2026-12-10 → 2026-12-19)

Post-closeout maintainer review of the operator surface in Storybook, on branch
`gsd/v1.54-handoff` (PR #113). Every item is traceable to a commit on that branch
or to the curation documents it changed.

## Decisions

### Operator vocabulary is Results, not Evidence

Operator copy says Results, and Cleanup results in the Audit cleanup context. Modules,
routes, and the CLI keep `evidence`.

**Rationale:** “Evidence”, “verdict”, “Proven”, and “proof history” are internal domain
words that made the operator read the implementation instead of the result.
**Source:** 4a2b4d4c, GLOSSARY.md “User-facing vocabulary”

### One screen owns its states

The seven Evidence stories collapsed into one Cleanup results screen with a pill state
index at the top.

**Rationale:** Separate stories for one screen multiplied maintenance and hid the shared
structure the operator actually sees.
**Source:** fde1f55d

### A missing record is a page-level 404

Not-found, invalid-selection, and read-failure consolidated into one `tl-page-state`
block with no H1, reference row, or content card.

**Rationale:** A missing record is not a variant of the content screen; forcing it into
that shape produced four bespoke empty states.
**Source:** c67ccddb, 7c221a35, a0eda3cb

### Sections use the same state index as screens

Multi-state section stories carry `psb-section-states`; Storybook builds the pill nav
from the section titles.

**Rationale:** The maintainer asked for one consistent jump-down mechanism everywhere,
not a second bespoke list.
**Source:** 5199f8ac

### Start a cleanup estimates on open and names its action

The explicit Estimate button and “Review and confirm” are gone. The screen auto-estimates
and the primary action is “Start the cleanup”.

**Rationale:** The estimate is what the screen exists to show, and the button does not
review anything — it starts the run.
**Source:** fde82dcd, 77624d85, ffd85bb6

### The evidence history screen is gone

Earlier results are reached from the subject’s record, not a duplicate top-level screen.

**Rationale:** A second screen for the same job added navigation without adding a decision.
**Source:** 2cf54c75

## Lessons

### Caveat blocks read as AI slop

The “What this verdict covers” paragraph did not change a decision. Deleting it was the
fix; editing it was not.

**Context:** The block restated limits already visible in the recorded fields.
**Source:** 4a2b4d4c

### A state with no plausible cause is not a screen

The maintainer asked what real situation produces “Results unavailable” when a 500 already
covers it. The state survives only as the shared page-level failure.

**Context:** Review of `evidence/read_failure` and `evidence/capability_disabled`.
**Source:** a0eda3cb

### Inconsistent data across a flow destroys trust

Recent cleanups changed between screens, and a queued run appeared below older rows. One
scenario has to hold across the whole flow.

**Context:** Review of the missing-history and start-cleanup flows.
**Source:** 8568d8ca, 367cdf0f

### Repeating context is noise

A page H1 that repeats the breadcrumb, or a “Cleanup results” heading above a single
result, adds no orientation.

**Context:** Review of the not-found and single-result states.
**Source:** a0eda3cb, fde1f55d

### Taxonomy labels leak the process into the product

“Happy path”, “Boundary”, and “Error” describe the test plan, not the state. Natural names
carry the same coverage.

**Context:** Modal and primitive variation labels.
**Source:** e83dc254

## Patterns

### State index generated from structure

`installFlowNav` reads `psb-section-states` and builds pills from `psb-user-flow__step`
titles. Screens, sections, and primitives share one mechanism and one chrome font.

**When to use:** Any multi-state screen, section, or primitive page.
**Source:** 5199f8ac, 72cd4100, `priv/static/assets/storybook.js`

### Page-level state block

`tl-page-state` = icon, title, body, optional command block, optional actions.

**When to use:** Not found, read failure, capability unavailable.
**Source:** a0eda3cb, `style/05_feedback.css`

### Vocabulary mapping before UI

Record the internal → operator-facing mapping in GLOSSARY.md, then change UI, Storybook,
guides, and tests together.

**When to use:** Every user-facing rename.
**Source:** 4a2b4d4c, GLOSSARY.md

### Curated language pass before design pass

Run the ux-writing review on the copy first, then the Impeccable review on hierarchy and
layout. Otherwise the design work decorates the wrong words.

**When to use:** Any screen carrying explanatory prose or domain terms.
**Source:** 4a2b4d4c

## Surprises

### The real defect was state count, not styling

The Evidence screen looked like a hierarchy problem. The first useful fix was collapsing
seven stories into one screen.

**Impact:** The rest of the review became about a single page with one structure.
**Source:** fde1f55d

### The same “not found” existed four ways

Ordinary missing record, invalid selection, read failure, and capability-disabled each had
bespoke markup and copy.

**Impact:** One page-state pattern replaced all four.
**Source:** c67ccddb, a0eda3cb

### Storybook chrome font drift is visible in dark mode

Wrapping screen content in `psb-user-flow` fixed both the serif fallback and the
low-contrast description text.

**Impact:** Chrome and preview must be styled as separate surfaces.
**Source:** fde1f55d, a0eda3cb

### A green focused suite is not a green branch

Clearing the design review exposed independent debt in the full suite, Credo,
Dialyzer, the source-size and evidence contracts, the dependency audit, and the
browser lane. Each was invisible while only focused suites ran.

**Impact:** Run the full verification set before calling a UI branch landable;
the browser lane is the only oracle for its own specs.
**Source:** abb8e5d1, 8a0084dc, 0cf967a4

## Branch landing decisions

### Raise the support floor to Elixir 1.17 / OTP 27

The patched `ex_aws`/`ex_aws_s3` releases that clear the blocking advisories
(SSRF, header injection, credential exfiltration) require Elixir 1.17. Pinning
the older versions would re-introduce those fixes, so the floor and its CI min
lane moved together and the change is marked breaking.

**Rationale:** Security fixes win over the older support floor; suppressing the
advisories would leave S3 adopters exposed.
**Source:** 961ae694, `mix.exs`, `guides/upgrade-path.md`

### Regenerate the evidence inventory instead of hand-editing it

The route/control completeness fixtures drift with every intentional surface
change. `scripts/regenerate_operator_inventory.exs` rebuilds them from source,
preserving IDs and reasoned exclusions, and the fixtures README documents it.

**Rationale:** Hand-editing 400+ anchors is error-prone and hides what changed.
**Source:** abb8e5d1, `test/fixtures/operator_surface/README.md`
