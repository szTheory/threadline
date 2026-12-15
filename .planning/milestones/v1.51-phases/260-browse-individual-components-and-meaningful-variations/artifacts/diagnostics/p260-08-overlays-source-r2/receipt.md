# Phase 260 Plan 08 Overlay Source Contract Attempt 2

- Command: `(cd examples/threadline_phoenix && mix test test/threadline_phoenix_web/storybook_stories_test.exs test/threadline_phoenix_web/storybook_route_test.exs)`
- Environment: partition `1978`; dedicated DB `threadline_phoenix_test1978` was created and migrated through `127.0.0.1:5433` before the test.
- Result: 39 tests ran; 1 failed because the source contract still required an earlier prose phrase (`story-only cap leaves...`) after the story docs were updated to say `story-only bounds leave...`.
- This is a stale wording assertion, not a renderer issue. The contract will assert the explicit width/height bounds and stop matching explanatory prose.
- Resolution: the contract now checks the stable production viewport rationale. Source and route contracts passed with 39 tests, 0 failures on fresh partition `1979`.
