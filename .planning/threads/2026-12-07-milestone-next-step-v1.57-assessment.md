# Thread: Milestone-next-step assessment for v1.57

**Opened:** 2026-12-07  
**Status:** Scope, requirements, and roadmap approved; stop before Phase 270 discussion.  
**Outcome:** Continue with the selected v1.57 Evidence review slice. Keep release-train dependency and CI maintenance separate.

## Baseline checked

- The latest local archive, `STATE.md`, and `ROADMAP.md` identify v1.56 as complete. Its [milestone audit](../milestones/v1.56-MILESTONE-AUDIT.md) passed with no gaps or recorded tech debt. Phase 269's verification is complete; full suite, hosted CI, browser, and production claims remain limited to the receipts recorded there.
- GitHub `main` is still at the 1.2.0 distribution-docs commit. This checkout is 430 commits ahead and one commit behind its observed `origin/main` ref; treat it as the active milestone checkout, not as an integration candidate. The working tree has existing post-archive edits; preserve them.
- `mix.exs`, the Unreleased changelog, the latest GitHub release, and Hex's published 1.2.0 package agree on package version. No release or distribution milestone is indicated.
- The Dec 7 scheduled [full-project browser run](https://github.com/szTheory/threadline/actions/runs/47754617626) passed. [Dependency Health](https://github.com/szTheory/threadline/actions/runs/47777663029) failed on the Plug 1.20.3 advisory. [Branch Protection](https://github.com/szTheory/threadline/actions/runs/47766831112) failed its main protection-contract assertion. Flake Detection, Community Health, and Environment Protection passed that day. These are scheduled runs on `main`, not fresh verification of this checkout.
- The one open PR, [#92](https://github.com/szTheory/threadline/pull/92), is a grouped GitHub Actions dependency update. Its latest checks include failures in the required CI aggregate, current build/test, and dependency audit; its desktop/mobile browser jobs passed. The open [issue #112](https://github.com/szTheory/threadline/issues/112) records the Plug advisory.
- The [OSV advisory](https://osv.dev/vulnerability/EEF-CVE-2026-120287) affects Plug versions before 1.20.4 in multipart parsing. The [Plug 1.20.4 changelog](https://hex.pm/packages/plug/1.20.4) records the fix. Root, bench, and example locks in this checkout use 1.20.4; `main` still uses 1.20.3. Keep the existing dependency patch on the release train. Do not pull dependency changes into the Evidence UI milestone.
- The seed scan found active SEED-008 (general operator-UI carry), dormant scenario/CLI ideas, and no seed specific to Evidence. The one pending local TODO concerns an ephemeral PostgreSQL wrapper. None changes the approved Evidence scope.

## Candidate ranking

1. **Evidence review — selected.** The existing `/audit/evidence` LiveView has URL selection, query behavior, host-owned authorization, and mounted test owners, but the PhoenixStorybook catalog lacks its Evidence screen and complete walkthrough. Returning from proof history also drops the selected reference. This is a bounded, evidence-backed operator task with a direct success measure: the catalog traces the whole task, and mounted owners preserve the real route and authorization behavior.
2. **Release-train dependency and branch-protection repair — separate lane.** The known Plug advisory and current scheduled/PR failures are concrete maintenance signals. The fixed dependency locks are already in this checkout. Integrate and verify that work through the release train; it does not change the approved Evidence scope or justify a storage/API/access-policy expansion.
3. **Coverage readiness and Actor History — later UI slices.** These remain the next ranked jobs in the rolling arc after Evidence. No new adopter report, access failure, or measured performance issue superseded them in the current scan.
4. **Adopter integrations and CLI/API — deferred.** No new sustained adopter request or specific remote-agent job was found. Keep the existing CLI/API seed dormant and do not invent a pilot.

## Scope recommendation

Proceed with the confirmed v1.57 scope: one first-time path from Retention's generic evidence handoff to the selected Offboarded Co retention-run record, exact-reference proof history, and return; a repeat-review entry; production-rendered PhoenixStorybook examples for populated, no-match, read-failure, and host-capability-disabled states; and mounted proof for host authorization, query behavior, and navigation. Preserve the summary-only Evidence projection, current route/API values, storage contract, access policy, and separate Retention behavior.

Keep the record a retention boundary example. `Proven` is the recorded snapshot claim; no UI or fixture implies a new purge verification, complete capture guarantee, or authenticated provenance. Keep authentication denial in mounted route proof, omit inert Retry from static failure stories, and mark the absent loading state not applicable in the canonical inventory.

## Limits and blind spots

- This assessment uses current source, planning artifacts, GitHub's public repository/actions API, and primary package/advisory sources. It did not run tests or start an app, database, or browser.
- There is no new external-adopter evidence in the checked open project signals. Fixture review can improve task clarity but cannot establish that an external operator understands the screen.
- Main's scheduled failures and the open Dependabot PR are not proof of failures in this checkout. Conversely, the local Plug lock patch is not integrated into main or a new Hex release.
- The source branch is substantially diverged from main and contains existing edits. Roadmap work must continue in this checkout and avoid broad staging or release claims.

## Downstream path to done

After requirements and roadmap approval, discuss Phase 270 before writing plans. The phase should keep catalog rendering, mounted route behavior, and accessibility evidence as separate proof owners. Start with inexpensive inventory/source/story contracts, then focused Storybook and mounted Evidence/auth owners, followed only by the bounded browser case needed for changed URL behavior. Review keyboard order and visible focus, long-reference reflow at 320 CSS pixels, both themes, and hierarchy/language from the approved brand. Do not claim full-suite, successful retry recovery, human comprehension, or hosted CI without matching evidence.

The role fan-out and primary-source recommendations are recorded in the [selection note](../research/2026-12-07-evidence-review-milestone-selection.md) and [source report](../research/2026-12-07-evidence-review-primary-sources.md). The [canonical journey inventory](../../examples/threadline_phoenix/e2e/support/operator-journey-inventory.json) remains the only route/job/state/fixture/proof ledger.
