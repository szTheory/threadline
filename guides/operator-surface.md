<a id="operator-surface"></a>

# Threadline Admin

Threadline is an audit trail library for Phoenix apps. Threadline Admin provides
mountable LiveView screens for investigating row mutations, actor histories, and
transaction contexts inside your host application.

It is designed to be fully optional: `phoenix`, `phoenix_live_view`, `phoenix_html`, and `phoenix_pubsub` are optional dependencies, so capture-only integrations aren't forced to bring in UI code.

This guide is the canonical owner for operator capabilities, mounting,
authorization, and mount-specific configuration. For every supported application
key and command, use the [complete configuration and command
reference](configuration-and-commands.md) rather than treating examples here as
an exhaustive inventory.
This guide stays focused on mount, auth, and screens.

For compatibility, support boundaries, and deprecation policy, see the [upgrade
path](upgrade-path.md). For the broader composition contract across
`Threadline.Plug`, `Threadline.Job`, reference adapters, and operator-surface
auth/export auth, see the [integration contracts](integration-contracts.md).

PhoenixStorybook is maintainer-only component documentation in `examples/threadline_phoenix`
and example-app dev/test maintainer tooling, not a root `threadline` dependency.
`/audit/__stress` remains the authenticated operator-flow stress harness.
`/audit/__stress` is not a production route or public component gallery.
`/dev/storybook` is not a production route and is not part of the mounted `/audit` operator surface. Adopters do not add `phoenix_storybook` to host apps to use Threadline.
The operator components remain private and are not a public component API.

## 1-Minute Mount

To enable the UI, first ensure your host app has the root Threadline dependency
and the optional Phoenix surface stack that matches your host app. Keep exact
Phoenix proof pins in `guides/upgrade-path.md`; this guide stays on the mount,
auth, and screen contract.

```elixir
def deps do
  [
    # ...
    {:threadline, "~> 2.0.0"}
  ]
end
```

Then, use the `threadline_operator_surface/2` macro in your host application's router.
The canonical topology is one host-owned `/audit` mount behind your browser/auth
pipeline, with one shared `authorize_fn` that works for both the LiveView
surface and the export fallback:

```elixir
defmodule MyAppWeb.Router do
  use MyAppWeb, :router
  import Threadline.OperatorSurface.Router

  pipeline :admin_auth do
    # You MUST provide your own pipeline to authenticate admins.
    plug :require_authenticated_admin
  end

  scope "/audit", MyAppWeb do
    pipe_through [:browser, :admin_auth]

    threadline_operator_surface "/",
      actor_fn: &MyApp.Audit.current_actor/1,
      authorize_fn: &MyApp.Audit.authorize_operator/1,
      schemas: %{
        "posts" => MyApp.Post,
        "users" => MyApp.Accounts.User,
        "support.tickets" => MyApp.Support.Ticket
      },
      repo: MyApp.Repo
  end
end
```

Keys in `schemas:` are host table identities from capture; the map is required
for row-history and as-of reification in transaction drill-down. A bare `"tickets"` key is public-schema shorthand. For non-public host schemas or
duplicate table names, use schema-qualified keys such as
`"support.tickets" => MyApp.Support.Ticket`. This does not change Threadline's
storage schema.

### Theme

The operator surface renders in one of three lanes via the optional `theme:`
mount option, validated at compile time to one of `:dark | :light | :system`
(default `:dark`). That host option selects the default server-rendered lane:

- `:dark` (default) — the brand-primary surface. Omit `theme:` entirely to get
  it; the canonical mount above stays dark with no extra configuration.
- `:light` — forces the light token lane regardless of the visitor's OS
  setting.
- `:system` — auto-follows the visitor's OS preference through scoped CSS only
  (a `@media (prefers-color-scheme: light)` lane keyed on the rendered
  `data-tl-theme` attribute). It is correct on the first paint / dead render.

