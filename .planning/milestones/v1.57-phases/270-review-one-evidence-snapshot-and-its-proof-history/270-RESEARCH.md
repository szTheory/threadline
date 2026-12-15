# Phase 270: Review one Evidence snapshot and its proof history - Research

**Researched:** 2026-12-07  
**Domain:** Phoenix LiveView Evidence review, PhoenixStorybook catalog, operator proof boundaries  
**Confidence:** HIGH

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions

#### Task flow and query context
- The first-time flow starts from Retention's existing Review evidence handoff, which selects the retention_run subject. Evidence latest remains the place where the admin selects the exact Offboarded Co run.
- The repeat path opens Evidence with its selected subject and exact reference already in the URL.
- Proof-history navigation and the return-to-latest control preserve the same subject and exact reference. The return destination is latest for that reference, not an unfiltered subject view.
- Keep existing route and query keys. Human-facing copy may say Retention run while query values continue to use retention_run.

#### Recorded claim and disclosure
- Show the selected subject, exact reference, recorded time, status, verdict, and only existing summary and provenance presentation.
- Explain that Proven describes the recorded snapshot. It does not independently establish purge completion, complete capture, or absence of other activity.
- Keep arbitrary Evidence detail, provenance values, and actor identifiers out of the operator display. Recorded writer and entrypoint remain caller-overridable metadata, not authenticated identity.
- Treat Offboarded Co as the retention boundary fixture it is; do not describe it as an account-departure lifecycle or general retention proof.

#### Storybook catalog and proof
- Use PhoenixStorybook's production-rendered screen and distinct populated, no-match, read-failure, and host-capability-disabled examples.
- Provide separate first-time and repeat-review flow stories, linked from the existing canonical journey inventory.
- Static stories establish presentation and catalog composition only. They do not simulate mounted routing, authorization, database reads, or successful retry. Omit controls that cannot work in a static story.
- Preserve mounted Evidence owners for host authorization, current query behavior, separate outcomes, exact-reference navigation, and the real Retry control. Authentication denial remains a host route result.
- Keep loading not applicable because the current route has no rendered loading state.

#### Accessibility and visual review
- Reuse the current Phoenix LiveView/HEEx presentation, shared production components, approved brand roles, and existing PhoenixStorybook conventions.
- Review the whole task and affected shared components with keyboard access, visible focus, long references at 320 CSS pixels, and both supported color themes.
- Keep ordinary fictional business data separate from stress cases. Use calm, exact operator language and no middle-dot separators.

#### Decided autonomously
- Add no dependency or new catalog registry; the phase is contained by current PhoenixStorybook, shared renderers, and the canonical inventory, so this choice is cheap to revise if implementation evidence proves otherwise.

### the agent's Discretion
- Choose internal fixture helpers, story filenames, and test decomposition that match the closest current Evidence and task-walkthrough patterns.
- Keep implementation changes narrowly tied to the approved task and update every affected inventory/source locator in the existing registry.

### Deferred Ideas (OUT OF SCOPE)
Additional Evidence subjects, typed detail fields, new retention metrics or policy behavior, a generalized Evidence catalog, public API changes, authentication or white-label features, and unrelated operator jobs remain outside this phase.
</user_constraints>

## Summary

Phase 270 is a contained change to the existing Evidence route and its example-host catalog. The mounted route already parses a selected subject/reference, opens history for that exact pair, distinguishes no-match from read failure and host capability disabled, and retains a real Retry control. The return link is the functional gap: it drops the selected reference and returns to the subject-wide latest view. [VERIFIED: `lib/threadline/operator_surface/live/evidence_live.ex:221-275`, `:297-322`, `:445-453`, `:507-531`; `test/threadline/operator_surface/live/evidence_live_test.exs:472-524`, `:605-634`]

