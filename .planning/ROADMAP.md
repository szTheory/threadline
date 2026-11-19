# Roadmap: Threadline

## Milestones

- [x] **v1.48 Threadline Admin: brand and complete journeys** — Completed and closed; six phases (248–253), 34/34 requirements. [Archive](milestones/v1.48-ROADMAP.md), [audit](milestones/v1.48-MILESTONE-AUDIT.md), [closeout](milestones/v1.48-CLOSEOUT.md).
- [x] **v1.49 Storybook-led Core Investigation UI** — Completed 2026-11-16; three phases (254–256), 7/7 requirements. [Archive](milestones/v1.49-ROADMAP.md), [audit](milestones/v1.49-MILESTONE-AUDIT.md).
- [x] **v1.50 Storybook Brand Foundation and Coverage Readiness** — Archived 2026-11-17; two phases, five plans, 6/6 requirements. Audit `tech_debt`, closeout `override_closeout`; Phase 258 product score 5/5 and canonical `human_needed` status with six unresolved flags remain in the archive. [Archive](milestones/v1.50-ROADMAP.md), [requirements](milestones/v1.50-REQUIREMENTS.md), [audit](milestones/v1.50-MILESTONE-AUDIT.md).
- [ ] **v1.51 PhoenixStorybook Catalog Structure and Granularity** — Selected from the 2026-11-17 maintainer review; three phases (259–261), eight requirements. This is a local planning milestone, not a package release.

Earlier milestones and their archives are recorded in [MILESTONES](MILESTONES.md).

## Overview

Make PhoenixStorybook useful at the level being reviewed: one production component with meaningful variations, one named component group, one supported screen/state, or one user flow. Keep Storybook's explanatory copy and fixture metadata in PhoenixStorybook's own presentation and reserve Threadline styling for actual Threadline UI. Migrate all 14 existing authored stories through these levels without losing their examples, shared source ownership, or canonical job/state/fixture/proof links.

The maintainer requested this systematic pass after reviewing Coverage, States, Primitives, and Disclosures on 2026-11-17 and authorized ordinary GSD planning, implementation, tests, and review to continue without routine confirmation. The [eight requirements](REQUIREMENTS.md), [catalog research](research/2026-11-17-storybook-catalog-architecture.md), [canonical journey inventory](../examples/threadline_phoenix/e2e/support/operator-journey-inventory.json), [approved brand](../brand/BRAND.md), and [research and verification policy](conventions/research-verification-and-efficiency.md) govern this milestone.

## Phases

Numbering continues after archived Phase 258.

- [x] **Phase 259: Separate Storybook Notes from Product Previews** - Review actual Threadline UI with native Storybook documentation and a promptly visible Coverage verdict. (completed 2026-11-17)
- [x] **Phase 260: Browse Individual Components and Meaningful Variations** - Inspect each existing component family and its meaningful states in focused native component stories.
- [ ] **Phase 261: Navigate Named Groups, Screens, and User Flows** - Browse coherent higher-level examples and follow their canonical job/state/proof relationships through the finished catalog.

## Phase Details

### Phase 259: Separate Storybook Notes from Product Previews

**Goal**: Maintainers can distinguish Storybook documentation from actual Threadline UI throughout the current catalog, and see Coverage's production verdict promptly on narrow screens.
**Depends on**: Nothing in this milestone; v1.50 is archived and its requested review is complete.
**Requirements**: META-01, COVERAGE-01
**Success Criteria** (what must be TRUE):
  1. Across all 14 current stories, purpose, limitations, route/job/fixture references, provenance, and static-example caveats use PhoenixStorybook presentation outside `.threadline-ui`; only actual Threadline components/compositions occupy the themed preview.
  2. Coverage's actual readiness verdict is visible in the initial review view at 320px and 375px under recorded viewport, zoom, theme, and Storybook-shell conditions; concise contextual notes remain accessible without a wall of text ahead of it.
  3. A reviewer can inspect Coverage's shared production heading with approved explicit size, weight, line height, and tracking, and can still distinguish its supplied static fixture from live database inspection.
  4. The annotation convention uses PhoenixStorybook 1.2.0's existing documentation/variation facilities and preserves its recognizable chrome in both Storybook color modes.
**Plans**: 4/4 plans complete
**UI hint**: yes

