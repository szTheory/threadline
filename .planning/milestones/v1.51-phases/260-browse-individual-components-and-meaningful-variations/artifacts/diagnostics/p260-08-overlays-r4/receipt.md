# Phase 260 Plan 08 Overlay Browser Attempt 4

- Command: `mix verify.example_browser --project=desktop-chromium operator-storybook.spec.ts --grep 'Phase260 focused component.*(components/overlays/toast|components/overlays/reconnect_banner)' --retries=0`
- Environment: capture ID `p260-08-overlays-r4`; partition `1973`; DB client endpoint `127.0.0.1:5433`; app port `4231`; source revision `860498e3`.
- Result: 41 browser support tests passed; Reconnect Banner passed; Toast failed at the first 320px layout assertion.
- Failure: setting `width: 100%` did not resolve the preview's shrink-to-fit context. The `.tl-storybook-preview` wrapper remained zero-width, so the Toast remained only 34px wide. The failed screenshot, trace, error context, and partial identity are preserved beside this receipt; the incomplete identity was moved out of `artifacts/after`.
- Resolution: the Toast story now gives its centered Threadline preview an explicit viewport-aware width (`min(360px, 100vw - spacing)`) and keeps the fixed Toast max-width capped to that preview. Production CSS stays unchanged. The source and route contracts passed after the change: 39 tests, 0 failures on partition `1975` (dedicated DB prepared first).
- Warnings: existing Plug advisory and npm/Node tooling warnings appeared; they did not cause this failure and are outside this task's scope.
