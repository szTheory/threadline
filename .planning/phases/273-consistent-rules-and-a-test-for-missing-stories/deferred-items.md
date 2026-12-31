## Deferred Items

- The Redaction drift hint offers a command the Coverage row can hold back
  status: resolved
  **What:** `Threadline.Policy.RedactionPresenter` said "Rerun `mix threadline.gen.triggers` and apply the migration." without asking the holds.
  **Resolved in 273-04:** reproduced (22 of 174 hints over the 533 matrix setups stored a hidden value) and routed through the shared Coverage decision (`5d439b56b`).

- A switched-off finding's `details.statements` turns its trigger on even beside another
  status: open
  **What:** on a table with several Threadline triggers the `:capture_trigger_disabled` message now says what the duplicate finding says, but `details.statements` still holds only the `ENABLE`. A tool that runs just that records every write twice until the duplicate finding is followed.
  **Why not fixed in 273-03:** `details.statements` is documented in `guides/domain-reference.md` and the Coverage page builds its blocks from it, deciding which to leave off. Changing it changes a public contract.

- A switched-off extra trigger's message says writes are not captured when another records them
  status: open
  **What:** the `:capture_trigger_disabled` message ends its first sentence with the writes not being captured even where Threadline's own trigger is on. The wording predates 273-03.
  **Why not fixed in 273-03:** wording only, and the plan is about what the fix does when followed.

- The redaction hint for a configured table that doesn't exist advises a rerun that fails
  status: open
  **What:** a `:trigger_capture` entry naming a missing table shows as drift with the plain rerun hint; the migration fails with "table ... does not exist". Nothing is stored or lost. 4 of the 174 swept hints.
  **Why not fixed in 273-04:** it needs its own wording for a stale config entry, and the failure is loud.

- Some hand edits to a capture function are still read as generator-written
  status: open
  **What:** `Threadline.Health.CaptureFunction` watches `v_row`, `v_data_after`, writes into them, and the values inserted into `audit_changes`. An edit to `v_changed_from` (before-values), to the before-values query, or to `NEW`/`OLD` fields is not seen.
  **Why not fixed in 273-04:** W-c names `=` and the inserted values. Closing the class needs the whole body compared with the generator's output, which is a design change.

- `Phase251 retained-context recovery` fails in `operator-earned-flows.spec.ts`
  status: resolved
  **What:** on both projects the Row history drawer never opened after Timeline → transaction → Row history. It failed the same way on this branch and on a copy of `origin/main`.
  **Cause:** a connect race in the test. It clicked Row history without waiting for the transaction view to join. LiveView takes over a patch link once the socket is open, but can only push the patch once the view has joined; a click in between reloads the current page. Probed at the click: socket connected, view `phx-loading`, join reply 12 ms later, then a second GET of the transaction page. Not a Row history defect: an operator would have to click inside the join, and the reloaded page works.
  **CI:** the spec runs there, and this test passed on both projects in the `main` push run for #129 (timing fell outside the join). It was never skipped or retried.
  **Fixed:** the test now waits for the transaction row and `phx-connected`, as the spec already does elsewhere. With every join reply held back 750 ms it passes with the wait and fails without it.
  **The 271-04 revert:** the old link also had a plain `href`, so the browser loaded the page as well and a Close click during that load did nothing. That change stays.

