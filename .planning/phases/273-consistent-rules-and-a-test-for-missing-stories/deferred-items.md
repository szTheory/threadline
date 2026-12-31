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
  status: open
  **What:** on both projects the Row history drawer never opens after Timeline → transaction → Row history (line 1341). It fails the same way with the library as it was before 273-05 (`d2cfef5c2`). With 271-04's `transaction_live.ex` change (`9a7c1be46`) reverted, the drawer opens and the test fails later (line 1348): Close leaves it covering the page. CI runs this spec, so this branch is expected to fail there until it is fixed.
  **Why not fixed in 273-05:** not caused by a wording change, and the cause is not diagnosed.

- The redaction hint shows migration lines inline
  status: open
  **What:** where the command needs extra lines (removing a second trigger, keeping replica capture), the SQL is part of the hint sentence on `/audit/policy/redaction` and in the `mix threadline.policy.show` table, as it already is in finding messages.
  **Why not fixed in 273-04:** a formatted block is a UI change that needs its own review.
