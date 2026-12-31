## Deferred Items

- The Redaction drift hint offers a command the Coverage row can hold back
  status: open
  **What:** `Threadline.Policy.RedactionPresenter` says "Rerun `mix threadline.gen.triggers` and apply the migration." when configured rules differ from the deployed trigger SQL, without asking the holds. Where config no longer lists a hidden column, the Coverage row for that table withholds the command because it would store the value unmasked. Read from the source during 273-02; not reproduced in a test.
  **Why not fixed in 273-02:** it is a policy inspection hint, not a health finding message, and the plan covers `lib/threadline/health` and the two coverage tasks.

- A switched-off finding's `details.statements` turns its trigger on even beside another
  status: open
  **What:** on a table with several Threadline triggers the `:capture_trigger_disabled` message now says what the duplicate finding says, but `details.statements` still holds only the `ENABLE`. A tool that runs just that records every write twice until the duplicate finding is followed.
  **Why not fixed in 273-03:** `details.statements` is documented in `guides/domain-reference.md` and the Coverage page builds its blocks from it, deciding which to leave off. Changing it changes a public contract.

- A switched-off extra trigger's message says writes are not captured when another records them
  status: open
  **What:** the `:capture_trigger_disabled` message ends its first sentence with the writes not being captured even where Threadline's own trigger is on. The wording predates 273-03.
  **Why not fixed in 273-03:** wording only, and the plan is about what the fix does when followed.
