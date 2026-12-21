# Deferred and Out-of-Scope Findings — Phase 270

Status reconciled after the final Phase 270 browser proof and milestone integration audit on 2026-12-08.

## Carried outside Phase 270

- The broad Plan 270-01 walkthrough owner included WALK-04-02, whose Redaction assertion expects stale copy (“Compare the configured redaction policy”). That wording is absent from the current `PolicyRedactionLive` source. The separate focused WALK-04-01 Evidence receipt passed; the Redaction correction remains outside this milestone.
- The broad Plan 270-01 Storybook owner recorded 52 tests with four failures before Plan 270-02 reconciled the Evidence story references. Its catalog-discovery failure also named four unrelated, already-dirty group/section stories. The other failures concerned an Acme transaction fixture expectation, a group-story allowlist, and an Acme transaction documentation contract. The broad owner was not rerun after the Evidence references were added; only the focused Evidence render and inventory owners are claimed as passing.
- The broad Plan 270-02 source owner recorded 21 tests with 14 passing and seven failures around unrelated dirty catalog, Acme/Coverage locator, brand/carry, semantic identity, and Retention source-anchor records. The Evidence-specific ownership contract passed in that run and passed again after the exact browser proof locator was added. The broad owner remains unverified after that narrow correction.
- The focused WALK-04-01 receipt reports three tests, zero failures, and two excluded siblings. It logged initial PostgreSQL connection errors before its helper created and migrated the isolated partition database; the selected test then passed. The separate broad walkthrough owner included the failing WALK-04-02 Redaction assertion. Startup noise is retained as invocation history, not an Evidence defect.
- The final focused renderer and mounted-navigation results from the review-fix report are attributed there; raw logs were not retained. The source review corroborated those fixes, and the phase verification keeps this evidence limit explicit.
- Nyquist coverage was reconciled from the retained requirement-specific receipts; `270-VALIDATION.md` is now `validated` and `nyquist_compliant: true`. This records scoped automated coverage, not a passing broad suite. No additional browser execution is authorized or needed.

These items do not block the selected Evidence review requirements. No full browser suite, full root suite, hosted CI, production behavior, successful retry recovery, or real retention purge is claimed.
  status: acknowledged
