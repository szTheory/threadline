# Instructions

- Following Playwright test failed.
- Explain why, be concise, respect Playwright best practices.
- Provide a snippet of code with the fix, if possible.

# Test info

- Name: operator-storybook.spec.ts >> operator Storybook maintainer lane >> Phase260 focused component Tooltip (components/overlays/tooltip)
- Location: tests/operator-storybook.spec.ts:4622:3

# Error details

```
Error: closed keeps its accessible name

expect(locator).toHaveCount(expected) failed

Locator:  getByRole('tooltip', { name: '', exact: true })
Expected: 1
Received: 0
Timeout:  15000ms

Call log:
  - closed keeps its accessible name with timeout 15000ms
  - waiting for getByRole('tooltip', { name: '', exact: true })
    34 × locator resolved to 0 elements
       - unexpected value "0"

```

# Page snapshot

```yaml
- generic:
  - generic:
    - banner [ref=e1]:
      - generic [ref=e2]:
        - link " Live Storybook" [ref=e4] [cursor=pointer]:
          - /url: /dev/storybook
          - generic [ref=e5]: 
          - text: Live Storybook
        - button "" [active] [ref=e7] [cursor=pointer]:
          - generic [ref=e8]:
            - generic [ref=e9]: 
            - text: 
          - text:    
      - button "" [ref=e11] [cursor=pointer]:
        - generic [ref=e12]: 
      - navigation [ref=e13] [cursor=pointer]:
        - generic [ref=e15]: 
        - generic [ref=e16]: Components
        - generic [ref=e17]: 
        - generic [ref=e18]: Overlays
        - generic [ref=e19]: 
        - generic [ref=e20]: Tooltip
    - text:                                                                                                                                   
    - generic [ref=e22]:
      - generic [ref=e23]:
        - generic [ref=e24]:
          - heading "Tooltip" [level=2] [ref=e25]
          - generic [ref=e26]:
            - combobox [ref=e28]:
              - option "Stories" [selected]
              - option "Playground"
              - option "Source"
            - text:   
        - paragraph [ref=e30]: Tooltip component variations
        - generic [ref=e31]:
          - text: 
          - generic [ref=e32] [cursor=pointer]:
            - generic [ref=e33]: 
            - text: Read less
          - generic [ref=e35]:
            - paragraph [ref=e36]:
              - text: These variations render the production
              - code [ref=e37]: UI.Overlay.tooltip/1
              - text: with a trigger connected to a
              - code [ref=e38]: role=tooltip
              - text: node by
              - code [ref=e39]: aria-describedby
              - text: .
            - paragraph [ref=e40]:
              - text: "Fixture provenance: a reconnecting-source explanation and the shared"
              - code [ref=e41]: long_string
              - text: and
              - code [ref=e42]: non_ascii
              - text: samples. The renderer always emits its tooltip node and exposes no open/close control; the variations inspect content and association, not a hidden or interactive state.
      - generic [ref=e43]:
        - generic [ref=e44]:
          - generic [ref=e45]:
            - link "Short help text connected to its trigger." [ref=e46] [cursor=pointer]:
              - /url: "#closed"
              - text:  Short help text connected to its trigger.
            - text: 
          - paragraph [ref=e48]: The production renderer always emits the tooltip node; this is not a closed-state interaction demo.
          - generic [ref=e53]:
            - button "Why disabled?" [ref=e55] [cursor=pointer]
            - tooltip "Refresh is disabled while the source is reconnecting." [ref=e56]
          - generic [ref=e57]:
            - text: 
            - generic [ref=e58]: <.threadline_preview theme="dark"> <.tooltip id="tooltip-story-single-closed"> <:trigger><button type="button" class="tl-button tl-button--secondary">Why disabled?</button></:trigger> Refresh is disabled while the source is reconnecting. </.tooltip> </.threadline_preview>
        - generic [ref=e59]:
          - generic [ref=e60]:
            - link "A static tooltip content preview with the same trigger relationship." [ref=e61] [cursor=pointer]:
              - /url: "#open-preview"
              - text:  A static tooltip content preview with the same trigger relationship.
            - text: 
          - paragraph [ref=e63]: UI.Overlay.tooltip/1 has no open-state API; this variation shows its rendered content and association only.
          - generic [ref=e68]:
            - button "Inspect refresh status" [ref=e70] [cursor=pointer]
            - tooltip "The source is reconnecting; refresh is unavailable until it returns." [ref=e71]
          - generic [ref=e72]:
            - text: 
            - generic [ref=e73]: <.threadline_preview theme="dark"> <.tooltip id="tooltip-story-single-open-preview"> <:trigger><button type="button" class="tl-button tl-button--secondary">Inspect refresh status</button></:trigger> The source is reconnecting; refresh is unavailable until it returns. </.tooltip> </.threadline_preview>
        - generic [ref=e74]:
          - generic [ref=e75]:
            - link "Long audit context and non-ASCII content remain associated with the trigger." [ref=e76] [cursor=pointer]:
              - /url: "#long-content"
              - text:  Long audit context and non-ASCII content remain associated with the trigger.
            - text: 
          - paragraph [ref=e78]: Uses shared stress samples; the static component does not establish mounted focus behavior.
          - generic [ref=e83]:
            - button "Audit context" [ref=e85] [cursor=pointer]
            - tooltip "Audit Transaction retained 147 Audit Changes after a support operator reopened the incident and requested an Evidence export for a second reviewer. Actor Zoe Nunez compared subject 東京-42 and reason Revision reçue à 09:45." [ref=e86]
          - generic [ref=e87]:
            - text: 
            - generic [ref=e88]: <.threadline_preview theme="dark"> <.tooltip id="tooltip-story-single-long-content"> <:trigger><button type="button" class="tl-button tl-button--secondary">Audit context</button></:trigger> Audit Transaction retained 147 Audit Changes after a support operator reopened the incident and requested an Evidence export for a second reviewer. Actor Zoe Nunez compared subject 東京-42 and reason Revision reçue à 09:45. </.tooltip> </.threadline_preview>
```

