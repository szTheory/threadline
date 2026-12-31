## Deferred Items

- The Redaction drift hint offers a command the Coverage row can hold back
  status: open
  **What:** `Threadline.Policy.RedactionPresenter` says "Rerun `mix threadline.gen.triggers` and apply the migration." when configured rules differ from the deployed trigger SQL, without asking the holds. Where config no longer lists a hidden column, the Coverage row for that table withholds the command because it would store the value unmasked. Read from the source during 273-02; not reproduced in a test.
  **Why not fixed in 273-02:** it is a policy inspection hint, not a health finding message, and the plan covers `lib/threadline/health` and the two coverage tasks.
