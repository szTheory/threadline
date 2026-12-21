# Phase 257: Trust and Brand the Served Storybook Preview - Pattern Map

**Mapped:** 2026-11-16  
**Files analyzed:** 14 candidate existing owners
**Analogs found:** 14 / 14 (all named analogs are git-tracked)

The candidates below are deliberately conditional. First establish that the app process, checkout, route and served assets match the source under review. Until that identity check passes, assign no specific CSS or story file as the owner of a reported defect. The existing Storybook browser spec is the verification surface; source repairs stay limited to the shared owner or individual story that a matched reproduction identifies.

## File Classification

| New/Modified File | Role | Data Flow | Closest Analog | Match Quality / Condition |
|-------------------|------|-----------|----------------|---------------------------|
| `examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts` | test | request-response, file-I/O for attached diagnostics | Existing Storybook route, viewport and clipping checks in the same file | exact current owner; extend only for bounded identity/font/render proof |
| `examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/wrapper.ex` | component | request-response / static render | Existing `threadline_preview/1` in the same file | exact current owner; edit only if a reproduced shared preview-boundary issue requires it |
| `lib/threadline/operator_surface/style/01_tokens.css` | config / stylesheet | transform (tokens to rendered styles) | Existing scoped typography and theme tokens in the same file | exact style owner; conditional on a reproduced token/cascade defect |
| `lib/threadline/operator_surface/style/06_layout_primitives.css` | config / stylesheet | transform (shared card slots to rendered styles) | Existing `.tl-card__body` rule in the same file | exact owner for Plan 01's reproduced Foundation reading-size mismatch; change only the body prose role |
| `test/threadline/operator_surface/style_contract_test.exs` | test | transform (CSS source to role assertions) | Existing selector-block contracts in the same file | exact source-test owner for the confirmed base `.tl-card__body` reading role |
| `lib/threadline/operator_surface/style/08_overlays_motion.css` | config / stylesheet | transform (overlay styles to rendered preview) | Existing modal/drawer shell rules in the same file | exact style owner; conditional on a reproduced overlay-style defect |
| `lib/threadline/operator_surface/style/09_responsive.css` | config / stylesheet | transform (viewport rules to rendered preview) | Existing responsive table and breakpoint rules in the same file | exact style owner; conditional on measured local clipping/overflow |
| `examples/threadline_phoenix/storybook/data_display/data_table.story.exs` | component / Storybook page | request-response / static render | Existing Data Table story composition in the same file | exact current owner; conditional on a story-specific composition defect |
| `examples/threadline_phoenix/storybook/forms/field.story.exs` | component / Storybook page | request-response / static render | Existing Field story composition in the same file | exact current owner; conditional on a story-specific composition defect |
| `examples/threadline_phoenix/storybook/foundations/index.story.exs` | component / Storybook page | request-response / static render | Existing Foundations index composition in the same file | exact current owner; conditional on a story-specific composition defect |
| `examples/threadline_phoenix/storybook/groups/operator_groups.story.exs` | component / Storybook page | request-response / static render | Existing Operator Groups page composition in the same file | exact current owner; conditional on a story-specific composition defect |
| `examples/threadline_phoenix/storybook/operations/exports.story.exs` | component / Storybook page | request-response / static render | Existing Operations Export composition in the same file | exact current owner; conditional on a story-specific composition defect |
| `examples/threadline_phoenix/storybook/overlays/modal.story.exs` | component / Storybook component story | request-response / static render with explicit open/close state | Existing Modal trigger and variation in the same file | exact current owner; conditional on a story-specific composition defect |
| `examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs` | test | transform (source contracts) | Existing overlay, data-display and group story contracts in the same file | exact current owner; update only when a relevant story contract changes |

No new runtime files, routes, dependencies, or CI lane are indicated. `storybook_route_test.exs` is a useful existing route/security boundary, but Phase 257 keeps the current dev/test Storybook routes, so it is not a planned edit.

## Pattern Assignments

### `examples/threadline_phoenix/e2e/tests/operator-storybook.spec.ts` (test, request-response + file-I/O)

**Analog:** Same file; it already owns the Storybook render smoke and representative route set.

**Imports and test conventions** (lines 1-4):

```typescript
import { installControlledClipboard } from "../support/operator-browser-evidence.js";
import { expect, Page, test } from "@playwright/test";
import { mkdirSync, readFileSync, writeFileSync } from "node:fs";
import { resolve } from "node:path";
```

