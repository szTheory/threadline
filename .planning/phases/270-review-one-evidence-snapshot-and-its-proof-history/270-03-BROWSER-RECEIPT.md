# Phase 270 Plan 03 Browser Receipt

## Invocation

One direct Playwright invocation ran the selected test with `--project=desktop-chromium` and `--retries=0`. It used `THREADLINE_E2E_EVIDENCE=1`, `E2E_BASE_URL=http://127.0.0.1:4100`, and a task-local output directory outside the repository to preserve the pre-existing default test-results file. The command below elides only that machine-local output path; the exact command is retained with the raw temporary evidence.

```text
THREADLINE_E2E_EVIDENCE=1 E2E_BASE_URL=http://127.0.0.1:4100 ./node_modules/.bin/playwright test tests/operator-route-states.spec.ts --grep "Evidence review stays keyboard-operable at 320 CSS pixels in both themes" --project=desktop-chromium --retries=0 --output=<task-local-output-directory>
```

## Result

- Exit status: `1`.
- Playwright discovered one test and started one worker.
- The target was reported at `0ms`; `browserType.launch` failed before the test body or page setup ran.
- Chromium reported a macOS Mach rendezvous `bootstrap_check_in` permission error (`1100`) and exited with `SIGTRAP`.
- The failure is a browser-launch environment error, not a failing route, focus, theme, or responsive assertion. No behavior in the test was observed.
- The approved one-invocation allowance is consumed. No retry was run.

The unmodified runner stdout and its generated error-context artifact are retained outside the repository in task-local temporary evidence. They include local machine paths and are therefore not copied into tracked planning files.
