# Instructions

- Following Playwright test failed.
- Explain why, be concise, respect Playwright best practices.
- Provide a snippet of code with the fix, if possible.

# Test info

- Name: operator-storybook.spec.ts >> operator Storybook maintainer lane >> Phase260 focused component Empty State (components/data/empty_state)
- Location: tests/operator-storybook.spec.ts:4231:3

# Error details

```
Error: expect(locator).toContainText(expected) failed

Locator: locator('#psb-doc-next .psb-doc').first()
Timeout: 15000ms
- Expected substring  - 1
+ Received string     + 6

- Fixtures.sample("empty") and fixed filtered-results copy
+
+       These variations render the production UI.Data.empty_state/1 for an empty Audit
+ Change history and a filtered result set. The title and body remain caller supplied.
+ Fixture provenance: Fixtures.sample("empty") supplies the first-run title. The
+ filtered-results message is fixed example copy. Neither preview queries the host database.
+     

Call log:
  - Expect "toContainText" with timeout 15000ms
  - waiting for locator('#psb-doc-next .psb-doc').first()
    34 × locator resolved to <div class="psb psb-doc psb:text-sm psb:md:text-base psb:leading-7 psb:text-slate-700 psb:dark:text-slate-500">…</div>
       - unexpected value "
      These variations render the production UI.Data.empty_state/1 for an empty Audit
Change history and a filtered result set. The title and body remain caller supplied.
Fixture provenance: Fixtures.sample("empty") supplies the first-run title. The
filtered-results message is fixed example copy. Neither preview queries the host database.
    "

```

```yaml
- paragraph:
  - text: These variations render the production
  - code: UI.Data.empty_state/1
  - text: for an empty Audit Change history and a filtered result set. The title and body remain caller supplied.
- paragraph:
  - text: "Fixture provenance:"
  - code: Fixtures.sample("empty")
  - text: supplies the first-run title. The filtered-results message is fixed example copy. Neither preview queries the host database.
```

# Test source

