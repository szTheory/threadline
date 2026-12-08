# Phase 270: Review one Evidence snapshot and its proof history - Pattern Map

**Mapped:** 2026-12-07  
**Files classified:** 11 planned areas  
**Analogs found:** 10 / 11 (one presentation seam has role matches but no exact Evidence renderer)

## File Classification

| New/Modified File or Area | Role | Data Flow | Closest Analog | Match Quality |
|---|---|---|---|---|
| `lib/threadline/operator_surface/live/evidence_live.ex` | LiveView/page component | Request-response, events | Same Evidence LiveView | exact |
| Evidence production preview boundary under `examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/` | Component / presenter | Transform, static presentation | `storybook/retention_preview.ex`; `PolicyRedactionLive.inspection/1` | role-match; no extracted Evidence presenter yet |
| `examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/fixtures.ex` | Fixture utility | Transform | `redaction_inspection(:ordinary)` and its named outcome clauses | exact role |
| `examples/threadline_phoenix/storybook/screens/evidence/*.story.exs` | PhoenixStorybook screen stories | Static presentation | `screens/redaction/ordinary.story.exs`; `screens/retention/*.story.exs` | role-match |
| `examples/threadline_phoenix/storybook/user_flows/*evidence*.story.exs` | PhoenixStorybook flow stories | Static composition | `user_flows/operator_redaction_inspection.story.exs`; `operator_export_status.story.exs` | role-match |
| `examples/threadline_phoenix/storybook/screens/_.index.exs`, `user_flows/_.index.exs` | Storybook indexes | Static catalog mapping | Existing entries in both indexes | exact |
| `test/threadline/operator_surface/live/evidence_live_test.exs` | Mounted LiveView test | Request-response, events | Same Evidence mounted test | exact |
| `examples/threadline_phoenix/test/threadline_phoenix_web/walkthrough_evidence_test.exs` | Host walkthrough test | Request-response | `WALK-04-01` in the same file | exact |
| `examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs` | Story/render/inventory contract test | Static rendering, source and inventory checks | Phase 266 Redaction ordinary screen and task-guide tests | role-match |
| `examples/threadline_phoenix/e2e/support/operator-journey-inventory.json` | Canonical journey/catalog data | Structured metadata | Existing `route.evidence` and `resource.storybook` entries | exact |
| `examples/threadline_phoenix/e2e/support/operator-route-evidence.test.ts` and `e2e/tests/operator-route-states.spec.ts` | Source contract and browser tests | Source transform; browser request-response | Storybook hierarchy contract; Evidence navigation and accessibility owners | role-match |

The filenames for the new preview and stories are planning choices. Keep them inside the existing Storybook tree and use separate named stories for each required state and each flow.

## Pattern Assignments

### `lib/threadline/operator_surface/live/evidence_live.ex` (LiveView, request-response/events)

**Analog:** The current Evidence page itself, especially request parsing and URL helpers.

- `handle_params/3` parses the existing subject/reference/mode query and calls `load_records/2` only when the host-provided Evidence capability is enabled (`evidence_live.ex:33-59`). Keep query validation and mounted reads in this owner.
- `render/1` composes `UI.Page.shell`, the Evidence workflow summary, claim disclosure, and results (`evidence_live.ex:67-125`). Continue using the existing page and state components.
- `fetch_records/3` owns distinct overview, subject list, selected latest, and selected history reads (`evidence_live.ex:281-322`). Do not move DB reads into Storybook fixtures.
- `build_row/1` uses `Proof.present_record/1` and a bounded provenance projection (`evidence_live.ex:363-396`). Preserve that projection; do not expose arbitrary detail or provenance values through a new renderer.
- History already encodes the selected pair. The current return helper is subject-only (`evidence_live.ex:524-531`, `:507`):

```elixir
defp history_path(base_path, subject, subject_ref_json) do
  "#{base_path}/evidence?" <>
    URI.encode_query(%{
      "subject" => subject,
      "subject_ref_json" => subject_ref_json,
      "mode" => "history"
    })
end

defp subject_path(base_path, subject), do: "#{base_path}/evidence?subject=#{subject}"
```

Construct the return destination with the same query keys and existing encoder, retaining both the exact subject reference and latest mode. The selected URL is untrusted input; keep it behind the current parser/validation path.

### Evidence production preview boundary (component/presenter, transform)

**Closest analogs:** `examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/retention_preview.ex` and `lib/threadline/operator_surface/live/policy_redaction_live.ex`.