Plans:
**Wave 1**
- [x] 259-01-PLAN.md — Prove Coverage's native notes, narrow first view and explicit production heading metrics.

**Wave 2** *(blocked on Wave 1 completion)*
- [x] 259-02-PLAN.md — Prove native Modal/Drawer component notes and isolated previews with existing contracts.

**Wave 3** *(blocked on Wave 2 completion)*
- [x] 259-03-PLAN.md — Migrate the six foundational/component stories and their existing contracts.

**Wave 4** *(blocked on Wave 3 completion)*
- [x] 259-04-PLAN.md — Finish five higher-level stories and verify the fourteen-story boundary without hierarchy changes.

**Cross-cutting constraints:** <!-- gsd:generated -->
- PhoenixStorybook chrome, navigation and color-mode controls remain native and recognizable.

**Planning constraints**: Introduce one example-owned convention rather than global CSS resets. Inspect brand parity/font owners before any shared type correction. Capture current reported surfaces before edits when a matched comparison is claimed. Establish the reusable native component template needed by Phase 260. Update affected existing contracts alongside markup; each phase runs its own focused acceptance, so Phase 261 is not a substitute for verifying earlier changes.

### Phase 260: Browse Individual Components and Meaningful Variations

**Goal**: Maintainers can open one existing production component at a time and inspect or link to each meaningful variant/state without unrelated UI mixed into the same showcase.
**Depends on**: Phase 259
**Requirements**: CAT-02
**Success Criteria** (what must be TRUE):
  1. Every existing component family across the 14 current stories has its own browsable native component story, or an explicit source-backed rationale for using a focused composition/documentation entry instead. This includes the Primitives, Forms, States, Data Display, Disclosures, Modal, Drawer, and Foundations samples plus any component currently visible only inside a group or screen example.
  2. Meaningful variants, including disabled, empty, permission, loading, stale, unavailable, error, redacted, pruned, null, pagination, and timezone boundaries where applicable, have distinct stable variation IDs and individually inspectable descriptions, notes, and anchors.
  3. Opening a button, field, table, or disclosure component shows only that component and the minimal context required to use it. Semantic state families are independently discoverable; the broad mixed Primitives, Data-state, Forms, Data Display, and Disclosures galleries no longer serve as their sole review surface.
  4. Examples reuse current production functions and deterministic ordinary/stress fixture owners, retain required labels/roles and isolated overlay controls, and avoid an exhaustive theme/state/data cross product or duplicate component definitions.
**Plans**: 9 plans
**UI hint**: yes

Plans:
**Wave 1**
- [x] 260-01-PLAN.md — Prove focused Action stories end to end.

**Wave 2** *(blocked on Wave 1 completion)*
- [x] 260-02-PLAN.md — Browse display signals and containers separately.

**Wave 3** *(blocked on Wave 2 completion)*
- [x] 260-03-PLAN.md — Browse exact values and focused foundation guidance.

**Wave 4** *(blocked on Wave 3 completion)*
- [x] 260-04-PLAN.md — Browse page controls one owner at a time.

**Wave 5** *(blocked on Wave 4 completion)*
- [x] 260-05-PLAN.md — Browse form fields and associated messages.

**Wave 6** *(blocked on Wave 5 completion)*
- [x] 260-06-PLAN.md — Finish form controls and separate data containers.

**Wave 7** *(blocked on Wave 6 completion)*
- [x] 260-07-PLAN.md — Browse data state components and semantic families.

**Wave 8** *(blocked on Wave 7 completion)*
- [x] 260-08-PLAN.md — Complete semantic states and isolate transient indicators.

**Wave 9** *(blocked on Wave 8 completion)*
- [x] 260-09-PLAN.md — Isolate disclosures and finish component reconciliation.

**Cross-cutting constraints:** <!-- gsd:generated -->
- Each meaningful supported variation has a stable native ID, specific description and real deep-link anchor; exact production function ownership is checked.
- Catalog notes, fixture provenance and operational limitations remain native PhoenixStorybook content outside the themed product preview.
- Changed stories retain accurate production semantics and deterministic fixture values at 320px, 375px and 1280px in both native shell modes.

