# Instructions

- Following Playwright test failed.
- Explain why, be concise, respect Playwright best practices.
- Provide a snippet of code with the fix, if possible.

# Test info

- Name: operator-storybook.spec.ts >> operator Storybook maintainer lane >> Phase260 focused component Accordion (components/overlays/accordion)
- Location: tests/operator-storybook.spec.ts:4753:3

# Error details

```
Error: collapsed remains closed before activation

expect(locator).toHaveCount(expected) failed

Locator:  getByRole('region', { name: 'Show Audit Action details', exact: true })
Expected: 0
Received: 1
Timeout:  15000ms

Call log:
  - collapsed remains closed before activation with timeout 15000ms
  - waiting for getByRole('region', { name: 'Show Audit Action details', exact: true })
    34 × locator resolved to 1 element
       - unexpected value "1"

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
        - button "" [active] [ref=e7] [cursor=pointer]:
          - generic [ref=e8]:
            - text: 
            - generic [ref=e9]: 
          - text:    
      - button "" [ref=e11] [cursor=pointer]:
        - generic [ref=e12]: 
      - navigation [ref=e13] [cursor=pointer]:
        - generic [ref=e15]: 
        - generic [ref=e16]: Components
        - generic [ref=e17]: 
        - generic [ref=e18]: Overlays
        - generic [ref=e19]: 
        - generic [ref=e20]: Accordion
    - text:                                                                                                                                     
    - generic [ref=e22]:
      - generic [ref=e23]:
        - generic [ref=e24]:
          - heading "Accordion" [level=2] [ref=e25]
          - generic [ref=e26]:
            - combobox [ref=e28]:
              - option "Stories" [selected]
              - option "Playground"
              - option "Source"
            - text:   
        - paragraph [ref=e30]: Accordion component variations
        - generic [ref=e31]:
          - text: 
          - generic [ref=e32] [cursor=pointer]:
            - generic [ref=e33]: 
            - text: Read less
          - generic [ref=e35]:
            - paragraph [ref=e36]:
              - text: These variations render the production
              - code [ref=e37]: UI.Overlay.accordion/1
              - text: with its button, region,
              - code [ref=e38]: aria-controls
              - text: ", and"
              - code [ref=e39]: aria-expanded
              - text: relationship.
            - paragraph [ref=e40]:
              - text: "Fixture provenance: Audit Action context and the shared"
              - code [ref=e41]: long_string
              - text: sample. The local preview shows the component's disclosure behavior; it does not establish persisted host state or mounted navigation.
      - generic [ref=e42]:
        - generic [ref=e43]:
          - generic [ref=e44]:
            - link "Audit Action details start collapsed with their region connected to the trigger." [ref=e45] [cursor=pointer]:
              - /url: "#collapsed"
              - text:  Audit Action details start collapsed with their region connected to the trigger.
            - text: 
          - paragraph [ref=e47]: Click the production button to inspect the local disclosure; no host state is persisted.
          - heading "Show Audit Action details" [level=3] [ref=e53]:
            - button "Show Audit Action details" [ref=e54]
          - generic [ref=e55]:
            - text: 
            - generic [ref=e56]: <.threadline_preview theme="dark"> <.accordion id="accordion-story-single-collapsed" title="Show Audit Action details"> Actor, intent, and correlation details are grouped with the Audit Action. </.accordion> </.threadline_preview>
        - generic [ref=e57]:
          - generic [ref=e58]:
            - link "The same Audit Action detail region can be opened from its trigger." [ref=e59] [cursor=pointer]:
              - /url: "#expanded"
              - text:  The same Audit Action detail region can be opened from its trigger.
            - text: 
          - paragraph [ref=e61]:
            - text: The rendered
            - code [ref=e62]: aria-expanded
            - text: state follows the production local toggle only.
          - generic [ref=e67]:
            - heading "Show Audit Action details" [level=3] [ref=e68]:
              - button "Show Audit Action details" [expanded] [ref=e69]
            - region "Show Audit Action details" [ref=e70]: "Actor: support.operator@example.invalid. Intent: ticket.reopened. Correlation: ticket:4521."
          - generic [ref=e71]:
            - text: 
            - generic [ref=e72]: "<.threadline_preview theme=\"dark\"> <.accordion id=\"accordion-story-single-expanded\" title=\"Show Audit Action details\"> Actor: support.operator@example.invalid. Intent: ticket.reopened. Correlation: ticket:4521. </.accordion> </.threadline_preview>"
        - generic [ref=e73]:
          - generic [ref=e74]:
            - link "A long audit context title wraps while the disclosure trigger remains available." [ref=e75] [cursor=pointer]:
              - /url: "#long-title"
              - text:  A long audit context title wraps while the disclosure trigger remains available.
            - text: 
          - paragraph [ref=e77]: Uses the shared long_string fixture as the trigger title; the detail content remains static.
          - generic [ref=e82]:
            - heading "Audit Transaction retained 147 Audit Changes after a support operator reopened the incident and requested an Evidence export for a second reviewer." [level=3] [ref=e83]:
              - button "Audit Transaction retained 147 Audit Changes after a support operator reopened the incident and requested an Evidence export for a second reviewer." [expanded] [ref=e84]
            - region "Audit Transaction retained 147 Audit Changes after a support operator reopened the incident and requested an Evidence export for a second reviewer." [ref=e85]: The complete long Audit Action context remains available inside this region.
          - generic [ref=e86]:
            - text: 
            - generic [ref=e87]: <.threadline_preview theme="dark"> <.accordion id="accordion-story-single-long-title" title="Audit Transaction retained 147 Audit Changes after a support operator reopened the incident and requested an Evidence export for a second reviewer." > The complete long Audit Action context remains available inside this region. </.accordion> </.threadline_preview>
```

