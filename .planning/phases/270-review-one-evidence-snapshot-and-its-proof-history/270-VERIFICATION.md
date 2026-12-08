---
phase: 270-review-one-evidence-snapshot-and-its-proof-history
verified: 2026-12-08T04:26:45Z
status: human_needed
score: 5/6 must-haves verified
covered_files: [".planning/phases/270-review-one-evidence-snapshot-and-its-proof-history/270-01-PLAN.md",".planning/phases/270-review-one-evidence-snapshot-and-its-proof-history/270-01-SUMMARY.md",".planning/phases/270-review-one-evidence-snapshot-and-its-proof-history/270-02-PLAN.md",".planning/phases/270-review-one-evidence-snapshot-and-its-proof-history/270-02-SUMMARY.md",".planning/phases/270-review-one-evidence-snapshot-and-its-proof-history/270-03-PLAN.md",".planning/phases/270-review-one-evidence-snapshot-and-its-proof-history/270-03-SUMMARY.md","examples/threadline_phoenix/e2e/support/operator-journey-inventory.json","examples/threadline_phoenix/e2e/support/operator-route-evidence.test.ts","examples/threadline_phoenix/e2e/tests/operator-route-states.spec.ts","examples/threadline_phoenix/lib/threadline_phoenix_web/router.ex","examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/evidence_fixtures.ex","examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/evidence_preview.ex","examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/retention_preview.ex","examples/threadline_phoenix/storybook/screens/evidence/capability_disabled.story.exs","examples/threadline_phoenix/storybook/screens/evidence/no_match.story.exs","examples/threadline_phoenix/storybook/screens/evidence/ordinary.story.exs","examples/threadline_phoenix/storybook/screens/evidence/read_failure.story.exs","examples/threadline_phoenix/storybook/user_flows/_.index.exs","examples/threadline_phoenix/storybook/user_flows/evidence_first_review.story.exs","examples/threadline_phoenix/storybook/user_flows/evidence_repeat_review.story.exs","examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs","examples/threadline_phoenix/test/threadline_phoenix_web/walkthrough_evidence_test.exs","lib/threadline/evidence.ex","lib/threadline/operator_surface/auth.ex","lib/threadline/operator_surface/live/evidence_live.ex","lib/threadline/operator_surface/live/retention_history_live/components.ex","test/threadline/operator_surface/live/evidence_live_test.exs"]
covered_digest: "v4:sha256:795e837385541fe7d5d0d91529f5b469ea1b1b7a4658cb1159da6c2b64e6aa97"
behavior_unverified: 1
overrides_applied: 0
decision_coverage:
  honored: 0
  total: 0
  not_honored: []
behavior_unverified_items:
  - truth: "The Evidence review task is keyboard-operable with visible focus, and long references reflow at a 320 CSS-pixel viewport in both supported color themes."
    test: "After the launch environment is resolved and a new bounded browser window is explicitly authorized, run the existing named Evidence-only Playwright owner once."
    expected: "Keyboard activation preserves the selected subject/reference through history and latest; focus is visible; the task and full long reference remain readable without horizontal overflow at 320 CSS pixels in dark and light."
    why_human: "The sole authorized invocation failed during Chromium launch before test setup/body. Source and ExUnit cannot prove rendered browser focus, keyboard traversal, theme or layout behavior. A maintainer decision is required to authorize another automated window; manual behavior UAT is not substituted."
human_verification:
  - test: "Decide whether to authorize a separate bounded automated browser window after resolving the Chromium Mach rendezvous launch failure."
    expected: "Preserve the current no-retry stop until authorization; then obtain an actual passing result for the existing Evidence keyboard/theme/320px owner before phase completion."
    why_human: "The one-invocation allowance is consumed. This is an authority decision under the explicit run limit, not a request for the maintainer to verify behavior manually."
---

# Phase 270: Review one Evidence snapshot and its proof history Verification Report

**Phase Goal:** A host-authorized admin can select the Offboarded Co retention-run snapshot, understand its recorded claim, review proof history, and return to latest for that same subject and exact reference through a keyboard-operable, readable interface.

**Verified:** 2026-12-08T04:26:45Z
**Status:** human_needed
**Re-verification:** No — initial verification
**Next action:** Preserve the browser stop and request a decision on a new bounded automated browser window after resolving the launch environment. Do not complete the phase or advance the milestone on the present evidence.

