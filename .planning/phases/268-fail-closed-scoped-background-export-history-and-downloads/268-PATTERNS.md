# Phase 268: Fail closed scoped background export history and downloads - Pattern Map

**Mapped:** 2026-11-26
**Files analyzed:** 6 (5 named in phase scope, plus the implied integration-guide contract test)
**Analogs found:** 6 / 6

## File Classification

| New/Modified File | Role | Data Flow | Closest Analog | Match Quality |
|---|---|---|---|---|
| `lib/threadline/operator_surface/live/export_status_live.ex` | controller (LiveView) | request-response and refresh events | same module; `timeline_live_test.exs` scoped-export case | exact role; partial scope-state match |
| `test/threadline/operator_surface/live/export_status_live_test.exs` | test | mounted request-response | same test module | exact |
| `lib/threadline/operator_surface/controllers/export_controller.ex` | controller | request-response | same module; `export_auth_plug.ex` scope assignment | exact role and route |
| `test/threadline/operator_surface/controllers/export_controller_test.exs` | test | request-response | same test module | exact |
| `guides/integration-contracts.md` | documentation | static integration contract | same guide, scope and background-export sections | exact |
| `test/threadline/integration_contracts_doc_contract_test.exs` *(implied)* | test | static documentation contract | same test module | exact |

All named analogs are git-tracked source files. The guide contract test is included because repository guidance requires guide/API examples to stay aligned through assertions.

## Pattern Assignments

### `lib/threadline/operator_surface/live/export_status_live.ex` (controller / LiveView, request-response and refresh events)

**Analog:** `lib/threadline/operator_surface/live/export_status_live.ex` (same mounted history lifecycle); supporting scoped-export example: `test/threadline/operator_surface/live/timeline_live_test.exs`.

The existing page funnels initial mount and manual/periodic refresh through `fetch_jobs/1`: mount calls it at lines 28-37, `refresh_jobs` at 136-138, and the timer at 140-150. Keep the scope decision in that shared fetch path so every read path fails closed.

**Existing enqueue scope guard** (lines 74-87):

```elixir
case {
  socket.assigns[:threadline_scope],
  socket.assigns[:threadline_export_scope],
  socket.assigns.timeline_export_context
} do
  {scope, export_scope, _context}
  when not is_nil(scope) or not is_nil(export_scope) ->
    {:noreply,
     put_flash(
       socket,
       :error,
       "Scoped background exports are unavailable. Return to Timeline and use a scoped CSV, JSON, or NDJSON download."
     )}
```

Use both scope assigns, as this existing branch does. Do not treat `scope_query_fn` presence as scope. The history query to guard currently resolves the repo before querying actor-owned jobs (`fetch_jobs/1`, lines 384-396):

```elixir
defp fetch_jobs(socket) do
  if socket.assigns[:threadline_exports_enabled] do
    repo = resolve_repo(socket)
    actor_ref = socket.assigns[:threadline_actor_ref]

    if ActorRef.identifiable?(actor_ref) do
      jobs =
        from(j in ExportJob,
          where: j.actor_ref == ^actor_ref,
          order_by: [desc: j.inserted_at],
          limit: @default_limit
        )
        |> repo.all(storage_opts(socket))
```

Return the scope-unavailable result before `resolve_repo/1` or `repo.all/2`. `assign_jobs/2` already has a central error-state assignment at lines 453-462; the render branch at lines 211-221 currently groups errors and always offers `refresh_jobs`. Add a distinct unavailable reason/branch so policy denial has no futile refresh button. Preserve the existing generic read-failure message/action for actual transient read errors. Empty history stays separate (`:has_jobs == false`, lines 223-233).

The closest existing scoped operator-flow test is `test/threadline/operator_surface/live/timeline_live_test.exs:1921-1938`: export-specific scope hides the queue control, keeps the scoped synchronous download link, and confirms no background job was inserted. It is a useful UX and denial pattern, but it does not cover Export history reads.

### `test/threadline/operator_surface/live/export_status_live_test.exs` (test, mounted request-response)

**Analog:** same test module; relevant sections: `1-23`, `51-53`, `230-254`, `573-648`.

The mounted router obtains scope from authorization callbacks backed by test application settings:

```elixir
def authorize(_mirror), do: Application.get_env(:threadline, :test_allow_exports, true)

def scope_authorize(_mirror) do
  Application.get_env(:threadline, :test_operator_scope, true)
end
```

For a no-query proof, reuse the failing repo at lines 51-53 and the existing failure test at lines 230-254. Its `all/2` raises, while `fetch_jobs/1` converts query failures to `{:error, :read_failed}`; a scoped denial should instead render the scope-specific unavailable message. This distinguishes the guard from an accidental query and avoids asserting an empty history. Existing actor-owned history setup/assertions at lines 611-648 provide the unscoped visibility regression pattern. Scoped queue denial at lines 573-609 shows how to set/reset the authorization env within a test.

### `lib/threadline/operator_surface/controllers/export_controller.ex` (controller, request-response)

**Analog:** same module (protected download and scoped synchronous dispatch); request scope origin: `lib/threadline/operator_surface/export_auth_plug.ex`.

The current `download/2` fetches a UUID job, then checks ActorRef ownership before delivery (`export_controller.ex:28-47`). Its existing ownership and not-found helpers are the pattern to retain:

