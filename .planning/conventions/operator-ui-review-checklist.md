# Operator UI review checklist

These are the corrections the maintainer made during the v1.57 Audit cleanup and
Results design review, rewritten as gates to apply **before** a screen, flow, or
component is presented for review. They do not replace:

- [`DESIGN-SYSTEM.md`](../../DESIGN-SYSTEM.md) — screen, state, and Storybook conventions
- [`GLOSSARY.md`](../../GLOSSARY.md) — operator-facing vocabulary
- [`operator-language-and-journey-curation.md`](operator-language-and-journey-curation.md) — job and flow curation

Run this list on every UI change. The goal is that the maintainer reviews design
judgment, not repeated mechanical corrections.

## Job and flow

- [ ] **Every element serves the job.** Delete any block, link, or caveat that does not change what the operator decides or does next. Restyling noise does not fix noise.
- [ ] **The UI explains itself.** Labels and structure carry the meaning; at most one front-loaded sentence of explanation per region.
- [ ] **The primary action names its effect.** If pressing it starts the cleanup, it says “Start the cleanup”, not “Review and confirm”.
- [ ] **Do not ask for a step the UI can do itself.** Estimate when the screen opens; do not put an “Estimate” button in front of the result the screen exists to show.
- [ ] **No control that cannot act.** The product has no dead or decorative control, and no “Back to …” that assumes the operator’s origin. For controls in a static preview, follow [the preview control rule](../../DESIGN-SYSTEM.md#screen-states-and-storybook-conventions).
- [ ] **One scenario per flow.** Subject, counts, and rows stay identical across the flow’s screens. A new row appears where it really appears — a queued cleanup above the existing history, not below it.
- [ ] **Failure arithmetic reconciles.** After a failed run, keep the rows it did delete and add the retry’s work; do not restate the original total as if nothing happened.
- [ ] **Every state has a real cause.** Name the situation that produces it. If the honest answer is “a 500”, it is not a screen — fold it into the generic failure state.

## Copy and vocabulary

- [ ] **Check `GLOSSARY.md` first, and update it first.** The operator-facing word goes in the UI; the internal name stays in modules, routes, and the API.
- [ ] **No internal jargon in operator copy:** evidence, verdict, proven, proof, snapshot, provenance, support lane.
- [ ] **No explanatory filler blocks**, and no heading or sentence that restates the breadcrumb.
- [ ] **State labels are natural.** “Standard dialog”, “Confirmation error”, “Cleanup still running” — never “Happy path” or “Boundary”.
- [ ] **Names stay in sync.** Sidebar group, folder, screen title, breadcrumb, and the flow that names the screen use the same word. Nested screens live in their parent’s folder.

## States and layout

- [ ] **Screen states follow one rule.** Lay out the states of a screen, section, or pattern as [the screen states section](../../DESIGN-SYSTEM.md#screen-states-and-storybook-conventions) says.
- [ ] **Page-level states are page-level.** Not found, could not load, and unavailable use the shared `tl-page-state` block — no H1, no content card, no reference row. A missing record reads like a 404.
- [ ] **Collapse distinctions that do not change the next action.** Several ways to be “not found” are one state, not four.
- [ ] **Empty content region vs page-level state.** `tl-empty` (and `tl-empty--flush`) inside a content screen; `tl-page-state` when the page itself has nothing to show.
- [ ] **Breadcrumb by context, page title for content.** Show the breadcrumb when subject or parent context exists; do not invent context; do not repeat the breadcrumb in a second heading.
- [ ] **Check both themes and phone width.** Dark mode and 390 CSS pixels are part of the review, not a later pass.

## System reuse

- [ ] **Search before styling.** Use the existing component or variant; a new variant needs a stated reason. Do not fork a one-off.
- [ ] **Promote repeats.** If a pattern appears twice, make it shared and document it in `DESIGN-SYSTEM.md` instead of copying markup.
- [ ] **Storybook chrome is Storybook’s.** Chrome, guides, and state indexes use the Storybook flow font; Threadline fonts stay inside the product preview.
- [ ] **Long values are handled.** Identifiers and commands use monospace; copying uses the shared click-to-copy pattern with a toast — no duplicate Copy buttons.

## Data

- [ ] **Ordinary fictional data**, deterministic and plausible for the business. Stress and canary data stay separate.
- [ ] **Same data within a flow** (see the flow gate above).

## Verify mechanically

Run these before presenting:

```bash
mix format --check-formatted
mix credo --strict
mix verify.deps_audit
mix test test/threadline/operator_surface/copy_contract_test.exs
mix test test/threadline/operator_surface/style_byte_lock_test.exs
mix test test/threadline/operator_surface/live/evidence_live_test.exs
mix test test/threadline/operator_surface/live/retention_history_live_test.exs
mix test examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs
mix test examples/threadline_phoenix/test/threadline_phoenix_web/walkthrough_evidence_test.exs
```

When routes, controls, primitives, or browser tests change, regenerate the
operator evidence fixtures and commit them with the change:

```bash
mix run scripts/regenerate_operator_inventory.exs
```

Then capture the screen at 1440×900 and 390×844 in both themes
(`.claude/skills/impeccable/scripts/impeccable shot <url>`) and look at it.

An intentional CSS change means refreshing the golden in
`test/fixtures/style/operator_surface.css` and its pins in
`style_byte_lock_test.exs`, following `test/fixtures/style/README.md`.

## Before calling a branch landable

A green focused suite is not a green branch. Run the full set once the design
work is done, and fix what it finds before merging:

```bash
mix format --check-formatted
mix credo --strict
mix dialyzer
mix verify.deps_audit
mix test
```

The browser lane (`mix verify.example_browser`, or the PR's E2E checks) is the
only oracle for its own specs; a locator or timing assumption that the redesign
invalidated will not fail anywhere else. Do not merge with a red required check.
Two rules keep those specs honest after a refactor:

- **Assert on what rendered, not on a marker string in the source.** A grep for
  `threadline_preview` silently stopped matching once stories moved to helper
  components (`RetentionPreview`, `InvestigationPreview`, `operator_screen`),
  and 20+ preview stories fell into the documentation branch. Branch on the DOM
  (`.threadline-ui[data-tl-theme]` vs `[data-storybook-guide]`).
- **Locate by stable identity, not visible text.** Distinct folders share a
  label ("Audit cleanup" under both User Flows and Screens); the Storybook
  sidebar's `phx-value-path` is unique. Assert the visible label separately,
  read from the folder's own `_.index.exs` (`folder_name/0`).

## Present the review

- Give clickable full URLs for every screen, story, section, and flow you name.
- **Storybook folder URLs are not pages.** `/dev/storybook/screens/retention` tries to compile `retention.story.exs` and fails. Link the individual story (`/dev/storybook/screens/retention/ordinary`) or a section anchor on a story page.
- Say which states the page covers and what changed, one line each.
- Name what you did not verify (browser lane, screenshots, full suite).

## Provenance

Each gate traces to a maintainer correction in the v1.57 design review
(2026-12-09 → 2026-12-19). The extracted record with commit sources is
`milestones/v1.57-phases/270-review-one-evidence-snapshot-and-its-proof-history/270-LEARNINGS.md`,
section “Design review cycle”.
