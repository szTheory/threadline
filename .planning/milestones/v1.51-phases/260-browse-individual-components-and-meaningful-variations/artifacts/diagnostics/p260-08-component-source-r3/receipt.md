# Phase 260 Plan 08 Source Contract Attempt 3

- Command: the plan's Storybook story and route ExUnit files.
- Environment: `MIX_ENV=test`, `MIX_TEST_PARTITION=1961`, `THREADLINE_PHASE260_PARTITION=1961`, DB endpoint `127.0.0.1:5433`
- Result: failed; 39 tests, 1 assertion failed.
- Finding: the state guide was in the broader reported-story source receipt, but not yet in the Phase260 focused capture source list used by the new guide test.
- Correction: add the guide source to `phase260SourcePaths` so its serving identity binds the page proof to the committed guide.
- No browser invocation occurred in this attempt.
