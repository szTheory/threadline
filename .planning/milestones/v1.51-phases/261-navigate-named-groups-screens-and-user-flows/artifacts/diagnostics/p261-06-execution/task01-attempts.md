# Plan 261-06 Task 1 invocation record

- `mix -C examples/threadline_phoenix ecto.create` failed with exit 1 before any database action. Mix 1.17.3 does not accept `-C`; subsequent commands run after an explicit `cd`.
- On partition `261024701`, explicit `DB_HOST=127.0.0.1`, `DB_PORT=5433`, `MIX_ENV=test`, and `MIX_TEST_PARTITION=261024701` created and migrated the isolated example test database successfully. The terminal test invocation ran the two requested owners and exited 2: 43 tests, 1 failure.
- The sole failure was the new Empty page documentation assertion: its expected phrase crossed a line break in the authored doc. The test now normalizes whitespace before comparing all documentation markers.
- The run's `tee` path was incorrectly relative to the example directory (`../.planning/...`), so the log and exit files could not be created. The live managed session returned the create/migrate/test result; future invocations use the corrected worktree-relative path `../../.planning/...` and separate log/exit files.
- The affected-only retest reran the exact Export assertion on fresh partition `261024702`; its database create/migrate succeeded and the selected one test passed (38 other tests in that file were excluded). This run's logs and exit receipts are saved under this directory.
- Playwright collection before DB setup selected exactly the Ordinary, Empty, and Loading page cases. Scoped format and diff checks passed after formatting; the route-evidence owner passed 17 tests.

- The initial scoped `mix format --check-formatted` invocation failed because the Task01 ExUnit owner needed formatting. Running scoped `mix format`, then the scoped format and diff checks, passed.
