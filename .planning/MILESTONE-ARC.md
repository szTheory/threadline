# Milestone Arc: Threadline

**Updated:** 2026-12-08 after v1.57 local closeout
**Last completed milestone:** v1.57 Evidence review. Phase 270 passed 6/6 requirements, its Nyquist map and security record are complete, and the audit found no requirement, integration, or flow blockers. The audit carries four non-blocking evidence-owner issues. The single authorized Evidence browser owner passed; the synthetic local snapshot does not establish a real purge. This is a local planning archive, not a package release or hosted-CI claim. [Local audit](milestones/v1.57-MILESTONE-AUDIT.md).
**Posture:** v1.48 stays closed. Threadline 1.2.0 remains the latest package version observed in the v1.57 selection evidence; remote release and CI state were not refreshed during closeout. Keep release-train maintenance separate from product milestones and do not infer fresh hosted CI here. No next milestone is selected. The live Storybook design-feedback handoff is complete (2026-12-19); its corrections are captured in [.planning/conventions/operator-ui-review-checklist.md](conventions/operator-ui-review-checklist.md) and `270-LEARNINGS.md`, so re-ranking can proceed. Landing PR #113 remains a separate maintainer decision. Do not reopen v1.48. Preserve v1.50's archived `human_needed` verifier status and six unresolved annotations.
For the lasting intent, persona lenses, selection loop, quality/CI/release bar, and horizons, see `.planning/MILESTONE-GUIDE.txt`. This file is the concise live ranking. Where the guide and current evidence disagree, go by current state and evidence.

## Rolling roadmap

Systematically improve the operator portfolio one complete job at a time. The
reviewed v1.55 catalog is committed locally. A confirmed correctness problem now
gets a short milestone before UI work returns to the next job.

| Horizon | Direction | Outcome and basis |
| --- | --- | --- |
| Next · recommended | **Operator catalog consistency sweep** | One bounded catalog-only milestone before the next job. Consolidate Audit cleanup's seven state stories into one screen with the state index, put Start a cleanup's ordinary state on its screen, replace the remaining “Evidence” copy in Export status and Redaction, and audit every remaining screen, section, and component entry against the [review checklist](conventions/operator-ui-review-checklist.md). No route, API, or behavior change; proof is the checklist's focused suites plus before/after captures. |
| Completed locally | **v1.57 Evidence review** | Completed the exact-reference first-time/repeat review, four production-rendered states, two catalog flows, and scoped mounted/browser proof. The audit records four non-blocking carry-forwards with no requirement, integration, or flow gap. [Audit](milestones/v1.57-MILESTONE-AUDIT.md) · [Archive](milestones/v1.57-ROADMAP.md). |
| Completed locally | **v1.56 Redaction inspection correctness** | Inspection recognizes the actual outer UPDATE boundary, compares complete generated exclusion lists, and keeps malformed or disagreeing definitions unreadable. Phase 269 passed 4/4 verification and the milestone audit passed. [Archive](milestones/v1.56-MILESTONE-AUDIT.md). |
| Midterm · rank after each slice | **Coverage readiness, Actor History, then targeted Retention and investigation follow-ups** | Coverage can connect selected-schema readiness and per-table findings to the correct next action. Actor History can connect a selected actor and window through a transaction and return to Timeline, including the scoped support lane. Retention already has good screen breadth. Add a walkthrough when it clarifies the consequential preview, confirm, or outcome decision. Promote an observed support blocker or a higher-impact job gap ahead of this order. |
| Long term · advance on evidence | **A coherent Admin portfolio and deliberate host integration** | Continue curating real jobs and their shared production design system as the portfolio grows. Promote restore and pooling work on a bounded material failure, scale work on a representative measured bottleneck, and integrations on a concrete adopter job. Keep the [CLI/API proposal](seeds/SEED-261125-gbu-llm-agent-cli-and-api.md) dormant until a first job is explicitly selected. Preserve the 1.x storage contract and keep release and dependency maintenance in their existing lane. |

## Next milestone recommendation (2026-12-19)

Select **v1.58 Operator catalog consistency** first, then the midterm row order
(Coverage readiness, Actor History). Basis: the v1.57 design review found that the
catalog's remaining inconsistencies are mechanical and already enumerated, so fixing
them once prevents the same feedback from recurring in every later job. Scope is
catalog presentation only — no public API, route, storage, or retention behavior.
The pre-emptive gates are in
[operator-ui-review-checklist.md](conventions/operator-ui-review-checklist.md).

### Maintainer feedback, 2026-12-09 → 2026-12-19 (Audit cleanup and Results review)

