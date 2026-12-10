---
phase: quick-261120-nrt
plan: 01
type: execute
wave: 1
depends_on: []
files_modified:
  - examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs
autonomous: true
requirements: [QUICK-261120-NRT]
must_haves:
  truths:
    - Segmented Control expects every existing variation in declaration order, including actor_history_window_max after actor_history_window.
    - Error State expects generic_error, invalid_actor_reference and long_error in declaration order.
    - The full Storybook owner produces a retained result using the prepared isolated environment and task-owned PostgreSQL port 5433; a failure prevents completion.
    - Only the two authorized expected-ID lists change; story implementations, other expectations and unrelated dirty hunks remain intact.
  artifacts:
    - path: examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs
      provides: Two explicit expected-ID lists aligned with existing story declarations
  key_links:
    - from: examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs
      to: examples/threadline_phoenix/storybook/components/page/segmented_control.story.exs
      via: SegmentedControlStory ordered variation contract
    - from: examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs
      to: examples/threadline_phoenix/storybook/components/data/error_state.story.exs
      via: ErrorStateStory ordered variation contract
---

<objective>
Align the two remaining authorized Storybook expected-ID lists with their existing story implementations.

Purpose: Remove the two demonstrated list mismatches exposed after the earlier Empty State and Pager corrections without expanding the maintainer-authorized test-only scope.
Output: Two expected-ID list edits, a full Storybook owner receipt and an honest completion or blocked summary.
</objective>

<context>
@AGENTS.md
@.planning/STATE.md
@.planning/conventions/research-verification-and-efficiency.md
@.planning/quick/261120-n8n-align-storybook-variation-contract-expec/261120-n8n-SUMMARY.md
@examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs
@examples/threadline_phoenix/storybook/components/page/segmented_control.story.exs
@examples/threadline_phoenix/storybook/components/data/error_state.story.exs
</context>

<tasks>
<task type="auto">
  <name>Align the two remaining explicit variation lists and run their full owner</name>
  <files>examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs</files>
  <action>
Work in the already confirmed active worktree and preserve all unrelated working-tree and index changes. Capture the target file before editing so the task delta can be compared independently of its pre-existing dirty hunks. This is a one-task Quick correction using proven internal patterns; no discovery, dependency installation, new test scaffold or implementation change is needed.

Change only these two expected-ID literals in the existing contract tables: for SegmentedControlStory replace ~w(default alternate_selected long_labels actor_history_window)a with ~w(default alternate_selected long_labels actor_history_window actor_history_window_max)a; for ErrorStateStory replace ~w(generic_error long_error)a with ~w(generic_error invalid_actor_reference long_error)a. The Error State order follows the actual declarations because assert_component_story_contract! compares ordered lists. Keep the existing helper and equality checks. Do not modify story implementations, any other expectation, the nearby ErrorStateStory two-item destructuring assignment, or unrelated dirty hunks. Do not reformat the whole file.

Confirm the prepared isolated Hex, dependency and build directories remain available, the explicit owner path exists, and the existing task-owned PostgreSQL endpoint is port 5433 before running the owner. Reuse prepared setup; do not install packages, modify lockfiles, probe shared PostgreSQL port 5432, or stop or duplicate the existing preview/database services. Run the exact command in the automated verification field from examples/threadline_phoenix in a managed background session, retaining logs and the actual exit status. Preserve existing consumed attempts, windows and explicit no-retry stops. Do not run broad suites or open a browser.

Explicit stop: if the full owner reveals a failure outside these two authorized expected-ID lists, preserve the failure receipt and stop/report to the parent without changing any additional assertion or story. In particular, ErrorStateStory already has a separate [generic_error, long_error] destructuring assignment that may fail when all existing variations reach that assertion; changing it is outside this task. A failed required owner remains verification pending and must not be labeled complete. Do not start additional correction or retry work after that stop.

