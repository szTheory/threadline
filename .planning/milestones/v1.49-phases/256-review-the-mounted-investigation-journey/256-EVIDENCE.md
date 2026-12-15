# Phase 256 Plan 02 — Mounted Investigation Evidence

This index records the selected ordinary Acme #4521 investigation before and after the confirmed Transaction metadata correction. It distinguishes mounted behavior and source-bound screenshots from reviewer judgment; it does not claim the wider Admin UI program is complete.

This is the portable evidence record for **EVIDENCE-01**. Its final custody check ran `pair --require-review` and matched the immutable before/after files, reviewed revision, and bound source manifests recorded below.

## Result

The Transaction page now places the existing correlation directly below its title and highlights only that value with the approved theme-specific cyan/teal treatment. The visible correlation keeps its existing Timeline link and exact value for copy; actor links remain blue, labels keep their production wording, and row-change semantics are unchanged. The correction was confirmed against the mounted baseline and committed as `c8c90ba6`.

The strict pair check passed after the authorized validator correction in `0e0a5ba7`. That correction accepts stable loopback app/DB identity across a required app restart while each capture half independently validates its actual process, listener, checkout, source, database binding and fixture. It allows only the exact pair-helper before-to-after hash transition; all other captured instrumentation and fixture identities remain strict. Its compatibility controls are in a separate test file outside the captured instrumentation inventory.

## Immutable pair and data identity

| Half | Candidate/pair | Captured at (UTC) | Source revision | Half SHA-256 |
| --- | --- | --- | --- | --- |
| Before | `mounted-baseline-256` / `b243f73a-e5ff-4efb-abc2-61fe1e788846` | `2026-11-15T23:51:55.769Z` | `baf84471f633577a05b32a17410503d83516d3f8` | `defcbf19ea18fd6d035955c15dff0133d0bc36de33cd5ac4a3077b3a0b01a976` |
| Final after | `4219696d-3ea8-47a8-ad13-20254f52789e` | `2026-11-16T01:13:26.077Z` | `0e0a5ba7f6cebe0b82e5a5f617a4a2e5d63035f6` | `43db9bbc47795c2d70f3412cc51a6c62f6440a04db6c46a654b6d888a42e636f` |

The final after half is retained under the task's external immutable evidence root `final-256-r2`; the original before candidate and first after attempt remain unchanged. `half.json` binds every screenshot and observation file by SHA-256, records its route/state/theme/region, and captures the app and fixture manifests. The pair runner validated all files before review and again during review-custody acceptance.

Both halves select the same retained `ticket_replied_and_closed` action, transaction, two `AuditChange` rows, reply and ticket, with ordinary correlation `walk-acme-4521-close`. The selected database is the isolated `threadline_phoenix_testthreadline256pair` on owned loopback port `60456`; its PostgreSQL system identifier is `7708520804112449635`. The selected materialization hash is `e3b12b410fc2173370029db27c2940f7bcacc9a270041f2488ab626bdb1be11c`; the history hash is `6a0d77b56151331d6e7b4ef6d9f61627c907f420c183997a5a42e7420c773fdb` with three history changes. Neither reset, reseed nor setup targeted this pair DB after its before capture.

## Matched visual states

Each half contains these six ordinary journey states in both dark and light themes: Home start, filtered Timeline return, Transaction detail, prior-ticket History drawer, transaction-origin reply History drawer, and first-class Row history. Conditions match at desktop Chromium `148.0.7778.96`, Playwright `1.60.0`, viewport `1280×900` CSS px at DPR 1, reduced motion and observed browser zoom factor 1.0. The requested theme and effective theme agree for each capture. System dark/light observations are separately recorded without expanding the screenshot set.

The two Transaction content screenshots, the relevant after hashes, and the corresponding before hashes are:

| Theme | Before content SHA-256 | After content SHA-256 |
| --- | --- | --- |
| Dark | `43de648663817487785fdac266e9ab99869be89719af8f40ec611361c96adbfe` | `aea137a45da71379d6ee052218bde02f5a938d129674b16d4e4ef99364dbb459` |
| Light | `9ca199e1490e4802ac0cf4b81c176c819e38c2eda0383476206be986637b0a2c` | `662f54d59d6631e4f948932f9fe678b14e9eb2ab51cf33880cf7ed650ab38819` |

Independent review inspected all 12 matched content screenshots and their observation conditions. It found the intended visual difference in Transaction metadata ordering and selected correlation emphasis, repeated in the two drawer captures that show the Transaction behind the drawer. It did not recommend a production change. The captured Transaction content image ends partway through the lower second change card; this is a screenshot-region proof limit, not evidence that the mounted page clips the card. The review makes no claim that the card's unseen tail was visually reviewed.

