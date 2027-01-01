## Deferred Items

- Redaction hints print backticks around `mix threadline.gen.triggers`
  status: open
  **What:** the hint string is shared with `mix threadline.policy.show`, and the page shows the backticks as written (276 D-08).

- Timeline says "Large export — will stream in chunks."
  status: open
  **What:** jargon between 5,001 and 10,000 matches; it makes no wrong claim (276 D-08).

- Cleanup history wraps mid-word, and the Search tools column shifts at desktop width
  status: open
  **What:** layout only (276 D-08). With a long account ID in Started by, the desktop table also breaks the count 2147483647 across two lines (Audit cleanup, Long IDs and large counts story).

- The deletion estimate button still says "Generating preview…" while it works
  status: open
  **What:** `phx-disable-with` in `retention_history_live/components.ex`; the screen otherwise says "estimate". Not in the 276-UI-SPEC copy table, so it was left as it is.

- The modal component story still says "Prune retention window permanently?"
  status: open
  **What:** sample copy in `storybook/components/overlays/modal.story.exs`, with browser and story tests that quote it. No Admin screen says this.

- A support-scoped reader can be told that a record has no changes when some are only outside their scope
  status: resolved
  **What:** fixed at the start of 276-02. A scoped read that finds nothing, or nothing up to the selected time, now says what is available in the reader's scope, in the same words whether or not hidden rows exist.

- Other screens can still claim absence to a scoped reader
  status: open
  **Assigned:** Phase 277 (FLOW-03), all three screens: Actor activity, Transaction and first-run Timeline.
  **What:** Actor activity says "No actor activity recorded" when a scope hides every transaction of that actor. Transaction says "No row-level changes captured" and points to audit readiness when a scope hides every change. A scoped first-run Timeline says no changes were captured. Row history was fixed in 276-02; these three were left as they are.

- Actor activity's pager counts "matching changes"
  status: open
  **What:** the rows are transactions; `UI.Page.pager` with no match count says "Showing N matching changes" on every surface.

- Row history's key error is written for developers
  status: open
  **What:** a record of a two-part-key table shows the `ArgumentError` text, which names a schema module and asks to "pass a map or keyword list".

- Row history cuts a long record ID in its title with no ellipsis
  status: open
  **What:** `Presentation.short_id/2` in `RowHistoryLive`.

- Four source locators in the operator journey inventory no longer match their files
  status: open
  **What:** `source-timeline-record-lookup-mount`, `source-route-transaction-11`, `source-drawer-3` and `carry-adm06-requirement`; stale before Phase 276 started.

- A long table name runs into the Actor activity card padding on a phone
  status: open
  **What:** layout only; seen in the long actor ID story with `customer_support_ticket_reply_translations`. Nothing is cut and the page does not scroll sideways.

- The per-screen browser assertions for Exports and Audit cleanup never run
  status: resolved
  **What:** fixed in 276-04. The `screens/exports/*`, `screens/retention/*` and `sections/exports/*` cases sat inside the `routeKey.startsWith("groups/")` branch of `operator-storybook.spec.ts`. They are now looked up by exact route key, and a key that names no story fails.

- The mounted Exports page shows a support reader no read-only chip
  status: open
  **Assigned:** Phase 277 (FLOW-03).
  **What:** `ExportStatusLive.render/1` does not pass `scoped` to `UI.Page.shell`, which Timeline, Transaction, Row history and Actor activity do. The page does say that job history isn't available for the scoped view. Coverage, Results, Redaction and Audit cleanup pass no `scoped` either. The `read_only_support_view` Exports story matches the mounted page, so it shows no chip.

- Timeline's "Last 24 hours (default)" line cannot be reached
  status: open
  **What:** the mounted page always passes a from/to window, so the library line for no window never shows (276 D-08).

- Coverage fix rows and held disclosures can be pressed before a reply or the join
  status: open
  **What:** behaviour, not wording (276 D-08).

- The disabled-trigger finding message and `details.statements`
  status: open
  **What:** command line and public contract; the Coverage page prints neither (276 D-08).

