<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions

`CONTEXT.md` records the delivery boundary below. The phase decision in `STATE.md` is: “Scope the correction to the Redaction inspection parser and database-free presenter regressions using generated trigger definitions. Preserve actual drift and unreadable results. Keep Evidence review on the rolling UI roadmap and the CLI/API proposal dormant.” [VERIFIED: `.planning/STATE.md:55-57`; quote: `Scope the correction to the Redaction inspection parser and database-free presenter regressions using generated trigger definitions. Preserve actual drift and unreadable results. Keep Evidence review on the rolling UI roadmap and the CLI/API proposal dormant.`]

> Start with the existing presenter owner and generator-backed regression fixtures. Include at least one actual generated function body, both supported generator forms, genuine configured-versus-deployed drift, and a control where INSERT and UPDATE disagree. Keep agreement between branches meaningful even when aggregate field counts look valid. Preserve other parser guards. Load the focused ExUnit file without app startup because the standard root test helper opens and migrates a PostgreSQL test database. A browser run is unnecessary for the pure comparison regression. Shared port 5432 remains off limits. [VERIFIED: `.planning/phases/269-redaction-inspection-correctness/269-CONTEXT.md:27-37`]

### the agent's Discretion

No discretion items are recorded in the phase context. [VERIFIED: `.planning/phases/269-redaction-inspection-correctness/269-CONTEXT.md:1-42`]

### Deferred Ideas (OUT OF SCOPE)

“Keep Evidence review on the rolling UI roadmap and the CLI/API proposal dormant.” [VERIFIED: `.planning/STATE.md:57`]

The milestone changes inspection of installed definitions; trigger generation and execution, stored audit records, migrations, authorization, public interfaces, and catalog redesign are outside scope. CLI/API exploration remains dormant. [VERIFIED: `.planning/REQUIREMENTS.md:13-15`; quote: `This milestone changes inspection of installed definitions. Trigger generation and execution, stored audit records, migrations, authorization, public interfaces, and catalog redesign are outside scope. CLI/API exploration remains dormant.`]
</user_constraints>

# Phase 269: Redaction inspection correctness - Research

**Researched:** 2026-12-05  
**Domain:** Elixir parser for generated PostgreSQL trigger function source  
**Confidence:** HIGH

## Summary

The reported defect is in inspection: the production catalog query reads `p.prosrc AS function_source`, and `RedactionPresenter` parses that source before diffing normalized configured and deployed policy. The phase context records a database-free reproduction where two excluded fields produce `:could_not_introspect`, while zero or one report `:config_matches_deployed`. [VERIFIED: `lib/threadline/policy/redaction_presenter.ex:77-105,146-188`; quote: `p.prosrc AS function_source`, `status: :config_matches_deployed`, and `status: :could_not_introspect`; `.planning/phases/269-redaction-inspection-correctness/269-CONTEXT.md:7-15`; quote: `:config_matches_deployed` and `:could_not_introspect`]

The comparison did not execute a trigger or establish a capture failure. [VERIFIED: `.planning/phases/269-redaction-inspection-correctness/269-CONTEXT.md:15`; quote: `The experiment compared definitions and did not execute a trigger or establish a capture failure.`]

The parser scans all `v_data_after := v_data_after - ...` fragments in one source string, then buckets adjacent occurrences in pairs and requires each pair to be identical. Generated redacted function bodies emit the full exclusion list in both INSERT and UPDATE branches. For two fields the source order is therefore the complete list followed by that same list; adjacent pairing can compare different fields from the same branch and incorrectly reject a correct definition. [VERIFIED: `lib/threadline/policy/redaction_presenter.ex:225-234,352-375`; quote: `|> Enum.chunk_every(2)` and `[left, right] when left == right`; `lib/threadline/capture/trigger_sql.ex:443-465,503-523,600-626`; quote: `#{redact_after_new}` and `#{redact}` in both branches; `.planning/phases/269-redaction-inspection-correctness/269-CONTEXT.md:17-24`]

**Primary recommendation:** Keep the correction in `RedactionPresenter` and its existing ExUnit file. Parse generated source with INSERT and UPDATE redaction lists kept distinct, require the two branch lists to agree, then report the full exclusion set for the existing configured-versus-deployed diff. Keep malformed, unsupported, and disagreeing definitions unreadable. Do not change trigger generation or execution. [VERIFIED: `.planning/phases/269-redaction-inspection-correctness/269-CONTEXT.md:27-37`; `.planning/REQUIREMENTS.md:9-15`; `lib/threadline/policy/redaction_presenter.ex:146-203,225-234`]

## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| `RED-INSPECT-01` | “When the deployed trigger was generated from the configured exclusion policy, inspection reports a match and preserves the full exclusion set for zero, one, or multiple excluded fields. Cover supported trigger forms with and without `store_changed_from`.” [VERIFIED: `.planning/REQUIREMENTS.md:9`] | Generator matrix for global and per-table redacted bodies; per-table cases cover the supported `store_changed_from` modes. Compare per-branch field lists and assert the full deployed list. |
| `RED-INSPECT-02` | “Inspection still reports actual differences between configured and deployed field rules as drift. Ambiguous, malformed, or unsupported definitions remain unreadable rather than being reported as a match.” [VERIFIED: `.planning/REQUIREMENTS.md:10`] | Retain current diff/status classification and all parser guards; add a branch-disagreement control whose aggregate fragment count remains valid. |
| `RED-INSPECT-03` | “The existing presenter test suite covers the reproduced failure using Threadline-generated trigger SQL, plus matching, drift, and unreadable controls. The regression runs without a database.” [VERIFIED: `.planning/REQUIREMENTS.md:11`] | Extend the existing presenter test module with generated body fixtures and run it through a no-app, no-database ExUnit harness that bypasses `test/test_helper.exs`. |

## Architectural Responsibility Map

| Capability | Primary Tier | Secondary Tier | Rationale |
|------------|-------------|----------------|-----------|
| Generate redacted trigger definitions | Capture / database | — | `TriggerSQL` owns global and per-table SQL generation; the requirements explicitly leave generation and execution out of this phase. [VERIFIED: `lib/threadline/capture/trigger_sql.ex:22-35,54-89`; `.planning/REQUIREMENTS.md:13-15`] |
| Read installed function definitions | Database / storage | API / backend | `RedactionPresenter.fetch_deployed/2` queries PostgreSQL catalogs and carries `p.prosrc` into `function_source`. [VERIFIED: `lib/threadline/policy/redaction_presenter.ex:77-107`; quote: `p.prosrc AS function_source`] |
| Compare and report redaction policy | API / backend | — | `build_report/3` receives normalized config and deployed rows, parses a supported policy, computes a diff, and classifies the row. [VERIFIED: `lib/threadline/policy/redaction_presenter.ex:33-75,146-203,433-455`] |
| Regression proof | Test / build | — | Existing tests directly call the generator and `build_report/2`; the phase context requires these checks to stay database-free. [VERIFIED: `test/threadline/policy/redaction_presenter_test.exs:1-6,40-104`; `.planning/phases/269-redaction-inspection-correctness/269-CONTEXT.md:33-37`] |

## Project Constraints (from AGENTS.md)

- Keep capture and inspection in their existing layers: capture owns trigger-backed mutation recording; exploration/operations owns redaction inspection. [VERIFIED: `AGENTS.md:9-17`; quote: `Capture layer` and `Exploration/operations layer`]
- Preserve the host-owned Ecto migration and PostgreSQL trigger boundary. This phase does not alter generator or runtime capture behavior. [VERIFIED: `AGENTS.md:118-120`; quote: `Capture uses generated PostgreSQL triggers installed through host-owned Ecto migrations; preserve that trigger-backed boundary`; `.planning/REQUIREMENTS.md:13-15`]
- Prefer named `mix verify.*` / `mix ci.*` entrypoints and do not silently exclude work from the default test suite. For this database-free focused regression, keep the special no-app invocation explicit rather than changing default test setup. [VERIFIED: `AGENTS.md:49-53,107-109`; quotes: `mix verify.test` and `Honest default tests`]
- Keep planning references repository-relative and omit machine-specific paths and identifiers. [VERIFIED: `AGENTS.md:125-126,335-340`; quote: `Tracked planning artifacts use repository-relative links.`]

## Standard Stack

### Core

