## Deferred Items

- An invalid Results link is headed "No results yet"
  status: open
  **What:** `EvidenceLive` drops the request when a link is invalid, so `no_match_title/1` falls back to "No results yet" above "This link doesn’t point to a saved result." The heading says there are no results, which the page does not know. The Results page story shows what renders (D-05); library copy was not changed here.
  **Found during:** 275-01

- The mounted Exports page never shows "Loading export jobs…"
  status: resolved
  **What:** `ExportStatusLive.mount/3` reads the jobs before the first render, so `jobs_state` is never `:loading` when the page is drawn and `history_loading/1` is unreachable. The matrix lists export history loading as a real case, and the component ships, so the story still shows it and its source doc says the page does not today.
  **Found during:** 275-02
  **Resolved:** Gap closure removed the loading state from both export stories, and the Export history row says why it cannot happen. `history_loading/1` stays in the library, drawn by nothing.

- Start a cleanup and export errors use words operators do not otherwise see
  status: open
  **What:** A refused start says "Prune could not start because its audit record could not be saved." (and siblings say "prune" or "retention"), the estimate error says "Try the preview again", and the history error says "no identifiable actor". The stories show the library text as it is (D-05); library copy was not changed.
  **Found during:** 275-02

- Long values break mid-word in the cleanup history table at desktop width
  status: open
  **What:** At 1280px a ten-digit deletion count and a `user/ines.moreau` actor wrap partway through a value in the Rows deleted and Started by columns. Nothing overflows or is lost. Library table styles; the screen stories show the same.
  **Found during:** 275-02

- The cleanup history error talks about "saved results"
  status: open
  **What:** When cleanup history cannot be read, the page says "Refresh to check the saved results." under "Cleanup history could not be loaded". Saved results are a separate list on the same page with its own error, so the sentence names the wrong thing. Library copy (`RetentionHistoryLive.Components`); not changed here.
  **Found during:** 275-02

- Timeline warnings show literal backticks
  status: open
  **What:** The truncated-export warning reads "Use `mix threadline.export --max-rows N` for the full window." and the unknown-table notice reads "No audited table named `ticket_archive`", with the backticks on screen. The first also asks an operator to run a Mix command. Library copy (`TimelineLive`); the Timeline results story shows what renders (D-05, D-09).
  **Found during:** 275-03

- A failed saved-search delete moves the Search tools layout at desktop width
  status: open
  **What:** At 1280px the drawer body is a two-column grid, and the delete error alert takes a cell of its own, so Saved searches moves from the right column to the left. Nothing is lost or overlaps. Library styles; the Search tools story shows the same.
  **Found during:** 275-03

- The delete error stays in Search tools after the dialog is closed
  status: open
  **What:** `handle_event("close-delete-view", ...)` clears the pending search and keeps `@saved_search_error`, so after "Keep saved search" the drawer still says "Could not delete this saved search. Try again." The story draws that state; whether it should stay is a library decision.
  **Found during:** 275-03

- The Coverage verdict browser test fails since 275-01
  status: resolved
  **What:** `operator-storybook.spec.ts` "renders the representative Coverage readiness story" fails on desktop and phone. It expects one preview holding `.tl-coverage-verdict--tracked-ready` and finds two, because c9a1c6b38 (275-01) added a `warnings` variation to `coverage_verdict.story.exs` that is also tracked-ready. 275-01 and 275-02 ran filtered browser runs only. Not changed in 275-03, whose change does not touch that story. A fix would point the locator at the `tracked_ready` variation's preview and keep the count of one.
  **Found during:** 275-03
  **Resolved:** 275-04 (d8dabc008) pointed the locator at the `tracked_ready` example and kept the count of one.

- A deleted row reads as "No row-level changes captured" on the transaction page
  status: resolved
  **What:** `ChangeDiff` returns no field changes for a DELETE, and `TransactionLive.change_list` prints its empty block for any change without fields: "A database transaction was found, but row-level changes were not captured. Check audit readiness for this table". The delete was captured, so the page sends the operator to look for a fault that is not there. Read from the code; not rendered or reproduced here.
  **Found during:** 275-04
  **Resolved:** Fixed in ba22f36f9. A deletion says it was recorded, an update with no changed fields says no captured field changed, and Actor history no longer adds "0 changes" to an insert or a deletion.

- The toast stories show messages the product never raises
  status: resolved
  **What:** `UI.Overlay.toast` is drawn only by the clipboard templates and the dev stress page. "Export ready", "Export failed", "Timeline couldn’t refresh" and "Audit transaction ready" in the toast component and group stories are written for the stories, which D-05 rules out for messages. They predate this phase; the Toast notifications row points at them as they are. Either the stories keep to the clipboard messages, or the notification form is marked as unused by the product.
  **Found during:** 275-04
  **Resolved:** The toast component story keeps the two clipboard messages, and the Toast notifications group story is removed.

- Actor history has no failed-read state
  status: open
  **What:** `ActorLive.mount/3` has no rescue or failed-read state, so a failed read crashes the page instead of saying the history is unavailable. Row history, the transaction page and Timeline each have such a state. Read from the code; not reproduced. The Detail header row says no header is drawn then.
  **For:** Phase 276 (Screen Stories), which needs every Actor history situation an operator can meet.
  **Found during:** 275 verification

- Export details stories omit the Expires row
  status: open
  **What:** The mounted page draws "Expires" for every finished export. The ready, failed, file unavailable and long-value stories leave `expires_at` empty. A ready export must expire after the real clock, while the fixtures pin their times in May 2026, so a truthful pair means dating the whole export fixture from the current time or printing a far-future date.
  **Found during:** 275 verification

- Audit cleanup saved results name days the cleanup log does not show
  status: open
  **What:** The "Your app has saved results" state lists results recorded on May 19 and May 26 above a log with one cleanup on May 27. The cleanup review user flow asks the reader to match a result to a cleanup by its recorded time, which that state cannot do. Fixing it adds runs to the scene and changes its totals.
  **Found during:** 275 verification

- Timeline keeps a "Last 24 hours (default)" line it never draws
  status: open
  **What:** `active_filter_summary/1` prints it only for an empty filter map. The mounted Timeline redirects to a from/to address before it renders and always passes every filter key, so the words are unreachable. The stories now show the window the page opens with. Library code; not removed here.
  **Found during:** 275 gap closure

- Actor history writes "+ 1 tables"
  status: open
  **What:** `Presentation.actor_transaction_summary/1` does not use the singular for one further table. Predates this milestone.
  **Found during:** 275 gap closure

- Seven route evidence unit tests fail and nothing runs them
  status: open
  **What:** `e2e/support/operator-route-evidence.test.ts` is not in the `test:unit` script, and 7 of its tests fail the same way before and after the gap closure: a `timeline_live.ex` source locator no longer matches, and the export scene count it expects is out of date. Removing the export loading story moved that count from 15 to 14 against an expected 8.
  **Found during:** 275 gap closure
