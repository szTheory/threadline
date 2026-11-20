# Phase 263: Complete the Export Task and Return to Search — Context

**Gathered:** 2026-11-19  
**Status:** Ready for planning  
**Source:** Approved v1.52 requirements and Phase 262 handoff

## Phase Boundary

Prove the existing `job.operator-export-status` task on the mounted operator surface: preserve the committed Timeline query through export creation, status review, protected download, and return. Finish the bounded responsive and keyboard acceptance for the changed export UI. Do not add export capability, alter authorization or persistence, change routes, expand to the separate export-response job, or claim whole-product UI completion.

## Decisions Already Approved

- **D-01 (FLOW-01):** The mounted route remains authoritative for committed query scope, export creation, refresh, protected download, denial, invalid source, and return. Storybook remains a static catalog and cannot claim these behaviors.
- **D-02 (A11Y-01):** Check the changed export UI at 320px and 1280px in light and dark modes. Assert no root horizontal overflow, visible words for status meaning, keyboard reachability for actions, and perceivable focus.
- **D-03:** Reuse the existing mounted owners in `operator-journey-inventory.json`: `operator-route-states.spec.ts` for lifecycle and search return, `operator-features.spec.ts` for support denial, and `operator-accessibility.spec.ts` for responsive/theme/keyboard proof. Keep each scenario reference attached to the existing job and route.
- **D-04:** Prefer extending those owners only where the new Phase 262 status labels or explicit acceptance are not yet asserted. Do not create a duplicate proof ledger, screenshot matrix, or new CI lane.
- **D-05:** Run one bounded browser case per invocation with retries disabled, a fresh numeric test partition, `DB_HOST=127.0.0.1`, and `DB_PORT=5433`. Keep the port 4100 Storybook process and the PostgreSQL service running. Do not probe or use port 5432.
- **D-06:** No unresolved UX, architecture, dependency, or public-contract decision remains for this phase; implementation should follow the current production renderer and test owners.

## Existing Owners and Evidence

- `examples/threadline_phoenix/e2e/tests/operator-route-states.spec.ts` already covers Timeline → queued export → ready download response → return to the exact committed filters, plus seeded status and invalid-context states.
- `examples/threadline_phoenix/e2e/tests/operator-features.spec.ts` owns the mounted support-user denial state and ensures denied users cannot queue or download exports.
- `examples/threadline_phoenix/e2e/tests/operator-accessibility.spec.ts` already owns the export queue, keyboard focus, selected theme, 320/1280 widths, and root-overflow checks.
- `examples/threadline_phoenix/e2e/tests/operator-prove-mobile.spec.ts` owns dense mobile export-state and no-download assertions; its missing-file copy was updated in Phase 262.
- Phase 262's Storybook component, screen, and flow stories remain static and are not acceptance owners for mounted behavior.

## Scope Fence

Preserve every existing browser/no-retry/resource stop. Run only the named selected browser cases through the existing runner. Do not run the full default browser or root suite, real browser zoom, native clipboard, foreground interaction, or screenshots. If the required focused browser runtime cannot be launched within those limits, keep the failure evidence and report the specific remaining acceptance gap; do not repeat a failed attempt without a diagnosed cause and available authorization.

---

*Phase: 263-complete-the-export-task-and-return-to-search*
*Context derived from approved v1.52 scope; no new maintainer decision requested.*