## Goal Achievement

### Scope and evidence standard

No previous phase VERIFICATION.md existed. The five roadmap Success Criteria are retained verbatim below; one additional PLAN truth covers the loading disposition. The remaining PLAN truths restate those six contracts, including the three keyboard/focus/reflow truths in Plan 03. None was dropped. No PLAN declares a `must_haves.prohibitions` block, backstop truth, deferred human-check block, or accepted verification override.

Verification inspected committed phase code through the reviewed candidate, relevant current working files and retained raw Plan 01–03 receipts. Existing unrelated dirty edits were preserved. No app, browser, Playwright process, database client or test was launched by this verifier. Retained test results are attributed rather than represented as newly executed verification. The final source review is clean in [270-REVIEW.md](270-REVIEW.md), but that review is not browser proof.

### Observable Truths

| # | Truth | Status | Evidence |
| --- | --- | --- | --- |
| 1 | A host-authorized admin can follow Retention's **Review evidence** handoff, recognize the selected Retention run subject, and choose the specific Offboarded Co record from Evidence's latest view. | VERIFIED | Retention's action remains `/audit/evidence?subject=retention_run`. The committed WALK-04-01 owner asserts that generic handoff, then requests the manifest-owned exact reference and verifies its run and Proven result. Its retained focused log reports zero failures. Mounted latest cards generate per-record history URLs from their actual reference. |
| 2 | The selected record shows its subject, exact reference, recorded time, status, verdict, and only existing summary/provenance fields; the copy explains that **Proven** describes the recorded snapshot without independently establishing purge completion, capture completeness, or absence of other activity. | VERIFIED | `EvidenceLive.presentation/1`, `presentation_row/1` and `recorded_provenance_summary/1` retain the allowlisted projection. The claim and metadata boundary are explicit. The mounted owner exercises private detail/actor/provenance canaries and exact timestamps; its retained final run reports 19 tests, zero failures. Static render assertions separately reject fixture canaries. |
| 3 | The admin can open proof history for that subject and exact reference, return to latest for the same subject and exact reference, and repeat the review from its selected-reference URL under the existing host authorization and query behavior. | VERIFIED | `history_path/3` encodes row subject/reference and history mode; `latest_path/3` encodes the selected subject/reference and latest mode. The named mounted regression enters the exact-reference URL, activates both links, asserts both patch URLs and checks rendered state. It is included in the retained passing mounted owner; a post-fix focused pass is additionally reported in [270-REVIEW-FIX.md](270-REVIEW-FIX.md). Host router/auth and query implementation remain in their existing owners. This proves LiveView navigation, not browser keyboard behavior. |
| 4 | PhoenixStorybook offers production-rendered populated, no-match, read-failure, and host-capability-disabled Evidence examples and distinct first-time/repeat walkthroughs linked from the canonical inventory. The mounted route preserves distinct outcomes and its real Retry control; static examples omit Retry and simulate no route authorization, reads, or successful recovery. | VERIFIED | Four separate native screen stories use `EvidencePreview.screen/1` → `EvidenceLive.presentation/1`. Both native flows call that same preview and declare static limitations. Their final render contract checks state text, theme wrapper, private canaries, inert application links, unique IDs and skip targets. The final focused render pass is attributed to the review-fix report; its raw log was not retained. The named inventory contract passes in retained TAP, while unrelated broad-owner failures remain disclosed below. Mounted no-match, capability-disabled and failed-read/Retry cases are in the retained passing Evidence owner. |
| 5 | The Evidence review task is keyboard-operable with visible focus, and long references reflow at a 320 CSS-pixel viewport in both supported color themes. | UNCERTAIN — WARNING / PRESENT_BEHAVIOR_UNVERIFIED | The named browser test exists, is admitted by the test gate and contains the required assertions. The actual invocation discovered it but failed at Chromium launch with Mach rendezvous permission error and SIGTRAP before setup/body. No keyboard, focus, theme or layout assertion ran. See [browser receipt](270-03-BROWSER-RECEIPT.md). |
| 6 | Loading is marked not applicable because the current Evidence route has no rendered loading state. | VERIFIED | `handle_params/3` reads synchronously through `load_records/2`; the Evidence inventory's loading disposition explains that fact. The retained named source contract checks it. No loading scene was invented. |

