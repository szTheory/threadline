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
