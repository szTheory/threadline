# Phase 256 Plan 02 — Deferred Items

These items do not block the selected Acme #4521 investigation or justify broadening this plan.

| Item | Observation and consequence | Disposition / next owner |
| --- | --- | --- |
| UI-256-01 | The Home health badge says `public: 8 not audited` without naming what is counted. The independent visual review found no task blocker, but operators may not know what the number represents. | Carry into the rolling UI backlog. The next UI milestone planner should clarify the unit or surrounding explanation when that health surface is next in scope, after maintainer feedback. See [256-UI-REVIEW.md](256-UI-REVIEW.md). |
| EVIDENCE-256-01 | The matched Transaction content screenshots stop partway through the lower second change card. This limits visual claims about those unseen fields; it does not show that the mounted page clips them, and selected behavior/value checks remain separate. | Accept as an explicit proof limit. The next evidence owner should add a matched scrolled capture if a later change needs a visual claim about the lower fields. See [256-UI-REVIEW.md](256-UI-REVIEW.md). |
| OPS-256-01 | Stopping each task-owned Phoenix app logged a `Threadline.Export.CleanupTask` Postgrex connection ownership timeout at 60 seconds. Shutdown completed, the pair DB and selected history hashes stayed unchanged, and no test or capture failed. This observation does not prove data loss or a material cleanup/connection failure. | Defer to the persistence/connection workstream for bounded reproduction only if warranted by later evidence. The milestone planner owns reprioritization; do not promote safety ahead of the multi-milestone UI program on this shutdown log alone. See [256-VALIDATION.md](256-VALIDATION.md). |
