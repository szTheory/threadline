# Phase 273: Consistent Rules and a Test for Missing Stories - Context

**Gathered:** 2026-12-31
**Status:** Ready for planning
**Mode:** Autonomous; no question was put to the maintainer. **D-02, D-07, D-11 and D-13 are judgement calls the maintainer may want to overturn.**

<domain>
## Phase Boundary

SWP-01..04, CAT-01, CAT-05, plus two items added by the orchestrator: the coverage poll closing disclosures (272 deferred), and command-line finding messages offering a bare command where the Coverage page holds it (272-VERIFICATION W-a to W-e).

Not in this phase: writing the missing primitive, pattern, area or screen stories (274-276; this phase lists them as pending), walkthroughs (277), new public API, route, config key or dependency. Operator visual redesign stays parked.
</domain>

<decisions>
## Implementation Decisions

### One set of rules (SWP-01)

The two documents contradict each other twice.

- **D-01: Screen states.** `DESIGN-SYSTEM.md` wins. A screen is a folder with one story per situation. A section or pattern puts its states on one page with the state button group. Rewrite the checklist gate "One screen owns its states" to say this. The catalog and its tests already follow it (17 Coverage screen stories).
- **D-02: Preview controls.** `DESIGN-SYSTEM.md` wins. A preview shows the controls the mounted screen has in that state: enabled-looking and inert; disabled only when the real control is; none the screen lacks; none removed because a preview cannot act. Rewrite the checklist gate "No control that cannot act": it keeps "no dead or decorative control in the product" and no longer says to remove controls from previews.
  - This narrows a v1.57 maintainer correction. Reason: CAT-04 needs a story to match the screen.
  - Sweep every `static_preview` branch in `lib/threadline/operator_surface` against the rule. Known breaks: `evidence_live.ex` `read_failure` drops Retry and "Try again."; `timeline_live/filters.ex` renders `disabled` buttons in `results_error` and `results_empty`; `row_history_view.ex` hides actions; `filters.ex:245`. A control hidden because it is a different element (a `<button>` standing in for a `<.link>`) is fine.
- **D-03:** The checklist links to the DESIGN-SYSTEM rule instead of restating it, and a doc contract test asserts the link and the absence of the two old sentences.

### Wording and data (SWP-02, SWP-03)

