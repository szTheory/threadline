# Roadmap: Threadline

## Milestones

- [x] **v1.48 Threadline Admin: brand and complete journeys** — Completed and closed; six phases (248–253), 34/34 requirements. PR #105 and the v1.2.0 release handoff are complete. [Archive](milestones/v1.48-ROADMAP.md), [audit](milestones/v1.48-MILESTONE-AUDIT.md), [closeout](milestones/v1.48-CLOSEOUT.md).
- [x] **v1.49 Storybook-led Core Investigation UI** — Completed 2026-11-16; three phases (254–256), 7/7 requirements, no unsatisfied requirements or broken flows. Audit status is `tech_debt`: two non-blocking story/evidence freshness warnings and three acknowledged carry-forwards remain explicit. This was a planning milestone, not a package release. [Archive](milestones/v1.49-ROADMAP.md), [audit](milestones/v1.49-MILESTONE-AUDIT.md), [requirements](milestones/v1.49-REQUIREMENTS.md).
- [ ] **v1.50 Storybook Brand Foundation and Coverage Readiness** — Selected as the next UI milestone. Establish trustworthy current Storybook rendering, correct shared production styling to the approved brand, and carry one missing supported JTBD (Coverage readiness) into a faithful story if the current renderer supports it. Detailed scope and phases are being prepared; this does not complete the longer UI program or promise a package release.

Earlier milestones and their archives are recorded in [MILESTONES](MILESTONES.md).

## Rolling Horizon

1. **v1.50 — Preview foundation and Coverage readiness:** establish the served checkout and assets first; recheck the reported pages against current code; apply approved brand guidance to Threadline content and shared operator styles while keeping PhoenixStorybook's own chrome recognizable; then add one static Coverage job slice from the canonical inventory only if it can reuse the production renderer without a duplicate screen or fake behavior.
2. **Continuing operator UI program — several or many milestones:** systematically map supported jobs, routes, actors, domain language, data and applicable states into PhoenixStorybook and mounted journeys. Work one coherent slice at a time, keep functional/API churn low, and leave unsupported states explicit. At each milestone end, the maintainer reviews the result and provides feedback; handle bounded `$gsd-quick` cleanup before moving to the next UI slice. The overall program has no arbitrary screen quota or finish date.
3. **Later, evidence-triggered — persistence and connection safety:** test restore transaction grouping and Retention/Export coordination through PgBouncer. Promote this ahead of UI only if a bounded check proves material data or cleanup failure. A confirmed restore-key fix that changes the published additive-only 1.x storage contract requires a deliberate 2.0 migration.
4. **Then — measured performance and scale:** refresh supported-PostgreSQL trigger-on/off benchmarks and measure timeline/retention workloads before proposing optimization or public defaults.
5. **Later/triggered — ecosystem integrations or dependency work:** use a concrete adopter job to prioritize Sigra/Mailglass integrations; prune dependencies only when consumer-footprint or security evidence supports the change.

## Current Position

v1.49 is archived and closed. Its seven requirements and three phases are complete; the audit has no unsatisfied requirements, broken integrations, or incomplete user flows. The remaining visual-proof limits and three approved carry-forwards are retained in the archive and `STATE.md`. v1.48 remains complete and closed. The next milestone is v1.50, a bounded step in the continuing UI program; its phase breakdown is being prepared from the approved upstream research and current inventory.

## Next

Complete v1.50 requirements and phase planning. Start with the Storybook preview's current source/assets, then review shared brand rendering and the Coverage readiness story fit. Keep the end-of-milestone maintainer review → bounded quick cleanup → next UI slice loop.