# Test source

```ts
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
> 2131 |     if (overlayVisible) await expect(semantic, `${variation.id} keeps its accessible name`).toHaveCount(1);
       |                                                                                             ^ Error: closed keeps its accessible name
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
  2186 |       }
  2187 |     }
  2188 |     if ("codeText" in variation) await expect(component.locator("code")).toHaveText(variation.codeText);
  2189 |     if ("referenceValue" in variation) {
  2190 |       const reference = component.locator(".tl-secondary-ref");
  2191 |       await expect(reference).toHaveAttribute("title", variation.referenceValue);
  2192 |       await expect(reference).toHaveAttribute("data-tl-copy", variation.referenceValue);
  2193 |     }
  2194 |     if ("copyLabel" in variation) {
  2195 |       await expect(component.getByRole("button", { name: variation.copyLabel, exact: true })).toBeVisible();
  2196 |     }
  2197 |     if ("fullValue" in variation) {
  2198 |       const variationBlock = page.locator(".psb-variation-block").filter({ has: component }).first();
  2199 |       await expect(variationBlock.locator(".tl-full-value summary")).toHaveText(
  2200 |         "Show full long audit change reference",
  2201 |       );
  2202 |       await expect(variationBlock.locator(".tl-full-value code")).toHaveText(variation.fullValue);
  2203 |     }
  2204 |     if ("elementTag" in variation) {
  2205 |       expect(await component.evaluate((element) => element.tagName.toLowerCase())).toBe(variation.elementTag.toLowerCase());
  2206 |     }
  2207 |     if ("labelTarget" in variation) {
  2208 |       await expect(component).toHaveAttribute("for", variation.labelTarget);
  2209 |       const target = variationBlock.locator(`#${variation.labelTarget}`);
  2210 |       await expect(target).toHaveCount(1);
  2211 |       await expect(target).toHaveAttribute("type", "text");
  2212 |     }
  2213 |     if ("describedControl" in variation) {
  2214 |       await expect(component).toHaveAttribute("id", variation.componentId);
  2215 |       const control = variationBlock.locator(`#${variation.describedControl}`);
  2216 |       await expect(control).toHaveCount(1);
  2217 |       await expect(control).toHaveAttribute("aria-describedby", variation.componentId);
  2218 |     }
  2219 |     if ("formControl" in variation) {
  2220 |       const control = variationBlock.getByRole(variation.formControl.role, {
  2221 |         name: variation.formControl.label,
  2222 |         exact: true,
  2223 |       });
  2224 |       if ("type" in variation.formControl) {
  2225 |         await expect(control).toHaveAttribute("type", variation.formControl.type);
  2226 |       }
  2227 |       await expect(control).toHaveValue(variation.formControl.value);
  2228 |       if ("checked" in variation.formControl) {
  2229 |         if (variation.formControl.checked) await expect(control).toBeChecked();
  2230 |         else await expect(control).not.toBeChecked();
  2231 |       }
```