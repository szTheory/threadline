# Next milestone scoping synthesis

**Date:** 2026-11-20  
**Status:** Research and rolling proposal complete; v1.54 selected and active.  
**Recommendation:** Run v1.54 as the bounded Redaction inspection task-craft slice approved by the maintainer. Keep dependency advisory work on the release train, separate from UI scope. v1.54 is a planning label, not a package release.

## Reconcile the project state

The shared workspace presented a stale checkout that appeared to have v1.51
still underway. Cross-checking Git state, milestone archives, STATE.md and
ROADMAP.md found a newer planning checkout where v1.53 is already archived,
v1.52 and v1.53 are complete, and no milestone was active at that time. The newest planning
state is authoritative. Do not resume the old phase or mutate the stale
checkout. Preserve the newer checkout's unrelated dirty Actor History and UI
work. The standing service and attempt limits remain in force: Storybook on
4100 and isolated Postgres on 5433 stay running; do not use 5432 or renew
consumed test/browser/foreground windows.

v1.53 completed the Actor History job, with 9/9 requirements and no requirement,
integration, or flow blockers. Its audit retains narrow verification debt; it
does not make whole-product UI-completion claims. v1.51 and v1.52 are also
archived. This is sufficient to continue; there is no
unfinished prior milestone to complete.

## Proposed v1.54 outcome

**Operator job:** inspect configured redaction policy against currently
deployed trigger policy, understand what the inspection established, and know
what remains outside its scope.

**Outcome:** make the existing Redaction job easier to understand across a
native PhoenixStorybook screen/state and a user-flow guide, with direct mounted
proof for configured-schema zero-count categories. Keep the canonical operator
journey inventory as the only route/job/actor/state/fixture/proof registry.

This is a task-craft and proof/catalog gap, not a confirmed policy error, data
leak, or compliance gap:

- The production LiveView already has distinct empty-category copy, including
  “All configured tables introspected.” and “No matching deployed policy rows
  yet.” The exact labels and their meaning need a task-first review, not a
  presumed rewrite.
- Existing mounted proof covers ordinary configured/deployed comparison,
  no configured policy, invalid schema recovery, unreadable deployment,
  refresh, and non-disclosure canaries. It does not directly assert the
  configured-schema zero-count category copy as a full state.
- The inventory maps Redaction states and the mounted proof, but there is no
  native Redaction screen/flow story in the catalog.
- Phase 251 fixed a separate false-match case. Do not reopen that fix or turn
  this proposal into a policy SQL, capture, historical-row, or export change.

Relevant owners: the production renderer is
lib/threadline/operator_surface/live/policy_redaction_live.ex; the mounted
LiveView owner is test/threadline/operator_surface/live/policy_redaction_live_test.exs
and the route-state journey is
examples/threadline_phoenix/e2e/tests/operator-route-states.spec.ts. The
canonical route/job/state/proof entry is in
examples/threadline_phoenix/e2e/support/operator-journey-inventory.json near
the Redaction route definition.

### Proposed boundary for milestone setup

Keep requirements focused on one existing operator job:

1. Review Redaction's current labels, page hierarchy, state distinctions, and
   inspection limits against the approved Threadline brand and operator
   vocabulary. Change copy only where the task review shows a concrete
   ambiguity.
2. Add a native, production-rendered PhoenixStorybook screen/state example and
   user-flow guide for this job. Add separately named states only when they
   represent meaningful distinctions; do not combine unrelated state families
   into one showcase.
3. Use ordinary deterministic policy data for the normal state. Keep sensitive
   value canaries and long/boundary stress data separate. Mark static stories
   as static and read-only in PhoenixStorybook's normal presentation.
4. Strengthen the existing mounted owner to assert configured zero-count
   headings and exact explanatory copy while preserving the distinct
   no-policy, unreadable, invalid-schema, authorization, and no-leak proof.
5. Check Threadline brand consistency, light/dark Storybook canvas behavior,
   keyboard use, responsive layout, contrast, and complete-task clarity at the
   affected component/screen/flow levels. Use mounted owners for routing,
   authorization, data reads, refresh, focus, or mutation claims.

Exclude policy semantics or SQL changes, new public APIs, broad behavior churn,
historical redaction, downstream export claims, compliance claims, broad
Acme/Globex renames, Fablebook/React migration, a parallel catalog registry,
and a full-catalog screenshot pass. Keep the milestone to planning and
execution work that directly supports this job. The maintainer's live
PhoenixStorybook review happens after the milestone; capture feedback, complete
bounded quick cleanup where appropriate, and carry larger requests forward.

## Alternatives and adversarial pass

| Choice | Benefit | Cost or risk | Decision |
| --- | --- | --- | --- |
| Redaction inspection task craft | High-consequence operator job; concrete native Storybook and exact mounted-proof gaps; reuses a mature route and renderer | No product defect is established; avoid turning coverage work into a speculative policy rewrite | Selected for v1.54, explicitly framed as task craft and evidence coverage |
| Evidence task next | No screen/flow story; potential coherent job slice | No stronger current user-job evidence than the Redaction gap | First fallback if fresh review shows Redaction's catalog/proof gap no longer exists or has no user value |
| Coverage readiness task next | Has a tracked-ready screen story; supported route and mounted owners | Less direct evidence of a concrete problem than Redaction's missing screen/flow story and configured-zero proof | Compare with Evidence at the next selection if Redaction is closed |
| Retention flow guide | Nine screen stories already exist | Could add redundant catalog material without an identified user-flow blocker | Defer until the inventory/review shows an actual end-to-end task gap |
| Broad design-system or data-renaming milestone | Could make visible consistency changes across many screens | Risks divorcing work from a real job, widening review scope, and duplicating existing components/fixtures | Keep brand and system consistency cross-cutting through vertical user-job slices |