**Score:** 5/6 truths verified; 1 present, behavior-unverified. EVID-06 remains unresolved. The phase goal is not yet established in full.

### Required Artifacts

The read-only `verify.artifacts` queries passed all declared artifacts: Plan 01 3/3, Plan 02 3/3, Plan 03 1/1. Manual inspection also checked substantive implementations and wiring; the browser artifact's existence is not a behavior pass.

| Artifact | Expected | Status | Details |
| --- | --- | --- | --- |
| `lib/threadline/operator_surface/live/evidence_live.ex` | Shared production presentation, real reads, safe disclosure and exact-reference navigation | VERIFIED | Mounted render calls the shared presentation with loaded assigns; URL helpers carry identity; static-only flag defaults false. |
| `examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/evidence_preview.ex` and `evidence_fixtures.ex` | Deterministic static production rendering | VERIFIED | Preview calls the production seam with `static_preview=true`; ordinary record is projected through the same row presenter. |
| `examples/threadline_phoenix/storybook/screens/evidence/{ordinary,no_match,read_failure,capability_disabled}.story.exs` | Four separate native screens | VERIFIED | Each creates its corresponding fixture and calls the preview. No static Retry or authentication-denial simulation. |
| `examples/threadline_phoenix/storybook/user_flows/evidence_{first,repeat}_review.story.exs` | Distinct first/repeat walkthroughs | VERIFIED | Different entry context, named sections, screen-guide links and unique Evidence scene prefixes. |
| `examples/threadline_phoenix/e2e/support/operator-journey-inventory.json` and `operator-route-evidence.test.ts` | Canonical route/job/scenario/fixture/state/proof links | VERIFIED | Six story refs, existing Evidence job, Offboarded Co scenario, source-only limitation and no-loading disposition are linked and asserted. |
| Mounted Evidence and WALK-04-01 test owners | Real route/query and exact-reference navigation evidence | VERIFIED within focused scope | Retained logs support selected cases; broader owners are not claimed clean. |
| `examples/threadline_phoenix/e2e/tests/operator-route-states.spec.ts` | Browser keyboard, focus, narrow theme/reflow owner | PRESENT_BEHAVIOR_UNVERIFIED | Source is substantive and selected, but no test-body execution occurred. Later assertion corrections were source-reviewed only. |

### Key Link Verification

| From | To | Via | Status | Details |
| --- | --- | --- | --- | --- |
| Retention presentation | Evidence subject view | Existing Review evidence href | WIRED | Mounted default remains active; static Retention preview passes its static flag to make its handoff inert. |
| Mounted Evidence regression | Evidence LiveView | `live`, `render_click`, `assert_patch` | WIRED | Both modes assert the exact subject/reference. |
| Evidence preview | Evidence production renderer | Alias plus `<EvidenceLive.presentation>` | WIRED | Generic helper's literal-path search misses this Elixir module alias; actual call inspected. |
| Four screen stories | Render contract | Explicit module list and render assertions | WIRED | Generic helper cannot read the directory as a source file (EISDIR); explicit files and test modules were inspected. |
| First/repeat flows | Screen examples | Storybook route links plus shared preview calls | WIRED | Generic helper misses route URLs because it searches for a literal source pathname; both flow source docs link all four screen routes. |
| Inventory/source contract | Existing six story owners | Source refs and negative omission control | WIRED | Read-only generic link query also confirms the inventory and source-owner references. |
| Browser owner | Mounted Evidence route | Relative `page.goto`, configured base URL and selected allowlist | WIRED, BEHAVIOR UNVERIFIED | Generic literal full-URL match is negative; source shows the route calls. Chromium launch prevented their execution. |

These manually resolved generic link-search limitations are not accepted overrides or missing implementation.

### Data-Flow Trace (Level 4)

