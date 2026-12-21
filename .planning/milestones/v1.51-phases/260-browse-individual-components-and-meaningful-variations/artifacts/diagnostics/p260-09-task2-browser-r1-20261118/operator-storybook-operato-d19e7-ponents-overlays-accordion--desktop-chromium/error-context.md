# Instructions

- Following Playwright test failed.
- Explain why, be concise, respect Playwright best practices.
- Provide a snippet of code with the fix, if possible.

# Test info

- Name: operator-storybook.spec.ts >> operator Storybook maintainer lane >> Phase260 focused component Accordion (components/overlays/accordion)
- Location: tests/operator-storybook.spec.ts:4748:3

# Error details

```
Error: expect(locator).toContainText(expected) failed

Locator: locator('#psb-doc-next .psb-doc').first()
Timeout: 15000ms
- Expected substring  - 1
+ Received string     + 7

- The local preview shows only this component's toggle; it does not establish persisted host state or mounted navigation.
+
+       These variations render the production UI.Overlay.accordion/1 with its button, region,
+ aria-controls, and aria-expanded relationship.
+ Fixture provenance: Audit Action context and the shared long_string sample. The local
+ preview shows the component's disclosure behavior; it does not establish persisted host
+ state or mounted navigation.
+

Call log:
  - Expect "toContainText" with timeout 15000ms
  - waiting for locator('#psb-doc-next .psb-doc').first()
    34 × locator resolved to <div class="psb psb-doc psb:text-sm psb:md:text-base psb:leading-7 psb:text-slate-700 psb:dark:text-slate-500">…</div>
       - unexpected value "
      These variations render the production UI.Overlay.accordion/1 with its button, region,
aria-controls, and aria-expanded relationship.
Fixture provenance: Audit Action context and the shared long_string sample. The local
preview shows the component's disclosure behavior; it does not establish persisted host
state or mounted navigation.
    "

```

```yaml
- paragraph:
  - text: These variations render the production
  - code: UI.Overlay.accordion/1
  - text: with its button, region,
  - code: aria-controls
  - text: ", and"
  - code: aria-expanded
  - text: relationship.
- paragraph:
  - text: "Fixture provenance: Audit Action context and the shared"
  - code: long_string
  - text: sample. The local preview shows the component's disclosure behavior; it does not establish persisted host state or mounted navigation.
```

# Test source

