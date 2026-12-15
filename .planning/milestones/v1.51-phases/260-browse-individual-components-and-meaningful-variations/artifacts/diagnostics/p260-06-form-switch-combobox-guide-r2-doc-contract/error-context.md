# Instructions

- Following Playwright test failed.
- Explain why, be concise, respect Playwright best practices.
- Provide a snippet of code with the fix, if possible.

# Test info

- Name: operator-storybook.spec.ts >> operator Storybook maintainer lane >> Phase260 focused component Combobox (components/forms/combobox)
- Location: tests/operator-storybook.spec.ts:3943:3

# Error details

```
Error: expect(locator).toContainText(expected) failed

Locator: locator('#psb-doc-next .psb-doc').first()
Timeout: 15000ms
- Expected substring  - 1
+ Received string     + 9

- The static listbox stays closed and does not select an option or query host data.
+
+       These variations render the production UI.Form.combobox/1 with an associated native
+ label, text input, and hidden listbox. With LiveView JavaScript unavailable, the input
+ still accepts free text. These static examples do not select an option or read host data.
+ Fixture provenance: Fixtures.component_assigns("forms").combobox, the existing
+ support-operator/system-actor options, Fixtures.sample("long_string"), and
+ Fixtures.sample("non_ascii"). The renderer does not expose a disabled-input state:
+ global attributes are placed on the outer wrapper, so this story does not claim one.
+     

Call log:
  - Expect "toContainText" with timeout 15000ms
  - waiting for locator('#psb-doc-next .psb-doc').first()
    34 × locator resolved to <div class="psb psb-doc psb:text-sm psb:md:text-base psb:leading-7 psb:text-slate-700 psb:dark:text-slate-500">…</div>
       - unexpected value "
      These variations render the production UI.Form.combobox/1 with an associated native
label, text input, and hidden listbox. With LiveView JavaScript unavailable, the input
still accepts free text. These static examples do not select an option or read host data.
Fixture provenance: Fixtures.component_assigns("forms").combobox, the existing
support-operator/system-actor options, Fixtures.sample("long_string"), and
Fixtures.sample("non_ascii"). The renderer does not expose a disabled-input state:
global attributes are placed on the outer wrapper, so this story does not claim one.
    "

```

```yaml
- paragraph:
  - text: These variations render the production
  - code: UI.Form.combobox/1
  - text: with an associated native label, text input, and hidden listbox. With LiveView JavaScript unavailable, the input still accepts free text. These static examples do not select an option or read host data.
- paragraph:
  - text: "Fixture provenance:"
  - code: Fixtures.component_assigns("forms").combobox
  - text: ", the existing support-operator/system-actor options,"
  - code: Fixtures.sample("long_string")
  - text: ", and"
  - code: Fixtures.sample("non_ascii")
  - text: ". The renderer does not expose a disabled-input state: global attributes are placed on the outer wrapper, so this story does not claim one."
```

# Test source

