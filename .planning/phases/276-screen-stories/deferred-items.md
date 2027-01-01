## Deferred Items

- Redaction hints print backticks around `mix threadline.gen.triggers`
  status: open
  **What:** the hint string is shared with `mix threadline.policy.show`, and the page shows the backticks as written (276 D-08).

- Timeline says "Large export — will stream in chunks."
  status: open
  **What:** jargon between 5,001 and 10,000 matches; it makes no wrong claim (276 D-08).

- Cleanup history wraps mid-word, and the Search tools column shifts at desktop width
  status: open
  **What:** layout only (276 D-08).

- The deletion estimate button still says "Generating preview…" while it works
  status: open
  **What:** `phx-disable-with` in `retention_history_live/components.ex`; the screen otherwise says "estimate". Not in the 276-UI-SPEC copy table, so it was left as it is.

- The modal component story still says "Prune retention window permanently?"
  status: open
  **What:** sample copy in `storybook/components/overlays/modal.story.exs`, with browser and story tests that quote it. No Admin screen says this.

- A support-scoped reader can be told that a record has no changes when some are only outside their scope
  status: open
  **What:** Row history reads history through `scope_query_fn`, so an empty scoped read shows "No changes are recorded for this record." (the 276-UI-SPEC words). Seen by reading `row_history_component.ex`, not tested. The earlier message was also unqualified.