```ts
  1970 |   expect(identity.phase258.captureId).not.toBe("");
  1971 |   expect(identity.phase258.sourceDigests).toBeDefined();
  1972 | }
  1973 |
  1974 | async function collectServedInlineAssets(page: Page) {
  1975 |   const localCss = orderedStyleSegments
  1976 |     .map((file) => readFileSync(resolve(repositoryRoot, `lib/threadline/operator_surface/style/${file}`), "utf8"))
  1977 |     .join("");
  1978 |   const renderedPreviews = await page.locator(".threadline-ui[data-tl-theme]").evaluateAll((roots) =>
  1979 |     roots.map((root) => ({
  1980 |       theme: root.getAttribute("data-tl-theme"),
  1981 |       styles: Array.from(root.querySelectorAll(":scope > style")).map((style) => style.textContent ?? ""),
  1982 |     })),
  1983 |   );
  1984 |   const styleBlocks = renderedPreviews.flatMap((preview) =>
  1985 |     preview.styles.map((css, index) => ({
  1986 |       theme: preview.theme,
  1987 |       index,
  1988 |       bytes: Buffer.byteLength(css),
  1989 |       sha256: sha256(css),
  1990 |       containsThreadlineTokens: css.includes("--tl-color-bg"),
  1991 |       containsFontFaces: css.includes("@font-face"),
  1992 |       css,
  1993 |     })),
  1994 |   );
  1995 |   const cssCopies = styleBlocks
  1996 |     .filter((style) => style.containsThreadlineTokens)
  1997 |     .map(({ theme, bytes, sha256: digest, css }) => ({
  1998 |       theme,
  1999 |       bytes,
  2000 |       sha256: digest,
  2001 |       exactLocalMatch: css === localCss,
  2002 |     }));
  2003 |   const fontFaces = styleBlocks.flatMap((style) =>
  2004 |     [...style.css.matchAll(/@font-face\s*\{([^}]*)\}/gs)].map(([, block]) => {
  2005 |       const family = block.match(/font-family:\s*"([^"]+)"/)?.[1] ?? "";
  2006 |       const weight = block.match(/font-weight:\s*([^;]+);/)?.[1]?.trim() ?? "";
  2007 |       const encoded = block.match(/url\("data:font\/woff2;base64,([^"]+)"\)/)?.[1] ?? "";
  2008 |       const asset = approvedFontAssets.find((font) => font.family === family && font.weight === weight);
  2009 |       const servedBytes = encoded ? Buffer.from(encoded, "base64") : Buffer.alloc(0);
  2010 |       const localBytes = asset
  2011 |         ? readFileSync(resolve(repositoryRoot, `brand/assets/fonts/web/${asset.file}`))
  2012 |         : Buffer.alloc(0);
  2013 |
  2014 |       return {
  2015 |         theme: style.theme,
  2016 |         family,
  2017 |         weight,
  2018 |         style: block.match(/font-style:\s*([^;]+);/)?.[1]?.trim() ?? "",
  2019 |         display: block.match(/font-display:\s*([^;]+);/)?.[1]?.trim() ?? "",
  2020 |         formatWoff2: block.includes('format("woff2")'),
  2021 |         asset: asset?.file ?? null,
  2022 |         servedSha256: sha256(servedBytes),
  2023 |         localSha256: asset ? sha256(localBytes) : null,
  2024 |         bytesMatch: Boolean(asset && servedBytes.equals(localBytes)),
  2025 |       };
  2026 |     }),
  2027 |   );
  2028 |   const uniqueFaces = new Map(fontFaces.map((face) => [`${face.family}:${face.weight}`, face]));
  2029 |
  2030 |   return {
  2031 |     threadlineThemes: renderedPreviews.map((preview) => preview.theme),
  2032 |     styleBlocks: styleBlocks.map(({ css: _css, ...style }) => style),
  2033 |     css: {
  2034 |       declaredCascadeOrder: orderedStyleSegments,
  2035 |       localSha256: sha256(localCss),
  2036 |       copies: cssCopies,
  2037 |       exactMatch: cssCopies.length > 0 && cssCopies.every((copy) => copy.exactLocalMatch),
  2038 |     },
  2039 |     fonts: {
  2040 |       uniqueFaceCount: uniqueFaces.size,
  2041 |       faces: fontFaces,
  2042 |       allBytesMatch: fontFaces.length > 0 && fontFaces.every((face) => face.bytesMatch),
  2043 |     },
  2044 |   };
  2045 | }
  2046 |
  2047 | function assertServedInlineAssets(assets: Awaited<ReturnType<typeof collectServedInlineAssets>>) {
  2048 |   expect.soft(assets.css.exactMatch, "each reported route must serve the declared Threadline CSS").toBe(true);
  2049 |   expect.soft(assets.fonts.uniqueFaceCount, "each reported route must serve all four approved font faces").toBe(4);
  2050 |   expect.soft(assets.fonts.allBytesMatch, "served fonts must match their approved WOFF2 bytes").toBe(true);
  2051 |   for (const face of assets.fonts.faces) {
  2052 |     expect.soft(face.style).toBe("normal");
  2053 |     expect.soft(face.display).toBe("swap");
  2054 |     expect.soft(face.formatWoff2).toBe(true);
  2055 |   }
  2056 | }
  2057 |
  2058 | async function inspectPhase260VariationDocumentation(page: Page, story: (typeof phase260FocusedStories)[number]) {
  2059 |   const readMore = page.locator("#psb-read-more");
  2060 |   if (await readMore.isVisible()) await readMore.click();
  2061 |
  2062 |   const purpose = page.getByText(story.purpose, { exact: true });
  2063 |   const docBody = page.locator("#psb-doc-next .psb-doc").first();
  2064 |   const anchors = page.locator(".psb-variation-anchor-link");
  2065 |   const outsideThreadlineTheme = (locator: Locator) =>
  2066 |     locator.evaluate((element) => element.closest(".threadline-ui") === null);
  2067 |
  2068 |   await expect(purpose).toBeVisible();
  2069 |   await expect(docBody).toContainText(story.fixture);
> 2070 |   await expect(docBody).toContainText(story.limitation);
       |                         ^ Error: expect(locator).toContainText(expected) failed
  2071 |   await expect(anchors).toHaveCount(story.variations.length);
  2072 |   expect(await outsideThreadlineTheme(purpose), "component purpose stays in PhoenixStorybook documentation").toBe(true);
  2073 |   expect(await outsideThreadlineTheme(docBody), "component provenance and limits stay outside .threadline-ui").toBe(true);
  2074 |
  2075 |   const variationAnchors = [];
  2076 |   for (const [index, variation] of story.variations.entries()) {
  2077 |     const anchor = anchors.nth(index);
  2078 |     const description = (await anchor.innerText()).trim();
  2079 |     const href = await anchor.getAttribute("href");
  2080 |     expect(description, `variation ${variation.id} has a native description`).not.toBe("");
  2081 |     expect(href, `variation ${variation.id} has a native deep link`).toMatch(/^#/);
  2082 |     const targetId = decodeURIComponent(new URL(href ?? "", page.url()).hash.slice(1));
  2083 |     const matchingTargets = await page.locator("[id]").evaluateAll(
  2084 |       (elements, id) => elements.filter((element) => element.id === id).length,
  2085 |       targetId,
  2086 |     );
  2087 |     expect(matchingTargets, `variation ${variation.id} anchor resolves to a rendered target`).toBe(1);
  2088 |
  2089 |     const block = anchor.locator(
  2090 |       "xpath=ancestor::*[contains(concat(' ', normalize-space(@class), ' '), ' psb-variation-block ')][1]",
  2091 |     );
  2092 |     await expect(block, `variation ${variation.id} is a separate native block`).toHaveCount(1);
  2093 |     const note = block.locator(".psb-doc");
  2094 |     await expect(note, `variation ${variation.id} has a native note`).toBeVisible();
  2095 |     expect((await note.innerText()).trim()).not.toBe("");
  2096 |     expect(await outsideThreadlineTheme(anchor), `variation ${variation.id} description stays in Storybook chrome`).toBe(true);
  2097 |     expect(await outsideThreadlineTheme(note), `variation ${variation.id} note stays outside .threadline-ui`).toBe(true);
  2098 |     variationAnchors.push({ id: variation.id, description, href, targetId, note: (await note.innerText()).trim() });
  2099 |   }
  2100 |
  2101 |   return {
  2102 |     purpose: await purpose.innerText(),
  2103 |     fixtureProvenance: story.fixture,
  2104 |     operationalLimit: story.limitation,
  2105 |     nativeDocumentationOutsideProductPreview: true,
  2106 |     variations: variationAnchors,
  2107 |   };
  2108 | }
  2109 |
  2110 | async function inspectPhase260Viewport(page: Page, story: (typeof phase260FocusedStories)[number], width: number) {
  2111 |   await page.setViewportSize({ width, height: 900 });
  2112 |
  2113 |   const componentProofs = [];
  2114 |   for (const [variationIndex, variation] of story.variations.entries()) {
  2115 |     const anchor = page.locator(".psb-variation-anchor-link").nth(variationIndex);
  2116 |     const variationBlock = anchor.locator(
  2117 |       "xpath=ancestor::*[contains(concat(' ', normalize-space(@class), ' '), ' psb-variation-block ')][1]",
  2118 |     );
  2119 |
  2120 |     if ("overlayInteraction" in variation) {
  2121 |       const interaction = variation.overlayInteraction;
  2122 |       const trigger = variationBlock.getByRole("button", { name: interaction.triggerName, exact: true });
  2123 |       await expect(trigger, `${variation.id} has its own production trigger`).toBeVisible();
  2124 |
  2125 |       if (interaction.kind === "tooltip") {
  2126 |         const relationship = trigger.locator(
  2127 |           "xpath=ancestor::*[contains(concat(' ', normalize-space(@class), ' '), ' tl-tooltip-trigger ')][1]",
  2128 |         );
  2129 |         await expect(relationship).toHaveAttribute("aria-describedby", interaction.describedBy);
  2130 |       } else if (interaction.kind === "modal" || interaction.kind === "drawer") {
  2131 |         const layer = variationBlock.locator(
  2132 |           interaction.kind === "modal" ? ".tl-modal-container" : ".tl-drawer-container",
  2133 |         );
  2134 |         if (await layer.isVisible()) {
  2135 |           await layer.getByRole("button", { name: "Cancel", exact: true }).click();
  2136 |           await expect(layer, `${variation.id} local Cancel removes the previous viewport preview`).toHaveCount(0);
  2137 |         }
  2138 |         await expect(layer, `${variation.id} starts closed before its local trigger`).toHaveCount(0);
  2139 |         if (interaction.open) {
  2140 |           await trigger.click();
  2141 |           await expect(variationBlock.getByRole("dialog", { name: variation.name, exact: true })).toBeVisible();
  2142 |         }
  2143 |       } else {
  2144 |         if (interaction.kind === "popover") {
  2145 |           await expect(trigger).toHaveAttribute("aria-controls", variation.componentId);
  2146 |           await expect(trigger).toHaveAttribute("aria-haspopup", "dialog");
  2147 |         } else if (interaction.kind === "dropdown") {
  2148 |           await expect(trigger).toHaveAttribute("aria-haspopup", "menu");
  2149 |         } else if (interaction.kind === "accordion") {
  2150 |           await expect(trigger).toHaveAttribute("aria-controls", variation.componentId);
  2151 |         }
  2152 |
  2153 |         if ((await trigger.getAttribute("aria-expanded")) === "true") {
  2154 |           await trigger.click();
  2155 |           await expect(trigger).toHaveAttribute("aria-expanded", "false");
  2156 |         }
  2157 |         await expect(trigger).toHaveAttribute("aria-expanded", "false");
  2158 |         if (interaction.open) {
  2159 |           await trigger.click();
  2160 |           await expect(trigger).toHaveAttribute("aria-expanded", "true");
  2161 |         }
  2162 |       }
  2163 |     }
  2164 |
  2165 |     if ("absent" in variation && variation.absent) {
  2166 |       await expect(variationBlock.locator(".threadline-ui")).toHaveCount(1);
  2167 |       await expect(variationBlock.locator(".tl-pager"), `${variation.id} keeps the production zero-count omission`).toHaveCount(0);
  2168 |       componentProofs.push({
  2169 |         variationId: variation.id,
  2170 |         componentId: null,
```