```elixir
defp owned_by_requester?(
       %ExportJob{actor_ref: %ActorRef{} = owner_actor},
       %ActorRef{} = request_actor
     ) do
  owner_actor == request_actor and ActorRef.identifiable?(owner_actor) and
    ActorRef.identifiable?(request_actor)
end

defp owned_by_requester?(_job, _actor_ref), do: false

defp export_not_found(conn) do
  conn
  |> put_resp_header("content-type", "text/plain; charset=utf-8")
  |> send_resp(404, "Export not found")
end
```

Place the non-nil request-scope short circuit before job fetch and delivery, and reuse `export_not_found/1`. After that guard, preserve current ownership, readiness, expiry, and storage delivery checks. Synchronous dispatch is separate and already passes `scope` and `scope_query_fn` to `ExportReads` (lines 169-177); leave that path intact.

### `test/threadline/operator_surface/controllers/export_controller_test.exs` (test, request-response)

**Analog:** same test module, especially the `ScopedRouter` and `ScopedEndpoint` at lines 16-36 and protected download cases at lines 476-647.

The scoped router returns a real non-nil scope and has a query callback configured:

```elixir
def auth(_mirror), do: {:ok, %{source: "support"}}

def scope_operator_query(query, %{source: source}, %{surface: :export}) do
  where(query, [_ac, at], at.source == ^source)
end
```

Use the scoped route for the new same-ActorRef denial case; this also protects the documented distinction between request scope and callback presence. The existing unscoped delivery test (lines 522-549) writes a local file and asserts status/body/disposition. The actor mismatch case (622-647) checks the opaque `404 Export not found` result. Keep an unscoped success case as a regression.

Existing storage stubs are at lines 145-194 and support successful remote delivery/error responses, but they do not record calls. There is no existing direct no-storage-call assertion in this file. If the denial test must observe delivery ordering dynamically, use a recording adapter/stub and assert no callback message; otherwise pair the response test with a focused source-order assertion before `fetch_export_job/3` and delivery.

### `guides/integration-contracts.md` (documentation, static integration contract)

**Analog:** same guide, scope semantics at lines 224-234 and background-download contract at lines 332-336.

Keep the explicit nil-scope rule adjacent to the new constraint: `scope: nil` remains unscoped even when `scope_query_fn` is configured (lines 226-231). Add the background-job limitation beside the actor-owned route contract at 332-336: jobs have no persisted scope identity, so scoped sessions cannot read their history or download them; scoped synchronous exports continue applying the scope callback. Keep this wording about host-provided scope, not a Threadline role or ActorRef change.

### `test/threadline/integration_contracts_doc_contract_test.exs` (test, static documentation contract)

**Analog:** same test module, especially `95-132`.

The test reads the guide and asserts durable phrases with `String.contains?/2`; update/add a narrowly scoped assertion for the background-job scope limitation and retain the existing export fallback and callback assertions. Example at lines 118-127:

```elixir
assert String.contains?(
         guide,
         "`export_authorize_fn` is optional and should stay an advanced override."
       )

assert String.contains?(guide, "export auth deliberately falls back to")
assert String.contains?(guide, "Both transport faces share the same telemetry event")
```

## Shared Patterns

### Authorization scope assignments

**Sources:** `lib/threadline/operator_surface/auth.ex:97-145,242-265`; `lib/threadline/operator_surface/export_auth_plug.ex:13-50`.
**Apply to:** the LiveView guard checks `threadline_scope` and `threadline_export_scope`; the controller checks request `threadline_scope`.

The LiveView auth hook stores the general authorization result as `threadline_scope`, and `assign_exports_enabled/2` stores an export-specific result as `threadline_export_scope`. The HTTP plug assigns `threadline_scope` from `{:ok, scope}`. Treat `nil` as unscoped; a configured `scope_query_fn` alone does not deny access.

### Fail-closed read and denial states

**Sources:** `export_status_live.ex:208-241,384-462`; `export_controller.ex:28-68`.
**Apply to:** history rendering and protected downloads.

History state is assigned in one place; denial must not be rendered as an empty list or as a refreshable read error. Protected downloads return the existing generic not-found response for unauthorized cases, then perform storage delivery only after the checks pass.

### Mounted and guide contract proof

**Sources:** `export_status_live_test.exs:230-254,573-648`; `export_controller_test.exs:476-647`; `integration_contracts_doc_contract_test.exs:95-132`.
**Apply to:** LiveView authorization, HTTP authorization, and integration contract changes.

Use mounted requests for behavior, same-ActorRef scoped cases for the cross-scope condition, and the existing docs assertion owner for the public guide contract. Preserve unscoped history/download and scoped synchronous export coverage.

## No Analog Found

| Behavior | Gap |
|---|---|
| Scoped Export-history unavailable state with no refresh affordance | Existing history states cover loading, empty, actor unavailable, and read failure. Existing scoped UI coverage gates queue creation in Timeline, but no current case denies history rendering for either scope assign. Combine the same LiveView state/query path with the scoped Timeline denial pattern. |
| Observable no-delivery assertion for a scoped protected download | Existing protected-download tests assert status/body and exercise storage stubs, but do not track whether a storage callback was invoked. Add a recording stub or assert source ordering for the short circuit. |

## Metadata

**Analog search scope:** `lib/threadline/operator_surface/{live,controllers}`, auth/export plug modules, `test/threadline/operator_surface/{live,controllers}`, `guides/integration-contracts.md`, and `test/threadline/integration_contracts_doc_contract_test.exs`.
**Files scanned:** targeted scope/history/download/docs searches; 9 relevant tracked source, test, and documentation files directly read.
**Pattern extraction date:** 2026-11-26
