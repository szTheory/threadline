# Instructions

- Following Playwright test failed.
- Explain why, be concise, respect Playwright best practices.
- Provide a snippet of code with the fix, if possible.

# Test info

- Name: operator-storybook.spec.ts >> operator Storybook maintainer lane >> Phase260 focused component Toast (components/overlays/toast)
- Location: tests/operator-storybook.spec.ts:4458:3

# Error details

```
Error: expect(locator).toContainText(expected) failed

Locator: locator('#psb-doc-next .psb-doc').first()
Timeout: 15000ms
- Expected substring  - 1
+ Received string     + 8

- Close dismisses the local static preview; no host notification or lifecycle is established.
+
+       These variations render the production UI.Overlay.toast/1 with info, warning, error, and
+ long-message content. The warning retains the fixture's exact stale timestamp.
+ Fixture provenance: Fixtures.sample("stale") and Fixtures.sample("long_string").
+ The preview container establishes a local containing block for the fixed toast so it stays
+ within this story's sample. The Close control dismisses only the local preview; it does not
+ establish a host notification or lifecycle.
+     

Call log:
  - Expect "toContainText" with timeout 15000ms
  - waiting for locator('#psb-doc-next .psb-doc').first()
    34 × locator resolved to <div class="psb psb-doc psb:text-sm psb:md:text-base psb:leading-7 psb:text-slate-700 psb:dark:text-slate-500">…</div>
       - unexpected value "
      These variations render the production UI.Overlay.toast/1 with info, warning, error, and
long-message content. The warning retains the fixture's exact stale timestamp.
Fixture provenance: Fixtures.sample("stale") and Fixtures.sample("long_string").
The preview container establishes a local containing block for the fixed toast so it stays
within this story's sample. The Close control dismisses only the local preview; it does not
establish a host notification or lifecycle.
    "

```

```yaml
- paragraph:
  - text: These variations render the production
  - code: UI.Overlay.toast/1
  - text: with info, warning, error, and long-message content. The warning retains the fixture's exact stale timestamp.
- paragraph:
  - text: "Fixture provenance:"
  - code: Fixtures.sample("stale")
  - text: and
  - code: Fixtures.sample("long_string")
  - text: . The preview container establishes a local containing block for the fixed toast so it stays within this story's sample. The Close control dismisses only the local preview; it does not establish a host notification or lifecycle.
```

# Test source