Operators can choose System, Light, or Dark from three native submit buttons
in the header. Each button submits its `theme` value immediately to
POST `{base_path}/theme`; `aria-pressed` and a visible Selected marker identify
the current choice. The form includes a hidden `_csrf_token`. The controller allowlists
those values, stores the choice in the session and `tl_theme` cookie, then
redirects back to a same-origin referring operator page. The route is guarded by
the same mounted `authorize_fn` decision as the LiveView pages and requires the
host mount to run through a session-backed browser pipeline
before session state can be mutated. Subsequent LiveView mounts
use the session-backed runtime choice before falling back to the host `theme:`
default, and the active lane renders server-side as `data-tl-theme`. The
`tl_theme` response cookie mirrors the selected value for the host to inspect;
Threadline's mounted LiveViews treat the session value as authoritative.

The picker needs no JavaScript, no `localStorage`, and no CSP `script-src` requirement.
The only script described later in this guide is the optional copy
helper, not the theme picker.

Dark stays the default and the brand; `:system` is the documented
daytime-use recommendation. The light lane is a readability and accessibility choice for
teams whose operators work in bright, sunlit rooms and who scan small, dense
audit text — a high-legibility need that a dense audit table on a dark surface
can work against (a meaningful share of readers, including those with
astigmatism, simply read dark-on-light text more comfortably). Choose the lane
that fits where your operators actually work:

```elixir
threadline_operator_surface "/",
  actor_fn: &MyApp.Audit.current_actor/1,
  authorize_fn: &MyApp.Audit.authorize_operator/1,
  schemas: %{"posts" => MyApp.Post, "users" => MyApp.Accounts.User},
  repo: MyApp.Repo,
  theme: :system
```

Admin-first recipe:

- Keep `/audit` behind `pipe_through [:browser, :admin_auth]`.
- Return a real `Threadline.Semantics.ActorRef` from `actor_fn`; the standard
  mount path installs Threadline's session bridge and carries that actor into
  LiveView for saved views and other actor-owned affordances.
- Let `authorize_fn` make the final allow/deny decision.
- Keep export routes enabled for admins unless your host wants stricter posture.

support-read-only variation:

- Reuse the same `/audit` surface and the same host auth boundary.
- Return `{:ok, %{access: :support_read_only, organization_id: "org_123"}}` or
  another host-owned scope from `authorize_fn`.
- Use `export_authorize_fn` to keep export affordances and direct HTTP export
  requests behind explicit host authorization on the same tree.
- Keep coverage and policy surfaces behind their own explicit
  `coverage_authorize_fn` / `policy_authorize_fn` callbacks; when denied,
  Threadline renders an unsupported state and points operators to the matching
  Mix-task fallback.

```elixir
threadline_operator_surface "/",
  actor_fn: &MyApp.Audit.current_actor/1,
  authorize_fn: &MyApp.Audit.authorize_operator/1,
  export_authorize_fn: &MyApp.Audit.authorize_operator_export/1,
  schemas: %{"posts" => MyApp.Post, "users" => MyApp.Accounts.User},
  repo: MyApp.Repo
```

## Security and Authorization (Fail-Closed Default)

Threadline adopts a **fail-closed security posture by default**. The
`threadline_operator_surface/2` macro requires explicit mount authorization;
multi-tenancy and authorization stay host-owned. Keep the host router's
`pipe_through` middleware so your application's authentication and tenant
policy still run, but `pipe_through` alone does not authorize this mount.

At compile time, provide a usable unary `:authorize_fn`, or set the exact
`:adopter_acknowledges_unauthenticated: true` option only for an intentionally
public surface. The acknowledgement must be the literal `true`. It is accepted
the same way in tests and production; it does not install authentication or
authorization.

### `:authorize_fn`

The `:authorize_fn` callback is invoked directly as a 1-arity function. The
recommended shape is one shared callback that pattern-matches on
`%{assigns: assigns}` so the same host-owned policy works for both transports.
For the LiveView surface it receives the socket-shaped value passed into
`Threadline.OperatorSurface.Auth.on_mount/4`; when export routes fall back to
it, they call it with a synthetic `%{assigns: conn.assigns}` mirror. The
callback should return:

- `:ok` or `true` - Allowed.
- `{:ok, scope}` - Allowed. The `scope` is host-owned and opaque. Threadline
  carries it into investigation queries where implemented today, but it does
  not define a roles DSL, page-level authorization model, or universal scope
  narrowing contract.
- Any other return value is denied. If the callback raises, the LiveView mount
  halts and redirects to `/`, while an HTTP export request returns `403`.
  These outcomes are reported as `:denied` or `:error` authorization telemetry.

Telemetry event `[:threadline, :operator_surface, :authorize]` is emitted with the outcome (`:granted`, `:denied`, or `:error`). See [Telemetry](telemetry.md) for every event and its keys.

`live_session` and `on_mount` protect the LiveView pages only. They do not
secure the sibling HTTP export controller routes. Export denials stay
HTTP-native through `export_authorize_fn`: denial or error halts with
plain-text `403`, not a LiveView redirect.

If you use one shared `%{assigns: assigns}` export callback, Threadline also
uses that result to hide export affordances in the timeline LiveView for denied
operator scopes. Direct HTTP export routes remain protected by server/controller auth
through the server-side export authorization contract; LiveView hides affordances
for denied scopes, but HTTP export auth remains authoritative even if you choose
a Conn-specific callback shape and keep the buttons visible.

Coverage and policy views are separate admin/global surfaces. Gate them with
`coverage_authorize_fn` and `policy_authorize_fn`; denied sessions get an
explicit `Unsupported View` state plus the CLI fallback (`mix
threadline.health.coverage`, `mix threadline.policy.show`, or the retention Mix
path) instead of a silent redirect.

Mounted `/audit/evidence` is also separately gated. Use
`evidence_authorize_fn` for that capability; denied sessions should get the
same explicit `Unsupported View` posture plus the CLI fallback to
`mix threadline.evidence.show`. The navigation labels this page **Results**
(and **Cleanup results** inside Audit cleanup); the route, module, and CLI keep
the `evidence` name. Do not describe `/audit/evidence` as
automatically available everywhere the broader `/audit` surface is mounted.
`/audit/evidence` is a **viewer only** — host apps write evidence rows via
`Threadline.Evidence` `record_*`; the mounted surface interprets rows already
persisted.

The export-status surface keeps one actor-owned `Download Export` action.
Threadline resolves the actual delivery only after authorization: local storage
stays app-served through the controller route, while adapter-backed storage can
redirect to a backend-issued URL without exposing that URL in the LiveView HTML.

### `:actor_fn`

The `:actor_fn` acts just like the native `Threadline.Plug` configuration,
determining the identity performing actions in the operator surface.

On the standard `threadline_operator_surface/2` mount path, providing
`actor_fn` installs Threadline's session bridge ahead of the LiveView routes.
No extra manual plug is required for the normal mount. Return a real
`Threadline.Semantics.ActorRef` or `nil`.

Session actor data stays authoritative once LiveView mounts. If your
`authorize_fn` also returns a compatibility-only scope fallback such as
`%{user_id: ...}` or `%{actor_ref: ...}`, the session actor wins and Threadline
emits a low-noise mismatch telemetry event instead of silently inverting
ownership.

For a non-standard router or transport shape outside the canonical mount path,
compose actor context explicitly before dispatching to the operator router.

## Available Screens (v1.17)

The surface provides three must-have workflows out of the box. Together they answer the vast majority of investigation questions on click 1.

### Incident Drill-down (`/audit/transactions/:id`)

**Answers:** "What exactly changed in this transaction, and why?"
Shows all mutations that occurred within a single database transaction, visualizing what was added, removed, or changed. This uses `Threadline.incident_bundle/2` under the hood.

### Actor Window (`/audit/actors/:kind/:id`)

**Answers:** "What did this user/system do recently?"
A time-windowed view of all transactions initiated by a specific actor identity. From here, you can deep-link into specific Incident Drill-down screens.

### Row History / As-of Sub-view (`/audit/rows/:table/:pk`)

