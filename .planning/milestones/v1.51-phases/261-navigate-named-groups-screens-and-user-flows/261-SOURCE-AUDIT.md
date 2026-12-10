# Phase 261 — Source Coverage and Planning Decisions

Status: all in-scope source items are planned. This is a planning audit, not implementation or runtime acceptance.

## Source audit

| SOURCE | ID | Feature / constraint | Plans | Status | Notes |
| --- | --- | --- | --- | --- | --- |
| GOAL | G1 | Complete migrated native hierarchy and truthful source/state/live references | 01–09 | COVERED | Final real-tree, link and owner acceptance in 09. |
| GOAL | G2 | One review purpose per entry; old gallery navigation reconciled | 03–09 | COVERED | Guides nest under Components; duplicate galleries retire only after replacement coverage. |
| GOAL | G3 | Named groups, supported screens and independent states | 05–08 | COVERED | Six groups; nine Export states; nine Retention states; one Coverage state; one Acme excerpt. |
| GOAL | G4 | Existing Acme flow, explicit omissions and mounted owners | 08–09 | COVERED | Ordered canonical steps, actor, correlation, three fixture refs and four proof refs. |
| GOAL | G5 | Existing automated owners and current-source visual acceptance | 01, 09 | COVERED | ExUnit, Playwright, coupled Node inventory checks and focused root boundary. |
| REQ | CAT-01 | Six-level nested catalog and one purpose per entry | 01–05, 08–09 | COVERED | Exact roots: Foundations, Components, States, Groups, Screens, User Flows. |
| REQ | CAT-03 | Named assemblies, screen/state pages and flow overview | 05–09 | COVERED | Existing fixture cases are preserved individually. |
| REQ | TRACE-01 | Sole canonical inventory, current story/anchor/source/proof links | 01–09 | COVERED | Existing resource, route and scenario records updated in place. |
| REQ | LIVE-01 | Deterministic static/shared-renderer examples; mounted owners retain behavior | 01, 03–09 | COVERED | No auth, DB, routing, refresh, download, focus or mutation simulation. |
| REQ | VERIFY-01 | Existing contracts/browser owners and source-bound responsive evidence | 01–09 | COVERED | No new CI lane, package or harness. |
| RESEARCH | R1 | Actual pinned scanner check before migration; exact .index.exs suffix | 01–02, 05, 08–09 | COVERED | Use _.index.exs. Actual current-tree discovery and runtime Button navigation lead execution. |
| RESEARCH | R2 | Native folder ordering uses child folder_index metadata | 01–02, 05, 08–09 | COVERED | Root entry/1 cannot be credited for ordering FolderEntry values. |
| RESEARCH | R3 | PageBehaviour has no variations; separate page per operation scene | 06–07 | COVERED | ordinary, empty, loading, error, denied, partial, zero, many, long_text for each screen. |
| RESEARCH | R4 | Six allowlisted group fixture owners and deduplication | 05 | COVERED | toolbar, detail_header, data_panel, modal_destructive, offline, permission_denied. |
| RESEARCH | R5 | Shared production renderers and unchanged fixture functions | 05–08 | COVERED | Preserve counts, absent values, status meaning and normal/stress distinctions. |
| RESEARCH | R6 | Coverage tracked-ready verdict and expected schema_migrations gap | 08–09 | COVERED | Component-level verdict stays; 320/375 first view remains required. |
| RESEARCH | R7 | Acme seeded DB/action proofs distinct from mounted/synthetic journey proof | 08–09 | COVERED | No new runtime receipt is inferred from a locator. |
| RESEARCH | R8 | Native docs outside .threadline-ui; approved brand/native chrome | 01–09 | COVERED | Production previews only; no new shell controls or product styling. |
| RESEARCH | R9 | Update actual route/source/fixture/proof references with moves/splits | 01–09 | COVERED | Existing source/browser inventories and coupled Node owner use canonical relationships. |
| RESEARCH | R10 | Recompile/restart after moves; caches are derived, no persisted migration | 01–09 | COVERED | Task-owned app only; no package reinstall, schema or service patch. |
| RESEARCH | R11 | Isolated background checks, fresh partitions, preserved stops | 01–09 | COVERED | PostgreSQL 5433/app 4231; shared 5432/4100 stay stopped; root historical suite remains out of scope. |
| RESEARCH | R12 | Native links, narrow wrapping, evidence identity, negative controls | 01, 03–09 | COVERED | 320/375/1280 CSS px, 100% zoom, both native shell modes/product themes. |
| RESEARCH | R13 | Scoped STRIDE and preserved dev/test boundary, no installs | 01–09 | COVERED | Unique phase threat IDs; reserved SC row repeated by design. |
| CONTEXT | D-01 | Native six-level hierarchy and one review purpose | 01–05, 08–09 | COVERED | Actual discovery, not a parallel helper glob, proves the tree. |
| CONTEXT | D-02 | Six focused groups; deduplicate galleries; flow plus separate excerpt | 05, 08–09 | COVERED | All existing meaning retained by production responsibility. |
| CONTEXT | D-03 | Four supported screen areas; separate Export/Retention states | 06–09 | COVERED | Coverage remains one tracked-ready fixture and its separate component story. |
| CONTEXT | D-04 | Canonical Acme step/actor/fixture/proof overview and honest limits | 04–09 | COVERED | Documentation-only flow; no invented screens or mounted behavior. |
| CONTEXT | D-05 | Existing operator-journey-inventory.json remains sole relationship map | 01–09 | COVERED | No new catalog/job/scenario/actor/fixture identity system. |
| CONTEXT | D-06 | Native Storybook documentation and production-only themed previews | 01–09 | COVERED | Approved brand and recognizable shell preserved. |
| CONTEXT | D-07 | Existing automated owners, current evidence, isolated services/stops | 01–09 | COVERED | Every task has automated verification; scoped browser gate per wave. |

