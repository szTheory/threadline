# Instructions

- Following Playwright test failed.
- Explain why, be concise, respect Playwright best practices.
- Provide a snippet of code with the fix, if possible.

# Test info

- Name: operator-storybook.spec.ts >> operator Storybook maintainer lane >> Phase260 focused component Toast (components/overlays/toast)
- Location: tests/operator-storybook.spec.ts:4494:3

# Error details

```
Error: toast stays inside its preview height: {"transform":"matrix(1, 0, 0, 1, 0, 0)","toast":{"left":32,"right":288,"top":3349.625,"bottom":3596,"width":256},"preview":{"left":16,"right":304,"top":3356,"bottom":3612,"width":288}}

expect(received).toBeGreaterThanOrEqual(expected)

Expected: >= 3355
Received:    3349.625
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
              - text: . The fixed toast's max width is capped to its local preview column so it stays readable in narrow Storybook layouts. This story-only cap leaves the production viewport rule intact. The Close control dismisses only the local preview; it does not establish a host notification or lifecycle.
      - generic [ref=e41]:
        - generic [ref=e42]:
          - generic [ref=e43]:
            - link "Informational toast confirming an audit action is ready." [ref=e44] [cursor=pointer]:
              - /url: "#info"
              - text:  Informational toast confirming an audit action is ready.
            - text: 
          - paragraph [ref=e46]: Static sample; it does not follow a mounted operation or action result.
          - alert [ref=e51]:
            - generic [ref=e52]: Audit action ready
            - generic [ref=e53]: The audit transaction is ready to review.
            - button "Close" [ref=e54]: ×
          - generic [ref=e55]:
            - text: 
            - generic [ref=e56]: "<.threadline_preview theme=\"dark\" style=\"transform: translateZ(0); min-height: 16rem; width: min(360px, calc(100vw - var(--tl-space-8)));\" > <.toast id=\"toast-story-single-info\" title=\"Audit action ready\" kind=\"info\" style=\"max-width: min(360px, calc(100% - var(--tl-space-8)));\" > The audit transaction is ready to review. </.toast> </.threadline_preview>"
        - generic [ref=e57]:
          - generic [ref=e58]:
            - link "Warning toast for a stale Timeline refresh." [ref=e59] [cursor=pointer]:
              - /url: "#warning"
              - text:  Warning toast for a stale Timeline refresh.
            - text: 
          - paragraph [ref=e61]: Uses the stale fixture's exact UTC timestamp; no refresh request runs here.
          - alert [ref=e66]:
            - generic [ref=e67]: Timeline stale
            - generic [ref=e68]: Could not refresh - showing last known Timeline entries from 2026-06-27 01:12:00Z. Retry.
            - button "Close" [ref=e69]: ×
          - generic [ref=e70]:
            - text: 
            - generic [ref=e71]: "<.threadline_preview theme=\"dark\" style=\"transform: translateZ(0); min-height: 16rem; width: min(360px, calc(100vw - var(--tl-space-8)));\" > <.toast id=\"toast-story-single-warning\" title=\"Timeline stale\" kind=\"warning\" style=\"max-width: min(360px, calc(100% - var(--tl-space-8)));\" > Could not refresh - showing last known Timeline entries from 2026-06-27 01:12:00Z. Retry. </.toast> </.threadline_preview>"
        - generic [ref=e72]:
          - generic [ref=e73]:
            - link "Error toast with a clear retry and logging next step." [ref=e74] [cursor=pointer]:
              - /url: "#error"
              - text:  Error toast with a clear retry and logging next step.
            - text: 
          - paragraph [ref=e76]: Static error content; the retry guidance does not trigger a host request.
          - alert [ref=e81]:
            - generic [ref=e82]: Export failed
            - generic [ref=e83]: The Evidence export could not be prepared. Retry, then check operator logs.
            - button "Close" [ref=e84]: ×
          - generic [ref=e85]:
            - text: 
            - generic [ref=e86]: "<.threadline_preview theme=\"dark\" style=\"transform: translateZ(0); min-height: 16rem; width: min(360px, calc(100vw - var(--tl-space-8)));\" > <.toast id=\"toast-story-single-error\" title=\"Export failed\" kind=\"error\" style=\"max-width: min(360px, calc(100% - var(--tl-space-8)));\" > The Evidence export could not be prepared. Retry, then check operator logs. </.toast> </.threadline_preview>"
        - generic [ref=e87]:
          - generic [ref=e88]:
            - link "Long audit summary wraps inside the contained fixed toast." [ref=e89] [cursor=pointer]:
              - /url: "#long-message"
              - text:  Long audit summary wraps inside the contained fixed toast.
            - text: 
          - paragraph [ref=e91]: Uses the complete long_string fixture to check narrow preview wrapping.
          - alert [ref=e96]:
            - generic [ref=e97]: Audit context
            - generic [ref=e98]: Audit Transaction retained 147 Audit Changes after a support operator reopened the incident and requested an Evidence export for a second reviewer.
            - button "Close" [ref=e99]: ×
          - generic [ref=e100]:
            - text: 
            - generic [ref=e101]: "<.threadline_preview theme=\"dark\" style=\"transform: translateZ(0); min-height: 16rem; width: min(360px, calc(100vw - var(--tl-space-8)));\" > <.toast id=\"toast-story-single-long-message\" title=\"Audit context\" kind=\"info\" style=\"max-width: min(360px, calc(100% - var(--tl-space-8)));\" > Audit Transaction retained 147 Audit Changes after a support operator reopened the incident and requested an Evidence export for a second reviewer. </.toast> </.threadline_preview>"
```

