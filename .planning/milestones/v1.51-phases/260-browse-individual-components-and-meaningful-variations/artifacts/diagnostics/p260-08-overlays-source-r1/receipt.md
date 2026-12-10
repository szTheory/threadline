# Phase 260 Plan 08 Overlay Source Contract Attempt 1

- Command: `(cd examples/threadline_phoenix && mix test test/threadline_phoenix_web/storybook_stories_test.exs test/threadline_phoenix_web/storybook_route_test.exs)`
- Environment: partition `1974`; dedicated DB `threadline_phoenix_test1974` was created and migrated through `127.0.0.1:5433` before the test.
- Result: 39 tests ran; 1 failed because the source contract expected `<.threadline_preview theme="dark"` on one line, while the valid HEEx template had been reformatted across lines.
- This was a brittle test-source formatting assertion, not a PhoenixStorybook or renderer failure. The contract is being changed to assert the wrapper and theme independently of line layout.
- Resolution: the assertion now checks those source tokens independently, and the source and route contracts passed with 39 tests, 0 failures on fresh partition `1975`.
