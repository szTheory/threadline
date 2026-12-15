# Phase 260 Plan 08 Overlay Browser Attempt 3

- Command: `mix verify.example_browser --project=desktop-chromium operator-storybook.spec.ts --grep 'Phase260 focused component.*(components/overlays/toast|components/overlays/reconnect_banner)' --retries=0`
- Environment: capture ID `p260-08-overlays-r3`; partition `1971`; DB client endpoint `127.0.0.1:5433`; app port `4231`; source revision `37115124`.
- Result: 41 browser support tests passed; Reconnect Banner passed; Toast failed at the first 320px layout assertion.
- Failure: the Threadline preview wrapper had zero width because all its content is fixed-positioned. The Toast measured 34px wide and sat at x=110–144 while its wrapper was at x=160 with zero width. The percentage max-width cap therefore had no available width to use.
- Reconnect Banner's responsive capture completed. Toast's partial serving identity, screenshot, trace, and error context are preserved beside this receipt; its incomplete serving identity was moved out of `artifacts/after`.
- Resolution: the story-only Threadline preview wrapper now takes the full available Storybook column width, with the Toast max-width clamp inside that boundary. Production component and CSS remain unchanged. The source and route contracts passed after the change: 39 tests, 0 failures on partition `1972` (dedicated DB prepared first).
- Warnings: existing Plug advisory and npm/Node tooling warnings appeared; they did not cause this failure and are outside this task's scope.