Deferred future catalog expansion, the unrelated local PostgreSQL todo, other-phase requirements, release/publication, milestone closeout and product behavior changes are exclusions, not missing source items.

## Dependency and file-ownership graph

All plans are sequential: 261-01 → 261-02 → 261-03 → 261-04 → 261-05 → 261-06 → 261-07 → 261-08 → 261-09. Wave equals plan number. Canonical inventory and existing source/browser contract ownership couple the slices; no same-wave shared-file work is proposed.

Nine plans are needed to honor the hard five-authored-file task limit while preserving every named source move, eighteen independent operation pages and coupled verification owners. The parent clarified that five plans was a target, not a cap. Every plan has three bounded tasks; no task exceeds five files. This is one approved Phase261, not new phase scope. Plans 01, 02, 05, 06, 07, 08 and 09 now account explicitly for their respective 12/13/12/11/11/10/14 declared paths: rename pairs, required independent state pages, retirements and reused verification/inventory owners. Their calibrated 51,000–90,000-token estimates remain below the 100,000-token half-context target; task sizes and sequential wave ownership are unchanged.

| Plan | Needs | Creates / changes |
| --- | --- | --- |
| 01 | Completed Phase260; pinned installed package and existing owners | Current-tree scanner/runtime proof; canonical contract resolution; root/Components/Actions/Data native metadata. |
| 02 | Proven scanner and source-resolution pattern | Display/Forms/Page/Overlays/Foundations/States native metadata. |
| 03 | Existing component stories and canonical references | Three retained documentation guides under Components. |
| 04 | Overlay guide/variation owners | Overlay guide plus Modal/Drawer in Components. |
| 05 | Fixture group allowlist and current guides | Six group pages and one owner per composition. |
| 06 | Current Export fixture/renderer and generic browser owner | Nine focused Export scene pages. |
| 07 | Current Retention fixture/renderer and generic browser owner | Nine focused Retention scene pages. |
| 08 | Canonical Acme scenario and migrated states | Coverage screen, Acme excerpt, native flow docs and final root index metadata. |
| 09 | All replacement entries | Empty legacy branch retirement, final exact taxonomy, reference reconciliation and current-source acceptance. |

## Discovery, capability and assumption checkpoints

- Discovery: Level 1, verified against the exact installed PhoenixStorybook 1.2.0 source and existing source-backed patterns. Research's two questions are resolved into explicit plans: 261-01-01/02 own scanner/runtime discovery and suffix alignment; 261-08-03 owns the inventory/mounted-source Acme omission list. Actual runtime discovery and flow content acceptance remain pending execution; planning does not claim they have run.
- API coverage: deterministic detectApiIntegration over the Phase261 roadmap section plus CONTEXT returned detected=false and signals=[]. [COVERAGE](COVERAGE.md) records no external API integration.
- Assumption delta: **no-change**. The detector returned wording signals for “second competing registry,” “alongside,” “another” and discretionary “choose.” These refer to prohibiting duplicate registries, updating existing references, and choosing private filenames. They do not add a new registry or domain identity. Existing job/scenario/actor/fixture IDs remain authoritative; ordinary sourceRef relationships extend the same inventory.
- Schema push: **not applicable**. No schema, migration, ORM, database logic or package installation is planned.
- User setup: none. All local service/check setup is agent-owned within the existing approved isolation and stop limits.
- Review boundary: independent plan/code/security/UI review belongs to the parent. No routine human verification or intermediate feedback pause is inserted. Phase261 completion does not authorize closeout, push or publication.

## Grounded verification

The example source/route files, root package boundary file, root mix alias, example E2E package and installed tsx entrypoint were checked in the active worktree. Reuse the prior working command shapes with Phase261's fresh partition/capture variables. The draft validation's browser command ran the root-only alias from the example directory; planned commands correct it to repository root. No textual grep/count gate is authored; acceptance uses executable owners and rejects zero selected tests. New Phase261 browser titles are created in 261-01-01 before dependent commands select them.

## Planning validation results

- All nine plans pass GSD plan frontmatter and XML structure validation with no warnings; all have three tasks, complete output tails and at most five authored files per task.
- The deterministic decision gate covers all seven locked decisions. All five phase requirement IDs appear in the plan set.
- All 33 task-level verify commands have explicit failing directions. The generic command-path detector classifies the Mix/shell forms as not applicable, with no blocker or warning; the actual root/example manifests, requested test paths and installed tsx entrypoint were checked separately.
- API coverage and UI planning gates pass. ROADMAP validation reports no warnings. Planning whitespace checks pass.
- The GSD roadmap/state writers were used. The repository-specific state block was hand-corrected afterward: 13/22 plans executed, 2/3 phases accepted, Phase261 planned with no implementation started. No existing stop, archive flag or authority boundary changed.

Planning creates no implementation, browser receipt or test pass. Task/wave commands remain pending execution; independent semantic plan review belongs to the parent.