| Library / module | Version | Purpose | Why Standard |
|------------------|---------|---------|--------------|
| Elixir | Project floor `~> 1.15`; local runtime 1.17.3 on OTP 27 | Presenter, SQL generator, and test implementation | Existing project language and runtime; project declares `elixir: "~> 1.15"`. [VERIFIED: `mix.exs:36-44`; quote: `elixir: "~> 1.15"`; `elixir --version`] |
| ExUnit | Bundled with Elixir 1.17.3 | Database-free regression tests | The existing test file uses `ExUnit.Case`; `ExUnit.start/1` runs tests at VM termination. [VERIFIED: `test/threadline/policy/redaction_presenter_test.exs:1-2`; CITED: `https://hexdocs.pm/ex_unit/ExUnit.html#start/1`] |
| `Threadline.Capture.TriggerSQL` | In-repo | Source of real generated function definitions | Reuse existing global/per-table functions as parser fixtures; do not hand-author representative SQL. [VERIFIED: `lib/threadline/capture/trigger_sql.ex:22-89`] |
| `Threadline.Policy.RedactionPresenter` | In-repo | Parser and policy comparison owner | Keep parser correction at the current ownership boundary. [VERIFIED: `lib/threadline/policy/redaction_presenter.ex:1-6,192-203,225-234`] |

### Supporting

| Library / module | Version | Purpose | When to Use |
|------------------|---------|---------|-------------|
| `Threadline.Capture.RedactionPolicy` | In-repo | Validates exclusion/mask overlap and default placeholder | Keep generated fixtures within the canonical policy validator. [VERIFIED: `lib/threadline/capture/redaction_policy.ex:15-38`] |
| `Threadline.Capture.TriggerCaptureConfig` | In-repo | Normalizes configured table entries without a database call | Reuse when a test needs to prove config normalization; the parser regression itself can pass normalized map fixtures directly. [VERIFIED: `lib/threadline/capture/trigger_capture_config.ex:15-27,64-87`] |

### Alternatives Considered

No library or architecture alternatives are in scope. The phase decision locks the presenter parser and generated-trigger regressions, and the requirements exclude changes to generation, public interfaces, and dependencies. [VERIFIED: `.planning/STATE.md:57`; `.planning/REQUIREMENTS.md:13-15`]

**Installation:** None. This phase uses the existing project and test stack; no package is recommended. [VERIFIED: `.planning/REQUIREMENTS.md:13-15`; `mix.exs:43-46,84-89`]

## Package Legitimacy Audit

Not applicable: this research recommends only the existing in-repo modules and test stack; no new package is needed for the parser correction. [VERIFIED: `lib/threadline/policy/redaction_presenter.ex:1-6`; `test/threadline/policy/redaction_presenter_test.exs:1-6`; `.planning/REQUIREMENTS.md:13-15`]

## Architecture Patterns

### System Architecture Diagram

```mermaid
flowchart LR
  C[Configured exclusion policy] --> G[TriggerSQL generator]
  G --> D[Installed PL/pgSQL function]
  D --> P[PostgreSQL catalog p.prosrc]
  P --> R[RedactionPresenter parser]
  C --> R
  R --> X[Configured-versus-deployed diff]
  X --> S[Match, drift, or unreadable]
  G --> T[Generated function-body fixture]
  T --> R
```

This is the existing production and regression flow: the presenter reads `p.prosrc`, while the test can call the generator and presenter directly without a live catalog. [VERIFIED: `lib/threadline/policy/redaction_presenter.ex:77-107`; `.planning/phases/269-redaction-inspection-correctness/269-CONTEXT.md:7-24,27-37`]

### Recommended Project Structure

Keep implementation in `lib/threadline/policy/redaction_presenter.ex` and regression coverage in `test/threadline/policy/redaction_presenter_test.exs`; both are the existing owner files named by the phase context. A small private test helper may extract the PL/pgSQL body from generated DDL so `function_source` has the production `prosrc` shape. [VERIFIED: `.planning/phases/269-redaction-inspection-correctness/269-CONTEXT.md:27-42`; `lib/threadline/policy/redaction_presenter.ex:196-203`; `test/threadline/policy/redaction_presenter_test.exs:1-6`]

### Pattern 1: Compare repeated policy by branch

**What:** Keep the INSERT and UPDATE exclusion fragments separate while parsing, compare their normalized lists for equality, and use the agreed list as the deployed policy. [VERIFIED: `.planning/phases/269-redaction-inspection-correctness/269-CONTEXT.md:17-24,29-35`; `lib/threadline/capture/trigger_sql.ex:443-465,503-523,602-610`]