| Artifact | Rendered value | Source | Produces real data | Status |
| --- | --- | --- | --- | --- |
| Mounted Evidence | `@groups` / record identity, time, status and verdict | `handle_params` → parse/validate → `load_records` → Evidence latest/history API → Ecto `repo.all/one` on EvidenceRecord → `build_groups` / safe row projection | Yes | FLOWING |
| Selected-reference navigation | Subject, serialized exact reference and mode | Parsed request or actual row reference → URI-encoded history/latest helpers → LiveView patch | Yes | FLOWING |
| Read failure / Retry | Unavailable state and selected identity | DBConnection failure rescue → `read_unavailable=true`; real Retry calls `load_records` with existing request | Yes | FLOWING; recovery success not claimed |
| Static screens/flows | Deliberate state examples | Manifest-owned fixture values → production row projection → production presentation | Deliberately static | VERIFIED static boundary; not mounted DB/auth proof |
| Host capability | Enabled/disabled rendering | Existing host admin callback → Auth socket capability assign → mounted load/render gate | Yes | WIRED; unchanged authorization policy |

Empty fixture groups intentionally represent no-match/read-failure/capability-disabled inputs. Mounted empty initial state is overwritten by actual reads. Neither is an unexplained hollow prop.

### Behavioral Spot-Checks and Retained Receipts

No fresh test execution was permitted for this verifier. Existing receipts were inspected directly where available.

| Behavior/check | Recorded command/owner | Result inspected | Status |
| --- | --- | --- | --- |
| Mounted outcomes, safe fields and exact-reference patches | `DB_PORT=5433 MIX_TEST_PARTITION=operator_phase270_evidence mix test test/threadline/operator_surface/live/evidence_live_test.exs` | Final raw log: 19 tests, 0 failures; companion exit receipt 0 | RETAINED PASS |
| Generic Retention handoff then exact Offboarded Co selection | Focused WALK-04-01 ExUnit owner | Raw log: 3 tests, 0 failures, 2 excluded; startup connection errors precede the test helper's database preparation | RETAINED PASS, scoped |
| Evidence inventory and flow ownership | Named `Evidence flows and screens have canonical source ownership` source contract | Target TAP: pass 1, fail 0; also passes inside final broad-owner TAP | RETAINED PASS |
| Final static inert links / unique flow IDs | Focused Storybook contract at working-tree line 3637 | Review-fix report: 1 selected pass; no retained raw log available | REPORTED PASS, source corroborated |
| Post-fix mounted navigation | Focused Evidence contract at line 506 | Review-fix report: 1 selected pass; no retained raw log available | REPORTED PASS, earlier raw regression evidence retained |
| Formatting | `mix verify.format` retained Plan 01/02 receipts; scoped review-fix formatting report | Plan 01/02 exit receipts 0; review-fix reports scoped pass | RETAINED / ATTRIBUTED |
| Keyboard/focus/themes/320px | Exact grep-selected Playwright command in browser receipt, desktop Chromium, retries=0 | Exit 1; one discovered test; launch failed at 0ms before setup/body | UNVERIFIED |

Broader owners were not green: retained Plan 01 Storybook output has four failures, and the full source-contract output has seven failures around unrelated dirty catalog/source-locator work; WALK-04-02 has stale Redaction wording. The named Evidence contracts pass. No broad-suite, hosted-CI, production, visual or successful-recovery claim follows from those scoped results.

### Probe Execution

Not applicable: this UI phase declares no probe script or PASS-marker probe contract. No probe was substituted for the failed browser invocation.

### Requirements Coverage

| Requirement | Source plans | Status | Evidence / limit |
| --- | --- | --- | --- |
| EVID-01 | 01, 02 | SATISFIED within mounted/ConnTest scope | Generic handoff and exact manifest selection in WALK-04-01; distinct first-time flow and source links. |
| EVID-02 | 01 | SATISFIED | Explicit recorded-claim boundary and safe production row/provenance projection with canary assertions. |
| EVID-03 | 01, 02, 03 | SATISFIED for LiveView navigation; browser keyboard proof outstanding under EVID-06 | Exact selected-reference entry, history and latest patches in retained mounted regression. |
| EVID-04 | 01, 02 | SATISFIED | Four screen owners, two flows, production seam, static no-Retry/inert controls and canonical links. |
| EVID-05 | 01, 02 | SATISFIED for preservation | Current host admin callback and auth/query gates retained; passing mounted distinct-state and Retry assertions. No successful read recovery inferred. |
| EVID-06 | 03 | UNCERTAIN — WARNING | Required browser behavior was never observed. Existing test source cannot satisfy the requirement. |

All six requirements are claimed by plans and map to Phase 270; no orphan was found. There is no later phase in the current milestone to which the missing browser evidence can be deferred.

