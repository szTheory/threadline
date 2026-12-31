# Phase 272 deferred items

## Deferred Items

- Exports queue focus test failed on the phase base
  status: resolved
  **What:** `operator-accessibility.spec.ts` "keeps Exports queue and download states named and keyboard reachable" failed `toBeFocused` on 086728600 and on this branch. Fixed by waiting for the page to connect; 3 of 3 passes.

- Row-history mobile drawer test failed on the phase base
  status: resolved
  **What:** `operator-find-mobile.spec.ts` "row-history mobile opens from a Transaction row with formatted values" found no drawer on 086728600 and on this branch. Fixed by waiting for the page to connect before clicking; 3 of 3 passes.

- Timeline route handoff test failed on the phase base too
  status: resolved
  **What:** `operator-timeline-investigation-flow.spec.ts` "restores URL-backed filters and proves Timeline route handoffs" failed on 086728600 and on this branch at the same line: it filled and applied filters before LiveView joined. Fixed by waiting for the connection (6db8e7279); the whole spec file then passed, 17 of 17. The later "record lookup closes while being filled" failure is the product defect below.

- A coverage poll closes open disclosures on operator pages
  status: open
  **What:** Confirmed in the browser on this branch (2026-12-30). Every 30 s the coverage poll patches the page and removes `open` from native `details` elements the server renders closed. Proven for Timeline "Look up a record" and "More filters" (opened 18:11:13, the only frame after that was the poll's header diff at 18:11:42, both closed) and for the phone "Audit navigation" menu on `/audit/exports` (open, then closed within 40 s). An operator filling the record lookup loses the panel.
  **Scope:** Not from phase 272: the disclosures and the poll hook are the same as on origin/main (not re-run there). Coverage fixes are not affected (server-held, proven in the browser spec). Redaction rows and full-value disclosures use the same markup but were not probed.
  **Why not fixed here:** `Phoenix.LiveView.JS.ignore_attributes(["open"])` needs LiveView 1.1 and the library allows 1.0 (272 D-07). On "More filters" it would also stop the server opening the panel after a patch to a URL with those filters. So it needs one decision across views: hold the state in the LiveView, as Coverage does, or use `ignore_attributes` when the host has 1.1.
  **Test effect:** Under heavy load, specs that keep one of these open past 30 s can fail (`operator-zoom-proof`, the Timeline spec, the nav-menu steps in `operator-accessibility`).

- Command-line finding messages offer a bare command where the page holds it
  status: open
  **What:** 272-VERIFICATION.md W-a to W-e. For key, legacy and shared-function findings the Mix messages can drop flag-set before-values, store a previously hidden value in clear (7 of the reproduced cases), or print a command whose migration a guard refuses. Older than this phase. Take W-a first: make the messages hold where the page holds.

- Two guides still gave the removed regenerate step
  status: resolved
  **What:** 272-VERIFICATION.md W-f. `guides/domain-reference.md` and `guides/upgrading-to-0.11.md` now end the duplicate fix at the message's statements. Lands with the next PR.