**Route and preview contract** (lines 10-22, 34-41, 66-87):

```typescript
const storybookIndexPath = "/dev/storybook";
const representativeStories = [
  { category: "foundation", path: "/dev/storybook/foundations/index", marker: "Foundation rules" },
  { category: "form", path: "/dev/storybook/forms/field", marker: "Form variation groups" },
  { category: "overlay", path: "/dev/storybook/overlays/modal", marker: "Overlay and disclosure contracts" },
  { category: "data display", path: "/dev/storybook/data_display/data_table", marker: "Data Display contracts" },
  { category: "group", path: "/dev/storybook/groups/operator_groups", marker: "Recurring operator groups" },
  { category: "operations export", path: "/dev/storybook/operations/exports", marker: "Static Operations Export" },
  // Other representative entries omitted.
];

async function expectThreadlinePreview(page: Page, marker: string) {
  const preview = page.locator(".threadline-ui[data-tl-theme]").first();
  await expect(preview).toBeVisible();
  await expect(preview).toHaveAttribute("data-tl-theme", /^(dark|light|system)$/);
  await expect(preview).toContainText(marker);
  await expectNoHorizontalOverflow(page);
}
```

Keep these exact routes and the existing Storybook suite boundary. The test's configured default is `http://127.0.0.1:4002`, overridable through `E2E_BASE_URL` (`examples/threadline_phoenix/e2e/playwright.config.ts:3,93-95`); explicitly bind/verify that target against the serving process before interpreting a pass. Do not change the default just because an older capture used another port.

**Local content and clipping evidence** (lines 149-160, 200-243): the existing Acme transaction geometry check inspects selected content nodes and their clipping ancestors, in addition to root measurements. Adapt that narrow method for the six reported pages; a root `scrollWidth` or wrapper size alone cannot clear local clipping. Current artifact-writing style is to attach JSON to `testInfo` and use a run-labeled path (lines 321-335), but keep any new diagnostics bounded to this phase's routes and required evidence.

```typescript
for (const width of [320, 767, 768, 769]) {
  await page.setViewportSize({ width, height: 900 });
  for (const selector of responsiveContentSelectors) {
    const elements = preview.locator(selector);
    const count = await elements.count();
    expect.soft(
      count,
      `VISUAL BASELINE [storybook 4521 responsive content presence] ${selector} must be represented at ${width}px`,
    ).toBeGreaterThan(0);
  }
}
```

For current-source identity and asset checks, reuse only the small shape in `examples/threadline_phoenix/e2e/support/operator-investigation-pair.ts:852-889`: it compares served Threadline CSS with ordered local source, checks embedded font descriptors/bytes against approved assets, and hashes the served bytes. Do not import the full mounted-investigation harness into this Storybook test.

**Served-font/render pattern** (existing mounted browser example, lines 1483-1500 of `examples/threadline_phoenix/e2e/tests/operator-accessibility.spec.ts`): await `document.fonts.ready`, call `document.fonts.load`, verify non-empty loaded faces, compare served font bytes with local brand bytes, and inspect computed font roles. Apply this inside the Storybook document and require matching family/weight `FontFace` entries to be loaded; that existing example only demonstrates the pattern and is not sufficient proof for every Storybook face or glyph.

```typescript
await page.evaluate(() => document.fonts.ready);
const loaded = await page.evaluate(async () =>
  (await document.fonts.load('600 28px "Threadline Familjen Grotesk"')).map((face) => face.status),
);
expect(loaded.length).toBeGreaterThan(0);
expect(loaded.every((status) => status === "loaded")).toBe(true);
```

Record the route, source/process identity, served CSS/JS/font identity, fixture/state, Threadline `data-tl-theme`, PhoenixStorybook toolbar mode, viewport and zoom status together. Keep `document.fonts.check()` out as sole proof. Do not infer zoom from DPR.

### `examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/wrapper.ex` (component, request-response / static render)

**Analog:** `ThreadlinePhoenixWeb.Storybook.Wrapper.threadline_preview/1` in this file (lines 7-19).

This is the existing boundary between PhoenixStorybook chrome and Threadline content. Keep the normal inline sandbox and inject the production stylesheet once within `.threadline-ui`:

