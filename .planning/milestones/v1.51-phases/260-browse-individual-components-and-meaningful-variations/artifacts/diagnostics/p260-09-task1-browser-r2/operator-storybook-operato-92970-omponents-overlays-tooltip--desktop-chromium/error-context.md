# Instructions

- Following Playwright test failed.
- Explain why, be concise, respect Playwright best practices.
- Provide a snippet of code with the fix, if possible.

# Test info

- Name: operator-storybook.spec.ts >> operator Storybook maintainer lane >> Phase260 focused component Tooltip (components/overlays/tooltip)
- Location: tests/operator-storybook.spec.ts:4622:3

# Error details

```
Error: expect(locator).toContainText(expected) failed

Locator: locator('#psb-doc-next .psb-doc').first()
Timeout: 15000ms
- Expected substring  - 1
+ Received string     + 7

- reconnecting-source copy, Fixtures.sample("long_string"), and Fixtures.sample("non_ascii")
+
+       These variations render the production UI.Overlay.tooltip/1 with a trigger connected to
+ a role=tooltip node by aria-describedby.
+ Fixture provenance: a reconnecting-source explanation and the shared long_string and
+ non_ascii samples. The renderer always emits its tooltip node and exposes no open/close
+ control; the variations inspect content and association, not a hidden or interactive state.
+     

Call log:
  - Expect "toContainText" with timeout 15000ms
  - waiting for locator('#psb-doc-next .psb-doc').first()
    34 × locator resolved to <div class="psb psb-doc psb:text-sm psb:md:text-base psb:leading-7 psb:text-slate-700 psb:dark:text-slate-500">…</div>
       - unexpected value "
      These variations render the production UI.Overlay.tooltip/1 with a trigger connected to
a role=tooltip node by aria-describedby.
Fixture provenance: a reconnecting-source explanation and the shared long_string and
non_ascii samples. The renderer always emits its tooltip node and exposes no open/close
control; the variations inspect content and association, not a hidden or interactive state.
    "

```

```yaml
- paragraph:
  - text: These variations render the production
  - code: UI.Overlay.tooltip/1
  - text: with a trigger connected to a
  - code: role=tooltip
  - text: node by
  - code: aria-describedby
  - text: .
- paragraph:
  - text: "Fixture provenance: a reconnecting-source explanation and the shared"
  - code: long_string
  - text: and
  - code: non_ascii
  - text: samples. The renderer always emits its tooltip node and exposes no open/close control; the variations inspect content and association, not a hidden or interactive state.
```

# Test source