- Partition drift and hand-edited capture functions
  status: open
  **What:** partition drift is judged against its own config entry, and a hand-edited capture function is a verdict design question (276 D-08).

- Invalid actor and transaction-not-found are not page states
  status: open
  **What:** both use `error_state` under a page header rather than `tl-page-state`; the next action is the same (276 D-08).

- Scoped actor rows read "Changes unavailable"
  status: open
  **What:** deliberate and tested; listed so it is not mistaken for a defect (276 D-08).

- Seven route evidence unit tests are run by no script, and small leftovers
  status: open
  **What:** toast, filter-chip and `signal` style leftovers, and a LiveView 1.0 lane (276 D-08).

- A copy message raised before the page has joined disappears at once
  status: open
  **What:** behaviour, found in 276-04. The value is copied, but the first patch after the join removes the "Copied to clipboard" toast. A browser test raced this and now waits for the join. The toast script is unchanged from `origin/main`.

- Redaction screen stories read "Coverage not inspected" in the header
  status: open
  **What:** seen in 276-04 captures. The story draws the app header with no coverage result. It was not compared with the mounted page.

- Two unused-variable warnings print when the root tests compile
  status: open
  **What:** `copy_contract_test.exs` (`before_table`, `table_and_after`) and `retention_history_live_test.exs` (`run`). Both lines predate Phase 276.

- A scoped reader who reaches Exports from Timeline has no screen story
  status: open
  **What:** the Timeline handoff card offers **Use scoped download** instead of the queue button (`ExportStatusLive.timeline_context/1`). No story draws it (276 verification W6).

- The 10,000-row message does not mention the queued export
  status: open
  **What:** "CSV, JSON and NDJSON downloads stop at 10,000 rows. Narrow the filters to include everything." is true, but a queued export is not capped (`timeline_live/filters.ex`) (276 verification W3).

- Some cleanup failures are drawn only by an area story
  status: open
  **What:** invalid retention settings, cleanup off, an interrupted cleanup and "Showing the latest 40 cleanups." are states of `sections/cleanup_history`. The Audit cleanup row does not point to them with `{:area, ...}` (276 verification W4).

- The screen state checker matches words, not meaning
  status: open
  **What:** it asks that `from` exists in a `Threadline.*` module, that the proof file (not the test) calls `live(`, and that each word is part of a literal the test asserts (276 verification W2).

- The screen state table cannot find a situation nobody listed
  status: open
  **What:** the count per screen in `StorybookCoverageManifest.screen_state_counts/0` stops a state being dropped without an edit there. A branch a LiveView gains later is noticed only if someone adds it (276 verification W1).

- Other refusals after confirming a cleanup share one story
  status: open
  **What:** "couldn’t be queued", "isn’t running right now", "couldn’t start" and "You don’t have permission to start this cleanup" are not drawn. Each means nothing started, as the drawn request-not-recorded story does; the permission one also says to contact an administrator (`prune_now` in `retention_history_live.ex`).

- The open confirmation disables its button with no reason
  status: open
  **Assigned:** Phase 277 (FLOW-03).
  **What:** if another cleanup is queued while the dialog is open, **Permanently delete** is disabled and the sentence that says why is behind the dialog.

- A saved Audit coverage result without coverage permission has no screen story
  status: open
  **What:** the page then offers no **Check coverage** link. Mounted tests hold both cases.

- The date and time input overflows its story preview at 320px
  status: open
  **What:** in `components/forms/input_control`, `.tl-datetime` ends 12px past the preview's edge at a 320px screen, in light and dark, on the phone profile. No existing check fails on it: the document and the preview box both fit, and only content inside the preview overflows. Seen when the phone render check was first pointed at 320px with its stricter inside-preview probe.

- Nine browser support contract tests fail and no workflow runs them
  status: open
  **What:** 7 of 21 in `e2e/support/operator-route-evidence.test.ts` and 2 of 24 in `e2e/support/operator-investigation-pair.test.ts` fail. The same nine fail at 0af3e9ed5, before the gap-closing work. `npm run test:unit` runs three other files only.

