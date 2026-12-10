# Phase 260 Plan 08 Overlay Browser Attempt 6

- Command: `mix verify.example_browser --project=desktop-chromium operator-storybook.spec.ts --grep 'Phase260 focused component.*(components/overlays/toast|components/overlays/reconnect_banner)' --retries=0`
- Environment: capture ID `p260-08-overlays-r6`; partition `1977`; DB client endpoint `127.0.0.1:5433`; app port `4231`; source revision `c088e016`.
- Result: 41 browser support tests passed; Reconnect Banner passed; Toast failed at the first 320px vertical containment assertion.
- Geometry: the settled Toast bounds are x=32–288 and y=3349.625–3596; the preview is x=16–304 and y=3356–3612. The Toast's computed transform is identity, and its height is 246.375px; a 256px preview leaves only 240px above the bottom inset, so the Toast starts 6.375px above the preview.
- Correction to Attempt 5's initial diagnosis: the measured offset is not an unfinished entrance animation. Attempt 6 confirmed it persists after the computed transform settles. The animation-aware check remains useful for measuring stable geometry; the preview needs more height.
- Reconnect Banner's responsive capture completed. Toast's partial serving identity, screenshot, trace, and error context are preserved beside this receipt; its incomplete identity was moved out of `artifacts/after`.
- Resolution: the Toast story preview now reserves a 20rem height for the full component plus its bottom inset. Production component and CSS remain unchanged. The source and route contracts passed after the change: 39 tests, 0 failures on partition `1979` (dedicated DB prepared first).
- Warnings: existing Plug advisory and npm/Node tooling warnings appeared; they did not cause this failure and are outside this task's scope.