The maintainer approved v1.54 using the reviewed scope below. The adversarial reviewer corrected the initial Redaction rationale: current code
already has zero-category copy, so do not call it missing. The precise remaining
gaps are direct configured-schema zero-count proof and the native screen/flow
catalog entry. If fresh source review closes both gaps or shows no task value,
close the stale copy lead and compare Evidence with Coverage instead.

## Release-train dependency findings

GitHub Dependency Health failed on Nov 19 and Nov 20 on Plug and the
example-only idna advisory. Open issue [#112](https://github.com/szTheory/threadline/issues/112)
contains both findings. This is not a dependency-only milestone.

- At research time, root, bench, and example locks had Plug 1.20.3. Threadline's root runtime
  requires Plug; the library itself does not configure multipart parsing. The
  bundled Phoenix example enables multipart parsing and its example config
  binds to all interfaces. The Plug advisory is moderate, affects versions
  before 1.20.4, and describes unauthenticated memory exhaustion when multipart
  parsing is enabled. Apply at least Plug 1.20.4 in the coordinated lockfile
  release-train batch before the next required clean dependency audit or package
  release. Preserve the existing Plug floor; do not raise it because the
  library itself does not configure the affected parser.
- The example lock has idna 7.1.0. The EEF CNA record says versions below 8.0.0
  are affected by super-linear CPU work on long attacker-controlled xn--
  labels. Project policy treats example-only findings as nonblocking, but the
  finding remains part of #112's non-clean health report. Swoosh 1.28.0
  currently constrains idna below 8. Upstream Swoosh 1.30.0 permits idna below
  9 and documents IDNA 8 support, but its manifest requires Elixir ~> 1.16
  while the Phoenix example advertises Elixir ~> 1.15. Swoosh 1.29.3 also
  requires Elixir ~> 1.16 and still constrains idna below 8. The root project
  protects its Elixir 1.15 floor with a minimum-version lane. Do not raise that
  floor or override Swoosh's constraint just to clear this example-only
  finding. Keep idna as a tracked, nonblocking audit item and revisit when
  upstream offers a compatible path or the maintainer explicitly changes the
  support policy. Do not claim the Plug patch alone closes #112.
- The authorized release-train patch updated Plug to 1.20.4 in the root, bench,
  and example lockfiles, using isolated task-local Mix paths. The named
  `mix verify.deps_audit` then exited nonzero: the Plug advisory is gone, but
  the root still has blocking LiveView 1.2.11 (fixed in 1.2.14), the example
  has LiveView 1.1.33 (fixed in 1.1.34), and the example-only idna finding
  remains nonblocking. No claim that issue #112 is fully cleared is warranted.
- The LiveView advisory concerns a crafted URL-less WebSocket join that can
  skip `live_session` on-mount hooks. The Redaction LiveView defines
  `handle_params/3` and reads the authorization-hook assign before inspecting
  policy; no Threadline exploit has been confirmed. Updating LiveView locks to
  patched versions is a separate security decision. The maintainer was asked
  whether to extend the release-train patch; response is pending. Keep all
  dependency work outside v1.54 and preserve the Elixir 1.15 floor and the
  nonblocking idna treatment.

Primary sources: [Plug security advisory
GHSA-qj4r-jh2r-rw3f](https://github.com/elixir-plug/plug/security/advisories/GHSA-qj4r-jh2r-rw3f),
[EEF CNA CVE-2026-117678](https://cna.erlef.org/cves/CVE-2026-117678.html),
[Swoosh 1.30.0 dependency manifest](https://github.com/swoosh/swoosh/blob/v1.30.0/mix.exs),
the [Swoosh 1.29.3 dependency manifest](https://raw.githubusercontent.com/swoosh/swoosh/v1.29.3/mix.exs),
and [Swoosh 1.30.0 changelog](https://github.com/swoosh/swoosh/blob/v1.30.0/CHANGELOG.md).
The named dependency-audit result is recorded above; no other tests were run
as part of milestone setup.

## Rolling horizon

1. **v1.54 — Redaction inspection task craft and state proof**, subject to
   maintainer selection as above.
2. **Next UI slice — Evidence**, if Redaction is closed; otherwise compare
   Evidence and Coverage by user job, missing story/state, and proof-owner fit.
3. **Following UI slice — Coverage**, or Retention only when a concrete
   end-to-end task gap exists. Continue one job per milestone.
4. **Later scenario seed — Logistify**, only if the dispatch → reassignment →
   sync-account task helps explain a selected operator job. Do not bulk-rename
   Acme or Globex. Normal fictional data and sensitive-data stress cases stay
   separate.
5. **Conditional safety, performance, integration, and footprint work** moves
   up only on a reproduced safety defect, current measured bottleneck, specific
   adopter request, or measured consumer cost. Reuse suitable icons before
   creating custom assets.

At every UI slice, apply the approved brand and improve the design system
through shared production components and complete jobs; do not claim the whole
admin UI is finished. Maintain the requested end-of-milestone live Storybook
review and capture high-signal corrections in the rolling backlog.

## GSD milestone setup

The maintainer selected v1.54 and authorized GSD autonomous through closeout.
Requirements are active in `.planning/REQUIREMENTS.md`; create and approve the
roadmap before phase planning. Then run GSD autonomous through discussion,
planning, execution, verification, and reviews. A new LiveView advisory was
found in the separate dependency audit after the authorized Plug lock update;
the maintainer's version-bump decision is pending. Keep that release-train work
outside v1.54.