The presentation already limits itself to the current proof summary and a bounded provenance summary. Add the missing explicit statement that a Proven snapshot does not independently establish purge completion, while retaining the existing caveats about capture completeness and unrecorded activity. Build static stories around the same production presentation and deterministic Offboarded Co fixture; keep authorization, database reads, patch navigation, and retry behavior with mounted owners. [VERIFIED: `lib/threadline/operator_surface/live/evidence_live.ex:104-110`, `:363-396`; `test/threadline/operator_surface/live/evidence_live_test.exs:163-231`]

**Primary recommendation:** First fix and mount-test exact-reference return. Then expose one reusable production-rendered Evidence screen for the four required static states and two separate flow stories, and update only the existing Evidence route/inventory and its source/Storybook owners. Add no dependency, route, schema, API, role, or database.

## Architectural Responsibility Map

| Capability | Primary Tier | Secondary Tier | Rationale |
|---|---|---|---|
| URL-selected subject/reference and history/latest queries | API / Backend (LiveView) | Browser / Client | `EvidenceLive.handle_params/3` owns parsing and reads; a patch updates that mounted route's URL-driven state. [VERIFIED: `evidence_live.ex:33-59`, `:221-322`; [LiveView patch docs](https://phoenix-live-view.hexdocs.pm/1.1.19/live-navigation.html)] |
| Host authentication and Evidence capability | Frontend Server (SSR) | API / Backend (LiveView) | Keep host route authentication and the existing capability callback outside static examples. [VERIFIED: `270-CONTEXT.md`, Decisions / Storybook catalog and proof; [LiveView security model](https://phoenix-live-view.hexdocs.pm/security-model.html)] |
| Evidence claim and summary presentation | API / Backend (LiveView) | Browser / Client | The current production page owns the exact copy and display projection; Storybook should render this same presentation from fixtures. [VERIFIED: `evidence_live.ex:67-125`, `:363-396`] |
| Storybook state and task catalog | Browser / Client | — | PhoenixStorybook renders static production components and flow composition; it cannot prove mounted route behavior. [VERIFIED: local PhoenixStorybook source `examples/threadline_phoenix/deps/phoenix_storybook/lib/phoenix_storybook/stories/story.ex:65-102`] |

## Phase Requirements

| ID | Description | Research Support |
|---|---|---|
| EVID-01 | A host-authorized admin can follow Retention's existing **Review evidence** handoff, see that it selects the `retention_run` subject, and choose the specific Offboarded Co record from the Evidence latest view. | The Retention handoff is generic by subject; the walkthrough must follow it and select the seeded reference in Evidence. [VERIFIED: `retention_history_live.ex:629-635`; `walkthrough_evidence_test.exs:21-35`] |
| EVID-02 | The selected Evidence record presents its subject, exact reference, recorded time, status, verdict, and only the existing summary/provenance fields. Copy explains that **Proven** describes the recorded snapshot and does not independently establish purge completion, capture completeness, or absence of other activity. | Preserve the existing summary/provenance boundary and extend only the claim wording. [VERIFIED: `evidence_live.ex:104-110`, `:363-396`; `evidence_live_test.exs:163-231`] |
| EVID-03 | An admin can open proof history for the selected subject and exact reference, return to the latest Evidence view for that same subject and exact reference, and repeat the review from the selected-reference URL. | History already carries the exact pair; return URL and mounted assertion need to preserve it. [VERIFIED: `evidence_live.ex:181-189`, `:445-453`, `:524-531`; `evidence_live_test.exs:472-504`] |
| EVID-04 | PhoenixStorybook contains a production-rendered Evidence screen with separate populated, no-match, read-failure, and host-capability-disabled examples, plus distinct first-time and repeat-review flows linked from the canonical journey inventory. Static fixtures do not simulate mounted routing, authorization, database reads, or successful retry. | Reuse the screen/fixture/flow patterns and add Evidence-specific source and Storybook owners in the canonical inventory. [VERIFIED: `storybook_stories_test.exs:1843-1975`, `:2852-2976`; `operator-journey-inventory.json:389-423`] |
| EVID-05 | Mounted Evidence owners preserve host authorization, current query behavior, exact subject/reference navigation, separate no-match/read-failure/host-disabled outcomes, and the real retry affordance. Authentication denial remains a host route result rather than a static Storybook state. | Existing mounted owners cover these distinct outcomes; extend the exact-reference history test without changing auth or retry semantics. [VERIFIED: `evidence_live_test.exs:233-244`, `:472-524`, `:605-634`] |
| EVID-06 | The reviewed Evidence task remains keyboard-operable with visible focus, and long references reflow at a 320 CSS-pixel viewport in both supported color themes. | The approved Phase 270 scope includes one bounded, Evidence-specific browser check after cheap source and mounted checks. The prior browser window remains consumed; this does not renew broader browser, zoom, clipboard, or full-suite windows. |

## Project Constraints (from AGENTS.md)

- Keep capture, semantics, and exploration/operations responsibilities separate; this change belongs to exploration and operations. Preserve the trigger-backed capture boundary. [VERIFIED: `AGENTS.md:9-17`, `:118-121`]
- Use Phoenix LiveView/HEEx and PhoenixStorybook in the example/dev/test boundary. Build distinct screen/state and user-flow stories from shared production components; keep Storybook and route/job/fixture/proof ownership in the existing journey inventory. Do not add a parallel registry or use static stories to claim mounted routing, authorization, reads, focus, refresh, or mutations. [VERIFIED: `AGENTS.md:185-210`, `:243-260`]
- Preserve approved brand roles, clear status words, and plain user-facing language. Do not use middle-dot separators. [VERIFIED: `AGENTS.md:292-301`]
- Keep verification automated by default and use existing named verification entrypoints. Storybook is a visual/catalog surface; mounted LiveView owners establish real route behavior. [VERIFIED: `AGENTS.md:128-131`, `:205-210`]
- The worktree already contains maintainer edits in the canonical journey inventory, Storybook fixtures/tests, shared Storybook wrapper/components, and stories. Review and extend the current diff in place; do not reset or replace those files wholesale. [VERIFIED: `git status --short`, this research session]

## Standard Stack

| Existing stack | Version | Use |
|---|---:|---|
| Phoenix LiveView / HEEx | `1.1.34` | Mounted query parsing, route patching, production presentation and ExUnit behavior. [VERIFIED: `examples/threadline_phoenix/mix.lock:39`] |
| PhoenixStorybook | `1.2.0` | Static screen and user-flow stories in the example host. [VERIFIED: `examples/threadline_phoenix/mix.lock:41`] |
| Threadline operator UI components | Current repo source | Reuse `UI.Page`, `UI.Data`, `UI.Display`, `UI.Actions`, existing status/reference components, and the Threadline Storybook wrapper. [VERIFIED: `evidence_live.ex:67-125`; `storybook_stories_test.exs:79-96`] |

The locked versions are quoted from the lockfile: `"phoenix_live_view": {:hex, :phoenix_live_view, "1.1.34"` and `"phoenix_storybook": {:hex, :phoenix_storybook, "1.2.0"`. [VERIFIED: `examples/threadline_phoenix/mix.lock:39-41`]

**Installation:** None. The phase adds no external package.

## Architecture Patterns

### Preserve URL scope on return

The route currently reads `Map.get(params, "subject")`, `Map.get(params, "subject_ref_json")`, and `Map.get(params, "mode", "latest")`; accepted mode strings are `"latest"` and `"history"`. [VERIFIED: `evidence_live.ex:221-256`]

The history patch currently includes `"subject" => subject`, `"subject_ref_json" => subject_ref_json`, and `"mode" => "history"`. [VERIFIED: `evidence_live.ex:524-531`]

The return link calls `subject_path(@base_path, @request.subject)`, whose URL contains only `subject`. [VERIFIED: `evidence_live.ex:445-453`, `:507`]

**Plan:** Generate the latest destination from the current request's subject and reference using the same existing query keys and URL encoding pattern. Add a mounted assertion that clicks history and returns to the exact selected-reference latest state. LiveView patch navigation invokes `handle_params/3` on the current mounted route; query parameters remain untrusted input and must continue through current validation/auth boundaries. [CITED: [LiveView navigation](https://phoenix-live-view.hexdocs.pm/1.1.19/live-navigation.html), [LiveView security model](https://phoenix-live-view.hexdocs.pm/security-model.html)]

### Reuse one production presentation

The current mounted page owns the proof and provenance caveats. `build_row/1` displays the `Proof.present_record/1` projection and a bounded recorded-provenance summary; it does not render arbitrary detail or raw provenance. Keep that boundary while extracting only the presentation seam needed for fixture rendering. [VERIFIED: `evidence_live.ex:104-110`, `:363-396`; `evidence_live_test.exs:163-231`]

Closest Storybook patterns are `RetentionPreview.screen/1`, which calls the production `Components.retention_page`, and the Redaction screen, which calls `PolicyRedactionLive.inspection/1` with static preview inputs. [VERIFIED: `retention_preview.ex:13-53`; `screens/redaction/ordinary.story.exs` and `storybook_stories_test.exs:2852-2976`]

The existing Evidence screen index entry is `def entry("evidence"), do: [name: "Evidence", index: 3]`; the current authored story tree has no Evidence screen or flow story. [VERIFIED: `storybook/screens/_.index.exs:8-13`; current Storybook file listing]

**Plan:** Add a small deterministic Evidence fixture and a callable production presentation boundary shared by the mounted page and `EvidencePreview`. Make separate static stories for populated, no-match, read-failure, and host-capability-disabled views. The read-failure story omits Retry; the capability-disabled story uses the existing unsupported presentation and does not imply authentication denial. Add distinct first-time and repeat flow stories that link to the screen examples and clearly state their static limits.

### Keep the two task entry paths honest

Retention's current handoff is exactly `"#{assigns[:base_path]}/evidence?subject=retention_run"`. [VERIFIED: `lib/threadline/operator_surface/live/retention_history_live.ex:629-635`]

The example walkthrough currently builds `subject_ref` from the seeded run and directly GETs Evidence with that reference; it does not begin from Retention's link or inspect proof history/return. [VERIFIED: `examples/threadline_phoenix/test/threadline_phoenix_web/walkthrough_evidence_test.exs:21-35`, `examples/threadline_phoenix/test/support/walkthrough_case.ex:53-64`]

The seeded run identifier is `@evidence_run_offboarded "walk-retention-offboarded-co"`. [VERIFIED: `examples/threadline_phoenix/lib/threadline_phoenix/demo/manifest.ex:74`]

**Plan:** In the first-time walkthrough/story, explain that the Retention link selects the generic `retention_run` subject and that the operator then selects Offboarded Co in Evidence. In the repeat flow, begin from Evidence with that selected reference already in the URL. Do not portray Offboarded Co as an account-departure lifecycle or general retention guarantee.

### Canonical inventory integration

The current Evidence surface is `"route.evidence"`, with `"job.operator-evidence-review"`; it maps browser proof refs `"proof-evidence-1"` and `"proof-evidence-2"`. The current `resource.storybook` has `"sourceRefs": []`. [VERIFIED: `operator-journey-inventory.json:389-410`; `resource.storybook` entry]

**Plan:** Extend the existing Evidence surface and `resource.storybook` source refs for each new screen and flow, and add Storybook render proof refs. Reconcile state descriptions with the actual route: the context says loading is not applicable, and the route has no rendered loading state. Keep the existing mounted/browser owners attached to actual mounted claims. The inventory's current `"loading": {"disposition":"mapped","description":"retry or query loading"}` does not match that route behavior. [VERIFIED: `operator-journey-inventory.json:415-423`; `270-CONTEXT.md`, Storybook catalog and proof]

PhoenixStorybook 1.2.0 source permits page content and child examples, but the example LiveView cannot define `handle_params/3`; use it for presentation/catalog composition only. [VERIFIED: `examples/threadline_phoenix/deps/phoenix_storybook/lib/phoenix_storybook/stories/story.ex:65-102`; lockfile:41]

## Don't Hand-Roll

| Problem | Don't Build | Use Instead |
|---|---|---|
| Evidence disclosure and status presentation | A Storybook-only duplicate of claim copy, summary projection, or provenance rules | A reusable boundary around the existing `EvidenceLive` production presentation and shared operator components |
| Host authorization or database-backed state | Static story logic that imitates the route or repository | Existing mounted Evidence route and mounted ExUnit owner |
| Story discovery or flow registry | A phase-local manifest | `operator-journey-inventory.json` plus PhoenixStorybook's existing native screen and user-flow folders |

## Pitfalls

- **Returning subject-wide:** Current back link drops the exact reference. Build latest URL from both current subject and reference; assert the mounted patch result.
- **Treating a generic handoff as selected evidence:** Retention selects only `retention_run`; the operator selects Offboarded Co in Evidence. Preserve that distinction in both stories and walkthrough.
- **Overstating the recorded claim:** Existing copy does not explicitly name purge completion. Add that limit while preserving the existing capture-completeness, unrecorded-activity, and caller-overridable provenance language.
- **Conflating unavailable states:** No-match, failed read, host-capability-disabled, and authentication denial are distinct. Keep Retry only in the mounted route; the existing retry test uses a repository that remains unavailable and proves no recovery.
- **Claiming loading or recovery that is not rendered:** The LiveView synchronously loads in `handle_params/3` and has no loading presentation. Reconcile the inventory; do not add a synthetic loading state or claim successful retry.
- **Clobbering the maintainer's worktree:** Shared Storybook and inventory files already have user edits. Review current diff and make additive, narrowly scoped edits.

## Code Examples

Existing history URL construction encodes the quoted keys `"subject"`, `"subject_ref_json"`, and `"mode"` with the value `"history"`. [VERIFIED: `evidence_live.ex:524-531`]

```elixir
# Keep current query keys; construct the latest URL from the same subject/reference.
URI.encode_query(%{
  "subject" => subject,
  "subject_ref_json" => Jason.encode!(subject_ref)
})
```

This is a planning sketch: the implementation should follow the current path helper and `URI.encode_query/1` conventions rather than introduce a new route/query contract. [VERIFIED: `evidence_live.ex:524-539`]

## Validation Architecture

Nyquist validation is enabled (`workflow.nyquist_validation` is true). [VERIFIED: `.planning/config.json`]

| Owner | Proposed check | What it establishes |
|---|---|---|
| `test/threadline/operator_surface/live/evidence_live_test.exs` | `mix test test/threadline/operator_surface/live/evidence_live_test.exs` | Existing selected-reference history, no-match, capability-disabled, summary/privacy and read-failure/Retry owners; extend history test with exact-reference return. Do not assert successful recovery. |
| `examples/threadline_phoenix/test/threadline_phoenix_web/walkthrough_evidence_test.exs` | From `examples/threadline_phoenix`: `mix test test/threadline_phoenix_web/walkthrough_evidence_test.exs` | Example host's seeded Evidence record and first-time task path; update to follow Retention handoff and verify the selected run. |
| `examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs` | From `examples/threadline_phoenix`: `mix test test/threadline_phoenix_web/storybook_stories_test.exs` | Deterministic fixture use, production-rendered state stories, separate flow stories, inventory links, and static proof limits. |
| `examples/threadline_phoenix/e2e/support/operator-route-evidence.test.ts` | From `examples/threadline_phoenix/e2e`: `./node_modules/.bin/tsx --test support/operator-route-evidence.test.ts` | Source/inventory contract only; extend the current Export-story omission pattern to ensure Evidence stories cannot disappear from the authored tree or inventory. No browser is started by this direct source test. |
| Formatting | `mix verify.format` | Project's named formatting entrypoint. |

**EVID-06 boundary:** Source, ExUnit and Storybook checks do not establish keyboard activation or 320 CSS-pixel reflow in both themes. The user's Phase 270 approval authorizes one bounded Evidence-specific browser check for these criteria, after cheap checks and focused mounted owners pass. Use the existing managed E2E runner with a unique isolated partition and retained receipt; set retries to zero and do not rerun a failed browser attempt without fixing its cause. The previous browser window remains consumed and is not renewed for broader route, zoom, clipboard, or full-suite work.

No tests, applications, databases, or browsers were run for this research artifact.

## Security Domain

ASVS 5.0.0 is the current published OWASP standard; its chapter names differ from the older V2 Authentication / V3 Session Management numbering in generic planning templates. [CITED: [OWASP ASVS 5.0.0](https://github.com/OWASP/ASVS/blob/master/5.0/docs_en/OWASP_Application_Security_Verification_Standard_5.0.0_en.json)]

| ASVS 5.0.0 category | Applies | Phase control |
|---|---|---|
| V2 Validation and Business Logic | Yes | Keep URL subject/reference parsing and shape validation in the mounted LiveView; params are untrusted. [VERIFIED: `evidence_live.ex:221-275`; [LiveView security model](https://phoenix-live-view.hexdocs.pm/security-model.html)] |
| V6 Authentication | Inherited | Host authentication remains the outer route result; no auth feature or role change. [VERIFIED: `270-CONTEXT.md`; [LiveView security model](https://phoenix-live-view.hexdocs.pm/security-model.html)] |
| V7 Session Management | No new control | This phase adds no session handling or authentication state. [VERIFIED: `270-CONTEXT.md`, phase boundary] |
| V8 Authorization | Yes | Preserve the existing host-owned Evidence capability callback; a static disabled story is not an authorization decision. [VERIFIED: `270-CONTEXT.md`, Storybook catalog and proof] |
| V11 Cryptography | No | No cryptographic operation, secret, token, or storage change is in scope. [VERIFIED: `270-CONTEXT.md`, phase boundary] |

## Assumptions Log

No package, schema, route, authorization, or compatibility assumptions are needed. The precise extraction seam for the reusable production presentation is an implementation choice; keep it within the existing Evidence renderer/component boundary and preserve the current output contract.

## Sources

### Primary
- `lib/threadline/operator_surface/live/evidence_live.ex` — request parsing, query behavior, claim/provenance copy, history and return links.
- `test/threadline/operator_surface/live/evidence_live_test.exs` — mounted Evidence behavior and existing outcome coverage.
- `examples/threadline_phoenix/test/threadline_phoenix_web/walkthrough_evidence_test.exs` — current direct seeded Evidence walkthrough.
- `examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/retention_preview.ex` and `examples/threadline_phoenix/storybook/screens/redaction/ordinary.story.exs` — nearest production renderer/story patterns.
- `examples/threadline_phoenix/e2e/support/operator-journey-inventory.json` — existing route/job and proof owners.
- [Phoenix LiveView navigation docs](https://phoenix-live-view.hexdocs.pm/1.1.19/live-navigation.html) and [security model](https://phoenix-live-view.hexdocs.pm/security-model.html) — patch and trust-boundary guidance; local source confirms behavior for the installed version.
- [OWASP ASVS 5.0.0 source](https://github.com/OWASP/ASVS/blob/master/5.0/docs_en/OWASP_Application_Security_Verification_Standard_5.0.0_en.json) — current chapter names.

## Metadata

**Confidence breakdown:** Source ownership and current behavior HIGH; mounted/static proof boundaries HIGH; external framework guidance HIGH for the local lockfile plus official docs; ASVS category mapping HIGH for the cited 5.0.0 source.  
**Research date:** 2026-12-07  
**Valid until:** 2027-01-06
