## Deferred Items

- Unused test helper `byte_index/2` warns at compile time
  status: open
  **What:** `test/threadline/operator_surface/live/evidence_live_test.exs` defines it and nothing calls it. It was there before 271-03.
