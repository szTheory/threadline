# Phase 270 Plan 03 Browser Receipt

## Invocation history

The original planned invocation selected the Evidence-only keyboard/theme/320px owner with `--project=desktop-chromium` and `--retries=0`, but Chromium failed before test setup because the restricted process sandbox denied Mach service registration. Exit status: `1`.

After the maintainer authorized a separate attempt outside the process sandbox, Chromium launched. That test stopped in `login(page)` with `Invalid email or password` because the development database had no configured demo admin. It did not visit Evidence. Exit status: `1`.

After authorization for a minimal login fixture and one browser run, a read-only preflight found the selected Evidence snapshot was also absent. The maintainer authorized one synthetic snapshot before the run. The fixture write and final browser invocation are recorded below.

## Authorized local fixture

One atomic transaction used the application account and Evidence APIs to create a confirmed demo admin account and one synthetic append-only `retention_run` snapshot matching the existing Offboarded Co Storybook fixture. The record uses the exact manifest reference, completed summary status, and the same summary-only deleted-change count. No retention purge or full demo seed ran.

The successful browser login created the normal default-workspace membership, agent, and session. Post-run read-only counts confirmed one admin account, one session, one membership, one agent, and one matching Evidence record. These local development records remain as authorized. No database reset, migration, purge, or cleanup-table query occurred.

## Successful browser invocation

```text
THREADLINE_E2E_EVIDENCE=1 E2E_BASE_URL=http://127.0.0.1:4100 ./node_modules/.bin/playwright test tests/operator-route-states.spec.ts --grep "Evidence review stays keyboard-operable at 320 CSS pixels in both themes" --project=desktop-chromium --retries=0 --output=<task-local-output-directory>
```

- Exit status: `0`.
- Playwright discovered and ran exactly one test with one worker and zero retries; it passed in 2.3 seconds.
- Both dark and light themes passed at 320 CSS pixels.
- Keyboard activation and visible focus passed for proof-history and return-to-latest links.
- The selected `retention_run` subject and exact reference survived both route changes.
- The no-match long-reference disclosure remained readable without horizontal overflow.
- The browser used the cached local Chromium binary. No browser was downloaded.

## Environment and cleanup

- The app preview was ready at `http://127.0.0.1:4100/dev/storybook`, bound only to loopback and connected to the existing `threadline_phoenix_dev` database through host port `5433`.
- The Playwright runner and browser exited. The approved PhoenixStorybook preview remains running for design review.
- Task-created E2E `node_modules` and npm cache were removed. Package manifests are unchanged. The run log, exit receipt, fixture script, and sanitized setup receipt remain in task-local temporary evidence outside the repository.
- The earlier startup log retains the known export-cleanup update; the cleanup table was not queried.

Across the original plan window and its separately authorized continuations, each direct invocation used zero retries. The final authorized run passed; no additional test invocation was made.