Compare the result with the pre-task file and verify exactly the two authorized literal replacements. If an implementation commit is made, stage only a reviewed patch for those replacements, preserve pre-existing index content, and inspect the cached diff; never stage the full dirty file. Leave phase continuation and shared state bookkeeping to the parent. Record the exact command, actual exit status, changed scope and remaining blocker in the Quick summary.
  </action>
  <verify>
    <automated>From examples/threadline_phoenix: HEX_HOME="$TMPDIR/threadline-v154-hex" MIX_DEPS_PATH="$TMPDIR/threadline-v154-example-deps" MIX_BUILD_PATH="$TMPDIR/threadline-v154-example-build" DB_HOST=127.0.0.1 DB_PORT=5433 mix test test/threadline_phoenix_web/storybook_stories_test.exs</automated>
  </verify>
  <done>Both ordered lists match their existing story declarations, the task delta contains exactly those two literal replacements, and the full Storybook owner exits successfully. Otherwise retain verification pending, the failure receipt and the explicit out-of-scope stop. All story implementations, other assertions and unrelated dirty hunks remain unchanged.</done>
</task>
</tasks>

<threat_model>
## Trust Boundaries

| Boundary | Description |
| --- | --- |
| Existing dirty work to Quick patch | The two authorized replacements share a file with unrelated in-progress edits. |
| Test runner to dependencies and database | Verification must use prepared isolated paths and the existing task-owned endpoint. |

## STRIDE Threat Register

| Threat ID | Category | Component | Severity | Disposition | Mitigation Plan |
| --- | --- | --- | --- | --- | --- |
| T-Q261120NRT-01 | Tampering | Dirty test file and Git index | medium | mitigate | Compare with a pre-task snapshot and stage only the two reviewed replacements while preserving unrelated edits and index content. |
| T-Q261120NRT-02 | Tampering | Verification environment | medium | mitigate | Use explicit isolated dependency/build paths and database port 5433; preserve running services, consumed limits and stop on failures outside the two lists. |
| T-Q261120NRT-SC | Tampering | Dependencies | high | mitigate | Reuse prepared dependencies; install no packages and change no lockfiles. |
</threat_model>

<source_audit>
| Source | Item | Coverage |
| --- | --- | --- |
| GOAL | Align the two remaining demonstrated Storybook variation-list mismatches | The single task updates both literals and runs the full owner. |
| REQ | QUICK-261120-NRT: authorized bounded test-only correction | Only SegmentedControlStory and ErrorStateStory expected-ID lists are changed; no milestone requirement is claimed complete. |
| RESEARCH | Existing declarations, ordered equality and prepared isolated environment | Both IDs exist; declaration order is confirmed in source. Existing patterns require no external dependency or research artifact. |
| CONTEXT | Preserve stories, other assertions and dirty hunks; retain stop on additional failures | Explicit task restrictions, verification and completion criteria cover every constraint. No separate CONTEXT.md or D-XX decisions exist for this Quick task. |
</source_audit>

<verification>
Run the existing full Storybook owner with the exact prepared environment. Compare the pre-task and post-task target file to prove only the two list replacements changed; inspect any staged implementation patch separately from unrelated dirty hunks. A nonzero owner result remains a failed gate, including failures that predate this task. Stop and return its receipt without expanding scope.
</verification>

<success_criteria>
- Segmented Control includes actor_history_window_max immediately after actor_history_window.
- Error State expects generic_error, invalid_actor_reference and long_error in declaration order.
- The full Storybook owner passes in the prepared isolated environment before the task is marked complete.
- Only the two authorized lists change; additional failures cause a recorded stop and parent handoff.
</success_criteria>

<output>
Create .planning/quick/261120-nrt-align-remaining-storybook-variation-expe/261120-nrt-SUMMARY.md with the two changes, exact verification receipt, staging scope and remaining blocker. Mark complete only after acceptance passes; otherwise record verification pending and the parent's next action.
</output>
