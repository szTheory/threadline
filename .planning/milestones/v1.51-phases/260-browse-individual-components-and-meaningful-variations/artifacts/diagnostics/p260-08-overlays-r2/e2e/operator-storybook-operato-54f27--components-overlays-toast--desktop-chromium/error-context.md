# Instructions

- Following Playwright test failed.
- Explain why, be concise, respect Playwright best practices.
- Provide a snippet of code with the fix, if possible.

# Test info

- Name: operator-storybook.spec.ts >> operator Storybook maintainer lane >> Phase260 focused component Toast (components/overlays/toast)
- Location: tests/operator-storybook.spec.ts:4458:3

# Error details

```
Error: expect(received).toBeGreaterThanOrEqual(expected)

Expected: >= 159
Received:    85.953125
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
        - generic [ref=e20]: Toast
    - text:                                                                                                                             
    - generic [ref=e22]:
      - generic [ref=e23]:
        - generic [ref=e24]:
          - heading "Toast" [level=2] [ref=e25]
          - generic [ref=e26]:
            - combobox [ref=e28]:
              - option "Stories" [selected]
              - option "Playground"
              - option "Source"
            - text:   
        - paragraph [ref=e30]: Toast component variations
        - generic [ref=e31]:
          - text: 
          - generic [ref=e32] [cursor=pointer]:
            - generic [ref=e33]: 
            - text: Read less
          - generic [ref=e35]:
            - paragraph [ref=e36]:
              - text: These variations render the production
              - code [ref=e37]: UI.Overlay.toast/1
              - text: with info, warning, error, and long-message content. The warning retains the fixture's exact stale timestamp.
            - paragraph [ref=e38]:
              - text: "Fixture provenance:"
              - code [ref=e39]: Fixtures.sample("stale")
              - text: and
              - code [ref=e40]: Fixtures.sample("long_string")
              - text: . The preview container establishes a local containing block for the fixed toast so it stays within this story's sample. The Close control dismisses only the local preview; it does not establish a host notification or lifecycle.
      - generic [ref=e41]:
        - generic [ref=e42]:
          - generic [ref=e43]:
            - link "Informational toast confirming an audit action is ready." [ref=e44] [cursor=pointer]:
              - /url: "#info"
              - text:  Informational toast confirming an audit action is ready.
            - text: 
          - paragraph [ref=e46]: Static sample; it does not follow a mounted operation or action result.
          - alert [ref=e49]:
            - generic [ref=e50]: Audit action ready
            - generic [ref=e51]: The audit transaction is ready to review.
            - button "Close" [ref=e52]: ×
          - generic [ref=e53]:
            - text: 
            - generic [ref=e54]: "<.threadline_preview theme=\"dark\" style=\"transform: translateZ(0); min-height: 16rem;\"> <.toast id=\"toast-story-single-info\" title=\"Audit action ready\" kind=\"info\"> The audit transaction is ready to review. </.toast> </.threadline_preview>"
        - generic [ref=e55]:
          - generic [ref=e56]:
            - link "Warning toast for a stale Timeline refresh." [ref=e57] [cursor=pointer]:
              - /url: "#warning"
              - text:  Warning toast for a stale Timeline refresh.
            - text: 
          - paragraph [ref=e59]: Uses the stale fixture's exact UTC timestamp; no refresh request runs here.
          - alert [ref=e62]:
            - generic [ref=e63]: Timeline stale
            - generic [ref=e64]: Could not refresh - showing last known Timeline entries from 2026-06-27 01:12:00Z. Retry.
            - button "Close" [ref=e65]: ×
          - generic [ref=e66]:
            - text: 
            - generic [ref=e67]: "<.threadline_preview theme=\"dark\" style=\"transform: translateZ(0); min-height: 16rem;\"> <.toast id=\"toast-story-single-warning\" title=\"Timeline stale\" kind=\"warning\"> Could not refresh - showing last known Timeline entries from 2026-06-27 01:12:00Z. Retry. </.toast> </.threadline_preview>"
        - generic [ref=e68]:
          - generic [ref=e69]:
            - link "Error toast with a clear retry and logging next step." [ref=e70] [cursor=pointer]:
              - /url: "#error"
              - text:  Error toast with a clear retry and logging next step.
            - text: 
          - paragraph [ref=e72]: Static error content; the retry guidance does not trigger a host request.
          - alert [ref=e75]:
            - generic [ref=e76]: Export failed
            - generic [ref=e77]: The Evidence export could not be prepared. Retry, then check operator logs.
            - button "Close" [ref=e78]: ×
          - generic [ref=e79]:
            - text: 
            - generic [ref=e80]: "<.threadline_preview theme=\"dark\" style=\"transform: translateZ(0); min-height: 16rem;\"> <.toast id=\"toast-story-single-error\" title=\"Export failed\" kind=\"error\"> The Evidence export could not be prepared. Retry, then check operator logs. </.toast> </.threadline_preview>"
        - generic [ref=e81]:
          - generic [ref=e82]:
            - link "Long audit summary wraps inside the contained fixed toast." [ref=e83] [cursor=pointer]:
              - /url: "#long-message"
              - text:  Long audit summary wraps inside the contained fixed toast.
            - text: 
          - paragraph [ref=e85]: Uses the complete long_string fixture to check narrow preview wrapping.
          - alert [ref=e88]:
            - generic [ref=e89]: Audit context
            - generic [ref=e90]: Audit Transaction retained 147 Audit Changes after a support operator reopened the incident and requested an Evidence export for a second reviewer.
            - button "Close" [ref=e91]: ×
          - generic [ref=e92]:
            - text: 
            - generic [ref=e93]: "<.threadline_preview theme=\"dark\" style=\"transform: translateZ(0); min-height: 16rem;\"> <.toast id=\"toast-story-single-long-message\" title=\"Audit context\" kind=\"info\"> Audit Transaction retained 147 Audit Changes after a support operator reopened the incident and requested an Evidence export for a second reviewer. </.toast> </.threadline_preview>"
```

