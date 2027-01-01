---
phase: 276
slug: screen-stories
status: ready
created: 2027-01-01
---

# Phase 276 UI contract

Only what changes for an operator. No new component, token or CSS rule. Every new string below is
the exact copy. Check `GLOSSARY.md` before changing a word.

## New state: Actor activity unavailable

Page-level state, the shared `tl-page-state` block, as Results uses for a failed read.

- Breadcrumb kept: Timeline / Actor - {kind}/{id}. No detail header, no window control, no rows.
- Icon `:cloud_off`, `role="alert"`.
- Title (h1): `Actor activity unavailable`
- Body: `Threadline couldn’t load this actor’s activity. Try again.`
- Actions: `Retry` (compact secondary; re-reads the selected window), `Open timeline`.
- Shown when any actor read fails: on open, on a window change, on an older page.

## Changed copy

| Where | Now | Becomes |
|---|---|---|
| Actor row summary | `+ 1 tables` | `+ 1 table` |
| Actor empty window, 30 days selected | `Widen the time window or open Timeline to adjust actor filters.` | `Open Timeline to look further back.` |
| Results, invalid link, title | `No results yet` | `Link not recognized` |
| Result with no reference, title | the status word | the reference itself (same monospace, same copy control) |
| Cleanup history read failed, body | `Refresh to check the saved results.` | `Refresh to try again.` |
| Estimate failed | `Deletion estimate is unavailable. Try the preview again or contact your administrator if it keeps failing.` | `The deletion estimate isn’t available. Estimate again, or contact your administrator if it keeps failing.` |
| Already running (event) | `A retention prune is already in progress. Follow its persisted status here.` | `A cleanup is already in progress. Follow its status here.` |
| Job not running | `Retention runtime is unavailable. Refresh and try again.` | `Audit cleanup isn’t running right now. Refresh and try again.` |
| Request unconfirmed | `The prune request could not be confirmed. It may still be queued. ...` | `The cleanup request couldn’t be confirmed. It may still be queued. Refresh the history before you start another.` |
| Not queued | `Prune could not be queued. Refresh the history and try again.` | `The cleanup couldn’t be queued. Refresh the history and try again.` |
| Audit record not saved | `Prune could not start because its audit record could not be saved.` | `The cleanup didn’t start because your request couldn’t be recorded.` |
| Not permitted | `You are not authorized to start this retention prune. ...` | `You don’t have permission to start this cleanup. Refresh the history or contact your administrator.` |
| Other failure | `The prune could not start. Refresh the retention history and try again.` | `The cleanup couldn’t start. Refresh the history and try again.` |
| Accepted | `Prune request accepted. Follow its persisted status here.` | `Cleanup request accepted. Follow its status here.` |
| Export history, user unknown | `Export history is unavailable because this session has no identifiable actor.` plus a Refresh button | `Export history isn’t available because Threadline can’t tell who you are. Ask your developers to identify signed-in users.` No button |
| Export access needed, body | `You do not have access to exports. The export surface exists; ...` | `You don’t have access to exports. Ask your developers to give your account export access.` |
| Timeline, 10,000 or more matches | `Truncated to first 10,000 rows. Use ...` | `CSV, JSON and NDJSON downloads stop at 10,000 rows. Narrow the filters to include everything.` Not shown when exports are turned off |
| Timeline, unknown table | ``No audited table named `x` in the public schema. ...`` | `No audited table named “x” in the public schema. Select an audited table or clear the table filter.` |
| Row history, record with no history | `This row snapshot did not exist at the selected time. Choose a later point in row history.` | `No changes are recorded for this record.` |
| Row history, scoped reader, no visible change | `No changes are recorded for this record.` | `No changes for this record are available in your current scope.` (same words whether or not hidden rows exist) |
| Row history, scoped reader, time before the first visible change | `This row snapshot did not exist at the selected time. Choose a later point in row history.` | `No changes up to the selected time are available in your current scope. Choose a later point in row history.` |
| Row history, unmapped table | `Table 'x' is not mapped to an Ecto schema. Configure :schemas in the auth plug.` | `Row history isn’t set up for x. Ask your developers to add it to the operator surface’s schemas option.` |
| Redaction, configured table missing | the rerun hint | `Configured redaction does not match deployed trigger SQL. This table isn’t in the database. Remove it from the redaction settings, or correct its name.` |

Before writing the 10,000-row line, confirm the three direct downloads are the capped path
(`ExportController` `@max_rows`). If a queued export is capped too, say so in the same sentence.

## Removed and behaviour

- Exports: the "Export workflow" summary card goes in all three cases. The Timeline and Results
  context cards stay.
- Timeline: closing the delete dialog clears its error, so Search tools no longer shows a delete
  error. Its save and correction errors stay.

## Checks

Both themes and 390px (`operator-storybook-render.spec.ts` covers the stories). Screen states follow
`DESIGN-SYSTEM.md`.