```ts
  1692 |   expect(identity.listener.cwd, "the listener cwd must identify this example checkout").toBe("examples/threadline_phoenix");
  1693 |   expect(identity.phase258.captureId).not.toBe("");
  1694 |   expect(identity.phase258.sourceDigests).toBeDefined();
  1695 | }
  1696 | 
  1697 | async function collectServedInlineAssets(page: Page) {
  1698 |   const localCss = orderedStyleSegments
  1699 |     .map((file) => readFileSync(resolve(repositoryRoot, `lib/threadline/operator_surface/style/${file}`), "utf8"))
  1700 |     .join("");
  1701 |   const renderedPreviews = await page.locator(".threadline-ui[data-tl-theme]").evaluateAll((roots) =>
  1702 |     roots.map((root) => ({
  1703 |       theme: root.getAttribute("data-tl-theme"),
  1704 |       styles: Array.from(root.querySelectorAll(":scope > style")).map((style) => style.textContent ?? ""),
  1705 |     })),
  1706 |   );
  1707 |   const styleBlocks = renderedPreviews.flatMap((preview) =>
  1708 |     preview.styles.map((css, index) => ({
  1709 |       theme: preview.theme,
  1710 |       index,
  1711 |       bytes: Buffer.byteLength(css),
  1712 |       sha256: sha256(css),
  1713 |       containsThreadlineTokens: css.includes("--tl-color-bg"),
  1714 |       containsFontFaces: css.includes("@font-face"),
  1715 |       css,
  1716 |     })),
  1717 |   );
  1718 |   const cssCopies = styleBlocks
  1719 |     .filter((style) => style.containsThreadlineTokens)
  1720 |     .map(({ theme, bytes, sha256: digest, css }) => ({
  1721 |       theme,
  1722 |       bytes,
  1723 |       sha256: digest,
  1724 |       exactLocalMatch: css === localCss,
  1725 |     }));
  1726 |   const fontFaces = styleBlocks.flatMap((style) =>
  1727 |     [...style.css.matchAll(/@font-face\s*\{([^}]*)\}/gs)].map(([, block]) => {
  1728 |       const family = block.match(/font-family:\s*"([^"]+)"/)?.[1] ?? "";
  1729 |       const weight = block.match(/font-weight:\s*([^;]+);/)?.[1]?.trim() ?? "";
  1730 |       const encoded = block.match(/url\("data:font\/woff2;base64,([^"]+)"\)/)?.[1] ?? "";
  1731 |       const asset = approvedFontAssets.find((font) => font.family === family && font.weight === weight);
  1732 |       const servedBytes = encoded ? Buffer.from(encoded, "base64") : Buffer.alloc(0);
  1733 |       const localBytes = asset
  1734 |         ? readFileSync(resolve(repositoryRoot, `brand/assets/fonts/web/${asset.file}`))
  1735 |         : Buffer.alloc(0);
  1736 | 
  1737 |       return {
  1738 |         theme: style.theme,
  1739 |         family,
  1740 |         weight,
  1741 |         style: block.match(/font-style:\s*([^;]+);/)?.[1]?.trim() ?? "",
  1742 |         display: block.match(/font-display:\s*([^;]+);/)?.[1]?.trim() ?? "",
  1743 |         formatWoff2: block.includes('format("woff2")'),
  1744 |         asset: asset?.file ?? null,
  1745 |         servedSha256: sha256(servedBytes),
  1746 |         localSha256: asset ? sha256(localBytes) : null,
  1747 |         bytesMatch: Boolean(asset && servedBytes.equals(localBytes)),
  1748 |       };
  1749 |     }),
  1750 |   );
  1751 |   const uniqueFaces = new Map(fontFaces.map((face) => [`${face.family}:${face.weight}`, face]));
  1752 | 
  1753 |   return {
  1754 |     threadlineThemes: renderedPreviews.map((preview) => preview.theme),
  1755 |     styleBlocks: styleBlocks.map(({ css: _css, ...style }) => style),
  1756 |     css: {
  1757 |       declaredCascadeOrder: orderedStyleSegments,
  1758 |       localSha256: sha256(localCss),
  1759 |       copies: cssCopies,
  1760 |       exactMatch: cssCopies.length > 0 && cssCopies.every((copy) => copy.exactLocalMatch),
  1761 |     },
  1762 |     fonts: {
  1763 |       uniqueFaceCount: uniqueFaces.size,
  1764 |       faces: fontFaces,
  1765 |       allBytesMatch: fontFaces.length > 0 && fontFaces.every((face) => face.bytesMatch),
  1766 |     },
  1767 |   };
  1768 | }
  1769 | 
  1770 | function assertServedInlineAssets(assets: Awaited<ReturnType<typeof collectServedInlineAssets>>) {
  1771 |   expect.soft(assets.css.exactMatch, "each reported route must serve the declared Threadline CSS").toBe(true);
  1772 |   expect.soft(assets.fonts.uniqueFaceCount, "each reported route must serve all four approved font faces").toBe(4);
  1773 |   expect.soft(assets.fonts.allBytesMatch, "served fonts must match their approved WOFF2 bytes").toBe(true);
  1774 |   for (const face of assets.fonts.faces) {
  1775 |     expect.soft(face.style).toBe("normal");
  1776 |     expect.soft(face.display).toBe("swap");
  1777 |     expect.soft(face.formatWoff2).toBe(true);
  1778 |   }
  1779 | }
  1780 | 
  1781 | async function inspectPhase260VariationDocumentation(page: Page, story: (typeof phase260FocusedStories)[number]) {
  1782 |   const readMore = page.locator("#psb-read-more");
  1783 |   if (await readMore.isVisible()) await readMore.click();
  1784 | 
  1785 |   const purpose = page.getByText(story.purpose, { exact: true });
  1786 |   const docBody = page.locator("#psb-doc-next .psb-doc").first();
  1787 |   const anchors = page.locator(".psb-variation-anchor-link");
  1788 |   const outsideThreadlineTheme = (locator: Locator) =>
  1789 |     locator.evaluate((element) => element.closest(".threadline-ui") === null);
  1790 | 
  1791 |   await expect(purpose).toBeVisible();
> 1792 |   await expect(docBody).toContainText(story.fixture);
       |                         ^ Error: expect(locator).toContainText(expected) failed
  1793 |   await expect(docBody).toContainText(story.limitation);
  1794 |   await expect(anchors).toHaveCount(story.variations.length);
  1795 |   expect(await outsideThreadlineTheme(purpose), "component purpose stays in PhoenixStorybook documentation").toBe(true);
  1796 |   expect(await outsideThreadlineTheme(docBody), "component provenance and limits stay outside .threadline-ui").toBe(true);
  1797 | 
  1798 |   const variationAnchors = [];
  1799 |   for (const [index, variation] of story.variations.entries()) {
  1800 |     const anchor = anchors.nth(index);
  1801 |     const description = (await anchor.innerText()).trim();
  1802 |     const href = await anchor.getAttribute("href");
  1803 |     expect(description, `variation ${variation.id} has a native description`).not.toBe("");
  1804 |     expect(href, `variation ${variation.id} has a native deep link`).toMatch(/^#/);
  1805 |     const targetId = decodeURIComponent(new URL(href ?? "", page.url()).hash.slice(1));
  1806 |     const matchingTargets = await page.locator("[id]").evaluateAll(
  1807 |       (elements, id) => elements.filter((element) => element.id === id).length,
  1808 |       targetId,
  1809 |     );
  1810 |     expect(matchingTargets, `variation ${variation.id} anchor resolves to a rendered target`).toBe(1);
  1811 | 
  1812 |     const block = anchor.locator(
  1813 |       "xpath=ancestor::*[contains(concat(' ', normalize-space(@class), ' '), ' psb-variation-block ')][1]",
  1814 |     );
  1815 |     await expect(block, `variation ${variation.id} is a separate native block`).toHaveCount(1);
  1816 |     const note = block.locator(".psb-doc");
  1817 |     await expect(note, `variation ${variation.id} has a native note`).toBeVisible();
  1818 |     expect((await note.innerText()).trim()).not.toBe("");
  1819 |     expect(await outsideThreadlineTheme(anchor), `variation ${variation.id} description stays in Storybook chrome`).toBe(true);
  1820 |     expect(await outsideThreadlineTheme(note), `variation ${variation.id} note stays outside .threadline-ui`).toBe(true);
  1821 |     variationAnchors.push({ id: variation.id, description, href, targetId, note: (await note.innerText()).trim() });
  1822 |   }
  1823 | 
  1824 |   return {
  1825 |     purpose: await purpose.innerText(),
  1826 |     fixtureProvenance: story.fixture,
  1827 |     operationalLimit: story.limitation,
  1828 |     nativeDocumentationOutsideProductPreview: true,
  1829 |     variations: variationAnchors,
  1830 |   };
  1831 | }
  1832 | 
  1833 | async function inspectPhase260Viewport(page: Page, story: (typeof phase260FocusedStories)[number], width: number) {
  1834 |   await page.setViewportSize({ width, height: 900 });
  1835 | 
  1836 |   const componentProofs = [];
  1837 |   for (const [variationIndex, variation] of story.variations.entries()) {
  1838 |     const anchor = page.locator(".psb-variation-anchor-link").nth(variationIndex);
  1839 |     const variationBlock = anchor.locator(
  1840 |       "xpath=ancestor::*[contains(concat(' ', normalize-space(@class), ' '), ' psb-variation-block ')][1]",
  1841 |     );
  1842 | 
  1843 |     if ("absent" in variation && variation.absent) {
  1844 |       await expect(variationBlock.locator(".threadline-ui")).toHaveCount(1);
  1845 |       await expect(variationBlock.locator(".tl-pager"), `${variation.id} keeps the production zero-count omission`).toHaveCount(0);
  1846 |       componentProofs.push({
  1847 |         variationId: variation.id,
  1848 |         componentId: null,
  1849 |         role: null,
  1850 |         accessibleName: null,
  1851 |         renderedText: "",
  1852 |         state: variation.state,
  1853 |         fixture: variation.fixture,
  1854 |         disabled: false,
  1855 |         href: null,
  1856 |         elementTag: null,
  1857 |         modifierClass: null,
  1858 |       });
  1859 |       continue;
  1860 |     }
  1861 | 
  1862 |     const component =
  1863 |       "componentSelector" in variation
  1864 |         ? variationBlock.locator(variation.componentSelector)
  1865 |         : variationBlock.locator(`#${variation.componentId}`);
  1866 |     let semantic = component;
  1867 |     if ("componentSelector" in variation) {
  1868 |       semantic = page.getByRole(variation.role, { name: variation.name, exact: true });
  1869 |     } else if (
  1870 |       variation.role === "button" ||
  1871 |       variation.role === "link" ||
  1872 |       (variation.role === "img" && variation.name !== "")
  1873 |     ) {
  1874 |       semantic = page.getByRole(variation.role, { name: variation.name, exact: true });
  1875 |     }
  1876 |     await expect(component, `${variation.id} has one component instance`).toHaveCount(1);
  1877 |     await expect(semantic, `${variation.id} keeps its accessible name`).toHaveCount(1);
  1878 |     const emptyResponsiveTable =
  1879 |       "dataTable" in variation && variation.dataTable.rows.length === 0 && width < 1280;
  1880 |     if (emptyResponsiveTable) await expect(component).toBeAttached();
  1881 |     else await expect(semantic).toBeVisible();
  1882 |     if ("componentId" in variation) await expect(component).toHaveAttribute("id", variation.componentId);
  1883 |     if ("textParts" in variation) {
  1884 |       const children = component.locator(":scope > *");
  1885 |       await expect(children).toHaveCount(variation.textParts.length);
  1886 |       for (const [index, text] of variation.textParts.entries()) {
  1887 |         await expect(children.nth(index)).toHaveText(text);
  1888 |       }
  1889 |     } else if ("text" in variation) {
  1890 |       await expect(component).toHaveText(variation.text);
  1891 |     }
  1892 |     if ("textIncludes" in variation) {
```