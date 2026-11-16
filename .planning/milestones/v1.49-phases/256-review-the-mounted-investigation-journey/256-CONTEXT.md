# Phase 256: Review the Mounted Investigation Journey — Context

**Gathered:** 2026-11-15  
**Status:** Ready for planning  
**Source:** Maintainer-approved v1.49 milestone, rolling roadmap, and Phase 254–255 artifacts

<domain>
## Phase Boundary

Complete the approved Acme #4521 Support investigation slice through its mounted Home → Timeline → Transaction → History drawer → Row history journey. Keep this as the final phase of v1.49, a useful increment in the maintainer's longer UI program, not an attempt to finish Threadline's UI. After v1.49 closes, pause for the maintainer's whole-milestone review and feedback before selecting the next UI milestone.

</domain>

<decisions>
## Approved Decisions

### Scope and product behavior
- Preserve existing Phoenix LiveView/HEEx routes, supported query, return, focus, and read behavior. This phase may correct visual styling only when a matched baseline confirms the Phase 255 contract mismatch on this journey.
- Join the existing seeded #4521 Home-to-Timeline and whole-investigation evidence where needed. Keep synthetic `posts` scenarios distinct from ordinary Acme #4521 proof; retain runtime-resolved database IDs.
- Reuse existing E2E, Storybook, accessibility, and investigation-capture owners. Add no new dependency, CI job, product route, public API, fake UI behavior, broad catalog, or giant viewport/state matrix.
- Keep ordinary and stress data separate, preserve redaction, and do not claim that automated/agent review proves operator comprehension.

### UI and evidence
- Use the approved `brand/` sources, production components, existing Threadline vocabulary, and Phase 255 UI contract. A known issue moves into this phase only if it is confirmed on the mounted Acme #4521 surfaces and can be fixed within the selected shared visual owner; otherwise record it for the rolling UI program.
- Keep exact source-bound matched before/after evidence for the same job, route/state, ordinary fixture/materialization, container, browser, viewport, DPR, theme, motion setting, and measured zoom. Preserve capture bytes and hashes; never overwrite evidence.
- Check cheap format, fixture/story contracts, and inventory consistency before slower mounted browser and capture checks. Verify only changed owners and selected journey states.
- Treat browser zoom as unverified unless the capture records an actual measured/read-back zoom; do not infer it from CSS viewport width or a default setting.

### Review loop and boundaries
- Follow the user's direction for a systematic, multi-milestone UI program: map jobs, domain language, supported routes/states, and complete flows into PhoenixStorybook over repeated bounded increments.
- Do not advance beyond Phase 256 or close v1.49 before final verification. At milestone close, surface the review findings; then use bounded `$gsd-quick` cleanup for the maintainer's feedback before choosing more UI scope.
- Keep v1.48 complete and closed. Persistence/connection safety remains later unless fresh bounded evidence changes its priority.

</decisions>

<canonical_refs>
## Canonical References

- `.planning/ROADMAP.md` — Phase 256 requirements and success criteria.
- `.planning/REQUIREMENTS.md` — VERIFY-01 and EVIDENCE-01.
- `.planning/MILESTONE-ARC.md` — approved v1.49 scope and multi-milestone review loop.
- `.planning/phases/254-scope-the-core-investigation-stories/254-STORY-MAP.md` and `254-VERIFICATION.md` — task map and evidence boundaries.
- `.planning/phases/255-storybook-the-core-investigation/255-UI-SPEC.md`, `255-UI-REVIEW.md`, `255-VALIDATION.md`, and `255-VERIFICATION.md` — UI contract, findings, passing checks, and limits.
- `.planning/phases/256-review-the-mounted-investigation-journey/256-RESEARCH.md` and `256-UI-SPEC.md` — current proof owners and UI contract for this phase.
- `AGENTS.md`, `brand/BRAND.md`, and `brand/brand.json` — project constraints and approved identity.

</canonical_refs>

---

*Phase: 256-review-the-mounted-investigation-journey*
*Context recorded: 2026-11-15 from the maintainer's approved scope and existing project decisions*
