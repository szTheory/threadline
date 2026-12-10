# Next milestone selection research — 2026-11-25

**Status:** The maintainer selected v1.55 Export-first on 2026-11-25. Milestone initialization is in progress; no phase is active and no product source has been restored. v1.52, v1.53, and v1.54 remain archived. The backup branch remains preserved.

## Checkout reconciliation

- The authoritative planning checkout is on `gsd/v1.54-handoff` at `8a815b91`. It contains `origin/main` at `7ebb3149` and is 360 commits ahead with none behind. The working tree changes at the start of this selection were the post-archive reconciliation documents and forensic report; no source changes were present.
- The preserved local branch `backup/ui-stash-20261125` points to `f7845b05`. It remains intact and has not been pushed. Its tree differs across 84 tracked paths and its stash parent retains 20 untracked files; it mixes candidate story files with shared UI, CSS, fixtures, inventory, and tests. It is not a safe bulk restore.
- The retained Phase 260 worktree/preview remains in the handoff and was not changed.
- `gsd-next` currently classifies this no-active-milestone state as `needs-first-phase` and suggests discussing phase 1. That route does not fit the state. After a milestone is selected, use the new-milestone workflow; do not initialize a phase directly.

## Fresh baseline

- GitHub `main` is `7ebb3149`; recent scheduled checks on that SHA passed except Dependency Health. The 2026-11-25 Dependency Health run failed in its final non-clean-result step after classification and issue update; issue #112 remains open for the advisory finding. Do not call this a fresh full-CI pass.
- PR #92 is the only open PR. It is release-train dependency maintenance and still has three failed checks. Keep it separate from product milestone scope.
- Hex.pm and `CHANGELOG.md` agree that 1.2.0 is the latest published package version. No newer release or product blocker changes the candidate ranking.
- Archived verification remains historical: v1.52 and v1.54 readers are stale; Phase 264's v1.53 verifier has no source digest. None establishes that absent current-source files exist.

## Candidate comparison

### Recommended: Export lifecycle source/catalog reconciliation

The exact Phase 262 planned Export component and flow stories are absent from current `HEAD`, as are their catalog and inventory entries. Current fixtures and `ExportStatusLive.Components.job_history/1` exist, so the planned stories can use current production renderers. But the current presentation still uses generic status mapping; the preserved story design assumes readiness-specific status meaning such as ready-to-download and unavailable-to-download. Denied-state copy also needs to match the task. Therefore this is a small production-presentation change plus a bounded catalog slice, not a story-file-only restore.

This is the narrowest task-coherent way to make the confirmed archive/source mismatch useful to an actual operator task. It is lower-risk and easier to prove than rebuilding the missing Actor History renderer. Its main value is clear Export outcome meaning and a trustworthy review catalog; it does not change export generation, authorization, or protected download behavior.

### Rejected as one combined milestone: Export + Actor History + Redaction

These are three distinct jobs with different production changes. Actor History needs renderer APIs absent from `HEAD`; the saved component file is incomplete because the saved caller invokes `actor_activity/1` but the module does not define it. Redaction's two planned stories can call the current inspection function, but the current production presentation does not distinguish the planned mismatch and missing-trigger states; stories alone would misrepresent them. Combining all three would optimize historical checklist cleanup over one user outcome.

Keep the planned Actor History and Redaction gaps visible as separate candidates. Exclude the extra Actor History outside-window story and two unplanned Redaction component stories unless later evidence justifies them. Do not reuse broad shared CSS or inventory patches from the backup.

### Other candidates

- **Evidence UI slice:** The canonical inventory has a real Evidence task and current mounted owners, but no current runtime defect is reported. It is a reasonable later direct-job candidate if new review evidence changes the ranking.
- **Sustainment:** This avoids milestone work but leaves a confirmed archive/source/catalog mismatch without a guard against repeating it.
- **SEED-008 operator-UI backlog:** It remains active but is not added wholesale. Its historical Export screenshot regression finding is not a current baseline; do not regenerate it without current, source-bound evidence. Reassess only the specific proof affected by this slice.
- **Redaction multi-exclusion parser:** Remains a separate dormant, unreproduced SEED-009 investigation; it is not part of the Export slice.

## Selected scope

**Selected milestone:** v1.55 — Export lifecycle source/catalog reconciliation.

**Goal:** Make Export's ready, unavailable, and denied outcome meanings consistent across the production presentation, PhoenixStorybook catalog, and canonical journey inventory, with current-source proof.

**In scope:**

- Add only the readiness and denial presentation behavior needed for the planned Export outcomes, using current production APIs and the existing Export job/fixture.
- Restore the planned `export_job_history` component story and `operator_export_status` flow story; register them in the existing Storybook indexes and `operator-journey-inventory.json`.
- Use the existing `storybook_stories_test.exs` owner to prove those stories render through current production components and fixture data.
- Strengthen the existing `operator-route-evidence.test.ts` owner with an explicit plan-derived expected story set so an artifact omitted from both source and inventory is detectable.
- Run the affected mounted Export owner only if the production presentation change alters its current user-visible behavior. Do not repeat the historical broad browser or root-suite runs unless the selected scope introduces a claim that needs them.

**Out of scope:** Reopening archived phases or changing their old verdicts; restoring the backup wholesale; changing export generation, authorization, route, database, download, or public APIs; broad shared styling; release, push, or publication.

**Carry forward:** Actor History and Redaction gaps remain unselected and archived. Re-rank them against direct operator-job candidates after this slice and current evidence.

**Success evidence:** Both planned Export stories and their inventory/index links exist; story rendering and an omission-sensitive source/catalog contract pass against current source; any changed mounted Export presentation is covered by its existing owner. These are new successor-scope results, not retroactive Phase 262 verification.

## Selection record

The technical and adversarial reviews narrowed the original cross-milestone carry-forward to Export first because Actor History and Redaction require independent production work. The maintainer selected this scope. Active planning artifacts may now be created for v1.55; keep the archives closed and the backup branch untouched.