**Status:** resolved in the working tree on `gsd/v1.54-handoff` (PR #113). The
pre-emptive gates extracted from this review are in
[operator-ui-review-checklist.md](conventions/operator-ui-review-checklist.md); the
sourced record is the “Design review cycle” section of
[270-LEARNINGS.md](milestones/v1.57-phases/270-review-one-evidence-snapshot-and-its-proof-history/270-LEARNINGS.md).
Landing PR #113 is not part of this resolution.

Reviewing `/dev/storybook/user_flows/audit_cleanup/evidence_first_review` live, the maintainer
found it confusing: why look at audit cleanups at all, and what causes them?
Their rules: every element must serve the user flow in curated domain language;
the UI should be self-documenting, with at most one front-loaded sentence of
explanation (see the curation convention).

Done in the working tree and committed locally:

- Audit cleanup now has a lede that names the retention window and says what
  starts a cleanup. The old "Browse cleanup evidence" header link is gone.
- A "Saved results" section on the page shows the latest three results the
  host saved for cleanups, with a "See all saved results" link. It appears only
  when the host enables Evidence and does not link a result to a cleanup row,
  because Threadline does not connect them (`guides/domain-reference.md`).
- Three flows cover the jobs this screen serves: check that cleanups are
  running, find out why old changes are missing, and start a cleanup by hand.

Decided 2026-12-09 (maintainer asked me to follow my recommendations):

- **No per-row link from a cleanup to its saved result.** Threadline does not
  link cleanup history to host-written Evidence, so a link would need a public
  reference convention with semver cost. Keep Saved results beside the table and
  the "match by recorded time" guidance. Revisit only if an adopter needs it.
- **Counts are enough; do not list deleted records.** The deleted rows are gone
  and Threadline does not keep a record of them. The missing-history flow states
  the limit. The retention window is now on the page.
- **Leave Audit cleanup's navigation as is.** It is already an admin-only,
  secondary entry in the sidebar and not on Home. Possible later naming
  cleanup: it sits under "Evidence & exports", which does not describe it.

Also done 2026-12-09, after a persona review (administrator, DBA, compliance
reviewer, support, adopting developer) and an adversarial review of the flows:

- The lede reports whether cleanup is scheduled (and how often), turned on but
  not running, or off, read from the retention policy and the running pruner.
  When it is off or not running the page hides the estimate and start controls,
  because they cannot work.
- A failed run says what to do next. Batches delete independently, so rows
  deleted before a failure stay deleted and the next cleanup continues.
- Cleanup evidence is hidden when the host has recorded none.
- Flows in the Audit cleanup folder: check that cleanup is working (merged from
  two), find out why old changes are missing (claims corrected), start a cleanup,
  and find the saved result for a cleanup. "Review the same evidence again" was
  cut: its trigger ("a teammate shares a link") was invented and it reused the
  first-review fixtures.

Done after the maintainer said nobody uses the library yet, so schema changes
are cheap (2026-12-09): run rows now store `origin` (scheduled or manual),
`cutoff_at` and `actor_ref` (the operator who confirmed a manual cleanup),
shown under "Started" and "Rows deleted". The operator was already recorded as
a `retention.pruned` audit action; the run now keeps the same actor so the
page needs no join. They ship as their own migration family (the governance
migration is byte-pinned), with `mix threadline.gen.retention_run_provenance`
for existing installs and the installer generating it for new ones. A request
that joins an active run says so instead of "Prune request accepted", and a
disabled supervised pruner no longer records a failed "policy disabled" row per
tick. The support persona's real entry point is an empty Timeline, not this page.

Failure handling (2026-12-09): a failed latest cleanup now raises a notice
with what happens next and a link to Start a cleanup (invalid settings point
to developers instead). A dash was misleading: a failed run that deleted
nothing records 0 and a partial failure records how many it deleted, so "Not
recorded" now appears only for rows with no count at all. Fixtures use an
hourly schedule, a manual run, a zero-deleted run and a partial failure.

Structure (2026-12-09): estimating and confirming a cleanup moved to its own
screen, `/audit/policy/retention/new` (a `live_action` on the history LiveView),
opened by a permanent "Start a cleanup" button; the failed newest row offers
"Run cleanup again" because a cleanup has no resume, a new one finishes the old.
Cleanup evidence (`subject=retention_run`) keeps the sidebar on Audit cleanup and
shows an Audit cleanup > Evidence breadcrumb; Evidence itself stays a top-level
page because it also holds redaction and export evidence. The "Recording details"
and "Show full reference" disclosures were removed. Playwright specs now open
`/new` for the estimate flow but were NOT run locally (Playwright CLI not
installed) and the retention screenshot baseline will differ.

Candidate, not built: a storage view for audit data (size by table, oldest
change, growth) so the cleanup decision and "Estimate deletions" sit beside
how much space audit history uses. It would read `pg_total_relation_size`
per Threadline table; open questions are privileges, per-tenant attribution
and whether it belongs in the Admin or in Postgres tooling.

Remaining limits: the start-cleanup confirmation dialog exists only in the
mounted route, so its flow describes it without showing it; the saved-results
error state is covered by the Storybook fixture and a scene-shape check, not a
mounted test.

### Delivered v1.57 Evidence review scope

**Design feedback:** The first-time walkthrough now starts with a team checking
whether a cleanup of old audit history finished. The glossary and canonical
Evidence job reflect that purpose. The shared Evidence screen now leads with
the saved result and time. It shows one copyable reference, keeps source
metadata under Recording details, and includes separate stories for history,
long references, incomplete links, no results, read failure and host-disabled
Evidence. Both walkthroughs keep the same sidebar capabilities from scene to
scene.

The walkthrough also exposed unclear Retention labels on the shared cleanup
screen. **Audit cleanup** leads with recent results and has a separate action
for deleting old audit history. The action shows a one-line estimate after the
operator requests it. Confirmation names permanent deletion and the scope
across tenants. The evidence walkthrough shows just the relevant cleanup
history. Reserve **retention period** for how long audit history is kept.

Start the first-time walkthrough at the existing Retention **Review evidence**
handoff. It filters to the `retention_run` subject; it does not select the
Offboarded Co reference. Show the Evidence latest list, select the Offboarded Co
reference, open that reference's proof history, then return to the latest view
for the same reference. A repeat-review example starts from the selected
reference. Keep the Retention and Evidence jobs distinct in the canonical
inventory.

Treat Offboarded Co as a retention-run boundary example. It is not an
account-departure flow. Explain that **Proven** describes the recorded snapshot; the page
does not independently verify the purge or establish capture completeness or
the absence of other activity. Keep the summary-only projection: a numeric
detail allowlist would be a new data-display contract, and the accepted Phase
251 boundary keeps Evidence detail, provenance extras, and actor IDs hidden.
Use **Retention run** in user-facing copy while preserving the `retention_run`
route/API value.

Keep valid no-match, read-unavailable, and host-capability-disabled examples
separate from authentication denial. The mounted retry owner uses a repository
that remains unavailable; do not claim successful recovery. Static failure
stories omit Retry. The current route has no rendered loading state, so correct
the inventory disposition rather than inventing a loading preview.

Reuse the app shell, reference, status, and empty-state components. Extract only
the presentation needed by both the mounted route and deterministic fixture
stories. Keep URL parsing, authorization, reads, and retry in the mounted
LiveView. Link the job, actual access, scenario, state, production renderer, and
proof owners in the [canonical journey inventory](../examples/threadline_phoenix/e2e/support/operator-journey-inventory.json);
do not add another registry.

Use the [operator curation convention](conventions/operator-language-and-journey-curation.md)
for the first-time and repeat paths. Check story and inventory contracts before
rendering, then use the affected mounted Evidence/auth owners and only the
bounded browser owner needed for changed URL behavior. Review keyboard order,
visible focus, long-reference behavior at 320 CSS pixels, and both themes with
Impeccable against the [approved brand](../brand/BRAND.md). Storybook proves
static composition; the mounted LiveView proves real permissions, reads, and
URL behavior. See the [selection note](research/2026-12-07-evidence-review-milestone-selection.md)
and [primary-source research](research/2026-12-07-evidence-review-primary-sources.md).

Release-train follow-up is separate from the local milestone. Hex, the package version, and the changelog agree on 1.2.0. The latest observed main has a passing full browser run, a required-check emission failure, and a dependency advisory report. The review branch is local and the remote main tip is newer than the checkout's remote-tracking ref. Establish a clean source checkpoint before integration and verify the required checks on the actual integration candidate. [Browser run](https://github.com/szTheory/threadline/actions/runs/47482415495) · [Branch Protection](https://github.com/szTheory/threadline/actions/runs/47489815646) · [Dependency advisory](https://github.com/szTheory/threadline/issues/112)

## Historical roadmap after v1.54 closeout (2026-11-25)

**Archived v1.54 — Redaction inspection task craft.** The original closeout recorded its production screen/flow work and bounded mounted/browser receipts; the audit and phase report retain those historical results and limits. The post-archive comparison found the planned `rules_differ` and `many_tables` screen stories and Redaction folder index are absent from current `HEAD`. See the [archived audit and reconciliation](milestones/v1.54-MILESTONE-AUDIT.md). The then-separate multiple-exclusion parser issue was corrected in v1.56 and SEED-009 is closed.

**Selected v1.55 — Export lifecycle reconciliation and scoped-access safety.** Phase 267 restores planned Export outcome meaning and two stories with fresh source/story proof. Its integration audit found that scoped users could read/download unscoped jobs tied to the same `ActorRef`; Phase 268 denies scoped history and downloads until jobs can carry a host-verified scope identity. Actor History and Redaction remain separate carry-forward candidates. The [dated selection note](research/2026-11-25-next-milestone-selection.md) records the catalog reconciliation; the Phase 267 audit and Phase 268 plan record the access finding and remedy. No archive is reopened.

**Archived v1.53 — Actor History task craft.** The original audit reported linked component, screen-state, and user-flow stories and a verified mounted Actor History → transaction → Timeline path. The post-archive comparison found the planned catalog files absent from current `HEAD`; Phase 264's verifier lacks a source digest. See the [archived audit and reconciliation](milestones/v1.53-MILESTONE-AUDIT.md), [roadmap](milestones/v1.53-ROADMAP.md), and [requirements](milestones/v1.53-REQUIREMENTS.md).

**Archived v1.52 — Task-coherent UI craft: Export lifecycle.** The original audit reported distinct export states, catalog stories, and a verified mounted path from committed Timeline filters through protected download and exact return. The post-archive comparison found the two planned export component/flow stories absent from current `HEAD`; archived verification is stale. See the [archived audit and reconciliation](milestones/v1.52-MILESTONE-AUDIT.md), [roadmap](milestones/v1.52-ROADMAP.md), and [requirements](milestones/v1.52-REQUIREMENTS.md).

**Review and diagnosis:** The maintainer's live review identified recurring light/dark and canvas concerns across components and screens, plus generic alert styling. The bounded quick fix removed the preview canvas background and followed PhoenixStorybook's mode. A later live check found the browser had persisted Dark mode; selecting Light updated the Storybook root class and Threadline tokens without a server restart or component edit. The captured feedback and `AGENTS.md` now record the checks to perform before diagnosing stale CSS. The review also established the desired scope: systematic craft at component, group, screen/state, and user-flow levels, including JTBD and product language. Ad-hoc feedback is steering, not a coverage strategy.

The canonical `operator-journey-inventory.json` remains the single source for routes, jobs, scenarios, actors, states, fixtures, and proof owners. PhoenixStorybook is the live visual iteration surface for shared production components and representative screens. Mounted LiveView/browser owners retain real routing, authorization, database, refresh, download, pagination, focus, and mutation claims.

**Recommendation:** continue the authorized UI program as task-coherent vertical slices. Apply the approved brand and Impeccable judgment to hierarchy, visual craft, responsive behavior, accessibility, domain language, cognitive load, and task outcome. Reuse the design system through actual user jobs rather than starting a broad design-system rewrite. Keep static rendering, mounted behavior, accessibility evidence, and copy judgment distinct. The requested milestone review is useful design steering, not manual behavior acceptance.

### Ranked rolling candidates

| Rank | Candidate | Evidence and disposition |
| --- | --- | --- |
| Patched in current checkout; not integrated on main | **Patch Plug and Phoenix LiveView lock versions.** Root, bench and example use Plug 1.20.4; root LiveView is 1.2.14 and example LiveView is 1.1.34. | The current locks clear the Plug 1.20.3 advisory, but `main` still records 1.20.3 and issue #112 remains open. The example-only `idna` finding is nonblocking. `phoenix_template` stays at 1.0.4 because 1.1.0 requires Elixir ~> 1.16, while the project and example preserve their 1.15 floor. Integrate this patch on the release train, outside v1.57. |
| Archived; source gap carried forward | **v1.54 — Redaction inspection task craft and state proof.** | The original audit records bounded mounted/browser receipts and a 9/9 phase verdict with one retained acceptance override. The post-archive audit found the planned Redaction folder index and two screen stories absent from current `HEAD`; full-suite, screenshots, 1440×900 and comprehensive accessibility remain unclaimed. The separate multiple-exclusion parser finding was corrected in v1.56 and SEED-009 is closed. No release, push, tag, or new milestone was started. |
| Archived locally | **v1.55 — Export lifecycle reconciliation and scoped-access safety.** | Both phases passed the current-source recheck after live feedback. Background jobs still need persisted, host-verifiable scope before scoped history can be enabled. [Audit](milestones/v1.55-MILESTONE-AUDIT.md). |
| Carry-forward; not selected | **Actor History and Redaction source/catalog gaps.** | The Actor History catalog depends on missing shared renderer APIs, and the backup's renderer snapshot is internally incomplete. Redaction's planned stories need the production distinction between mismatched rules and missing triggers restored to remain truthful. Re-evaluate these as separate task-coherent candidates; do not copy their broad shared UI/CSS changes or the unplanned extra stories. Keep v1.53 and v1.54 archived. |
| Closed in v1.56 | **Correct Redaction inspection with multiple excluded fields.** | The generated parser now recognizes the true operation-level boundary; generated fixtures guard matching, real drift, ambiguity, and a missing outer UPDATE separator. See [SEED-009](seeds/SEED-009-redaction-presenter-multiple-exclusions.md) and the [phase archive](milestones/v1.56-phases/269-redaction-inspection-correctness/269-VERIFICATION.md). |
| Next UI candidate | **Coverage readiness** | Re-rank at v1.57 close using current jobs and evidence. Coverage already has readiness and per-table findings sections; it is not a reported runtime defect. |
| Cross-cutting | **Continue task-first vertical UI slices with consistent brand and design-system use.** Check component, group, screen/state, and complete-flow coherence where they affect the selected job. | Keep PhoenixStorybook as the live visual surface using production components and the canonical journey inventory. Keep real routing, authorization, reads, refresh, downloads, focus, and mutations with mounted owners. At each milestone end, retain the requested live Storybook review, capture corrections, finish bounded `$gsd-quick` cleanup where appropriate, and carry larger items forward. This is ongoing work, not a one-milestone completion claim. |
| Future direction; not selected | **Task-led CLI for LLM agents, with a remote API considered later.** Continue the UI-first sequence until the maintainer reviews a useful baseline and explicitly chooses a first CLI job. | Build on existing Mix-task and incident-JSON evidence; select commands from canonical jobs/personas. JWT/OAuth, a standalone executable, API scope, and agent repair authority remain open. See [SEED-261125-gbu](seeds/SEED-261125-gbu-llm-agent-cli-and-api.md). |
| Later candidate | **Domain-clear adopter scenarios.** Extend deterministic ordinary, sensitive-data stress, error and boundary cases only where a selected job benefits. Consider Logistify as a possible dispatch/reassignment/sync workflow seed. | Fablebook examples are inspiration, not authority or a white-label target. Acme and Globex are current tenant data; renaming them alone does not improve a user job or proof. Keep ordinary fictional data separate from stress data and make no compliance claims. |
| Conditional interrupt | **Persistence and connection safety.** Retain the PgBouncer/restore-key questions. Promote ahead of UI only if a bounded check proves material capture or cleanup failure; a 1.x storage-contract change remains a deliberate 2.0 decision. | No reproduced failure currently blocks UI work. |
| Later | **Measured performance and scale.** Refresh trigger-on/off benchmarks on supported PostgreSQL and measure retention/timeline workloads before optimization. | No optimization before a current baseline identifies a real bottleneck. |
| Triggered | **Custom on-brand SVG icons, adopter integrations, and broader dependency-footprint work.** First use suitable existing icons and add integrations only for a concrete adopter task. | Selective work needs an identified recognition gap, adopter request, or measured consumer footprint; none currently outranks the next UI slice. |

Do not turn the program into a one-milestone polish claim or a full-catalog screenshot matrix. Reuse existing proof owners and add recurring checks only when a repeated failure class justifies their cost. No React/Fablebook migration, speculative adapter, public UI API, broad behavior/API change, or new dependency is in scope. Package release, push, and publication remain separate actions. At v1.54 closeout no successor was selected; v1.55 Export reconciliation was selected later, as recorded above.

## Previous recommendation and v1.49 scope (historical; superseded 2026-11-17)

The approved [roadmap](ROADMAP.md), [requirements](milestones/v1.48-REQUIREMENTS.md) and [v1.48 synthesis](research/v1.48-SUMMARY.md) govern the completed milestone. The current baseline is main `7ebb3149`: all 22 applicable checks passed, the nine-iteration detector passed and closed #90, and the v1.2.0 Hex release handoff completed successfully. PR #92 remains on the release train with 14 checks passing and 3 failing; no open issues remain. Candidate research and the maintainer's Accrue feedback are synthesized below. v1.49 is approved as the first bounded, task-coherent UI slice. v1.48 stays complete and archived.

| Rank | Milestone or candidate | Outcome | Status |
| --- | --- | --- | --- |
| Complete, merged | v1.48 Threadline Admin | Approved identity and complete existing jobs, PhoenixStorybook/LiveView catalog and real route proofs, truthful package/release readiness | Six phases/34 requirements verified; PR #105 merged, repair PR #107 merged, no new milestone selected |
| Complete | Storybook-led core investigation UI (v1.49) | Review one complete operator task across Home → Timeline → Transaction → History drawer → Row history; add or refine only Storybook examples that reuse shared production components and aid visual iteration | Completed in v1.49. Its archived audit retains two nonblocking story/evidence freshness warnings and three approved carry-forwards. |
| Complete | Storybook Brand Foundation and Coverage Readiness (v1.50) | Confirm served source/assets and add the supported static Coverage readiness slice without duplicating mounted behavior | Completed and archived 2026-11-17; maintainer review feedback is now carried into v1.51. |
| Continuing UI program | Systematic Storybook, JTBD and domain-language coverage | Across several or many milestones, connect the supported UI surface to Storybook examples, domain vocabulary, user jobs and complete flows, improving one coherent slice at a time | The maintainer expects substantial iteration; v1.49 is only a start, not a completion attempt. At each milestone end, review together, do bounded `$gsd-quick` feedback cleanup, then continue UI. Keep product behavior/API churn low unless a task blocker requires it. |
| Later candidate | Persistence and connection safety | Prove logical-restore transaction grouping and Retention/Export coordination through PgBouncer pooling; correct only confirmed failures | Credible risks, not currently reproduced production failures. Restore grouping changes the 1.x storage contract and would require a deliberate 2.0 migration. A bounded preflight can promote this ahead of the UI sequence only if it proves a material data or cleanup failure. |
| Candidate | Targeted test-confidence refresh | Test independent oracles, selected Postgres twins, and exact advertised dependency floors | No systemic test gap is established. Use this to support concrete safety changes or re-rank if a fresh inventory finds distinct failure classes. |
| Candidate | Measured performance | Refresh trigger-on/off benchmark, retention orphan-drain measurements and performance guidance | Existing benchmark is stale (PostgreSQL 14) and lacks an untriggered control; no current adopter workload demonstrates a milestone-sized performance problem. Measure before optimizing. |
| Candidate | Ecosystem integrations | Expand Sigra/Mailglass audit histories only for a specific adopter or pilot request | Existing Sigra adapter seed is shipped and the broad ecosystem seed is retired; no new adopter request is recorded. |
| Candidate | Lean dependency tree | Reduce a measured consumer runtime/compile footprint while preserving integration boundaries | No current footprint or adopter-friction evidence; prefer small local code when appropriate, but do not trade serializer/security correctness for dependency count. |
| Complete | v1.47 Release on autopilot | Prior CI/release/supply-chain work; no package release, REL-01 live tail carried | Closed 2026-10-29 |

### Historical rolling horizon before v1.49 (superseded by the current recommendation above)

1. **Next — proposed planning milestone v1.49, Storybook-led core investigation UI (Phase 254 onward; not a package-version promise).** Reuse `job.acme-4521-investigation` and its canonical ordinary Acme #4521 fixture. Review the complete Home → Timeline → Transaction → History drawer → Row history task for goal clarity, hierarchy, domain language, cognitive load and outcome. The five-route mounted journey already exists, but the representative Storybook smoke currently has primitives/patterns plus Operations Export/Retention and no screen-level examples for the core investigation. Add or refine only static Storybook examples that reuse production renderers without substantial extraction or duplicated markup; if reuse is not practical for a screen, keep it out of Storybook rather than build a second UI. Iterate on visual hierarchy, content density and responsive composition in stories; preserve live route, query, return and focus behavior with the existing mounted journey. Keep Storybook explicitly static, read-only and deterministic: no fake navigation, permissions, database results or mutation behavior. No React/Fablebook migration, broad rebrand/catalog rebuild, public API or new dependency.
2. **Continuing UI program — v1.50 and later planning milestones; likely several or many cycles.** v1.49 is a pilot, not an attempt to finish the UI. Systematically connect existing supported screens and states to the Storybook catalog and the existing route/job inventory: each story should identify its audience/actor, job-to-be-done, domain meaning, route or flow step, realistic fixture and applicable state. Cover the Threadline vocabulary and user flows as well as component appearance. Use the current inventory as the coverage ledger rather than creating a parallel registry; record unsupported or unassessed states honestly. Push Storybook coverage as far as it can faithfully represent the real components and screens, while preserving live route tests for navigation, authorization, persistence and interactions. Pick a bounded theme or workflow slice per milestone from remaining coverage and maintainer feedback; keep business behavior/API changes low unless a specific task blocker requires them. At each milestone close, pause for the maintainer's review, triage ad-hoc feedback, complete small `$gsd-quick` cleanup tasks, then resume the UI roadmap. Do not imply the overall UI program is complete just because a milestone closes, and do not set an arbitrary screen quota or finish date.
3. **Later — Persistence and connection safety, promoted ahead of UI only on proof of a material failure.** Reproduce/refute the logical-restore transaction-ID collision and test Retention/Export coordination across PgBouncer transaction pooling. If confirmed, correct worker behavior with bounded idempotent transactions. Add a warning-only 1.x health finding only if its snapshot-horizon semantics are validated. A confirmed restore grouping fix requires a deliberate 2.0 storage migration because it removes the 1.x `txid` uniqueness guarantee. Test hostile trigger `search_path` resolution and harden only if diversion reproduces.
4. **Then — measured performance and scale.** Refresh the benchmark on supported PostgreSQL versions with trigger-off/on controls and a reproducible workload; measure timeline and retention behavior before proposing optimization or a public default change.
5. **Later/triggered — ecosystem integrations or dependency work.** Consider Sigra/Mailglass scope when an adopter names a concrete job. Consider dependency pruning only after consumer footprint or security benefit is measured. Keep routine Dependabot PR #92 repair on the release train.

The requested maintainer review for v1.54 is complete. When planning resumes, synthesize current UI coverage and safety/dependency evidence into ranked candidates before selecting another milestone. Continue the UI program across several milestones; a single closeout does not imply overall UI completion. Retention's mobile scrolling is intentional; its direct ID/Outcome allocation finding is resolved. The unchanged 640px-host summary-card compression is an unattributed observation without matched before evidence, so it remains a carry-forward review lead, not a defect claim. The safety candidate is not an established broken production state. A 1.x health warning would not prove a restore happened or that prior records remain correctly grouped. A confirmed grouping fix changes the published additive-only 1.x storage contract and therefore belongs in a deliberate 2.0 migration. If a bounded safety preflight proves a material corruption or cleanup hazard, show the evidence and recommend whether it should jump ahead of the UI sequence.

## Current position after v1.51 closeout (2026-11-19)

v1.51 is archived as a local planning milestone: three phases, 22 plans, 32 tasks, and 8/8 requirements. Its audit is `tech_debt` with no critical gaps; all phase verifications, Nyquist records, and cross-phase integrations pass. The catalog has 86 unique story paths across six PhoenixStorybook levels. The audit discloses the 19/24 Phase 260 UI review with three polish recommendations, two below-threshold Phase 259 security carry-forwards, existing medium `idna`/`plug` advisories, the non-rerun full test limits, and 84 previously acknowledged historical items. No new item was acknowledged. No package release or remote push occurred.

The next actor is the maintainer: review the archived slice, record ad-hoc feedback, and complete bounded quick cleanup where appropriate. Do not select a new UI milestone until that review is complete. Then refresh the ranked roadmap from current evidence and feedback. The broader UI program remains active; v1.51 does not claim the catalog or product UI is finished.

Closeout lesson: freeze source before lengthy browser runs; record every invocation and preserve exit status; ordinary guide runs should use local artifact destinations, while explicit captures must prove clean-source custody and write to their phase-owned archive.

### Approved immediate milestone scope (v1.49)

**Goal:** Make one existing core Support investigation coherent to review visually across its complete route journey, using PhoenixStorybook to explore improvements while leaving supported product behavior stable. Preserve the completed v1.48 Admin milestone, approved brand and Phoenix architecture.

| Phase | Scope and acceptance | Gate / limits |
| --- | --- | --- |
| 254 — Storyboard the core investigation | Map `job.acme-4521-investigation` over Home, Timeline, Transaction, History drawer and Row history using the existing route/job/state inventory. Use its canonical Acme #4521 ordinary fixture and bind each proposed story to audience/job, actor/access context, domain meaning, route and state. Identify which visible compositions can reuse production components faithfully. | Do not repeat the whole-app inventory or force five full-page stories if that duplicates LiveView markup. Do not relabel Retention's intentional scrolling or resolved ID/Outcome finding as a defect. Keep 640px summary compression as an unattributed observation until current-source evidence establishes impact. |
| 255 — Storybook visual iteration | Add/refine a bounded set of static, read-only stories for the highest-value parts of the investigation job where shared renderers make it low-churn. Explore hierarchy, copy, density and responsive composition; use ordinary data and separate any long-content/stress examples. Make visual-only shared-component adjustments when justified by the task, avoiding behavior/API changes. | Static stories do not simulate routing, authorization, query persistence, database output, focus restoration or mutations. No fake interactive flows, live database stories, duplicate UI implementations, new dependency, public API or broad catalog rebuild. |
| 256 — Mounted-task and evidence acceptance | Re-run the existing mounted Home→Timeline→Transaction→History drawer→Row history journey to confirm query/return/focus behavior stays intact. Run focused keyboard/accessibility and responsive checks for changed owners. Capture matched visual evidence bound to source, route/state, fixture, theme, viewport and intended container; independently review the whole task and disposition findings. | Reuse existing browser and ExUnit owners; no giant new viewport/state matrix and no new CI job. Agent/automated judgment does not claim human comprehension; the maintainer's milestone-end review is the requested steering loop. |

**Cross-cutting verification:** cheap formatting, story-fixture/contracts and route-inventory consistency checks first; then the existing Storybook smoke at representative widths, matched visual review, and focused mounted journey/accessibility owners. Finish with existing named checks and required CI at the milestone candidate. Add no recurring CI lane unless work reveals a recurring failure class that warrants it. Keep tests distinct: Storybook establishes static composition, mounted tests establish their specified live behavior, and neither proves observed human comprehension. Exclude unrelated restore/worker fixes, CSV default change, correlation-ID cap, support-floor change, broad dependency cleanup, new backend, benchmark campaign and package publication from this UI milestone. The persistence-safety candidate retains its separate conditional scope below.

**Multi-milestone review loop:** at each UI milestone close, stop for the maintainer's requested review; record ad-hoc feedback, complete small bounded `$gsd-quick` cleanup tasks where appropriate, carry larger items into the rolling UI backlog, and then continue with the next UI milestone. A milestone is a useful increment, not evidence that the overall UI program is finished. This requested design review is a project steering loop, not a demand for manual verification of automated behavior.

**Primary-source checks used:** PostgreSQL's [transaction-ID behavior](https://www.postgresql.org/docs/current/transaction-id.html), [transaction-ID and snapshot functions](https://www.postgresql.org/docs/current/functions-info.html), [schema/search-path security](https://www.postgresql.org/docs/current/ddl-schemas.html), and [advisory-lock semantics](https://www.postgresql.org/docs/current/explicit-locking.html); PgBouncer's [feature compatibility matrix](https://www.pgbouncer.org/features.html); and Ecto's [Repo connection/transaction behavior](https://ecto.hexdocs.pm/Ecto.Repo.html). These inform the ranked safety follow-up; the selected UI scope is grounded in Threadline's v1.48 route/journey evidence and the maintainer's Accrue feedback.

### Persistence-safety candidate scope (not selected as immediate milestone)

The safety work remains a follow-up candidate, promoted only if a short, bounded preflight establishes urgency:

- Reproduce or refute the logical restore collision in disposable clusters. Add a separate warning-only 1.x health finding only if the snapshot-horizon check is validated; make clear that it cannot prove a restore or detect every already-misgrouped record.
- Exercise competing Retention and Export workers on multiple PgBouncer backends. If session-scoped coordination fails, use bounded, idempotent transaction work and test rollback, retries and data invariants. Do not add a lease table or dependency without evidence it is needed.
- If the restore collision is confirmed, prepare a coordinated UUID-grouping migration as a deliberate 2.0 storage-contract change, with regenerated triggers and `Threadline.Audit` linkage updated together. Probe hostile generated-trigger `search_path` resolution with a positive control and harden only demonstrated diversion.

No production XID manipulation, silent 1.x uniqueness break, or release publication is included. Before starting this follow-up, refresh its detailed acceptance plan against then-current code and versions.

### Milestone setup reconciliation

Setup reconciliation completed 2026-11-15: `PROJECT.md` and `MILESTONES.md` now match the successful v1.2.0 Hex release and current main evidence; v1.48 archives remain untouched. The current `init.new-milestone` projection reported v1.47 as latest completed and zero live phase directories even though the tracked v1.48 archive ends at Phase 253. Continue numbering at Phase 254 and hand-check STATE/ROADMAP after SDK state writes.

### Accrue feedback (received 2026-11-15)

The maintainer-provided comparison says a complete catalog, brand rendering and green checks can still leave a confusing customer task. Accrue recommends reviewing purpose, hierarchy, domain language, cognitive load and outcomes across the whole job, with captures bound to route/scenario/fixture/container/viewport/theme/zoom and source revision. v1.48 already mapped jobs/states, implemented and tested complete journeys, and retained source-bound evidence; automated checks still do not prove observed comprehension. The next opportunity is iterative task-coherent visual review guided by the maintainer's end-of-milestone feedback. The core Acme #4521 investigation is a strong first Storybook target because it has a complete mounted journey but no screen-level Storybook set. Phase 253 resolved the Retention ID/Outcome allocation; ordinary mobile vertical scrolling is intentional. Its 640px-host summary compression is an unchanged observation without a matched before capture or regression attribution, so keep it as a later review lead rather than a defect claim. Keep Phoenix LiveView/HEEx and PhoenixStorybook; do not copy Accrue's domain/fixtures or adopt React/Fablebook architecture.

Main required CI passed all 17 jobs on the release merge SHA `93d57ddb` in [run 43558647541](https://github.com/szTheory/threadline/actions/runs/43558647541). Before the weight refresh, three main runs showed min ratios of 2.20, 2.00, and 2.07, and latest ratios of 1.79, 1.75, and 1.92. PR #109 refreshed per-lane weights from all 12 timing TSVs per lane (207 test files) using the established rules: max for min, median for latest. Three post-refresh main runs passed all 17 jobs: [#398](https://github.com/szTheory/threadline/actions/runs/43617806646) min/latest 1.18/1.05, [#399](https://github.com/szTheory/threadline/actions/runs/43618483572) 1.14/1.07, and [#400](https://github.com/szTheory/threadline/actions/runs/43619278232) 1.14/1.06. Latest met the 1.15 target 3/3; min met it 2/3. Leave weights unchanged and observe natural CI. Flake Detection run [#136](https://github.com/szTheory/threadline/actions/runs/43662418898) passed nine iterations (3,469 tests, zero failures, three excluded each time) on `fcb52013` and closed issue #90. PR #111 changed only the release distribution-doc version row; all 22 applicable main checks passed on resulting SHA `7ebb3149`, including [required CI run 43662616629](https://github.com/szTheory/threadline/actions/runs/43662616629) (eight release-only jobs skipped). The required flake signal is complete; no wait for the former scheduled run remains. The Release workflow [#43558647534](https://github.com/szTheory/threadline/actions/runs/43558647534) verified green CI on the release SHA, published v1.2.0 to Hex, verified the version, and passed the published-package smoke test and distribution sync. Evidence and limits: [REL-01](milestones/v1.47-phases/247.1-close-gap-rel-01-rel-02-releasable-type-guard-and-release-pr/247.1-REL01-EVIDENCE.md).

The maintainer explicitly confirmed PhoenixStorybook with Phoenix LiveView/HEEx now, no React migration, and a possible Fablebook switch only once ready and deliberately chosen. No speculative adapter is in scope. The brand authority is `brand/BRAND.md` and `brand/brand.json`; Accrue remains WIP comparison evidence.

## Earlier quality-roadmap decisions (2026-10-24; retained context)

Source: `.planning/research/QUALITY-ROADMAP-2026-10-24.md`. Old provisional milestone/release forecasts below are history; the current scope and actual shipped diff govern the next package release.

Maintainer decisions, 2026-10-24 (in-session, after a research fan-out):
- D-1: the operator surface fails open, but its docs promise fail-closed. Fix it as a bug in 1.2.0: a mount without `authorize_fn` or the explicit unauthenticated acknowledgement becomes a compile error with a fix-it message.
- D-2: txid reuse after a logical restore. Detect it first with a health finding and docs, then fix the trigger key with a regenerate-triggers upgrade note.
- D-3: raise the supported floor to Elixir 1.17 / OTP 27 in a minor release.
- D-4: retire the parked UI-critic loop to a git tag.
- Operating grants: a standing merge grant for agent quality PRs (all required CI green and automated review clean; public API, defaults, scope, and spend still escalate); release when releasable (the maintainer approves `production-hex`); standard agent spend.
- Maintainer action outstanding: move `HEX_API_KEY` to a `production-hex` environment secret.

## Current position after v1.47 (2026-10-29)

v1.47 closed with 5 phases (including gap phase 247.1), 66 plans, and 13/14 requirements. The audit is `tech_debt`, closed as `override_closeout`. It shipped no Hex release: no merge changed the package, and the CI-only `fix(ci):` #100 opened release PR #101, which was closed unmerged once the `exclude-paths` guard landed. REL-01 is deferred-with-trigger: the first natural release PR, likely v1.48's 1.2.0, must reach green CI with no CHANGELOG-dating PR, with its own Unreleased prose (W-3). Carried items to weigh at the v1.48 baseline: Dependabot #92 (needs a `ci(deps):` PR), deps-health #61, CI-02 drift (main wall 486 s, no regression guard), T-247-46/47 accepted-risk entries, and W-1/W-2 (root-file and `deps:` lock-only release-type gaps). Took 6 calendar days (2026-10-24 to 2026-10-29); phase 247 was the long pole at 37 plans.

## Current position after v1.46 (2026-10-11)

The six approved phases delivered the existing operator investigation and
operations refinement scope. The milestone audit reports no unsatisfied
requirements or broken flows; 24/26 integration paths are fully wired, with the
remaining two satisfying their requirements under explicit visual-evidence
limits. Carry forward the baseline-existing History drawer/header overlap,
dense-typography contract drift, and Redaction empty-category copy for explicit
future disposition. Do not start another broad UI pass by default. Re-derive the
adopter, operator, security, and release baseline using Guide §6 before choosing
the next milestone. No successor is selected.

## Approved UI milestone (2026-10-08)

The maintainer supplied concrete feedback about readable hierarchy, consistent
components/tokens/domain copy, conventional controls, responsive behavior and
bounded automated visual review. Read-only research covered current Threadline
main and Scrypath's post-completion fixes, plus Accrue/Mailglass's ongoing work.
The proposal is refinement of existing operator jobs, with source-bound rendered
evidence and no new paid critic loop. See the preflight record for provenance,
candidate defects, evidence limitations, the adapted prompt and next commands.

GitHub main was verified at 9eefb75c2a45cdc93c6b3d3cac8e7850bc61d7d2 (1.0.1
distribution sync). The earlier 1.0.0 baseline below predates that patch and this
UI feedback; retain it as history, not a veto on evaluating the requested work.
Preserve the dirty planning checkout; later implementation starts from current
main with the planning and product context carried over. The maintainer approved
v1.46, the proposed scope and reuse of the completed research. Milestone setup is complete: all 26 requirements
and the six-phase roadmap are approved. At setup, the next command was `$gsd-execute-phase 239`. Phase 238 completed with source-bound evidence; retain the existing implementation worktree and read its handoff. Impeccable init is complete; equal engineer/operator
priority and code-first are settled. v1.45 and Phase 237 remain complete.

## Strategic thesis

The 2026-05-29 claim of "~92–95% done, default hold" measured the **adopter-facing docs and first-hour path**. It never measured whether capture behaves correctly on real table shapes. A re-derived baseline on 2026-09-25 found gaps that matter to any adopter:

- trigger SQL hardcodes the PK column `id` (`trigger_sql.ex:183-409`), so tables keyed any other way silently store `{"id": null}`
- per-table function names collide across Postgres schemas (redaction bypass)
- long table names raise a misleading error
- no property tests
- deferred dependency advisories and no audit gate
- nightly flake runs burn ~4,300 runner-min/month with no signal
- ~100 public functions without `@spec`

These are quality defects, not new scope. Under the guide §5 they justify milestones without adopter signal. New product scope still needs signal.

## Ladder to 1.0.0 (complete; original estimate was 6–9 weeks)

Actual at v1.45 close (2026-10-07, America/New_York): 1.0.0 shipped to Hex.pm; the milestone took five calendar days, with 7 phases, 47 plans, and 116 planned tasks. The milestone audit passed with disclosed review debt and no blockers. This finished the ladder ahead of the prior mid-to-late October estimate.

Re-estimate, 2026-09-30: two rungs remain. v1.42 took about 1 day and v1.43 took 4 days (10 phases). v1.44 and v1.45 carry more product-code work, so we budget about 1–2 weeks each. That puts 1.0.0 around mid-to-late October 2026, and mid-November is now the conservative upper bound.

| Rank | Version | Theme | Release | Status |
|------|---------|-------|---------|--------|
| 1 | v1.42 | Capture Correctness for Real Table Shapes | 0.11.0 | shipped 2026-09-26 |
| 2 | v1.43 | Supply Chain, CI Economy and Repo Hygiene | 0.11.1, 0.11.2 | shipped 2026-09-30 |
| 3 | v1.44 | Behavioral Depth: Properties, Twins, Telemetry | 0.12.0 | shipped 2026-10-02 |
| 4 | v1.45 | 1.0 API Contract | 1.0.0 | shipped; closeout passed 2026-10-07 |

Scope per rung: `.planning/MILESTONE-GUIDE.txt` §7 (canonical; don't duplicate it here).

## Re-derived baseline (2026-10-08)

**Earlier recommendation, before the UI feedback: narrow sustainment; no new milestone cleared the evidence bar.** On `origin/main` at `edb5138f350f7719778b01a9a85fba49391df32f`, required CI and the minimum/current/latest, browser, dependency-audit, and repo-protection checks pass. Hex, `mix.exs`, and CHANGELOG agree on 1.0.0. There are no open PRs. Open issue #76 refers to an earlier scheduled red SHA (`0d6f36f1`); #61 reports no retired or security-advisory packages, only routine update candidates. Keep both on release-train monitoring, not in milestone scope.

The v1.45 closeout audit has no blockers or open high/critical threats. Its remaining API error-contract findings are narrow patch candidates; re-triage each against current `main` before acting. The operator reconnect seed shipped in Phase 178, and its old open status is corrected in the seed record. The export-queue reconnect control remains a possible small UI follow-up, but no operator incident or maintainer feedback supports a milestone. Existing Sigra integration is shipped, and no current adopter issue identifies a new integration gap.

GSD cross-phase audit on 2026-10-08 found 61 items in 22 archived UAT/deferred files (59 deferred items and two optional Phase 104 editorial checks), zero current-milestone items, and zero parse gaps after normalizing the legacy Phase 06 UAT file. The Windows ledger has 59 open entries, all from archived Phases 198–202; `workflow.windows_enforce` is false. The Phase 235 documentation-routing deviation was waived after checking it on `origin/main`, and both Phase 221 advisories were verified resolved there. Keep this historic audit debt visible; it does not create a new milestone candidate.

The local `milestone/v1.44` checkout is not a current implementation base: its `mix.exs` still reports 0.11.2, while `origin/main` is at 1.0.0. Preserve it and its unrelated local edits; if code work becomes justified, start from a clean branch or worktree at current `origin/main`.

Reopen milestone selection when a reproduced adopter blocker, material operator incident, new security advisory/high-severity finding, or sustained measurable CI/correctness regression clears the guide's bar. Until then, maintain the 1.0.0 release train and take patch-sized fixes individually. At the 2026-10-08 pre-feedback baseline, Phase 237 was the final v1.45 phase and no successor had been selected; subsequent maintainer feedback authorized v1.46 (Phases 238–243), now complete. For the next cycle, start `$gsd-new-milestone` only after a new evidence-backed trigger; further operator UI and wider integrations are not default scope. The paid critic remains parked.

Signal-gated long horizon:
- GDPR erasure of captured rows
- per-table retention
- partitioned tables and RLS
- multiple repos
- external pilot (v1.28)
- compliance packs

## Activation rules

- At `/gsd-new-milestone`, re-derive the baseline and recommend the next evidence-backed outcome (guide §6). The 1.0.0 ladder is complete; do not infer a next milestone from the old rung order.
- At each close, mark the rung shipped, re-estimate the 1.0.0 date, and refresh this table and guide §7.
- **Do not** open compliance-pack / legal-hold / immutable-archive milestones without procurement pressure.
- **Do not** open Pow/bearer auth lane or second reference app without explicit demand.
- **Do not** make operator-UI design the next milestone by default; first re-derive the baseline and confirm the maintainer feedback that would justify it.

## History (condensed)

| Range | Theme |
|-------|-------|
| v1.0–v1.29 | Capture, semantics, exploration, integrations, distribution, first-hour parity (Hex 0.6.0) |
| v1.30–v1.34 | Adoption evidence automation, brand review, local Docker admin UI DX |
| v1.35–v1.40 | Brand identity, light mode, operator design system, page-by-page UI polish, quality baseline + storage schema (0.9.0), automated UI critic (parked) |
| v1.41 | Green, Clean, and Honest: real gates, 0.10.0–0.10.2 |
| v1.42 | Capture Correctness for Real Table Shapes: PK-agnostic, collision-free capture (0.11.0) |
| v1.43 | Supply Chain, CI Economy and Repo Hygiene: audit gate, toolchain pin, PII guard, measured CI cuts (0.11.1, 0.11.2) |
| v1.44–v1.50 | Product-quality ladder completed; bounded operator UI program started and continued through source-bound Storybook slices |

Full per-milestone record: `.planning/MILESTONES.md`. The superseded "hold" arc (2026-06-07) is in git history.

## Current position after v1.50 closeout (2026-11-17)

v1.50 is archived as a local planning milestone with 2 phases, 5 plans and 6/6 requirements. The audit is `tech_debt`; requirements, product goals, integrations and end-to-end flows are complete. Phase 258's verifier remains `human_needed` (product score 5/5) because four edge annotations and two descriptorless prohibitions remain unresolved. The documented `override_closeout` acknowledges one verification item and preserves all six flags; it does not mark them passed or accept a new product risk. No package release or remote push occurred.

The requested maintainer design review remains the next actor boundary. Review the Coverage story's mobile first-view hierarchy and explicit heading metrics, capture any ad-hoc feedback, and do bounded quick cleanup where appropriate. Do not select the next UI milestone until this review and an evidence-backed candidate ranking are complete. Keep persistence/connection safety behind its existing material-failure trigger; this milestone produced no contrary evidence.

Lessons for closeout: freeze downstream phase artifacts before refreshing upstream verification digests; use `init.manager` and verification fingerprints to detect stale reports before archive; keep cheap source/hygiene checks ahead of the focused browser proof; and preserve autonomous engine flags through the documented override path instead of rewriting a verifier status or running routine UAT.


## Current position after v1.49 closeout and v1.50 selection (2026-11-16)

All six v1.48 phases/36 plan contributions/34 requirements pass independent goal/integration checks and candidate CI; PR #105 is on main. The [archive](milestones/v1.48-ROADMAP.md) and [closeout](milestones/v1.48-CLOSEOUT.md) retain completion-time proof and limits; [lessons](research/2026-11-12-autonomous-run-retrospective.md) record the long-run repairs and metadata dependency. REL-01 is observed. Release PR #106 is merged and v1.2.0 is published to Hex; publish verification, package smoke test and distribution sync passed. PR #109 merged the partition weights, and three post-refresh main runs passed all jobs with latest in target 3/3 and min 2/3. Flake Detection #136 passed and closed #90; all 22 applicable checks passed on current main `7ebb3149`. The maintainer approved v1.49 as the first task-coherent UI slice. Follow the multi-milestone UI program and its end-of-milestone review → bounded quick cleanup → next milestone loop. Keep v1.48 complete; do not reopen it.

Phase 256 completed goal verification at 13/13 truths on 2026-11-16, completing all three v1.49 phases. The maintainer reviewed the slice and provided Storybook screenshots; the bounded overlay/preview quick task is complete. v1.49 is archived with `tech_debt` status, 7/7 requirements, three phases, no unsatisfied requirements or broken flows, two non-blocking visual/evidence warnings, and three acknowledged carry-forwards. No fresh browser, runtime, tests or CI were started during closeout. v1.50 is selected for planning as the next bounded UI slice; v1.48 remains complete and closed.
