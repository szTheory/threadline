# Phase 259 Deferred Items

| Item | Evidence | Status |
| --- | --- | --- |
| Example startup can log `Threadline.Export.CleanupTask` failures with PostgreSQL error `42P01` because `threadline.threadline_export_jobs` is not present at the time of the startup query. | Plan 04 focused story/route ExUnit and example `mix precommit` logs; both commands completed successfully. | Deferred for a separate investigation of cleanup-task startup ordering; no export runtime behavior was changed in this Storybook plan. |