# Test source

```ts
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
  2171 |         role: null,
  2172 |         accessibleName: null,
  2173 |         renderedText: "",
  2174 |         state: variation.state,
  2175 |         fixture: variation.fixture,
  2176 |         disabled: false,
  2177 |         href: null,
  2178 |         elementTag: null,
  2179 |         modifierClass: null,
  2180 |       });
  2181 |       continue;
  2182 |     }
  2183 |
  2184 |     const component =
  2185 |       "componentSelector" in variation
  2186 |         ? variationBlock.locator(variation.componentSelector)
  2187 |         : variationBlock.locator(`#${variation.componentId}`);
  2188 |     let semantic = component;
  2189 |     if ("componentSelector" in variation) {
  2190 |       semantic = page.getByRole(variation.role, { name: variation.name, exact: true });
  2191 |     } else if (
  2192 |       variation.role === "button" ||
  2193 |       variation.role === "link" ||
  2194 |       (variation.role === "img" && variation.name !== "")
  2195 |     ) {
  2196 |       semantic = page.getByRole(variation.role, { name: variation.name, exact: true });
  2197 |     }
  2198 |     const closedModalOrDrawer =
  2199 |       "overlayInteraction" in variation &&
  2200 |       (variation.overlayInteraction.kind === "modal" || variation.overlayInteraction.kind === "drawer") &&
  2201 |       !variation.overlayInteraction.open;
  2202 |     if (closedModalOrDrawer) {
  2203 |       await expect(component, `${variation.id} starts without mounting an overlay layer`).toHaveCount(0);
  2204 |       await expect(semantic, `${variation.id} starts without a visible dialog`).toHaveCount(0);
  2205 |       componentProofs.push({
  2206 |         variationId: variation.id,
  2207 |         componentId: null,
  2208 |         role: variation.role,
  2209 |         accessibleName: variation.name,
  2210 |         renderedText: "",
  2211 |         state: variation.state,
  2212 |         fixture: variation.fixture,
  2213 |         disabled: false,
  2214 |         href: null,
  2215 |         elementTag: null,
  2216 |         modifierClass: null,
  2217 |       });
  2218 |       continue;
  2219 |     }
  2220 |     await expect(component, `${variation.id} has one component instance`).toHaveCount(1);
  2221 |     const overlayVisible =
  2222 |       !("overlayInteraction" in variation) ||
  2223 |       variation.overlayInteraction.kind === "tooltip" ||
  2224 |       variation.overlayInteraction.open;
  2225 |     if (overlayVisible) await expect(semantic, `${variation.id} keeps its accessible name`).toHaveCount(1);
