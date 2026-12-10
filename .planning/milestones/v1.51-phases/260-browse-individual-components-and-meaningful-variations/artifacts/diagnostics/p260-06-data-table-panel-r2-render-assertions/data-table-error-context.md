# Instructions

- Following Playwright test failed.
- Explain why, be concise, respect Playwright best practices.
- Provide a snippet of code with the fix, if possible.

# Test info

- Name: operator-storybook.spec.ts >> operator Storybook maintainer lane >> Phase260 focused component Data Table (components/data/data_table)
- Location: tests/operator-storybook.spec.ts:4085:3

# Error details

```
Error: expect(locator).toBeVisible() failed

Locator:  locator('.psb-variation-anchor-link').first().locator('xpath=ancestor::*[contains(concat(\' \', normalize-space(@class), \' \'), \' psb-variation-block \')][1]').locator('#data-table-story-single-zero')
Expected: visible
Received: hidden
Timeout:  15000ms

Call log:
  - Expect "toBeVisible" with timeout 15000ms
  - waiting for locator('.psb-variation-anchor-link').first().locator('xpath=ancestor::*[contains(concat(\' \', normalize-space(@class), \' \'), \' psb-variation-block \')][1]').locator('#data-table-story-single-zero')
    33 × locator resolved to <table id="data-table-story-single-zero" class="tl-table tl-table--responsive " aria-label="Audit Change records: zero" data-phx-id="m188-phx-GOkhMJXcIcPzCQHC">…</table>
       - unexpected value "hidden"

```