**When to use:** For Threadline-generated redacted function bodies, including global `install_function/1` and per-table `install_function_for_table/2`. Test per-table redaction with `store_changed_from` enabled and disabled. The zero-exclusion per-table case requires `store_changed_from: true` unless another redaction option is present; do not invent an unsupported empty-policy / disabled combination. The per-table generator chooses prior-value behavior separately from the redaction block. [VERIFIED: `lib/threadline/capture/trigger_sql.ex:22-35,54-89,407-418,443-465,478-523`; quote: `unless store_changed_from or exclude != [] or mask != []`; `.planning/phases/269-redaction-inspection-correctness/269-CONTEXT.md:17-24`]

**Example source seed:** Existing tests call `TriggerSQL.install_function_for_table("users", exclude: ["password_hash"], store_changed_from: true)` to generate fixture SQL. Use generated SQL, then pass the extracted function body to `build_report/2` so the test input mirrors the production `p.prosrc` value. [VERIFIED: `test/threadline/policy/redaction_presenter_test.exs:158-180`; quote: `TriggerSQL.install_function_for_table("users",` / `exclude: ["password_hash"],` / `store_changed_from: true`; `lib/threadline/policy/redaction_presenter.ex:77-105`]

### Anti-Patterns to Avoid

- **Do not globally deduplicate or pair by aggregate counts.** That can both reject correct multi-field policies and accept INSERT/UPDATE disagreement with a plausible total count. Compare branch-local field lists. [VERIFIED: `lib/threadline/policy/redaction_presenter.ex:225-234,352-375`; `.planning/phases/269-redaction-inspection-correctness/269-CONTEXT.md:21-35`]
- **Do not parse arbitrary PL/pgSQL as a general language.** Keep the accepted input to the generated Threadline shapes; unsupported, malformed, or ambiguous bodies must stay unreadable. [VERIFIED: `.planning/REQUIREMENTS.md:10`; `lib/threadline/policy/redaction_presenter.ex:192-223,236-285,352-385`]
- **Do not use the full `CREATE FUNCTION` wrapper as the only proof.** Production supplies the body from `p.prosrc`; current tests often place the full generator return value in `function_source`. Include a body-shaped fixture. [VERIFIED: `lib/threadline/policy/redaction_presenter.ex:77-105`; `test/threadline/policy/redaction_presenter_test.exs:40-104`]

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| General SQL / PL/pgSQL parser | A grammar for arbitrary function source | Narrow branch extraction for Threadline-generated bodies, preserving unreadable for unknown shapes | The presenter already validates Threadline name, language, shape, and redaction fragments; requirement 02 explicitly keeps unsupported definitions unreadable. [VERIFIED: `lib/threadline/policy/redaction_presenter.ex:192-223,225-234`; `.planning/REQUIREMENTS.md:10`] |
| Test database fixture for this parser bug | A catalog query or trigger execution | `TriggerSQL` output plus `RedactionPresenter.build_report/2` in the existing ExUnit module | Both operations are directly called in existing tests; the scoped evidence requires definition comparison only and prohibits shared port 5432. [VERIFIED: `test/threadline/policy/redaction_presenter_test.exs:40-104`; `.planning/phases/269-redaction-inspection-correctness/269-CONTEXT.md:7-15,33-37`] |

**Key insight:** The defect comes from losing branch identity before comparing repeated exclusion fragments. Keep the parser's safety posture and restore that lost structure at the presenter boundary. [VERIFIED: `lib/threadline/policy/redaction_presenter.ex:225-234,352-375`; `.planning/phases/269-redaction-inspection-correctness/269-CONTEXT.md:21-24`]

## Common Pitfalls

### Pitfall 1: Branch lists accidentally paired within each branch

**What goes wrong:** A valid two-field list is emitted once in INSERT and once in UPDATE, but the global scan sees adjacent entries from the same list and reports ambiguous repetition. [VERIFIED: `lib/threadline/capture/trigger_sql.ex:443-465,503-523,602-610`; `lib/threadline/policy/redaction_presenter.ex:225-234,352-375`]

**How to avoid:** Parse each branch separately and assert equal normalized fields before producing the deployed exclusion list. Include zero, one, and multiple distinct exclusions. [VERIFIED: `.planning/REQUIREMENTS.md:9`; `.planning/phases/269-redaction-inspection-correctness/269-CONTEXT.md:29-35`]

### Pitfall 2: A matching aggregate hides a branch mismatch

