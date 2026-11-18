# Phase 260 Plan 08 Overlay Browser Attempt 5

- Command: `mix verify.example_browser --project=desktop-chromium operator-storybook.spec.ts --grep 'Phase260 focused component.*(components/overlays/toast|components/overlays/reconnect_banner)' --retries=0`
- Environment: capture ID `p260-08-overlays-r5`; partition `1976`; DB client endpoint `127.0.0.1:5433`; app port `4231`; source revision `ee047c17`.
- Result: 41 browser support tests passed; Reconnect Banner passed; Toast failed the first 320px geometry check.
- Geometry: the Storybook wrapper now measures 288px wide at x=16–304; the Toast measures 256px wide and stays within those horizontal bounds. Its top was 6.375px above the wrapper while the production 180ms entrance transition was still running. The test then failed its vertical containment assertion.
- Reconnect Banner's responsive capture completed. Toast's partial serving identity, screenshot, trace, and error context are preserved beside this receipt; its incomplete identity was moved out of `artifacts/after`.
- Resolution: wait for the production entrance transform to settle before measuring the Toast's resting bounds; no product CSS change is indicated.
- Warnings: existing Plug advisory and npm/Node tooling warnings appeared; they did not cause this failure and are outside this task's scope.