```ts
  1480 |   expect(identity.phase258.captureId).not.toBe("");
  1481 |   expect(identity.phase258.sourceDigests).toBeDefined();
  1482 | }
  1483 | 
  1484 | async function collectServedInlineAssets(page: Page) {
  1485 |   const localCss = orderedStyleSegments
  1486 |     .map((file) => readFileSync(resolve(repositoryRoot, `lib/threadline/operator_surface/style/${file}`), "utf8"))
  1487 |     .join("");
  1488 |   const renderedPreviews = await page.locator(".threadline-ui[data-tl-theme]").evaluateAll((roots) =>
  1489 |     roots.map((root) => ({
  1490 |       theme: root.getAttribute("data-tl-theme"),
  1491 |       styles: Array.from(root.querySelectorAll(":scope > style")).map((style) => style.textContent ?? ""),
  1492 |     })),
  1493 |   );
  1494 |   const styleBlocks = renderedPreviews.flatMap((preview) =>
  1495 |     preview.styles.map((css, index) => ({
  1496 |       theme: preview.theme,
  1497 |       index,
  1498 |       bytes: Buffer.byteLength(css),
  1499 |       sha256: sha256(css),
  1500 |       containsThreadlineTokens: css.includes("--tl-color-bg"),
  1501 |       containsFontFaces: css.includes("@font-face"),
  1502 |       css,
  1503 |     })),
  1504 |   );
  1505 |   const cssCopies = styleBlocks
  1506 |     .filter((style) => style.containsThreadlineTokens)
  1507 |     .map(({ theme, bytes, sha256: digest, css }) => ({
  1508 |       theme,
  1509 |       bytes,
  1510 |       sha256: digest,
  1511 |       exactLocalMatch: css === localCss,
  1512 |     }));
  1513 |   const fontFaces = styleBlocks.flatMap((style) =>
  1514 |     [...style.css.matchAll(/@font-face\s*\{([^}]*)\}/gs)].map(([, block]) => {
  1515 |       const family = block.match(/font-family:\s*"([^"]+)"/)?.[1] ?? "";
  1516 |       const weight = block.match(/font-weight:\s*([^;]+);/)?.[1]?.trim() ?? "";
  1517 |       const encoded = block.match(/url\("data:font\/woff2;base64,([^"]+)"\)/)?.[1] ?? "";
  1518 |       const asset = approvedFontAssets.find((font) => font.family === family && font.weight === weight);
  1519 |       const servedBytes = encoded ? Buffer.from(encoded, "base64") : Buffer.alloc(0);
  1520 |       const localBytes = asset
  1521 |         ? readFileSync(resolve(repositoryRoot, `brand/assets/fonts/web/${asset.file}`))
  1522 |         : Buffer.alloc(0);
  1523 | 
  1524 |       return {
  1525 |         theme: style.theme,
  1526 |         family,
  1527 |         weight,
  1528 |         style: block.match(/font-style:\s*([^;]+);/)?.[1]?.trim() ?? "",
  1529 |         display: block.match(/font-display:\s*([^;]+);/)?.[1]?.trim() ?? "",
  1530 |         formatWoff2: block.includes('format("woff2")'),
  1531 |         asset: asset?.file ?? null,
  1532 |         servedSha256: sha256(servedBytes),
  1533 |         localSha256: asset ? sha256(localBytes) : null,
  1534 |         bytesMatch: Boolean(asset && servedBytes.equals(localBytes)),
  1535 |       };
  1536 |     }),
  1537 |   );
  1538 |   const uniqueFaces = new Map(fontFaces.map((face) => [`${face.family}:${face.weight}`, face]));
  1539 | 
  1540 |   return {
  1541 |     threadlineThemes: renderedPreviews.map((preview) => preview.theme),
  1542 |     styleBlocks: styleBlocks.map(({ css: _css, ...style }) => style),
  1543 |     css: {
  1544 |       declaredCascadeOrder: orderedStyleSegments,
  1545 |       localSha256: sha256(localCss),
  1546 |       copies: cssCopies,
  1547 |       exactMatch: cssCopies.length > 0 && cssCopies.every((copy) => copy.exactLocalMatch),
  1548 |     },
  1549 |     fonts: {
  1550 |       uniqueFaceCount: uniqueFaces.size,
  1551 |       faces: fontFaces,
  1552 |       allBytesMatch: fontFaces.length > 0 && fontFaces.every((face) => face.bytesMatch),
  1553 |     },
  1554 |   };
  1555 | }
  1556 | 
  1557 | function assertServedInlineAssets(assets: Awaited<ReturnType<typeof collectServedInlineAssets>>) {
  1558 |   expect.soft(assets.css.exactMatch, "each reported route must serve the declared Threadline CSS").toBe(true);
  1559 |   expect.soft(assets.fonts.uniqueFaceCount, "each reported route must serve all four approved font faces").toBe(4);
  1560 |   expect.soft(assets.fonts.allBytesMatch, "served fonts must match their approved WOFF2 bytes").toBe(true);
  1561 |   for (const face of assets.fonts.faces) {
  1562 |     expect.soft(face.style).toBe("normal");
  1563 |     expect.soft(face.display).toBe("swap");
  1564 |     expect.soft(face.formatWoff2).toBe(true);
  1565 |   }
  1566 | }
  1567 | 
  1568 | async function inspectPhase260VariationDocumentation(page: Page, story: (typeof phase260FocusedStories)[number]) {
  1569 |   const readMore = page.locator("#psb-read-more");
  1570 |   if (await readMore.isVisible()) await readMore.click();
  1571 | 
  1572 |   const purpose = page.getByText(story.purpose, { exact: true });
  1573 |   const docBody = page.locator("#psb-doc-next .psb-doc").first();
  1574 |   const anchors = page.locator(".psb-variation-anchor-link");
  1575 |   const outsideThreadlineTheme = (locator: Locator) =>
  1576 |     locator.evaluate((element) => element.closest(".threadline-ui") === null);
  1577 | 
  1578 |   await expect(purpose).toBeVisible();
  1579 |   await expect(docBody).toContainText(story.fixture);
> 1580 |   await expect(docBody).toContainText(story.limitation);
       |                         ^ Error: expect(locator).toContainText(expected) failed
  1581 |   await expect(anchors).toHaveCount(story.variations.length);
  1582 |   expect(await outsideThreadlineTheme(purpose), "component purpose stays in PhoenixStorybook documentation").toBe(true);
  1583 |   expect(await outsideThreadlineTheme(docBody), "component provenance and limits stay outside .threadline-ui").toBe(true);
  1584 | 
  1585 |   const variationAnchors = [];
  1586 |   for (const [index, variation] of story.variations.entries()) {
  1587 |     const anchor = anchors.nth(index);
  1588 |     const description = (await anchor.innerText()).trim();
  1589 |     const href = await anchor.getAttribute("href");
  1590 |     expect(description, `variation ${variation.id} has a native description`).not.toBe("");
  1591 |     expect(href, `variation ${variation.id} has a native deep link`).toMatch(/^#/);
  1592 |     const targetId = decodeURIComponent(new URL(href ?? "", page.url()).hash.slice(1));
  1593 |     const matchingTargets = await page.locator("[id]").evaluateAll(
  1594 |       (elements, id) => elements.filter((element) => element.id === id).length,
  1595 |       targetId,
  1596 |     );
  1597 |     expect(matchingTargets, `variation ${variation.id} anchor resolves to a rendered target`).toBe(1);
  1598 | 
  1599 |     const block = anchor.locator(
  1600 |       "xpath=ancestor::*[contains(concat(' ', normalize-space(@class), ' '), ' psb-variation-block ')][1]",
  1601 |     );
  1602 |     await expect(block, `variation ${variation.id} is a separate native block`).toHaveCount(1);
  1603 |     const note = block.locator(".psb-doc");
  1604 |     await expect(note, `variation ${variation.id} has a native note`).toBeVisible();
  1605 |     expect((await note.innerText()).trim()).not.toBe("");
  1606 |     expect(await outsideThreadlineTheme(anchor), `variation ${variation.id} description stays in Storybook chrome`).toBe(true);
  1607 |     expect(await outsideThreadlineTheme(note), `variation ${variation.id} note stays outside .threadline-ui`).toBe(true);
  1608 |     variationAnchors.push({ id: variation.id, description, href, targetId, note: (await note.innerText()).trim() });
  1609 |   }
  1610 | 
  1611 |   return {
  1612 |     purpose: await purpose.innerText(),
  1613 |     fixtureProvenance: story.fixture,
  1614 |     operationalLimit: story.limitation,
  1615 |     nativeDocumentationOutsideProductPreview: true,
  1616 |     variations: variationAnchors,
  1617 |   };
  1618 | }
  1619 | 
  1620 | async function inspectPhase260Viewport(page: Page, story: (typeof phase260FocusedStories)[number], width: number) {
  1621 |   await page.setViewportSize({ width, height: 900 });
  1622 | 
  1623 |   const componentProofs = [];
  1624 |   for (const [variationIndex, variation] of story.variations.entries()) {
  1625 |     const anchor = page.locator(".psb-variation-anchor-link").nth(variationIndex);
  1626 |     const variationBlock = anchor.locator(
  1627 |       "xpath=ancestor::*[contains(concat(' ', normalize-space(@class), ' '), ' psb-variation-block ')][1]",
  1628 |     );
  1629 | 
  1630 |     if ("absent" in variation && variation.absent) {
  1631 |       await expect(variationBlock.locator(".threadline-ui")).toHaveCount(1);
  1632 |       await expect(variationBlock.locator(".tl-pager"), `${variation.id} keeps the production zero-count omission`).toHaveCount(0);
  1633 |       componentProofs.push({
  1634 |         variationId: variation.id,
  1635 |         componentId: null,
  1636 |         role: null,
  1637 |         accessibleName: null,
  1638 |         renderedText: "",
  1639 |         state: variation.state,
  1640 |         fixture: variation.fixture,
  1641 |         disabled: false,
  1642 |         href: null,
  1643 |         elementTag: null,
  1644 |         modifierClass: null,
  1645 |       });
  1646 |       continue;
  1647 |     }
  1648 | 
  1649 |     const component = variationBlock.locator(`#${variation.componentId}`);
  1650 |     let semantic = component;
  1651 |     if (
  1652 |       variation.role === "button" ||
  1653 |       variation.role === "link" ||
  1654 |       (variation.role === "img" && variation.name !== "")
  1655 |     ) {
  1656 |       semantic = page.getByRole(variation.role, { name: variation.name, exact: true });
  1657 |     }
  1658 |     await expect(component, `${variation.id} has one component instance`).toHaveCount(1);
  1659 |     await expect(semantic, `${variation.id} keeps its accessible name`).toHaveCount(1);
  1660 |     await expect(semantic).toBeVisible();
  1661 |     await expect(component).toHaveAttribute("id", variation.componentId);
  1662 |     if ("textParts" in variation) {
  1663 |       const children = component.locator(":scope > *");
  1664 |       await expect(children).toHaveCount(variation.textParts.length);
  1665 |       for (const [index, text] of variation.textParts.entries()) {
  1666 |         await expect(children.nth(index)).toHaveText(text);
  1667 |       }
  1668 |     } else if ("text" in variation) {
  1669 |       await expect(component).toHaveText(variation.text);
  1670 |     }
  1671 |     if ("textIncludes" in variation) {
  1672 |       for (const text of variation.textIncludes) await expect(component).toContainText(text);
  1673 |     }
  1674 |     if ("codeText" in variation) await expect(component.locator("code")).toHaveText(variation.codeText);
  1675 |     if ("referenceValue" in variation) {
  1676 |       const reference = component.locator(".tl-secondary-ref");
  1677 |       await expect(reference).toHaveAttribute("title", variation.referenceValue);
  1678 |       await expect(reference).toHaveAttribute("data-tl-copy", variation.referenceValue);
  1679 |     }
  1680 |     if ("copyLabel" in variation) {
```