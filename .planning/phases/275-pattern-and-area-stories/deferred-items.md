## Deferred Items

- An invalid Results link is headed "No results yet"
  status: open
  **What:** `EvidenceLive` drops the request when a link is invalid, so `no_match_title/1` falls back to "No results yet" above "This link doesn’t point to a saved result." The heading says there are no results, which the page does not know. The Results page story shows what renders (D-05); library copy was not changed here.
  **Found during:** 275-01

- The mounted Exports page never shows "Loading export jobs…"
  status: open
  **What:** `ExportStatusLive.mount/3` reads the jobs before the first render, so `jobs_state` is never `:loading` when the page is drawn and `history_loading/1` is unreachable. The matrix lists export history loading as a real case, and the component ships, so the story still shows it and its source doc says the page does not today.
  **Found during:** 275-02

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
  status: open
  **What:** `ChangeDiff` returns no field changes for a DELETE, and `TransactionLive.change_list` prints its empty block for any change without fields: "A database transaction was found, but row-level changes were not captured. Check audit readiness for this table". The delete was captured, so the page sends the operator to look for a fault that is not there. Read from the code; not rendered or reproduced here.
  **Found during:** 275-04

- The toast stories show messages the product never raises
  status: open
  **What:** `UI.Overlay.toast` is drawn only by the clipboard templates and the dev stress page. "Export ready", "Export failed", "Timeline couldn’t refresh" and "Audit transaction ready" in the toast component and group stories are written for the stories, which D-05 rules out for messages. They predate this phase; the Toast notifications row points at them as they are. Either the stories keep to the clipboard messages, or the notification form is marked as unused by the product.
  **Found during:** 275-04
