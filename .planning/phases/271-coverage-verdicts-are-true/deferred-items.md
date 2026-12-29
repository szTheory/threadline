## Deferred Items

- Unused test helper `byte_index/2` warns at compile time
  status: open
  **What:** `test/threadline/operator_surface/live/evidence_live_test.exs` defines it and nothing calls it. It was there before 271-03.

- Env-gated browser test expects the old unavailable-Coverage copy
  status: open
  **What:** `Phase251 Coverage availability boundaries` in `operator-route-states.spec.ts` expects the heading "Coverage unavailable" and "This is not a permissions issue." for a user without permission. The page says "Coverage isn’t turned on" since #113. It runs only with `THREADLINE_PHASE258_ENABLE_COVERAGE_AVAILABILITY=1`, which CI does not set. Its assertions before that point pass after 271.

- Results still has the old coverage words for host-recorded statuses
  status: open
  **What:** `Presentation.status_label/1` maps `uncovered` to "Needs capture" and `covered` to "Captured". Results renders it for a saved result whose host recorded one of those statuses. Coverage, the header and Timeline no longer use it.

- Example app's vendored LiveView client is behind the server
  status: open
  **What:** `examples/threadline_phoenix/priv/static/assets/phoenix_live_view.esm.js` is 1.1.33 and the server is 1.1.36 since #126. The browser console warns on every page.

- Two `as_of` tests can fail when the database clock drifts
  status: open
  **What:** `row_key_composite_test.exs` reads `as_of` at the host's `DateTime.utc_now()` right after the database wrote the row. Both failed once against the Docker database and passed 6 of 6 afterwards.

- Storybook clipboard toast test is intermittent on mobile
  status: open
  **What:** `drawer preview keeps clipboard feedback compact at the bottom right` in `operator-storybook.spec.ts` measured a 149px inset instead of under 32 in 1 of 16 repeats and once in the full local lane. It opens a Storybook preview and uses nothing 271 changed.