# Test source

```ts
  2158 |         await expect(cells).toHaveCount(variation.dataTable.headers.length);
  2159 | 
  2160 |         for (const [cellIndex, expectedText] of expectedRow.cells.entries()) {
  2161 |           const cell = cells.nth(cellIndex);
  2162 |           await expect(cell).toHaveAttribute("data-label", variation.dataTable.headers[cellIndex]);
  2163 |           await expect(cell).toHaveText(expectedText);
  2164 |         }
  2165 |       }
  2166 |     }
  2167 |     if ("dataPanel" in variation) {
  2168 |       await expect(component).toHaveAttribute("data-state", variation.dataPanel.state);
  2169 |       const panel = component.locator(
  2170 |         "xpath=ancestor::section[contains(concat(' ', normalize-space(@class), ' '), ' tl-data-panel ')][1]",
  2171 |       );
  2172 |       await expect(panel).toHaveCount(1);
  2173 |       const dataContent = panel.locator(".tl-kv");
  2174 |       const pager = panel.locator(".tl-data-panel__pager .tl-pager");
  2175 |       if (variation.dataPanel.hasData) await expect(dataContent).toBeVisible();
  2176 |       else await expect(dataContent).toHaveCount(0);
  2177 |       if (variation.dataPanel.hasPager) await expect(pager).toBeVisible();
  2178 |       else await expect(pager).toHaveCount(0);
  2179 |       if ("busy" in variation.dataPanel) {
  2180 |         await expect(component.getByRole("status")).toHaveAttribute("aria-busy", "true");
  2181 |       }
  2182 |       if (variation.dataPanel.state === "empty") await expect(component.getByRole("status")).toBeVisible();
  2183 |       if ("alert" in variation.dataPanel) await expect(component.getByRole("alert")).toBeVisible();
  2184 |       if ("stale" in variation.dataPanel) {
  2185 |         await expect(panel.locator('.tl-alert--warning[role="status"]')).toHaveText(variation.dataPanel.stale);
  2186 |       }
  2187 |     }
  2188 |     if ("coverageHeading" in variation) {
  2189 |       await expect(component.locator(".tl-coverage-verdict__title")).toHaveText(variation.coverageHeading);
  2190 |       const counts = component.locator(".tl-coverage-verdict__count");
  2191 |       await expect(counts).toHaveCount(variation.coverageCounts.length);
  2192 |       for (const [index, expected] of variation.coverageCounts.entries()) {
  2193 |         const count = counts.nth(index);
  2194 |         await expect(count.locator("dt")).toHaveText(expected.label);
  2195 |         await expect(count.locator("dd")).toHaveText(expected.value);
  2196 |       }
  2197 |     }
  2198 |     if ("errorSummary" in variation) {
  2199 |       await expect(component).toHaveAttribute("aria-labelledby", `${variation.componentId}-title`);
  2200 |       await expect(component).toHaveAttribute("tabindex", "-1");
  2201 |       await expect(variationBlock.locator(`#${variation.componentId}-title`)).toHaveText(
  2202 |         variation.errorSummary.title,
  2203 |       );
  2204 |       const links = component.getByRole("link");
  2205 |       await expect(links).toHaveCount(variation.errorSummary.errors.length);
  2206 |       for (const expected of variation.errorSummary.errors) {
  2207 |         const link = component.getByRole("link", { name: expected.message, exact: true });
  2208 |         await expect(link).toHaveAttribute("href", `#${expected.target}`);
  2209 |         await expect(variationBlock.locator(`#${expected.target}`)).toHaveCount(1);
  2210 |       }
  2211 |     }
  2212 |     if ("groupSemantics" in variation) {
  2213 |       const group = variationBlock.getByRole("group", {
  2214 |         name: variation.groupSemantics.legend,
  2215 |         exact: true,
  2216 |       });
  2217 |       await expect(group).toHaveAttribute("id", variation.componentId);
  2218 |       await expect(group.locator("legend")).toHaveText(variation.groupSemantics.legend);
  2219 |       await expect(
  2220 |         group.getByRole("checkbox", { name: variation.groupSemantics.checkbox, exact: true }),
  2221 |       ).toBeVisible();
  2222 |     }
  2223 |     if ("radioOptions" in variation) {
  2224 |       await expect(component).toHaveAttribute("aria-label", variation.name);
  2225 |       const radios = component.getByRole("radio");
  2226 |       await expect(radios).toHaveCount(variation.radioOptions.length);
  2227 |       for (const option of variation.radioOptions) {
  2228 |         const radio = component.getByRole("radio", { name: option.label, exact: true });
  2229 |         await expect(radio).toHaveAttribute("id", option.id);
  2230 |         await expect(radio).toHaveAttribute("name", variation.radioName);
  2231 |         await expect(radio).toHaveValue(option.value);
  2232 |         if (option.checked) await expect(radio).toBeChecked();
  2233 |         else await expect(radio).not.toBeChecked();
  2234 |         if ("disabled" in option && option.disabled) await expect(radio).toBeDisabled();
  2235 |         else await expect(radio).toBeEnabled();
  2236 |       }
  2237 |     }
  2238 |     if ("modifierClass" in variation) {
  2239 |       expect(await component.getAttribute("class")).toContain(variation.modifierClass);
  2240 |     }
  2241 |     if (story.routeKey === "components/overlays/toast") {
  2242 |       const close = component.getByRole("button", { name: "Close", exact: true });
  2243 |       await expect(close, `${variation.id} keeps the production local close control`).toBeVisible();
  2244 |       const containment = await component.evaluate((element) => {
  2245 |         const preview = element.closest<HTMLElement>(".tl-storybook-preview");
  2246 |         const toastRect = element.getBoundingClientRect();
  2247 |         const previewRect = preview?.getBoundingClientRect();
  2248 |         return {
  2249 |           transform: preview ? getComputedStyle(preview).transform : "none",
  2250 |           toast: { left: toastRect.left, right: toastRect.right, top: toastRect.top, bottom: toastRect.bottom },
  2251 |           preview: previewRect
  2252 |             ? { left: previewRect.left, right: previewRect.right, top: previewRect.top, bottom: previewRect.bottom }
  2253 |             : null,
  2254 |         };
  2255 |       });
  2256 |       expect(containment.transform, "the fixed toast is contained by its own preview wrapper").not.toBe("none");
  2257 |       expect(containment.preview).not.toBeNull();
> 2258 |       expect(containment.toast.left).toBeGreaterThanOrEqual(containment.preview!.left - 1);
       |                                      ^ Error: expect(received).toBeGreaterThanOrEqual(expected)
  2259 |       expect(containment.toast.right).toBeLessThanOrEqual(containment.preview!.right + 1);
  2260 |       expect(containment.toast.top).toBeGreaterThanOrEqual(containment.preview!.top - 1);
  2261 |       expect(containment.toast.bottom).toBeLessThanOrEqual(containment.preview!.bottom + 1);
  2262 |     }
  2263 |     if ("lifecycleClass" in variation) {
  2264 |       const lifecycleRoot = component.locator("xpath=ancestor::*[@data-phx-main][1]");
  2265 |       await expect(lifecycleRoot).toHaveClass(new RegExp(`(?:^|\\s)${variation.lifecycleClass}(?:\\s|$)`));
  2266 |       await expect(component.locator(variation.visibleMessage)).toBeVisible();
  2267 |       await expect(component.locator(variation.hiddenMessage)).toBeHidden();
  2268 |     }
  2269 |     if (["alert", "search", "tablist", "group", "status"].includes(variation.role)) {
  2270 |       await expect(component).toHaveAttribute("role", variation.role);
  2271 |     }
  2272 |     if ("busy" in variation) {
  2273 |       await expect(component).toHaveAttribute("aria-busy", "true");
  2274 |     }
  2275 |     if ("focusableHeading" in variation && variation.focusableHeading) {
  2276 |       const heading = component.locator(".tl-empty__title");
  2277 |       await expect(heading).toHaveText("You do not have access to this audit data");
  2278 |       await expect(heading).toHaveAttribute("tabindex", "-1");
  2279 |       expect((await heading.getAttribute("id"))?.length).toBeGreaterThan(0);
  2280 |     }
  2281 |     if ("capabilityText" in variation) {
  2282 |       await expect(component.locator(".tl-empty__body code")).toHaveText(variation.capabilityText);
  2283 |     }
  2284 |     if ("decorativeIcon" in variation && variation.decorativeIcon) {
  2285 |       const icon = component.locator(":scope > .tl-empty__icon");
  2286 |       await expect(icon).toHaveCount(1);
  2287 |       await expect(icon).toHaveAttribute("aria-hidden", "true");
  2288 |       expect(await icon.locator("path").count()).toBeGreaterThan(0);
  2289 |     }
  2290 |     if ("tabSemantics" in variation) {
  2291 |       const tabs = component.getByRole("tab");
  2292 |       await expect(tabs).toHaveCount(variation.tabSemantics.length);
  2293 |       for (const expected of variation.tabSemantics) {
  2294 |         const tab = component.getByRole("tab", { name: expected.label, exact: true });
  2295 |         await expect(tab).toHaveAttribute("id", expected.id);
  2296 |         await expect(tab).toHaveAttribute("aria-controls", expected.controls);
  2297 |         await expect(tab).toHaveAttribute("aria-selected", String(expected.selected));
  2298 |         await expect(tab).toHaveAttribute("tabindex", expected.selected ? "0" : "-1");
  2299 |         await expect(tab).not.toHaveAttribute("phx-click");
  2300 | 
  2301 |         const panel = page.locator(`#${expected.controls}`);
  2302 |         await expect(panel, `${expected.label} has one matching panel`).toHaveCount(1);
  2303 |         await expect(panel).toHaveAttribute("role", "tabpanel");
  2304 |         await expect(panel).toHaveAttribute("aria-labelledby", expected.id);
  2305 |         await expect(panel).toContainText(expected.panelText);
  2306 |         if (expected.selected) await expect(panel).toBeVisible();
  2307 |         else await expect(panel).toBeHidden();
  2308 |       }
  2309 |     }
  2310 |     if ("ariaDisabled" in variation) {
  2311 |       await expect(component).toHaveAttribute("aria-disabled", String(variation.ariaDisabled));
  2312 |     }
  2313 |     if ("fieldValue" in variation && "fieldLabel" in variation) {
  2314 |       await expect(component.getByRole("textbox", { name: variation.fieldLabel, exact: true })).toHaveValue(
  2315 |         variation.fieldValue,
  2316 |       );
  2317 |     }
  2318 |     if ("disabledChildren" in variation) {
  2319 |       for (const child of variation.disabledChildren) {
  2320 |         await expect(component.getByRole(child.role, { name: child.name, exact: true })).toBeDisabled();
  2321 |       }
  2322 |     }
  2323 |     if ("segmentStates" in variation) {
  2324 |       const buttons = component.getByRole("button");
  2325 |       await expect(buttons).toHaveCount(variation.segmentStates.length);
  2326 |       for (const expected of variation.segmentStates) {
  2327 |         const button = component.getByRole("button", { name: expected.label, exact: true });
  2328 |         await expect(button).toHaveAttribute("type", "button");
  2329 |         await expect(button).toHaveAttribute("aria-pressed", String(expected.pressed));
  2330 |         await expect(button).not.toHaveAttribute("phx-click");
  2331 |       }
  2332 |     }
  2333 |     if (variation.role === "img") await expect(component).toHaveAttribute("alt", variation.name);
  2334 |     if ("imageAlt" in variation) await expect(component).toHaveAttribute("alt", variation.imageAlt);
  2335 |     if (variation.elementTag === "IMG") {
  2336 |       await expect.poll(() => component.evaluate((element) => element instanceof HTMLImageElement && element.complete && element.naturalWidth > 0)).toBe(true);
  2337 |     }
  2338 |     if ("maxDimension" in variation) {
  2339 |       const box = await component.boundingBox();
  2340 |       expect(box, `${variation.id} has rendered dimensions`).not.toBeNull();
  2341 |       expect(box!.width).toBeGreaterThan(0);
  2342 |       expect(box!.height).toBeGreaterThan(0);
  2343 |       expect(box!.width).toBeLessThanOrEqual(variation.maxDimension);
  2344 |       expect(box!.height).toBeLessThanOrEqual(variation.maxDimension);
  2345 |     }
  2346 |     if ("href" in variation) {
  2347 |       expect(variation.href, `${variation.id} stays a local fragment`).toMatch(/^#/);
  2348 |       await expect(component).toHaveAttribute("href", variation.href);
  2349 |     }
  2350 |     if ("disabled" in variation && variation.disabled) await expect(semantic).toBeDisabled();
  2351 |     else if (variation.role === "button" || variation.role === "link") await expect(semantic).toBeEnabled();
  2352 |     if (variation.role === "button") await expect(semantic).toHaveAttribute("type", "button");
  2353 |     if ("contextRole" in variation) {
  2354 |       const context = component.locator(`xpath=ancestor::*[@role="${variation.contextRole}"][1]`);
  2355 |       await expect(context, `${variation.id} retains its surrounding status role`).toHaveCount(1);
  2356 |       if ("contextText" in variation) await expect(context).toContainText(variation.contextText);
  2357 |     } else if ("contextText" in variation) {
  2358 |       const preview = variationBlock.locator(".threadline-ui[data-tl-theme]").first();
```