```yaml
- banner:
  - link " Live Storybook":
    - /url: /dev/storybook
  - button ""
  - button ""
  - navigation:  Components  Data  Data Table
- heading "Data Table" [level=2]
- combobox:
  - option "Stories" [selected]
  - option "Playground"
  - option "Source"
- paragraph: Data Table component variations
- text:  Read less
- paragraph:
  - text: These variations render the production
  - code: UI.Data.data_table/1
  - text: with empty, one-row, many-row, long-value, and mixed-severity data. The production table uses each column label for both its header and responsive cell label.
- paragraph:
  - text: "Fixture provenance: the three deterministic Audit Change rows from the former Data Display example,"
  - code: Fixtures.sample("long_id")
  - text: ","
  - code: Fixtures.sample("non_ascii")
  - text: ","
  - code: Fixtures.sample("null_fields")
  - text: ", and"
  - code: Fixtures.sample("timezone_boundary")
  - text: .
- paragraph: These static rows do not query host data or establish mounted permissions.
- link "Empty Audit Change table with its headers and no fabricated rows.":
  - /url: "#zero"
- paragraph: Uses an empty row list; zero is a real table state, not an empty-state component.
- 'table "Audit Change records: zero"':
  - rowgroup
- text: "<.threadline_preview theme=\"dark\"> <.data_table rows={[]} aria-label=\"Audit Change records: zero\" row_id={#Function<0.13490548/1 in ThreadlinePhoenixWeb.Storybook.Components.Data.DataTableStory.table_attributes/2>} row_status={#Function<1.13490548/1 in ThreadlinePhoenixWeb.Storybook.Components.Data.DataTableStory.table_attributes/2>} tbody_id=\"data-table-story-single-zero-body\" > <:col :let={row} label=\"Audit Change\"><%= row.id %></:col> <:col :let={row} label=\"Subject\"><%= row.subject %></:col> <:col :let={row} label=\"Audit Action\"><%= row.action %></:col> <:col :let={row} label=\"Actor\"><%= row.actor %></:col> <:col :let={row} label=\"Severity\"><%= row.severity %></:col> <:col :let={row} label=\"Previous value\"><%= row.previous || \"null\" %></:col> <:col :let={row} label=\"Current value\"><%= row.current %></:col> <:col :let={row} label=\"Captured at\"><%= row.captured_at %></:col> </.data_table> </.threadline_preview>"
- link "One existing system-actor Audit Change row.":
  - /url: "#one"
- paragraph: Shows row identity, severity, null value, and the existing UTC capture time.
- 'table "Audit Change records: one"':
  - rowgroup:
    - row "Audit Change chg_00000000-0000-4000-8000-182182182182/correlation/threadline-threadline-threadline-threadline-threadline-threadline-threadline-threadline- Subject ticket:4521 Audit Action ticket.reopened Actor Actor Zoe Nunez compared subject 東京-42 and reason Revision reçue à 09:45. Severity warning Previous value null Current value open Captured at 2026-06-27T01:12:00Z":
      - cell "Audit Change chg_00000000-0000-4000-8000-182182182182/correlation/threadline-threadline-threadline-threadline-threadline-threadline-threadline-threadline-"
      - cell "Subject ticket:4521"
      - cell "Audit Action ticket.reopened"
      - cell "Actor Actor Zoe Nunez compared subject 東京-42 and reason Revision reçue à 09:45."
      - cell "Severity warning"
      - cell "Previous value null"
      - cell "Current value open"
      - cell "Captured at 2026-06-27T01:12:00Z"
- text: "<.threadline_preview theme=\"dark\"> <.data_table rows={[%{id: \"chg_00000000-0000-4000-8000-182182182182/correlation/threadline-threadline-threadline-threadline-threadline-threadline-threadline-threadline-\", key: \"row-1\", action: \"ticket.reopened\", severity: \"warning\", current: \"open\", subject: \"ticket:4521\", captured_at: \"2026-06-27T01:12:00Z\", actor: \"Actor Zoe Nunez compared subject 東京-42 and reason Revision reçue à 09:45.\", previous: nil}]} aria-label=\"Audit Change records: one\" row_id={#Function<0.13490548/1 in ThreadlinePhoenixWeb.Storybook.Components.Data.DataTableStory.table_attributes/2>} row_status={#Function<1.13490548/1 in ThreadlinePhoenixWeb.Storybook.Components.Data.DataTableStory.table_attributes/2>} tbody_id=\"data-table-story-single-one-body\" > <:col :let={row} label=\"Audit Change\"><%= row.id %></:col> <:col :let={row} label=\"Subject\"><%= row.subject %></:col> <:col :let={row} label=\"Audit Action\"><%= row.action %></:col> <:col :let={row} label=\"Actor\"><%= row.actor %></:col> <:col :let={row} label=\"Severity\"><%= row.severity %></:col> <:col :let={row} label=\"Previous value\"><%= row.previous || \"null\" %></:col> <:col :let={row} label=\"Current value\"><%= row.current %></:col> <:col :let={row} label=\"Captured at\"><%= row.captured_at %></:col> </.data_table> </.threadline_preview>"
- link "All three deterministic Audit Change rows together.":
  - /url: "#many"
- paragraph: Keeps the existing ticket, reply, and export rows with their original values.
- 'table "Audit Change records: many"':
  - rowgroup:
    - row "Audit Change chg_00000000-0000-4000-8000-182182182182/correlation/threadline-threadline-threadline-threadline-threadline-threadline-threadline-threadline- Subject ticket:4521 Audit Action ticket.reopened Actor Actor Zoe Nunez compared subject 東京-42 and reason Revision reçue à 09:45. Severity warning Previous value null Current value open Captured at 2026-06-27T01:12:00Z":
      - cell "Audit Change chg_00000000-0000-4000-8000-182182182182/correlation/threadline-threadline-threadline-threadline-threadline-threadline-threadline-threadline-"
      - cell "Subject ticket:4521"
      - cell "Audit Action ticket.reopened"
      - cell "Actor Actor Zoe Nunez compared subject 東京-42 and reason Revision reçue à 09:45."
      - cell "Severity warning"
      - cell "Previous value null"
      - cell "Current value open"
      - cell "Captured at 2026-06-27T01:12:00Z"
    - row "Audit Change chg_00000000-0000-4000-8000-182-data-display-2 Subject ticket_reply:991 Audit Action reply.redacted Actor system:policy Severity danger Previous value visible Current value null Captured at 2026-06-26 21:12 America/New_York":
      - cell "Audit Change chg_00000000-0000-4000-8000-182-data-display-2"
      - cell "Subject ticket_reply:991"
      - cell "Audit Action reply.redacted"
      - cell "Actor system:policy"
      - cell "Severity danger"
      - cell "Previous value visible"
      - cell "Current value null"
      - cell "Captured at 2026-06-26 21:12 America/New_York"
    - row "Audit Change chg_00000000-0000-4000-8000-182-data-display-3 Subject audit_export:ndjson Audit Action export.downloaded Actor support.operator@example.invalid Severity success Previous value queued Current value downloaded Captured at 2026-06-27T01:18:30Z":
      - cell "Audit Change chg_00000000-0000-4000-8000-182-data-display-3"
      - cell "Subject audit_export:ndjson"
      - cell "Audit Action export.downloaded"
      - cell "Actor support.operator@example.invalid"
      - cell "Severity success"
      - cell "Previous value queued"
      - cell "Current value downloaded"
      - cell "Captured at 2026-06-27T01:18:30Z"
- text: "<.threadline_preview theme=\"dark\"> <.data_table rows={[%{id: \"chg_00000000-0000-4000-8000-182182182182/correlation/threadline-threadline-threadline-threadline-threadline-threadline-threadline-threadline-\", key: \"row-1\", action: \"ticket.reopened\", severity: \"warning\", current: \"open\", subject: \"ticket:4521\", captured_at: \"2026-06-27T01:12:00Z\", actor: \"Actor Zoe Nunez compared subject 東京-42 and reason Revision reçue à 09:45.\", previous: nil}, %{id: \"chg_00000000-0000-4000-8000-182-data-display-2\", key: \"row-2\", action: \"reply.redacted\", severity: \"danger\", current: \"null\", subject: \"ticket_reply:991\", captured_at: \"2026-06-26 21:12 America/New_York\", actor: \"system:policy\", previous: \"visible\"}, %{id: \"chg_00000000-0000-4000-8000-182-data-display-3\", key: \"row-3\", action: \"export.downloaded\", severity: \"success\", current: \"downloaded\", subject: \"audit_export:ndjson\", captured_at: \"2026-06-27T01:18:30Z\", actor: \"support.operator@example.invalid\", previous: \"queued\"}]} aria-label=\"Audit Change records: many\" row_id={#Function<0.13490548/1 in ThreadlinePhoenixWeb.Storybook.Components.Data.DataTableStory.table_attributes/2>} row_status={#Function<1.13490548/1 in ThreadlinePhoenixWeb.Storybook.Components.Data.DataTableStory.table_attributes/2>} tbody_id=\"data-table-story-single-many-body\" > <:col :let={row} label=\"Audit Change\"><%= row.id %></:col> <:col :let={row} label=\"Subject\"><%= row.subject %></:col> <:col :let={row} label=\"Audit Action\"><%= row.action %></:col> <:col :let={row} label=\"Actor\"><%= row.actor %></:col> <:col :let={row} label=\"Severity\"><%= row.severity %></:col> <:col :let={row} label=\"Previous value\"><%= row.previous || \"null\" %></:col> <:col :let={row} label=\"Current value\"><%= row.current %></:col> <:col :let={row} label=\"Captured at\"><%= row.captured_at %></:col> </.data_table> </.threadline_preview>"
- link "The existing long identifier and non-ASCII actor in a single row.":
  - /url: "#long-values"
- paragraph: Uses the first existing row without shortening its identifier or actor value.
- 'table "Audit Change records: long values"':
  - rowgroup:
    - row "Audit Change chg_00000000-0000-4000-8000-182182182182/correlation/threadline-threadline-threadline-threadline-threadline-threadline-threadline-threadline- Subject ticket:4521 Audit Action ticket.reopened Actor Actor Zoe Nunez compared subject 東京-42 and reason Revision reçue à 09:45. Severity warning Previous value null Current value open Captured at 2026-06-27T01:12:00Z":
      - cell "Audit Change chg_00000000-0000-4000-8000-182182182182/correlation/threadline-threadline-threadline-threadline-threadline-threadline-threadline-threadline-"
      - cell "Subject ticket:4521"
      - cell "Audit Action ticket.reopened"
      - cell "Actor Actor Zoe Nunez compared subject 東京-42 and reason Revision reçue à 09:45."
      - cell "Severity warning"
      - cell "Previous value null"
      - cell "Current value open"
      - cell "Captured at 2026-06-27T01:12:00Z"
- text: "<.threadline_preview theme=\"dark\"> <.data_table rows={[%{id: \"chg_00000000-0000-4000-8000-182182182182/correlation/threadline-threadline-threadline-threadline-threadline-threadline-threadline-threadline-\", key: \"row-1\", action: \"ticket.reopened\", severity: \"warning\", current: \"open\", subject: \"ticket:4521\", captured_at: \"2026-06-27T01:12:00Z\", actor: \"Actor Zoe Nunez compared subject 東京-42 and reason Revision reçue à 09:45.\", previous: nil}]} aria-label=\"Audit Change records: long values\" row_id={#Function<0.13490548/1 in ThreadlinePhoenixWeb.Storybook.Components.Data.DataTableStory.table_attributes/2>} row_status={#Function<1.13490548/1 in ThreadlinePhoenixWeb.Storybook.Components.Data.DataTableStory.table_attributes/2>} tbody_id=\"data-table-story-single-long-values-body\" > <:col :let={row} label=\"Audit Change\"><%= row.id %></:col> <:col :let={row} label=\"Subject\"><%= row.subject %></:col> <:col :let={row} label=\"Audit Action\"><%= row.action %></:col> <:col :let={row} label=\"Actor\"><%= row.actor %></:col> <:col :let={row} label=\"Severity\"><%= row.severity %></:col> <:col :let={row} label=\"Previous value\"><%= row.previous || \"null\" %></:col> <:col :let={row} label=\"Current value\"><%= row.current %></:col> <:col :let={row} label=\"Captured at\"><%= row.captured_at %></:col> </.data_table> </.threadline_preview>"
- link "Warning, danger, and success rows retain their production status stripes.":
  - /url: "#mixed-severity"
- paragraph:
  - text: The existing rows supply warning, danger, and success
  - code: data-status
  - text: values.
- 'table "Audit Change records: mixed severity"':
  - rowgroup:
    - row "Audit Change chg_00000000-0000-4000-8000-182182182182/correlation/threadline-threadline-threadline-threadline-threadline-threadline-threadline-threadline- Subject ticket:4521 Audit Action ticket.reopened Actor Actor Zoe Nunez compared subject 東京-42 and reason Revision reçue à 09:45. Severity warning Previous value null Current value open Captured at 2026-06-27T01:12:00Z":
      - cell "Audit Change chg_00000000-0000-4000-8000-182182182182/correlation/threadline-threadline-threadline-threadline-threadline-threadline-threadline-threadline-"
      - cell "Subject ticket:4521"
      - cell "Audit Action ticket.reopened"
      - cell "Actor Actor Zoe Nunez compared subject 東京-42 and reason Revision reçue à 09:45."
      - cell "Severity warning"
      - cell "Previous value null"
      - cell "Current value open"
      - cell "Captured at 2026-06-27T01:12:00Z"
    - row "Audit Change chg_00000000-0000-4000-8000-182-data-display-2 Subject ticket_reply:991 Audit Action reply.redacted Actor system:policy Severity danger Previous value visible Current value null Captured at 2026-06-26 21:12 America/New_York":
      - cell "Audit Change chg_00000000-0000-4000-8000-182-data-display-2"
      - cell "Subject ticket_reply:991"
      - cell "Audit Action reply.redacted"
      - cell "Actor system:policy"
      - cell "Severity danger"
      - cell "Previous value visible"
      - cell "Current value null"
      - cell "Captured at 2026-06-26 21:12 America/New_York"
    - row "Audit Change chg_00000000-0000-4000-8000-182-data-display-3 Subject audit_export:ndjson Audit Action export.downloaded Actor support.operator@example.invalid Severity success Previous value queued Current value downloaded Captured at 2026-06-27T01:18:30Z":
      - cell "Audit Change chg_00000000-0000-4000-8000-182-data-display-3"
      - cell "Subject audit_export:ndjson"
      - cell "Audit Action export.downloaded"
      - cell "Actor support.operator@example.invalid"
      - cell "Severity success"
      - cell "Previous value queued"
      - cell "Current value downloaded"
      - cell "Captured at 2026-06-27T01:18:30Z"
- text: "<.threadline_preview theme=\"dark\"> <.data_table rows={[%{id: \"chg_00000000-0000-4000-8000-182182182182/correlation/threadline-threadline-threadline-threadline-threadline-threadline-threadline-threadline-\", key: \"row-1\", action: \"ticket.reopened\", severity: \"warning\", current: \"open\", subject: \"ticket:4521\", captured_at: \"2026-06-27T01:12:00Z\", actor: \"Actor Zoe Nunez compared subject 東京-42 and reason Revision reçue à 09:45.\", previous: nil}, %{id: \"chg_00000000-0000-4000-8000-182-data-display-2\", key: \"row-2\", action: \"reply.redacted\", severity: \"danger\", current: \"null\", subject: \"ticket_reply:991\", captured_at: \"2026-06-26 21:12 America/New_York\", actor: \"system:policy\", previous: \"visible\"}, %{id: \"chg_00000000-0000-4000-8000-182-data-display-3\", key: \"row-3\", action: \"export.downloaded\", severity: \"success\", current: \"downloaded\", subject: \"audit_export:ndjson\", captured_at: \"2026-06-27T01:18:30Z\", actor: \"support.operator@example.invalid\", previous: \"queued\"}]} aria-label=\"Audit Change records: mixed severity\" row_id={#Function<0.13490548/1 in ThreadlinePhoenixWeb.Storybook.Components.Data.DataTableStory.table_attributes/2>} row_status={#Function<1.13490548/1 in ThreadlinePhoenixWeb.Storybook.Components.Data.DataTableStory.table_attributes/2>} tbody_id=\"data-table-story-single-mixed-severity-body\" > <:col :let={row} label=\"Audit Change\"><%= row.id %></:col> <:col :let={row} label=\"Subject\"><%= row.subject %></:col> <:col :let={row} label=\"Audit Action\"><%= row.action %></:col> <:col :let={row} label=\"Actor\"><%= row.actor %></:col> <:col :let={row} label=\"Severity\"><%= row.severity %></:col> <:col :let={row} label=\"Previous value\"><%= row.previous || \"null\" %></:col> <:col :let={row} label=\"Current value\"><%= row.current %></:col> <:col :let={row} label=\"Captured at\"><%= row.captured_at %></:col> </.data_table> </.threadline_preview>"
```