**Planning constraints**: This is a substantial standalone delivery boundary despite its one umbrella requirement. Use native `%Variation{}` and groups only for related axes; do not put every value in the sidebar. Foundations remain maintainers' documentation with individually focused real component samples. Preserve required component coverage by migrating assertions to actual new owners, not by weakening checks or counting source markers in unrelated stories. Update changed links/proof owners incrementally, with final whole-catalog reconciliation in Phase 261.

### Phase 261: Navigate Named Groups, Screens, and User Flows

**Goal**: Maintainers can navigate the complete migrated catalog from components through named groups, supported screens/areas and flows, with truthful source, state, and live-behavior references.
**Depends on**: Phase 260
**Requirements**: CAT-01, CAT-03, TRACE-01, LIVE-01, VERIFY-01
**Success Criteria** (what must be TRUE):
  1. Labeled nested navigation makes Foundations, individual Components/States, named Groups, supported Screens/Areas, and User Flows discoverable as distinct review levels. Each catalog entry has one clear purpose, and old broad-gallery links are updated or deliberately resolve to focused replacement guidance.
  2. Each current recurring group/pattern is separately reviewable by name. Coverage, Exports, Retention, and the Acme #4521 Transaction excerpt retain faithful production renderers, with independent screen states separately addressable rather than all displayed at once.
  3. The existing Acme #4521 investigation is discoverable as a flow overview with its supported steps, actors, fixtures, and links to appropriate screen entries or documented mounted owners; the catalog explicitly identifies excerpts and unrepresented screens rather than inventing a full static implementation.
  4. The existing journey inventory links reorganized story routes/anchors to their job, route, scenario, actor, represented state, fixture, renderer and proof owners where applicable. A maintainer can follow those links without encountering a second competing registry or unsupported coverage claims.
  5. Updated existing story/route/browser contracts and affected mounted checks establish the catalog hierarchy and static/live boundary. Final source-bound visual evidence covers the changed levels at narrow and desktop conditions, while existing auth, query/database, refresh, download, focus, and mutation claims remain with mounted owners and no fake behavior is credited.
**Plans**: 9/9 plans executed; Phase 261 verified complete.

Plans:
**Wave 1**
- [x] 261-01-PLAN.md — Prove pinned scanner/runtime discovery and expose root/Components/Actions/Data ordering.

**Wave 2** *(blocked on Wave 1 completion)*
- [x] 261-02-PLAN.md — Expose remaining component-family, Foundations and States native metadata.

**Wave 3** *(blocked on Wave 2 completion)*
- [x] 261-03-PLAN.md — Nest retained component guides under Components.

**Wave 4** *(blocked on Wave 3 completion)*
- [x] 261-04-PLAN.md — Nest overlay guidance and focused Modal/Drawer stories.

**Wave 5** *(blocked on Wave 4 completion)*
- [x] 261-05-PLAN.md — Browse six focused groups and retire duplicate galleries.

**Wave 6** *(blocked on Wave 5 completion)*
- [x] 261-06-PLAN.md — Inspect all nine Export screen states independently.

**Wave 7** *(blocked on Wave 6 completion)*
- [x] 261-07-PLAN.md — Inspect all nine Retention screen states independently.

**Wave 8** *(blocked on Wave 7 completion)*
- [x] 261-08-PLAN.md — Discover Coverage, the Acme excerpt and its truthful flow overview.

**Wave 9** *(blocked on Wave 8 completion)*
- [x] 261-09-PLAN.md — Finish the six-root catalog and current-source automated acceptance.

**UI hint**: yes

**Planning constraints**: Use native page/example entries and navigation for compositions, screen states and flow guidance. Deduplicate overlapping Groups and Patterns by actual production responsibility, preserving current meaning and fixture references. Do not introduce new product screens to fill a taxonomy slot or duplicate LiveView markup. Prefer current shared renderers; if a whole screen cannot be represented faithfully, label the existing excerpt and link the mounted owner. Complete cross-catalog checks and independent review before milestone closeout; routine user UAT is not required.

## Complete Current-Catalog Migration

Paths below are relative to `examples/threadline_phoenix/storybook/`. This is the execution scope over the current 14 authored stories, not a new runtime or coverage registry. Final destination paths are chosen during phase planning using native folder/index conventions and reconciled in the existing journey inventory.