### Decision Coverage

The read-only decision-coverage handler returned: **No trackable decisions in CONTEXT.md.** It skipped heuristic counting (0/0), rather than proving every prose decision. Manual source checks above cover the subject-only handoff, exact return, bounded disclosure, static/mounted boundary, separate states and truthful loading disposition.

### Test Quality Audit

| Owner | Linked requirements | Active / skip disposition | Circular | Strongest assertions | Verdict |
| --- | --- | --- | --- | --- | --- |
| Mounted Evidence ExUnit | EVID-02,03,05 | Active, included in retained passing owner | None found | Real inserted records, navigation patches, rendered state, hidden canaries, Retry failure path | Adequate within mounted scope |
| WALK-04-01 | EVID-01 | Active focused test; two sibling tests excluded by selection | None found | Host response, generic handoff URL, exact seeded reference and verdict | Adequate for ConnTest path |
| Evidence Storybook render contract | EVID-02,04 | Active | None found | Actual HTML, safe projection, inert app links, unique IDs, state-specific controls and production inclusion | Adequate for static composition |
| Named Evidence inventory contract | EVID-01,04,05 | Active and passing in retained TAP | None found | Value comparisons plus authored-flow omission negative control | Adequate for source ownership only |
| Named Evidence browser owner | EVID-06 | Explicitly admitted before generic skip; actual discovery confirms selection | None found | Intended keyboard focus, exact URL bytes, theme and overflow assertions | Unexecuted; insufficient behavioral evidence |

No requirement-only disabled test was found. The browser file's generic lane skip does not skip this named owner. Its other `writeFileSync` calls persist observations for unrelated tests; they do not generate expected Evidence fixtures. Static expected private canaries and claim wording are independent assertions. No circular expected-output generator was found in the phase scope.

### Anti-Patterns Found

| File / concern | Severity | Impact |
| --- | --- | --- |
| Browser receipt and named owner | WARNING | Runtime browser behavior is unverified because launch failed; no assertion failure establishes a product defect. |
| Broader catalog/source-owner receipts | WARNING | Existing unrelated failures prevent any whole-owner/whole-repository clean claim; the focused Evidence results stay scoped. |
| Final review-fix focused results | WARNING | Raw output is unavailable; results are attributed to the fix report and corroborated by source, not presented as fresh independent runs. |

No unreferenced TBD/FIXME/XXX debt marker, stub renderer, no-op Evidence handler, disconnected mounted data path, or newly exposed private field was established in the phase-owned code. Static fixture data is intentional and identified. No coincidental-reliance finding met the concrete-precondition test.

### Disconfirmation Pass

- **Partially established requirement:** EVID-06 has substantive test source but zero observed behavior.
- **Potentially misleading test:** The export-existence check for `presentation/1` alone proves only a symbol. Verification also inspected the actual shared render call, row projection and HTML contract.
- **Uncovered outcome:** A successful retry after an outage is not proven; the mounted test deliberately keeps the synthetic repository unavailable. Success recovery is outside the accepted claim, so it is not reported as achieved.

### Human Verification Required

**Decision:** Whether to authorize a separate bounded automated browser window after the launch environment is resolved.

**Expected:** Keep the current stop until that authority is explicit. A future authorized run must execute the existing Evidence-only owner and establish the required keyboard/focus/theme/320px behavior. It may expose assertion or product failures requiring bounded repair.

**Why a decision:** The sole browser allowance is consumed even though its body never ran. This report grants no retry, uses no manual-UAT workaround, and does not ask the maintainer to reconfirm the existing stop.

### Gaps Summary

No implementation blocker was established in the inspected phase source after review fixes. The behavioral evidence gap remains material: the goal includes readable, keyboard-operable Evidence review in both themes at 320 CSS pixels, and there is no observed result for it. Therefore status is **human_needed**, not passed; this is the decision tree's unresolved-behavior route, not a failed product assertion. The workflow must remain at the phase boundary.

No resources were created by this verifier, so no verifier-owned cleanup remains. The previously approved review preview and retained evidence were preserved. STATE.md and ROADMAP.md were not changed; no commit was created.

---

_Verified: 2026-12-08T04:26:45Z_
_Verifier: the agent (gsd-verifier)_
