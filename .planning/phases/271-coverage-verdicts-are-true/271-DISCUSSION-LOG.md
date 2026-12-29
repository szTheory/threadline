# Phase 271: Coverage Verdicts Are True - Discussion Log

> Audit trail only. Decisions are in `271-CONTEXT.md`.

**Date:** 2026-12-29
**Mode:** Autonomous smart discuss. No maintainer questions.

**Method note:** `prompts/discuss-fanout-method.md` asks for one researcher per decision cluster. This run was a single agent with no way to spawn researchers, so there was no parallel fan-out and no web research. Evidence is source reading, plus reproductions and timings on a throwaway PostgreSQL 16 bound to `127.0.0.1:5433` (stopped and removed afterwards).

## Where the shared verdict lives (D-01 to D-04)

| Option | Description | Selected |
|--------|-------------|----------|
| New hidden `Health.Verdict` | Pure combination of coverage and findings, used by every surface | yes |
| Fold findings into `trigger_coverage/1` | One function, but changes a public meaning | |
| Extend `Coverage.Snapshot` only | Mix task would depend on the operator surface; layer contract forbids it | |
| Each surface combines on its own | Smallest diffs; recreates the disagreement | |

**Adversarial pass:** a new module could drift from `trigger_coverage/1`. It composes that function and does not repeat its queries, and one matrix test covers all consumers.

## Public `trigger_coverage/1` (D-05, D-06)

| Option | Description | Selected |
|--------|-------------|----------|
| Keep three statuses; fix the exclusion set and scope | Compatible | yes |
| Add `:needs_fix` | Breaks exhaustive matches | |
| Return `:uncovered` for faulty tables | Wrong remediation; changes continuity checks | |
| Exclude Threadline names in every schema | Simpler; hides host tables and allows a false Ready | |

## `verify_coverage` output and exit (D-07 to D-09)

| Option | Description | Selected |
|--------|-------------|----------|
| Shared states and result line; exit stays positive-list | Compatible | yes |
| Exit 1 whenever the schema is not Ready | Literal reading of "agree"; turns green CI red; needs a major | |
| Add an opt-in strict flag now | New surface no requirement asks for | deferred |
| Also fail on unlisted error findings | Breaks the documented `NOT GATED` contract | |

**Adversarial pass:** exit 0 beside "Not ready" can look like disagreement. The output must say which tables are not gated and why.

## Header cost (D-10)

| Option | Description | Selected |
|--------|-------------|----------|
| Full verdict on each poll | 6 to 15 ms measured for findings | yes |
| Cheap coverage-only header | Header could say Ready while the page says Not ready | |
| Shared cache process | New moving part and staleness for no measured need | |
| Findings only on the Coverage page | Same disagreement | |

## Failure and stale display (D-11, D-12)

| Option | Description | Selected |
|--------|-------------|----------|
| "Couldn't check"; keep last rows with schema and time | Honest and keeps context | yes |
| Drop all old rows on failure | Simplest; loses what the operator was reading | |
| Keep the old badge with a warning banner (today) | Says Ready when the check failed; violates COV-04 | |

## Mixed-case schemas (D-13 to D-15)

| Option | Description | Selected |
|--------|-------------|----------|
| Exact bind-parameter existence check | Every existing schema opens; no interpolation | yes |
| Widen regex to the identifier rule and filter the selector | Stricter input; silently hides schemas such as `my-schema` | |
| Lowercase the input | Opens the wrong schema or none | |
| Quote and interpolate | Unnecessary injection surface | |

**Adversarial pass:** looser input reaches rendering and copyable commands. HEEx escapes rendering; D-14 covers commands; identifier validation for SQL and DDL is untouched.

## Authorization (D-16 to D-18)

| Option | Description | Selected |
|--------|-------------|----------|
| Timeline reads the gated on_mount snapshot | No second query, gate applies automatically | yes |
| Gate Timeline's own query | Works; keeps a duplicate query | |
| Suggest from `audit_changes` or host `:schemas` when denied | Extra cost or new behavior to keep a hint | |
| Also hide saved coverage results and Redaction without coverage permission | Changes what two other permissions grant | |

## Claude's Discretion

Module internals, caption sentences, and the interim "Needs a fix" row layout.

## Judgement calls to surface

1. `verify_coverage` exit status does not follow the schema result (D-07).
2. Header and badge wording changes (D-12).
3. Saved coverage results stay visible under the Results permission (D-18).