```elixir
attr(:theme, :string, default: "dark", values: ~w(dark light system))
attr(:class, :any, default: nil)
attr(:rest, :global)
slot(:inner_block, required: true)

def threadline_preview(assigns) do
  ~H"""
  <div class="threadline-ui" data-tl-theme={@theme} data-threadline-storybook-preview="true">
    <Threadline.OperatorSurface.Style.css />
    <div class={["tl-storybook-preview", @class]} data-threadline-preview-container="true" {@rest}>
      <%= render_slot(@inner_block) %>
    </div>
  </div>
  """
end
```

Only change the wrapper if the matched evidence establishes a shared preview-boundary cause. Do not add a second Threadline stylesheet system, global PhoenixStorybook overrides, or iframe isolation.

### `lib/threadline/operator_surface/style/01_tokens.css` (config / stylesheet, transform)

**Analog:** The existing `.threadline-ui` role tokens in this file (lines 2-35); the font selectors are source-checked by `test/threadline/operator_surface/fonts_test.exs:71-142`.

```css
--tl-font-family: "Threadline Geist", "Inter", system-ui, -apple-system, BlinkMacSystemFont, "Segoe UI", sans-serif;
--tl-font-heading: "Threadline Familjen Grotesk", "Threadline Geist", "Inter", system-ui, -apple-system, BlinkMacSystemFont, "Segoe UI", sans-serif;
--tl-font-mono: "Threadline IBM Plex Mono", "JetBrains Mono", ui-monospace, SFMono-Regular, Menlo, Monaco, Consolas, "Liberation Mono", monospace;
--tl-font-size-body: 16px;
--tl-font-size-label: 12px;
--tl-font-size-dense: 13px;
--tl-font-size-heading: 28px;
```

Keep approved typography/theme roles here only if browser evidence plus the existing parity/font contracts identifies a shared token/cascade mismatch. Preserve dark and light roles, explicit operation words, and the existing fallback stacks.

### `lib/threadline/operator_surface/style/09_responsive.css` (config / stylesheet, transform)

**Analog:** Existing mobile-first table rules (lines 1-38) and desktop restoration rules (lines 452-463).

```css
.tl-table-wrap .tl-table--responsive {
  min-width: 0;
}

.tl-table--responsive td {
  display: grid;
  grid-template-columns: minmax(96px, 30%) minmax(0, 1fr);
  gap: var(--tl-space-2);
  padding: var(--tl-space-1) 0;
}
```

Use this owner only when the current served table/field/page shows a reproducible local layout issue at a recorded representative width. Check content text rectangles and clipping ancestors in the browser before changing a breakpoint or min-width rule.

### `lib/threadline/operator_surface/style/08_overlays_motion.css` (config / stylesheet, transform)

**Analog:** Existing scoped modal/drawer shell styles in this file (lines 155-194).

```css
.tl-modal-container,
.tl-drawer-container {
  position: fixed;
  inset: 0;
  z-index: var(--tl-z-subview);
}

.tl-modal {
  position: relative;
  width: min(var(--tl-modal-width, 560px), 100%);
  max-height: calc(100dvh - var(--tl-space-8));
  pointer-events: auto;
  overflow: auto;
  overflow-wrap: anywhere;
}
```

An open Modal story covering its own canvas is expected. Consider this owner only if matching source/route evidence shows a real shared overlay-style defect, not just an expected open state.

### Six reported story files (component stories, request-response / static render)

Each story owns its own static composition and fixture. Change only the story whose current served route reproduces a story-specific defect after the process/revision match. Shared style causes belong to the wrapper or production stylesheet above.

| File | Current owner pattern to preserve |
|------|------------------------------------|
| `examples/threadline_phoenix/storybook/data_display/data_table.story.exs` | Existing `.threadline_preview theme="system"`, representative fixed rows, production `UI.Data.data_table`, and state examples (lines 26-49, 75-123, 125-155). Keep explicit values, operation/status words, and state copy. |
| `examples/threadline_phoenix/storybook/forms/field.story.exs` | Existing `.threadline_preview theme="light"`, fixture-backed `UI.Form.field`, and adjacent field error example (lines 25-57). Keep errors adjacent to the field. |
| `examples/threadline_phoenix/storybook/foundations/index.story.exs` | Existing `.threadline_preview theme="dark"`, page header and typography/theme content within the wrapper (lines 21-60). It already nests explicit theme-lane examples. |
| `examples/threadline_phoenix/storybook/groups/operator_groups.story.exs` | Existing page preview and groups composed from an explicit fixture allowlist (lines 27-46); the destructive-modal card links to `/dev/storybook/overlays/modal` instead of rendering the modal (lines 101-109). Do not diagnose this page as blocked by that Modal without reconciling the served route/revision. |
| `examples/threadline_phoenix/storybook/operations/exports.story.exs` | Existing static production renderer composition uses `ExportStatusLive.Components.job_history` within the Threadline preview (lines 23-45). Preserve the explicit disclaimer that this does not prove a live download/job. |
| `examples/threadline_phoenix/storybook/overlays/modal.story.exs` | Existing isolated Modal story starts with `show: false`, exposes a trigger, and assigns an actual cancel/close path (lines 22-40, 44-54, 78-86). Keep the inert destructive action unwired. |

