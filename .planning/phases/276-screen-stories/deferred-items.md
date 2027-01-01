## Deferred Items

- Redaction hints print backticks around `mix threadline.gen.triggers`
  status: open
  **What:** the hint string is shared with `mix threadline.policy.show`, and the page shows the backticks as written (276 D-08).

- Timeline says "Large export — will stream in chunks."
  status: open
  **What:** jargon between 5,001 and 10,000 matches; it makes no wrong claim (276 D-08).

- Cleanup history wraps mid-word, and the Search tools column shifts at desktop width
  status: open
  **What:** layout only (276 D-08). With a long account ID in Started by, the desktop table also breaks the count 2147483647 across two lines (Audit cleanup, Long IDs and large counts story).

- The deletion estimate button still says "Generating preview…" while it works
  status: open
  **What:** `phx-disable-with` in `retention_history_live/components.ex`; the screen otherwise says "estimate". Not in the 276-UI-SPEC copy table, so it was left as it is.

- The modal component story still says "Prune retention window permanently?"
  status: open
  **What:** sample copy in `storybook/components/overlays/modal.story.exs`, with browser and story tests that quote it. No Admin screen says this.

- A support-scoped reader can be told that a record has no changes when some are only outside their scope
  status: resolved
  **What:** fixed at the start of 276-02. A scoped read that finds nothing, or nothing up to the selected time, now says what is available in the reader's scope, in the same words whether or not hidden rows exist.

- Other screens can still claim absence to a scoped reader
  status: open
  **Assigned:** Phase 277 (FLOW-03), all three screens: Actor activity, Transaction and first-run Timeline.
  **What:** Actor activity says "No actor activity recorded" when a scope hides every transaction of that actor. Transaction says "No row-level changes captured" and points to audit readiness when a scope hides every change. A scoped first-run Timeline says no changes were captured. Row history was fixed in 276-02; these three were left as they are.

- Actor activity's pager counts "matching changes"
  status: open
  **What:** the rows are transactions; `UI.Page.pager` with no match count says "Showing N matching changes" on every surface.

- Row history's key error is written for developers
  status: open
  **What:** a record of a two-part-key table shows the `ArgumentError` text, which names a schema module and asks to "pass a map or keyword list".

- Row history cuts a long record ID in its title with no ellipsis
  status: open
  **What:** `Presentation.short_id/2` in `RowHistoryLive`.

- Four source locators in the operator journey inventory no longer match their files
  status: open
  **What:** `source-timeline-record-lookup-mount`, `source-route-transaction-11`, `source-drawer-3` and `carry-adm06-requirement`; stale before Phase 276 started.

- A long table name runs into the Actor activity card padding on a phone
  status: open
  **What:** layout only; seen in the long actor ID story with `customer_support_ticket_reply_translations`. Nothing is cut and the page does not scroll sideways.

- The per-screen browser assertions for Exports and Audit cleanup never run
  status: open
  **What:** in `operator-storybook.spec.ts` the `screens/exports/*` and `screens/retention/*` cases sit inside the `routeKey.startsWith("groups/")` branch. The generic catalog and phone checks do run for every screen story.
