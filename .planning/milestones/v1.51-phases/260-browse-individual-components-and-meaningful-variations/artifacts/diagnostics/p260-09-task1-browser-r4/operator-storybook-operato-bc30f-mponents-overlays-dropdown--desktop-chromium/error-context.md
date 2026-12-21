# Instructions

- Following Playwright test failed.
- Explain why, be concise, respect Playwright best practices.
- Provide a snippet of code with the fix, if possible.

# Test info

- Name: operator-storybook.spec.ts >> operator Storybook maintainer lane >> Phase260 focused component Dropdown (components/overlays/dropdown)
- Location: tests/operator-storybook.spec.ts:4622:3

# Error details

```
Error: expect(locator).toHaveAttribute(expected) failed

Locator:  locator('.psb-variation-anchor-link').nth(1).locator('xpath=ancestor::*[contains(concat(\' \', normalize-space(@class), \' \'), \' psb-variation-block \')][1]').getByRole('button', { name: 'Open export menu', exact: true })
Expected: "false"
Received: "true"
Timeout:  15000ms

Call log:
  - Expect "toHaveAttribute" with timeout 15000ms
  - waiting for locator('.psb-variation-anchor-link').nth(1).locator('xpath=ancestor::*[contains(concat(\' \', normalize-space(@class), \' \'), \' psb-variation-block \')][1]').getByRole('button', { name: 'Open export menu', exact: true })
    34 × locator resolved to <button type="button" aria-expanded="true" aria-haspopup="menu" id="dropdown-story-single-open-preview-button" phx-click-away="[["hide",{"time":180,"to":"#dropdown-story-single-open-preview-menu","transition":[["tl-rise-out"],["opacity-100","translate-y-0"],["opacity-0","translate-y-4"]]}],["set_attr",{"to":"#dropdown-story-single-open-preview-button","attr":["aria-expanded","false"]}]]" phx-click="[["toggle",{"time":180,"ins":[["tl-rise-in"],["opacity-0","translate-y-4"],["opacity-100","translate-y-0…>↵    Open export menu↵  </button>
       - unexpected value "true"

```

```yaml
- button "Open export menu" [expanded]
```

# Test source

```ts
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
  2014 |   await expect(docBody).toContainText(story.fixture);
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
> 2085 |         await expect(trigger).toHaveAttribute("aria-expanded", "false");
       |                               ^ Error: expect(locator).toHaveAttribute(expected) failed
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
  2115 |         : variationBlock.locator(`#${variation.componentId}`);
  2116 |     let semantic = component;
  2117 |     if ("componentSelector" in variation) {
  2118 |       semantic = page.getByRole(variation.role, { name: variation.name, exact: true });
  2119 |     } else if (
  2120 |       variation.role === "button" ||
  2121 |       variation.role === "link" ||
  2122 |       (variation.role === "img" && variation.name !== "")
  2123 |     ) {
  2124 |       semantic = page.getByRole(variation.role, { name: variation.name, exact: true });
  2125 |     }
  2126 |     await expect(component, `${variation.id} has one component instance`).toHaveCount(1);
  2127 |     const overlayVisible =
  2128 |       !("overlayInteraction" in variation) ||
  2129 |       variation.overlayInteraction.kind === "tooltip" ||
  2130 |       variation.overlayInteraction.open;
  2131 |     if (overlayVisible) await expect(semantic, `${variation.id} keeps its accessible name`).toHaveCount(1);
  2132 |     else await expect(semantic, `${variation.id} remains closed before activation`).toHaveCount(0);
  2133 |     const emptyResponsiveTable =
  2134 |       "dataTable" in variation && variation.dataTable.rows.length === 0 && width < 1280;
  2135 |     if (emptyResponsiveTable || !overlayVisible) await expect(component).toBeAttached();
  2136 |     else await expect(semantic).toBeVisible();
  2137 |     if ("componentId" in variation) await expect(component).toHaveAttribute("id", variation.componentId);
  2138 |     if ("textParts" in variation) {
  2139 |       const children = component.locator(":scope > *");
  2140 |       await expect(children).toHaveCount(variation.textParts.length);
  2141 |       for (const [index, text] of variation.textParts.entries()) {
  2142 |         await expect(children.nth(index)).toHaveText(text);
  2143 |       }
  2144 |     } else if ("text" in variation) {
  2145 |       await expect(component).toHaveText(variation.text);
  2146 |     }
  2147 |     if ("textIncludes" in variation) {
  2148 |       for (const text of variation.textIncludes) await expect(component).toContainText(text);
  2149 |     }
  2150 |     if ("overlayInteraction" in variation && variation.overlayInteraction.kind === "tooltip") {
  2151 |       await expect(component).toHaveAttribute("role", "tooltip");
  2152 |       await expect(component).toBeVisible();
  2153 |     }
  2154 |     if ("overlayInteraction" in variation && variation.overlayInteraction.kind === "popover") {
  2155 |       await expect(component).toHaveAttribute("role", "dialog");
  2156 |       await expect(component).toHaveAttribute("aria-labelledby", `${variation.componentId}-trigger`);
  2157 |       if (variation.overlayInteraction.open) await expect(component).toBeVisible();
  2158 |       else await expect(component).toBeHidden();
  2159 |     }
  2160 |     if ("overlayInteraction" in variation && variation.overlayInteraction.kind === "dropdown") {
  2161 |       await expect(component).toHaveAttribute("role", "menu");
  2162 |       await expect(component).toHaveAttribute("aria-labelledby", `${variation.componentId.replace(/-menu$/, "")}-button`);
  2163 |       if (variation.overlayInteraction.open) await expect(component).toBeVisible();
  2164 |       else await expect(component).toBeHidden();
  2165 |       if ("menuItems" in variation) {
  2166 |         const menuItems = component.locator('[role="menuitem"]');
  2167 |         await expect(menuItems).toHaveCount(variation.menuItems.length);
  2168 |         for (const [index, text] of variation.menuItems.entries()) {
  2169 |           await expect(menuItems.nth(index)).toHaveText(text);
  2170 |           await expect(menuItems.nth(index)).toHaveAttribute("aria-disabled", "true");
  2171 |           await expect(menuItems.nth(index)).not.toHaveAttribute("href");
  2172 |         }
  2173 |       }
  2174 |     }
  2175 |     if ("overlayInteraction" in variation && variation.overlayInteraction.kind !== "tooltip") {
  2176 |       const panelBox = await component.boundingBox();
  2177 |       if (variation.overlayInteraction.open) {
  2178 |         expect(panelBox, `${variation.id} open panel has geometry at ${width}px`).not.toBeNull();
  2179 |         expect(panelBox!.x, `${variation.id} stays within the viewport at ${width}px`).toBeGreaterThanOrEqual(-1);
  2180 |         expect(panelBox!.x + panelBox!.width, `${variation.id} stays within the viewport at ${width}px`).toBeLessThanOrEqual(width + 1);
  2181 |         const panelOverflow = await component.evaluate((element) => ({
  2182 |           clientWidth: (element as HTMLElement).clientWidth,
  2183 |           scrollWidth: (element as HTMLElement).scrollWidth,
  2184 |         }));
  2185 |         expect(panelOverflow.scrollWidth, `${variation.id} content fits its panel at ${width}px: ${JSON.stringify(panelOverflow)}`).toBeLessThanOrEqual(panelOverflow.clientWidth + 1);
```