## Verification record

The final-source bounded checks passed: `mix verify.format`; selected root Transaction/style byte-lock tests (42); Storybook fixture/inventory ExUnit tests (14); the pair/CI/route Node contracts including restart-compatibility controls (60); nested example `mix precommit` (152); the selected Storybook breakpoint case, ordinary Home → Timeline → Transaction → drawer → Row history browser journey and focused drawer dialog/focus companion (one case each, Chromium retries 0/workers 1); strict pair comparison; and review-custody validation. Exact commands, setup failures, real exits and logs are recorded in [256-VALIDATION.md](256-VALIDATION.md). The static Storybook and browser checks do not substitute for the mounted journey or human comprehension.

Review custody passed for final revision `0e0a5ba7f6cebe0b82e5a5f617a4a2e5d63035f6`, before candidate/half above, final after file `captures/after/2026-11-16T01-13-26.077Z-4219696d-3ea8-47a8-ad13-20254f52789e/half.json`, its SHA above, and the exact serving/additional runtime manifests:

- Source/copy/security review: [256-REVIEW.md](256-REVIEW.md), SHA-256 `7f32e4ff6bd9121b87a6f59eada2f7f5e9070869275f8154ce0acb16244676f1`; no findings.
- Actual matched-image whole-task review: [256-UI-REVIEW.md](256-UI-REVIEW.md), SHA-256 `3cfb9ff99e3f8fe13093180e6e78731eee80be9c678ec7af99596fb2e8342423`; passed with explicit non-blocking dispositions.

After the matched pair was accepted, the full-phase code review found that two responsive measurement helpers could miss hidden or absent content. The existing C5 and C7 tests were strengthened to assert required selector presence and visibility at the live viewport, plus nonempty text and rendered line boxes. The final-source selected C5 and C7 browser reruns passed once each with retries 0/workers 1; their receipts are in [256-VALIDATION.md](256-VALIDATION.md). The independent full-source review now records WR-01 resolved in [256-CODE-REVIEW.md](256-CODE-REVIEW.md). These assertions do not change the production renderer, fixture, or screenshots, and no new capture was made. The immutable pair retains its original captured instrumentation hashes and remains the visual evidence for its recorded desktop states.

The goal-verification follow-up added the required 320px width to the mounted Transaction geometry checks and a computed contrast measurement for the rendered correlation in explicit dark, explicit light, system-dark, and system-light conditions. The final selected C5 journey passed with zero retries and one worker. Its retained JSON receipt (`examples/threadline_phoenix/tmp/phase-256/correlation-contrast-1794797706716.json`) binds test SHA-256 `e9fc287271645bb44f23e6dfb909b5e359abb018e4707caeeeec76ac7314235c` and CSS SHA-256 `bc26a08dfba53b689f81a1453535c36f6f6df92ee8f4d60fae50aa70bc602551`. At 13px/400, full-precision ratios are 11.452409661445857:1 for dark/system-dark and 4.884182059402955:1 for light/system-light. The probe compares the unrounded value with the 4.5:1 threshold and retains a separately rounded display value. The separate check uses only the existing Playwright browser and Node standard library; no production CSS or immutable screenshot changed. Exact invocation outcomes, the initial evidence-path failure and the independent assertion review are recorded in [256-VALIDATION.md](256-VALIDATION.md).

The visual review's low-priority copy follow-up is to clarify what the Home health badge `public: 8 not audited` counts when that surface is next in scope; carry it to the rolling UI backlog at the next UI planning pass, owned by that pass's planner after maintainer feedback. The medium screenshot limitation is accepted as an evidence boundary; if a later change needs a visual claim about lower change-card fields, the next evidence owner should add a scrolled matched capture. The bounded app-shutdown connection timeout is logged separately and does not establish a material persistence failure. Owners and consequences are collected in [deferred-items.md](deferred-items.md). These dispositions do not block this bounded slice.

## Proof limits and handoff

The mounted browser checks establish the selected journey's supported route/query/return and focused keyboard behavior for the tested ordinary fixture. Captures and review establish the rendered pixels only for the 12 desktop states described above. No 200% zoom or broad responsive screenshot matrix was run. These artifacts do not establish operator comprehension, complete WCAG conformance, host authorization correctness, database integrity, every supported state or every viewport. The independent visual review did not calculate contrast ratios; the separate mounted computed-style check above measures only the selected correlation's four actual theme conditions.

This evidence is ready for the requested v1.49 maintainer review handoff. v1.48 stays closed. This phase does not close v1.49, start another milestone, publish a package, or claim the multi-milestone UI program is finished.