```ts
  1858 |   expect(identity.phase258.captureId).not.toBe("");
  1859 |   expect(identity.phase258.sourceDigests).toBeDefined();
  1860 | }
  1861 | 
  1862 | async function collectServedInlineAssets(page: Page) {
  1863 |   const localCss = orderedStyleSegments
  1864 |     .map((file) => readFileSync(resolve(repositoryRoot, `lib/threadline/operator_surface/style/${file}`), "utf8"))
  1865 |     .join("");
  1866 |   const renderedPreviews = await page.locator(".threadline-ui[data-tl-theme]").evaluateAll((roots) =>
  1867 |     roots.map((root) => ({
  1868 |       theme: root.getAttribute("data-tl-theme"),
  1869 |       styles: Array.from(root.querySelectorAll(":scope > style")).map((style) => style.textContent ?? ""),
  1870 |     })),
  1871 |   );
  1872 |   const styleBlocks = renderedPreviews.flatMap((preview) =>
  1873 |     preview.styles.map((css, index) => ({
  1874 |       theme: preview.theme,
  1875 |       index,
  1876 |       bytes: Buffer.byteLength(css),
  1877 |       sha256: sha256(css),
  1878 |       containsThreadlineTokens: css.includes("--tl-color-bg"),
  1879 |       containsFontFaces: css.includes("@font-face"),
  1880 |       css,
  1881 |     })),
  1882 |   );
  1883 |   const cssCopies = styleBlocks
  1884 |     .filter((style) => style.containsThreadlineTokens)
  1885 |     .map(({ theme, bytes, sha256: digest, css }) => ({
  1886 |       theme,
  1887 |       bytes,
  1888 |       sha256: digest,
  1889 |       exactLocalMatch: css === localCss,
  1890 |     }));
  1891 |   const fontFaces = styleBlocks.flatMap((style) =>
  1892 |     [...style.css.matchAll(/@font-face\s*\{([^}]*)\}/gs)].map(([, block]) => {
  1893 |       const family = block.match(/font-family:\s*"([^"]+)"/)?.[1] ?? "";
  1894 |       const weight = block.match(/font-weight:\s*([^;]+);/)?.[1]?.trim() ?? "";
  1895 |       const encoded = block.match(/url\("data:font\/woff2;base64,([^"]+)"\)/)?.[1] ?? "";
  1896 |       const asset = approvedFontAssets.find((font) => font.family === family && font.weight === weight);
  1897 |       const servedBytes = encoded ? Buffer.from(encoded, "base64") : Buffer.alloc(0);
  1898 |       const localBytes = asset
  1899 |         ? readFileSync(resolve(repositoryRoot, `brand/assets/fonts/web/${asset.file}`))
  1900 |         : Buffer.alloc(0);
  1901 | 
  1902 |       return {
  1903 |         theme: style.theme,
  1904 |         family,
  1905 |         weight,
  1906 |         style: block.match(/font-style:\s*([^;]+);/)?.[1]?.trim() ?? "",
  1907 |         display: block.match(/font-display:\s*([^;]+);/)?.[1]?.trim() ?? "",
  1908 |         formatWoff2: block.includes('format("woff2")'),
  1909 |         asset: asset?.file ?? null,
  1910 |         servedSha256: sha256(servedBytes),
  1911 |         localSha256: asset ? sha256(localBytes) : null,
  1912 |         bytesMatch: Boolean(asset && servedBytes.equals(localBytes)),
  1913 |       };
  1914 |     }),
  1915 |   );
  1916 |   const uniqueFaces = new Map(fontFaces.map((face) => [`${face.family}:${face.weight}`, face]));
  1917 | 
  1918 |   return {
  1919 |     threadlineThemes: renderedPreviews.map((preview) => preview.theme),
  1920 |     styleBlocks: styleBlocks.map(({ css: _css, ...style }) => style),
  1921 |     css: {
  1922 |       declaredCascadeOrder: orderedStyleSegments,
  1923 |       localSha256: sha256(localCss),
  1924 |       copies: cssCopies,
  1925 |       exactMatch: cssCopies.length > 0 && cssCopies.every((copy) => copy.exactLocalMatch),
  1926 |     },
  1927 |     fonts: {
  1928 |       uniqueFaceCount: uniqueFaces.size,
  1929 |       faces: fontFaces,
  1930 |       allBytesMatch: fontFaces.length > 0 && fontFaces.every((face) => face.bytesMatch),
  1931 |     },
  1932 |   };
  1933 | }
  1934 | 
  1935 | function assertServedInlineAssets(assets: Awaited<ReturnType<typeof collectServedInlineAssets>>) {
  1936 |   expect.soft(assets.css.exactMatch, "each reported route must serve the declared Threadline CSS").toBe(true);
  1937 |   expect.soft(assets.fonts.uniqueFaceCount, "each reported route must serve all four approved font faces").toBe(4);
  1938 |   expect.soft(assets.fonts.allBytesMatch, "served fonts must match their approved WOFF2 bytes").toBe(true);
  1939 |   for (const face of assets.fonts.faces) {
  1940 |     expect.soft(face.style).toBe("normal");
  1941 |     expect.soft(face.display).toBe("swap");
  1942 |     expect.soft(face.formatWoff2).toBe(true);
  1943 |   }
  1944 | }
  1945 | 
  1946 | async function inspectPhase260VariationDocumentation(page: Page, story: (typeof phase260FocusedStories)[number]) {
  1947 |   const readMore = page.locator("#psb-read-more");
  1948 |   if (await readMore.isVisible()) await readMore.click();
  1949 | 
  1950 |   const purpose = page.getByText(story.purpose, { exact: true });
  1951 |   const docBody = page.locator("#psb-doc-next .psb-doc").first();
  1952 |   const anchors = page.locator(".psb-variation-anchor-link");
  1953 |   const outsideThreadlineTheme = (locator: Locator) =>
  1954 |     locator.evaluate((element) => element.closest(".threadline-ui") === null);
  1955 | 
  1956 |   await expect(purpose).toBeVisible();
  1957 |   await expect(docBody).toContainText(story.fixture);
> 1958 |   await expect(docBody).toContainText(story.limitation);
       |                         ^ Error: expect(locator).toContainText(expected) failed
  1959 |   await expect(anchors).toHaveCount(story.variations.length);
  1960 |   expect(await outsideThreadlineTheme(purpose), "component purpose stays in PhoenixStorybook documentation").toBe(true);
  1961 |   expect(await outsideThreadlineTheme(docBody), "component provenance and limits stay outside .threadline-ui").toBe(true);
  1962 | 
  1963 |   const variationAnchors = [];
  1964 |   for (const [index, variation] of story.variations.entries()) {
  1965 |     const anchor = anchors.nth(index);
  1966 |     const description = (await anchor.innerText()).trim();
  1967 |     const href = await anchor.getAttribute("href");
  1968 |     expect(description, `variation ${variation.id} has a native description`).not.toBe("");
  1969 |     expect(href, `variation ${variation.id} has a native deep link`).toMatch(/^#/);
  1970 |     const targetId = decodeURIComponent(new URL(href ?? "", page.url()).hash.slice(1));
  1971 |     const matchingTargets = await page.locator("[id]").evaluateAll(
  1972 |       (elements, id) => elements.filter((element) => element.id === id).length,
  1973 |       targetId,
  1974 |     );
  1975 |     expect(matchingTargets, `variation ${variation.id} anchor resolves to a rendered target`).toBe(1);
  1976 | 
  1977 |     const block = anchor.locator(
  1978 |       "xpath=ancestor::*[contains(concat(' ', normalize-space(@class), ' '), ' psb-variation-block ')][1]",
  1979 |     );
  1980 |     await expect(block, `variation ${variation.id} is a separate native block`).toHaveCount(1);
  1981 |     const note = block.locator(".psb-doc");
  1982 |     await expect(note, `variation ${variation.id} has a native note`).toBeVisible();
  1983 |     expect((await note.innerText()).trim()).not.toBe("");
  1984 |     expect(await outsideThreadlineTheme(anchor), `variation ${variation.id} description stays in Storybook chrome`).toBe(true);
  1985 |     expect(await outsideThreadlineTheme(note), `variation ${variation.id} note stays outside .threadline-ui`).toBe(true);
  1986 |     variationAnchors.push({ id: variation.id, description, href, targetId, note: (await note.innerText()).trim() });
  1987 |   }
  1988 | 
  1989 |   return {
  1990 |     purpose: await purpose.innerText(),
  1991 |     fixtureProvenance: story.fixture,
  1992 |     operationalLimit: story.limitation,
  1993 |     nativeDocumentationOutsideProductPreview: true,
  1994 |     variations: variationAnchors,
  1995 |   };
  1996 | }
  1997 | 
  1998 | async function inspectPhase260Viewport(page: Page, story: (typeof phase260FocusedStories)[number], width: number) {
  1999 |   await page.setViewportSize({ width, height: 900 });
  2000 | 
  2001 |   const componentProofs = [];
  2002 |   for (const [variationIndex, variation] of story.variations.entries()) {
  2003 |     const anchor = page.locator(".psb-variation-anchor-link").nth(variationIndex);
  2004 |     const variationBlock = anchor.locator(
  2005 |       "xpath=ancestor::*[contains(concat(' ', normalize-space(@class), ' '), ' psb-variation-block ')][1]",
  2006 |     );
  2007 | 
  2008 |     if ("absent" in variation && variation.absent) {
  2009 |       await expect(variationBlock.locator(".threadline-ui")).toHaveCount(1);
  2010 |       await expect(variationBlock.locator(".tl-pager"), `${variation.id} keeps the production zero-count omission`).toHaveCount(0);
  2011 |       componentProofs.push({
  2012 |         variationId: variation.id,
  2013 |         componentId: null,
  2014 |         role: null,
  2015 |         accessibleName: null,
  2016 |         renderedText: "",
  2017 |         state: variation.state,
  2018 |         fixture: variation.fixture,
  2019 |         disabled: false,
  2020 |         href: null,
  2021 |         elementTag: null,
  2022 |         modifierClass: null,
  2023 |       });
  2024 |       continue;
  2025 |     }
  2026 | 
  2027 |     const component =
  2028 |       "componentSelector" in variation
  2029 |         ? variationBlock.locator(variation.componentSelector)
  2030 |         : variationBlock.locator(`#${variation.componentId}`);
  2031 |     let semantic = component;
  2032 |     if ("componentSelector" in variation) {
  2033 |       semantic = page.getByRole(variation.role, { name: variation.name, exact: true });
  2034 |     } else if (
  2035 |       variation.role === "button" ||
  2036 |       variation.role === "link" ||
  2037 |       (variation.role === "img" && variation.name !== "")
  2038 |     ) {
  2039 |       semantic = page.getByRole(variation.role, { name: variation.name, exact: true });
  2040 |     }
  2041 |     await expect(component, `${variation.id} has one component instance`).toHaveCount(1);
  2042 |     await expect(semantic, `${variation.id} keeps its accessible name`).toHaveCount(1);
  2043 |     const emptyResponsiveTable =
  2044 |       "dataTable" in variation && variation.dataTable.rows.length === 0 && width < 1280;
  2045 |     if (emptyResponsiveTable) await expect(component).toBeAttached();
  2046 |     else await expect(semantic).toBeVisible();
  2047 |     if ("componentId" in variation) await expect(component).toHaveAttribute("id", variation.componentId);
  2048 |     if ("textParts" in variation) {
  2049 |       const children = component.locator(":scope > *");
  2050 |       await expect(children).toHaveCount(variation.textParts.length);
  2051 |       for (const [index, text] of variation.textParts.entries()) {
  2052 |         await expect(children.nth(index)).toHaveText(text);
  2053 |       }
  2054 |     } else if ("text" in variation) {
  2055 |       await expect(component).toHaveText(variation.text);
  2056 |     }
  2057 |     if ("textIncludes" in variation) {
  2058 |       for (const text of variation.textIncludes) await expect(component).toContainText(text);
```