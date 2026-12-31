## Deferred Items

- `operator-route-evidence.test.ts` fails 7 of 21 tests
  status: open
  **What:** `examples/threadline_phoenix/e2e/support/operator-route-evidence.test.ts` fails the same seven tests at commit `e575ad382` (before 274-01) and after it. `npm run test:unit` does not include the file, so no gate reports them.
  **Found during:** 274-01
- One guide-page case in the Storybook browser spec appears never to run
  status: open
  **What:** in `operator-storybook.spec.ts`, `components/guides/actions_display_page` is in `reportedStorySourceIds` but not in `representativeStories`, so its reported-story link count was stale before 274-01 without failing. The count is now current; the case is still not reached.
  **Found during:** 274-01