> 2226 |     else await expect(semantic, `${variation.id} remains closed before activation`).toHaveCount(0);
       |                                                                                     ^ Error: collapsed remains closed before activation
  2227 |     const emptyResponsiveTable =
  2228 |       "dataTable" in variation && variation.dataTable.rows.length === 0 && width < 1280;
  2229 |     if (emptyResponsiveTable || !overlayVisible) await expect(component).toBeAttached();
  2230 |     else await expect(semantic).toBeVisible();
  2231 |     if ("componentId" in variation) await expect(component).toHaveAttribute("id", variation.componentId);
  2232 |     if ("textParts" in variation) {
  2233 |       const children = component.locator(":scope > *");
  2234 |       await expect(children).toHaveCount(variation.textParts.length);
  2235 |       for (const [index, text] of variation.textParts.entries()) {
  2236 |         await expect(children.nth(index)).toHaveText(text);
  2237 |       }
  2238 |     } else if ("text" in variation) {
  2239 |       await expect(component).toHaveText(variation.text);
  2240 |     }
  2241 |     if ("textIncludes" in variation) {
  2242 |       for (const text of variation.textIncludes) await expect(component).toContainText(text);
  2243 |     }
  2244 |     if ("overlayInteraction" in variation && variation.overlayInteraction.kind === "tooltip") {
  2245 |       await expect(component).toHaveAttribute("role", "tooltip");
  2246 |       await expect(component).toHaveAttribute("id", variation.overlayInteraction.describedBy);
  2247 |       await expect(component).toBeVisible();
  2248 |     }
  2249 |     if ("overlayInteraction" in variation && variation.overlayInteraction.kind === "popover") {
  2250 |       await expect(component).toHaveAttribute("role", "dialog");
  2251 |       await expect(component).toHaveAttribute("aria-labelledby", `${variation.componentId}-trigger`);
  2252 |       if (variation.overlayInteraction.open) await expect(component).toBeVisible();
  2253 |       else await expect(component).toBeHidden();
  2254 |     }
  2255 |     if ("overlayInteraction" in variation && variation.overlayInteraction.kind === "dropdown") {
  2256 |       await expect(component).toHaveAttribute("role", "menu");
  2257 |       await expect(component).toHaveAttribute("aria-labelledby", `${variation.componentId.replace(/-menu$/, "")}-button`);
  2258 |       if (variation.overlayInteraction.open) await expect(component).toBeVisible();
  2259 |       else await expect(component).toBeHidden();
  2260 |       if ("menuItems" in variation) {
  2261 |         const menuItems = component.locator('[role="menuitem"]');
  2262 |         await expect(menuItems).toHaveCount(variation.menuItems.length);
  2263 |         for (const [index, text] of variation.menuItems.entries()) {
  2264 |           await expect(menuItems.nth(index)).toHaveText(text);
  2265 |           await expect(menuItems.nth(index)).toHaveAttribute("aria-disabled", "true");
  2266 |           await expect(menuItems.nth(index)).not.toHaveAttribute("href");
  2267 |         }
  2268 |       }
  2269 |     }
  2270 |     if ("overlayInteraction" in variation && variation.overlayInteraction.kind === "accordion") {
  2271 |       await expect(component).toHaveAttribute("role", "region");
  2272 |       await expect(component).toHaveAttribute(
  2273 |         "aria-labelledby",
  2274 |         `${variation.componentId.replace(/-content$/, "")}-button`,
  2275 |       );
  2276 |       const trigger = variationBlock.getByRole("button", {
  2277 |         name: variation.overlayInteraction.triggerName,
  2278 |         exact: true,
  2279 |       });
  2280 |       await expect(trigger).toHaveAttribute("aria-expanded", String(variation.overlayInteraction.expanded));
  2281 |       if (variation.overlayInteraction.open) await expect(component).toBeVisible();
  2282 |       else await expect(component).toBeHidden();
  2283 |     }
  2284 |     if (
  2285 |       "overlayInteraction" in variation &&
  2286 |       (variation.overlayInteraction.kind === "modal" || variation.overlayInteraction.kind === "drawer")
  2287 |     ) {
  2288 |       const dialog = component.locator('[role="dialog"]');
  2289 |       await expect(dialog).toHaveAttribute("aria-modal", "true");
  2290 |       await expect(dialog.getByRole("heading", { name: variation.name, exact: true })).toBeVisible();
  2291 |     }
  2292 |     if ("overlayInteraction" in variation && variation.overlayInteraction.kind !== "tooltip") {
  2293 |       const panelBox = await component.boundingBox();
  2294 |       if (variation.overlayInteraction.open) {
  2295 |         expect(panelBox, `${variation.id} open panel has geometry at ${width}px`).not.toBeNull();
  2296 |         expect(panelBox!.x, `${variation.id} stays within the viewport at ${width}px`).toBeGreaterThanOrEqual(-1);
  2297 |         expect(panelBox!.x + panelBox!.width, `${variation.id} stays within the viewport at ${width}px`).toBeLessThanOrEqual(width + 1);
  2298 |         const panelOverflow = await component.evaluate((element) => ({
  2299 |           clientWidth: (element as HTMLElement).clientWidth,
  2300 |           scrollWidth: (element as HTMLElement).scrollWidth,
  2301 |         }));
  2302 |         expect(panelOverflow.scrollWidth, `${variation.id} content fits its panel at ${width}px: ${JSON.stringify(panelOverflow)}`).toBeLessThanOrEqual(panelOverflow.clientWidth + 1);
  2303 |       }
  2304 |     }
  2305 |     if ("codeText" in variation) await expect(component.locator("code")).toHaveText(variation.codeText);
  2306 |     if ("referenceValue" in variation) {
  2307 |       const reference = component.locator(".tl-secondary-ref");
  2308 |       await expect(reference).toHaveAttribute("title", variation.referenceValue);
  2309 |       await expect(reference).toHaveAttribute("data-tl-copy", variation.referenceValue);
  2310 |     }
  2311 |     if ("copyLabel" in variation) {
  2312 |       await expect(component.getByRole("button", { name: variation.copyLabel, exact: true })).toBeVisible();
  2313 |     }
  2314 |     if ("fullValue" in variation) {
  2315 |       const variationBlock = page.locator(".psb-variation-block").filter({ has: component }).first();
  2316 |       await expect(variationBlock.locator(".tl-full-value summary")).toHaveText(
  2317 |         "Show full long audit change reference",
  2318 |       );
  2319 |       await expect(variationBlock.locator(".tl-full-value code")).toHaveText(variation.fullValue);
  2320 |     }
  2321 |     if ("elementTag" in variation) {
  2322 |       expect(await component.evaluate((element) => element.tagName.toLowerCase())).toBe(variation.elementTag.toLowerCase());
  2323 |     }
  2324 |     if ("labelTarget" in variation) {
  2325 |       await expect(component).toHaveAttribute("for", variation.labelTarget);
  2326 |       const target = variationBlock.locator(`#${variation.labelTarget}`);
```