**Answers:** "When did this specific record change, and what did it look like at 2:00 PM yesterday?"
Reachable directly from drill-down rows, this screen shows the full mutation lifecycle of a single record and reconstructs its exact state as-of any point in time. On the current repo tree, the named support-lane claim now includes support-scoped row-history / as-of proof on the shipped `/audit` route when the host provides `scope_query_fn`.

#### Row history reification (:schemas)

The `:schemas` option on `threadline_operator_surface/2` maps captured table strings to Ecto schema modules so the surface can call `Threadline.row_history/3` and `Threadline.as_of/4` for row-history and as-of views. String keys (PostgreSQL `table_name` values from capture) are preferred; atom keys are also accepted.

Pair `:schemas` with `scope_query_fn` when support-scoped row history must respect host tenancy. Pass `%{surface: :row_history}` from `scope_query_fn` so narrowed queries apply to history and as-of reconstruction, not just the timeline.

Off-mount API and IEx callers pass the schema module directly to `Threadline.row_history/3` and `Threadline.as_of/4`; the mount map is the UI equivalent of that registration step.

The guide shorthand `/audit/rows/:table/:pk` describes the operator question. The shipped drill-down path is a slide-over on the transaction page:

    live("/transactions/:id/history/:table/:record_id", TransactionLive, :history)

Support-scoped row history requires **two host prerequisites**: (1) `scope_query_fn` that narrows queries (including `%{surface: :row_history}`), and (2) `:schemas` with an entry for each reifiable table.

When a table is not mapped, the row-history slide-over shows:

    Table 'X' is not mapped to an Ecto schema. Configure :schemas in the auth plug.

Auth and authorization are unaffected; add the missing map entry on `threadline_operator_surface/2` and redeploy. The error copy says "auth plug" for historical grep parity with the UI; the option lives on the mount macro, not a separate plug.

## First verification steps

After mounting `/audit`, verify the boundary before you treat the surface as
ready:

1. Visit `/audit` as an allowed admin and confirm it redirects to `/audit/timeline`.
   Timeline opens with the last 24 hours when the URL has no filters. Clear
   both date fields to search across all dates. Use **Record history** to
   look up a known record by table and id when the host configures table mappings.
2. Hit an export URL without the required host auth and confirm you get `403`
   rather than a redirect loop.
3. Run `mix threadline.health.coverage` and compare it with `/audit/coverage`.
4. Run `mix threadline.policy.show` and compare it with
   `/audit/policy/redaction`.

### Storage schema vs host schema quick path

Threadline's `storage_schema` controls where Threadline stores audit tables.
The host table schema remains the schema where your application tables live:

```elixir
config :threadline, storage_schema: "audit"
```

Install Threadline storage objects, generate capture for a non-public host
table, then verify the same host schema across the fallback transports and the
mounted Timeline:

```bash
mix threadline.install
mix threadline.gen.triggers --tables support.tickets
mix threadline.verify_coverage --schema=support
mix threadline.policy.show --schema=support
```

Coverage and redaction links into Timeline preserve the host-table identity as
`table_schema=support&table=tickets`, for example:

    /audit/timeline?table_schema=support&table=tickets

## Mounted workflow parity

| Mounted workflow | Operator question | Fallback transport | Guarantee level |
|------|-------|--------------------|-----------------|
| `/audit/transactions/:id` | What changed in this one transaction? | `mix threadline.incident <transaction_id>` | Direct parity |
| `/audit/actors/:kind/:id` | What did this actor drive recently? | `Threadline.actor_history/2` or `Threadline.timeline_page/2` | API parity |
| `/audit/rows/:table/:pk` | How did this row change over time? | `Threadline.row_history/3` and `Threadline.as_of/4` | Mounted route exists; support-scoped row history / as-of is proven on the current tree |
| export actions from `/audit` | Can I download the same filtered audit data? | `mix threadline.export --dry-run` plus exact `--table` / `--from` / `--to` flags when the denied route can derive them safely, or a file export run | CLI parity |
| `/audit/coverage` | Can operators rely on audit history for the selected schema? | `mix threadline.health.coverage` | Direct parity |
| `/audit/policy/redaction` | Does deployed redaction match config? | `mix threadline.policy.show` | Direct parity |

