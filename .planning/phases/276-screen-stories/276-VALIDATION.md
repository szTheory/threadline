---
phase: 276
slug: screen-stories
status: draft
nyquist_compliant: false
created: 2027-01-01
---

# Phase 276 Validation

| Criterion (CAT-04) | Proof | Plan |
|---|---|---|
| 1. Every screen has a story for each situation | `storybook_screen_states_test.exs`: row per `screen_folders/0`, eight kinds answered, every screen story in one state | 02-04 |
| 2. Home exempt, redirect tested | Manifest exemption; `start_live_test.exs` | 04 |
| 3. No state the screen cannot reach | Per state: `from` function, and a mounted test whose positive assertions hold the words; story draws the mounted component (D-01) | 02-04 |
| 4. Omission test with no pending entry | `storybook_coverage_test.exs`; grep for `pending_screen` | 02, 04 |
| Data agrees with itself | `counts`, duplicate ids, shared Acme fixture assertion, `storybook_fixture_coherence_test.exs` | 02, 03 |
| Screen defects (D-07) | Mounted tests in the library suite | 01 |
| Both themes and 390px | `operator-storybook-render.spec.ts` (reads stories from disk) | 02-04 |
| Mounted pages unchanged by extraction | Existing mounted and `static_preview_controls` tests, browser lane | 02, 03 |

## Decision coverage

| Decisions | Plan |
|---|---|
| D-01, D-02, D-03 | 02, 03 |
| D-04, D-05, D-06 | 02 (built), 03, 04 (rows) |
| D-07 | 01 (messages), 03 (fixture data) |
| D-08 | 04 |
| D-09, D-10 | 02-04 |
| D-11 | 02, 04 |

## Sampling

Tests are red before the fix or story that satisfies them. After each task run its `<verify>`
commands. Browser runs are filtered with `-g` until the phase gate. A `-g` filter that selects no
test is a failure, not a pass: record the number each filtered run executed.

## Phase gate (end of 276-04)

- `DB_PORT=5433 mix ci.all` and the example app `mix test`.
- The whole `DB_PORT=5433 mix verify.example_browser` lane, once; render spec wall time recorded
  (limit 4 minutes).
- No file under a `*-snapshots` directory changed. The only accepted browser failures are the known
  image comparisons; a new or changed failure is a regression.
- `mix format --check-formatted` and `mix credo --strict` in the root and the example app.
- Database: `docker compose -p threadline-276` on port 5433, never 5432.

## Known limits

- A mounted assertion proves the screen says the words in that situation, not that the story matches
  it in every other detail. Drawing through the mounted component (D-01) narrows the rest; Timeline
  is composed in the preview (D-02). The executor looks at the retained captures of each new story
  in both themes; no manual-only verification.
- `from` is checked to exist, not to be the only producer.

Judgement calls the maintainer may want to overturn: "Decided autonomously" in `276-CONTEXT.md`.