**What goes wrong:** A mutation that changes one UPDATE exclusion but leaves INSERT unchanged can keep the same number of fragments, so a count-only assertion can pass. [VERIFIED: `.planning/phases/269-redaction-inspection-correctness/269-CONTEXT.md:29-35`; `lib/threadline/capture/trigger_sql.ex:443-465,503-523`]

**How to avoid:** Start from a multi-field generated body, mutate only the UPDATE branch to a different field, keep branch cardinalities equal, and require unreadable. The test should demonstrate that it detects unequal lists rather than unequal counts. [VERIFIED: `.planning/phases/269-redaction-inspection-correctness/269-CONTEXT.md:29-35`]

### Pitfall 3: A naive `ELSE` split enters the nested changed-from branch

**What goes wrong:** With `store_changed_from` enabled, the per-table UPDATE arm contains its own `IF v_changed_fields IS NULL THEN ... ELSE ... END IF;`. Splitting function text at the first literal `ELSE` after INSERT can mistake this nested branch for the outer UPDATE arm. [VERIFIED: `lib/threadline/capture/trigger_sql.ex:407-418,443-465`; quote: `IF v_changed_fields IS NULL THEN` and `END IF;`]

**How to avoid:** Anchor extraction to the generator's outer `TG_OP` branches, or otherwise account for PL/pgSQL nesting. Exercise both per-table prior-value modes and both global/per-table generator forms. [VERIFIED: `lib/threadline/capture/trigger_sql.ex:407-418,443-465,478-523`; `.planning/phases/269-redaction-inspection-correctness/269-CONTEXT.md:17-24,29-35`]

### Pitfall 4: A focused `mix test` still boots PostgreSQL

**What goes wrong:** The root test helper calls `storage_up/1`, starts `Threadline.Test.Repo`, and runs migrations; a focused file selection still loads that helper. [VERIFIED: `test/test_helper.exs:1-3,37-63,70-90`]

**How to avoid:** Run the existing test module with `MIX_ENV=test mix run --no-start`, call `ExUnit.start()`, then require only the presenter test file. Mix's local help states `--no-start` starts neither the application nor its dependencies; ExUnit docs state `ExUnit.start/1` runs tests before VM termination. Keep PostgreSQL and shared port 5432 out of this proof. [CITED: `mix help run` (Mix 1.17.3); `https://hexdocs.pm/ex_unit/ExUnit.html#start/1`; VERIFIED: `.planning/phases/269-redaction-inspection-correctness/269-CONTEXT.md:33-37`]

### Pitfall 5: Fixing exclusion parsing weakens other parser guards

**What goes wrong:** A broader regex or source-wide `Enum.uniq` could make the new fixture pass while silently accepting malformed source, unsupported language, mask inconsistency, or a changed-from mask mismatch. [VERIFIED: `lib/threadline/policy/redaction_presenter.ex:192-223,236-285,352-385`; `test/threadline/policy/redaction_presenter_test.exs:182-298`]

**How to avoid:** Keep the existing malformed-name/shape/language, mask placeholder, changed-from, and ambiguous-fragment cases unreadable. Preserve the genuine configured-versus-deployed drift test as a distinct `:drift_detected` outcome. [VERIFIED: `test/threadline/policy/redaction_presenter_test.exs:106-218,221-298`; quote: `status: :drift_detected` and `status: :could_not_introspect`]

## Code Examples

The existing test pattern already generates SQL from a real policy rather than hand-authoring the fragment. Use the same invocation as a fixture seed, extract the PL/pgSQL function body, and pass the matching configured policy and deployed row to `build_report/2`. [VERIFIED: `test/threadline/policy/redaction_presenter_test.exs:158-180`; `lib/threadline/policy/redaction_presenter.ex:33-34,196-203`]

```elixir
TriggerSQL.install_function_for_table("users",
  exclude: ["password_hash"],
  store_changed_from: true
)
```

The production function body delimiter is emitted as `AS $threadline_trigger$` and closed with `$threadline_trigger$`; `fetch_deployed/2` uses the catalog body field rather than the surrounding DDL. [VERIFIED: `lib/threadline/capture/trigger_sql.ex:420-425,473-475`; quote: `AS $threadline_trigger$`; `lib/threadline/policy/redaction_presenter.ex:79-105`; quote: `p.prosrc AS function_source`]

## State of the Art