Example from the Modal owner (lines 22-40, 48-54):

```elixir
<.threadline_preview theme="dark">
  <.preview_section title="Destructive confirmation modal">
    <button type="button" phx-click={JS.push("psb-assign", value: %{show: true})}>
      Review prune confirmation
    </button>
  </.preview_section>
  <%= if @psb_variation_attrs[0][:show] do %>
    <.psb-variation/>
  <% end %>
</.threadline_preview>
```

### `examples/threadline_phoenix/test/threadline_phoenix_web/storybook_stories_test.exs` (test, source-contract transform)

**Analog:** Existing wrapper, overlay, data-display, and groups source contracts in this file (lines 112-124, 197-241).

```elixir
test "overlay stories cover the UI-SPEC minimum with inert focus-contract examples" do
  source = story_file!("overlays/modal.story.exs")

  for {component, markers} <- @overlay_contracts do
    assert rendered_or_source_backed?(source, component, markers)
  end

  assert source =~ "focus"
  assert source =~ "keyboard"
  assert source =~ "inert destructive"
end
```

If a story's authored structure or behavior contract changes, update its existing source contract in this test. Do not add a duplicate contract file or use source tests as proof of served browser behavior.

## Shared Patterns

### Keep source identity and browser-render claims separate

- `test/threadline/operator_surface/fonts_test.exs:31-56` verifies the four embedded WOFF2 faces against approved local bytes; lines 71-142 check font-role token mappings.
- `test/threadline/brandbook_token_parity_test.exs:37-41,66-142` checks approved color, operation and control roles across dark/light/system lanes.
- `examples/threadline_phoenix/e2e/tests/operator-accessibility.spec.ts:1483-1500` demonstrates browser-side `document.fonts.ready`, `document.fonts.load`, byte comparison, and computed family/size/weight checks.
- `examples/threadline_phoenix/e2e/support/operator-investigation-pair.ts:852-889` is a source-bound served-style/font identity precedent. Reuse only its focused identity-check shape.

These contracts answer different questions: source tests validate declarations/assets; the Storybook browser document must prove what it loaded and computed. A loaded Latin-subset face does not guarantee every glyph is present.

### Preserve brand and preview scope

Use `brand/BRAND.md`, `brand/brand.json`, `brand/tokens.json`, and `brand/assets/README.md` as approved identity sources. Apply Familjen Grotesk to headings, Geist to reading/table content, and IBM Plex Mono to identifiers/code through the existing production style owner. The `.threadline-ui` scope is Threadline content; PhoenixStorybook's sidebar, header, toolbar and color mode remain its own UI. Record its color mode separately from Threadline `data-tl-theme`.

### Preserve the dev/test and illustrative boundary

Keep PhoenixStorybook in the existing example dev/test boundary and static stories illustrative. Do not add authorization, live mutations, file downloads, remote fonts, a dependency, a broad screenshot matrix, a route surface, or a recurring CI lane for this phase. Route identity is a precondition for interpreting visual evidence; route configuration itself is outside the expected edits.

## No Analog Found

None. All conditional implementation candidates map to existing tracked owners; there is no new service, persistence model, route, runtime utility, or package implied by CONTEXT.md or RESEARCH.md.

## Metadata

**Analog search scope:** `.planning/phases/257-*`, `examples/threadline_phoenix/e2e/`, `examples/threadline_phoenix/lib/threadline_phoenix_web/storybook/`, `examples/threadline_phoenix/storybook/`, `examples/threadline_phoenix/test/threadline_phoenix_web/`, `lib/threadline/operator_surface/style/`, `test/threadline/`  
**Files scanned:** 12 conditional implementation/test owners plus the cited existing browser, route, token, font and source-contract analogs  
**Tracked-source check:** All analog paths named above were confirmed by `git ls-files -- <path>`; no runtime/install mirrors are referenced.  
**Pattern extraction date:** 2026-11-16