```ts
  1914 |   expect(identity.listener.cwd, "the listener cwd must identify this example checkout").toBe("examples/threadline_phoenix");
  1915 |   expect(identity.phase258.captureId).not.toBe("");
  1916 |   expect(identity.phase258.sourceDigests).toBeDefined();
  1917 | }
  1918 | 
  1919 | async function collectServedInlineAssets(page: Page) {
  1920 |   const localCss = orderedStyleSegments
  1921 |     .map((file) => readFileSync(resolve(repositoryRoot, `lib/threadline/operator_surface/style/${file}`), "utf8"))
  1922 |     .join("");
  1923 |   const renderedPreviews = await page.locator(".threadline-ui[data-tl-theme]").evaluateAll((roots) =>
  1924 |     roots.map((root) => ({
  1925 |       theme: root.getAttribute("data-tl-theme"),
  1926 |       styles: Array.from(root.querySelectorAll(":scope > style")).map((style) => style.textContent ?? ""),
  1927 |     })),
  1928 |   );
  1929 |   const styleBlocks = renderedPreviews.flatMap((preview) =>
  1930 |     preview.styles.map((css, index) => ({
  1931 |       theme: preview.theme,
  1932 |       index,
  1933 |       bytes: Buffer.byteLength(css),
  1934 |       sha256: sha256(css),
  1935 |       containsThreadlineTokens: css.includes("--tl-color-bg"),
  1936 |       containsFontFaces: css.includes("@font-face"),
  1937 |       css,
  1938 |     })),
  1939 |   );
  1940 |   const cssCopies = styleBlocks
  1941 |     .filter((style) => style.containsThreadlineTokens)
  1942 |     .map(({ theme, bytes, sha256: digest, css }) => ({
  1943 |       theme,
  1944 |       bytes,
  1945 |       sha256: digest,
  1946 |       exactLocalMatch: css === localCss,
  1947 |     }));
  1948 |   const fontFaces = styleBlocks.flatMap((style) =>
  1949 |     [...style.css.matchAll(/@font-face\s*\{([^}]*)\}/gs)].map(([, block]) => {
  1950 |       const family = block.match(/font-family:\s*"([^"]+)"/)?.[1] ?? "";
  1951 |       const weight = block.match(/font-weight:\s*([^;]+);/)?.[1]?.trim() ?? "";
  1952 |       const encoded = block.match(/url\("data:font\/woff2;base64,([^"]+)"\)/)?.[1] ?? "";
  1953 |       const asset = approvedFontAssets.find((font) => font.family === family && font.weight === weight);
  1954 |       const servedBytes = encoded ? Buffer.from(encoded, "base64") : Buffer.alloc(0);
  1955 |       const localBytes = asset
  1956 |         ? readFileSync(resolve(repositoryRoot, `brand/assets/fonts/web/${asset.file}`))
  1957 |         : Buffer.alloc(0);
  1958 | 
  1959 |       return {
  1960 |         theme: style.theme,
  1961 |         family,
  1962 |         weight,
  1963 |         style: block.match(/font-style:\s*([^;]+);/)?.[1]?.trim() ?? "",
  1964 |         display: block.match(/font-display:\s*([^;]+);/)?.[1]?.trim() ?? "",
  1965 |         formatWoff2: block.includes('format("woff2")'),
  1966 |         asset: asset?.file ?? null,
  1967 |         servedSha256: sha256(servedBytes),
  1968 |         localSha256: asset ? sha256(localBytes) : null,
  1969 |         bytesMatch: Boolean(asset && servedBytes.equals(localBytes)),
  1970 |       };
  1971 |     }),
  1972 |   );
  1973 |   const uniqueFaces = new Map(fontFaces.map((face) => [`${face.family}:${face.weight}`, face]));
  1974 | 
  1975 |   return {
  1976 |     threadlineThemes: renderedPreviews.map((preview) => preview.theme),
  1977 |     styleBlocks: styleBlocks.map(({ css: _css, ...style }) => style),
  1978 |     css: {
  1979 |       declaredCascadeOrder: orderedStyleSegments,
  1980 |       localSha256: sha256(localCss),
  1981 |       copies: cssCopies,
  1982 |       exactMatch: cssCopies.length > 0 && cssCopies.every((copy) => copy.exactLocalMatch),
  1983 |     },
  1984 |     fonts: {
  1985 |       uniqueFaceCount: uniqueFaces.size,
  1986 |       faces: fontFaces,
  1987 |       allBytesMatch: fontFaces.length > 0 && fontFaces.every((face) => face.bytesMatch),
  1988 |     },
  1989 |   };
  1990 | }
  1991 | 
  1992 | function assertServedInlineAssets(assets: Awaited<ReturnType<typeof collectServedInlineAssets>>) {
  1993 |   expect.soft(assets.css.exactMatch, "each reported route must serve the declared Threadline CSS").toBe(true);
  1994 |   expect.soft(assets.fonts.uniqueFaceCount, "each reported route must serve all four approved font faces").toBe(4);
  1995 |   expect.soft(assets.fonts.allBytesMatch, "served fonts must match their approved WOFF2 bytes").toBe(true);
  1996 |   for (const face of assets.fonts.faces) {
  1997 |     expect.soft(face.style).toBe("normal");
  1998 |     expect.soft(face.display).toBe("swap");
  1999 |     expect.soft(face.formatWoff2).toBe(true);
  2000 |   }
  2001 | }
  2002 | 
  2003 | async function inspectPhase260VariationDocumentation(page: Page, story: (typeof phase260FocusedStories)[number]) {
  2004 |   const readMore = page.locator("#psb-read-more");
  2005 |   if (await readMore.isVisible()) await readMore.click();
  2006 | 
  2007 |   const purpose = page.getByText(story.purpose, { exact: true });
  2008 |   const docBody = page.locator("#psb-doc-next .psb-doc").first();
  2009 |   const anchors = page.locator(".psb-variation-anchor-link");
  2010 |   const outsideThreadlineTheme = (locator: Locator) =>
  2011 |     locator.evaluate((element) => element.closest(".threadline-ui") === null);
  2012 | 
  2013 |   await expect(purpose).toBeVisible();
> 2014 |   await expect(docBody).toContainText(story.fixture);
       |                         ^ Error: expect(locator).toContainText(expected) failed
  2015 |   await expect(docBody).toContainText(story.limitation);
  2016 |   await expect(anchors).toHaveCount(story.variations.length);
  2017 |   expect(await outsideThreadlineTheme(purpose), "component purpose stays in PhoenixStorybook documentation").toBe(true);
  2018 |   expect(await outsideThreadlineTheme(docBody), "component provenance and limits stay outside .threadline-ui").toBe(true);
  2019 | 
  2020 |   const variationAnchors = [];
  2021 |   for (const [index, variation] of story.variations.entries()) {
  2022 |     const anchor = anchors.nth(index);
  2023 |     const description = (await anchor.innerText()).trim();
  2024 |     const href = await anchor.getAttribute("href");
  2025 |     expect(description, `variation ${variation.id} has a native description`).not.toBe("");
  2026 |     expect(href, `variation ${variation.id} has a native deep link`).toMatch(/^#/);
  2027 |     const targetId = decodeURIComponent(new URL(href ?? "", page.url()).hash.slice(1));
  2028 |     const matchingTargets = await page.locator("[id]").evaluateAll(
  2029 |       (elements, id) => elements.filter((element) => element.id === id).length,
  2030 |       targetId,
  2031 |     );
  2032 |     expect(matchingTargets, `variation ${variation.id} anchor resolves to a rendered target`).toBe(1);
  2033 | 
  2034 |     const block = anchor.locator(
  2035 |       "xpath=ancestor::*[contains(concat(' ', normalize-space(@class), ' '), ' psb-variation-block ')][1]",
  2036 |     );
  2037 |     await expect(block, `variation ${variation.id} is a separate native block`).toHaveCount(1);
  2038 |     const note = block.locator(".psb-doc");
  2039 |     await expect(note, `variation ${variation.id} has a native note`).toBeVisible();
  2040 |     expect((await note.innerText()).trim()).not.toBe("");
  2041 |     expect(await outsideThreadlineTheme(anchor), `variation ${variation.id} description stays in Storybook chrome`).toBe(true);
  2042 |     expect(await outsideThreadlineTheme(note), `variation ${variation.id} note stays outside .threadline-ui`).toBe(true);
  2043 |     variationAnchors.push({ id: variation.id, description, href, targetId, note: (await note.innerText()).trim() });
  2044 |   }
  2045 | 
  2046 |   return {
  2047 |     purpose: await purpose.innerText(),
  2048 |     fixtureProvenance: story.fixture,
  2049 |     operationalLimit: story.limitation,
  2050 |     nativeDocumentationOutsideProductPreview: true,
  2051 |     variations: variationAnchors,
  2052 |   };
  2053 | }
  2054 | 
  2055 | async function inspectPhase260Viewport(page: Page, story: (typeof phase260FocusedStories)[number], width: number) {
  2056 |   await page.setViewportSize({ width, height: 900 });
  2057 | 
  2058 |   const componentProofs = [];
  2059 |   for (const [variationIndex, variation] of story.variations.entries()) {
  2060 |     const anchor = page.locator(".psb-variation-anchor-link").nth(variationIndex);
  2061 |     const variationBlock = anchor.locator(
  2062 |       "xpath=ancestor::*[contains(concat(' ', normalize-space(@class), ' '), ' psb-variation-block ')][1]",
  2063 |     );
  2064 | 
  2065 |     if ("overlayInteraction" in variation) {
  2066 |       const interaction = variation.overlayInteraction;
  2067 |       const trigger = variationBlock.getByRole("button", { name: interaction.triggerName, exact: true });
  2068 |       await expect(trigger, `${variation.id} has its own production trigger`).toBeVisible();
  2069 | 
  2070 |       if (interaction.kind === "tooltip") {
  2071 |         const relationship = trigger.locator(
  2072 |           "xpath=ancestor::*[contains(concat(' ', normalize-space(@class), ' '), ' tl-tooltip-trigger ')][1]",
  2073 |         );
  2074 |         await expect(relationship).toHaveAttribute("aria-describedby", interaction.describedBy);
  2075 |       } else {
  2076 |         if (interaction.kind === "popover") {
  2077 |           await expect(trigger).toHaveAttribute("aria-controls", variation.componentId);
  2078 |           await expect(trigger).toHaveAttribute("aria-haspopup", "dialog");
  2079 |         } else if (interaction.kind === "dropdown") {
  2080 |           await expect(trigger).toHaveAttribute("aria-haspopup", "menu");
  2081 |         } else {
  2082 |           await expect(trigger).toHaveAttribute("aria-controls", variation.componentId);
  2083 |         }
  2084 | 
  2085 |         await expect(trigger).toHaveAttribute("aria-expanded", "false");
  2086 |         if (interaction.open) {
  2087 |           await trigger.click();
  2088 |           await expect(trigger).toHaveAttribute("aria-expanded", "true");
  2089 |         }
  2090 |       }
  2091 |     }
  2092 | 
  2093 |     if ("absent" in variation && variation.absent) {
  2094 |       await expect(variationBlock.locator(".threadline-ui")).toHaveCount(1);
  2095 |       await expect(variationBlock.locator(".tl-pager"), `${variation.id} keeps the production zero-count omission`).toHaveCount(0);
  2096 |       componentProofs.push({
  2097 |         variationId: variation.id,
  2098 |         componentId: null,
  2099 |         role: null,
  2100 |         accessibleName: null,
  2101 |         renderedText: "",
  2102 |         state: variation.state,
  2103 |         fixture: variation.fixture,
  2104 |         disabled: false,
  2105 |         href: null,
  2106 |         elementTag: null,
  2107 |         modifierClass: null,
  2108 |       });
  2109 |       continue;
  2110 |     }
  2111 | 
  2112 |     const component =
  2113 |       "componentSelector" in variation
  2114 |         ? variationBlock.locator(variation.componentSelector)
```