- Some timestamp assertions stop matching on 2027-01-01 UTC
  status: resolved
  **Resolved:** `7476971d3` ("test: keep date assertions true after the year rolls over") made the assertions named below hold in either year.
  **What:** `Presentation.human_time/2` adds the year to dates outside the current year, so `May 26, 2:30 PM UTC` becomes `May 26, 2026, 2:30 PM UTC`. Assertions on the short form that pass no `now:` will fail: `presentation_test.exs` (the `value_token` timestamps), `live/evidence_live_test.exs` (`May 26, 12:05 PM UTC`) and `operator-storybook.spec.ts` (the Transaction summary story's captured time). Found by searching for month-day-time literals; there may be others. It is on `origin/main` too.
  **Why not fixed here:** found while ruling out a date cause for the item above, and outside that fix.

- A filter chip style rule now matches nothing
  status: open
  **What:** `07a_find_primitives.css` styles `a.tl-filter-chip__remove[aria-disabled="true"]`. Only the static preview set that attribute, and 273-06 removed it.
  **Why not fixed in 273-06:** removing the rule also means regenerating the style fixture, and it does no harm.

- The redaction hint shows migration lines inline
  status: open
  **What:** where the command needs extra lines (removing a second trigger, keeping replica capture), the SQL is part of the hint sentence on `/audit/policy/redaction` and in the `mix threadline.policy.show` table, as it already is in finding messages.
  **Why not fixed in 273-04:** a formatted block is a UI change that needs its own review.

- The example app's vendored `phoenix.mjs` is behind its locked Phoenix
  status: open
  **What:** `priv/static/assets/phoenix.mjs` differs from `deps/phoenix/priv/static/phoenix.mjs` (1.8.19) by hundreds of lines. Unchanged since phase 140.
  **Why not fixed in 273-07:** D-18 names the LiveView client. Replacing the socket client changes browser behavior and wants its own run; `vendored_assets_test.exs` is where to hold it.

- Some export records still differ from what the library writes
  status: open
  **What:** the Storybook completed exports have no `expires_at`, though `mark_completed` always sets one. The demo's failed export carries a free sentence as `error_message`, though the library writes an inspected reason, a queueing sentence or "Abandoned".
  **Why not fixed in 273-07:** D-08 sets field rules for cleanups. A fixed expiry date on a fixture would read as expired once it passed.

- Some example-app browser tests fail without any change from this phase
  status: resolved
  **Resolved in 273-09:** all four fail on a copy of `origin/main` too. Three were test races: a click before the view joined (fixed in `a8e65d8d1`, 48 of 48 repeats pass). The export and retention journey was a product defect: the join patch closed a phone menu opened before it (fixed in `69a97b223`; the unchanged test then passed on both projects).
  **What:** measured on a copy of `8bdcc5a16` as well as after 273-07, four repeats on each browser project. `ticket_replies row history shows redacted capture`, `admin investigation and governance surfaces` and the mobile `captures accessibility-tree evidence` fail in some repeats, at similar rates before and after; the screens are clicked before LiveView connects. `keeps export and retention journeys readable across themes, widths, and a live reconnect` failed on both trees, both projects, at the theme button, so its cleanup steps do not run.
  **Why not fixed in 273-07:** none of the four is in this plan's files or caused by it. They matter to any run of the whole browser lane.

- A disclosure the server holds can still be closed if it is opened before the view joins
  status: open
  **What:** Look up a record, More filters and the Redaction rows report their open state by `phx-click`. A click made before the join is not sent, so the join patch closes the element again. The phone menu and full values do not have this window.
  **Why not fixed in 273-09:** D-16 chose server-held state for these three, and `JS.ignore_attributes` is not available on LiveView 1.0.

- The Redaction drift hint shows literal backticks on the page
  status: open
  **What:** `/audit/policy/redaction` prints the backticks around `mix threadline.gen.triggers`. It is on `origin/main` too.
  **Why not fixed in 273-09:** the hint is shared with `mix threadline.policy.show`, so splitting the command out is its own change.

- Exports opened from Results shows two cards that say the same thing
  status: open
  **What:** "Results filters ready" and "Results filters" sit one above the other, and the search field label touches the second card. Both cards are on `origin/main` too; this phase changed only their words. The checklist gate "every element serves the job" would reject the first one.
  **Why not fixed in 273-09:** tests assert both cards and Timeline uses the same pair, so it belongs with the screen review in Phase 276.

- A saved result with no reference is titled with its status, repeating the chip
  status: open
  **What:** on `/audit/evidence` a record reads "Completed" as a chip and again as its monospace title. The fallback is on `origin/main` too.
  **Why not fixed in 273-09:** choosing what titles such a record is a screen decision (Phase 276).

- The drawer clipboard Storybook test failed once on the mobile project
  status: open
  **What:** `drawer preview keeps clipboard feedback compact at the bottom right` read a 169px inset in one full Storybook run, then passed three of three alone on each project. It failed once again in a full gate (mobile) and passed on retry. It is the intermittent clipboard test 273-09's plan names as known.
  **Why not fixed in 273-09:** not reproduced.

- The cleanup confirmation focus test failed once under the full browser lane
  status: open
  **What:** `Retention confirmation focus and cancel preserve state` (desktop) found focus outside the dialog after a Tab, then passed on retry.
  **Why not fixed in 273-09:** not reproduced in 50 repeats on its own, so there is no cause to fix yet. This phase changes nothing on that screen but the shared header.


- The Coverage fix row can close if it is pressed twice before the reply
  status: open
  **What:** `toggle-fix` on `/audit/coverage` has the shape this plan fixed elsewhere: the server holds the open state and the summary sends the event, so LiveView drops a second press made before the reply. It is on `origin/main` too.
  **Why not fixed in 273-09:** this plan did not change that row. `DisclosureEvents` is the fix to reuse.

- Something done on a page before its view joins can be undone by the join
  status: open
  **What:** a copy made then loses its toast, and a toast closed then comes back. Both reproduce on `origin/main` with the join held. The window is the time between first paint and the join. A server patch within a toast's four seconds may remove it too; only the join was observed.
  **Why not fixed in 273-09:** this plan covers disclosures. The browser specs now wait for the join.

- A partition under a masked table reads Drift detected although its parent matches config
  status: open
  **What:** `/audit/policy/redaction` and `mix threadline.policy.show` compare each table with its own `:trigger_capture` entry. A partition records through the copy of its parent's trigger, so without an entry of its own it shows the parent's mask as drift. The hint now says it records through the parent. The status is as on `origin/main`.
  **Why not fixed in the 273 review fixes:** judging it against the parent's entry changes what counts as drift, in the page, the task and its counts.

- LiveView 1.0 is allowed and untested
  status: open
  **What:** `mix.exs` allows `~> 1.0`; every CI lane uses the lock (1.2.18). On 1.0.22 the library compiles with one HEEx warning (`ui/form.ex:226`) and the disclosure tests pass, but `timeline_live_test.exs` does not compile (`refute_patched/1`) and one Redaction test differs in how it parses `<template>`. The 1.0 browser client was not run.
  **Why not fixed in the 273 review fixes:** adding a lane or raising the floor is a release decision.
