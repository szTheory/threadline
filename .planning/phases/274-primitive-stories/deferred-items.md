## Deferred Items

- `operator-route-evidence.test.ts` fails 7 of 21 tests
  status: open
  **What:** `examples/threadline_phoenix/e2e/support/operator-route-evidence.test.ts` fails the same seven tests at commit `e575ad382` (before 274-01) and after it. `npm run test:unit` does not include the file, so no gate reports them.
  **Found during:** 274-01
- One guide-page case in the Storybook browser spec appears never to run
  status: open
  **What:** in `operator-storybook.spec.ts`, `components/guides/actions_display_page` is in `reportedStorySourceIds` but not in `representativeStories`, so its reported-story link count was stale before 274-01 without failing. The count is now current; the case is still not reached.
  **Found during:** 274-01
- The "Export access needed" message shows literal backticks and internal terms
  status: open
  **What:** the body from `Unsupported.export_denied_descriptor` prints backticks around `export_authorize_fn` and says "The export surface exists". The mounted Exports screen passes the same descriptor to the same view, so operators see it too. It is library copy and was not changed here.
  **Found during:** 274-02
- Page shell without a `base_path` keeps an empty navigation column on desktop
  status: open
  **What:** at 768px and wider `.tl-page` is placed in the second grid column even when no header is drawn, so the content sits right of an empty column. The shell story shows it. Screens assign a `base_path` before they render, so no screen is known to reach this state.
  **Found during:** 274-02
- `stat_tile` status `signal` has no style rule
  status: open
  **What:** `06a_layout_primitives.css` colors `danger`, `warning`, `success` and `info`, not `signal`, so a signal tile looks like a tile with no status. The story shows what renders (D-05) and no CSS was added. Either add a rule or drop `signal` from the declared values.
  **Found during:** 274-03
- Block references lower-case "ID" in their disclosure label
  status: open
  **What:** `UI.Display.ref/1` without `inline` down-cases its `copy_label` for the disclosure, so "Copy record ID" opens with "Show full record id". No mounted screen uses the block form today. Library code; not changed here.
  **Found during:** 274-03
- The row-history clipboard toast browser test fails now and then
  status: open
  **What:** `drawer preview keeps clipboard feedback compact at the bottom right` in `operator-storybook.spec.ts` failed once on desktop-chromium in the full run, and once in 15 repeats, both times with an inset of 131px against a limit of 32px. The same test passed on mobile-chromium. Neither the test, its story nor the library changed in the gap fix. The cause was not investigated.
  **Found during:** 274 gap fix
- No drawer preview shows the slide-in
  status: open
  **What:** the drawer previews insert `UI.Overlay.drawer/1` with `show={true}`, and LiveView's `JS.show` does nothing to an element that is already visible. The standard and immediate motions differ only when closing, and the story now says so.
  **Found during:** 274 gap fix