`RetentionPreview.screen/1` wraps the app in the shared operator screen and calls the production `Components.retention_page` with deterministic scene data (`retention_preview.ex:11-53`). The Redaction Storybook calls the production `PolicyRedactionLive.inspection/1` and opts into its presentation-only mode (`screens/redaction/ordinary.story.exs:30-48`):

```elixir
<.operator_screen current={:policy} coverage_enabled policy_enabled evidence_enabled exports_enabled id_prefix="redaction-screen">
  <PolicyRedactionLive.inspection
    report={@fixture.report}
    schema={@fixture.schema}
    available_schemas={@fixture.available_schemas}
    form_error={@fixture.form_error}
    inspected_at={@fixture.inspected_at}
    base_path={@fixture.base_path}
    coverage_enabled={@fixture.coverage_enabled}
    evidence_enabled={@fixture.evidence_enabled}
    open_policy_details={true}
    static_preview={true}
  />
</.operator_screen>
```

Evidence currently keeps its subrenderers private in `EvidenceLive`, so there is no exact extracted-presentation analog. Use the smallest shared seam that lets mounted Evidence and the fixture preview render the same production markup. Keep the host authorization callback, query parsing, repository calls, and retry event on the mounted LiveView. A capability-disabled Storybook scene is a fixed presentation, not an auth denial.

### Evidence fixture and state stories (fixture utility / static presentation)

**Analogs:** `Fixtures.redaction_inspection(:ordinary)` and `screens/redaction/ordinary.story.exs`.

- The fixture builds deterministic fictional configured/deployed values and returns all inputs needed by the production inspection (`fixtures.ex:307-352`). The ordinary fixture is repeatable and does not inspect the current DB.
- Redaction's screen story gets the fixture once, renders the production component inside `operator_screen`, and documents route/job/proof ownership plus static limitations (`ordinary.story.exs:8-48`).
- The Storybook wrapper is the theme/screen boundary. Keep product UI inside it and use separate named Evidence stories for populated, no-match, read-failure, and host-capability-disabled states. Do not put all four state families into one page.
- No-match, failed read, and unsupported capability are separate source states. Do not make a static read-failure story look recoverable, and do not add Retry unless the story is mounted and can perform the event.

### First-time and repeat flow stories (static composition)

**Analogs:** `user_flows/operator_redaction_inspection.story.exs` and `user_flows/operator_export_status.story.exs`.

The Redaction flow uses `psb-user-flow` sections with anchored headings, story links, concise directions, and source notes that say it does not navigate, authorize, or read the DB (`operator_redaction_inspection.story.exs:14-53`, `:56-104`). The Export flow composes two screens and names user-visible steps (`operator_export_status.story.exs:36-80`). Use that composition style for two distinct flows:

- First-time: Retention handoff selects only `retention_run`; the reviewer chooses the Offboarded Co reference in Evidence, then follows history and return links.
- Repeat: start from the Evidence URL already containing the selected subject/reference.

Story links document what the mounted route does; they do not implement `patch`, a database read, permissions, or focus movement. Include route/job/scenario/fixture/proof references in `source_doc` as the existing flow stories do, and state the static boundary there.

### Mounted Evidence tests (test, request-response/events)

**Analog:** `test/threadline/operator_surface/live/evidence_live_test.exs` is the authoritative owner.

- Test router setup wires the existing Evidence callback and test repo into the mounted operator surface (`evidence_live_test.exs:17-37`). Keep capability/auth behavior in this route owner.
- The same file distinguishes capability-disabled, exact selected-reference no-match, history, and read-outage/retry behavior (`:233-244`, `:472-524`, `:588-634`). Extend the existing selected-reference history test to exercise return and assert the resulting URL/state for that exact pair.
- The synthetic unavailable repo raises a `DBConnection.ConnectionError`, and the click test confirms Retry remains a real mounted event while not claiming recovery (`:9-15`, `:605-634`).
- Host authentication denial belongs to the example host route, not a static Evidence fixture.

### Example task walkthrough (test, request-response)

**Analog:** `examples/threadline_phoenix/test/threadline_phoenix_web/walkthrough_evidence_test.exs`, especially `WALK-04-01` (`:21-57`). It uses the seeded run reference and `admin_conn`, asserts the selected run and `Proven` status, then separately verifies the Offboarded Co Timeline's empty state. Current code directly GETs selected Evidence (`:23-35`). Extend this owner to follow the existing generic Retention handoff and select the run in Evidence without implying that the link itself selects the exact record. Preserve the independent empty-Timeline proof and its scope limitation.

