# Roadmap: Threadline

## Milestones

- [x] **v1.48 Threadline Admin: brand and complete journeys** — Completed and closed; six phases (248–253), 34/34 requirements. [Archive](milestones/v1.48-ROADMAP.md), [audit](milestones/v1.48-MILESTONE-AUDIT.md), [closeout](milestones/v1.48-CLOSEOUT.md).
- [x] **v1.49 Storybook-led Core Investigation UI** — Completed 2026-11-16; three phases (254–256), 7/7 requirements, no unsatisfied requirements or broken flows. Non-blocking visual/evidence warnings and three approved carry-forwards remain explicit. [Archive](milestones/v1.49-ROADMAP.md), [audit](milestones/v1.49-MILESTONE-AUDIT.md).
- [x] **v1.50 Storybook Brand Foundation and Coverage Readiness** — Archived 2026-11-17; two phases, five plans, four tasks, 6/6 requirements. The audit is `tech_debt` with `override_closeout`; Phase 258's product score is 5/5 while six engine flags remain unverified and visible. This is a planning milestone, not a package release. [Archive](milestones/v1.50-ROADMAP.md), [requirements](milestones/v1.50-REQUIREMENTS.md), [audit](milestones/v1.50-MILESTONE-AUDIT.md).

Earlier milestones and their archives are recorded in [MILESTONES](MILESTONES.md).

## Current Position

v1.50 is closed and its phase records are archived. Phase 257 verification is current at 11/11; Phase 258 product verification is 5/5, with canonical status `human_needed` for four unresolved edge annotations and two descriptorless prohibitions. The closeout acknowledgement did not change that status or clear those flags.

The maintainer is the next actor for the requested Coverage design review. Review the first-view hierarchy at 320/375px and the story heading's explicit metrics, then capture feedback and complete bounded quick cleanup where appropriate. No next milestone is selected until that review and evidence-backed candidate ranking are complete.

## Rolling Horizon

Continue supported-job/story coverage one coherent slice at a time over several or many milestones. Preserve the live ranking in [MILESTONE-ARC](MILESTONE-ARC.md): persistence/connection safety promotes ahead of UI only on a bounded proof of material failure; performance work begins with measurements; integrations and dependency work require concrete adopter or footprint/security evidence. Existing restore-key compatibility constraints remain unchanged. See the [research and verification policy](conventions/research-verification-and-efficiency.md).