# Test source

```ts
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
  2244 |       await expect
  2245 |         .poll(
  2246 |           () =>
  2247 |             component.evaluate((element) => {
  2248 |               const transform = getComputedStyle(element).transform;
  2249 |               return transform === "none" ? 0 : Math.abs(new DOMMatrix(transform).m42);
  2250 |             }),
  2251 |           { message: `${variation.id} entrance transform settles before layout measurement` },
  2252 |         )
  2253 |         .toBeLessThan(0.5);
  2254 |       const containment = await component.evaluate((element) => {
  2255 |         const preview = element.closest<HTMLElement>(".tl-storybook-preview");
  2256 |         const toastRect = element.getBoundingClientRect();
  2257 |         const previewRect = preview?.getBoundingClientRect();
  2258 |         return {
  2259 |           transform: preview ? getComputedStyle(preview).transform : "none",
  2260 |           toast: {
  2261 |             left: toastRect.left,
  2262 |             right: toastRect.right,
  2263 |             top: toastRect.top,
  2264 |             bottom: toastRect.bottom,
  2265 |             width: toastRect.width,
  2266 |           },
  2267 |           preview: previewRect
  2268 |             ? {
  2269 |                 left: previewRect.left,
  2270 |                 right: previewRect.right,
  2271 |                 top: previewRect.top,
  2272 |                 bottom: previewRect.bottom,
  2273 |                 width: previewRect.width,
  2274 |               }
  2275 |             : null,
  2276 |         };
  2277 |       });
  2278 |       expect(containment.transform, "the fixed toast is contained by its own preview wrapper").not.toBe("none");
  2279 |       expect(containment.preview).not.toBeNull();
  2280 |       const bounds = JSON.stringify(containment);
  2281 |       expect(containment.preview!.width, `Storybook preview has an available column width: ${bounds}`).toBeGreaterThan(0);
  2282 |       expect(
  2283 |         containment.toast.left,
  2284 |         `toast stays inside its narrow preview: ${bounds}`,
  2285 |       ).toBeGreaterThanOrEqual(containment.preview!.left - 1);
  2286 |       expect(
  2287 |         containment.toast.right,
  2288 |         `toast stays inside its narrow preview: ${bounds}`,
  2289 |       ).toBeLessThanOrEqual(containment.preview!.right + 1);
  2290 |       expect(
  2291 |         containment.toast.top,
  2292 |         `toast stays inside its preview height: ${bounds}`,
> 2293 |       ).toBeGreaterThanOrEqual(containment.preview!.top - 1);
       |         ^ Error: toast stays inside its preview height: {"transform":"matrix(1, 0, 0, 1, 0, 0)","toast":{"left":32,"right":288,"top":3349.625,"bottom":3596,"width":256},"preview":{"left":16,"right":304,"top":3356,"bottom":3612,"width":288}}
  2294 |       expect(
  2295 |         containment.toast.bottom,
  2296 |         `toast stays inside its preview height: ${bounds}`,
  2297 |       ).toBeLessThanOrEqual(containment.preview!.bottom + 1);
  2298 |     }
  2299 |     if ("lifecycleClass" in variation) {
  2300 |       const lifecycleRoot = component.locator("xpath=ancestor::*[@data-phx-main][1]");
  2301 |       await expect(lifecycleRoot).toHaveClass(new RegExp(`(?:^|\\s)${variation.lifecycleClass}(?:\\s|$)`));
  2302 |       await expect(component.locator(variation.visibleMessage)).toBeVisible();
  2303 |       await expect(component.locator(variation.hiddenMessage)).toBeHidden();
  2304 |     }
  2305 |     if (["alert", "search", "tablist", "group", "status"].includes(variation.role)) {
  2306 |       await expect(component).toHaveAttribute("role", variation.role);
  2307 |     }
  2308 |     if ("busy" in variation) {
  2309 |       await expect(component).toHaveAttribute("aria-busy", "true");
  2310 |     }
  2311 |     if ("focusableHeading" in variation && variation.focusableHeading) {
  2312 |       const heading = component.locator(".tl-empty__title");
  2313 |       await expect(heading).toHaveText("You do not have access to this audit data");
  2314 |       await expect(heading).toHaveAttribute("tabindex", "-1");
  2315 |       expect((await heading.getAttribute("id"))?.length).toBeGreaterThan(0);
  2316 |     }
  2317 |     if ("capabilityText" in variation) {
  2318 |       await expect(component.locator(".tl-empty__body code")).toHaveText(variation.capabilityText);
  2319 |     }
  2320 |     if ("decorativeIcon" in variation && variation.decorativeIcon) {
  2321 |       const icon = component.locator(":scope > .tl-empty__icon");
  2322 |       await expect(icon).toHaveCount(1);
  2323 |       await expect(icon).toHaveAttribute("aria-hidden", "true");
  2324 |       expect(await icon.locator("path").count()).toBeGreaterThan(0);
  2325 |     }
  2326 |     if ("tabSemantics" in variation) {
  2327 |       const tabs = component.getByRole("tab");
  2328 |       await expect(tabs).toHaveCount(variation.tabSemantics.length);
  2329 |       for (const expected of variation.tabSemantics) {
  2330 |         const tab = component.getByRole("tab", { name: expected.label, exact: true });
  2331 |         await expect(tab).toHaveAttribute("id", expected.id);
  2332 |         await expect(tab).toHaveAttribute("aria-controls", expected.controls);
  2333 |         await expect(tab).toHaveAttribute("aria-selected", String(expected.selected));
  2334 |         await expect(tab).toHaveAttribute("tabindex", expected.selected ? "0" : "-1");
  2335 |         await expect(tab).not.toHaveAttribute("phx-click");
  2336 | 
  2337 |         const panel = page.locator(`#${expected.controls}`);
  2338 |         await expect(panel, `${expected.label} has one matching panel`).toHaveCount(1);
  2339 |         await expect(panel).toHaveAttribute("role", "tabpanel");
  2340 |         await expect(panel).toHaveAttribute("aria-labelledby", expected.id);
  2341 |         await expect(panel).toContainText(expected.panelText);
  2342 |         if (expected.selected) await expect(panel).toBeVisible();
  2343 |         else await expect(panel).toBeHidden();
  2344 |       }
  2345 |     }
  2346 |     if ("ariaDisabled" in variation) {
  2347 |       await expect(component).toHaveAttribute("aria-disabled", String(variation.ariaDisabled));
  2348 |     }
  2349 |     if ("fieldValue" in variation && "fieldLabel" in variation) {
  2350 |       await expect(component.getByRole("textbox", { name: variation.fieldLabel, exact: true })).toHaveValue(
  2351 |         variation.fieldValue,
  2352 |       );
  2353 |     }
  2354 |     if ("disabledChildren" in variation) {
  2355 |       for (const child of variation.disabledChildren) {
  2356 |         await expect(component.getByRole(child.role, { name: child.name, exact: true })).toBeDisabled();
  2357 |       }
  2358 |     }
  2359 |     if ("segmentStates" in variation) {
  2360 |       const buttons = component.getByRole("button");
  2361 |       await expect(buttons).toHaveCount(variation.segmentStates.length);
  2362 |       for (const expected of variation.segmentStates) {
  2363 |         const button = component.getByRole("button", { name: expected.label, exact: true });
  2364 |         await expect(button).toHaveAttribute("type", "button");
  2365 |         await expect(button).toHaveAttribute("aria-pressed", String(expected.pressed));
  2366 |         await expect(button).not.toHaveAttribute("phx-click");
  2367 |       }
  2368 |     }
  2369 |     if (variation.role === "img") await expect(component).toHaveAttribute("alt", variation.name);
  2370 |     if ("imageAlt" in variation) await expect(component).toHaveAttribute("alt", variation.imageAlt);
  2371 |     if (variation.elementTag === "IMG") {
  2372 |       await expect.poll(() => component.evaluate((element) => element instanceof HTMLImageElement && element.complete && element.naturalWidth > 0)).toBe(true);
  2373 |     }
  2374 |     if ("maxDimension" in variation) {
  2375 |       const box = await component.boundingBox();
  2376 |       expect(box, `${variation.id} has rendered dimensions`).not.toBeNull();
  2377 |       expect(box!.width).toBeGreaterThan(0);
  2378 |       expect(box!.height).toBeGreaterThan(0);
  2379 |       expect(box!.width).toBeLessThanOrEqual(variation.maxDimension);
  2380 |       expect(box!.height).toBeLessThanOrEqual(variation.maxDimension);
  2381 |     }
  2382 |     if ("href" in variation) {
  2383 |       expect(variation.href, `${variation.id} stays a local fragment`).toMatch(/^#/);
  2384 |       await expect(component).toHaveAttribute("href", variation.href);
  2385 |     }
  2386 |     if ("disabled" in variation && variation.disabled) await expect(semantic).toBeDisabled();
  2387 |     else if (variation.role === "button" || variation.role === "link") await expect(semantic).toBeEnabled();
  2388 |     if (variation.role === "button") await expect(semantic).toHaveAttribute("type", "button");
  2389 |     if ("contextRole" in variation) {
  2390 |       const context = component.locator(`xpath=ancestor::*[@role="${variation.contextRole}"][1]`);
  2391 |       await expect(context, `${variation.id} retains its surrounding status role`).toHaveCount(1);
  2392 |       if ("contextText" in variation) await expect(context).toContainText(variation.contextText);
  2393 |     } else if ("contextText" in variation) {
```