### Story/render, flow and catalog contracts (tests and inventory)

**Analogs:** Redaction tests in `examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs:2852-2976` and `:3037-3148`; inventory route `route.evidence` in `e2e/support/operator-journey-inventory.json:389-424`.

The Redaction screen contract checks deterministic fixture equality, renders the actual production presenter both alone and inside the themed screen, and verifies the story has no DB call or fake event (`storybook_stories_test.exs:2862-2960`). Its task-guide contract verifies index entries, routes, job/proof references, static limitations, source paths, and inventory/catalog refs (`:3037-3148`). Extend these nearest contracts rather than adding another registry or only checking that files exist.

The Evidence inventory already owns `route.evidence`, `job.operator-evidence-review`, auth/capability descriptions, mounted source refs, and `proof-evidence-1/2` (`operator-journey-inventory.json:389-413`). Reconcile its stale loading disposition against the route (no rendered loading state), and add exact screen/flow/source ownership to both the route and `resource.storybook`. Preserve existing unrelated in-progress inventory edits.

`operator-route-evidence.test.ts` already protects canonical story-tree and state-story/source parity (`:1101-1143`). Extend this source-only contract for Evidence's distinct stories and route/catalog links. It proves authored source/inventory consistency only; it is not browser proof.

### Browser check (Playwright, mounted navigation/accessibility)

**Analogs:** `examples/threadline_phoenix/e2e/tests/operator-route-states.spec.ts:1080-1161`, `:1984-2025`, and `e2e/tests/operator-accessibility.spec.ts:287-352`.

The Evidence navigation test logs in, selects the seeded Offboarded Co run, verifies the exact encoded subject/reference in the history link, clicks through, checks the retained reference and disclosure, then probes a long reference and prevents horizontal overflow (`operator-route-states.spec.ts:1080-1141`). Extend it with a real return-to-latest click and assert the exact pair remains in the URL. Its existing host support account check keeps capability-disabled distinct from no-match and read failure (`:1143-1159`).

The accessibility owner already selects light/dark/system themes and runs the Evidence history screen at 320, 768, and 1280 CSS pixels, checking focus reachability and overflow (`operator-accessibility.spec.ts:292-352`). Keep the phase check bounded to Evidence and the approved 320px/two-theme scope; do not use a static story to claim mounted keyboard navigation or browser behavior.

## Shared Patterns

### Production rendering and static boundaries

**Sources:** `retention_preview.ex:13-53`; `screens/redaction/ordinary.story.exs:30-48`; `operator_redaction_inspection.story.exs:45-53`.

Render real production presentation through the shared operator wrapper with deterministic fixtures. Keep static stories free of DB access, mounted navigation, authorization claims, and controls that cannot work. Keep those claims with mounted LiveView and browser owners.

### Authorization and failure outcomes

**Sources:** `evidence_live_test.exs:17-59`, `:233-244`, `:605-634`; `operator-journey-inventory.json:407-412`.

Host authentication, Evidence capability-disabled, no-match, and read failure are separate outcomes. Static capability-disabled copy must not imply permission denial. Only the mounted failed-read view owns a functional Retry action.

### Canonical catalog ownership

**Sources:** `operator-journey-inventory.json:389-424`; `operator-route-evidence.test.ts:1101-1143`.

Keep route/job/actor/state/fixture/proof and Storybook source refs together in the existing journey inventory. Keep its source locators synchronized with authored stories and test that relationship. Do not create a second Storybook or JTBD manifest.

### Worktree safety

The shared worktree has maintainer edits in the journey inventory, Storybook fixtures/wrapper/stories/tests, route-state browser tests, and shared UI files. Review each current diff before editing and make focused additive changes; never restore, replace, or stage unrelated files.

## No Exact Analog

| File/Seam | Role | Data Flow | Reason |
|---|---|---|---|
| Reusable Evidence presentation callable by both the mounted page and Storybook preview | Component/presenter | Transform and request-response | `EvidenceLive` owns private render functions; Redaction and Retention show the target boundary but not the extraction from one Evidence LiveView. Keep the extraction local and behavior-preserving. |

## Metadata

**Analog search scope:** Evidence LiveView and tests; Storybook preview/fixture/screen/flow/index patterns; journey inventory and story-source contracts; Evidence and accessibility browser owners.  
**Tracked-source gate:** Every analog path above is tracked repository source; no installed dependency/runtime mirror is used as an implementation analog.  
**Pattern extraction date:** 2026-12-07
