# Phase 274: Primitive Stories - Context

**Gathered:** 2026-12-31
**Status:** Ready for planning
**Mode:** Autonomous; no question was put to the maintainer. **D-02, D-04, D-05 and D-06 are judgement calls the maintainer may want to overturn.**

<domain>
## Phase Boundary

CAT-02: every shared primitive (`UI.*`, `Components.*`) has a Storybook entry showing each variant, size and state it supports, and no `pending(274, ...)` line is left in `storybook_coverage_manifest.ex`.

Stories and tests only. No new public API, route, config key, dependency or operator copy. No pattern, area or screen stories (275, 276). No Hex publish.
</domain>

<decisions>
## Implementation Decisions

- **D-01: The work list.** 12 components with no story (`icon`, `logo.compact`, `surface_header`, `unsupported_view`, `data_state`, `empty_state`, `error_state`, `loading_state`, `inline_copy`, `value`, `input`, `shell`) and 18 declared variant values: the 30 `pending(274` lines.
- **D-02: "Every state" is wider than the omission test.** `storybook_coverage_test.exs` sees only `values:` attributes and counts a default as covered. So a new `storybook_primitive_states_test.exs` lists the rest (booleans, `nil` cases, slots, reasons, kinds) and is filled in red-first. Where the source has the list (icon names, `data_state` reasons, `input` types, `Presentation.kinds/0`), the test reads the source so a new one fails. Existing stories that miss a state get variations added. A default value is shown in a variation too.
- **D-03: Where new stories go.** `display/`: `icon`, `logo`, `inline_copy`, `value`. `data/`: `empty_state`, `error_state`, `loading_state`, `data_state`. `forms/`: `input_control` (sidebar "Control"; `input.story.exs` already belongs to `UI.Form.field/1` and stays). `page/`: `shell` ("Page Shell"), `surface_header`, `unsupported_view` ("Unavailable View"). No new folder, no change to the archived list in `storybook.ex`.
- **D-04: Variants no mounted screen uses are still shown** (`page_header` `display`, `data_state`, several `empty_state` variants), and their stories are visible in the sidebar. CAT-02 is about what the primitive supports.
- **D-05: Show what renders, even where it looks like the default.** `stat_tile` `signal` has no style rule, and some `empty_state` variants differ only by icon and role. Story them truthfully and record the missing `signal` style in `deferred-items.md`. Do not add CSS for it.
- **D-06: States deliberately not shown**, with reason (record the same in the states test):
  - `shell theme_mode="fixed"`: a fixed preview is pinned to one theme, which the render check rejects; Storybook's theme switch covers both.
  - `drawer static_preview`: a preview harness switch, not an operator state.
  - `toast` without `id`: Storybook injects one; the clipboard form is in `groups/clipboard_feedback`.
  - Copy-script-off fallbacks of `ref`, `inline_copy`, `value`, `tabs`: an app-wide setting.
  - `Script.js`, `Style.css`, `clipboard_toast_templates`: already exempt, reasons in the manifest.
- **D-07: Registering a new story** (all six, or a test fails):
  1. `<name>.story.exs`: `def doc, do: nil`, `source_doc/0` naming its fixtures, `def function` pointing at the production component, `theme_mode="storybook"` on every preview, a non-empty description and no `note` on every variation, `id_prefix` or ids that stay unique on the page.
  2. Entry in the folder's `_.index.exs`, appended after the existing ones.
  3. `sourceRefs` entry under `resource.storybook` in `e2e/support/operator-journey-inventory.json` (`catalog-path-...` id, `defmodule` line as locator).
  4. A guide link: display and page stories in `components/guides/actions_display_page`, forms in `components/guides/forms`; update the link counts in `operator-storybook.spec.ts`. Data stories need none. (Found in 274-01: the actions/display/page guide lists its links twice, in `source_doc/0` and in `render/1`, and the spec counts them in two places, the reported-story case and the "Phase261 focused component guide" test.)
  5. Delete its `pending(274` lines.
  6. Its rows in the states test.
- **D-08: Changing an existing story** also means appending the new variation ids, in order, to the ExUnit list in `storybook_stories_test.exs` and, where the story is in `phase260FocusedStories`, to `operator-storybook.spec.ts`.

### UI decisions (no separate UI-SPEC: no new operator-visible markup)

- Stories render the production component; no copied markup, no new operator CSS. Layout helpers for a preview live in Storybook's stylesheet.
- Fictional ReplyDock data from `Storybook.Fixtures`; long and non-Latin values where the component takes free text.
- Descriptions name the situation ("Read-only support access", "Still loading"), never "happy path" or "boundary" (checklist, GLOSSARY.md). No "Evidence" or "proof history" in preview text; code names such as `:evidence` in a description are fine.
- Controls in a preview follow the DESIGN-SYSTEM preview control rule.
- If a story exposes a real product defect (overflow at 320 or 390px, unreadable in one theme), fix it minimally in the component's CSS, refresh the style golden per `test/fixtures/style/README.md`, and say so in the SUMMARY. A story-only layout problem is fixed in the story.

### Claude's Discretion

Variation ids and descriptions, how icons are grouped, state test layout.
</decisions>

<code_context>
- Model stories: `components/actions/button.story.exs`, `components/display/stat_tile.story.exs`; multi-preview chrome: `groups/app_shell.story.exs`; wrapper and `operator_screen`: `lib/threadline_phoenix_web/storybook/wrapper.ex`.
- `storybook_stories_test.exs:975` flunks any story that draws `empty_state` or `data_state` ("use an existing owner"). Those two clauses go once the owners exist.
- `error_state` and `focus_heading` move focus on mount; keep the variation count small and check the page does not jump badly.
- `surface_header` is sticky and, at desktop width, `.tl-shell-nav` is viewport-high. Check each variation at 1280 as well as 390.
- The browser lane opens every story at 320, 375, 1280 (`operator-storybook.spec.ts`) and 390px (`operator-storybook-render.spec.ts`), both themes, so new stories must fit 320px.
</code_context>
