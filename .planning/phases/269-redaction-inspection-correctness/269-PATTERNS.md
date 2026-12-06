# Phase 269: Redaction inspection correctness - Pattern Map

**Mapped:** 2026-12-05  
**Files analyzed:** 3 relevant owners  
**Analogs found:** 2 / 2 planned modification targets

## File Classification

| New/Modified File | Role | Data Flow | Closest Analog | Match Quality |
|-------------------|------|-----------|----------------|---------------|
| `lib/threadline/policy/redaction_presenter.ex` | utility (report presenter/parser) | transform | Same presenter owner | exact owner |
| `test/threadline/policy/redaction_presenter_test.exs` | test (ExUnit) | transform | Same presenter test owner | exact owner |

No standalone source file is implied. `lib/threadline/capture/trigger_sql.ex` is the tracked fixture source to call from tests; the phase keeps trigger generation and execution out of scope.

## Pattern Assignments

### `lib/threadline/policy/redaction_presenter.ex` (utility, transform)

**Analog:** `lib/threadline/policy/redaction_presenter.ex` (the existing implementation owner; tracked source)

**Imports and report boundary** (lines 4-6, 33-36):

```elixir
alias Ecto.Adapters.SQL
alias Threadline.Capture.{RedactionPolicy, TriggerCaptureConfig}
alias Threadline.StorageSchema

def build_report(configured_tables, deployed_rows, opts \\ [])
    when is_map(configured_tables) and is_list(deployed_rows) do
  schema =
    opts |> Keyword.get(:schema, "public") |> StorageSchema.validate_identifier!(:host_schema)
```

Keep the parser correction inside the existing report owner and preserve the pure `build_report/3` boundary used by database-free tests. `build/1` is the catalog-backed wrapper; production obtains function bodies from `p.prosrc` (`fetch_deployed/2`, lines 77-105).

**Classification pattern** (lines 147-162):

```elixir
case parse_deployed_policy(deployed_row) do
  {:ok, deployed_policy} ->
    row_diff = diff(configured_policy, deployed_policy)
    status = if matches?(row_diff), do: :config_matches_deployed, else: :drift_detected

    %{
      table: table,
      table_schema: table_schema,
      table_name: table_name,
      status: status,
      configured: configured_policy,
      deployed: deployed_policy,
      diff: row_diff,
      warning: nil,
      hint: hint_for(status)
    }
```

**Parser guard chain** (lines 192-203):

```elixir
defp parse_deployed_policy(%{function_name: function_name, function_source: source}) do
  with :ok <- validate_function_name(function_name),
       :ok <- validate_threadline_shape(source),
       {:ok, exclude} <- parse_excludes(source),
       {:ok, {mask, placeholder}} <- parse_masking(source),
       :ok <- validate_changed_from_mask(source, mask, placeholder) do
    {:ok, normalize_policy(exclude: exclude, mask: mask, mask_placeholder: placeholder)}
  end
end
```

Keep the existing `with` chain and its name, language, generated-shape, mask, and changed-from guards. A proven policy flows through the existing normalization and `diff/2`; parser disagreement or unsupported structure stays an error and is rendered as `:could_not_introspect`.

**Current exclusion fragment handling** (lines 225-234, 352-375):

```elixir
defp parse_excludes(source) do
  matches =
    Regex.scan(~r/v_data_after := v_data_after - '([^']+)';/, source, capture: :all_but_first)

  case bucket_fragment_occurrences(matches) do
    {:ok, []} -> {:ok, []}
    {:ok, values} -> {:ok, values |> List.flatten() |> Enum.sort()}
    {:error, _} = error -> error
  end
end
```

`bucket_fragment_occurrences/1` currently pairs adjacent matches across the entire source and rejects nonidentical pairs. The phase should restore INSERT/UPDATE branch identity before comparing the normalized lists; do not globally deduplicate occurrences or accept equal aggregate counts as branch agreement.

### `test/threadline/policy/redaction_presenter_test.exs` (test, transform)

**Analog:** `test/threadline/policy/redaction_presenter_test.exs` (the existing focused ExUnit owner; tracked source)

**Imports and test setup** (lines 1-5):

```elixir
defmodule Threadline.Policy.RedactionPresenterTest do
  use ExUnit.Case, async: true

  alias Threadline.Capture.{RedactionPolicy, TriggerCaptureConfig, TriggerSQL}
  alias Threadline.Policy.RedactionPresenter
```

Add regression cases in the existing `describe "build_report/2"` block. The current generated-policy test constructs configuration, calls `TriggerSQL`, passes its source to `build_report/2`, and asserts the resulting status and diff (lines 72-104):