- **D-04: "Results" everywhere the operator reads "Evidence".** Strings are in `273-UI-SPEC.md`. Also stories (`page_header`, `card`, `audit_changes`) and the example app's home ("Evidence vault", "Review evidence, ..."). Module, route, param, `data-testid` and CLI names keep `evidence`. The stress harness is dev-only and stays.
- **D-05: Results uses the Coverage words** for host-recorded statuses: `Presentation.status_label/1` maps `covered` to "Covered" and `uncovered` to "Not covered" (271 deferred item).
- **D-06: Statuses the library writes** (read from the writers, not the UI's label map):

| Record | Written | Fabricated today |
|---|---|---|
| RetentionRun | `queued`, `running`, `completed`, `failed` | `pending` (demo seed `retention_runs.ex`, Storybook `fixtures.ex`, retention evidence in `retention_tail.ex`) |
| ExportJob | `pending`, `running`, `completed`, `failed` | `queued` (Storybook `:many` exports) |
| EvidenceRecord `summary_status` | host text, any non-empty string | allowed, but demo `snapshot` renders the banned word "Snapshot" |

  Change retention `pending` to `queued` (renders the same "Queued"); drop the `queued` export fixture; the sidebar label "Cleanup pending" becomes "Cleanup queued". Keep the UI's tolerance of unknown statuses.
- **D-07: Demo evidence statuses `snapshot` and `active` become `completed`.** Hosts may record any string, so this is taste, not truth.
- **D-08: Coherent records.** A failed demo cleanup has `completed_at`, `duration_ms` and `error_message: "prune_error"` as the pruner writes them (today: a free sentence and no end time). A queued run has `deleted_count: 0`, an origin, and no start time. A test in the example app loads the Storybook fixtures and asserts the D-06 sets and these field rules; a demo-seed test does the same against the database.

### Title size (SWP-04)

- **D-09:** Add `--tl-font-size-subtitle: 24px` to `01_tokens.css` and use it for `.tl-evidence__record-title` only (28px today; no 24px font token exists). Update the token list in `style_contract_test.exs`, the CSS golden and its pins.

### Missing-story test (CAT-01)

- **D-10: ExUnit in the example app** (`storybook_coverage_test.exs`), no browser, under a second. It runs in `mix verify.example`; confirm that CI job runs on library-only PRs.
  - **Components:** every public function component of every `Threadline.OperatorSurface` module, from `__components__/0` (verified: it lists them with each `values:` list; no source parsing). `defp` components are not shared and are out. Function components with no `attr` do not appear (`Overlay.clipboard_toast_templates/1`); list them by hand as exemptions.
  - **Variants:** every non-nil value of every `values:` attr. Covered when the owning story sets it in a variation or template, or it is the default and the owner exists.
  - **Screens:** every live route under `/audit` from `ThreadlinePhoenixWeb.Router.__routes__/0`, keyed by module and action, mapped to a `storybook/screens/` folder. A new route with no entry fails.
- **D-11: What counts as a story.** A primitive (`UI.*`, `Components.*`) needs the story that declares `def function`. A pattern or area (public component under `Live.*`) needs a `components/`, `groups/` or `sections/` story that references it directly, or through a Storybook preview module that story calls. Being drawn inside a screen does not count, so Phase 275 has a list to empty. Resolve references from the story's AST (aliases and `<Alias.fun` tags), not from render traces, which cannot tell direct from nested.
- **D-12: One manifest, two kinds of entry.** `pending` names the component, variant or screen and the phase that closes it (274, 275, 276). `exempt` carries a reason (redirect-only `StartLive`, the dev-only `StressLive.Sections`). The test fails when: something is missing and unlisted; a pending or exempt entry now has a story; an entry names something that no longer exists; a reason is blank. Prove each failure with the pure comparison function and made-up inputs.

### Render check (CAT-05)

- **D-13: One new Playwright spec, `operator-storybook-render.spec.ts`, mobile project only.** It reads every `*.story.exs` from disk (so archived entries are included, and there is no list to maintain), one test per story (144 today). Per story: one load at 390x844, then toggle `psb:dark` on `<html>` for the other theme (the existing spec does this; no reload); press each state button. Fail on: non-200, LiveView not connected or `phx-error`, `pageerror` or console error, no preview root (guide pages excepted), document overflow over 1px, or any preview root with `scrollWidth > clientWidth + 1`.
  - Cost: estimated 2-3 minutes on a leg that takes about 20 of its 34. Measure it; over 4 minutes, stop and split rather than raise timeouts. It adds nothing to test partitions.
  - Adds no both-themes or desktop-leg duplicate. Overlays are checked closed; existing specs open them.
- **D-14: No overflow allowlist.** Fix what fails. Make any fixed-`dark` preview use `theme_mode="storybook"` so both themes are real. Also in the walker, assert no preview text contains "Evidence" or "proof history" (keeps SWP-02 true at no extra cost).
- **D-15:** Spike this spec first (plan wave 1): Storybook's own chrome at 390px and the number of failing stories are unknown. Check the CI workflow contract tests for a list of spec files.

### Disclosures closed by the coverage poll

- **D-16: Fix it on LiveView 1.0 as well; no version gate.** The poll's `last_checked_at` changes every 30 s, and each patch removes `open` from `<details>`.
  - Content that never changes under one id: `phx-update="ignore"`. Phone nav (`surface_header.ex`; its panel is a sibling, so only the summary is frozen; put the current page in the id so it closes on navigation) and `full_value` (id derived from the value).
  - Content or openness the server changes: the LiveView holds the state, as Coverage does (272 D-07): Timeline "Look up a record", "More filters", and the Redaction rows. The server still opens them when it does today (lookup error, active advanced filters).
  - Rejected: `JS.ignore_attributes` (LiveView 1.1 only, and it would stop the server opening "More filters").
  - **Proof:** server tests send `:threadline_refresh_coverage` and assert state held; one mobile browser test opens nav, lookup, More filters and a full value, waits past one real poll (about 35 s, once), and finds all open. Red first. Do not lower the poll floor.

### Command-line finding messages (W-a to W-e)

- **D-17: One rule decides for page and command line.** A message embeds a `mix threadline.gen.triggers` command only when the Coverage page would show that command for that row (`CaptureSetup.by_hand/2` and `holds/3` with the same catalog needs). Otherwise it says the same thing the page says, naming what to change first, with no command. Move the decision and hold sentences into a hidden `Threadline.Health` module both use; health code does not depend on `operator_surface`. Order:
  1. **W-a** key, legacy and shared-function messages: no command where held; where flags must be repeated (`--except-columns`, before-values), say so in the message.
  2. **W-b** where a second hand-added trigger is in place, the same message names its removal, so following one message never doubles records.
  3. **W-d** a shared-function fix that would start storing a column hidden only through the other table's function is held, naming the column (page and CLI).
  4. **W-c** the function reader treats a hand edit written with `=` or inside the `INSERT` values as hand-edited.
  5. **W-e** add "Keep it at one level." to the page's overlap sentence.
  - **Proof:** extend the 272 fix matrix: every command any message prints is run, and no table ends recorded less, twice, or storing a hidden value. Messages with no hold stay byte-identical where possible. Watch the 800-line and 120-line limits (`trigger_findings.ex` is 575).

### Small deferred items taken

- **D-18:** unused `byte_index/2` in `evidence_live_test.exs` (remove); env-gated `Phase251 Coverage availability boundaries` copy (update to "Coverage isn’t turned on"); example app's vendored `phoenix_live_view.esm.js` (copy from `deps`, add a version-equality test); `as_of` clock drift in `row_key_composite_test.exs` (read the database clock).
- **Left open:** the intermittent mobile clipboard-toast inset (1 in 16, cause unknown, unrelated code; needs its own diagnosis). Remaining 272 context ideas (generator capture of Threadline-named tables, key-type pre-check, persisting CLI flags, combined command, `expected_tables` reminder) are features, not consistency fixes.

### Claude's Discretion

Module and test names, manifest layout, plan boundaries. Suggested: (1) rules, wording, data, title, small items; (2) render-check spike and overflow fixes; (3) omission test; (4) disclosures; (5) command-line messages.

`CHANGELOG.md` Unreleased: Results wording, the two status labels, disclosures staying open, message changes. No Hex publish.
</decisions>

<code_context>
- Tests asserting old strings: `export_status_live_test.exs:475-531`, `policy_redaction_live_test.exs:651`, `operator-storybook.spec.ts` (card text ~401, "Needs capture" ~3139-3410), `storybook_stories_test.exs`.
- Demo data changes: check `walkthrough_*` tests and `WALKTHROUGH.md`.
- Existing owner rule to keep and not duplicate: `storybook_stories_test.exs:975`.
- Local test database: `docker compose up -d --wait postgres`, prefix Mix with `DB_PORT=5433`; never 5432. Run browser specs through `mix verify.example_browser`. Finish with `DB_PORT=5433 mix ci.all`.
</code_context>
