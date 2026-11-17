# Milestone v1.50 Requirements: Storybook Brand Foundation and Coverage Readiness

**Status:** Approved scope. Phases 257 and 258 are complete; all six requirements are satisfied. The v1.50 milestone remains open for the requested maintainer design review and closeout. Selected from the approved multi-milestone operator UI direction after v1.49 closeout and current inventory/source comparison. This is a planning milestone, not a package release.

## Goal

Make PhoenixStorybook a trustworthy, brand-correct place to review Threadline's operator UI, then add one missing supported job slice for Coverage readiness without duplicating the production interface or claiming static stories prove live behavior.

## Requirements

### Preview and brand foundation

- [x] **PREVIEW-01:** Before diagnosing older screenshots or changing shared styling, establish the current checkout, served CSS/JS/font assets, Storybook route, viewport, zoom and theme. Recheck the reported Storybook examples against that source and classify only issues reproduced on the current revision.
- [x] **BRAND-01:** Threadline content in the Storybook preview follows the signed-off `brand/` guidance through existing shared production style owners. The approved typefaces actually load and dark/light roles render as intended. PhoenixStorybook's own tooling chrome remains recognizable and outside Threadline rebranding.

### Coverage readiness story

- [x] **COVERAGE-01:** PhoenixStorybook contains one deterministic, clearly static slice for the supported `job.operator-coverage-readiness` job (`/coverage`), connected to its audience, domain purpose, ordinary fixture and represented state in the canonical operator journey inventory. It reuses the production renderer or a small shared presentational extraction; it does not duplicate the screen or invent unsupported states.
- [x] **BOUNDARY-01:** Static Coverage examples do not claim to perform schema selection, refresh, authorization, route/query changes, database reads or remediation. Those remain owned by the mounted LiveView and its existing tests. Any visible controls that are inert in Storybook are disabled or plainly identified as illustrative.

### Evidence and regression scope

- [x] **EVIDENCE-01:** Focused before/after evidence for the changed preview and Coverage slice is tied to the final source and served asset identities, fixture/state, theme, viewport and zoom. It shows the relevant content and checks local overflow/clipping at representative existing widths. Record proof limits; do not infer current defects from pre-fix captures.
- [x] **VERIFY-01:** Existing token, Storybook contract, mounted route and browser owners are reused where they cover the changed behavior. Run cheap consistency checks before longer checks; add no dependency, broad state/viewport matrix or recurring CI lane without measured evidence. Any renderer extraction preserves the mounted route's supported behavior.

## Future Requirements

- Continue cataloguing supported operator jobs, actors, domain language, states and complete journeys over several or many milestones, with maintainer feedback and bounded `$gsd-quick` cleanup between slices.
- Re-disposition the remaining SEED-008 findings when a selected slice and current evidence make each one directly relevant. Do not bulk-import the seed into this milestone.
- Keep persistence/connection safety, measured performance, and adopter-driven integrations in the rolling roadmap; promote only on their recorded triggers.

## Out of Scope

- Reopening v1.48 or changing Threadline's approved brand identity.
- Rebranding PhoenixStorybook's own chrome; introducing a white-label/login API, public component package, runtime-token migration, React migration, speculative Fablebook adapter, or a new dependency.
- Rebuilding the entire Storybook catalog, adding static fakes for route/auth/database/download/focus behavior, changing production workflow semantics, or broad cleanup of every UI carry item.
- Treating the November 15 screenshots as proof of the current render; running a giant screenshot matrix or adding a new permanent CI lane without measured benefit.
- Package version changes, Hex publication, remote pushes, or runtime safety/retention/export work unrelated to a reproduced preview defect.

## Traceability

| Requirement | Phase | Status |
| --- | --- | --- |
| PREVIEW-01 | Phase 257 | Complete |
| BRAND-01 | Phase 257 | Complete |
| COVERAGE-01 | Phase 258 | Complete |
| BOUNDARY-01 | Phase 258 | Complete |
| EVIDENCE-01 | Phase 258 | Complete |
| VERIFY-01 | Phase 258 | Complete |

Coverage: 6/6 requirements mapped exactly once and complete; no orphaned or duplicate mappings. PREVIEW-01 and BRAND-01 are complete, as are the four Phase 258 requirements. The roadmap is approved. Coverage renderer fit was established during planning and verified in the implementation; a documented defer would not satisfy COVERAGE-01 and would require an explicit scope revision.
