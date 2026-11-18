# Phase 260 Plan 08 Overlay Browser Attempt 2

- Command: `mix verify.example_browser --project=desktop-chromium operator-storybook.spec.ts --grep 'Phase260 focused component.*(components/overlays/toast|components/overlays/reconnect_banner)' --retries=0`
- Environment: capture ID `p260-08-overlays-r2`; partition `1968`; DB client endpoint `127.0.0.1:5433`; app port `4231`; source revision `20afbd22d87ebd0f790fc4222e6b1cc0ac2bb2ad`.
- Result: 41 browser support tests passed; Reconnect Banner passed; Toast failed at the first 320px viewport assertion.
- Failure: the Toast fixed-position bounds were outside its transformed story preview. Its left edge was `85.953125px`, while the preview left edge was `160px`; the required containment assertion failed. Later widths and the Toast close-control check did not run.
- Reconnect Banner's full responsive capture completed. Toast's partial serving identity, screenshot, trace, and error context were moved out of `artifacts/after` and preserved beside this receipt.
- No production component or CSS was changed. The failure identifies a real Storybook preview layout issue: the Toast was wider than the 160px variation column, crossing its left edge at the 320px viewport. The story's fixed preview had not capped its width to the available column.
- Resolution: the story now caps its static Toast max width to the preview column while retaining the production viewport-based rule. The browser failure message now includes measured bounds. The source and route contracts passed after the change: 39 tests, 0 failures on partition `1970` (dedicated DB prepared first).
- Warnings: existing Plug advisory and npm/Node tooling warnings appeared; they did not cause this failure and are outside this task's scope.