| Current behavior | Phase target | When | Impact |
|------------------|--------------|------|--------|
| Pair adjacent source occurrences across the whole function body. [VERIFIED: `lib/threadline/policy/redaction_presenter.ex:225-234,352-375`] | Compare INSERT and UPDATE exclusion lists independently, then preserve existing diff and unreadable classifications. [VERIFIED: `.planning/phases/269-redaction-inspection-correctness/269-CONTEXT.md:27-35`] | Phase 269 | Correct generated multi-field definitions match; real branch disagreement remains unreadable. |

**Deprecated/outdated:** None introduced. Do not change packages, generated SQL, or public APIs for this parser correction. [VERIFIED: `.planning/REQUIREMENTS.md:13-15`]

## Assumptions Log

| # | Claim | Section | Risk if Wrong |
|---|-------|---------|---------------|
| — | No unverified product, dependency, or compatibility claim is required; implementation guidance above is grounded in the current repository and installed Mix/ExUnit documentation. | — | — |

## Open Questions

No user decision is needed. The plan should choose the smallest branch-aware extraction that supports the two generated function forms while keeping unknown definitions unreadable. [VERIFIED: `.planning/phases/269-redaction-inspection-correctness/269-CONTEXT.md:27-37`; `.planning/REQUIREMENTS.md:10,13-15`]

## Environment Availability

| Dependency | Required By | Available | Version | Fallback |
|------------|-------------|-----------|---------|----------|
| Elixir / Mix | Focused ExUnit harness | ✓ | Elixir 1.17.3 / Mix 1.17.3, OTP 27 | — |
| PostgreSQL | Not required by the database-free comparison regression | Not probed | — | Do not start or probe shared port 5432; use generated definitions only. [VERIFIED: `.planning/phases/269-redaction-inspection-correctness/269-CONTEXT.md:33-37`] |

**Missing dependencies with no fallback:** None identified for this scope. [VERIFIED: `.planning/REQUIREMENTS.md:13-15`]

## Validation Architecture

Nyquist validation is enabled: `.planning/config.json` contains `"nyquist_validation": true`. [VERIFIED: `.planning/config.json:53`; quote: `"nyquist_validation": true`]

### Test Framework

| Property | Value |
|----------|-------|
| Framework | ExUnit, bundled with the project Elixir runtime. [VERIFIED: `test/threadline/policy/redaction_presenter_test.exs:1-2`] |
| Config file | Existing root `test/test_helper.exs`; do not load it for this isolated database-free regression. [VERIFIED: `test/test_helper.exs:1-3,37-63,70-90`] |
| Quick run command | `MIX_ENV=test mix run --no-start -e 'ExUnit.start(); Code.require_file("test/threadline/policy/redaction_presenter_test.exs")'` [CITED: `mix help run` (Mix 1.17.3); `https://hexdocs.pm/ex_unit/ExUnit.html#start/1`; VERIFIED: `test/threadline/policy/redaction_presenter_test.exs:1-6`] |
| Full suite command | `mix verify.test` is the canonical project entrypoint; it uses the root test setup and is outside the phase's database-free targeted proof. [VERIFIED: `AGENTS.md:49-53`; `test/test_helper.exs:37-63,70-90`] |

### Phase Requirements → Test Map

| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| `RED-INSPECT-01` | Full exclusion set matches across zero, one, or multiple exclusions for supported global/per-table generation forms and supported prior-value modes. [VERIFIED: `.planning/REQUIREMENTS.md:9`] | Unit | Focused no-app ExUnit command above | Yes; extend the existing presenter test module. [VERIFIED: `test/threadline/policy/redaction_presenter_test.exs:1-6`] |
| `RED-INSPECT-02` | Real configured/deployed differences remain drift; branch disagreement, malformed source, and unsupported language remain unreadable. [VERIFIED: `.planning/REQUIREMENTS.md:10`] | Unit | Focused no-app ExUnit command above | Existing drift and unreadable controls; add a multi-field branch-disagreement control. [VERIFIED: `test/threadline/policy/redaction_presenter_test.exs:106-218,221-298`] |
| `RED-INSPECT-03` | Regression uses Threadline-generated function bodies and runs without PostgreSQL. [VERIFIED: `.planning/REQUIREMENTS.md:11`] | Unit | Focused no-app ExUnit command above | Existing file; make fixture body-shaped like catalog `p.prosrc`. [VERIFIED: `test/threadline/policy/redaction_presenter_test.exs:1-6`; `lib/threadline/policy/redaction_presenter.ex:79-105`] |

### Sampling Rate

