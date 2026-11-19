# Phase 259 source coverage and execution order

Use the accepted [milestone research](../../research/2026-11-17-storybook-catalog-architecture.md), [pattern map](259-PATTERNS.md), [approved UI contract](259-UI-SPEC.md), current roadmap, requirements and state. The phase-specific researcher was stopped after a prolonged run and produced no artifact. No new findings or CONTEXT decision IDs are invented. Discovery is Level 1: pinned PhoenixStorybook 1.2.0 native docs/templates/variations and existing source/test owners, with no new dependency or integration.

## Multi-source coverage audit

| Source | ID | Required outcome or constraint | Plan | Status |
| --- | --- | --- | --- | --- |
| GOAL | Phase 259 | Distinguish documentation/product UI throughout the catalog; promptly see Coverage on narrow screens | 01–04 | COVERED |
| REQ | META-01 | Native purpose/limitations/route/job/fixture/provenance outside every theme wrapper in all fourteen stories | 01–04 | COVERED |
| REQ | COVERAGE-01 | Initial 320/375 verdict, accessible native context and explicit approved type metrics | 01; final refresh 04 | COVERED |
| RESEARCH | Native documentation | Concise doc and native variation description/note; recognizable shell | 01–04 | COVERED |
| RESEARCH | Product boundary | Faithful production components/compositions only inside themed previews | 01–04 | COVERED |
| RESEARCH | Existing traceability | Preserve canonical inventory identities and source/proof locator; no parallel registry | 01–04 | COVERED |
| RESEARCH | Static/live distinction | Mounted owners retain auth, DB/query/routing/refresh/download/focus/mutation claims | 01–04 | COVERED |
| RESEARCH | Native template | Existing Modal/Drawer establish component documentation/variation convention for Phase 260 | 02 | COVERED |
| CONTEXT | None | No CONTEXT.md; current roadmap/state and approved UI contract provide authority | 01–04 | COVERED; no invented decisions |
| UI-SPEC | Coverage content | Approved summary; ordinary tracked-ready fixture; shared verdict; exact 3/0/1 counts | 01 | COVERED |
| UI-SPEC | Heading | Familjen 28px/600/1.2/-0.01em; retained narrow clamp/wrap; scoped correction | 01 | COVERED |
| UI-SPEC | Responsive proof | 320x900/375x900 at top, both native modes, dark product, source/assets/fonts/scale/zoom identity and no clipping/overflow | 01; refresh 04 | COVERED |
| UI-SPEC | Design system | No shell reset/recolor; preserve type/theme/spacing and production CSS owners | 01–04 | COVERED |
| ROADMAP | Verification ownership | Update ExUnit/browser/coupled semantic heading owners with markup; retain mounted Coverage | 01–04 | COVERED |
| STATE | Safety/history | Isolated supported DB; no shared 5432, renewed consumed window, full-root green claim or v1.50 rewrite | 01–04 | COVERED |

Native family splitting, separately navigable screen states, nested hierarchy and final whole-milestone traceability belong to Phases 260/261. These are explicit phase exclusions, not missing items. Preserve existing supported samples here.

## Current fourteen-story ownership

Paths are relative to `examples/threadline_phoenix/storybook/`.

| Story | Plan/task |
| --- | --- |
| operations/coverage_readiness.story.exs | 01/1–2 |
| overlays/modal.story.exs | 02/1 |
| overlays/drawer.story.exs | 02/1 |
| foundations/index.story.exs | 03/1 |
| primitives/button.story.exs | 03/1 |
| forms/field.story.exs | 03/1 |
| states/data_state.story.exs | 03/2 |
| data_display/data_table.story.exs | 03/2 |
| overlays/disclosures.story.exs | 03/2 |
| groups/operator_groups.story.exs | 04/1 |
| patterns/operator_patterns.story.exs | 04/1 |
| patterns/acme_4521_transaction.story.exs | 04/1 |
| operations/exports.story.exs | 04/2 |
| operations/retention.story.exs | 04/2 |

## Dependency graph

| Plan | Needs | Creates | Wave | Checkpoint |
| --- | --- | --- | --- | --- |
| 01 | Approved contract, current shared renderer/fixture and tests | Coverage tracer, typography, Phase 259 browser custody | 1 | None |
| 02 | Proven boundary and receipt helpers | Native component template plus two migrated overlay stories | 2 | None |
| 03 | Proven native component template and shared test owners | Six migrated foundational/component stories | 3 | None |
| 04 | Earlier migrated stories and known final helper callers | Five migrated stories, retired annotation helper, whole-catalog acceptance | 4 | None |

Shared ExUnit/Playwright owners force sequential waves. The scope revision separates the single indivisible Modal/Drawer tracer (four files) from the two foundational/component expansion tasks (eight distinct files); existing task actions and fourteen-story coverage are preserved. Each task changes at most five files and includes affected assertions with its user-visible slice. Authorized decomposition needs no confirmation. Parent owns independent review assignment/results and phase acceptance.

Estimates apply current calibration factor 3 from seven samples, confidence high: raw 15,000/6,000/10,000/14,000; calibrated 45,000/18,000/30,000/42,000 tokens. These are projections, not actual usage.

## Verification grounding

Root `mix.exs` defines the cited format/hygiene/test/browser aliases. The browser alias forwards selected spec/project/grep arguments to existing `e2e/run-e2e.sh`. Selected example tests exist under the example project; the root-relative subshell uses its `mix test` because `mix verify.example` does not forward selected file arguments. The existing semantic owner is `e2e/support/operator-route-evidence.test.ts`, run by local tsx. Tasks explicitly create Drawer/Disclosures/Acme representative case titles before using them. Phase 259 capture variables/target are created before use and never reuse historical evidence destinations. Runtime preflight and dedicated database setup precede managed background checks. Planning itself launches no database and runs no product tests.