# Test source

```ts
  1659 |   expect.soft(assets.fonts.allBytesMatch, "served fonts must match their approved WOFF2 bytes").toBe(true);
  1660 |   for (const face of assets.fonts.faces) {
  1661 |     expect.soft(face.style).toBe("normal");
  1662 |     expect.soft(face.display).toBe("swap");
  1663 |     expect.soft(face.formatWoff2).toBe(true);
  1664 |   }
  1665 | }
  1666 | 
  1667 | async function inspectPhase260VariationDocumentation(page: Page, story: (typeof phase260FocusedStories)[number]) {
  1668 |   const readMore = page.locator("#psb-read-more");
  1669 |   if (await readMore.isVisible()) await readMore.click();
  1670 | 
  1671 |   const purpose = page.getByText(story.purpose, { exact: true });
  1672 |   const docBody = page.locator("#psb-doc-next .psb-doc").first();
  1673 |   const anchors = page.locator(".psb-variation-anchor-link");
  1674 |   const outsideThreadlineTheme = (locator: Locator) =>
  1675 |     locator.evaluate((element) => element.closest(".threadline-ui") === null);
  1676 | 
  1677 |   await expect(purpose).toBeVisible();
  1678 |   await expect(docBody).toContainText(story.fixture);
  1679 |   await expect(docBody).toContainText(story.limitation);
  1680 |   await expect(anchors).toHaveCount(story.variations.length);
  1681 |   expect(await outsideThreadlineTheme(purpose), "component purpose stays in PhoenixStorybook documentation").toBe(true);
  1682 |   expect(await outsideThreadlineTheme(docBody), "component provenance and limits stay outside .threadline-ui").toBe(true);
  1683 | 
  1684 |   const variationAnchors = [];
  1685 |   for (const [index, variation] of story.variations.entries()) {
  1686 |     const anchor = anchors.nth(index);
  1687 |     const description = (await anchor.innerText()).trim();
  1688 |     const href = await anchor.getAttribute("href");
  1689 |     expect(description, `variation ${variation.id} has a native description`).not.toBe("");
  1690 |     expect(href, `variation ${variation.id} has a native deep link`).toMatch(/^#/);
  1691 |     const targetId = decodeURIComponent(new URL(href ?? "", page.url()).hash.slice(1));
  1692 |     const matchingTargets = await page.locator("[id]").evaluateAll(
  1693 |       (elements, id) => elements.filter((element) => element.id === id).length,
  1694 |       targetId,
  1695 |     );
  1696 |     expect(matchingTargets, `variation ${variation.id} anchor resolves to a rendered target`).toBe(1);
  1697 | 
  1698 |     const block = anchor.locator(
  1699 |       "xpath=ancestor::*[contains(concat(' ', normalize-space(@class), ' '), ' psb-variation-block ')][1]",
  1700 |     );
  1701 |     await expect(block, `variation ${variation.id} is a separate native block`).toHaveCount(1);
  1702 |     const note = block.locator(".psb-doc");
  1703 |     await expect(note, `variation ${variation.id} has a native note`).toBeVisible();
  1704 |     expect((await note.innerText()).trim()).not.toBe("");
  1705 |     expect(await outsideThreadlineTheme(anchor), `variation ${variation.id} description stays in Storybook chrome`).toBe(true);
  1706 |     expect(await outsideThreadlineTheme(note), `variation ${variation.id} note stays outside .threadline-ui`).toBe(true);
  1707 |     variationAnchors.push({ id: variation.id, description, href, targetId, note: (await note.innerText()).trim() });
  1708 |   }
  1709 | 
  1710 |   return {
  1711 |     purpose: await purpose.innerText(),
  1712 |     fixtureProvenance: story.fixture,
  1713 |     operationalLimit: story.limitation,
  1714 |     nativeDocumentationOutsideProductPreview: true,
  1715 |     variations: variationAnchors,
  1716 |   };
  1717 | }
  1718 | 
  1719 | async function inspectPhase260Viewport(page: Page, story: (typeof phase260FocusedStories)[number], width: number) {
  1720 |   await page.setViewportSize({ width, height: 900 });
  1721 | 
  1722 |   const componentProofs = [];
  1723 |   for (const [variationIndex, variation] of story.variations.entries()) {
  1724 |     const anchor = page.locator(".psb-variation-anchor-link").nth(variationIndex);
  1725 |     const variationBlock = anchor.locator(
  1726 |       "xpath=ancestor::*[contains(concat(' ', normalize-space(@class), ' '), ' psb-variation-block ')][1]",
  1727 |     );
  1728 | 
  1729 |     if ("absent" in variation && variation.absent) {
  1730 |       await expect(variationBlock.locator(".threadline-ui")).toHaveCount(1);
  1731 |       await expect(variationBlock.locator(".tl-pager"), `${variation.id} keeps the production zero-count omission`).toHaveCount(0);
  1732 |       componentProofs.push({
  1733 |         variationId: variation.id,
  1734 |         componentId: null,
  1735 |         role: null,
  1736 |         accessibleName: null,
  1737 |         renderedText: "",
  1738 |         state: variation.state,
  1739 |         fixture: variation.fixture,
  1740 |         disabled: false,
  1741 |         href: null,
  1742 |         elementTag: null,
  1743 |         modifierClass: null,
  1744 |       });
  1745 |       continue;
  1746 |     }
  1747 | 
  1748 |     const component = variationBlock.locator(`#${variation.componentId}`);
  1749 |     let semantic = component;
  1750 |     if (
  1751 |       variation.role === "button" ||
  1752 |       variation.role === "link" ||
  1753 |       (variation.role === "img" && variation.name !== "")
  1754 |     ) {
  1755 |       semantic = page.getByRole(variation.role, { name: variation.name, exact: true });
  1756 |     }
  1757 |     await expect(component, `${variation.id} has one component instance`).toHaveCount(1);
  1758 |     await expect(semantic, `${variation.id} keeps its accessible name`).toHaveCount(1);
