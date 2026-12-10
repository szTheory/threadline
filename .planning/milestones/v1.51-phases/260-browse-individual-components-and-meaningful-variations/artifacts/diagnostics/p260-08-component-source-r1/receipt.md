# Phase 260 Plan 08 Source Contract Attempt 1

- Command: `mix ecto.create --quiet -r ThreadlinePhoenix.Repo && mix ecto.migrate --quiet -r ThreadlinePhoenix.Repo && mix test test/threadline_phoenix_web/storybook_stories_test.exs test/threadline_phoenix_web/storybook_route_test.exs`
- Environment: `MIX_ENV=test`, `MIX_TEST_PARTITION=1958`, `THREADLINE_PHASE260_PARTITION=1958`, DB endpoint `127.0.0.1:5433`
- Result: failed; 39 tests, 2 assertions failed.
- Findings: the new state guide legitimately names `UI.Data.data_state/1` in native Storybook documentation, so the negative assertion was too broad; the Toast template broke the source contract's single-line shared preview marker when its inline containment style wrapped the tag.
- Correction: narrow the guide assertion to reject product component markup, and keep the shared preview marker intact while adding the story-scoped containment style.
- No browser invocation occurred in this attempt.