## `mix threadline.incident` Companion Task

For operators who rely on SSH or CLI access (and for projects not using Phoenix), Threadline provides parity via a Mix task.

You can query the exact same incident data natively in the terminal without mounting the LiveView surface:

```bash
mix threadline.incident <transaction_id>
```

## Coverage and audit readiness

The operator surface ships selected-schema audit readiness at `/audit/coverage`. It reads `Threadline.Health.trigger_coverage/1` together with `Threadline.Health.trigger_findings/1`, and `mix threadline.verify_coverage` reports the same result. Each page in the surface also shows that result for one schema in its header.

### Selected schema readiness

Each table in the selected schema has one state:

| State | What it means | Row action |
|-------|---------------|------------|
| **Needs a fix** | A finding says changes are not recorded correctly: the trigger is disabled or fires only for replica sessions, records the wrong key, is duplicated, or shares its capture function with another table. A partition of such a table needs a fix too, and so does a partitioned table when one of its partitions has the trigger switched off or records each write twice. | The cause and its fix, or the table to fix instead |
| **Not covered** | The table has no Threadline trigger. | **Add capture**, or the partitioned table to add it to |
| **Expected gap** | You chose not to record this table. It does not block Ready. | None |
| **Covered** | An enabled trigger and no error finding. A **Warning** says something could not be checked. | **View activity**, and an optional fix for a warning |

An error finding wins over every other state, including Expected gap. Warnings never change a state. Threadline's own tables in the storage schema are not listed.

The summary card counts the tables in each state and names the schema result:

- **Ready**: no table is Needs a fix or Not covered.
- **Not ready**: at least one table is.
- **No tables found**: the schema has no tables to check. This is never Ready, and no card is shown.

### Header result

The header names the schema and its result, for example `public: Ready` or `public: Not ready (2 tables)`. The count is the Needs a fix and Not covered tables. The other results are `Couldn't check` and `No tables found`, and `Coverage not inspected` means no schema has been checked. The tooltip gives the check time in UTC. The header checks `public`; on the Coverage page it follows the selected schema.

### Schema selection

Use the native **Schema** select on `/audit/coverage` to switch schemas. The selected schema is encoded in the URL so the view is shareable:

    /audit/coverage?schema=tenant_42

Any existing non-system schema opens, including mixed-case, dotted and hyphenated names. The name is matched exactly and passed to PostgreSQL as a query parameter. The storage schema is not offered when it holds only Threadline's tables. An unknown name renders a schema-not-found message, keeps the picker usable, and offers **Use public schema** when `public` exists.

A schema or table name goes into a copyable command only when `mix threadline.gen.triggers` accepts it: letters, digits and underscores, not starting with a digit, at most 63 bytes, mixed case included. A table named like one of Threadline's own gets no command either. The page then says why. Copyable SQL quotes every identifier.

`mix threadline.verify_coverage` checks the names in `:expected_tables` in whichever `--schema` the run uses. Add a `public` table to that list in the same change that adds its capture when losing its history would be a defect. Do not add a table from another schema to a run that checks `public`.

### Check again and Couldn't check

The page polls every 30 seconds by default. Override globally:

```elixir
config :threadline, :coverage_poll_ms, 30_000
```

Floor is `5_000` ms. The header runs the same coverage and findings queries as the page on each page load and poll, so a shorter interval makes them a noisy neighbor on busy schemas. Each run emits `[:threadline, :health, :checked]` and `[:threadline, :health, :findings_checked]`.

When a check fails, the page and header read **Couldn't check**, never Ready, and no error text is shown. With no earlier result for that schema, the page shows no counts or rows. After a failed check it keeps the last results for the same schema, marked with the time they were checked. Select **Check again** to try again, or after you apply a fix.

### Permissions

Coverage is shown only to users `coverage_authorize_fn` permits, and it denies by default. Without it there is no header result, no Coverage data, no **Check coverage** link on Results, and the Timeline **Table** filter offers no suggestions and no message about tables that are not audited. Typing a table name still filters. With permission, Timeline suggests the `public` tables with an enabled capture trigger. A table that needs a fix is listed only while its trigger still records, so one with a disabled or replica-only trigger is not.