| Current story | Migration outcome | Delivery owner |
| --- | --- | --- |
| `foundations/index.story.exs` | PhoenixStorybook foundation documentation with focused theme/type/token samples and links to component owners | Phase 259 metadata boundary; Phase 260 sample granularity |
| `primitives/button.story.exs` | Separate component entries for buttons, icon buttons, links, badges, alerts, divider, spinner, avatar, card, stack, cluster, page header, pager and stat tile | Phase 260 |
| `forms/field.story.exs` | Separate form/control families with meaningful valid, invalid, disabled, help and choice variations | Phase 260 |
| `states/data_state.story.exs` | Independently discoverable state families/component variations; preserve distinctions and boundary fixtures | Phase 260 |
| `data_display/data_table.story.exs` | Separate refs, metadata, table/panel, code, header and toolbar component families with focused variations | Phase 260 |
| `overlays/disclosures.story.exs` | Separate toast, tooltip, popover, dropdown, accordion, tabs and segmented-control entries | Phase 260 |
| `overlays/modal.story.exs` | Focused production modal story with isolated meaningful variants and local preview controls | Phase 260 |
| `overlays/drawer.story.exs` | Focused production drawer story with isolated meaningful variants and local preview controls | Phase 260 |
| `groups/operator_groups.story.exs` | Individually named recurring assemblies linked to their production/fixture owners | Phase 261 |
| `patterns/operator_patterns.story.exs` | Focused named compositions; reconcile overlap with Groups rather than duplicate ownership | Phase 261 |
| `patterns/acme_4521_transaction.story.exs` | Supported Transaction screen excerpt plus a discoverable existing-job flow overview linked to actual screen/mounted owners | Phase 261 |
| `operations/coverage_readiness.story.exs` | Prompt production verdict with Storybook notes, then a focused supported-screen entry linked to its job/state | Phase 259 first view; Phase 261 screen navigation |
| `operations/exports.story.exs` | Focused Export screen entry with separately addressable supported static scenes | Phase 261 |
| `operations/retention.story.exs` | Focused Retention screen entry with separately addressable supported static scenes | Phase 261 |

Phase 259 moves Storybook-owned annotations out of the product theme across every row. Phases 260 and 261 complete each row's review granularity without deleting representative coverage merely to simplify navigation.

## Progress

| Phase | Plans Complete | Status | Completed |
| --- | --- | --- | --- |
| 259. Separate Storybook Notes from Product Previews | 4/4 | Complete    | 2026-11-17 |
| 260. Browse Individual Components and Meaningful Variations | 9/9 | Complete | 2026-11-18 |
| 261. Navigate Named Groups, Screens, and User Flows | 9/9 | Complete | 2026-11-19 |

**Requirement coverage**: 8/8 mapped exactly once and complete. Phase 259 owns META-01 and COVERAGE-01 (verified 4/4); Phase 260 owns CAT-02 (verified 4/4); Phase 261 owns CAT-01, CAT-03, TRACE-01, LIVE-01 and VERIFY-01 (verified 5/5). This completes the planned phases; the v1.51 milestone has not been archived or released.

## Verification, Boundaries, and Continuation

Run cheap formatting, story/component contracts, canonical inventory consistency and repository hygiene before longer browser work. Reuse existing Storybook route/browser owners and only the affected mounted owners; preserve meaningful assertions and use independent review for layout/copy judgments. Record real source/assets/fixture/state/viewport/theme/zoom identity and distinguish static rendering, browser interaction and database evidence. Launch automated apps/checks in the background; retain logs and real exit status. Preserve existing attempt, retry, full-suite, shared-database and foreground stops; the new catalog scope does not renew consumed special windows.

No public UI API, new dependency, React/Fablebook migration, parallel inventory, production behavior change, new CI lane, package version, remote push, merge, or publication is part of this milestone. Existing v1.50 archive/status/flags remain untouched. Keep static examples deterministic and shared-source; real authorization, routing/query state, database reads, refresh, downloads, focus and mutations stay with mounted owners.

After automated acceptance, stop for the maintainer's requested milestone-end design review and record feedback. The maintainer's autonomous grant covers ordinary work in this selected catalog scope; ask only at a material scope, security, compatibility, spend, or publication boundary. Continue the remaining supported-job/UI program over later milestones from [MILESTONE-ARC](MILESTONE-ARC.md). Persistence/connection safety moves ahead only upon bounded evidence of material failure; performance begins with measurement, and integrations/dependency work retain their triggers.
