## Deferred Items

- An invalid Results link is headed "No results yet"
  status: open
  **What:** `EvidenceLive` drops the request when a link is invalid, so `no_match_title/1` falls back to "No results yet" above "This link doesn’t point to a saved result." The heading says there are no results, which the page does not know. The Results page story shows what renders (D-05); library copy was not changed here.
  **Found during:** 275-01
