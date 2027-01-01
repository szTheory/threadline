# Operator stylesheet golden file

`operator_surface.css` is the exact byte output of the style-owned part of `Threadline.OperatorSurface.Style.css/1`, rendered through `Phoenix.HTML.Safe.to_iodata/1` with the default configuration. It is everything after the embedded `<style>@font-face …</style>` block that `Threadline.OperatorSurface.Fonts` contributes, from `<style>` through the closing `</style>`, with no trailing newline. `test/threadline/operator_surface/style_byte_lock_test.exs` asserts that the live render equals the font-face prefix followed by this file, and pins both this file and the full render (fonts included) by sha256. Restructuring the stylesheet source must keep every pin green. Intentional visual changes may update the fixture and both pins through the procedure below; record the user-visible reason in the commit message.

Phase 242 updates the reconnect banner with distinct lost/reconnecting copy and wrapping behavior, so long status text remains readable at narrow widths.

Phase 243 separates the policy refresh action from the posture card and keeps Evidence footer links reachable at 320px.

Phase251 constrains Coverage verdict tracks and wraps long selected-schema headings, preventing narrow-page overflow. Shared history headers preserve a readable one-line Close action while their identity content can shrink. Tokens, full values and focus behavior remain unchanged.

Phase251 independent review also aligns the actual Home lead with the approved dense Admin28px/1.2 heading tokens. This deliberately supersedes the historical Phase23932px lead exception below; the shared font tokens and all other primary-action styles are unchanged.

Phase253 carries the independently reviewed Familjen page headlines, intrinsic 812px host control layout, compact Transaction detail, neutral copy feedback, and Retention spacing/reference/Outcome allocation into the golden. This fixture migration changes no production CSS; the prior byte lock had not followed those approved visual changes.

Phase253 also applies the existing mobile alert wrapping rules at every viewport width. Long unknown-table identifiers now wrap inside the warning at desktop widths while retaining the full message; no clipping or ellipsis hides the evidence. The golden and both pins change with that production CSS correction.

Links inside compact tables now use the table text size instead of the body size, so an action link such as "View" matches its row. This adds one rule and changes no other.

Retention tables share one fixed column grid so stacked tables (Recent cleanups, Cleanup evidence) line up. This adds the fixed layout and three column widths to `tl-table--retention`.

Placeholders inside a retention section no longer carry the base empty-state margin or heading-size centered title. They align to the section edge, use table-scale type and the same hairline as the tables. The change is scoped to `tl-retention-section`; the shared empty-state rules are unchanged.

The retention tables now fix only their first two column widths (22% and 15%), because the run table gained "Deleted before" and "Started by" columns and the other columns share the rest. The run table adds `tl-table--retention-runs` to fix columns three to five and leave the cleanup ID the remaining width. Recorded/Started and Outcome/Status still line up across the two tables.


Empty placeholders inside a retention section use the standard empty state (centered, dashed border, icon). Only the outer margin is removed so the box lines up with the table above it.

The retention tables lower the shared table minimum width from 720px to 40rem, so the Cleanups table fits the content area of a 1280px window instead of scrolling sideways.

`tl-retention-disabled` is the hero empty state shown when automatic cleanup is off or not running: no base margin, larger vertical padding. The shared empty-state rules are unchanged.

Evidence gives each saved result its own raised surface with a header action and a Recorded / Recorded by / Reference fact list. The page and navigation use Results language, the proven verdict chip is gone, the per-result history link and its CSS are gone, and the old claim/provenance note block was removed because it read as an unexplained caveat dump. Empty states now opt into the shared flush modifier instead of per-screen margin overrides. A missing saved result and an unavailable capability share one page-level state (icon, title, body, optional command block) instead of an empty-state card; the not-found page keeps only the breadcrumb.

Popovers and dropdown menus now grow from their top-left anchor (`transform-origin: top left`) instead of the default center, so the reveal reads as attached to its trigger.

Results and Redaction put their own content directly on the page: the saved result and the policy posture and status sections drop the card surface and the row rules, and the Redaction host-schema control loses its Apply and Refresh buttons (a single schema renders as text, several apply on selection). Spacing separates the facts, and `tl-section--plain` carries the plain-section treatment.

The header coverage chip is now a flex row holding the schema name and the result as separate elements, so only a long schema name truncates and the result stays readable on a phone. The desktop width cap moves from the whole chip to the schema name, and the separate "stale" text rule is gone.

The page header meta line now wraps long identifiers, so a 63-byte schema name no longer makes the Coverage page scroll sideways on a phone. This adds one `overflow-wrap` declaration and changes no other.

Coverage rows that need a fix now carry the same danger stripe as rows that are not covered. This adds one selector to the existing rule.

Below 360px the header tightens its side padding and narrows the brand lockup to 104px, so a result such as `public: Not ready (8 tables)` stays on the brand row. Without this the header wrapped at 320px and pushed the first Timeline row almost off screen.

The Coverage table has three columns, and each row shows the cause of its state with the text to run. SQL and commands wrap inside a labelled block that takes the row's full width on a phone, and the separate Copy button rule is gone because the text itself copies. A warned table shows two chips that wrap together in the status cell.

Wider platform fonts (Linux) still wrapped it, so below 360px the status now takes only the space beside the brand, leaving the schema name to truncate, and the chip side padding drops to 4px. A header with a scope label keeps its old wrapping.

A saved result on Results is titled by its reference in the new 24px subtitle size instead of the 28px page title size, so a long identifier no longer competes with the page heading. This adds one token and changes one declaration.

A table name on Redaction now wraps, so a 61-character name no longer makes the page scroll sideways on a phone. This adds one `overflow-wrap` declaration and changes no other.

A record title now wraps, so a long table name in the row history title no longer makes that page scroll sideways on a phone. This adds one `overflow-wrap` declaration and changes no other.

## Updating

Only an intentional change to the rendered CSS may update this file. Phase 239 changed decorative Home card kickers from accent styling to neutral tokens, as required by the approved UI contract. That historical responsive follow-up retained the 32px Home lead on mobile, wrapped long active-filter values in a compact rectangular treatment, and kept Timeline fact cards at two columns on tablet before restoring three columns on wide desktop. The current Phase251 heading change supersedes that historical 32px exception. Phase 240 keeps row-history and investigation evidence immediate and puts clipboard status in normal flow so success and recovery messages do not cover values or controls.

1. Regenerate the golden file from the repository root:

   ```sh
   MIX_ENV=test mix run --no-start -e 'full = Threadline.OperatorSurface.Style.css(%{__changed__: nil}) |> Phoenix.HTML.Safe.to_iodata() |> IO.iodata_to_binary(); prefix = "<style>" <> Threadline.OperatorSurface.Fonts.face_css() <> "</style>"; true = String.starts_with?(full, prefix); File.write!("test/fixtures/style/operator_surface.css", binary_part(full, byte_size(prefix), byte_size(full) - byte_size(prefix)))'
   ```

2. Compute both hashes and paste them into `@golden_sha256` and `@rendered_sha256` in the lock test:

   ```sh
   shasum -a 256 test/fixtures/style/operator_surface.css
   MIX_ENV=test mix run --no-start -e 'Threadline.OperatorSurface.Style.css(%{__changed__: nil}) |> Phoenix.HTML.Safe.to_iodata() |> IO.iodata_to_binary() |> then(&:crypto.hash(:sha256, &1)) |> Base.encode16(case: :lower) |> IO.puts()'
   ```

3. Run `mix test test/threadline/operator_surface/style_byte_lock_test.exs`.
4. Commit the golden file and both pins together, with a message that says why the rendered CSS changed.
