---
id: SEED-008
status: active
planted: 2026-10-25
planted_during: v1.47 Phase 246
scope: small
related: SEED-005
register: .planning/phases/246-debt-closeout-and-critic-retirement/246-DEBT-REGISTER.md
reopened: 2026-11-19
reopened_reason: >-
  The operator-UI program is active and the maintainer completed live review;
  historical carry items need re-triage against current code and jobs.
audit_acknowledged:
  milestone: v1.53
  at: 2026-11-20
  status: active
---

# SEED-008: Operator-UI backlog (reopened for current triage)

## Why

Operator-UI design work is active as a multi-milestone program. Phase 246 (DEBT-01) routed
the observations below here as non-blocking findings. Their original acknowledgment remains
historical; it does not prove that each issue still exists or needs work. Re-check an item
against the current route/job, production component, approved brand, and existing proof
before promoting it. This seed is backlog, not a second UI inventory or a bundle of work
automatically included in the current milestone.

## Scope

- **DR-243-01 (medium visual-clarity risk).** At the reviewed desktop width the History
  drawer title sits partly under the fixed header. Close stays visible, and the accepted
  baseline has the same geometry (`.planning/milestones/v1.46-MILESTONE-AUDIT.md:121`).
- **Typography.** Dense views use type sizes outside the approved four-size Phase 243
  contract. The final v1.46 UI review scored 17/24 (`v1.46-MILESTONE-AUDIT.md:122`).
- **Redaction copy.** The empty-category labels in
  `lib/threadline/operator_surface/live/policy_redaction_live.ex:450-454` read awkwardly
  next to the zero-row heading.
- **The 10 screenshot-regression baselines.** The failures are
  `examples/threadline_phoenix/e2e/tests/operator-screenshot-regression.spec.ts:108/:115/:136/:145`
  (dense Timeline, row-history drawer, Exports, Retention; WINDOWS rows 14-17 and 62; the
  baselines were last written in 180-04 and have been proven pre-existing) plus
  `operator-screenshot-regression.spec.ts:101` ("global chrome and Home workflow launchers
  stay stable"), each on desktop-chromium and mobile-chromium. For `:101` the full-page Home
  screenshot height drifted: the committed `home.png` baseline is 1281 px desktop / 2013 px
  mobile, origin/main `23178fb0` renders 1274 / 2048 px, and it already fails before the
  phase-246 slices at `614cb1fd`. The 246-07 D-24 gate found it; register row
  `UI-HOME-SHOT-101` records it. Until the UI work reopens, a healthy standalone browser lane
  has exactly these 10 failures; any other failure, or a different failing set, is a
  regression. Regenerate the baselines only as part of that UI work.
- **Degraded timeline twin.** Untangle the degraded timeline twin from v1.46 evidence
  custody. This is follow-up work for when the UI reopens (246-CONTEXT deferred ideas).

## Scenario portfolio evidence (2026-11-20)

A read-only scan found the fictional showcase concepts Chatly, Logistify, Finanza,
Shopadelic, and Clinicly; Logistify spans operator-console, shipper-portal, and driver-app
books. Their brand books and records were available in a preserved Fablebook snapshot; the
current checkout keeps the twin catalog but not those host or brand files. Treat the
material as scenario inspiration, not runnable adopters or production data.

Keep the Acme help desk as Threadline's primary adoption story, Globex as a second tenant,
and Offboarded Co only as a retention boundary. Add scenario variety incrementally through
the existing PhoenixStorybook catalog and `operator-journey-inventory.json`, not a second
registry. Logistify is the first useful variant: dispatch handoffs exercise human,
service-account, and job actors, failed stops, reassignment, and time-ordered transactions.
One follow-up journey could connect a driver's failed-stop report, a dispatcher
reassignment, and the sync account recording the resulting status.
The Actor History preview now uses a fictional `route-sync` service account and delivery
records inspired by that setting. Vary the business context, actor mix, record changes,
timestamps, and failure conditions while keeping Threadline's UI in the approved Threadline
brand. Make ordinary values plausible and internally consistent; keep stress data separate.

Shopadelic's order, inventory, and refund flows are a later candidate. Clinicly and Finanza
can illustrate access denial or sensitive record changes only when the copy and scopes do not
imply compliance guarantees Threadline does not make. Chatly and Classwell are lower-priority
sources until the durable-record scenarios are covered. Create a new adopter concept only if
the existing scenarios leave a concrete coverage gap. Connect every new ordinary/error/
boundary scene to the existing route/job/state/fixture/proof inventory and keep mounted
behavior checks separate from static previews.

## Done-when

Each item is revalidated and either connected to a current job and scheduled in a bounded
milestone, or marked stale/closed with evidence. The ten historical screenshot failures are
not a present-day baseline until the current owner reproduces the same set; regenerate only
as part of a relevant UI slice with matched source-bound evidence.