```elixir
function_source:
  TriggerSQL.install_function_for_table("users",
    exclude: ["password_hash"],
    mask: ["email"],
    store_changed_from: true
  )
```

For the new regression, retain this generator-backed fixture approach but pass an extracted PL/pgSQL body, matching the production `p.prosrc` shape. A small private test helper can extract the body delimited by `$threadline_trigger$`; no standalone fixture or database setup is needed.

**Outcome and fail-closed controls** (lines 106-130, 158-180, 182-219, 221-298):

Existing examples assert meaningful report outcomes: configured/deployed differences remain `:drift_detected`, malformed or unsupported definitions remain `:could_not_introspect`, and warning strings are asserted exactly. Extend this style with a genuine generated-policy drift case and a multi-field body whose INSERT and UPDATE lists disagree while retaining equal cardinality. Preserve the neighboring parser-guard matrix.

### `lib/threadline/capture/trigger_sql.ex` (fixture source only)

**Analog/source:** `lib/threadline/capture/trigger_sql.ex` (tracked, read-only for this phase)

The public generation forms are `install_function/1` for the global function (lines 22-35) and `install_function_for_table/2` for a per-table function (lines 54-89). Per-table generation requires `store_changed_from: true` or at least one redaction option (lines 37-41, 54-62). Use combinations supported by those contracts.

**Generated branch structure** (per-table lines 443-465; global lines 503-523):

```elixir
      ELSIF TG_OP = 'INSERT' THEN
        v_row := to_jsonb(NEW);
    #{PrimaryKeySQL.row_key_statements()}
        v_data_after     := v_row;
    #{redact_after_new}
        v_changed_fields := NULL;
        v_changed_from   := NULL;

      ELSE
        v_row := to_jsonb(NEW);
    #{PrimaryKeySQL.row_key_statements()}
        v_data_after := v_row;
    #{redact_after_new}

        SELECT array_agg(n.key ORDER BY n.key)
```

The global generator follows the same INSERT/UPDATE placement with `#{redact}` at lines 503-516:

```elixir
      ELSIF TG_OP = 'INSERT' THEN
        v_row := to_jsonb(NEW);
    #{PrimaryKeySQL.row_key_statements()}
        v_data_after     := v_row;
    #{redact}
        v_changed_fields := NULL;

      ELSE
        -- UPDATE: capture changed field names
        v_row := to_jsonb(NEW);
    #{PrimaryKeySQL.row_key_statements()}
        v_data_after := v_row;
    #{redact}
```

Both supported forms emit the redaction statements in INSERT and UPDATE arms. The per-table form can nest an additional `IF ... ELSE ... END IF` for `store_changed_from` (lines 407-418), so a body extractor must anchor on the outer `TG_OP` arms or account for nesting; splitting on the first literal `ELSE` is unsafe.

The exclusion list is emitted as one statement per field by `data_after_redaction_statements/4` (lines 600-609). This is the concrete generator behavior the regression should consume, not a hand-authored SQL stand-in.

## Shared Patterns

### Preserve classification and fail-closed behavior

**Source:** `lib/threadline/policy/redaction_presenter.ex:146-203,225-234,352-385`  
**Apply to:** Presenter parser changes and all related regression cases

Use `{:ok, value}` / `{:error, reason}` parser results, let `classify_row/5` preserve the distinction between drift and unreadable definitions, and keep existing parser guards. Only a successfully extracted and branch-consistent policy should reach normalized comparison.

### Generator-backed, database-free fixtures

**Source:** `test/threadline/policy/redaction_presenter_test.exs:72-104,106-130,158-219` and `lib/threadline/capture/trigger_sql.ex:443-465,503-523,600-609`  
**Apply to:** Presenter regression tests

Generate both function forms with `TriggerSQL`, extract the real body for `function_source`, and exercise the pure `build_report/2` boundary. Keep tests for a true configured/deployed difference and fail-closed parser controls separate from the successful multi-field matching case. Do not execute triggers or add catalog/database setup for this pure comparison regression.

### No auth or HTTP layer

These owners are an internal SQL generator, a pure report/parser boundary plus catalog wrapper, and unit tests. No authentication, authorization, controller, or response-envelope pattern applies.

## No Analog Found

None. Both planned modification targets have an existing direct owner; the trigger generator supplies the real fixture source and is not expected to change.

## Metadata

**Analog search scope:** The three phase-named owners in `lib/threadline/policy/`, `lib/threadline/capture/`, and `test/threadline/policy/`.  
**Files scanned:** 3. All three source paths were verified as git-tracked with `git ls-files`.  
**Pattern extraction date:** 2026-12-05