- **Per task commit:** Focused no-app presenter ExUnit command.
- **Per wave merge:** Same focused regression; use `mix verify.format` for formatting. [VERIFIED: `AGENTS.md:44-53`; quote: `mix verify.format`]
- **Phase gate:** Focused regression must demonstrate match, drift, and unreadable outcomes without app startup or PostgreSQL. [VERIFIED: `.planning/REQUIREMENTS.md:9-11`; `.planning/phases/269-redaction-inspection-correctness/269-CONTEXT.md:33-37`]

### Wave 0 Gaps

- Add a test-only helper to derive a body-shaped fixture from generated DDL.
- Add the zero / one / multiple exclusion matrix for supported generator forms, genuine drift using generated SQL, and a branch-disagreement mutation with equal branch field counts.
- No new test framework or package is needed. [VERIFIED: `test/threadline/policy/redaction_presenter_test.exs:1-6`; `.planning/REQUIREMENTS.md:13-15`]

## Security Domain

The phase affects operator trust in whether deployed exclusion rules match configuration. A false match could hide an installed-definition drift; parser uncertainty must remain `:could_not_introspect`. This is an inspection correctness risk, not evidence that trigger capture failed. [VERIFIED: `.planning/REQUIREMENTS.md:9-15`; `.planning/phases/269-redaction-inspection-correctness/269-CONTEXT.md:15-24`; `lib/threadline/policy/redaction_presenter.ex:146-188`]

### Applicable ASVS Categories

| ASVS Category | Applies | Standard Control |
|---------------|---------|-----------------|
| V2 Authentication | No | No authentication behavior changes in scope. [VERIFIED: `.planning/REQUIREMENTS.md:13-15`] |
| V3 Session Management | No | No session behavior changes in scope. [VERIFIED: `.planning/REQUIREMENTS.md:13-15`] |
| V4 Access Control | No | No authorization behavior changes in scope. [VERIFIED: `.planning/REQUIREMENTS.md:13-15`] |
| V5 Input Validation | Yes | Preserve strict accepted-source guards and fail unreadable on malformed, ambiguous, or unsupported definitions. [VERIFIED: `lib/threadline/policy/redaction_presenter.ex:192-223,225-234,236-285,352-385`; `.planning/REQUIREMENTS.md:10`] |
| V6 Cryptography | No | No cryptographic behavior changes in scope. [VERIFIED: `.planning/REQUIREMENTS.md:13-15`] |

### Known Threat Patterns for Elixir parser / PostgreSQL catalog inspection

| Pattern | STRIDE | Standard Mitigation |
|---------|--------|---------------------|
| Parser accepts only part of a repeated redaction policy and reports a false match | Tampering / information disclosure confidence | Compare per-branch exclusion lists; return unreadable when the branches disagree; preserve real drift diff. [VERIFIED: `.planning/phases/269-redaction-inspection-correctness/269-CONTEXT.md:27-35`; `.planning/REQUIREMENTS.md:9-10`] |

## Sources

### Primary (HIGH confidence)

- `.planning/phases/269-redaction-inspection-correctness/269-CONTEXT.md` — reproduction, branch-level constraint, owner files, database-free and port boundaries.
- `.planning/REQUIREMENTS.md` — exact requirement and scope boundary.
- `lib/threadline/policy/redaction_presenter.ex` — production catalog read, parser guards, occurrence bucketing, and drift comparison.
- `lib/threadline/capture/trigger_sql.ex` — supported global/per-table generated forms and INSERT/UPDATE emission.
- `test/threadline/policy/redaction_presenter_test.exs` and `test/test_helper.exs` — current control coverage and root database setup.
- `AGENTS.md`, `.planning/STATE.md`, `.planning/config.json`, `mix.exs` — project constraints, phase decision, validation setting, and runtime floor.

### Secondary (MEDIUM confidence)

- `mix help run` on Mix 1.17.3 — confirms `--no-start` suppresses starting the application and dependencies.
- ExUnit `start/1` documentation: https://hexdocs.pm/ex_unit/ExUnit.html#start/1 — confirms automatic test execution at VM termination.

### Tertiary (LOW confidence)

- None.

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH — current runtime and project Elixir floor were checked directly.
- Architecture: HIGH — production source and generator branches were read this session.
- Pitfalls: HIGH — the reproduction and current parser/test guards were confirmed against source.

**Research date:** 2026-12-05  
**Valid until:** 2027-01-04; codebase behavior is stable until relevant parser or generator changes.