> 1759 |     await expect(semantic).toBeVisible();
       |                            ^ Error: expect(locator).toBeVisible() failed
  1760 |     await expect(component).toHaveAttribute("id", variation.componentId);
  1761 |     if ("textParts" in variation) {
  1762 |       const children = component.locator(":scope > *");
  1763 |       await expect(children).toHaveCount(variation.textParts.length);
  1764 |       for (const [index, text] of variation.textParts.entries()) {
  1765 |         await expect(children.nth(index)).toHaveText(text);
  1766 |       }
  1767 |     } else if ("text" in variation) {
  1768 |       await expect(component).toHaveText(variation.text);
  1769 |     }
  1770 |     if ("textIncludes" in variation) {
  1771 |       for (const text of variation.textIncludes) await expect(component).toContainText(text);
  1772 |     }
  1773 |     if ("codeText" in variation) await expect(component.locator("code")).toHaveText(variation.codeText);
  1774 |     if ("referenceValue" in variation) {
  1775 |       const reference = component.locator(".tl-secondary-ref");
  1776 |       await expect(reference).toHaveAttribute("title", variation.referenceValue);
  1777 |       await expect(reference).toHaveAttribute("data-tl-copy", variation.referenceValue);
  1778 |     }
  1779 |     if ("copyLabel" in variation) {
  1780 |       await expect(component.getByRole("button", { name: variation.copyLabel, exact: true })).toBeVisible();
  1781 |     }
  1782 |     if ("fullValue" in variation) {
  1783 |       const variationBlock = page.locator(".psb-variation-block").filter({ has: component }).first();
  1784 |       await expect(variationBlock.locator(".tl-full-value summary")).toHaveText(
  1785 |         "Show full long audit change reference",
  1786 |       );
  1787 |       await expect(variationBlock.locator(".tl-full-value code")).toHaveText(variation.fullValue);
  1788 |     }
  1789 |     if ("elementTag" in variation) {
  1790 |       expect(await component.evaluate((element) => element.tagName.toLowerCase())).toBe(variation.elementTag.toLowerCase());
  1791 |     }
  1792 |     if ("labelTarget" in variation) {
  1793 |       await expect(component).toHaveAttribute("for", variation.labelTarget);
  1794 |       const target = variationBlock.locator(`#${variation.labelTarget}`);
  1795 |       await expect(target).toHaveCount(1);
  1796 |       await expect(target).toHaveAttribute("type", "text");
  1797 |     }
  1798 |     if ("describedControl" in variation) {
  1799 |       await expect(component).toHaveAttribute("id", variation.componentId);
  1800 |       const control = variationBlock.locator(`#${variation.describedControl}`);
  1801 |       await expect(control).toHaveCount(1);
  1802 |       await expect(control).toHaveAttribute("aria-describedby", variation.componentId);
  1803 |     }
  1804 |     if ("formControl" in variation) {
  1805 |       const control = variationBlock.getByRole(variation.formControl.role, {
  1806 |         name: variation.formControl.label,
  1807 |         exact: true,
  1808 |       });
  1809 |       if ("type" in variation.formControl) {
  1810 |         await expect(control).toHaveAttribute("type", variation.formControl.type);
  1811 |       }
  1812 |       await expect(control).toHaveValue(variation.formControl.value);
  1813 |       if ("checked" in variation.formControl) {
  1814 |         if (variation.formControl.checked) await expect(control).toBeChecked();
  1815 |         else await expect(control).not.toBeChecked();
  1816 |       }
  1817 |       if ("disabled" in variation.formControl) {
  1818 |         if (variation.formControl.disabled) await expect(control).toBeDisabled();
  1819 |         else await expect(control).toBeEnabled();
  1820 |       }
  1821 |       if ("describedBy" in variation.formControl) {
  1822 |         if (variation.formControl.describedBy === null) {
  1823 |           await expect(control).not.toHaveAttribute("aria-describedby");
  1824 |         } else {
  1825 |           await expect(control).toHaveAttribute("aria-describedby", variation.formControl.describedBy);
  1826 |         }
  1827 |       }
  1828 |       if ("helpText" in variation.formControl) {
  1829 |         await expect(variationBlock.locator(`#${variation.componentId}-help`)).toHaveText(
  1830 |           variation.formControl.helpText,
  1831 |         );
  1832 |       }
  1833 |       if ("errorText" in variation.formControl) {
  1834 |         await expect(variationBlock.locator(`#${variation.componentId}-error`)).toHaveText(
  1835 |           variation.formControl.errorText,
  1836 |         );
  1837 |       }
  1838 |     }
  1839 |     if ("ariaChecked" in variation) {
  1840 |       await expect(component).toHaveAttribute("aria-checked", String(variation.ariaChecked));
  1841 |     }
  1842 |     if ("comboboxOptions" in variation) {
  1843 |       await expect(component).toHaveAttribute("aria-expanded", "false");
  1844 |       await expect(component).toHaveAttribute("aria-haspopup", "listbox");
  1845 |       await expect(component).toHaveAttribute("aria-controls", variation.comboboxOptions.listboxId);
  1846 |       await expect(component).toHaveAttribute("aria-autocomplete", "list");
  1847 |       const listbox = variationBlock.locator(`#${variation.comboboxOptions.listboxId}`);
  1848 |       await expect(listbox).toHaveAttribute("role", "listbox");
  1849 |       await expect(listbox).toHaveAttribute("aria-label", variation.comboboxOptions.name);
  1850 |       await expect(listbox).toBeHidden();
  1851 |       const options = listbox.locator('[role="option"]');
  1852 |       await expect(options).toHaveCount(variation.comboboxOptions.options.length);
  1853 |       for (const [index, option] of variation.comboboxOptions.options.entries()) {
  1854 |         await expect(options.nth(index)).toHaveText(option.label);
  1855 |         await expect(options.nth(index)).toHaveAttribute("data-value", option.value);
  1856 |       }
  1857 |     }
  1858 |     if ("dataTable" in variation) {
  1859 |       await expect(component).toHaveAttribute("aria-label", variation.name);
```