### Row actions and remediation

Each row that needs attention says why. Where a fix is safe to run as written, the row gives text to copy: SQL to run on the database, migration code (`execute` lines) to paste into an Ecto migration, or a `mix` command whose migration you apply. Otherwise it says what is wrong and that you [fix it by hand](#rows-you-fix-by-hand), and offers nothing to copy. Nothing on the page runs a fix. When a step has to come first, such as adding a primary key, the row says so. When several steps belong in one migration, they are numbered, and each says whether its code goes at the start or the end of `def up`. After the fix, select **Check again**. A fix that changes config (`primary_key:`, `store_changed_from:` or `expected_uncovered_tables`) needs an app restart first, because the check reads the loaded config.

- **Needs a fix** rows show the fix directly. **Not covered** rows hold it under **Add capture**, with the other way out: list the table name in `expected_uncovered_tables`. That list matches a name in every schema.
- A row whose fault is on a partitioned table above it, or on a partition below it, names that table and offers nothing to copy.
- A warning leaves the table Covered and the schema able to read Ready. Its command is optional.
- Covered rows link to Timeline activity with `table_schema=NAME&table=TABLE`, `public` included, so a same-named table in another schema is not mixed in. A partitioned table has no link, because PostgreSQL records each change under the partition's name; use the partition's link.

Capture on a partitioned table covers every partition, and a second trigger on a partition records its writes twice. So a Not covered partition offers no command; its row says to add capture to the partitioned table above it. When partitions already have their own capture through `threadline_capture_changes()`, the parent's row gives the command and then the migration code that removes theirs. A trigger on a table under another name is removed the same way.

A fix never removes capture that nothing replaces:

- Migration code runs in every environment, so each statement checks the database first. It removes a trigger only where the trigger that stays fires after every insert, update and delete, with no column list or condition, and turns one on only where it exists.
- Capture that runs during replication (`ENABLE ALWAYS` or `ENABLE REPLICA`) keeps running. The command creates its trigger for ordinary sessions, so the row adds `ENABLE ALWAYS TRIGGER` to the same migration.
- Where `mix threadline.gen.triggers` refuses a table name, the row offers no removal that would stop recording. It says to keep the current capture, or to choose which trigger stays in your own migration.
- Rolling back a numbered migration drops the new trigger and does not restore removed ones.

The command reads capture options from `:trigger_capture`. A table that records before-values needs `store_changed_from: true` there before its command is shown, and a column that capture hides today needs to stay in `mask:` or `exclude:`. If you used `--except-columns`, add it to the command again. A `primary_key:` entry with no unique index gives the index statements; on a partitioned table the entry has to include the partition key.

#### Rows you fix by hand

A row offers no fix when one built from the database could record a table less, record it twice, or fail in another environment:

- Threadline's trigger was edited: it doesn't fire after every insert, update and delete, has a column list or a `WHEN` condition, or calls a function that isn't Threadline's.
- Removing another trigger could lose something, because it calls a function other than `threadline_capture_changes()` and the one the kept trigger calls. Such a function may record before-values.
- A partitioned table that Threadline already records has a second trigger of its own.
- A partitioned table is partitioned by an expression and has no key, so no migration can give it one.
- Triggers are on more than one level of a partition tree. Two cases still have a fix: a switched-off partition copy with no other trigger on the partition, and a partition's own triggers beside the parent's trigger that Threadline created. A table whose partitions have their own triggers waits until those are removed, unless it has no trigger of its own and the command can replace theirs.
- Tables share a capture function, and one of them has a trigger the command wouldn't replace, or is a partition or has triggers on its partitions.
- A trigger on another table calls the function the command would write.

No command is shown, and the row says what to change first, when the migration would stop or record less: a `mask:` or `exclude:` entry names a missing column or a key column, a key column has a type Threadline doesn't support, before-values aren't in config, or the current capture hides a column that config doesn't list for that table, including through another table's capture function. A capture function edited by hand is never replaced.

To fix a table by hand, write a migration that leaves it with one trigger that fires after every insert, update and delete, and run it in every environment.

To gate the same result in CI after applying trigger migrations, run:

    mix threadline.verify_coverage

For non-public schemas, run:

    mix threadline.verify_coverage --schema=NAME

### Multi-schema adopters

Outside the Coverage page, the header and Timeline suggestions always check the
`"public"` schema. Other schemas are opt-in on the Coverage page.

### Marking expected-uncovered tables

Adopters typically have bookkeeping tables that are not application data (Oban, application metrics, vendor add-ons). Declare them so the Coverage page lists them as `Expected gap` rather than `Not covered`:

```elixir
config :threadline, :health,
  expected_uncovered_tables: ["oban_jobs", "oban_peers", "oban_producers"],
  audit_anyway: []
```

Validate at boot in your `application.ex`:

```elixir
Threadline.Health.Policy.validate!(Application.get_env(:threadline, :health, []))
```

The `:audit_anyway` key removes a baseline entry. Use rarely — it overrides the safe default. Example:

```elixir
config :threadline, :health,
  audit_anyway: ["schema_migrations"]  # very unusual — opts in to auditing migrations
```

### Mix-task parity

Capture-only adopters who do not mount the surface get the same data via:

    mix threadline.health.coverage
    mix threadline.health.coverage --json
    mix threadline.health.coverage --schema=NAME
    mix threadline.health.coverage --strict
    mix threadline.health.coverage --all-schemas

Viewer by default (exits 0); `--strict` turns `:error`-severity findings into exit 1. Uncovered tables never fail `--strict`; use `mix threadline.verify_coverage` for the positive-list gate. That is the existing CI gate task, which now also accepts `--schema=NAME`.

`--all-schemas` checks every reportable schema at once — a schema-keyed table (leading `SCHEMA` column plus a per-schema rollup) or, with `--json`, an envelope `{"schemas": {...}, "summary": {...}}` whose `schemas` values are each the exact `--schema=NAME --json` payload. It cannot be combined with `--schema`. A schema that is a member of a PostgreSQL extension is excluded; a schema with no reportable tables and no findings is omitted. `--strict --all-schemas` gates the union of every reported schema's `:error` findings.

## Policy redaction drift

The operator surface also ships a read-only redaction drift viewer at `/audit/policy/redaction`. It reconciles your configured `config :threadline, :trigger_capture` policy against the deployed trigger SQL that PostgreSQL is actually running.

### What it shows

The page groups tables into three operator-safe states:

- **Drift detected** — configured redaction does not match deployed trigger SQL. Rerun `mix threadline.gen.triggers` and apply the migration.
- **Could not inspect** — Threadline could not safely parse the deployed trigger SQL. Treat this as unresolved drift; rerun `mix threadline.gen.triggers` and do not assume capture is aligned.
- **Config matches deployed** — configured redaction matches deployed trigger redaction.

A row advises a plain rerun only where its Coverage row would offer it. Where a rerun would store a column capture hides today, record a table less or twice, or replace a capture function edited by hand, the row says what to do instead.

Tables are shown alphabetically within each section. Expanding a row shows the exact configured and deployed `exclude`, `mask`, and `mask placeholder` facts for that table.

### No sample values

This surface never renders captured sample values. It only shows column names and placeholder metadata, so operators can confirm policy shape without exposing redacted payloads in the UI.

### Mix-task parity

Capture-only adopters can inspect the same facts without Phoenix:

    mix threadline.policy.show
    mix threadline.policy.show --json
    mix threadline.policy.show --schema=NAME
    mix threadline.policy.show --schema=support

Default output prints one summary line, one aligned `TABLE / STATUS / CONFIG / DEPLOYED / HINT` table, then extra detail blocks only for `Drift detected` and `Could not introspect`. `--json` exposes the same top-level states as stable machine values:

- `drift_detected`
- `could_not_introspect`
- `config_matches_deployed`

### Telemetry

`[:threadline, :health, :checked]` fires on every successful poll with measurements `%{covered, uncovered, expected_uncovered}`. The `expected_uncovered` measurement is additive — old subscribers reading only `covered`/`uncovered` keep working unchanged.

## Assets and Content-Security-Policy

The operator surface ships with **no external asset pipeline and no JavaScript dependencies**. Everything it needs is embedded inline by the mounted LiveViews at render time:

- **Styles** — a single scoped `<style>` block rendered by the operator shell.
- **Fonts** — Familjen Grotesk, Geist and IBM Plex Mono from the [approved brand assets](../brand/assets/README.md#fonts) as `@font-face` data-URIs embedded at compile time.
- **Copy helper** — a tiny, dependency-free `<script>` that powers the "Copy" affordance on correlation and transaction ids. It binds one delegated listener; there is no host LiveSocket hook to register.

This keeps the surface a true drop-in: mount it and the screens render fully styled, with no `assets/` build step.

### Opt-outs

Both inline embeds can be disabled — for example to satisfy a strict Content-Security-Policy that forbids inline `<style>` / `<script>`:

    # Use the host's system font stack instead of the embedded webfonts.
    config :threadline, operator_surface_embed_fonts: false

    # Drop the inline copy-to-clipboard helper. The id "Copy" buttons are then
    # hidden; operators select-and-copy the ids natively instead.
    config :threadline, operator_surface_embed_scripts: false

### CSP guidance

If you enforce a Content-Security-Policy, the embedded assets require:

- `style-src 'unsafe-inline'` (or a per-response nonce) for the inline styles and `@font-face` data-URIs.
- `font-src data:` for the default embedded `@font-face` data-URI fonts — **or** set `operator_surface_embed_fonts: false` and use your app's normal font stack.
- `script-src 'unsafe-inline'` for the copy helper — **or** set `operator_surface_embed_scripts: false` and drop the `'unsafe-inline'` script allowance entirely.

The theme picker does not require `script-src 'unsafe-inline'`; it is a native
server-posted form with CSRF, not a client-side storage or scripting feature.

Disabling an embed never breaks a screen: fonts fall back to the system stack, and the copy affordance falls back to native text selection.

`[:threadline, :health, :checked, :error]` fires on poll failure with metadata `%{exception: module}`; alert on this for sustained drift.

## Retention preview and confirmation

**Start a cleanup** on `/audit/policy/retention` opens `/audit/policy/retention/new`.
The screen estimates candidate counts as soon as it opens, without starting a
prune. If the estimate fails, **Estimate deletions** retries it. The
counts are sequential estimates for the configured worker store,
not an atomic promise of how many rows a later run will delete. They are transient
and are not saved as the run's outcome. The operator's or tenant's query scope does
not narrow this global worker store.

After a ready preview, **Start the cleanup** opens the confirmation dialog. Read
the scope and estimates, then type the exact displayed policy name before using
**Permanently delete**. An empty or incorrect name does not start or audit a prune.
**Keep audit data** or Escape cancels; a later attempt requires a new preview.

If the worker restarts, its target or policy changes, or a target mismatch is
detected, the view refuses confirmation rather than choosing a different store.
Refresh the history and open a new preview. A persistent mismatch requires the
host owner to align the existing Repo, storage schema and Retention configuration
with the worker, then restart it as needed. This adds no public target-inspection
endpoint. The existing worker entrypoint Pruner.trigger/0 is unchanged.

History shows recorded outcomes separately from preview estimates. Queued counts
may be placeholders; running counts are checkpoints, and failed checkpoints may
be incomplete. Missing counts are unknown; a recorded zero remains zero. If
acceptance cannot be confirmed, check the run history before another deliberate
attempt; the UI does not automatically replay a prune.

## Operational paths

- [Investigate a reported change with the incident playbook](incident-playbook.md).
- [Measure capture and query cost before tuning](performance.md).
- [Choose evidence-backed indexes for audit workloads](audit-indexing.md).
- [Understand the boundary between repository proof and host evidence](adoption-evidence-playbook.md).
- [Review every supported key, adapter seam, and command](configuration-and-commands.md).
